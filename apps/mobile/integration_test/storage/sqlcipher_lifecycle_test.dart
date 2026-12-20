import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SQLCipher Drift storage is encrypted and fail-closed', (
    tester,
  ) async {
    final namespace =
        'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    final trackingVault = _TrackingVault(vault);
    var coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: trackingVault,
      opener: SqlCipherDatabaseOpener(),
    );

    try {
      final initialized = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      expect(
        initialized.phase,
        DatabaseLifecyclePhase.ready,
        reason: 'Unexpected lifecycle state ${initialized.failure}',
      );
      final database = initialized.database! as TogetherFoundationDatabase;
      await database.customStatement(
        'CREATE TABLE synthetic_probe (id INTEGER PRIMARY KEY, value TEXT NOT NULL)',
      );

      try {
        await database.transaction(() async {
          await database.customStatement(
            'INSERT INTO synthetic_probe(value) VALUES (?)',
            <Object?>['rollback-only-marker'],
          );
          throw const _ExpectedRollback();
        });
      } on _ExpectedRollback {
        // The transaction's rollback is asserted below.
      }

      expect(
        (await database
                .customSelect('SELECT COUNT(*) AS count FROM synthetic_probe')
                .getSingle())
            .read<int>('count'),
        0,
      );

      const sentinel = 'synthetic-sqlcipher-persisted-sentinel';
      await database.customStatement(
        'INSERT INTO synthetic_probe(value) VALUES (?)',
        <Object?>[sentinel],
      );
      final path = trackingVault.databasePath!;
      final databaseFile = File(path);
      expect(databaseFile.existsSync(), isTrue);
      expect(_contains(databaseFile.readAsBytesSync(), sentinel), isFalse);
      final walFile = File('$path-wal');
      if (walFile.existsSync()) {
        expect(_contains(walFile.readAsBytesSync(), sentinel), isFalse);
      }

      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: trackingVault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopenedState = await coordinator.openExisting();
      expect(reopenedState.phase, DatabaseLifecyclePhase.ready);
      final reopened = reopenedState.database! as TogetherFoundationDatabase;
      expect(
        (await reopened
                .customSelect('SELECT value FROM synthetic_probe')
                .getSingle())
            .read<String>('value'),
        sentinel,
      );

      await coordinator.close();
      final bytesBeforeWrongKey = databaseFile.readAsBytesSync();
      final wrongKeyVault = _WrongKeyVault(trackingVault);
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: wrongKeyVault,
        opener: SqlCipherDatabaseOpener(),
      );
      final wrongKey = await coordinator.openExisting();
      expect(wrongKey.phase, DatabaseLifecyclePhase.failure);
      expect(
        wrongKey.failure!.code,
        DatabaseLifecycleFailureCode.databaseOpenFailed,
      );
      expect(databaseFile.existsSync(), isTrue);
      expect(databaseFile.readAsBytesSync(), bytesBeforeWrongKey);

      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: trackingVault,
        opener: SqlCipherDatabaseOpener(),
      );
      final recovered = await coordinator.openExisting();
      expect(recovered.phase, DatabaseLifecyclePhase.ready);
      final recoveredDatabase =
          recovered.database! as TogetherFoundationDatabase;
      await recoveredDatabase.customStatement('PRAGMA user_version = 999');
      await coordinator.close();
      final bytesBeforeUnsupportedOpen = databaseFile.readAsBytesSync();

      final unsupported = await coordinator.openExisting();
      expect(unsupported.phase, DatabaseLifecyclePhase.failure);
      expect(
        unsupported.failure!.code,
        DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
      );
      expect(databaseFile.existsSync(), isTrue);
      expect(databaseFile.readAsBytesSync(), bytesBeforeUnsupportedOpen);
    } finally {
      await coordinator.close();
      await vault.cleanupSynthetic();
    }
  });

  testWidgets(
    'persisted synthetic key state cannot recreate a missing database',
    (tester) async {
      final namespace =
          'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
      final vault = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespace,
      );
      final lease = await vault.initializeFresh();
      final databasePath = lease.databasePath;
      lease.close();

      try {
        final missingDatabase = DatabaseLifecycleCoordinator(
          persistenceEnabled: true,
          keyVault: vault,
          opener: SqlCipherDatabaseOpener(),
        );
        final state = await missingDatabase.openExisting();
        expect(state.phase, DatabaseLifecyclePhase.failure);
        expect(
          state.failure!.code,
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
        expect(File(databasePath).existsSync(), isFalse);

        final freshAgain = await missingDatabase.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(freshAgain.phase, DatabaseLifecyclePhase.failure);
        expect(
          freshAgain.failure!.code,
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
        expect(File(databasePath).existsSync(), isFalse);
        await missingDatabase.close();
      } finally {
        await vault.cleanupSynthetic();
      }
    },
  );

  testWidgets(
    'missing envelope with an existing encrypted database is preserved',
    (tester) async {
      final namespace =
          'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
      final vault = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespace,
      );
      final trackingVault = _TrackingVault(vault);
      var coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: trackingVault,
        opener: SqlCipherDatabaseOpener(),
      );

      try {
        final state = await coordinator.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(state.phase, DatabaseLifecyclePhase.ready);
        final database = state.database! as TogetherFoundationDatabase;
        await database.customStatement(
          'CREATE TABLE synthetic_preservation (value TEXT NOT NULL)',
        );
        await database.customStatement(
          'INSERT INTO synthetic_preservation(value) VALUES (?)',
          <Object?>['keep-this-database'],
        );
        final path = trackingVault.databasePath!;
        final databaseFile = File(path);
        await coordinator.close();
        final before = databaseFile.readAsBytesSync();
        await vault.deleteSyntheticEnvelopeOnly();

        final missingEnvelope = await coordinator.openExisting();
        expect(missingEnvelope.phase, DatabaseLifecyclePhase.failure);
        expect(
          missingEnvelope.failure!.code,
          DatabaseLifecycleFailureCode.missingKeyEnvelope,
        );
        expect(databaseFile.existsSync(), isTrue);
        expect(databaseFile.readAsBytesSync(), before);
      } finally {
        await coordinator.close();
        await vault.cleanupSynthetic();
      }
    },
  );

  testWidgets(
    'missing Keystore alias with an existing encrypted database is preserved',
    (tester) async {
      final namespace =
          'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
      final vault = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespace,
      );
      final trackingVault = _TrackingVault(vault);
      var coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: trackingVault,
        opener: SqlCipherDatabaseOpener(),
      );

      try {
        final state = await coordinator.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(state.phase, DatabaseLifecyclePhase.ready);
        await (state.database! as TogetherFoundationDatabase).customStatement(
          'CREATE TABLE synthetic_alias_probe (value TEXT NOT NULL)',
        );
        final path = trackingVault.databasePath!;
        final database = File(path);
        await coordinator.close();
        final before = database.readAsBytesSync();
        await vault.deleteSyntheticWrappingAliasOnly();

        final stateAfterAliasLoss = await coordinator.openExisting();
        expect(stateAfterAliasLoss.phase, DatabaseLifecyclePhase.failure);
        expect(
          stateAfterAliasLoss.failure!.code,
          DatabaseLifecycleFailureCode.missingWrappingKey,
        );
        expect(database.existsSync(), isTrue);
        expect(database.readAsBytesSync(), before);
      } finally {
        await coordinator.close();
        await vault.cleanupSynthetic();
      }
    },
  );

  testWidgets(
    'malformed key envelope fails with a typed error and preserves database',
    (tester) async {
      final namespace =
          'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
      final vault = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespace,
      );
      final trackingVault = _TrackingVault(vault);
      var coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: trackingVault,
        opener: SqlCipherDatabaseOpener(),
      );

      try {
        final initialized = await coordinator.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(initialized.phase, DatabaseLifecyclePhase.ready);
        await (initialized.database! as TogetherFoundationDatabase)
            .customStatement(
              'CREATE TABLE synthetic_malformed_probe (value TEXT NOT NULL)',
            );
        final database = File(trackingVault.databasePath!);
        await coordinator.close();
        final before = database.readAsBytesSync();
        await vault.malformSyntheticEnvelope();

        final rejected = await coordinator.openExisting();
        expect(rejected.phase, DatabaseLifecyclePhase.failure);
        expect(
          rejected.failure!.code,
          DatabaseLifecycleFailureCode.malformedKeyEnvelope,
        );
        expect(database.existsSync(), isTrue);
        expect(database.readAsBytesSync(), before);
      } finally {
        await coordinator.close();
        await vault.cleanupSynthetic();
      }
    },
  );

  testWidgets(
    'concurrent real initialization requests retain one database owner',
    (tester) async {
      final namespace =
          'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
      final vault = MethodChannelDatabaseKeyVault.synthetic(
        namespace: namespace,
      );
      final coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      try {
        final results = await Future.wait(<Future<DatabaseLifecycleState>>[
          coordinator.initializeFresh(
            authorization: FreshDatabaseAuthorization.explicitUserApproval,
          ),
          coordinator.openExisting(),
        ]);
        expect(
          results.map((result) => result.phase),
          everyElement(DatabaseLifecyclePhase.ready),
        );
        expect(
          identical(results.first.database, results.last.database),
          isTrue,
        );
      } finally {
        await coordinator.close();
        await vault.cleanupSynthetic();
      }
    },
  );

  testWidgets('orphaned SQLite sidecars prevent fresh initialization', (
    tester,
  ) async {
    final namespace =
        'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    final lease = await vault.initializeFresh();
    final path = lease.databasePath;
    lease.close();
    await vault.cleanupSynthetic();

    final sidecar = File('$path-wal');
    await sidecar.parent.create(recursive: true);
    await sidecar.writeAsBytes(<int>[1, 2, 3, 4], flush: true);
    final bytesBefore = sidecar.readAsBytesSync();
    final coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    try {
      final state = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      expect(state.phase, DatabaseLifecyclePhase.failure);
      expect(
        state.failure!.code,
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
      expect(File(path).existsSync(), isFalse);
      expect(sidecar.readAsBytesSync(), bytesBefore);
    } finally {
      await coordinator.close();
      await vault.cleanupSynthetic();
    }
  });

  testWidgets('synthetic cleanup removes database and envelope sidecars', (
    tester,
  ) async {
    final namespace =
        'c3-test-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    final coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    late String databasePath;
    late List<String> artifactPaths;
    try {
      final state = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      expect(state.phase, DatabaseLifecyclePhase.ready);
      final database = state.database! as TogetherFoundationDatabase;
      await database.customStatement(
        'CREATE TABLE synthetic_cleanup_probe (value TEXT NOT NULL)',
      );
      await database.customStatement(
        'INSERT INTO synthetic_cleanup_probe(value) VALUES (?)',
        <Object?>['synthetic-cleanup-marker'],
      );
      final lease = await vault.retrieveExisting();
      databasePath = lease.databasePath;
      lease.close();
      final directory = File(databasePath).parent;
      artifactPaths = <String>[
        databasePath,
        '$databasePath-wal',
        '$databasePath-shm',
        '$databasePath-journal',
        '$databasePath-mj',
        '${directory.path}/database-key-envelope.v1',
        '${directory.path}/database-key-envelope.v1.bak',
        '${directory.path}/database-key-envelope.v1.new',
      ];
      for (final path in artifactPaths.skip(1)) {
        if (!File(path).existsSync()) {
          await File(path).writeAsBytes(<int>[0x53, 0x59, 0x4e], flush: true);
        }
      }
    } finally {
      await coordinator.close();
      await vault.cleanupSynthetic();
    }
    for (final path in artifactPaths) {
      expect(
        File(path).existsSync(),
        isFalse,
        reason: 'Synthetic artifact remains',
      );
    }
    expect(File(databasePath).parent.existsSync(), isFalse);
  });
}

