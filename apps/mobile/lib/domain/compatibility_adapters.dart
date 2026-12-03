import '../features/care/care_preferences_model.dart' as legacy_care;
import '../features/care/care_inventory.dart' as legacy_inventory;
import '../features/care/care_fixtures.dart' as legacy_cycle;
import 'activity_definition.dart';
import 'canonical_care_models.dart';
import 'insights_goals.dart';
import 'insights_models.dart';
import 'inventory_item.dart' as canonical_inventory;
import 'recorded_actions.dart';
import 'value_types.dart';

/// Identifies the origin before any compatibility mapping is attempted.
/// Demo fixtures are never eligible to become personal canonical records.
enum CompatibilitySource { userAuthored, unknown, demoFixture }

enum MappingStatus { mapped, requiresInformation, excludedDemo }

/// An explicit, non-mutating mapping outcome. A partially understood legacy
/// value may be included as a candidate, but callers must resolve every
/// [missingInformation] item before storing it.
final class MappingResult<T> {
  MappingResult.mapped(this.value, {Iterable<String> notes = const []})
    : status = MappingStatus.mapped,
      missingInformation = const [],
      notes = List.unmodifiable(notes);

  MappingResult.requiresInformation({
    this.value,
    required Iterable<String> missingInformation,
  }) : status = MappingStatus.requiresInformation,
       missingInformation = List.unmodifiable(missingInformation),
       notes = const [] {
    if (this.missingInformation.isEmpty) {
      throw ArgumentError(
        'An incomplete mapping must name missing information.',
      );
    }
  }

  MappingResult.excludedDemo()
    : status = MappingStatus.excludedDemo,
      value = null,
      missingInformation = const [],
      notes = const [];

  final MappingStatus status;
  final T? value;
  final List<String> missingInformation;
  final List<String> notes;
}

/// Narrow adapters for the current session models. These functions do not
/// write data, run at startup, or change session ownership.
abstract final class CanonicalCompatibilityAdapters {
  static MappingResult<ActivityDefinition> activityDefinition(
    ActivityDefinition value, {
    required CompatibilitySource source,
  }) => source == CompatibilitySource.demoFixture
      ? MappingResult<ActivityDefinition>.excludedDemo()
      : MappingResult<ActivityDefinition>.mapped(value);

