import 'package:flutter_test/flutter_test.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  test(
    'future schema versions are rejected without selecting a destructive path',
    () {
      expect(
        () => validateExistingSchemaVersion(foundationSchemaVersion + 1),
        throwsA(
          isA<DatabaseOpenException>().having(
            (error) => error.failureCode,
            'failureCode',
            DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
          ),
        ),
      );
    },
  );

  test(
    'uninitialized or partial schema versions do not become fresh installs',
    () {
      expect(
        () => validateExistingSchemaVersion(0),
        throwsA(
          isA<DatabaseOpenException>().having(
            (error) => error.failureCode,
            'failureCode',
            DatabaseLifecycleFailureCode.inconsistentStorage,
          ),
        ),
      );
    },
  );

  test('the accepted foundation schema has an explicit migration edge', () {
    expect(() => validateExistingSchemaVersion(1), returnsNormally);
    expect(
      () => validateExistingSchemaVersion(foundationSchemaVersion),
      returnsNormally,
    );
  });
}
