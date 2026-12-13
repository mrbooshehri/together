import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final ids = _Ids();
  final today = LocalDate(2026, 12, 3);
  final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  test('Special Plan categories have stable codes and type invariants', () {
    expect(SpecialPlanCategory.values.map((category) => category.code), [
      'celebration',
      'anniversary',
      'birthday',
      'trip',
      'surprise',
      'other',
    ]);
    expect(SpecialPlanCategory.tryParse(null), isNull);
    expect(
      () => SpecialPlanCategory.tryParse('unknown'),
      throwsFormatException,
    );
    expect(
      () => MomentPlan(
        id: ids.next(),
        title: 'Uncategorized new special plan',
        planType: PlanType.special,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: now,
        modifiedAt: now,
      ),
      throwsArgumentError,
    );
    expect(
      () => MomentPlan(
        id: ids.next(),
        title: 'Simple plan with an invalid subtype',
        planType: PlanType.simple,
        specialPlanCategory: SpecialPlanCategory.other,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: now,
        modifiedAt: now,
      ),
      throwsArgumentError,
    );
    final legacy = MomentPlan(
      id: ids.next(),
      title: 'Legacy unclassified special plan',
      planType: PlanType.special,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: now,
      modifiedAt: now,
      allowLegacyUnclassifiedSpecialPlan: true,
    );
    expect(legacy.specialPlanCategory, isNull);
    expect(legacy.cancel(at: now).specialPlanCategory, isNull);
  });

  test(
    'plans support standalone and occasion anchors with approval lifecycle',
    () {
      final standalone = MomentPlan(
        id: ids.next(),
        title: 'Quiet anniversary evening',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(
          date: today,
          time: LocalTime(19, 0),
          timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        ),
        createdAt: now,
        modifiedAt: now,
        status: MomentPlanStatus.proposed,
      );
      expect(standalone.approve(at: now).status, MomentPlanStatus.approved);
      expect(
        standalone.approve(at: now).activate(at: now).status,
        MomentPlanStatus.active,
      );
      expect(
        standalone
            .approve(at: now)
            .activate(at: now)
            .requireReviewForMaterialChange()
            .status,
        MomentPlanStatus.reviewRequired,
      );
      expect(
        standalone
            .approve(at: now)
            .reviseMaterially(title: 'A different plan', modifiedAt: now)
            .status,
        MomentPlanStatus.reviewRequired,
      );
      expect(
        standalone
            .reviseMaterially(
              planType: PlanType.special,
              specialPlanCategory: SpecialPlanCategory.anniversary,
              modifiedAt: now,
            )
            .planType,
        PlanType.special,
      );
      expect(standalone.cancel(at: now).planType, PlanType.simple);
    },
  );

  test(
    'canonical planning lifecycle plans, completes, cancels and reopens',
    () {
      final draft = MomentPlan(
        id: ids.next(),
        title: 'An ordinary evening',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: now,
        modifiedAt: now,
      );
      final planned = draft.plan(at: now);
      expect(planned.status, MomentPlanStatus.planned);
      expect(planned.approvedAt, isNull);
      expect(planned.activate(at: now).status, MomentPlanStatus.active);
      final active = planned.activate(at: now);
      final completed = active.complete(
        at: now,
        stepGraph: PlanDependencyGraph(active.id, const [], steps: const []),
      );
      expect(completed.status, MomentPlanStatus.completed);
      expect(completed.completedAt, now);
      expect(completed.reopen(at: now).status, MomentPlanStatus.planned);
      expect(completed.reopen(at: now).completedAt, isNull);
      expect(
        draft.cancel(at: now).reopen(at: now).status,
        MomentPlanStatus.planned,
      );
      expect(() => active.plan(at: now), throwsStateError);
      expect(() => draft.reopen(at: now), throwsStateError);
      expect(() => draft.validateForCreation(), returnsNormally);
      final terminalSeed = MomentPlan(
        id: ids.next(),
        title: 'Terminal state cannot be a new plan',
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        planType: PlanType.simple,
        createdAt: now,
        modifiedAt: now,
        status: MomentPlanStatus.completed,
        completedAt: now,
      );
      expect(() => terminalSeed.validateForCreation(), throwsArgumentError);
    },
  );

  test('standalone plans can leave the date undecided', () {
    final anchor = PlanScheduleAnchor.standalone();
    expect(anchor.date, isNull);
    expect(anchor.time, isNull);
    expect(anchor.timeZoneId, isNull);
    expect(
      () => PlanScheduleAnchor.standalone(
        time: LocalTime(19, 0),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      ),
      throwsArgumentError,
    );
  });

  test(
    'anniversary plan links an external occasion, steps, and staged reminder',
    () {
      final occasionId = ids.next();
      final sourceId = ids.next();
      final occasion = Occasion(
        id: occasionId,
        title: 'Anniversary',
        date: LocalDate(2026, 12, 12),
        origin: OccasionOrigin.externalCalendar,
        externalReference: CalendarEventOccurrenceReference(
          sourceId: sourceId,
          providerId: 'android.calendar',
          accountScope: 'synthetic-account',
          calendarId: 'synthetic-calendar',
          eventId: 'anniversary-event',
          occurrenceKey: '2026-12-12',
        ),
      );
      final planId = ids.next();
      final prep = PlanStep(
        id: ids.next(),
        planId: planId,
        title: 'Prepare essentials',
        isRequired: true,
        sequence: 1,
        relativeOffsetMinutes: -10080,
      );
      final evening = PlanStep(
        id: ids.next(),
        planId: planId,
        title: 'Share a quiet evening',
        isRequired: true,
        sequence: 2,
      );
      final plan = MomentPlan(
        id: planId,
        title: 'Anniversary evening',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.anniversary,
        scheduleAnchor: PlanScheduleAnchor.occasion(occasion.id),
        createdAt: now,
        modifiedAt: now,
        status: MomentPlanStatus.proposed,
      );
      final graph = PlanDependencyGraph(
        planId,
        [
          PlanStepDependency(
            planId: planId,
            prerequisiteStepId: prep.id,
            dependentStepId: evening.id,
          ),
        ],
        steps: [evening, prep],
      );
      final reminder = ReminderDefinition(
        id: ids.next(),
        title: 'Anniversary preparation',
        trigger: EventReminderTrigger(
          occasionId: occasion.id,
          stages: [
            ReminderTriggerStage(id: 'one_week_before', offsetMinutes: -10080),
          ],
        ),
        recurrence: ReminderRecurrenceRule.once(date: occasion.date),
        createdAt: now,
        modifiedAt: now,
      );

      expect(plan.scheduleAnchor.occasionId, occasion.id);
      expect(graph.orderedSteps, [prep, evening]);
      expect(
        (reminder.trigger as EventReminderTrigger).occasionId,
        occasion.id,
      );
    },
  );

  test('active plan completion requires all required steps to be complete', () {
    final planId = ids.next();
    final activePlan = MomentPlan(
      id: planId,
      title: 'Anniversary plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.other,
      scheduleAnchor: PlanScheduleAnchor.standalone(date: today),
      createdAt: now,
      modifiedAt: now,
      status: MomentPlanStatus.active,
    );
    final required = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Prepare essentials',
      isRequired: true,
    );
    final incompleteGraph = PlanDependencyGraph(
      planId,
      const [],
      steps: [required],
    );
    expect(
      () => activePlan.complete(at: now, stepGraph: incompleteGraph),
      throwsStateError,
    );
    final completedGraph = PlanDependencyGraph(
      planId,
      const [],
      steps: [required.complete()],
    );
    expect(
      activePlan.complete(at: now, stepGraph: completedGraph).status,
      MomentPlanStatus.completed,
    );
    final approvedSkipGraph = PlanDependencyGraph(
      planId,
      const [],
      steps: [required.skip(explicitlyApproved: true)],
    );
    expect(
      activePlan.complete(at: now, stepGraph: approvedSkipGraph).status,
      MomentPlanStatus.completed,
    );
    expect(
      () => activePlan.complete(
        at: now,
        stepGraph: PlanDependencyGraph(
          ids.next(),
          const [],
          steps: [required.complete()],
        ),
      ),
      throwsArgumentError,
    );
  });

  test('dependency graphs reject duplicates, self, cross-plan and cycles', () {
    final planA = ids.next();
    final planB = ids.next();
    final first = ids.next();
    final second = ids.next();
    final third = ids.next();
    final duplicateStep = PlanStep(
      id: third,
      planId: planA,
      title: 'Duplicate identity',
      isRequired: false,
    );
    expect(
      () => PlanDependencyGraph(
        planA,
        const [],
        steps: [duplicateStep, duplicateStep],
      ),
      throwsArgumentError,
    );
    expect(
      () => PlanDependencyGraph(
        planA,
        [
          PlanStepDependency(
            planId: planA,
            prerequisiteStepId: first,
            dependentStepId: first,
          ),
        ],
        steps: [
          PlanStep(id: first, planId: planA, title: 'First', isRequired: true),
        ],
      ),
      throwsArgumentError,
    );
    expect(
      () => PlanDependencyGraph(
        planA,
        [
          PlanStepDependency(
            planId: planA,
            prerequisiteStepId: first,
            dependentStepId: second,
          ),
          PlanStepDependency(
            planId: planA,
            prerequisiteStepId: second,
            dependentStepId: first,
          ),
        ],
        steps: [
          PlanStep(id: first, planId: planA, title: 'First', isRequired: true),
          PlanStep(
            id: second,
            planId: planA,
            title: 'Second',
            isRequired: true,
          ),
        ],
      ),
      throwsArgumentError,
    );
    expect(
      () => PlanDependencyGraph(planA, [
        PlanStepDependency(
          planId: planB,
          prerequisiteStepId: first,
          dependentStepId: third,
        ),
      ], steps: const []),
      throwsArgumentError,
    );
    expect(
      () => PlanDependencyGraph(
        planA,
        [
          PlanStepDependency(
            planId: planA,
            prerequisiteStepId: first,
            dependentStepId: second,
          ),
          PlanStepDependency(
            planId: planA,
            prerequisiteStepId: first,
            dependentStepId: second,
          ),
        ],
        steps: [
          PlanStep(id: first, planId: planA, title: 'First', isRequired: true),
          PlanStep(
            id: second,
            planId: planA,
            title: 'Second',
            isRequired: true,
          ),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('plans may have empty graphs without inferring completion', () {
    final planId = ids.next();
    final plan = MomentPlan(
      id: planId,
      title: 'A quiet walk',
      planType: PlanType.simple,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: now,
      modifiedAt: now,
    );
    final graph = PlanDependencyGraph(planId, const [], steps: const []);

    expect(graph.orderedSteps, isEmpty);
    expect(graph.dependencies, isEmpty);
    expect(graph.canStart(ids.next(), const []), isFalse);
    expect(plan.status, MomentPlanStatus.draft);
    final activePlan = MomentPlan(
      id: planId,
      title: plan.title,
      planType: plan.planType,
      scheduleAnchor: plan.scheduleAnchor,
      createdAt: now,
      modifiedAt: now,
      status: MomentPlanStatus.active,
    );
    expect(
      activePlan.complete(at: now, stepGraph: graph).status,
      MomentPlanStatus.completed,
    );

    expect(
      () => PlanDependencyGraph(planId, [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: ids.next(),
          dependentStepId: ids.next(),
        ),
      ], steps: const []),
      throwsArgumentError,
    );
  });

  test('plan steps have deterministic explicit sequence ordering', () {
    final planId = ids.next();
    final later = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Share the evening',
      isRequired: false,
      sequence: 20,
    );
    final earlier = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Prepare essentials',
      isRequired: true,
      sequence: 10,
    );
    final graph = PlanDependencyGraph(
      planId,
      const [],
      steps: [later, earlier],
    );
    expect(graph.orderedSteps, [earlier, later]);
    expect(later.complete().sequence, 20);
  });

  test('only completed prerequisites satisfy dependent steps', () {
    final planId = ids.next();
    final preparationId = ids.next();
    final dinnerId = ids.next();
    final graph = PlanDependencyGraph(
      planId,
      [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: preparationId,
          dependentStepId: dinnerId,
        ),
      ],
      steps: [
        PlanStep(
          id: preparationId,
          planId: planId,
          title: 'Prepare essentials',
          isRequired: true,
        ),
        PlanStep(
          id: dinnerId,
          planId: planId,
          title: 'Dinner',
          isRequired: true,
        ),
      ],
    );
    final preparation = PlanStep(
      id: preparationId,
      planId: planId,
      title: 'Prepare essentials',
      isRequired: true,
    );
    expect(graph.canStart(dinnerId, [preparation]), isFalse);
    expect(() => preparation.skip(), throwsStateError);
    final approvedSkip = preparation.skip(explicitlyApproved: true);
    expect(approvedSkip.status, PlanStepStatus.skipped);
    expect(approvedSkip.requiredSkipApproved, isTrue);
    final dinner = PlanStep(
      id: dinnerId,
      planId: planId,
      title: 'Dinner',
      isRequired: true,
    );
    expect(graph.canStart(dinnerId, [approvedSkip, dinner]), isFalse);
    expect(graph.canStart(dinnerId, [preparation.cancel(), dinner]), isFalse);
    expect(graph.readinessFor(dinnerId), PlanStepReadiness.blocked);
    expect(
      graph.canStart(dinnerId, [
        approvedSkip,
        PlanStep(
          id: ids.next(),
          planId: planId,
          title: 'Foreign substitute',
          isRequired: true,
        ),
      ]),
      isFalse,
    );
    expect(
      () => PlanStep(
        id: preparationId,
        planId: planId,
        title: 'Prepare essentials',
        isRequired: true,
        status: PlanStepStatus.skipped,
      ),
      throwsArgumentError,
    );
  });

  test('dependency readiness and cycle candidates are derived', () {
    final planId = ids.next();
    final first = ids.next();
    final second = ids.next();
    final third = ids.next();
    final graph = PlanDependencyGraph(
      planId,
      [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: first,
          dependentStepId: second,
        ),
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: second,
          dependentStepId: third,
        ),
      ],
      steps: [
        PlanStep(id: first, planId: planId, title: 'First', isRequired: true),
        PlanStep(id: second, planId: planId, title: 'Second', isRequired: true),
        PlanStep(id: third, planId: planId, title: 'Third', isRequired: true),
      ],
    );
    expect(graph.readinessFor(first), PlanStepReadiness.ready);
    expect(graph.readinessFor(second), PlanStepReadiness.blocked);
    expect(
      graph.wouldIntroduceCycle(
        prerequisiteStepId: third,
        dependentStepId: first,
      ),
      isTrue,
    );
    expect(
      graph.wouldIntroduceCycle(
        prerequisiteStepId: first,
        dependentStepId: third,
      ),
      isFalse,
    );
    expect(
      graph.wouldIntroduceCycle(
        prerequisiteStepId: first,
        dependentStepId: first,
      ),
      isTrue,
    );
  });

  test('terminal plans reject material revisions', () {
    final plan = MomentPlan(
      id: ids.next(),
      title: 'Cancelled plan',
      planType: null,
      scheduleAnchor: PlanScheduleAnchor.standalone(date: today),
      status: MomentPlanStatus.cancelled,
      createdAt: now,
      modifiedAt: now,
    );
    expect(
      () => plan.reviseMaterially(title: 'Changed', modifiedAt: now),
      throwsStateError,
    );
  });

  test(
    'completed steps keep their schedule while incomplete steps can be revised',
    () {
      final planId = ids.next();
      final stepId = ids.next();
      final first = PlanStepScheduleRevision(
        id: ids.next(),
        planId: planId,
        stepId: stepId,
        sequence: 1,
        date: today,
        time: LocalTime(18, 0),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        createdAt: now,
        reason: 'initial',
      );
      final step = PlanStep(
        id: stepId,
        planId: planId,
        title: 'Set the table',
        isRequired: false,
        relativeOffsetMinutes: -60,
        scheduleRevisions: [first],
      );
      final complete = step.complete();
      expect(
        () => complete.reschedule(first.copyWith(sequence: 2)),
        throwsStateError,
      );
      expect(
        step.reschedule(first.copyWith(sequence: 2)).scheduleRevisionCount,
        2,
      );
    },
  );

  test('reopening a task preserves its recorded action reference', () {
    final planId = ids.next();
    final stepId = ids.next();
    final actionId = ids.next();
    final completed = PlanStep(
      id: stepId,
      planId: planId,
      title: 'Completed synthetic task',
      isRequired: false,
      status: PlanStepStatus.completed,
      hasCompletionHistory: true,
      recordedActionId: actionId,
      createdAt: now,
      updatedAt: now,
    );

    final reopened = completed.reopen(at: now);

    expect(reopened.status, PlanStepStatus.pending);
    expect(reopened.hasCompletionHistory, isTrue);
    expect(reopened.recordedActionId, actionId);
    expect(reopened.createdAt, now);
    expect(reopened.updatedAt, now);
  });

  test('complete-and-log command exposes idempotency key without claiming a transaction', () {
    final key = ids.next();
    final command = CompleteAndLogCommand(
      idempotencyKey: key,
      planId: ids.next(),
      stepId: finalStepId,
      completedAt: now,
      action: _action(ids.next(), finalStepId, now),
    );
    expect(command.idempotencyKey, key);
    expect(
      CompleteAndLogResult.alreadyApplied,
      CompleteAndLogResult.alreadyApplied,
    );
  });

  test('preparation progress keeps lifecycle counts, deadlines and readiness distinct', () {
    final planId = ids.next();
    final ready = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Overdue high priority',
      isRequired: true,
      priority: PlanStepPriority.high,
      deadline: LocalDate(2026, 12, 2),
      sequence: 3,
    );
    final today = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Due today',
      isRequired: false,
      deadline: LocalDate(2026, 12, 3),
      sequence: 1,
    );
    final tomorrow = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Due tomorrow',
      isRequired: true,
      deadline: LocalDate(2026, 12, 4),
      sequence: 2,
    );
    final undated = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Undated',
      isRequired: false,
      priority: PlanStepPriority.high,
      sequence: 0,
    );
    final inProgress = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'In progress',
      isRequired: true,
      status: PlanStepStatus.inProgress,
      deadline: LocalDate(2026, 12, 2),
    );
    final completed = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Complete',
      isRequired: true,
      status: PlanStepStatus.completed,
    );
    final skipped = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Skipped',
      isRequired: false,
      status: PlanStepStatus.skipped,
    );
    final cancelled = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Cancelled',
      isRequired: false,
      status: PlanStepStatus.cancelled,
    );
    final blocked = PlanStep(
      id: ids.next(),
      planId: planId,
      title: 'Blocked',
      isRequired: true,
    );
    final progress = PlanPreparationProgress.calculate(
      planId: planId,
      tasks: [
        ready,
        today,
        tomorrow,
        undated,
        inProgress,
        completed,
        skipped,
        cancelled,
        blocked,
      ],
      dependencies: [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: ready.id,
          dependentStepId: blocked.id,
        ),
      ],
      today: LocalDate(2026, 12, 3),
    );

    expect(progress.total, 9);
    expect(progress.completed, 1);
    expect(progress.pending, 5);
    expect(progress.inProgress, 1);
    expect(progress.skipped, 1);
    expect(progress.cancelled, 1);
    expect(progress.remaining, 6);
    expect(progress.requiredCompleted, 1);
    expect(progress.requiredTotal, 5);
    expect(progress.ready, 4);
    expect(progress.blocked, 1);
    expect(progress.pastDeadline, 2); // Pending and in-progress; not due today.
    expect(progress.nextTasks.map((task) => task.title), [
      'Overdue high priority',
      'Undated',
      'Due today',
    ]);
    expect(progress.completionFraction, 1 / 9);
    expect(progress.requiredCompletionFraction, 1 / 5);
  });

  test(
    'preparation progress has no ratios for empty or zero-required tasks',
    () {
      final planId = ids.next();
      final empty = PlanPreparationProgress.calculate(
        planId: planId,
        tasks: const [],
        dependencies: const [],
        today: today,
      );
      expect(empty.total, 0);
      expect(empty.completionFraction, isNull);
      expect(empty.requiredCompletionFraction, isNull);
      expect(empty.nextTasks, isEmpty);

      final optional = PlanStep(
        id: ids.next(),
        planId: planId,
        title: 'Optional',
        isRequired: false,
      );
      final progress = PlanPreparationProgress.calculate(
        planId: planId,
        tasks: [optional],
        dependencies: const [],
        today: today,
      );
      expect(progress.completionFraction, 0);
      expect(progress.requiredTotal, 0);
      expect(progress.requiredCompletionFraction, isNull);
      expect(progress.nextTasks, [optional]);
    },
  );

  test('next tasks use date order then existing manual sequence', () {
    final planId = ids.next();
    PlanStep step(String title, int sequence, LocalDate deadline) => PlanStep(
      id: ids.next(),
      planId: planId,
      title: title,
      isRequired: false,
      sequence: sequence,
      deadline: deadline,
    );
    final laterToday = step('Later in manual order', 8, LocalDate(2026, 12, 3));
    final tomorrow = step('Tomorrow', 0, LocalDate(2026, 12, 4));
    final earlierToday = step(
      'Earlier in manual order',
      2,
      LocalDate(2026, 12, 3),
    );
    final progress = PlanPreparationProgress.calculate(
      planId: planId,
      tasks: [laterToday, tomorrow, earlierToday],
      dependencies: const [],
      today: LocalDate(2026, 12, 3),
    );

    expect(progress.nextTasks.map((task) => task.title), [
      'Earlier in manual order',
      'Later in manual order',
      'Tomorrow',
    ]);
  });
}

final class _Ids implements UuidV4Generator {
  var value = 1;

  @override
  UuidV4 next() {
    final tail = (value++).toString().padLeft(12, '0');
    return UuidV4.parse('00000000-0000-4000-8000-$tail');
  }
}

final finalStepId = UuidV4.parse('00000000-0000-4000-8000-000000000250');

RecordedAction _action(UuidV4 id, UuidV4 stepId, UtcInstant now) =>
    RecordedAction(
      id: id,
      occurredAt: now,
      originalLocalDate: LocalDate(2026, 12, 3),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: ActivitySnapshot(
        activityName: 'Prepare a quiet evening',
        categoryCode: ActivityCategoryCode.careQualityTime,
        contextCodes: [ActivityContextCode.anyTime],
        estimatedDurationMinutes: null,
        requiresPreparation: false,
      ),
      categoryCode: ActivityCategoryCode.careQualityTime,
      origin: RecordedActionOrigin.planned,
      planStepId: stepId,
    );
