import 'dart:async';

import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import 'care_activity_adapter.dart';

export 'care_activity_adapter.dart';

/// Mutable in-memory activity library owned by the Care page session.
///
/// Library availability is only one input to future planning eligibility;
/// this class does not make consent, boundary, context, or availability
/// decisions on behalf of a planning engine.
class CareActivitySession {
  CareActivitySession({Iterable<ActivityDefinition> activities = const []})
    : _activities = List.of(activities) {
    final ids = <UuidV4>{};
    for (final activity in _activities) {
      if (!ids.add(activity.id)) {
        throw ArgumentError('Activity identifiers must be unique.');
      }
    }
  }

  final List<ActivityDefinition> _activities;
  final Set<void Function(List<ActivityDefinition>)> _listeners = {};

  List<ActivityDefinition> get activities => List.unmodifiable(_activities);
  int get totalCount => _activities.length;
  int get planningAvailableCount =>
      _activities.where((activity) => activity.planningAvailable).length;

  /// Emits the current immutable list and subsequent session mutations.
  Stream<List<ActivityDefinition>> watchActivities() => Stream.multi((output) {
    void listener(List<ActivityDefinition> value) => output.add(value);
    _listeners.add(listener);
    output.onCancel = () => _listeners.remove(listener);
    output.add(activities);
  });

  void _publish() {
    final snapshot = activities;
    for (final listener in List.of(_listeners)) {
      listener(snapshot);
    }
  }

  /// Adds an activity if its stable identifier is not already in the library.
  /// Returns a validation message when the identifier is already present.
  String? create(ActivityDefinition activity, {required DateTime now}) {
    if (activity.generalCategory == null) {
      return 'A general activity category is required.';
    }
    if (_activities.any((existing) => existing.id == activity.id)) {
      return 'An activity with this identifier already exists.';
    }
    _activities.add(
      activity.copyWith(modifiedAt: UtcInstant.fromDateTime(now)),
    );
    _publish();
    return null;
  }

  /// Updates a previously saved activity without changing its identity or
  /// creation timestamp. Returns a message if the activity does not exist.
  String? update(ActivityDefinition activity, {required DateTime now}) {
    final index = _activities.indexWhere((item) => item.id == activity.id);
    if (index < 0) return 'This activity is no longer in the library.';
    final existing = _activities[index];
    _activities[index] = activity.withUpdateMetadata(
      id: existing.id,
      createdAt: existing.createdAt,
      modifiedAt: UtcInstant.fromDateTime(now),
    );
    _publish();
    return null;
  }

  bool remove(String id) {
    final index = _activities.indexWhere((item) => item.id.toString() == id);
    if (index < 0) return false;
    _activities.removeAt(index);
    _publish();
    return true;
  }

  /// Pauses or resumes planning availability without changing other fields.
  bool setPlanningAvailable(
    String id,
    bool available, {
    required DateTime now,
  }) {
    final index = _activities.indexWhere((item) => item.id.toString() == id);
    if (index < 0) return false;
    final existing = _activities[index];
    _activities[index] = existing.copyWith(
      planningAvailable: available,
      modifiedAt: UtcInstant.fromDateTime(now),
    );
    _publish();
    return true;
  }

  /// Returns an unsaved copy with its own identifier and timestamps.
  /// The original remains untouched until the returned draft is explicitly
  /// passed to [create].
  ActivityDefinition? duplicateDraft(
    String id, {
    required String newId,
    required DateTime now,
  }) {
    final existing = _activities
        .where((item) => item.id.toString() == id)
        .firstOrNull;
    if (existing == null) return null;
    if (newId.trim().isEmpty ||
        _activities.any((activity) => activity.id.toString() == newId)) {
      throw ArgumentError('The duplicate must have a new unique identifier.');
    }
    return existing.duplicateWith(
      id: UuidV4.parse(newId),
      createdAt: UtcInstant.fromDateTime(now),
      modifiedAt: UtcInstant.fromDateTime(now),
    );
  }

  List<ActivityDefinition> filterByCategory(ActivityCategory? category) =>
      List.unmodifiable(
        category == null
            ? _activities
            : _activities.where((activity) => activity.category == category),
      );
}

/// Fictional date-relative examples for the existing debug-only Care demo.
List<ActivityDefinition> careActivityDemoFixtures(DateTime now) {
  final date = DateTime(now.year, now.month, now.day);
  return [
    createCareActivityDefinition(
      id: 'd3a00001-9a7b-4c10-8a01-000000000001',
      name: 'Make her favorite tea',
      category: ActivityCategory.comfort,
      context: CareContext.anyTime,
      estimatedDurationMinutes: 10,
      personalNotes: 'Fictional demo note: use the blue mug.',
      createdAt: date,
      lastModifiedAt: date,
    ),
    createCareActivityDefinition(
      id: 'd3a00002-9a7b-4c10-8a01-000000000002',
      name: 'Take care of dinner',
      category: ActivityCategory.practicalHelp,
      context: CareContext.everydayCare,
      estimatedDurationMinutes: 45,
      requiresPreparation: true,
      preparationNotes: 'Fictional demo note: gather ingredients.',
      createdAt: date,
      lastModifiedAt: date,
    ),
    createCareActivityDefinition(
      id: 'd3a00003-9a7b-4c10-8a01-000000000003',
      name: 'Prepare her essentials',
      category: ActivityCategory.preparation,
      context: CareContext.periodPreparation,
      requiresPreparation: true,
      createdAt: date,
      lastModifiedAt: date,
    ),
    createCareActivityDefinition(
      id: 'd3a00004-9a7b-4c10-8a01-000000000004',
      name: 'Ask what would help',
      category: ActivityCategory.personalGestures,
      context: CareContext.duringRecordedPeriod,
      planningAvailable: false,
      createdAt: date,
      lastModifiedAt: date,
    ),
    createCareActivityDefinition(
      id: 'd3a00005-9a7b-4c10-8a01-000000000005',
      name: 'Plan a quiet evening',
      category: ActivityCategory.qualityTime,
      context: CareContext.everydayCare,
      estimatedDurationMinutes: 90,
      createdAt: date,
      lastModifiedAt: date,
    ),
  ];
}
