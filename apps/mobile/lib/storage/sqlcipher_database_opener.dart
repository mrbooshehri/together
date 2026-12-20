import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:ffi/ffi.dart' as native_memory;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'database_lifecycle.dart';
import 'sqlcipher_runtime.dart';
import 'together_foundation_database.dart';

typedef _Sqlite3KeyNative = Int32 Function(
  Pointer<Void> database,
  Pointer<Void> key,
  Int32 keyLength,
);
typedef _Sqlite3KeyDart = int Function(
  Pointer<Void> database,
  Pointer<Void> key,
  int keyLength,
);
typedef _Sqlite3KeyV2Native = Int32 Function(
  Pointer<Void> database,
  Pointer<Char> schema,
  Pointer<Void> key,
  Int32 keyLength,
);
typedef _Sqlite3KeyV2Dart = int Function(
  Pointer<Void> database,
  Pointer<Char> schema,
  Pointer<Void> key,
  int keyLength,
);

/// File-backed Drift opener that accepts only the pinned Android SQLCipher
/// engine and applies a raw 256-bit key before any schema statement.
final class SqlCipherDatabaseOpener implements EncryptedDatabaseOpener {
  static const _backupMagic = <int>[
    0x54,
    0x47,
    0x42,
    0x4b,
    0x0d,
    0x0a,
    0x1a,
    0x0a,
  ];
  static const _backupFormatVersion = 1;
  static const _maximumBackupBytes = 128 * 1024 * 1024;

  @override
  Future<void> verifyEngine() async {
    try {
      verifyInstalledSqlCipher();
      _loadSqlite3Key();
    } on Object catch (error) {
      throw DatabaseOpenException(
        DatabaseLifecycleFailureCode.engineUnavailable,
        error,
      );
    }
  }

  @override
  Future<ManagedDatabase> initializeFresh(DatabaseKeyLease lease) =>
      _open(lease, fresh: true);

  @override
  Future<ManagedDatabase> openExisting(DatabaseKeyLease lease) =>
      _open(lease, fresh: false);

