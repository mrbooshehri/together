import 'package:flutter/material.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

const _phase = String.fromEnvironment('C3_PROCESS_RESTART_PHASE');
const _namespace = 'c3-test-process-restart';
const _sentinel = 'synthetic-process-restart-record';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var result = 'No test phase selected';
  final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: _namespace);
  final coordinator = DatabaseLifecycleCoordinator(
    persistenceEnabled: true,
    keyVault: vault,
    opener: SqlCipherDatabaseOpener(),
  );

  try {
    if (_phase == 'write') {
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
  } on Object {
    result = 'C3_PROCESS_RESTART_FAIL';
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
