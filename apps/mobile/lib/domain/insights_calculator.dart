import 'insights_models.dart';

/// Pure deterministic aggregation for explicitly supplied analytics records.
///
/// The clock is injected by callers. Dates are normalized in local calendar
/// time; for a natural period, today is included as one complete day bucket.
final class InsightsAnalyticsCalculator {
  const InsightsAnalyticsCalculator._();

  /// Builds a rolling local-calendar consistency window. Only dates inside
  /// [coverage] are measured; all other dates retain a null count.
  static InsightsConsistencyWindow consistencyWindow({
    required Iterable<InsightActionRecord> actions,
    required DateTime through,
    required InsightsDateRange? coverage,
    int dayCount = 28,
  }) {
    if (dayCount <= 0) throw ArgumentError.value(dayCount, 'dayCount');
    final end = _dateOnly(through);
    final start = end.subtract(Duration(days: dayCount - 1));
    final range = InsightsDateRange(start, end);
    final counts = <DateTime, int>{};
    if (coverage != null) {
      for (
        var day = start;
        !day.isAfter(end);
        day = day.add(const Duration(days: 1))
      ) {
        if (coverage.contains(day)) counts[day] = 0;
      }
    }
    for (final action in _firstById(actions)) {
      final day = _reportingDate(action);
      if (range.contains(day) && coverage?.contains(day) == true) {
        counts[day] = (counts[day] ?? 0) + 1;
      }
    }
    return InsightsConsistencyWindow(
      range: range,
      days: [
        for (
          var day = start;
          !day.isAfter(end);
          day = day.add(const Duration(days: 1))
        )
          InsightsConsistencyDay(date: day, actionCount: counts[day]),
      ],
    );
  }

  static InsightReport calculate({
    required Iterable<InsightActionRecord> actions,
    required Iterable<InsightReminderOutcomeRecord> reminders,
    required InsightsReportingPeriod period,
    required DateTime now,
  }) {
    final resolved = period.resolve(now);
    final uniqueActions = _firstById(actions);
    final currentActions = uniqueActions
        .where((action) => resolved.current.contains(_reportingDate(action)))
        .toList(growable: false);
    final previousActions = uniqueActions
        .where((action) => resolved.previous.contains(_reportingDate(action)))
        .toList(growable: false);

    final categories = {
      for (final category in InsightsCategory.values) category: 0,
    };
    var unclassified = 0;
    final buckets = {for (final bucket in InsightTimeBucket.values) bucket: 0};
    final daily = <DateTime, int>{};
    for (
      var day = resolved.current.start;
      !day.isAfter(resolved.current.end);
      day = day.add(const Duration(days: 1))
    ) {
      daily[day] = 0;
    }

    var selfInitiated = 0;
    var knownOrigins = 0;
    for (final action in currentActions) {
      final local = action.occurredAt.isUtc
          ? action.occurredAt.toLocal()
          : action.occurredAt;
      final day = _reportingDate(action);
      daily[day] = (daily[day] ?? 0) + 1;
      final category = action.category;
      if (category == null) {
        unclassified++;
      } else {
        categories[category] = categories[category]! + 1;
      }
      buckets[_bucket(local.hour)] = buckets[_bucket(local.hour)]! + 1;
      final origin = action.origin;
      if (origin != null) {
        knownOrigins++;
        if (origin == InsightActionOrigin.selfInitiated) selfInitiated++;
      }
    }

    final uniqueReminders = _firstById(reminders);
    var followedThrough = 0;
    var resolvedReminders = 0;
    var unknownReminderOutcomes = 0;
    for (final reminder in uniqueReminders) {
      if (!resolved.current.contains(reminder.dueAt)) continue;
      if (reminder.outcome == InsightReminderOutcome.pending) {
        unknownReminderOutcomes++;
        continue;
      }
      resolvedReminders++;
      if (reminder.outcome == InsightReminderOutcome.followedThrough) {
        followedThrough++;
      }
    }

    final total = currentActions.length;
    final previous = previousActions.length;
    return InsightReport(
      period: resolved,
      totalActions: total,
      previousTotalActions: previous,
      absoluteChange: total - previous,
      categoryTotals: categories,
      unclassifiedActionCount: unclassified,
      timeBucketTotals: buckets,
      dailyActionCounts: daily,
      chartBuckets: _chartBuckets(period.kind, resolved, daily),
      selfInitiatedRate: InsightsRateMetric(
        numerator: selfInitiated,
        denominator: knownOrigins,
        excludedUnknown: total - knownOrigins,
      ),
      reminderFollowThroughRate: InsightsRateMetric(
        numerator: followedThrough,
        denominator: resolvedReminders,
        excludedUnknown: unknownReminderOutcomes,
      ),
    );
  }

