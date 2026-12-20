import 'package:drift/drift.dart';

@DataClassName('MessageCategoryRow')
class MessageCategories extends Table {
  @override
  String get tableName => 'message_categories';

  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(name)) BETWEEN 1 AND 40)',
    'UNIQUE (name COLLATE NOCASE)',
  ];
}

@DataClassName('PersonalMessageRow')
@TableIndex(
  name: 'idx_personal_messages_status_modified',
  columns: {#statusCode, #modifiedAtMicros},
)
@TableIndex(name: 'idx_personal_messages_occasion', columns: {#occasionId})
class PersonalMessages extends Table {
  @override
  String get tableName => 'personal_messages';

  TextColumn get id => text()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();
  TextColumn get categoryId => text()();
  TextColumn get categoryName => text()();
  TextColumn get privateNote => text().nullable()();
  TextColumn get occasionId => text().nullable()();
  TextColumn get statusCode => text()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();
  IntColumn get sentAtMicros => integer().nullable()();
  TextColumn get archivedFromStatusCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (title IS NULL OR length(trim(title)) > 0)',
    'CHECK (length(category_id) > 0 AND length(trim(category_name)) > 0)',
    'CHECK (occasion_id IS NULL OR length(occasion_id) = 36)',
    "CHECK (status_code IN ('draft', 'saved', 'archived'))",
    'CHECK (modified_at_micros >= created_at_micros)',
    "CHECK (status_code <> 'saved' OR length(trim(body)) > 0)",
    "CHECK (archived_from_status_code IS NULL OR archived_from_status_code IN ('draft', 'saved'))",
  ];
}
