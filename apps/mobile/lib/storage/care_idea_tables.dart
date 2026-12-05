import 'package:drift/drift.dart';

@DataClassName('PartnerPreferenceRow')
@TableIndex(
  name: 'idx_partner_preferences_category_type',
  columns: {#categoryCode, #typeCode},
)
@TableIndex(name: 'idx_partner_preferences_expiry', columns: {#expiresOn})
class PartnerPreferences extends Table {
  @override
  String get tableName => 'partner_preferences';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get typeCode => text()();
  TextColumn get categoryCode => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get expiresOn => text().nullable()();
  TextColumn get authoredByCode => text()();
  TextColumn get provenanceCode => text()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (type_code IN (\'like\', \'dislike\', \'boundary\'))',
    'CHECK (length(category_code) > 0)',
    'CHECK (expires_on IS NULL OR length(expires_on) = 10)',
    'CHECK (authored_by_code IN (\'user\', \'partner\', \'unknown\'))',
    'CHECK (provenance_code IN (\'explicit\', \'imported_with_consent\', \'unknown_legacy\'))',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}

@DataClassName('PartnerPreferenceContextRow')
@TableIndex(
  name: 'idx_partner_preference_contexts_context',
  columns: {#contextCode},
)
class PartnerPreferenceContexts extends Table {
  @override
  String get tableName => 'partner_preference_contexts';

  TextColumn get preferenceId =>
      text().references(PartnerPreferences, #id, onDelete: KeyAction.cascade)();
  TextColumn get contextCode => text()();

  @override
  Set<Column<Object>> get primaryKey => {preferenceId, contextCode};

  @override
  List<String> get customConstraints => ['CHECK (length(context_code) > 0)'];
}

@DataClassName('CycleConsentEventRow')
@TableIndex(
  name: 'idx_cycle_consent_events_occurred',
  columns: {#occurredAtMicros, #sequence},
)
class CycleConsentEvents extends Table {
  @override
  String get tableName => 'cycle_consent_events';

  TextColumn get id => text()();
  TextColumn get actionCode => text()();
  IntColumn get occurredAtMicros => integer()();
  IntColumn get sequence => integer()();
  TextColumn get consentVersion => text().nullable()();
  TextColumn get provenanceCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {sequence},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (action_code IN (\'granted\', \'withdrawn\'))',
    'CHECK (sequence >= 0)',
    'CHECK (action_code <> \'granted\' OR (length(trim(consent_version)) > 0 AND provenance_code IS NOT NULL))',
    'CHECK (provenance_code IS NULL OR provenance_code IN (\'explicit_agreement\', \'imported_documented\', \'unknown_legacy\'))',
    'CHECK (action_code <> \'withdrawn\' OR (consent_version IS NULL AND provenance_code IS NULL))',
  ];
}

@DataClassName('CycleRecordRow')
@TableIndex(name: 'idx_cycle_records_start_date', columns: {#startDate})
class CycleRecords extends Table {
  @override
  String get tableName => 'cycle_records';

  TextColumn get id => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get consentEventId => text().nullable().references(
    CycleConsentEvents,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(start_date) = 10)',
    'CHECK (end_date IS NULL OR (length(end_date) = 10 AND end_date >= start_date))',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}

@DataClassName('CycleTrackingSettingsRow')
class CycleTrackingSettings extends Table {
  @override
  String get tableName => 'cycle_tracking_settings';

  IntColumn get singleton => integer()();
  BoolColumn get trackingEnabled => boolean()();
  BoolColumn get estimatesEnabled => boolean()();
  IntColumn get preparationWindowDays => integer()();
  BoolColumn get privacyConcealed => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {singleton};

  @override
  List<String> get customConstraints => [
    'CHECK (singleton = 1)',
    'CHECK (preparation_window_days IN (1, 3, 5, 7))',
  ];
}

@DataClassName('CareInventoryItemRow')
@TableIndex(name: 'idx_care_inventory_category', columns: {#categoryCode})
@TableIndex(name: 'idx_care_inventory_expiry', columns: {#expiryDate})
class CareInventoryItems extends Table {
  @override
  String get tableName => 'care_inventory_items';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get categoryCode => text()();
  IntColumn get quantity => integer().nullable()();
  IntColumn get minimumQuantity => integer()();
  TextColumn get unitCode => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get expiryDate => text().nullable()();
  IntColumn get lastCheckedAtMicros => integer().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(name)) > 0)',
    'CHECK (length(category_code) > 0)',
    'CHECK (quantity IS NULL OR quantity >= 0)',
    'CHECK (minimum_quantity >= 0)',
    'CHECK (length(trim(unit_code)) > 0)',
    'CHECK (expiry_date IS NULL OR length(expiry_date) = 10)',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}

@DataClassName('SavedIdeaRow')
@TableIndex(name: 'idx_saved_ideas_type', columns: {#typeCode})
@TableIndex(name: 'idx_saved_ideas_category', columns: {#categoryCode})
class SavedIdeas extends Table {
  @override
  String get tableName => 'saved_ideas';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get typeCode => text()();
  TextColumn get description => text().nullable()();
  TextColumn get categoryCode => text().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (type_code IN (\'idea.gift\', \'idea.activity\', \'idea.message\', \'idea.other\'))',
    'CHECK (category_code IS NULL OR length(category_code) > 0)',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}
