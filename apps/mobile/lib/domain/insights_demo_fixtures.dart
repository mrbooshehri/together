import 'insights_calculator.dart';
import 'insights_goals.dart';
import 'insights_models.dart';
import '../app/demo_configuration.dart';
import 'value_types.dart';

/// Fictional analytics examples. Callers must gate these fixtures behind the
/// existing debug-only demo convention; normal-mode state stays empty.
final class InsightsDemoFixtures {
  const InsightsDemoFixtures._();

  /// Follow the application's compile-time demo-flag convention while keeping
  /// this domain library independent from Flutter imports.
  static const enabled = DemoConfiguration.insights;

  /// Selects one synthetic goal presentation while remaining subordinate to
  /// the existing debug-only Insights demo flag.
  static const goalScenarioName = String.fromEnvironment(
    'INSIGHTS_DEMO_GOAL_STATE',
    defaultValue: 'active',
  );

  /// Returns no synthetic history unless explicitly enabled in debug mode.
  static InsightsDemoFixture? createIfEnabled({required DateTime now}) =>
      enabled ? create(now: now, goalScenario: goalScenarioName) : null;

  /// Builds synthetic records for tests or an enabled debug-only preview.
  static InsightsDemoFixture create({
    required DateTime now,
    String goalScenario = 'active',
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final categories = InsightsCategory.values;
    final origins = <InsightActionOrigin?>[
      InsightActionOrigin.selfInitiated,
      InsightActionOrigin.selfInitiated,
      InsightActionOrigin.suggested,
      InsightActionOrigin.reminder,
      null,
      InsightActionOrigin.suggested,
    ];
    final hours = [9, 18, 13, 10, 20, 16];
    final monthStart = DateTime(today.year, today.month);
    final actions = <InsightActionRecord>[
      for (var index = 0; index < categories.length; index++)
        InsightActionRecord(
          id: 'demo-action-${categories[index].name}',
          occurredAt: DateTime(
            today.year,
            today.month,
            1 + ((today.day - 1) * index ~/ (categories.length - 1)),
            hours[index],
          ),
          category: categories[index],
          origin: origins[index],
        ),
      for (var index = 0; index < categories.length; index++)
        InsightActionRecord(
          id: 'demo-action-previous-year-${categories[index].name}',
          occurredAt: DateTime(
            today.year - 1,
            index + 1,
            today.day < DateTime(today.year - 1, index + 2, 0).day
                ? today.day
                : DateTime(today.year - 1, index + 2, 0).day,
            hours[index],
          ),
          category: categories[index],
          origin: origins[index],
        ),
      InsightActionRecord(
        id: 'demo-action-previous-month',
        occurredAt: DateTime(today.year, today.month - 1, 1, 11),
        category: InsightsCategory.care,
        origin: InsightActionOrigin.selfInitiated,
      ),
      InsightActionRecord(
        id: 'demo-action-previous-week-one',
        occurredAt: DateTime(
          today.year,
          today.month,
          today.day - today.weekday - 6,
          12,
        ),
        category: InsightsCategory.qualityTime,
        origin: InsightActionOrigin.suggested,
      ),
      InsightActionRecord(
        id: 'demo-action-previous-week-two',
        occurredAt: DateTime(
          today.year,
          today.month,
          today.day - today.weekday - 5,
          19,
        ),
        category: InsightsCategory.communication,
        origin: InsightActionOrigin.selfInitiated,
      ),
    ];
    final reminderDay = today.day > 3 ? today.day - 3 : monthStart.day;
    final secondReminderDay = today.day > 6 ? today.day - 6 : monthStart.day;
    final reminders = <InsightReminderOutcomeRecord>[
      InsightReminderOutcomeRecord(
        id: 'demo-reminder-followed',
        dueAt: DateTime(today.year, today.month, reminderDay, 10),
        outcome: InsightReminderOutcome.followedThrough,
      ),
      InsightReminderOutcomeRecord(
        id: 'demo-reminder-not-followed',
        dueAt: DateTime(today.year, today.month, secondReminderDay, 14),
        outcome: InsightReminderOutcome.notFollowedThrough,
      ),
      InsightReminderOutcomeRecord(
        id: 'demo-reminder-pending',
        dueAt: today,
        outcome: InsightReminderOutcome.pending,
      ),
    ];
    final oldGoalDate = UtcInstant.fromDateTime(
      today.subtract(const Duration(days: 60)),
    );
    final activeGoals = <PersonalGoal>[
      PersonalGoal(
        id: _goalId(101),
        title: 'Make room for a quiet evening',
        description: 'Choose a little time to enjoy together.',
        category: InsightsCategory.qualityTime,
        targetCount: 1,
        frequency: InsightsGoalFrequency.weekly,
        createdAt: oldGoalDate,
      ),
      PersonalGoal(
        id: _goalId(102),
        title: 'Check in with one another',
        category: InsightsCategory.communication,
        targetCount: 2,
        frequency: InsightsGoalFrequency.monthly,
        createdAt: oldGoalDate,
      ),
      PersonalGoal(
        id: _goalId(103),
        title: 'Make space for thoughtful moments',
        targetCount: 4,
        frequency: InsightsGoalFrequency.monthly,
        createdAt: oldGoalDate,
      ),
    ];
    final pausedGoals = <PersonalGoal>[
      PersonalGoal(
        id: _goalId(104),
        title: 'Make a little time for care',
        category: InsightsCategory.care,
        targetCount: 2,
        frequency: InsightsGoalFrequency.weekly,
        createdAt: oldGoalDate,
        status: PersonalGoalStatus.paused,
      ),
      PersonalGoal(
        id: _goalId(105),
        title: 'Plan a small thoughtful gesture',
        category: InsightsCategory.romance,
        targetCount: 1,
        frequency: InsightsGoalFrequency.monthly,
        createdAt: oldGoalDate,
        status: PersonalGoalStatus.paused,
      ),
    ];
    final goals = switch (goalScenario) {
      'empty' => const <PersonalGoal>[],
      'paused' => pausedGoals,
      'completed' => [activeGoals.first],
      'unavailable' => activeGoals.take(2).toList(growable: false),
      _ => [...activeGoals, pausedGoals.first],
    };
    return InsightsDemoFixture(
      actions: actions,
      reminders: reminders,
      historyCoverage: InsightsDateRange(DateTime(today.year - 1, 1, 1), today),
      goalSession: PersonalGoalSession(goals: goals),
      goalHistoryAvailable: goalScenario != 'unavailable',
    );
  }
}

UuidV4 _goalId(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

final class InsightsDemoFixture {
  InsightsDemoFixture({
    required Iterable<InsightActionRecord> actions,
    required Iterable<InsightReminderOutcomeRecord> reminders,
    this.historyCoverage,
    PersonalGoalSession? goalSession,
    this.goalHistoryAvailable = true,
  }) : actions = List.unmodifiable(actions),
       reminders = List.unmodifiable(reminders),
       goalSession = goalSession ?? PersonalGoalSession();

  final List<InsightActionRecord> actions;
  final List<InsightReminderOutcomeRecord> reminders;
  final InsightsDateRange? historyCoverage;
  final PersonalGoalSession goalSession;
  final bool goalHistoryAvailable;

  InsightReport report({
    required DateTime now,
    InsightsReportingPeriod? period,
  }) => InsightsAnalyticsCalculator.calculate(
    actions: actions,
    reminders: reminders,
    period: period ?? InsightsReportingPeriod.month(),
    now: now,
  );
}
