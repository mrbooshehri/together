import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/insights_demo_fixtures.dart';
import 'package:together/domain/insights_goals.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final createdAt = UtcInstant.fromDateTime(DateTime(2026, 1, 1));

  PersonalGoal goal({
    String id = 'goal',
    String title = 'Make time together',
    int target = 2,
    InsightsGoalFrequency frequency = InsightsGoalFrequency.weekly,
    InsightsCategory? category = InsightsCategory.qualityTime,
    PersonalGoalStatus status = PersonalGoalStatus.active,
    DateTime? created,
  }) => PersonalGoal(
    id: _goalId(id),
    title: title,
    description: '  A thoughtful habit.  ',
    category: category,
    targetCount: target,
    frequency: frequency,
    createdAt: UtcInstant.fromDateTime(created ?? DateTime(2026, 1, 1)),
    status: status,
  );

  test('goal validates and normalizes user text', () {
    final normalized = PersonalGoal(
      id: _goalId('goal-id'),
      title: '  A small habit  ',
      description: '   ',
      category: InsightsCategory.care,
      targetCount: 1,
      frequency: InsightsGoalFrequency.monthly,
      createdAt: createdAt,
    );

    expect(normalized.id, _goalId('goal-id'));
    expect(normalized.title, 'A small habit');
    expect(normalized.description, isNull);
    expect(
      () => PersonalGoal(
        id: _goalId('blank-title'),
        title: '   ',
        targetCount: 1,
        frequency: InsightsGoalFrequency.weekly,
        createdAt: createdAt,
      ),
      throwsArgumentError,
    );
    expect(
      () => PersonalGoal(
        id: _goalId('blank-id'),
        title: 'Habit',
        targetCount: 1,
        frequency: InsightsGoalFrequency.weekly,
        createdAt: createdAt,
      ),
      returnsNormally,
    );
    expect(
      PersonalGoalCompletionMetadata(completedAt: createdAt, note: '   ').note,
      isNull,
    );
    expect(
      () => PersonalGoal(
        id: _goalId('invalid-target'),
        title: 'Habit',
        targetCount: 0,
        frequency: InsightsGoalFrequency.weekly,
        createdAt: createdAt,
      ),
      throwsArgumentError,
    );
  });

  test('canonical goal round trips and counts effective eligible history from creation', () {
    final id = _goalId('canonical-goal');
    final start = UtcInstant.fromDateTime(DateTime.utc(2026, 12, 8, 12));
    final canonicalGoal = PersonalGoal(
      id: id,
      title: 'Make room for care',
      category: InsightsCategory.care,
      targetCount: 2,
      frequency: InsightsGoalFrequency.weekly,
      createdAt: start,
    );
    expect(PersonalGoal.fromJson(canonicalGoal.toJson()).id, id);
    final snapshot = ActivitySnapshot(
      activityName: 'Make tea',
      categoryCode: ActivityCategoryCode.activityCare,
      careCategoryCode: ActivityCategoryCode.careComfort,
      contextCodes: [ActivityContextCode.anyTime],
      estimatedDurationMinutes: null,
      requiresPreparation: false,
    );
    final prior = RecordedAction(
      id: _goalId('prior-action'),
      occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 8, 11)),
      originalLocalDate: LocalDate(2026, 12, 8),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: snapshot,
      categoryCode: ActivityCategoryCode.activityCare,
      origin: RecordedActionOrigin.selfInitiated,
    );
    final eligible = RecordedAction(
      id: _goalId('eligible-action'),
      occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 8, 13)),
      originalLocalDate: LocalDate(2026, 12, 8),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: snapshot,
      categoryCode: ActivityCategoryCode.activityCare,
      origin: RecordedActionOrigin.selfInitiated,
    );
    final corrected = eligible.corrected(
      id: _goalId('eligible-action-corrected'),
      occurredAt: eligible.occurredAt,
      originalLocalDate: eligible.originalLocalDate,
      timeZoneId: eligible.timeZoneId,
      snapshot: eligible.snapshot,
      categoryCode: eligible.categoryCode,
      origin: eligible.origin,
    );
    final progress = InsightsGoalCalculator.calculateRecorded(
      goal: canonicalGoal,
      history: RecordedActionHistory([prior, eligible, corrected]),
      now: DateTime(2026, 12, 9),
    );
    expect(progress.actionCount, 1);
    expect(progress.targetReached, isFalse);
  });

  test(
    'weekly progress uses Monday through Sunday and excludes future dates',
    () {
      final monday = DateTime(2026, 12, 7);
      final actions = [
        InsightActionRecord(
          id: 'before',
          occurredAt: DateTime(2026, 12, 6),
          category: InsightsCategory.qualityTime,
        ),
        InsightActionRecord(
          id: 'monday',
          occurredAt: monday,
          category: InsightsCategory.qualityTime,
        ),
        InsightActionRecord(
          id: 'today',
          occurredAt: DateTime(2026, 12, 9),
          category: InsightsCategory.qualityTime,
        ),
        InsightActionRecord(
          id: 'future',
          occurredAt: DateTime(2026, 12, 10),
          category: InsightsCategory.qualityTime,
        ),
      ];
      final progress = InsightsGoalCalculator.calculate(
        goal: goal(target: 2),
        actions: actions,
        now: DateTime(2026, 12, 9, 18),
      );

      expect(progress.window.start, monday);
      expect(progress.window.end, DateTime(2026, 12, 13));
      expect(progress.actionCount, 2);
      expect(progress.targetReached, isTrue);
      expect(progress.ratio, 1);
    },
  );

  test('monthly progress handles leap day and category filtering', () {
    final progress = InsightsGoalCalculator.calculate(
      goal: goal(
        frequency: InsightsGoalFrequency.monthly,
        category: InsightsCategory.care,
        created: DateTime(2024, 1, 1),
      ),
      actions: [
        InsightActionRecord(
          id: 'care-feb-1',
          occurredAt: DateTime(2024, 2, 1),
          category: InsightsCategory.care,
        ),
        InsightActionRecord(
          id: 'care-leap',
          occurredAt: DateTime(2024, 2, 29),
          category: InsightsCategory.care,
        ),
        InsightActionRecord(
          id: 'other',
          occurredAt: DateTime(2024, 2, 10),
          category: InsightsCategory.romance,
        ),
        InsightActionRecord(
          id: 'unclassified',
          occurredAt: DateTime(2024, 2, 4),
        ),
        InsightActionRecord(
          id: 'future',
          occurredAt: DateTime(2024, 3, 1),
          category: InsightsCategory.care,
        ),
      ],
      now: DateTime(2024, 2, 29),
    );

    expect(progress.window.start, DateTime(2024, 2, 1));
    expect(progress.window.end, DateTime(2024, 2, 29));
    expect(progress.actionCount, 2);
  });

  test('all-category goal counts unclassified actions once', () {
    final actions = [
      InsightActionRecord(id: 'a', occurredAt: DateTime(2026, 12, 8)),
      InsightActionRecord(
        id: 'a',
        occurredAt: DateTime(2026, 12, 8),
        category: InsightsCategory.care,
      ),
      InsightActionRecord(
        id: 'b',
        occurredAt: DateTime(2026, 12, 9),
        category: InsightsCategory.care,
      ),
    ];
    final progress = InsightsGoalCalculator.calculate(
      goal: goal(category: null),
      actions: actions,
      now: DateTime(2026, 12, 9),
    );
    expect(progress.actionCount, 2);
  });

  test(
    'measured zero, unavailable history, paused and exceeded stay distinct',
    () {
      final empty = InsightsGoalCalculator.calculate(
        goal: goal(),
        actions: const [],
        now: DateTime(2026, 12, 9),
      );
      final unavailable = InsightsGoalCalculator.calculate(
        goal: goal(),
        actions: null,
        now: DateTime(2026, 12, 9),
      );
      final paused = InsightsGoalCalculator.calculate(
        goal: goal(status: PersonalGoalStatus.paused),
        actions: const [],
        now: DateTime(2026, 12, 9),
      );
      final exceeded = InsightsGoalCalculator.calculate(
        goal: goal(target: 1),
        actions: [
          for (var index = 0; index < 3; index++)
            InsightActionRecord(
              id: 'over-$index',
              occurredAt: DateTime(2026, 12, 9, index),
              category: InsightsCategory.qualityTime,
            ),
        ],
        now: DateTime(2026, 12, 9),
      );

      expect(empty.actionCount, 0);
      expect(empty.ratio, 0);
      expect(unavailable.actionCount, isNull);
      expect(unavailable.ratio, isNull);
      expect(paused.isPaused, isTrue);
      expect(paused.actionCount, isNull);
      expect(exceeded.actionCount, 3);
      expect(exceeded.ratio, 1);
      expect(exceeded.targetReached, isTrue);
    },
  );

  test('session keeps the supplied session-only definitions', () {
    final session = PersonalGoalSession(goals: [goal()]);
    expect(session.goals.single.title, 'Make time together');
    expect(PersonalGoalSession().goals, isEmpty);
    expect(() => session.goals.clear(), throwsUnsupportedError);
    expect(
      () => PersonalGoalSession(goals: [goal(), goal()]),
      throwsArgumentError,
    );
  });

  test('goal fixtures are subordinate to the existing debug demo flag', () {
    final now = DateTime(2026, 12, 9);
    expect(
      InsightsDemoFixtures.createIfEnabled(now: now) == null,
      isNot(InsightsDemoFixtures.enabled),
    );
    expect(
      InsightsDemoFixtures.create(
        now: now,
        goalScenario: 'empty',
      ).goalSession.goals,
      isEmpty,
    );
    expect(
      InsightsDemoFixtures.create(now: now, goalScenario: 'paused')
          .goalSession
          .goals
          .every((goal) => goal.status == PersonalGoalStatus.paused),
      isTrue,
    );
    final unavailable = InsightsDemoFixtures.create(
      now: now,
      goalScenario: 'unavailable',
    );
    expect(unavailable.goalSession.goals, isNotEmpty);
    expect(unavailable.goalHistoryAvailable, isFalse);
  });
}

UuidV4 _goalId(String label) {
  var hash = 2166136261;
  for (final unit in label.codeUnits) {
    hash = ((hash ^ unit) * 16777619) & 0xffffffff;
  }
  return UuidV4.parse(
    '00000000-0000-4000-8000-${hash.toString().padLeft(12, '0')}',
  );
}
