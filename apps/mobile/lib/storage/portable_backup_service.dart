import 'dart:io';
import 'dart:typed_data';

import 'database_lifecycle.dart';
import 'sqlcipher_database_opener.dart';

enum PortableBackupFailure {
  persistenceUnavailable,
  invalidArchive,
  operationFailed,
}

final class PortableBackupException implements Exception {
  const PortableBackupException(this.failure);

  final PortableBackupFailure failure;

  @override
  String toString() => 'PortableBackupException(${failure.name})';
}

final class PortableBackupSummary {
  const PortableBackupSummary({
    required this.schemaVersion,
    required this.domains,
  });

  final int schemaVersion;
  final List<String> domains;
}

/// Application-managed offline backup operations. The archive is a versioned
/// SQLCipher database, exported directly between encrypted databases. The
/// user's passphrase never replaces or exports the device-bound database key.
final class PortableBackupService {
  const PortableBackupService({
    required this.persistenceEnabled,
    required this.lifecycleState,
    required this.closeDatabase,
    required this.openExisting,
    required this.keyVault,
    required this.opener,
  });

  final bool persistenceEnabled;
  final DatabaseLifecycleState Function() lifecycleState;
  final Future<void> Function() closeDatabase;
  final Future<DatabaseLifecycleState> Function() openExisting;
  final DatabaseKeyVaultPort keyVault;
  final SqlCipherDatabaseOpener opener;

  Future<Uint8List> createBackup(String passphrase) async {
    _requireReady();
    final lease = await keyVault.retrieveExisting();
    final databasePath =
        '${lease.databasePath}.portable-${DateTime.now().microsecondsSinceEpoch}';
    try {
      await closeDatabase();
      await opener.verifyEngine();
      return await opener.createPortableBackup(lease, passphrase, databasePath);
    } on Object {
      throw const PortableBackupException(
        PortableBackupFailure.operationFailed,
      );
    } finally {
      lease.close();
      final temporaryDatabase = File(databasePath);
      if (await temporaryDatabase.exists()) await temporaryDatabase.delete();
      await _deleteSidecars(databasePath);
      final reopened = await openExisting();
      if (reopened.phase != DatabaseLifecyclePhase.ready) {
        throw const PortableBackupException(
          PortableBackupFailure.operationFailed,
        );
      }
    }
  }

  Future<void> restoreBackup(
    Uint8List archive,
    String passphrase, {
    required bool replacementConfirmed,
  }) async {
    _requireReady();
    if (!replacementConfirmed) {
      throw const PortableBackupException(
        PortableBackupFailure.operationFailed,
      );
    }
    final lease = await keyVault.retrieveExisting();
    final stagedPath = '${lease.databasePath}.restore-new';
    final suffix = DateTime.now().microsecondsSinceEpoch;
    final archiveDatabasePath = '${lease.databasePath}.restore-source-$suffix';
    try {
      await closeDatabase();
      await opener.stagePortableRestore(
        archive,
        passphrase,
        lease,
        stagedPath,
        archiveDatabasePath,
      );
      await opener.installStagedRestore(lease.databasePath, stagedPath);
    } on DatabaseOpenException {
      throw const PortableBackupException(PortableBackupFailure.invalidArchive);
    } on Object {
      throw const PortableBackupException(
        PortableBackupFailure.operationFailed,
      );
    } finally {
      lease.close();
      final staged = File(stagedPath);
      if (await staged.exists()) await staged.delete();
      await _deleteSidecars(stagedPath);
      final source = File(archiveDatabasePath);
      if (await source.exists()) await source.delete();
      await _deleteSidecars(archiveDatabasePath);
      final reopened = await openExisting();
      if (reopened.phase != DatabaseLifecyclePhase.ready) {
        throw const PortableBackupException(
          PortableBackupFailure.operationFailed,
        );
      }
    }
  }

  Future<PortableBackupSummary> previewBackup(
    Uint8List archive,
    String passphrase,
  ) async {
    _requireReady();
    final lease = await keyVault.retrieveExisting();
    final stagedPath = '${lease.databasePath}.restore-preview';
    final archiveDatabasePath =
        '${lease.databasePath}.restore-preview-source-${DateTime.now().microsecondsSinceEpoch}';
    try {
      await closeDatabase();
      await opener.stagePortableRestore(
        archive,
        passphrase,
        lease,
        stagedPath,
        archiveDatabasePath,
      );
      return const PortableBackupSummary(
        schemaVersion: 14,
        domains: [
          'Plans, Occasions and Reminders',
          'Recorded Actions and Personal Goals',
          'Care preferences, inventory and consent history',
          'Saved Ideas and Message Treasury',
          'Availability and calendar-source settings',
        ],
      );
    } on DatabaseOpenException {
      throw const PortableBackupException(PortableBackupFailure.invalidArchive);
    } on Object {
      throw const PortableBackupException(
        PortableBackupFailure.operationFailed,
      );
    } finally {
      lease.close();
      final staged = File(stagedPath);
      if (await staged.exists()) await staged.delete();
      await _deleteSidecars(stagedPath);
      final source = File(archiveDatabasePath);
      if (await source.exists()) await source.delete();
      await _deleteSidecars(archiveDatabasePath);
      final reopened = await openExisting();
      if (reopened.phase != DatabaseLifecyclePhase.ready) {
        throw const PortableBackupException(
          PortableBackupFailure.operationFailed,
        );
      }
    }
  }

  void _requireReady() {
    if (!persistenceEnabled ||
        lifecycleState().phase != DatabaseLifecyclePhase.ready) {
      throw const PortableBackupException(
        PortableBackupFailure.persistenceUnavailable,
      );
    }
  }

  Future<void> _deleteSidecars(String path) async {
    for (final suffix in const ['-wal', '-shm', '-journal', '-mj']) {
      final file = File('$path$suffix');
      if (await file.exists()) await file.delete();
    }
  }
}
