import 'package:flutter/material.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

const _phase = String.fromEnvironment('C3_PROCESS_RESTART_PHASE');
const _namespace = 'c3-test-process-restart';
const _sentinel = 'synthetic-process-restart-record';
const _c4Phase = String.fromEnvironment('C4_PROCESS_INTERRUPTION_PHASE');
const _c4Namespace = 'c3-test-c4-process-interruption';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var result = 'No test phase selected';
  final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: _namespace);
  final c4Vault = MethodChannelDatabaseKeyVault.synthetic(
    namespace: _c4Namespace,
  );
  final coordinator = DatabaseLifecycleCoordinator(
    persistenceEnabled: true,
    keyVault: vault,
    opener: SqlCipherDatabaseOpener(),
  );

  try {
    if (_c4Phase == 'envelope-only') {
      final lease = await c4Vault.initializeFresh();
      lease.close();
      result = 'C4_ENVELOPE_PERSISTED';
    } else if (_c4Phase == 'open-after-interruption') {
      final c4Coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: c4Vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final interruptedOpen = await c4Coordinator.openExisting();
      if (interruptedOpen.phase != DatabaseLifecyclePhase.failure ||
          interruptedOpen.failure?.code !=
              DatabaseLifecycleFailureCode.inconsistentStorage) {
        throw StateError('Interrupted initialization was not rejected');
      }
      final freshRetry = await c4Coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      if (freshRetry.phase != DatabaseLifecyclePhase.failure ||
          freshRetry.failure?.code !=
              DatabaseLifecycleFailureCode.inconsistentStorage) {
        throw StateError('Interrupted state authorized a fresh retry');
      }
      result = 'C4_INTERRUPTED_INITIALIZATION_REJECTED';
      await c4Coordinator.close();
    } else if (_c4Phase == 'cleanup') {
      await c4Vault.cleanupSynthetic();
      result = 'C4_INTERRUPTION_NAMESPACE_CLEANED';
    } else if (_phase == 'write') {
      final state = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      if (state.phase != DatabaseLifecyclePhase.ready) {
        throw StateError('Fresh synthetic initialization failed');
      }
      final database = state.database! as TogetherFoundationDatabase;
      await database.customStatement(
        'CREATE TABLE process_restart_probe (value TEXT NOT NULL)',
      );
      await database.customStatement(
        'INSERT INTO process_restart_probe(value) VALUES (?)',
        <Object?>[_sentinel],
      );
      result = 'C3_PROCESS_RESTART_WRITE_PASS';
    } else if (_phase == 'read') {
      final state = await coordinator.openExisting();
      if (state.phase != DatabaseLifecyclePhase.ready) {
        throw StateError('Synthetic existing-database open failed');
      }
      final database = state.database! as TogetherFoundationDatabase;
      final record = await database
          .customSelect('SELECT value FROM process_restart_probe')
          .getSingle();
      if (record.read<String>('value') != _sentinel) {
        throw StateError('Synthetic process-restart record mismatch');
      }
      result = 'C3_PROCESS_RESTART_READ_PASS';
      await coordinator.close();
      await vault.cleanupSynthetic();
    }
  } on DatabaseKeyVaultException catch (error) {
    result = 'C4_TEST_FAILURE_KEY_${error.code.name}';
  } on DatabaseOpenException catch (error) {
    result = 'C4_TEST_FAILURE_DATABASE_${error.failureCode.name}';
  } on Object catch (error) {
    result = 'C4_TEST_FAILURE_${error.runtimeType}';
  } finally {
    await coordinator.close();
  }

  // Only test status is emitted; no key, path, database value or exception is logged.
  debugPrint(result);
  runApp(
    MaterialApp(
      home: Scaffold(body: Center(child: Text(result))),
    ),
  );
}
