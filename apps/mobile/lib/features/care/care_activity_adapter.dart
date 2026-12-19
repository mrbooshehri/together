import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import 'care_preferences_model.dart';

/// Backward-compatible name for the canonical Care subtype enum.
typedef ActivityCategory = CareActivityCategory;

enum CareContext {
  anyTime,
  everydayCare,
  periodPreparation,
  duringRecordedPeriod,
}

extension CareActivityPresentation on ActivityDefinition {
  ActivityCategory? get category {
    final code =
        careCategoryCode ?? (generalCategory == null ? categoryCode : null);
    if (code == null) return null;
    return ActivityCategory.tryParse(code);
  }

  CareContext get context {
    final values = contextCodes;
    if (values.contains(ActivityContextCode.duringRecordedPeriod)) {
      return CareContext.duringRecordedPeriod;
    }
    if (values.contains(ActivityContextCode.periodPreparation)) {
      return CareContext.periodPreparation;
    }
    if (values.contains(ActivityContextCode.everydayCare)) {
      return CareContext.everydayCare;
    }
    return CareContext.anyTime;
  }
}

ActivityCategoryCode categoryCodeForCare(ActivityCategory category) =>
    category.categoryCode;

ActivityContextCode contextCodeForCare(CareContext context) =>
    switch (context) {
      CareContext.anyTime => ActivityContextCode.anyTime,
      CareContext.everydayCare => ActivityContextCode.everydayCare,
      CareContext.periodPreparation => ActivityContextCode.periodPreparation,
      CareContext.duringRecordedPeriod =>
        ActivityContextCode.duringRecordedPeriod,
    };

/// Returns only user-authored preferences whose explicit context matches the
/// activity. Menstrual contexts are hidden unless the caller has verified
/// active consent and the user has not concealed Cycle information.
List<CarePreference> preferencesForCareActivity({
  required ActivityDefinition activity,
  required Iterable<CarePreference> preferences,
  required DateTime now,
  bool allowCycleContexts = false,
}) {
  final contexts = <PreferenceContext>{};
  for (final context in activity.contextCodes) {
    final mapped = switch (context.value) {
      'care.any_time' => PreferenceContext.anyTime,
      'care.everyday' => PreferenceContext.everyday,
      'care.period_preparation' when allowCycleContexts =>
        PreferenceContext.preparation,
      'care.recorded_period' when allowCycleContexts =>
        PreferenceContext.recordedPeriod,
      _ => null,
    };
    if (mapped != null) contexts.add(mapped);
  }
  return List.unmodifiable(
    preferences.where(
      (preference) =>
          !preference.isExpired(now) && contexts.any(preference.appliesTo),
    ),
  );
}

ActivityDefinition createCareActivityDefinition({
  required String id,
  required String name,
  ActivityCategory category = ActivityCategory.comfort,
  CareContext context = CareContext.anyTime,
  Iterable<CareContext>? contexts,
  int? estimatedDurationMinutes,
  String? description,
  String? personalNotes,
  bool requiresPreparation = false,
  String? preparationNotes,
  bool planningAvailable = true,
  DateTime? createdAt,
  DateTime? lastModifiedAt,
}) {
  final now = DateTime.now();
  final createdAtValue = createdAt ?? now;
  return ActivityDefinition(
    id: UuidV4.parse(id),
    name: name,
    categoryCode: ActivityGeneralCategory.care.categoryCode,
    careCategoryCode: categoryCodeForCare(category),
    contextCodes: (contexts ?? [context]).map(contextCodeForCare),
    description: description,
    estimatedDurationMinutes: estimatedDurationMinutes,
    personalNotes: personalNotes,
    requiresPreparation: requiresPreparation,
    preparationNotes: preparationNotes,
    planningAvailable: planningAvailable,
    createdAt: UtcInstant.fromDateTime(createdAtValue),
    modifiedAt: UtcInstant.fromDateTime(lastModifiedAt ?? createdAtValue),
  );
}
