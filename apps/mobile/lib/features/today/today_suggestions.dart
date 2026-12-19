import '../../domain/activity_definition.dart';
import '../../domain/availability_models.dart';
import '../../domain/canonical_care_models.dart' show PreferenceProvenance;
import '../../domain/planning_models.dart';
import '../../domain/value_types.dart';
import '../care/care_activity_adapter.dart';
import '../care/care_preferences_model.dart';

/// A transparent reflection prompt grounded in an occasion the user saved.
/// This is not a task, recommendation, or commitment.
final class TodayOccasionThought {
  const TodayOccasionThought({
    required this.occasionId,
    required this.title,
    required this.date,
    required this.daysUntil,
  });

  final UuidV4 occasionId;
  final String title;
  final LocalDate date;
  final int daysUntil;
}

/// Returns the nearest user-authored occasion within one week, if any.
/// Equal-date occasions use their stable ID as a deterministic tie-breaker.
/// No preferences, health context, or inferred availability are used.
TodayOccasionThought? upcomingOccasionThought({
  required Iterable<Occasion> occasions,
  required DateTime now,
}) {
  final today = DateTime.utc(now.year, now.month, now.day);
  final candidates = <TodayOccasionThought>[];
  for (final occasion in occasions) {
    final date = DateTime.utc(
      occasion.date.year,
      occasion.date.month,
      occasion.date.day,
    );
    final daysUntil = date.difference(today).inDays;
    if (daysUntil < 0 || daysUntil > 7) continue;
    candidates.add(
      TodayOccasionThought(
        occasionId: occasion.id,
        title: occasion.title,
        date: occasion.date,
        daysUntil: daysUntil,
      ),
    );
  }
  candidates.sort((a, b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0
        ? byDate
        : a.occasionId.value.compareTo(b.occasionId.value);
  });
  return candidates.firstOrNull;
}

/// Selects one saved activity that the user marked for future planning.
/// Active contextual Likes increase relevance; Dislikes and Boundaries in
/// that same context exclude the activity. The title/notes are never mined for
/// meaning, and availability is not inferred.
ActivityDefinition? savedActivityThought({
  required Iterable<ActivityDefinition> activities,
  required Iterable<CarePreference> preferences,
  required DateTime now,
  bool allowCycleContexts = false,
}) {
  final candidates = <({ActivityDefinition activity, int likes})>[];
  for (final activity in activities) {
    if (!activity.planningAvailable) continue;
    final applicable =
        preferencesForCareActivity(
          activity: activity,
          preferences: preferences,
          now: now,
          allowCycleContexts: allowCycleContexts,
        ).where(
          (preference) =>
              preference.provenance != PreferenceProvenance.unknownLegacy,
        );
    if (applicable.any((preference) {
      if (preference.type == PreferenceType.boundary) return true;
      return _preferenceMatchesActivity(preference, activity) &&
          preference.type == PreferenceType.dislike;
    })) {
      continue;
    }
    final likes = applicable.where((preference) {
      return preference.type == PreferenceType.like &&
          _preferenceMatchesActivity(preference, activity);
    }).length;
    if (likes > 0) candidates.add((activity: activity, likes: likes));
  }
  candidates.sort((a, b) {
    final byLikes = b.likes.compareTo(a.likes);
    return byLikes != 0
        ? byLikes
        : a.activity.id.value.compareTo(b.activity.id.value);
  });
  return candidates.firstOrNull?.activity;
}

/// True only for an explicit user-entered full-day unavailability exception.
/// Missing rules and timed commitments do not imply a full-day conflict.
bool userMarkedUnavailableAllDay({
  required Iterable<AvailabilityException> exceptions,
  required LocalDate date,
}) => exceptions.any(
  (exception) =>
      exception.subject == AvailabilitySubject.user &&
      !exception.isAvailable &&
      exception.startTime == null &&
      exception.date == date &&
      exception.appliesAt(date, LocalTime(0, 0)),
);

bool _preferenceMatchesActivity(
  CarePreference preference,
  ActivityDefinition activity,
) {
  final category = activity.category;
  if (category == null) return false;
  final expected = switch (preference.category) {
    PreferenceCategory.comfort => ActivityCategoryCode.careComfort,
    PreferenceCategory.practical => ActivityCategoryCode.carePracticalHelp,
    PreferenceCategory.food || PreferenceCategory.boundaries => null,
  };
  return expected != null && category.categoryCode == expected;
}
