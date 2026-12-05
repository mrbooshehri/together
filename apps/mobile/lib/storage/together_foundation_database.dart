import 'package:drift/drift.dart';

import 'database_lifecycle.dart';

const foundationSchemaVersion = 1;

/// A deliberately small schema boundary. Domain tables are added with their
/// feature repositories in later milestones.
final class TogetherFoundationDatabase extends GeneratedDatabase
    implements ManagedDatabase {
  TogetherFoundationDatabase(super.executor);

  @override
  int get schemaVersion => foundationSchemaVersion;

  @override
  Iterable<TableInfo> get allTables => const <TableInfo>[];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.database.transaction(() async {
        await migrator.database.customStatement('''
          CREATE TABLE storage_metadata (
            singleton INTEGER NOT NULL PRIMARY KEY CHECK (singleton = 1),
            format_version INTEGER NOT NULL CHECK (format_version = 1)
          )
        ''');
        await migrator.database.customStatement(
          'INSERT INTO storage_metadata(singleton, format_version) VALUES (1, 1)',
        );
        // Commit schema contents and marker as one transaction. Drift writes
        // user_version after this callback succeeds; setting it here makes the
        // initial marker/schema state recover as a single transaction too.
        await migrator.database.customStatement(
          'PRAGMA user_version = $foundationSchemaVersion',
        );
      });
    },
    onUpgrade: (migrator, from, to) async {
      // No previous physical schema exists yet. Future version edges must be
      // introduced explicitly with their own transactional migration.
      if (from != foundationSchemaVersion || to <= from) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
        );
      }
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
      );
    },
    beforeOpen: (_) async {
      final result = await customSelect(
        'SELECT format_version FROM storage_metadata WHERE singleton = 1',
      ).get();
      if (result.length != 1 ||
          result.single.read<int>('format_version') !=
              foundationSchemaVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
      }
    },
  );
}

/// Validates `PRAGMA user_version` before Drift can run any migration.
void validateExistingSchemaVersion(int version) {
  if (version > foundationSchemaVersion) {
    throw const DatabaseOpenException(
      DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
    );
  }
  if (version < foundationSchemaVersion) {
    throw const DatabaseOpenException(
      DatabaseLifecycleFailureCode.inconsistentStorage,
    );
  }
}