  Future<TogetherFoundationDatabase> _open(
    DatabaseKeyLease lease, {
    required bool fresh,
  }) async {
    if (!Platform.isAndroid) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.engineUnavailable,
      );
    }

    final file = File(lease.databasePath);
    await _recoverInterruptedReplacement(file);
    if (fresh && await _hasDatabaseArtifacts(file)) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
    if (!fresh && !await file.exists()) {
      // This guard is repeated in SQLite's open flags below. It rejects before
      // invoking a file opener and ensures existing-mode can never create.
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }

    sqlite.Database? raw;
    TogetherFoundationDatabase? drift;
    try {
      raw = sqlite.sqlite3.open(
        file.path,
        mode: fresh
            ? sqlite.OpenMode.readWriteCreate
            : sqlite.OpenMode.readWrite,
      );
      lease.useKey((key) => _applyRawKey(raw!, key));

      // The encryption pragma and version queries are the first SQL statements
      // sent to this connection, and they run only after sqlite3_key succeeds.
      _verifyConnectionEngine(raw);
      if (fresh) {
        if (raw.userVersion != 0 || _hasUserSchema(raw)) {
          throw const DatabaseOpenException(
            DatabaseLifecycleFailureCode.inconsistentStorage,
          );
        }
      } else {
        validateExistingSchemaVersion(raw.userVersion);
        _verifyFoundationMarker(raw);
        _verifyIntegrity(raw);
      }
      _configureConnection(raw);

      drift = TogetherFoundationDatabase(
        NativeDatabase.opened(
          raw,
          logStatements: false,
          enableMigrations: true,
        ),
      );
      raw = null; // ownership transferred to Drift

      // The first query starts the versioned migration lifecycle.
      await drift.customSelect('PRAGMA user_version').getSingle();
      await _verifyDriftFoundation(drift);
      await _verifyEncryptedHeader(file);
      await _removeCommittedReplacement(file);
      return drift;
    } on DatabaseOpenException {
      await drift?.close();
      raw?.close();
      await _restorePreviousDatabase(file);
      rethrow;
    } on Object catch (error) {
      await drift?.close();
      raw?.close();
      await _restorePreviousDatabase(file);
      throw DatabaseOpenException(
        DatabaseLifecycleFailureCode.databaseOpenFailed,
        error,
      );
    }
  }

  /// Creates a portable archive by exporting directly from the encrypted
  /// source into a SQLCipher database protected by SQLCipher's passphrase KDF.
  /// No plaintext database file is created.
  Future<Uint8List> createPortableBackup(
    DatabaseKeyLease lease,
    String passphrase,
    String outputPath,
  ) async {
    _validateBackupPassphrase(passphrase);
    final file = File(lease.databasePath);
    if (!await file.exists()) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
    final backupTarget = File(outputPath);
    if (await backupTarget.exists()) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
    await backupTarget.create(exclusive: true);
    final raw = sqlite.sqlite3.open(file.path, mode: sqlite.OpenMode.readWrite);
    try {
      lease.useKey((key) => _applyRawKey(raw, key));
      _verifyConnectionEngine(raw);
      _verifyFoundationMarker(raw);
      _verifyIntegrity(raw);
      final escapedPath = _quoteSql(filePath: outputPath);
      raw.execute("ATTACH DATABASE '$escapedPath' AS together_backup");
      final passphraseBytes = Uint8List.fromList(utf8.encode(passphrase));
      try {
        _applyAttachedKey(raw, 'together_backup', passphraseBytes);
        raw.select("SELECT sqlcipher_export('together_backup')");
        raw.execute(
          'PRAGMA together_backup.user_version = $foundationSchemaVersion',
        );
        raw.execute('DETACH DATABASE together_backup');
      } on Object {
        try {
          raw.execute('DETACH DATABASE together_backup');
        } on Object {
          // Closing the connection below releases a failed attachment.
        }
        rethrow;
      } finally {
        passphraseBytes.fillRange(0, passphraseBytes.length, 0);
      }
    } finally {
      raw.close();
    }

    final encryptedFile = File(outputPath);
    if (await encryptedFile.length() > _maximumBackupBytes - 20) {
      await encryptedFile.delete();
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.databaseOpenFailed,
      );
    }
    final encryptedBytes = await encryptedFile.readAsBytes();
    final archive = Uint8List(20 + encryptedBytes.length);
    archive.setRange(0, 8, _backupMagic);
    final header = ByteData.sublistView(archive);
    header.setUint16(8, _backupFormatVersion, Endian.big);
    header.setUint16(10, 0, Endian.big);
    header.setUint32(12, foundationSchemaVersion, Endian.big);
    header.setUint32(16, encryptedBytes.length, Endian.big);
    archive.setRange(20, archive.length, encryptedBytes);
    encryptedBytes.fillRange(0, encryptedBytes.length, 0);
    await File(outputPath).delete();
    return archive;
  }

  /// Validates a passphrase-protected archive, then re-encrypts it directly
  /// into a staged database under this device's existing database key.
  /// The caller must atomically install the validated staged database.
  Future<void> stagePortableRestore(
    Uint8List archive,
    String passphrase,
    DatabaseKeyLease lease,
    String stagedPath,
    String archiveDatabasePath,
  ) async {
    _validateBackupPassphrase(passphrase);
    final payload = _readBackupPayload(archive);
    await File(archiveDatabasePath).writeAsBytes(payload, flush: true);
    payload.fillRange(0, payload.length, 0);
    final restoredTarget = File(stagedPath);
    if (await restoredTarget.exists()) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
    await restoredTarget.create(exclusive: true);
    final source = sqlite.sqlite3.open(
      archiveDatabasePath,
      mode: sqlite.OpenMode.readWrite,
    );
    try {
      final passphraseBytes = Uint8List.fromList(utf8.encode(passphrase));
      try {
        _applyKey(source, passphraseBytes);
      } finally {
        passphraseBytes.fillRange(0, passphraseBytes.length, 0);
      }
      _verifyConnectionEngine(source);
      _verifyIntegrity(source);
      if (source.userVersion != foundationSchemaVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
        );
      }
      final escapedPath = _quoteSql(filePath: stagedPath);
      source.execute("ATTACH DATABASE '$escapedPath' AS together_restored");
      try {
        lease.useKey(
          (key) => _applyAttachedKey(source, 'together_restored', key),
        );
        source.select("SELECT sqlcipher_export('together_restored')");
        // Historical Cycle records remain available under existing consent
        // rules, but restoring an archive never reactivates tracking or
        // estimates and always restores concealment.
        source.execute(
          'UPDATE together_restored.cycle_tracking_settings '
          'SET tracking_enabled = 0, estimates_enabled = 0, privacy_concealed = 1',
        );
        source.execute(
          'PRAGMA together_restored.user_version = $foundationSchemaVersion',
        );
        source.execute('DETACH DATABASE together_restored');
      } on Object {
        try {
          source.execute('DETACH DATABASE together_restored');
        } on Object {
          // Closing releases an attachment after any export error.
        }
        rethrow;
      }
    } finally {
      source.close();
      final sourceFile = File(archiveDatabasePath);
      if (await sourceFile.exists()) await sourceFile.delete();
    }

    final stagedKey = lease.useKey(Uint8List.fromList);
    final stagedLease = DatabaseKeyLease(
      key: stagedKey,
      databasePath: stagedPath,
    );
    stagedKey.fillRange(0, stagedKey.length, 0);
    try {
      final staged = await openExisting(stagedLease);
      await staged.close();
    } finally {
      stagedLease.close();
    }
  }

  /// Atomically swaps a fully validated database into place while retaining
  /// the previous encrypted database until the next successful open.
  Future<void> installStagedRestore(
    String databasePath,
    String stagedPath,
  ) async {
    final current = File(databasePath);
    final staged = File(stagedPath);
    final previous = File('$databasePath.restore-old');
    if (!await current.exists() ||
        !await staged.exists() ||
        await previous.exists()) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
    for (final suffix in const ['-wal', '-shm', '-journal', '-mj']) {
      if (await File('${current.path}$suffix').exists() ||
          await File('${staged.path}$suffix').exists()) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
      }
    }
    await current.rename(previous.path);
    try {
      await staged.rename(current.path);
    } on Object {
      if (!await current.exists() && await previous.exists()) {
        await previous.rename(current.path);
      }
      rethrow;
    }
  }

  Future<void> _recoverInterruptedReplacement(File current) async {
    final previous = File('${current.path}.restore-old');
    if (await previous.exists() && !await current.exists()) {
      await previous.rename(current.path);
    }
  }

  Future<void> _restorePreviousDatabase(File current) async {
    final previous = File('${current.path}.restore-old');
    if (await previous.exists()) {
      if (await current.exists()) await current.delete();
      await previous.rename(current.path);
    }
  }

  Future<void> _removeCommittedReplacement(File current) async {
    final previous = File('${current.path}.restore-old');
    await _removeOrphanedBackupArtifacts(current);
    if (await previous.exists()) await previous.delete();
  }

  Future<void> _removeOrphanedBackupArtifacts(File current) async {
    final directRoots = <File>[
      File('${current.path}.restore-new'),
      File('${current.path}.restore-preview'),
    ];
    for (final root in directRoots) {
      await _deleteDatabaseArtifactSet(root);
    }

    const temporarySuffixes = [
      '.portable-',
      '.restore-source-',
      '.restore-preview-source-',
    ];
    await for (final entity in current.parent.list(followLinks: false)) {
      if (entity is File &&
          temporarySuffixes.any(
            (suffix) => entity.path.startsWith('${current.path}$suffix'),
          )) {
        await _deleteDatabaseArtifactSet(entity);
      }
    }
  }

  Future<void> _deleteDatabaseArtifactSet(File root) async {
    for (final suffix in const ['', '-wal', '-shm', '-journal', '-mj']) {
      final artifact = File('${root.path}$suffix');
      if (await artifact.exists()) await artifact.delete();
    }
  }

  Uint8List _readBackupPayload(Uint8List archive) {
    if (archive.length < 20 ||
        !_startsWith(archive, _backupMagic) ||
        ByteData.sublistView(archive).getUint16(8, Endian.big) !=
            _backupFormatVersion ||
        ByteData.sublistView(archive).getUint16(10, Endian.big) != 0) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
      );
    }
    final data = ByteData.sublistView(archive);
    final schema = data.getUint32(12, Endian.big);
    final length = data.getUint32(16, Endian.big);
    if (schema != foundationSchemaVersion ||
        length != archive.length - 20 ||
        archive.length > _maximumBackupBytes) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
      );
    }
    return Uint8List.fromList(archive.sublist(20));
  }

  void _validateBackupPassphrase(String passphrase) {
    if (passphrase.runes.length < 12 ||
        passphrase.runes.length > 1024 ||
        passphrase.contains('\u0000')) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.authorizationRequired,
      );
    }
  }

  String _quoteSql({required String filePath}) =>
      filePath.replaceAll("'", "''");

  Future<bool> _hasDatabaseArtifacts(File database) async {
    final paths = <String>[
      database.path,
      '${database.path}-wal',
      '${database.path}-shm',
      '${database.path}-journal',
      '${database.path}-mj',
      '${database.path}.restore-old',
      '${database.path}.restore-new',
      '${database.path}.restore-preview',
    ];
    for (final path in paths) {
      if (await File(path).exists()) return true;
    }
    return false;
  }

  void _applyRawKey(sqlite.Database database, Uint8List key) {
    if (key.length != 32) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.keyUnavailable,
      );
    }

    _applyKey(database, key);
  }

  void _applyKey(sqlite.Database database, Uint8List key) {
    if (key.isEmpty || key.length > 4096) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.keyUnavailable,
      );
    }
    final pointer = native_memory.malloc<Uint8>(key.length);
    try {
      final nativeKey = pointer.asTypedList(key.length);
      nativeKey.setAll(0, key);
      final result = _loadSqlite3Key()(
        database.handle.cast<Void>(),
        pointer.cast<Void>(),
        key.length,
      );
      if (result != 0) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.keyUnavailable,
        );
      }
    } finally {
      pointer.asTypedList(key.length).fillRange(0, key.length, 0);
      native_memory.malloc.free(pointer);
    }
  }

  void _applyAttachedKey(
    sqlite.Database database,
    String schema,
    Uint8List key,
  ) {
    if (key.isEmpty || key.length > 4096) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.keyUnavailable,
      );
    }
    final schemaBytes = Uint8List.fromList(utf8.encode(schema));
    final schemaPointer = native_memory.malloc<Uint8>(schemaBytes.length + 1);
    final keyPointer = native_memory.malloc<Uint8>(key.length);
    try {
      schemaPointer.asTypedList(schemaBytes.length + 1)
        ..setRange(0, schemaBytes.length, schemaBytes)
        ..[schemaBytes.length] = 0;
      keyPointer.asTypedList(key.length).setAll(0, key);
      final result =
          DynamicLibrary.open(sqlCipherAndroidLibraryName)
              .lookupFunction<_Sqlite3KeyV2Native, _Sqlite3KeyV2Dart>(
                'sqlite3_key_v2',
              )(
            database.handle.cast<Void>(),
            schemaPointer.cast<Char>(),
            keyPointer.cast<Void>(),
            key.length,
          );
      if (result != 0) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.keyUnavailable,
        );
      }
    } finally {
      keyPointer.asTypedList(key.length).fillRange(0, key.length, 0);
      native_memory.malloc.free(keyPointer);
      native_memory.malloc.free(schemaPointer);
      schemaBytes.fillRange(0, schemaBytes.length, 0);
    }
  }

  _Sqlite3KeyDart _loadSqlite3Key() =>
      DynamicLibrary.open(sqlCipherAndroidLibraryName)
          .lookupFunction<_Sqlite3KeyNative, _Sqlite3KeyDart>('sqlite3_key');

  void _verifyConnectionEngine(sqlite.Database database) {
    final rows = database.select('PRAGMA cipher_version');
    final version = rows.isEmpty ? null : rows.first.values.first?.toString();
    if (version == null ||
        (!version.startsWith('$expectedSqlCipherVersion ') &&
            version != expectedSqlCipherVersion)) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.engineUnavailable,
      );
    }
  }

  bool _hasUserSchema(sqlite.Database database) {
    final tables = database.select('''
      SELECT name FROM sqlite_schema
      WHERE type IN ('table', 'index', 'view', 'trigger')
        AND name NOT LIKE 'sqlite_%'
    ''');
    return tables.isNotEmpty;
  }

  void _verifyFoundationMarker(sqlite.Database database) {
    try {
      final rows = database.select(
        'SELECT format_version FROM storage_metadata WHERE singleton = 1',
      );
      if (rows.length != 1 ||
          rows.single.values.first != foundationMetadataFormatVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
      }
    } on DatabaseOpenException {
      rethrow;
    } on Object catch (error) {
      throw DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
        error,
      );
    }
  }

  void _verifyIntegrity(sqlite.Database database) {
    final rows = database.select('PRAGMA integrity_check');
    if (rows.isEmpty || rows.any((row) => row.values.first != 'ok')) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
  }

  void _configureConnection(sqlite.Database database) {
    database.execute('PRAGMA foreign_keys = ON');
    database.execute('PRAGMA temp_store = MEMORY');
    database.execute('PRAGMA synchronous = FULL');
    database.execute('PRAGMA secure_delete = ON');
    final journalMode = database
        .select('PRAGMA journal_mode = WAL')
        .first
        .values
        .first
        ?.toString()
        .toLowerCase();
    final tempStore = database.select('PRAGMA temp_store').first.values.first;
    final synchronous = database
        .select('PRAGMA synchronous')
        .first
        .values
        .first;
    final foreignKeys = database
        .select('PRAGMA foreign_keys')
        .first
        .values
        .first;
    final secureDelete = database
        .select('PRAGMA secure_delete')
        .first
        .values
        .first;
    if (journalMode != 'wal' ||
        tempStore != 2 ||
        synchronous != 2 ||
        foreignKeys != 1 ||
        secureDelete != 1) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.engineUnavailable,
      );
    }
  }

  Future<void> _verifyDriftFoundation(
    TogetherFoundationDatabase database,
  ) async {
    final rows = await database
        .customSelect(
          'SELECT format_version FROM storage_metadata WHERE singleton = 1',
        )
        .get();
    if (rows.length != 1 ||
        rows.single.read<int>('format_version') !=
            foundationMetadataFormatVersion) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.inconsistentStorage,
      );
    }
  }

  Future<void> _verifyEncryptedHeader(File file) async {
    final bytes = await file
        .openRead(0, 16)
        .fold<List<int>>(<int>[], (result, chunk) => result..addAll(chunk));
    const plaintextHeader = <int>[
      83,
      81,
      76,
      105,
      116,
      101,
      32,
      102,
      111,
      114,
      109,
      97,
      116,
      32,
      51,
      0,
    ];
    if (bytes.length < plaintextHeader.length ||
        _startsWith(bytes, plaintextHeader)) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.engineUnavailable,
      );
    }
  }

  bool _startsWith(List<int> value, List<int> prefix) {
    for (var index = 0; index < prefix.length; index++) {
      if (value[index] != prefix[index]) return false;
    }
    return true;
  }
}