bool _contains(List<int> haystack, String value) {
  final needle = Uint8List.fromList(value.codeUnits);
  if (needle.length > haystack.length) return false;
  for (var start = 0; start <= haystack.length - needle.length; start++) {
    var matches = true;
    for (var index = 0; index < needle.length; index++) {
      if (haystack[start + index] != needle[index]) {
        matches = false;
        break;
      }
    }
    if (matches) return true;
  }
  return false;
}

final class _TrackingVault implements DatabaseKeyVaultPort {
  _TrackingVault(this.inner);

  final MethodChannelDatabaseKeyVault inner;
  String? databasePath;

  @override
  Future<DatabaseKeyLease> initializeFresh() async {
    final lease = await inner.initializeFresh();
    databasePath = lease.databasePath;
    return lease;
  }

  @override
  Future<DatabaseKeyLease> retrieveExisting() async {
    final lease = await inner.retrieveExisting();
    databasePath = lease.databasePath;
    return lease;
  }
}

final class _WrongKeyVault implements DatabaseKeyVaultPort {
  _WrongKeyVault(this.inner);

  final _TrackingVault inner;

  @override
  Future<DatabaseKeyLease> initializeFresh() => inner.initializeFresh();

  @override
  Future<DatabaseKeyLease> retrieveExisting() async {
    final lease = await inner.retrieveExisting();
    lease.useKey((key) => key[0] ^= 0x7f);
    return lease;
  }
}

final class _ExpectedRollback implements Exception {
  const _ExpectedRollback();
}
