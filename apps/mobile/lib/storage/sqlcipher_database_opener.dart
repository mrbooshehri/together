import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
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

/// File-backed Drift opener that accepts only the pinned Android SQLCipher
/// engine and applies a raw 256-bit key before any schema statement.
final class SqlCipherDatabaseOpener implements EncryptedDatabaseOpener {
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
      return drift;
    } on DatabaseOpenException {
      await drift?.close();
      raw?.close();
      rethrow;
    } on Object catch (error) {
      await drift?.close();
      raw?.close();
      throw DatabaseOpenException(
        DatabaseLifecycleFailureCode.databaseOpenFailed,
        error,
      );
    }
  }

  Future<bool> _hasDatabaseArtifacts(File database) async {
    final paths = <String>[
      database.path,
      '${database.path}-wal',
      '${database.path}-shm',
      '${database.path}-journal',
      '${database.path}-mj',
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
