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

/// Encrypted metadata for a reminder linked to an authored message. The
/// message body and title are intentionally not copied into this row.
@DataClassName('MessageReminderRow')
@TableIndex(name: 'idx_message_reminders_message', columns: {#messageId})
class MessageReminders extends Table {
  @override
  String get tableName => 'message_reminders';

  TextColumn get id => text()();
  TextColumn get messageId =>
      text().references(PersonalMessages, #id, onDelete: KeyAction.cascade)();
  TextColumn get scheduleKindCode => text()();
  TextColumn get localDate => text().nullable()();
  TextColumn get occasionId => text().nullable()();
  IntColumn get offsetDays => integer().nullable()();
  TextColumn get localTime => text()();
  TextColumn get timeZoneId => text()();
  TextColumn get statusCode => text()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36 AND length(message_id) = 36)',
    "CHECK (schedule_kind_code IN ('specificDate', 'occasionRelative'))",
    "CHECK (status_code IN ('active', 'paused', 'suspended', 'cancelled', 'completed'))",
    'CHECK (modified_at_micros >= created_at_micros)',
    "CHECK ((schedule_kind_code = 'specificDate' AND local_date IS NOT NULL AND occasion_id IS NULL AND offset_days IS NULL) OR (schedule_kind_code = 'occasionRelative' AND local_date IS NULL AND occasion_id IS NOT NULL AND offset_days IN (0, 1, 3, 7)))",
  ];
}

/// Durable reconciliation state for the shared scheduler. `reminder_id`
/// references the message reminder identity and never stores message content.
@DataClassName('MessageReminderOccurrenceRow')
@TableIndex(
  name: 'idx_message_reminder_occurrences_date',
  columns: {#recurrenceDate, #reminderId},
)
class MessageReminderOccurrences extends Table {
  @override
  String get tableName => 'message_reminder_occurrences';

  TextColumn get id => text()();
  TextColumn get reminderId =>
      text().references(MessageReminders, #id, onDelete: KeyAction.cascade)();
  TextColumn get recurrenceDate => text()();
  TextColumn get decisionJson => text().nullable()();
  IntColumn get notificationId => integer().nullable()();
  TextColumn get deliveryStateCode => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36 AND length(reminder_id) = 36)',
    "CHECK (delivery_state_code IN ('pending', 'scheduled', 'delivered', 'cancelled', 'failed'))",
    'CHECK (notification_id IS NULL OR notification_id BETWEEN 1 AND 2147483647)',
    'UNIQUE (reminder_id, recurrence_date)',
  ];
}
