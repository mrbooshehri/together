/// A run of consecutive dates recorded as official public holidays.
final class PublicHolidayStreak {
  const PublicHolidayStreak({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  int get dayCount => end.difference(start).inDays + 1;
}

/// Finds consecutive holiday dates without treating weekends as holidays.
///
/// Calendar feeds may repeat a date when it has multiple observances; those
/// dates count once. Dates are normalized to UTC civil days to avoid local DST
/// changes affecting day-to-day adjacency.
List<PublicHolidayStreak> findPublicHolidayStreaks(
  Iterable<DateTime> dates, {
  int minimumLength = 2,
}) {
  if (minimumLength < 1) {
    throw ArgumentError.value(minimumLength, 'minimumLength', 'must be >= 1');
  }

  final ordered =
      dates
          .map((date) => DateTime.utc(date.year, date.month, date.day))
          .toSet()
          .toList()
        ..sort();
  if (ordered.isEmpty) return const [];

  final streaks = <PublicHolidayStreak>[];
  var start = ordered.first;
  var end = start;

  void addIfLongEnough() {
    if (end.difference(start).inDays + 1 >= minimumLength) {
      streaks.add(PublicHolidayStreak(start: start, end: end));
    }
  }

  for (final date in ordered.skip(1)) {
    if (date.difference(end).inDays == 1) {
      end = date;
      continue;
    }
    addIfLongEnough();
    start = date;
    end = date;
  }
  addIfLongEnough();
  return List.unmodifiable(streaks);
}
