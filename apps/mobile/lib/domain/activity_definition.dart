/// A session-only Care activity definition. Display labels belong to UI
/// localization and are not stored in the model.
enum ActivityCategory {
  comfort,
  practicalHelp,
  preparation,
  qualityTime,
  personalGestures,
}

/// The Care context in which an activity can be considered.
enum CareContext {
  anyTime,
  everydayCare,
  periodPreparation,
  duringRecordedPeriod,
}

/// A user-editable activity definition. No persistence is implied.
final class ActivityDefinition {
  factory ActivityDefinition({
    required String id,
    required String name,
    ActivityCategory category = ActivityCategory.comfort,
    CareContext context = CareContext.anyTime,
    int? estimatedDurationMinutes,
    String? personalNotes,
    bool requiresPreparation = false,
    String? preparationNotes,
    bool planningAvailable = true,
    DateTime? createdAt,
    DateTime? lastModifiedAt,
  }) {
    final now = DateTime.now();
    return ActivityDefinition._(
      id: id,
      name: name,
      category: category,
      context: context,
      estimatedDurationMinutes: estimatedDurationMinutes,
      personalNotes: personalNotes,
      requiresPreparation: requiresPreparation,
      preparationNotes: preparationNotes,
      planningAvailable: planningAvailable,
      createdAt: createdAt ?? now,
      lastModifiedAt: lastModifiedAt ?? createdAt ?? now,
    );
  }

  ActivityDefinition._({
    required this.id,
    required String name,
    required this.category,
    required this.context,
    required this.estimatedDurationMinutes,
    required String? personalNotes,
    required this.requiresPreparation,
    required String? preparationNotes,
    required this.planningAvailable,
    required this.createdAt,
    required this.lastModifiedAt,
  }) : name = name.trim(),
       personalNotes = _normalizeOptionalText(personalNotes),
       preparationNotes = requiresPreparation
           ? _normalizeOptionalText(preparationNotes)
           : null {
    if (id.trim().isEmpty || this.name.isEmpty) {
      throw ArgumentError('Activity identifier and name must not be blank');
    }
    if (estimatedDurationMinutes != null && estimatedDurationMinutes! <= 0) {
      throw ArgumentError.value(
        estimatedDurationMinutes,
        'estimatedDurationMinutes',
        'Duration must be a positive whole number of minutes.',
      );
    }
  }

  final String id;
  final String name;
  final ActivityCategory category;
  final CareContext context;
  final int? estimatedDurationMinutes;
  final String? personalNotes;
  final bool requiresPreparation;
  final String? preparationNotes;
  final bool planningAvailable;
  final DateTime createdAt;
  final DateTime lastModifiedAt;

  ActivityDefinition copyWith({
    String? id,
    String? name,
    ActivityCategory? category,
    CareContext? context,
    int? estimatedDurationMinutes,
    bool clearEstimatedDuration = false,
    String? personalNotes,
    bool clearPersonalNotes = false,
    bool? requiresPreparation,
    String? preparationNotes,
    bool clearPreparationNotes = false,
    bool? planningAvailable,
    DateTime? createdAt,
    DateTime? lastModifiedAt,
  }) => ActivityDefinition(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    context: context ?? this.context,
    estimatedDurationMinutes: clearEstimatedDuration
        ? null
        : estimatedDurationMinutes ?? this.estimatedDurationMinutes,
    personalNotes: clearPersonalNotes
        ? null
        : personalNotes ?? this.personalNotes,
    requiresPreparation: requiresPreparation ?? this.requiresPreparation,
    preparationNotes: clearPreparationNotes
        ? null
        : preparationNotes ?? this.preparationNotes,
    planningAvailable: planningAvailable ?? this.planningAvailable,
    createdAt: createdAt ?? this.createdAt,
    lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
  );

  static String? _normalizeOptionalText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
