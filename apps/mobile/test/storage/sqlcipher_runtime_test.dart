import 'package:flutter_test/flutter_test.dart';
import 'package:together/storage/sqlcipher_runtime.dart';

void main() {
  group('SqlCipherRuntime', () {
    test('fails closed when the native library cannot be loaded', () {
      expect(
        () => verifySqlCipherEngine(() => throw StateError('dlopen failed')),
        throwsA(
          isA<SqlCipherEngineUnavailable>().having(
            (error) => error.message,
            'message',
            contains('SQLite fallback is disabled'),
          ),
        ),
      );
    });

    test('accepts the pinned SQLCipher and SQLite versions', () {
      final result = validateSqlCipherEngineMetadata(
        cipherVersion: '4.21.0 community',
        sqliteVersion: '3.54.1',
      );

      expect(result.cipherVersion, '4.21.0 community');
      expect(result.sqliteVersion, '3.54.1');
    });

    test('rejects ordinary SQLite without cipher support', () {
      expect(
        () => validateSqlCipherEngineMetadata(
          cipherVersion: null,
          sqliteVersion: '3.54.1',
        ),
        throwsA(isA<SqlCipherEngineUnavailable>()),
      );
    });

    test('rejects an unexpected SQLCipher version', () {
      expect(
        () => validateSqlCipherEngineMetadata(
          cipherVersion: '4.20.0 community',
          sqliteVersion: '3.54.1',
        ),
        throwsA(isA<SqlCipherEngineUnavailable>()),
      );
    });

    test('rejects an unexpected SQLite version', () {
      expect(
        () => validateSqlCipherEngineMetadata(
          cipherVersion: '4.21.0 community',
          sqliteVersion: '3.53.0',
        ),
        throwsA(isA<SqlCipherEngineUnavailable>()),
      );
    });
  });
}
