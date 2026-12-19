import '../../domain/planning_models.dart';
import '../../domain/value_types.dart';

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
