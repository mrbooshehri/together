import 'activity_definition.dart';
import 'jalali_calendar.dart';
import 'value_types.dart';

/// Analytics labels are deliberately separate from Care library categories.
enum InsightsCategory {
  communication('communication'),
  romance('romance'),
  qualityTime('quality_time'),
  care('care'),
  surprises('surprises'),
  occasionPreparation('occasion_preparation');

  const InsightsCategory(this.code);
  final String code;

  static InsightsCategory fromCode(Object? code) => values.firstWhere(
    (category) => category.code == code,
    orElse: () => throw FormatException('Unknown Insights category: $code.'),
  );
}

/// Explicit opt-in mapping from stable activity taxonomies to the separate
/// Insights taxonomy. Unknown codes stay unclassified.
InsightsCategory? insightsCategoryFor(ActivityCategoryCode code) {
  final generalCategory = ActivityGeneralCategory.tryParse(code);
  if (generalCategory != null) {
    return switch (generalCategory) {
      ActivityGeneralCategory.communication => InsightsCategory.communication,
      ActivityGeneralCategory.romance => InsightsCategory.romance,
      ActivityGeneralCategory.qualityTime => InsightsCategory.qualityTime,
      ActivityGeneralCategory.care => InsightsCategory.care,
      ActivityGeneralCategory.surprises => InsightsCategory.surprises,
      ActivityGeneralCategory.occasionPreparation =>
        InsightsCategory.occasionPreparation,
    };
  }
  return switch (code.value) {
    'insights.communication' => InsightsCategory.communication,
    'insights.romance' => InsightsCategory.romance,
    'insights.quality_time' ||
    'relationship.quality_time' => InsightsCategory.qualityTime,
    'care.comfort' ||
    'care.practical_help' ||
    'care.preparation' ||
    'care.personal_gestures' => InsightsCategory.care,
    'insights.surprises' => InsightsCategory.surprises,
    'insights.occasion_preparation' => InsightsCategory.occasionPreparation,
    _ => null,
  };
}

enum InsightActionOrigin { selfInitiated, suggested, reminder }

enum InsightTimeBucket { morning, afternoon, evening }

enum InsightReminderOutcome { followedThrough, notFollowedThrough, pending }

enum InsightsPeriodKind { week, month, quarter, year, custom }

/// One explicitly logged action. Library definitions and scheduled events are
/// not action records and therefore never count unless a separate record is
/// created from an actual completed action.
final class InsightActionRecord {
  InsightActionRecord({
    required String id,
    required this.occurredAt,
    this.category,
    this.origin,
    this.originalLocalDate,
  }) : id = _requiredId(id);

  final String id;
  final DateTime occurredAt;
  final InsightsCategory? category;
  final InsightActionOrigin? origin;

  /// Canonical historical reporting date, when supplied. This prevents a
  /// device timezone change from shifting a recorded action between days.
  final LocalDate? originalLocalDate;
}

/// Outcome data for a reminder that was explicitly scheduled elsewhere.
final class InsightReminderOutcomeRecord {
  InsightReminderOutcomeRecord({
    required String id,
    required this.dueAt,
    required this.outcome,
  }) : id = _requiredId(id);

  final String id;
  final DateTime dueAt;
  final InsightReminderOutcome outcome;
}

/// Inclusive local calendar-day range.
final class InsightsDateRange {
  InsightsDateRange(DateTime start, DateTime end)
    : start = _dateOnly(start),
      end = _dateOnly(end) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('Range end must be on or after range start.');
    }
  }

  final DateTime start;
  final DateTime end;

  int get dayCount => _calendarDaysBetween(start, end) + 1;

  bool contains(DateTime date) {
    final day = _dateOnly(date);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}

/// Immutable description of a natural or custom reporting period.
final class InsightsReportingPeriod {
  const InsightsReportingPeriod._(
    this.kind, {
    this.calendarSystem = CalendarDateSystem.gregorian,
    this.start,
    this.end,
    this.anchor,
  });

  factory InsightsReportingPeriod.week({
    CalendarDateSystem calendarSystem = CalendarDateSystem.gregorian,
  }) => InsightsReportingPeriod._(
    InsightsPeriodKind.week,
    calendarSystem: calendarSystem,
  );
  factory InsightsReportingPeriod.month({
    CalendarDateSystem calendarSystem = CalendarDateSystem.gregorian,
  }) => InsightsReportingPeriod._(
    InsightsPeriodKind.month,
    calendarSystem: calendarSystem,
  );
  factory InsightsReportingPeriod.quarter({
    CalendarDateSystem calendarSystem = CalendarDateSystem.gregorian,
  }) => InsightsReportingPeriod._(
    InsightsPeriodKind.quarter,
    calendarSystem: calendarSystem,
  );
  factory InsightsReportingPeriod.year({
    CalendarDateSystem calendarSystem = CalendarDateSystem.gregorian,
  }) => InsightsReportingPeriod._(
    InsightsPeriodKind.year,
    calendarSystem: calendarSystem,
  );

