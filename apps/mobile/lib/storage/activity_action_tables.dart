import 'package:drift/drift.dart';

@DataClassName('StorageMetadataRow')
class StorageMetadata extends Table {
  @override
  String get tableName => 'storage_metadata';

  IntColumn get singleton => integer()();
  IntColumn get formatVersion => integer()();

  @override
  Set<Column<Object>> get primaryKey => {singleton};

  @override
  List<String> get customConstraints => [
    'CHECK (singleton = 1)',
    'CHECK (format_version = 1)',
  ];
}

@DataClassName('ActivityDefinitionRow')
@TableIndex(name: 'idx_activity_definitions_category', columns: {#categoryCode})
@TableIndex(
  name: 'idx_activity_definitions_care_category',
  columns: {#careCategoryCode},
)
class ActivityDefinitions extends Table {
  @override
  String get tableName => 'activity_definitions';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get categoryCode => text()();
  TextColumn get careCategoryCode => text().nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get estimatedDurationMinutes => integer().nullable()();
  TextColumn get personalNotes => text().nullable()();
  BoolColumn get requiresPreparation => boolean()();
  TextColumn get preparationNotes => text().nullable()();
  BoolColumn get planningAvailable => boolean()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(name)) > 0)',
    'CHECK (length(category_code) > 0)',
    'CHECK (estimated_duration_minutes IS NULL OR estimated_duration_minutes > 0)',
    'CHECK (requires_preparation IN (0, 1))',
    'CHECK (requires_preparation = 1 OR preparation_notes IS NULL)',
    'CHECK (planning_available IN (0, 1))',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}

@DataClassName('ActivityContextRow')
@TableIndex(name: 'idx_activity_contexts_context', columns: {#contextCode})
class ActivityContexts extends Table {
  @override
  String get tableName => 'activity_contexts';

  TextColumn get activityId => text().references(
    ActivityDefinitions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get contextCode => text()();

  @override
  Set<Column<Object>> get primaryKey => {activityId, contextCode};

  @override
  List<String> get customConstraints => ['CHECK (length(context_code) > 0)'];
}

@DataClassName('RecordedActionRow')
@TableIndex(
  name: 'idx_recorded_actions_local_date_category',
  columns: {#originalLocalDate, #categoryCode},
)
@TableIndex(
  name: 'idx_recorded_actions_activity',
  columns: {#activityDefinitionId},
)
class RecordedActions extends Table {
  @override
  String get tableName => 'recorded_actions';

  TextColumn get id => text()();
  IntColumn get occurredAtMicros => integer()();
  TextColumn get originalLocalDate => text()();
  TextColumn get timeZoneId => text()();
  TextColumn get categoryCode => text()();
  TextColumn get originCode => text()();
  TextColumn get actionNotes => text().nullable()();

  /// Historical references intentionally have no FK to definitions, plans or
  /// reminders; those aggregates may be removed independently of this record.
  TextColumn get activityDefinitionId => text().nullable()();
  TextColumn get planStepId => text().nullable()();
  TextColumn get reminderOccurrenceId => text().nullable()();
  TextColumn get correctionOfId => text().nullable().references(
    RecordedActions,
    #id,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {correctionOfId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(original_local_date) = 10)',
    'CHECK (length(time_zone_id) > 0)',
    'CHECK (length(category_code) > 0)',
    'CHECK (origin_code IN (\'self_initiated\', \'suggested\', \'reminder\', \'planned\', \'unknown\'))',
    'CHECK (correction_of_id IS NULL OR correction_of_id <> id)',
  ];
}

@DataClassName('ActivitySnapshotRow')
class ActivitySnapshots extends Table {
  @override
  String get tableName => 'activity_snapshots';

  TextColumn get actionId =>
      text().references(RecordedActions, #id, onDelete: KeyAction.cascade)();
  IntColumn get formatVersion => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {actionId};

  @override
  List<String> get customConstraints => [
    'CHECK (format_version > 0)',
    'CHECK (length(payload_json) > 0)',
  ];
}
