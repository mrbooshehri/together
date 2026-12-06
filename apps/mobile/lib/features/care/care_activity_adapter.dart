import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';

/// Care's localized UI taxonomy. It maps onto, but does not replace, the
/// shared stable activity taxonomy in the domain layer.
enum ActivityCategory {
  comfort,
  practicalHelp,
  preparation,
  qualityTime,
  personalGestures,
}

enum CareContext {
  anyTime,
  everydayCare,
  periodPreparation,
  duringRecordedPeriod,
}

extension CareActivityPresentation on ActivityDefinition {
  ActivityCategory get category => switch (categoryCode.value) {
    'care.comfort' => ActivityCategory.comfort,
    'care.practical_help' => ActivityCategory.practicalHelp,
    'care.preparation' => ActivityCategory.preparation,
    'care.quality_time' => ActivityCategory.qualityTime,
    'care.personal_gestures' => ActivityCategory.personalGestures,
    _ => throw StateError(
      'This activity category has no Care presentation mapping.',
    ),
  };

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
    switch (category) {
      ActivityCategory.comfort => ActivityCategoryCode.careComfort,
      ActivityCategory.practicalHelp => ActivityCategoryCode.carePracticalHelp,
      ActivityCategory.preparation => ActivityCategoryCode.carePreparation,
      ActivityCategory.qualityTime => ActivityCategoryCode.careQualityTime,
      ActivityCategory.personalGestures =>
        ActivityCategoryCode.carePersonalGestures,
    };

ActivityContextCode contextCodeForCare(CareContext context) =>
    switch (context) {
      CareContext.anyTime => ActivityContextCode.anyTime,
      CareContext.everydayCare => ActivityContextCode.everydayCare,
      CareContext.periodPreparation => ActivityContextCode.periodPreparation,
      CareContext.duringRecordedPeriod =>
        ActivityContextCode.duringRecordedPeriod,
    };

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
    categoryCode: categoryCodeForCare(category),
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