  /// Selects the natural period containing [date], including historical
  /// periods. Custom ranges continue to use [custom].
  factory InsightsReportingPeriod.forDate(
    InsightsPeriodKind kind,
    DateTime date, {
    CalendarDateSystem calendarSystem = CalendarDateSystem.gregorian,
  }) {
    if (kind == InsightsPeriodKind.custom) {
      throw ArgumentError('Use custom() to select a custom date range.');
    }
    return InsightsReportingPeriod._(
      kind,
      anchor: _dateOnly(date),
      calendarSystem: calendarSystem,
    );
  }

  factory InsightsReportingPeriod.custom(DateTime start, DateTime end) {
    final range = InsightsDateRange(start, end);
    return InsightsReportingPeriod._(
      InsightsPeriodKind.custom,
      start: range.start,
      end: range.end,
    );
  }

  final InsightsPeriodKind kind;
  final CalendarDateSystem calendarSystem;
  final DateTime? start;
  final DateTime? end;
  final DateTime? anchor;

  /// Resolves inclusive local calendar-day ranges. Natural periods begin on
  /// Monday, the first day of a month/quarter/year, and end at injected today.
  /// The previous comparison uses the same elapsed day count, capped at the
  /// previous period's end (for example, March 31 compares with all of
  /// February). A leap-year year-to-date range through February 29 therefore
  /// compares through March 1 in the prior year. Custom future ends are
  /// clamped to today; future starts are rejected. Custom ranges compare the
  /// elapsed inclusive day count immediately before their start.
  InsightsResolvedPeriod resolve(DateTime now) {
    final today = _dateOnly(now);
    if (kind == InsightsPeriodKind.custom) {
      final requestedStart = start!;
      final requestedEnd = end!;
      if (requestedStart.isAfter(today)) {
        throw ArgumentError('Custom period cannot start in the future.');
      }
      final currentEnd = requestedEnd.isAfter(today) ? today : requestedEnd;
      final current = InsightsDateRange(requestedStart, currentEnd);
      final previousEnd = requestedStart.subtract(const Duration(days: 1));
      final previousStart = previousEnd.subtract(
        Duration(days: current.dayCount - 1),
      );
      return InsightsResolvedPeriod(
        current: current,
        previous: InsightsDateRange(previousStart, previousEnd),
        isPartial: currentEnd.isBefore(requestedEnd),
        calendarPeriod: InsightsDateRange(requestedStart, requestedEnd),
      );
    }

    final natural = _naturalRange(kind, anchor ?? today, calendarSystem);
    if (natural.start.isAfter(today)) {
      throw ArgumentError('Reporting period cannot be in the future.');
    }
    final selectedIsCurrent = natural.contains(today);
    final current = InsightsDateRange(
      natural.start,
      selectedIsCurrent ? today : natural.end,
    );
    final previousNatural = _previousNaturalRange(
      kind,
      natural.start,
      calendarSystem,
    );
    final previous = selectedIsCurrent
        ? InsightsDateRange(
            previousNatural.start,
            previousNatural.start.add(
              Duration(
                days:
                    (current.dayCount < previousNatural.dayCount
                        ? current.dayCount
                        : previousNatural.dayCount) -
                    1,
              ),
            ),
          )
        : previousNatural;
    return InsightsResolvedPeriod(
      current: current,
      previous: previous,
      isPartial: selectedIsCurrent && today.isBefore(natural.end),
      calendarPeriod: natural,
    );
  }
}

final class InsightsResolvedPeriod {
  const InsightsResolvedPeriod({
    required this.current,
    required this.previous,
    required this.isPartial,
    required this.calendarPeriod,
  });

  final InsightsDateRange current;
  final InsightsDateRange previous;
  final bool isPartial;

  /// Full selected calendar period, used for a human-readable date label.
  final InsightsDateRange calendarPeriod;
}

/// A ratio with an explicit denominator. A null value means unavailable data,
/// while 0 is a measured zero-percent result.
final class InsightsRateMetric {
  const InsightsRateMetric({
    required this.numerator,
    required this.denominator,
    required this.excludedUnknown,
  });

  final int numerator;
  final int denominator;
  final int excludedUnknown;

  double? get value => denominator == 0 ? null : numerator / denominator;
}

final class InsightReport {
  InsightReport({
    required this.period,
    required this.totalActions,
    required this.previousTotalActions,
    required this.absoluteChange,
    required Map<InsightsCategory, int> categoryTotals,
    required this.unclassifiedActionCount,
    required Map<InsightTimeBucket, int> timeBucketTotals,
    required Map<DateTime, int> dailyActionCounts,
    required Iterable<InsightsChartBucket> chartBuckets,
    required this.selfInitiatedRate,
    required this.reminderFollowThroughRate,
  }) : categoryTotals = Map.unmodifiable(categoryTotals),
       timeBucketTotals = Map.unmodifiable(timeBucketTotals),
       dailyActionCounts = Map.unmodifiable(dailyActionCounts),
       chartBuckets = List.unmodifiable(chartBuckets);

  final InsightsResolvedPeriod period;
  final int totalActions;
  final int previousTotalActions;

