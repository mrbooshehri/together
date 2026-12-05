import 'package:drift/drift.dart';

import 'activity_action_tables.dart';
import 'care_idea_tables.dart';
import 'database_lifecycle.dart';

part 'together_foundation_database.g.dart';

/// Existing version-1 foundation databases migrate transactionally to the
/// first feature schema. New personal-data storage remains gate-controlled.
const foundationSchemaVersion = 3;

/// The metadata table itself keeps its original format while user_version
/// tracks later application schema revisions.
const foundationMetadataFormatVersion = 1;

@DriftDatabase(
  tables: [
    StorageMetadata,
    ActivityDefinitions,
    ActivityContexts,
    RecordedActions,
    ActivitySnapshots,
    PartnerPreferences,
    PartnerPreferenceContexts,
    CycleConsentEvents,
    CycleRecords,
    CycleTrackingSettings,
    CareInventoryItems,
    SavedIdeas,
  ],
)
final class TogetherFoundationDatabase extends _$TogetherFoundationDatabase
    implements ManagedDatabase {
  TogetherFoundationDatabase(super.executor);

  @override
  int get schemaVersion => foundationSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await transaction(() async {
        await migrator.createAll();
        await customStatement(
          'INSERT INTO storage_metadata(singleton, format_version) VALUES (1, 1)',
        );
        await _createActivityContextTriggers();
        await _createCareIdeaTriggers();
        await customStatement('PRAGMA user_version = $foundationSchemaVersion');
      });
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 1 || from >= to || to != foundationSchemaVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
        );
      }

      // Drift does not wrap upgrade callbacks in a transaction. Keep all
      // domain tables, indexes, guards and the version transition atomic.
      await transaction(() async {
        if (from <= 1) {
          await _createVersionTwoSchema(migrator);
        }
        if (from <= 2) {
          await _createVersionThreeSchema(migrator);
        }
        await customStatement('PRAGMA user_version = $foundationSchemaVersion');
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      final foreignKeys = await customSelect('PRAGMA foreign_keys').getSingle();
      if (foreignKeys.read<int>('foreign_keys') != 1) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.engineUnavailable,
        );
      }
      final result = await customSelect(
        'SELECT format_version FROM storage_metadata WHERE singleton = 1',
      ).get();
      if (result.length != 1 ||
          result.single.read<int>('format_version') !=
              foundationMetadataFormatVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
      }
    },
  );

  Future<void> _createActivityContextTriggers() async {
    await customStatement('''
      CREATE TRIGGER activity_context_any_time_insert_guard
      BEFORE INSERT ON activity_contexts
      WHEN NEW.context_code = 'care.any_time'
       AND EXISTS (
         SELECT 1 FROM activity_contexts
         WHERE activity_id = NEW.activity_id
           AND context_code <> 'care.any_time'
       )
      BEGIN
        SELECT RAISE(ABORT, 'activity_context_any_time_conflict');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER activity_context_specific_insert_guard
      BEFORE INSERT ON activity_contexts
      WHEN NEW.context_code <> 'care.any_time'
       AND EXISTS (
         SELECT 1 FROM activity_contexts
         WHERE activity_id = NEW.activity_id
           AND context_code = 'care.any_time'
       )
      BEGIN
        SELECT RAISE(ABORT, 'activity_context_any_time_conflict');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER activity_snapshot_immutable_update_guard
      BEFORE UPDATE ON activity_snapshots
      BEGIN
        SELECT RAISE(ABORT, 'activity_snapshot_immutable');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER activity_snapshot_requires_action_guard
      BEFORE DELETE ON activity_snapshots
      WHEN EXISTS (
        SELECT 1 FROM recorded_actions WHERE id = OLD.action_id
      )
      BEGIN
        SELECT RAISE(ABORT, 'activity_snapshot_requires_action');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER recorded_action_immutable_update_guard
      BEFORE UPDATE ON recorded_actions
      BEGIN
        SELECT RAISE(ABORT, 'recorded_action_immutable');
      END
    ''');
  }

  Future<void> _createVersionTwoSchema(Migrator migrator) async {
    await migrator.createTable(activityDefinitions);
    await migrator.createTable(activityContexts);
    await migrator.createTable(recordedActions);
    await migrator.createTable(activitySnapshots);
    await migrator.createIndex(idxActivityDefinitionsCategory);
    await migrator.createIndex(idxActivityContextsContext);
    await migrator.createIndex(idxRecordedActionsLocalDateCategory);
    await migrator.createIndex(idxRecordedActionsActivity);
    await _createActivityContextTriggers();
  }

  Future<void> _createVersionThreeSchema(Migrator migrator) async {
    await migrator.createTable(partnerPreferences);
    await migrator.createTable(partnerPreferenceContexts);
    await migrator.createTable(cycleConsentEvents);
    await migrator.createTable(cycleRecords);
    await migrator.createTable(cycleTrackingSettings);
    await migrator.createTable(careInventoryItems);
    await migrator.createTable(savedIdeas);
    await migrator.createIndex(idxPartnerPreferencesCategoryType);
    await migrator.createIndex(idxPartnerPreferencesExpiry);
    await migrator.createIndex(idxPartnerPreferenceContextsContext);
    await migrator.createIndex(idxCycleConsentEventsOccurred);
    await migrator.createIndex(idxCycleRecordsStartDate);
    await migrator.createIndex(idxCareInventoryCategory);
    await migrator.createIndex(idxCareInventoryExpiry);
    await migrator.createIndex(idxSavedIdeasType);
    await migrator.createIndex(idxSavedIdeasCategory);
    await _createCareIdeaTriggers();
  }

  Future<void> _createCareIdeaTriggers() async {
    await customStatement('''
      CREATE TRIGGER partner_preference_any_time_insert_guard
      BEFORE INSERT ON partner_preference_contexts
      WHEN (NEW.context_code = 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code <> 'care.any_time'
      )) OR (NEW.context_code <> 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code = 'care.any_time'
      ))
      BEGIN SELECT RAISE(ABORT, 'partner_preference_any_time_conflict'); END
    ''');
    await customStatement('''
      CREATE TRIGGER partner_preference_any_time_update_guard
      BEFORE UPDATE ON partner_preference_contexts
      WHEN (NEW.context_code = 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code <> 'care.any_time'
      )) OR (NEW.context_code <> 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code = 'care.any_time'
      ))
      BEGIN SELECT RAISE(ABORT, 'partner_preference_any_time_conflict'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_consent_sequence_guard
      BEFORE INSERT ON cycle_consent_events
      WHEN NEW.sequence <> COALESCE((SELECT MAX(sequence) + 1 FROM cycle_consent_events), 0)
      BEGIN SELECT RAISE(ABORT, 'cycle_consent_sequence_not_monotonic'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_consent_immutable_update_guard
      BEFORE UPDATE ON cycle_consent_events
      BEGIN SELECT RAISE(ABORT, 'cycle_consent_events_are_append_only'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_record_nonoverlap_insert_guard
      BEFORE INSERT ON cycle_records
      WHEN EXISTS (
        SELECT 1 FROM cycle_records existing
        WHERE existing.id <> NEW.id
          AND (NEW.end_date IS NULL OR existing.start_date <= NEW.end_date)
          AND (existing.end_date IS NULL OR NEW.start_date <= existing.end_date)
      )
      BEGIN SELECT RAISE(ABORT, 'cycle_records_overlap'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_record_nonoverlap_update_guard
      BEFORE UPDATE ON cycle_records
      WHEN EXISTS (
        SELECT 1 FROM cycle_records existing
        WHERE existing.id <> OLD.id
          AND (NEW.end_date IS NULL OR existing.start_date <= NEW.end_date)
          AND (existing.end_date IS NULL OR NEW.start_date <= existing.end_date)
      )
      BEGIN SELECT RAISE(ABORT, 'cycle_records_overlap'); END
    ''');
  }
}

/// Validates `PRAGMA user_version` before Drift can run any migration.
void validateExistingSchemaVersion(int version) {
  if (version > foundationSchemaVersion) {
    throw const DatabaseOpenException(
      DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
    );
  }
  if (version < 1) {
    throw const DatabaseOpenException(
      DatabaseLifecycleFailureCode.inconsistentStorage,
    );
  }
}
