import 'package:sqlite3/sqlite3.dart' as sqlite;

const expectedSqlCipherVersion = '4.21.0';
const expectedSqliteVersion = '3.54.1';
const sqlCipherAndroidLibraryName = 'libsqlcipher.so';

class SqlCipherEngineUnavailable implements Exception {
  const SqlCipherEngineUnavailable(this.message);

  final String message;

  @override
  String toString() => 'SqlCipherEngineUnavailable: $message';
}

class SqlCipherEngineInfo {
  const SqlCipherEngineInfo({
    required this.cipherVersion,
    required this.sqliteVersion,
  });

  final String cipherVersion;
  final String sqliteVersion;
}

typedef SqlCipherMetadataReader =
    ({String? cipherVersion, String? sqliteVersion}) Function();

/// Checks that the loaded native library is the evaluated SQLCipher build.
///
/// This opens an in-memory probe only. It never creates or opens a file-backed
/// database. Call it before any future database initialization as well as at
/// Android process startup.
SqlCipherEngineInfo verifyInstalledSqlCipher() {
  sqlite.Database? probe;
  try {
    return verifySqlCipherEngine(() {
      probe = sqlite.sqlite3.openInMemory();
      final cipherRows = probe!.select('PRAGMA cipher_version;');
      final cipherVersion = cipherRows.isEmpty
          ? null
          : cipherRows.first.values.first?.toString();
      final sqliteVersion = probe!
          .select('SELECT sqlite_version();')
          .first
          .values
          .first
          ?.toString();
      return (cipherVersion: cipherVersion, sqliteVersion: sqliteVersion);
    });
  } finally {
    probe?.close();
  }
}

/// Converts native-loader errors and incompatible metadata into a fail-closed
/// result with a useful diagnostic, without opening a file-backed database.
SqlCipherEngineInfo verifySqlCipherEngine(
  SqlCipherMetadataReader readMetadata,
) {
  try {
    final metadata = readMetadata();
    return validateSqlCipherEngineMetadata(
      cipherVersion: metadata.cipherVersion,
      sqliteVersion: metadata.sqliteVersion,
    );
  } on SqlCipherEngineUnavailable {
    rethrow;
  } catch (error) {
    throw SqlCipherEngineUnavailable(
      'Could not load and inspect $sqlCipherAndroidLibraryName. '
      'The Android native build must provide the verified SQLCipher library; '
      'SQLite fallback is disabled. Build with '
      'TOGETHER_SQLCIPHER_INPUTS_DIR configured. Cause: $error',
    );
  }
}

/// Validates native engine metadata without opening a file-backed database.
SqlCipherEngineInfo validateSqlCipherEngineMetadata({
  required String? cipherVersion,
  required String? sqliteVersion,
}) {
  if (cipherVersion == null || cipherVersion.isEmpty) {
    throw const SqlCipherEngineUnavailable(
      'SQLCipher cipher_version is unavailable. Refusing ordinary SQLite; '
      'expected $expectedSqlCipherVersion from $sqlCipherAndroidLibraryName.',
    );
  }
  if (cipherVersion != expectedSqlCipherVersion &&
      !cipherVersion.startsWith('$expectedSqlCipherVersion ')) {
    throw SqlCipherEngineUnavailable(
      'Unexpected SQLCipher version "$cipherVersion"; expected '
      '$expectedSqlCipherVersion.',
    );
  }
  if (sqliteVersion != expectedSqliteVersion) {
    throw SqlCipherEngineUnavailable(
      'Unexpected SQLite core version "$sqliteVersion"; expected '
      '$expectedSqliteVersion.',
    );
  }
  return SqlCipherEngineInfo(
    cipherVersion: cipherVersion,
    sqliteVersion: sqliteVersion!,
  );
}
