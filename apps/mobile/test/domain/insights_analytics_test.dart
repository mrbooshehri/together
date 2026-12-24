import 'package:flutter_test/flutter_test.dart';
import 'package:together/features/care/care_activity_adapter.dart';

import '../support/activity_definition_builder.dart';

import 'package:together/domain/insights_calculator.dart';
import 'package:together/domain/insights_demo_fixtures.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/domain/value_types.dart';

void main() {
  test('consistency window keeps unknown coverage distinct from zero', () {
    final window = InsightsAnalyticsCalculator.consistencyWindow(
      actions: [
        InsightActionRecord(
          id: 'one',
          occurredAt: DateTime(2024, 3, 1, 18),
          category: InsightsCategory.care,
        ),
        InsightActionRecord(
          id: 'duplicate',
          occurredAt: DateTime(2024, 3, 1, 18),
        ),
        InsightActionRecord(
          id: 'duplicate',
          occurredAt: DateTime(2024, 3, 1, 18),
        ),
      ],
      through: DateTime(2024, 3, 1, 23),
      coverage: InsightsDateRange(DateTime(2024, 2, 28), DateTime(2024, 3, 1)),
    );

    expect(window.range.start, DateTime(2024, 2, 3));
    expect(window.range.end, DateTime(2024, 3, 1));
    expect(window.days, hasLength(28));
    expect(window.days.first.actionCount, isNull);
    expect(window.days[25].actionCount, 0);
    expect(window.days[26].actionCount, 0);
    expect(window.days.last.actionCount, 2);
    expect(window.coveredDayCount, 3);
    expect(window.activeDayCount, 1);
  });

  test('canonical reporting date does not shift with device timezone', () {
    final report = InsightsAnalyticsCalculator.calculate(
      actions: [
        InsightActionRecord(
          id: 'canonical-action',
          occurredAt: DateTime.utc(2026, 12, 7, 1),
          originalLocalDate: LocalDate(2026, 12, 6),
        ),
      ],
      reminders: const [],
      period: InsightsReportingPeriod.month(),
      now: DateTime(2026, 12, 7, 12),
    );

    expect(report.totalActions, 1);
    expect(report.dailyActionCounts[DateTime(2026, 12, 6)], 1);
    expect(report.dailyActionCounts[DateTime(2026, 12, 7)], 0);
  });

  group('Insights reporting periods', () {
    test('Jalali month and year periods use selected calendar boundaries', () {
      final jalaliMonth = InsightsReportingPeriod.forDate(
        InsightsPeriodKind.month,
        DateTime(2026, 3, 21),
        calendarSystem: CalendarDateSystem.jalali,
      ).resolve(DateTime(2026, 4, 2));
      expect(jalaliMonth.calendarPeriod.start, DateTime(2026, 3, 21));
      expect(jalaliMonth.calendarPeriod.end, DateTime(2026, 4, 20));

      final jalaliYear = InsightsReportingPeriod.forDate(
        InsightsPeriodKind.year,
        DateTime(2026, 3, 21),
        calendarSystem: CalendarDateSystem.jalali,
      ).resolve(DateTime(2026, 4, 2));
      expect(jalaliYear.calendarPeriod.start, DateTime(2026, 3, 21));
      expect(jalaliYear.calendarPeriod.end, DateTime(2027, 3, 20));
    });
    test('week uses Monday through the current local day', () {
      final report = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.week(),
        now: DateTime(2026, 12, 2, 14),
      );

      expect(report.period.current.start, DateTime(2026, 11, 30));
      expect(report.period.current.end, DateTime(2026, 12, 2));
      expect(report.period.previous.start, DateTime(2026, 11, 23));
      expect(report.period.previous.end, DateTime(2026, 11, 25));
    });

    test('month comparison clamps to the previous month length', () {
      final report = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.month(),
        now: DateTime(2026, 3, 31),
      );
      expect(report.period.current.start, DateTime(2026, 3, 1));
      expect(report.period.current.end, DateTime(2026, 3, 31));
      expect(report.period.previous.start, DateTime(2026, 2, 1));
      expect(report.period.previous.end, DateTime(2026, 2, 28));
    });

    test('year periods and leap-day boundaries use calendar dates', () {
      final leap = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.year(),
        now: DateTime(2024, 2, 29),
      );
      expect(leap.period.current.start, DateTime(2024, 1, 1));
      expect(leap.period.current.end, DateTime(2024, 2, 29));
      expect(leap.period.previous.start, DateTime(2023, 1, 1));
      expect(leap.period.previous.end, DateTime(2023, 3, 1));

      final quarter = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.quarter(),
        now: DateTime(2026, 5, 4),
      );
      expect(quarter.period.current.start, DateTime(2026, 4, 1));
      expect(quarter.period.previous.start, DateTime(2026, 1, 1));
      expect(quarter.period.previous.end, DateTime(2026, 2, 3));
    });

    test('custom ranges compare an equal preceding number of days', () {
      final report = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.custom(
          DateTime(2026, 11, 28),
          DateTime(2026, 12, 2),
        ),
        now: DateTime(2026, 12, 2),
      );
      expect(report.period.current.dayCount, 5);
      expect(report.period.previous.start, DateTime(2026, 11, 23));
      expect(report.period.previous.end, DateTime(2026, 11, 27));
    });

    test('custom future end is elapsed only through today', () {
      final result = InsightsReportingPeriod.custom(
        DateTime(2026, 11, 28),
        DateTime(2026, 12, 5),
      ).resolve(DateTime(2026, 12, 2));
      expect(result.current.end, DateTime(2026, 12, 2));
      expect(result.previous.dayCount, result.current.dayCount);
    });

    test('historical natural periods are complete calendar ranges', () {
      final resolved = InsightsReportingPeriod.forDate(
        InsightsPeriodKind.month,
        DateTime(2026, 11, 12),
      ).resolve(DateTime(2026, 12, 1));
      expect(resolved.current.start, DateTime(2026, 11, 1));
      expect(resolved.current.end, DateTime(2026, 11, 30));
      expect(resolved.calendarPeriod.end, DateTime(2026, 11, 30));
      expect(resolved.previous.start, DateTime(2026, 10, 1));
      expect(resolved.previous.end, DateTime(2026, 10, 31));
      expect(resolved.isPartial, isFalse);

      expect(
        () => InsightsReportingPeriod.forDate(
          InsightsPeriodKind.year,
          DateTime(2027, 1, 1),
        ).resolve(DateTime(2026, 12, 1)),
        throwsArgumentError,
      );
    });
  });

  group('Insights calculations', () {
    test('empty totals are zero while unavailable ratios are null', () {
      final report = _calculate(
        actions: const [],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(report.totalActions, 0);
      expect(report.previousTotalActions, 0);
      expect(report.absoluteChange, 0);
      expect(report.unclassifiedActionCount, 0);
      expect(report.selfInitiatedRate.value, isNull);
      expect(report.reminderFollowThroughRate.value, isNull);
      expect(
        report.dailyActionCounts.values.every((count) => count == 0),
        isTrue,
      );
    });

    test(
      'counts each stable action id once and retains unclassified actions',
      () {
        final report = _calculate(
          actions: [
            _action('a', DateTime(2026, 12, 1, 9), InsightsCategory.care),
            _action('a', DateTime(2026, 12, 1, 10), InsightsCategory.romance),
            _action('b', DateTime(2026, 12, 1, 11), null),
          ],
          reminders: const [],
          now: DateTime(2026, 12, 1),
        );
        expect(report.totalActions, 2);
        expect(report.unclassifiedActionCount, 1);
        expect(report.categoryTotals[InsightsCategory.care], 1);
        expect(report.categoryTotals[InsightsCategory.romance], 0);
      },
    );

    test('aggregates time buckets and every daily date', () {
      final report = _calculate(
        actions: [
          _action(
            'morning',
            DateTime(2026, 12, 1, 11, 59),
            InsightsCategory.care,
          ),
          _action(
            'afternoon',
            DateTime(2026, 12, 1, 12),
            InsightsCategory.care,
          ),
          _action('evening', DateTime(2026, 12, 1, 18), InsightsCategory.care),
        ],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(report.timeBucketTotals[InsightTimeBucket.morning], 1);
      expect(report.timeBucketTotals[InsightTimeBucket.afternoon], 1);
      expect(report.timeBucketTotals[InsightTimeBucket.evening], 1);
      expect(report.dailyActionCounts[DateTime(2026, 12, 1)], 3);
    });

    test('month chart buckets follow calendar weeks and clip to month', () {
      final actions = [
        _action('nov-first', DateTime(2026, 11, 1), InsightsCategory.care),
        _action('nov-last', DateTime(2026, 11, 30), InsightsCategory.care),
        _action('dec-future', DateTime(2026, 12, 2), InsightsCategory.care),
      ];
      final report = InsightsAnalyticsCalculator.calculate(
        actions: actions,
        reminders: const [],
        period: InsightsReportingPeriod.forDate(
          InsightsPeriodKind.month,
          DateTime(2026, 11, 1),
        ),
        now: DateTime(2026, 12, 1),
      );

      expect(report.chartBuckets, hasLength(6));
      expect(report.chartBuckets.first.range.start, DateTime(2026, 11, 1));
      expect(report.chartBuckets.first.range.end, DateTime(2026, 11, 1));
      expect(report.chartBuckets.last.range.start, DateTime(2026, 11, 30));
      expect(report.chartBuckets.last.range.end, DateTime(2026, 11, 30));
      expect(report.chartBuckets.map((bucket) => bucket.actionCount).toList(), [
        1,
        0,
        0,
        0,
        0,
        1,
      ]);
      expect(
        report.chartBuckets.fold<int>(
          0,
          (sum, bucket) => sum + bucket.actionCount,
        ),
        report.totalActions,
      );
    });

    test('week uses elapsed daily buckets and year uses elapsed months', () {
      final week = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.week(),
        now: DateTime(2026, 12, 2),
      );
      expect(week.chartBuckets, hasLength(3));
      expect(week.chartBuckets.last.range.start, DateTime(2026, 12, 2));

      final year = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.year(),
        now: DateTime(2026, 12, 1),
      );
      expect(year.chartBuckets, hasLength(12));
      expect(year.chartBuckets.last.range.start, DateTime(2026, 12, 1));
      expect(year.chartBuckets.last.range.end, DateTime(2026, 12, 1));
    });

    test('month charts support four, five and six calendar weeks', () {
      final cases = <DateTime, int>{
        DateTime(2021, 2, 1): 4,
        DateTime(2026, 4, 1): 5,
        DateTime(2026, 11, 1): 6,
      };
      for (final entry in cases.entries) {
        final report = InsightsAnalyticsCalculator.calculate(
          actions: const [],
          reminders: const [],
          period: InsightsReportingPeriod.forDate(
            InsightsPeriodKind.month,
            entry.key,
          ),
          now: DateTime(entry.key.year, entry.key.month + 1, 1),
        );
        expect(report.chartBuckets, hasLength(entry.value));
        expect(
          report.chartBuckets.fold<int>(
            0,
            (sum, bucket) => sum + bucket.actionCount,
          ),
          report.totalActions,
        );
      }
    });

    test('quarter charts use three month buckets', () {
      final report = InsightsAnalyticsCalculator.calculate(
        actions: const [],
        reminders: const [],
        period: InsightsReportingPeriod.forDate(
          InsightsPeriodKind.quarter,
          DateTime(2026, 11, 1),
        ),
        now: DateTime(2026, 12, 1),
      );
      expect(report.chartBuckets, hasLength(3));
      expect(report.chartBuckets.first.range.start, DateTime(2026, 10, 1));
      expect(report.chartBuckets.last.range.end, DateTime(2026, 12, 1));
    });

    test('category shares include unclassified actions in the denominator', () {
      final report = _calculate(
        actions: [
          _action('share-a', DateTime(2026, 12, 1), InsightsCategory.care),
          _action('share-b', DateTime(2026, 12, 1), InsightsCategory.care),
          _action('share-c', DateTime(2026, 12, 1), null),
        ],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(report.categoryShare(InsightsCategory.care), 2 / 3);
      expect(report.categoryShare(InsightsCategory.romance), 0);
      final empty = _calculate(
        actions: const [],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(empty.categoryShare(InsightsCategory.surprises), isNull);
    });

    test('calculates self-initiated ratio only over known origins', () {
      final report = _calculate(
        actions: [
          _action(
            'self',
            DateTime(2026, 12, 1),
            null,
            origin: InsightActionOrigin.selfInitiated,
          ),
          _action(
            'suggested',
            DateTime(2026, 12, 1),
            null,
            origin: InsightActionOrigin.suggested,
          ),
          _action('unknown', DateTime(2026, 12, 1), null),
        ],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(report.selfInitiatedRate.numerator, 1);
      expect(report.selfInitiatedRate.denominator, 2);
      expect(report.selfInitiatedRate.value, 0.5);
    });

    test('known zero self-initiated ratio differs from unavailable', () {
      final report = _calculate(
        actions: [
          _action(
            'suggested',
            DateTime(2026, 12, 1),
            null,
            origin: InsightActionOrigin.suggested,
          ),
        ],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(report.selfInitiatedRate.value, 0);
    });

    test('reminder follow-through excludes pending and deduplicates ids', () {
      final report = _calculate(
        actions: const [],
        reminders: [
          InsightReminderOutcomeRecord(
            id: 'r1',
            dueAt: DateTime(2026, 12, 1),
            outcome: InsightReminderOutcome.followedThrough,
          ),
          InsightReminderOutcomeRecord(
            id: 'r2',
            dueAt: DateTime(2026, 12, 1),
            outcome: InsightReminderOutcome.notFollowedThrough,
          ),
          InsightReminderOutcomeRecord(
            id: 'r3',
            dueAt: DateTime(2026, 12, 1),
            outcome: InsightReminderOutcome.pending,
          ),
          InsightReminderOutcomeRecord(
            id: 'r1',
            dueAt: DateTime(2026, 12, 1),
            outcome: InsightReminderOutcome.notFollowedThrough,
          ),
        ],
        now: DateTime(2026, 12, 1),
      );
      expect(report.reminderFollowThroughRate.numerator, 1);
      expect(report.reminderFollowThroughRate.denominator, 2);
      expect(report.reminderFollowThroughRate.value, 0.5);
    });

    test('actions outside the selected period do not contribute', () {
      final report = _calculate(
        actions: [
          _action('today', DateTime(2026, 12, 1, 23), InsightsCategory.care),
          _action('tomorrow', DateTime(2026, 12, 2), InsightsCategory.care),
        ],
        reminders: const [],
        now: DateTime(2026, 12, 1, 1),
      );
      expect(report.totalActions, 1);
    });

    test(
      'returns current and previous comparable totals with signed change',
      () {
        final report = InsightsAnalyticsCalculator.calculate(
          actions: [
            _action(
              'previous-one',
              DateTime(2026, 11, 1),
              InsightsCategory.care,
            ),
            _action(
              'current-one',
              DateTime(2026, 12, 1),
              InsightsCategory.care,
            ),
            _action('current-two', DateTime(2026, 12, 1, 15), null),
          ],
          reminders: const [],
          period: InsightsReportingPeriod.month(),
          now: DateTime(2026, 12, 1),
        );
        expect(report.totalActions, 2);
        expect(report.previousTotalActions, 1);
        expect(report.absoluteChange, 1);
        expect(
          report.totalActions,
          report.categoryTotals.values.fold<int>(0, (a, b) => a + b) +
              report.unclassifiedActionCount,
        );
      },
    );
  });

  test(
    'demo fixture is relative to injected date and isolated from library data',
    () {
      final now = DateTime(2030, 3, 14);
      final fixture = InsightsDemoFixtures.create(now: now);
      final today = DateTime(now.year, now.month, now.day);
      expect(fixture.actions, isNotEmpty);
      expect(
        fixture.actions.every(
          (action) => !DateTime(
            action.occurredAt.year,
            action.occurredAt.month,
            action.occurredAt.day,
          ).isAfter(today),
        ),
        isTrue,
      );
      expect(
        fixture.actions.map((a) => a.id).toSet().length,
        fixture.actions.length,
      );
      final report = fixture.report(now: now);
      expect(
        report.totalActions,
        greaterThanOrEqualTo(InsightsCategory.values.length),
      );
      expect(report.categoryTotals.values.every((count) => count > 0), isTrue);
      final previousYear = fixture.report(
        now: now,
        period: InsightsReportingPeriod.forDate(
          InsightsPeriodKind.year,
          DateTime(now.year - 1, 6),
        ),
      );
      expect(previousYear.totalActions, InsightsCategory.values.length);
      expect(
        fixture.actions.every((a) => !a.id.startsWith('activity-definition-')),
        isTrue,
      );
      expect(
        InsightsDemoFixtures.createIfEnabled(now: now),
        InsightsDemoFixtures.enabled ? isNotNull : isNull,
      );
    },
  );

  test(
    'typed Care mapping is explicit and definitions are not logged actions',
    () {
      final comfort =
          testActivityDefinition(
            id: 'comfort',
            name: 'Comfort activity',
            category: ActivityCategory.comfort,
          ).copyWith(
            categoryCode: ActivityCategoryCode.careComfort,
            clearCareCategoryCode: true,
          );
      final preparation =
          testActivityDefinition(
            id: 'preparation',
            name: 'Prepare essentials',
            category: ActivityCategory.preparation,
            context: CareContext.periodPreparation,
          ).copyWith(
            categoryCode: ActivityCategoryCode.carePreparation,
            clearCareCategoryCode: true,
          );
      final ambiguous =
          testActivityDefinition(
            id: 'gesture',
            name: 'Personal gesture',
            category: ActivityCategory.personalGestures,
          ).copyWith(
            categoryCode: ActivityCategoryCode.carePersonalGestures,
            clearCareCategoryCode: true,
          );
      expect(insightsCategoryForCareActivity(comfort), InsightsCategory.care);
      expect(
        insightsCategoryForCareActivity(preparation),
        InsightsCategory.occasionPreparation,
      );
      expect(insightsCategoryForCareActivity(ambiguous), isNull);

      final report = _calculate(
        actions: const [],
        reminders: const [],
        now: DateTime(2026, 12, 1),
      );
      expect(report.totalActions, 0);
    },
  );

  test('custom ranges reject a future start and reversed bounds', () {
    expect(
      () => InsightsReportingPeriod.custom(
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 4),
      ).resolve(DateTime(2026, 12, 1)),
      throwsArgumentError,
    );
    expect(
      () => InsightsReportingPeriod.custom(
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 1),
      ),
      throwsArgumentError,
    );
  });
}

InsightReport _calculate({
  required Iterable<InsightActionRecord> actions,
  required Iterable<InsightReminderOutcomeRecord> reminders,
  required DateTime now,
}) => InsightsAnalyticsCalculator.calculate(
  actions: actions,
  reminders: reminders,
  period: InsightsReportingPeriod.month(),
  now: now,
);

InsightActionRecord _action(
  String id,
  DateTime occurredAt,
  InsightsCategory? category, {
  InsightActionOrigin? origin,
}) => InsightActionRecord(
  id: id,
  occurredAt: occurredAt,
  category: category,
  origin: origin,
);
