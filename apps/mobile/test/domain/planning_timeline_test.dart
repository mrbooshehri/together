import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/planning_timeline.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000101');
  final at = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);
  UuidV4 id(int suffix) => UuidV4.parse(
    '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
  );

  MomentPlan plan({LocalDate? target}) => MomentPlan(
    id: planId,
    title: 'A special day',
    planType: PlanType.special,
    specialPlanCategory: SpecialPlanCategory.celebration,
    scheduleAnchor: PlanScheduleAnchor.standalone(date: target),
    createdAt: at,
    modifiedAt: at,
  );

  PlanStep task(
    int suffix,
    String title,
    LocalDate? deadline, {
    PlanStepStatus status = PlanStepStatus.pending,
  }) => PlanStep(
    id: id(suffix),
    planId: planId,
    title: title,
    isRequired: false,
    deadline: deadline,
    status: status,
  );

  PlanMilestone milestone(
    int suffix,
    String name,
    LocalDate? date, {
    PlanMilestoneStatus status = PlanMilestoneStatus.upcoming,
  }) => PlanMilestone(
    id: id(suffix),
    planId: planId,
    name: name,
    targetDate: date,
    notes: null,
    status: status,
    createdAt: at,
    updatedAt: at,
  );

  test('projects dated and undated records once in local-date order', () {
    final earlier = task(102, 'Earlier task', LocalDate(2027, 1, 2));
    final sameDateMilestone = milestone(
      103,
      'Milestone',
      LocalDate(2027, 1, 2),
    );
    final undatedTask = task(104, 'Undated task', null);
    final undatedMilestone = milestone(105, 'Undated milestone', null);
    final result = PlanTimelineProjection.calculate(
      plan: plan(target: LocalDate(2027, 2, 1)),
      tasks: [earlier, undatedTask],
      dependencies: const [],
      milestones: [sameDateMilestone, undatedMilestone],
      today: LocalDate(2027, 1, 1),
    );
    expect(result.dated.map((entry) => entry.title), [
      'Earlier task',
      'Milestone',
      'A special day',
    ]);
    expect(result.undated.map((entry) => entry.title), [
      'Undated task',
      'Undated milestone',
    ]);
    expect(result.taskCount, 2);
    expect(result.milestoneCount, 2);
  });

  test('same-date tie order is deterministic and overdue excludes today', () {
    final yesterday = task(106, 'Yesterday', LocalDate(2027, 1, 4));
    final todayTask = task(107, 'Today', LocalDate(2027, 1, 5));
    final secondTodayTask = task(112, 'Also today', LocalDate(2027, 1, 5));
    final todayMilestone = milestone(
      108,
      'Today milestone',
      LocalDate(2027, 1, 5),
    );
    final pastUpcomingMilestone = milestone(
      113,
      'Past milestone',
      LocalDate(2027, 1, 4),
    );
    final result = PlanTimelineProjection.calculate(
      plan: plan(),
      tasks: [todayTask, yesterday, secondTodayTask],
      dependencies: const [],
      milestones: [todayMilestone, pastUpcomingMilestone],
      today: LocalDate(2027, 1, 5),
    );
    expect(result.dated.map((entry) => entry.title), [
      'Yesterday',
      'Past milestone',
      'Today',
      'Also today',
      'Today milestone',
    ]);
    expect(result.dated.first.overdue, isTrue);
    expect(result.dated[1].overdue, isTrue);
    expect(result.dated[2].overdue, isFalse);
    expect(result.dated[3].overdue, isFalse);
    expect(result.dated[4].overdue, isFalse);
    expect(result.nextUpcoming?.title, 'Today');
  });

  test('chronological ordering crosses month and year boundaries', () {
    final january = task(114, 'New year', LocalDate(2027, 1, 1));
    final december = task(115, 'Year end', LocalDate(2026, 12, 31));
    final result = PlanTimelineProjection.calculate(
      plan: plan(),
      tasks: [january, december],
      dependencies: const [],
      milestones: const [],
      today: LocalDate(2026, 12, 30),
    );
    expect(result.dated.map((entry) => entry.title), ['Year end', 'New year']);
  });

  test('readiness and canonical statuses remain distinct', () {
    final blocked = task(109, 'Blocked', LocalDate(2027, 1, 5));
    final prerequisite = task(110, 'Prerequisite', LocalDate(2027, 1, 4));
    final result = PlanTimelineProjection.calculate(
      plan: plan(),
      tasks: [blocked, prerequisite],
      dependencies: [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: prerequisite.id,
          dependentStepId: blocked.id,
        ),
      ],
      milestones: [
        milestone(
          111,
          'Reached',
          LocalDate(2027, 1, 3),
          status: PlanMilestoneStatus.reached,
        ),
      ],
      today: LocalDate(2027, 1, 5),
    );
    final blockedEntry = result.dated.firstWhere(
      (entry) => entry.title == 'Blocked',
    );
    expect(blockedEntry.status, 'pending');
    expect(blockedEntry.readiness, PlanStepReadiness.blocked);
    expect(
      result.dated.firstWhere((entry) => entry.title == 'Reached').overdue,
      isFalse,
    );
  });

  test('plan without date is not fabricated into either collection', () {
    final result = PlanTimelineProjection.calculate(
      plan: plan(),
      tasks: const [],
      dependencies: const [],
      milestones: const [],
      today: LocalDate(2027, 1, 1),
    );
    expect(result.dated, isEmpty);
    expect(result.undated, isEmpty);
    expect(result.nextUpcoming, isNull);
  });

  test('occasion-bound plan target uses its existing occasion local date', () {
    final occasionId = id(116);
    final occasionPlan = MomentPlan(
      id: planId,
      title: 'A special day',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.occasion(occasionId),
      createdAt: at,
      modifiedAt: at,
    );
    final targetDate = LocalDate(2027, 3, 10);
    final result = PlanTimelineProjection.calculate(
      plan: occasionPlan,
      tasks: const [],
      dependencies: const [],
      milestones: const [],
      today: LocalDate(2027, 3, 1),
      occasionTargetDate: targetDate,
    );
    expect(result.planTargetDate, targetDate);
    expect(result.dated.single.kind, PlanTimelineEntryKind.planDate);
  });
}
