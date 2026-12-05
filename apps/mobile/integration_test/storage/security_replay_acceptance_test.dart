import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final originalMultipleDatabaseWarningSetting =
      driftRuntimeOptions.dontWarnAboutMultipleDatabases;
  setUpAll(() {
    // This acceptance test intentionally opens two independent synthetic
    // database files in one isolate to check mismatched artifacts.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases =
        originalMultipleDatabaseWarningSetting;
  });

  testWidgets('Android key channel buffers support safe lease creation', (
    tester,
  ) async {
    final vault = MethodChannelDatabaseKeyVault.synthetic(
      namespace: _namespace(),
    );
    try {
      final lease = await vault.initializeFresh();
      expect(lease.isClosed, isFalse);
      expect(lease.useKey((key) => key.length), 32);
      lease.close();
      expect(lease.isClosed, isTrue);
    } finally {
      await vault.cleanupSynthetic();
    }
  });

  testWidgets(
    'previously persisted valid envelope replay never recreates missing DB',
    (tester) async {
      final namespace = _namespace();
      final vault = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespace,
      );
      final snapshottingVault = _SnapshottingVault(vault);
      var coordinator = _coordinator(snapshottingVault);
      try {
        final initialized = await coordinator.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(initialized.phase, DatabaseLifecyclePhase.ready);
        final database = initialized.database! as TogetherFoundationDatabase;
        await database.customStatement(
          'CREATE TABLE replay_probe (value TEXT NOT NULL)',
        );
        await database.customStatement(
          'INSERT INTO replay_probe(value) VALUES (?)',
          <Object?>['synthetic-replay-record'],
        );

        final path = snapshottingVault.databasePath!;
        final databaseFile = File(path);
        final envelopeFile = _envelopeFile(path);
        final previouslyCapturedEnvelope = snapshottingVault.envelopeBeforeDb!;
        expect(envelopeFile.readAsBytesSync(), previouslyCapturedEnvelope);

        await coordinator.close();
        // Replay the envelope snapshot taken after atomic envelope commit but
        // before the database was created.
        envelopeFile.writeAsBytesSync(previouslyCapturedEnvelope, flush: true);
        coordinator = _coordinator(vault);
        final replayed = await coordinator.openExisting();
        expect(replayed.phase, DatabaseLifecyclePhase.ready);
        expect(
          (await (replayed.database! as TogetherFoundationDatabase)
                  .customSelect('SELECT value FROM replay_probe')
                  .getSingle())
              .read<String>('value'),
          'synthetic-replay-record',
        );

        await coordinator.close();
        await vault.deleteSyntheticDatabaseOnly();
        final envelopeBeforeRejectedOpen = envelopeFile.readAsBytesSync();
        expect(databaseFile.existsSync(), isFalse);

        final missingDatabase = await coordinator.openExisting();
        expect(missingDatabase.phase, DatabaseLifecyclePhase.failure);
        expect(
          missingDatabase.failure!.code,
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
        expect(databaseFile.existsSync(), isFalse);
        expect(envelopeFile.readAsBytesSync(), envelopeBeforeRejectedOpen);

        final freshRetry = await coordinator.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(freshRetry.phase, DatabaseLifecyclePhase.failure);
        expect(
          freshRetry.failure!.code,
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
        expect(databaseFile.existsSync(), isFalse);
        expect(envelopeFile.readAsBytesSync(), envelopeBeforeRejectedOpen);
      } finally {
        await coordinator.close();
        await vault.cleanupSynthetic();
      }
    },
  );

  testWidgets(
    'valid envelope and database from different synthetic owners fail closed',
    (tester) async {
      final namespaceA = _namespace();
      final namespaceB = _namespace();
      final vaultA = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespaceA,
      );
      final vaultB = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespaceB,
      );
      final trackingVaultA = _SnapshottingVault(vaultA);
      final trackingVaultB = _SnapshottingVault(vaultB);
      var coordinatorA = _coordinator(trackingVaultA);
      var coordinatorB = _coordinator(trackingVaultB);

      try {
        final createdA = await coordinatorA.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        final createdB = await coordinatorB.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(createdA.phase, DatabaseLifecyclePhase.ready);
        expect(createdB.phase, DatabaseLifecyclePhase.ready);
        for (final state in <DatabaseLifecycleState>[createdA, createdB]) {
          final database = state.database! as TogetherFoundationDatabase;
          await database.customStatement(
            'CREATE TABLE mismatch_probe (value TEXT NOT NULL)',
          );
          await database.customStatement(
            'INSERT INTO mismatch_probe(value) VALUES (?)',
            <Object?>['synthetic-mismatch-record'],
          );
        }

        // Use the key-vault paths captured before database opening, not
        // executor implementation details, to locate synthetic artifacts.
        await coordinatorA.close();
        await coordinatorB.close();
        final databasePathA = trackingVaultA.databasePath!;
        final databasePathB = trackingVaultB.databasePath!;

        final envelopeA = _envelopeFile(databasePathA).readAsBytesSync();
        final envelopeBFile = _envelopeFile(databasePathB);
        final envelopeB = envelopeBFile.readAsBytesSync();
        final databaseBFile = File(databasePathB);
        final databaseB = databaseBFile.readAsBytesSync();

        // A's authenticated envelope is valid for A's alias, but mismatches B.
        envelopeBFile.writeAsBytesSync(envelopeA, flush: true);
        coordinatorB = _coordinator(vaultB);
        final mismatchedEnvelope = await coordinatorB.openExisting();
        expect(mismatchedEnvelope.phase, DatabaseLifecyclePhase.failure);
        expect(
          mismatchedEnvelope.failure!.code,
          DatabaseLifecycleFailureCode.keyAuthenticationFailure,
        );
        expect(databaseBFile.readAsBytesSync(), databaseB);
        expect(envelopeBFile.readAsBytesSync(), envelopeA);

        await coordinatorB.close();
        envelopeBFile.writeAsBytesSync(envelopeB, flush: true);
        await vaultB.deleteSyntheticDatabaseOnly();
        File(databasePathA).copySync(databasePathB);
        final mismatchedDatabaseBytes = databaseBFile.readAsBytesSync();

        coordinatorB = _coordinator(vaultB);
        final mismatchedDatabase = await coordinatorB.openExisting();
        expect(mismatchedDatabase.phase, DatabaseLifecyclePhase.failure);
        expect(
          mismatchedDatabase.failure!.code,
          DatabaseLifecycleFailureCode.databaseOpenFailed,
        );
        expect(databaseBFile.readAsBytesSync(), mismatchedDatabaseBytes);
        expect(envelopeBFile.readAsBytesSync(), envelopeB);
      } finally {
        await coordinatorA.close();
        await coordinatorB.close();
        await vaultA.cleanupSynthetic();
        await vaultB.cleanupSynthetic();
      }
    },
  );
}

DatabaseLifecycleCoordinator _coordinator(DatabaseKeyVaultPort vault) =>
    DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );

String _namespace() =>
    'c3-test-c4-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';

File _envelopeFile(String databasePath) => File(
  '${File(databasePath).parent.path}${Platform.pathSeparator}database-key-envelope.v1',
);

final class _SnapshottingVault implements DatabaseKeyVaultPort {
  _SnapshottingVault(this.delegate);

  final MethodChannelDatabaseKeyVault delegate;
  Uint8List? envelopeBeforeDb;
  String? databasePath;

  @override
  Future<DatabaseKeyLease> initializeFresh() async {
    final lease = await delegate.initializeFresh();
    databasePath = lease.databasePath;
    envelopeBeforeDb = _envelopeFile(lease.databasePath).readAsBytesSync();
    return lease;
  }

  @override
  Future<DatabaseKeyLease> retrieveExisting() => delegate.retrieveExisting();
}
