import 'package:drift/drift.dart';

@DataClassName('PersonalGoalRow')
@TableIndex(
  name: 'idx_personal_goals_status_category',
  columns: {#statusCode, #categoryCode},
)
@TableIndex(name: 'idx_personal_goals_frequency', columns: {#frequencyCode})
class PersonalGoals extends Table {
  @override
  String get tableName => 'personal_goals';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get categoryCode => text().nullable()();
  IntColumn get targetCount => integer()();
  TextColumn get frequencyCode => text()();
  TextColumn get statusCode => text()();
  IntColumn get createdAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (category_code IS NULL OR length(category_code) > 0)',
    'CHECK (target_count > 0)',
    'CHECK (frequency_code IN (\'weekly\', \'monthly\'))',
    'CHECK (status_code IN (\'active\', \'paused\'))',
    'CHECK (length(payload_json) > 0)',
  ];
}