  static List<T> _firstById<T extends Object>(Iterable<T> records) {
    final byId = <String, T>{};
    for (final record in records) {
      final id = switch (record) {
        InsightActionRecord() => record.id,
        InsightReminderOutcomeRecord() => record.id,
        _ => throw ArgumentError('Unsupported analytics record.'),
      };
      byId.putIfAbsent(id, () => record);
    }
    return byId.values.toList(growable: false);
  }

  static DateTime _reportingDate(InsightActionRecord action) {
    final date = action.originalLocalDate;
    if (date != null) return DateTime(date.year, date.month, date.day);
    final local = action.occurredAt.isUtc
        ? action.occurredAt.toLocal()
        : action.occurredAt;
    return _dateOnly(local);
  }

  static List<InsightsChartBucket> _chartBuckets(
    InsightsPeriodKind kind,
    InsightsResolvedPeriod period,
    Map<DateTime, int> daily,
  ) {
    final visibleEnd = period.current.end;
    final fullRange = period.calendarPeriod;
    final buckets = <InsightsChartBucket>[];

    void addRange(DateTime start, DateTime end) {
      var total = 0;
      for (
        var day = start;
        !day.isAfter(end);
        day = day.add(const Duration(days: 1))
      ) {
        total += daily[day] ?? 0;
      }
      buckets.add(
        InsightsChartBucket(
          range: InsightsDateRange(start, end),
          actionCount: total,
        ),
      );
    }

    if (kind == InsightsPeriodKind.week || kind == InsightsPeriodKind.custom) {
      for (
        var day = period.current.start;
        !day.isAfter(visibleEnd);
        day = day.add(const Duration(days: 1))
      ) {
        addRange(day, day);
      }
      return buckets;
    }

    if (kind == InsightsPeriodKind.month) {
      var start = fullRange.start;
      while (!start.isAfter(visibleEnd)) {
        final daysThroughSunday = 7 - start.weekday;
        var end = start.add(Duration(days: daysThroughSunday));
        if (end.isAfter(fullRange.end)) end = fullRange.end;
        if (end.isAfter(visibleEnd)) end = visibleEnd;
        addRange(start, end);
        start = end.add(const Duration(days: 1));
      }
      return buckets;
    }

    var monthStart = DateTime(fullRange.start.year, fullRange.start.month);
    while (!monthStart.isAfter(visibleEnd)) {
      var start = monthStart.isBefore(period.current.start)
          ? period.current.start
          : monthStart;
      var end = DateTime(monthStart.year, monthStart.month + 1, 0);
      if (end.isAfter(fullRange.end)) end = fullRange.end;
      if (end.isAfter(visibleEnd)) end = visibleEnd;
      if (!start.isAfter(end)) addRange(start, end);
      monthStart = DateTime(monthStart.year, monthStart.month + 1);
    }
    return buckets;
  }

  static InsightTimeBucket _bucket(int hour) => switch (hour) {
    < 12 => InsightTimeBucket.morning,
    < 18 => InsightTimeBucket.afternoon,
    _ => InsightTimeBucket.evening,
  };
}

DateTime _dateOnly(DateTime value) {
  final local = value.isUtc ? value.toLocal() : value;
  return DateTime(local.year, local.month, local.day);
}