  /// Signed current-minus-previous delta.
  final int absoluteChange;
  final Map<InsightsCategory, int> categoryTotals;
  final int unclassifiedActionCount;
  final Map<InsightTimeBucket, int> timeBucketTotals;
  final Map<DateTime, int> dailyActionCounts;
  final List<InsightsChartBucket> chartBuckets;
  final InsightsRateMetric selfInitiatedRate;
  final InsightsRateMetric reminderFollowThroughRate;

  /// Category share of all recorded actions, including unclassified actions.
  /// Returns null when no actions were recorded in the selected period.
  double? categoryShare(InsightsCategory category) =>
      totalActions == 0 ? null : categoryTotals[category]! / totalActions;
}

/// One chart bucket bounded to dates with elapsed reporting history.
final class InsightsChartBucket {
  const InsightsChartBucket({required this.range, required this.actionCount});

  final InsightsDateRange range;
  final int actionCount;
}

/// A day in a consistency window. A null count means that history coverage for
/// that local date is unknown; zero is a measured day with no logged actions.
final class InsightsConsistencyDay {
  const InsightsConsistencyDay({required this.date, required this.actionCount});

  final DateTime date;
  final int? actionCount;
}

/// Fixed-length rolling view of recorded activity, preserving unknown days.
final class InsightsConsistencyWindow {
  InsightsConsistencyWindow({
    required this.range,
    required Iterable<InsightsConsistencyDay> days,
  }) : days = List.unmodifiable(days);

  final InsightsDateRange range;
  final List<InsightsConsistencyDay> days;

  int get coveredDayCount =>
      days.where((day) => day.actionCount != null).length;
  int get activeDayCount =>
      days.where((day) => (day.actionCount ?? 0) > 0).length;
}

/// Explicitly maps only typed Care metadata. It never logs or counts an
/// activity definition. Ambiguous personal gestures remain unclassified.
InsightsCategory? insightsCategoryForCareActivity(ActivityDefinition activity) {
  if (activity.generalCategory != null) {
    return insightsCategoryFor(activity.categoryCode);
  }
  return switch (activity.categoryCode.value) {
    'care.comfort' || 'care.practical_help' => InsightsCategory.care,
    'care.quality_time' => InsightsCategory.qualityTime,
    'care.preparation' => InsightsCategory.occasionPreparation,
    'care.personal_gestures' => null,
    _ => null,
  };
}

String _requiredId(String value) {
  final id = value.trim();
  if (id.isEmpty) throw ArgumentError('Identifier must not be blank.');
  return id;
}

DateTime _dateOnly(DateTime value) {
  final local = value.isUtc ? value.toLocal() : value;
  return DateTime(local.year, local.month, local.day);
}

int _calendarDaysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

InsightsDateRange _naturalRange(
  InsightsPeriodKind kind,
  DateTime today,
  CalendarDateSystem calendarSystem,
) {
  final year = calendarSystem.yearOf(today);
  final month = calendarSystem.monthOf(today);
  DateTime monthStart(int monthIndex) {
    final absolute = year * 12 + month - 1 + monthIndex;
    final nextYear = absolute ~/ 12;
    final nextMonth = absolute % 12 + 1;
    return calendarSystem.firstDayOfMonth(nextYear, nextMonth);
  }

  final start = switch (kind) {
    InsightsPeriodKind.week => today.subtract(
      Duration(days: today.weekday - 1),
    ),
    InsightsPeriodKind.month => calendarSystem.firstDayOfMonth(year, month),
    InsightsPeriodKind.quarter => monthStart(
      ((month - 1) ~/ 3) * 3 + 1 - month,
    ),
    InsightsPeriodKind.year => calendarSystem.firstDayOfYear(year),
    InsightsPeriodKind.custom => throw StateError('Custom is not natural.'),
  };
  final end = switch (kind) {
    InsightsPeriodKind.week => start.add(const Duration(days: 6)),
    InsightsPeriodKind.month => monthEnd(start, calendarSystem, 1),
    InsightsPeriodKind.quarter => monthEnd(start, calendarSystem, 3),
    InsightsPeriodKind.year =>
      calendarSystem
          .firstDayOfYear(calendarSystem.yearOf(start) + 1)
          .subtract(const Duration(days: 1)),
    InsightsPeriodKind.custom => throw StateError('Custom is not natural.'),
  };
  return InsightsDateRange(start, end);
}

InsightsDateRange _previousNaturalRange(
  InsightsPeriodKind kind,
  DateTime currentStart,
  CalendarDateSystem calendarSystem,
) {
  if (kind == InsightsPeriodKind.custom) {
    throw StateError('Custom is not natural.');
  }
  final priorDay = currentStart.subtract(const Duration(days: 1));
  return _naturalRange(kind, priorDay, calendarSystem);
}

DateTime monthEnd(DateTime start, CalendarDateSystem system, int monthCount) {
  final year = system.yearOf(start);
  final month = system.monthOf(start);
  final absolute = year * 12 + month - 1 + monthCount;
  final next = system.firstDayOfMonth(absolute ~/ 12, absolute % 12 + 1);
  return next.subtract(const Duration(days: 1));
}