  static MappingResult<PartnerPreference> carePreference(
    legacy_care.CarePreference value, {
    required CompatibilitySource source,
  }) {
    if (source == CompatibilitySource.demoFixture) {
      return MappingResult<PartnerPreference>.excludedDemo();
    }
    final missing = <String>[];
    final id = _legacyId(value.id, missing, 'stable UUID preference ID');
    final expiresOn = value.expiresOn == null
        ? null
        : _localDate(value.expiresOn!);
    if (value.duration == legacy_care.PreferenceDuration.temporary &&
        expiresOn == null) {
      missing.add('temporary preference expiration date');
    }
    final mapped = id == null
        ? null
        : PartnerPreference(
            id: id,
            title: value.title,
            type: switch (value.type) {
              legacy_care.PreferenceType.like => PartnerPreferenceType.like,
              legacy_care.PreferenceType.dislike =>
                PartnerPreferenceType.dislike,
              legacy_care.PreferenceType.boundary =>
                PartnerPreferenceType.boundary,
            },
            categoryCode: ActivityCategoryCode(
              'preference.${switch (value.category) {
                legacy_care.PreferenceCategory.food => 'food',
                legacy_care.PreferenceCategory.comfort => 'comfort',
                legacy_care.PreferenceCategory.practical => 'practical',
                legacy_care.PreferenceCategory.boundaries => 'boundaries',
              }}',
            ),
            contextCodes: [
              switch (value.context) {
                legacy_care.PreferenceContext.everyday =>
                  ActivityContextCode.everydayCare,
                legacy_care.PreferenceContext.preparation =>
                  ActivityContextCode.periodPreparation,
                legacy_care.PreferenceContext.recordedPeriod =>
                  ActivityContextCode.duringRecordedPeriod,
                legacy_care.PreferenceContext.anyTime =>
                  ActivityContextCode.anyTime,
              },
            ],
            authoredBy: PreferenceAuthor.unknown,
            provenance: PreferenceProvenance.unknownLegacy,
            createdAt: UtcInstant.fromDateTime(value.createdAt),
            modifiedAt: UtcInstant.fromDateTime(value.updatedAt),
            notes: value.notes,
            expiresOn: expiresOn,
          );
    if (missing.isNotEmpty) {
      return MappingResult<PartnerPreference>.requiresInformation(
        value: mapped,
        missingInformation: missing,
      );
    }
    return MappingResult<PartnerPreference>.mapped(
      mapped!,
      notes: const ['Legacy authorship and provenance remain unknown.'],
    );
  }

  static MappingResult<canonical_inventory.InventoryItem> careInventoryItem(
    legacy_inventory.InventoryItem value, {
    required CompatibilitySource source,
    UtcInstant? createdAt,
    UtcInstant? modifiedAt,
  }) {
    if (source == CompatibilitySource.demoFixture) {
      return MappingResult<canonical_inventory.InventoryItem>.excludedDemo();
    }
    final missing = <String>[];
    final id = _legacyId(value.id, missing, 'stable UUID inventory ID');
    if (createdAt == null) missing.add('original inventory creation timestamp');
    if (modifiedAt == null) {
      missing.add('original inventory modification timestamp');
    }
    final mapped = id == null || createdAt == null || modifiedAt == null
        ? null
        : canonical_inventory.InventoryItem(
            id: id,
            name: value.name,
            categoryCode: ActivityCategoryCode(
              'care.inventory.${switch (value.category) {
                legacy_inventory.InventoryCategory.period => 'period',
                legacy_inventory.InventoryCategory.comfort => 'comfort',
                legacy_inventory.InventoryCategory.food => 'food',
                legacy_inventory.InventoryCategory.medication => 'medication',
                legacy_inventory.InventoryCategory.other => 'other',
              }}',
            ),
            quantity: value.quantity,
            minimumQuantity: value.minimum,
            unitCode: value.unit,
            brand: value.brand,
            notes: value.notes,
            expiryDate: value.expiry == null ? null : _localDate(value.expiry!),
            lastCheckedAt: value.checked == null
                ? null
                : UtcInstant.fromDateTime(value.checked!),
            createdAt: createdAt,
            modifiedAt: modifiedAt,
          );
    return missing.isEmpty
        ? MappingResult<canonical_inventory.InventoryItem>.mapped(mapped!)
        : MappingResult<canonical_inventory.InventoryItem>.requiresInformation(
            value: mapped,
            missingInformation: missing,
          );
  }

  static MappingResult<CycleRecord> cycleRecord(
    legacy_cycle.CycleRecord value, {
    required CompatibilitySource source,
  }) {
    if (source == CompatibilitySource.demoFixture) {
      return MappingResult<CycleRecord>.excludedDemo();
    }
    final missing = <String>[];
    final id = _legacyId(value.id, missing, 'stable UUID cycle record ID');
    missing.add(
      'verified consent event association for this historical record',
    );
    final mapped = id == null
        ? null
        : CycleRecord(
            id: id,
            startDate: _localDate(value.start),
            endDate: value.end == null ? null : _localDate(value.end!),
            notes: value.notes,
            createdAt: UtcInstant.fromDateTime(value.createdAt),
            modifiedAt: UtcInstant.fromDateTime(value.updatedAt),
          );
    return missing.isEmpty
        ? MappingResult<CycleRecord>.mapped(mapped!)
        : MappingResult<CycleRecord>.requiresInformation(
            value: mapped,
            missingInformation: missing,
          );
  }

  /// A legacy consent boolean is not a consent event. Preserve the setting
  /// only as disabled until a separately verified consent record exists.
  static MappingResult<CycleTrackingSettings> cycleSettings(
    legacy_cycle.CycleSession value, {
    required CompatibilitySource source,
  }) {
    if (source == CompatibilitySource.demoFixture) {
      return MappingResult<CycleTrackingSettings>.excludedDemo();
    }
    final candidate = CycleTrackingSettings(
      trackingEnabled: false,
      estimatesEnabled: value.estimatesEnabled,
      preparationWindowDays: value.preparationDays,
      privacyConcealed: value.hidden,
    );
    return value.enabled || value.consent
        ? MappingResult<CycleTrackingSettings>.requiresInformation(
            value: candidate,
            missingInformation: const [
              'versioned consent event with verified provenance',
            ],
          )
        : MappingResult<CycleTrackingSettings>.mapped(candidate);
  }

  static MappingResult<PersonalGoal> personalGoal(
    PersonalGoal value, {
    required CompatibilitySource source,
  }) => source == CompatibilitySource.demoFixture
      ? MappingResult<PersonalGoal>.excludedDemo()
      : MappingResult<PersonalGoal>.mapped(value);

  /// Existing analytics input lacks immutable snapshot, original local date,
  /// timezone and stable UUID. No action history can safely be inferred.
  static MappingResult<RecordedAction> insightAction(
    InsightActionRecord value, {
    required CompatibilitySource source,
  }) => source == CompatibilitySource.demoFixture
      ? MappingResult<RecordedAction>.excludedDemo()
      : MappingResult<RecordedAction>.requiresInformation(
          missingInformation: const [
            'valid UUID action ID',
            'immutable activity snapshot',
            'original local occurrence date',
            'original time-zone identifier',
            'explicit origin where known',
          ],
        );

  static MappingResult<Never> reminderOutcome(
    InsightReminderOutcomeRecord value, {
    required CompatibilitySource source,
  }) => source == CompatibilitySource.demoFixture
      ? MappingResult<Never>.excludedDemo()
      : MappingResult<Never>.requiresInformation(
          missingInformation: const [
            'canonical reminder occurrence identity',
            'delivery event provenance',
            'append-only outcome revision identity',
          ],
        );
}

UuidV4? _legacyId(String value, List<String> missing, String requirement) {
  try {
    return UuidV4.parse(value);
  } on FormatException {
    missing.add(requirement);
    return null;
  }
}

LocalDate _localDate(DateTime value) =>
    LocalDate(value.year, value.month, value.day);
