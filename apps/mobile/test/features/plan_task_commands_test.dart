import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/planning_budget.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000211');
  final firstTaskId = UuidV4.parse('00000000-0000-4000-8000-000000000212');
  final secondTaskId = UuidV4.parse('00000000-0000-4000-8000-000000000213');
  final thirdTaskId = UuidV4.parse('00000000-0000-4000-8000-000000000214');
  final start = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  ApplicationSessions app() => ApplicationSessions.create(
    clock: () => start.toDateTime(),
    demoSettings: const DemoSettings(),
  );

  MomentPlan draft() => MomentPlan(
    id: planId,
    title: 'A little celebration',
    planType: PlanType.special,
    specialPlanCategory: SpecialPlanCategory.celebration,
    scheduleAnchor: PlanScheduleAnchor.standalone(),
    status: MomentPlanStatus.draft,
    createdAt: start,
    modifiedAt: start,
  );

  PlanStep task(
    UuidV4 id,
    String title, {
    int sequence = 0,
    bool required = true,
    PlanStepStatus status = PlanStepStatus.pending,
  }) => PlanStep(
    id: id,
    planId: planId,
    title: title,
    isRequired: required,
    sequence: sequence,
    status: status,
  );

  ProviderContainer containerFor(ApplicationSessions application) =>
      ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );

  test(
    'task command path preserves metadata and prevents history deletion',
    () async {
      final application = app();
      final container = containerFor(application);
      addTearDown(container.dispose);
      await application.scheduling.savePlanAggregate(
        plan: draft(),
        steps: const [],
        dependencies: const [],
      );
      final commands = container.read(schedulingCommandsProvider(application));

      final created = await commands.createPlanStep(
        PlanStep(
          id: firstTaskId,
          planId: planId,
          title: 'Choose a place',
          notes: 'Keep it nearby.',
          isRequired: false,
          createdAt: start,
          updatedAt: start,
        ),
      );
      expect(created.sequence, 0);
      expect(created.createdAt, start);
      expect(created.updatedAt, start);
      expect(created.notes, 'Keep it nearby.');
      expect(created.isRequired, isFalse);

      final editedAt = UtcInstant.fromMicrosecondsSinceEpoch(
        start.microsecondsSinceEpoch + 1_000_000,
      );
      final edited = await commands.updatePlanStep(
        created.edit(
          title: 'Choose a quiet place',
          notes: null,
          isRequired: true,
          at: editedAt,
        ),
      );
      expect(edited.id, created.id);
      expect(edited.createdAt, start);
      expect(edited.updatedAt, editedAt);
      expect(edited.notes, isNull);
      expect(edited.isRequired, isTrue);

      final completedAt = UtcInstant.fromMicrosecondsSinceEpoch(
        editedAt.microsecondsSinceEpoch + 1_000_000,
      );
      final completed = await commands.completePlanStep(
        planId: planId,
        stepId: created.id,
        at: completedAt,
      );
      expect(completed.status, PlanStepStatus.completed);
      expect(completed.updatedAt, completedAt);
      expect(completed.hasCompletionHistory, isTrue);
      expect(completed.recordedActionId, isNull);

      final reopenedAt = UtcInstant.fromMicrosecondsSinceEpoch(
        completedAt.microsecondsSinceEpoch + 1_000_000,
      );
      final reopened = await commands.reopenPlanStep(
        planId: planId,
        stepId: created.id,
        at: reopenedAt,
      );
      expect(reopened.status, PlanStepStatus.pending);
      expect(reopened.createdAt, start);
      expect(reopened.updatedAt, reopenedAt);
      expect(reopened.hasCompletionHistory, isTrue);
      final historyStripped = PlanStep(
        id: reopened.id,
        planId: reopened.planId,
        title: reopened.title,
        notes: reopened.notes,
        isRequired: reopened.isRequired,
        sequence: reopened.sequence,
        status: PlanStepStatus.pending,
        createdAt: reopened.createdAt,
        updatedAt: reopened.updatedAt,
        hasCompletionHistory: false,
      );
      await expectLater(
        application.scheduling.savePlanAggregate(
          plan: draft(),
          steps: [historyStripped],
          dependencies: const [],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        (await application.scheduling.watchSteps(planId).first)
            .single
            .hasCompletionHistory,
        isTrue,
      );
      await expectLater(
        commands.deletePlanStep(planId: planId, stepId: created.id),
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.conflict,
          ),
        ),
      );
      expect(
        (await application.scheduling.watchSteps(planId).first).single.id,
        created.id,
      );
    },
  );

  test(
    'organization fields and explicit reorder preserve task history',
    () async {
      final application = app();
      final container = containerFor(application);
      addTearDown(container.dispose);
      await application.scheduling.savePlanAggregate(
        plan: draft(),
        steps: const [],
        dependencies: const [],
      );
      final commands = container.read(schedulingCommandsProvider(application));
      final first = await commands.createPlanStep(
        PlanStep(
          id: firstTaskId,
          planId: planId,
          title: 'First',
          isRequired: true,
          createdAt: start,
          updatedAt: start,
          priority: PlanStepPriority.high,
          deadline: LocalDate(2027, 4, 1),
        ),
      );
      final second = await commands.createPlanStep(
        PlanStep(
          id: secondTaskId,
          planId: planId,
          title: 'Second',
          isRequired: false,
          createdAt: start,
          updatedAt: start,
          priority: PlanStepPriority.low,
        ),
      );
      await commands.reorderPlanSteps(
        planId: planId,
        orderedStepIds: [second.id, first.id],
      );
      final steps = await application.scheduling.watchSteps(planId).first;
      expect(steps.map((step) => step.id), [second.id, first.id]);
      expect(steps.first.isRequired, isFalse);
      expect(steps.last.priority, PlanStepPriority.high);
      expect(steps.last.deadline, LocalDate(2027, 4, 1));
      expect(steps.last.createdAt, start);

      final currentFirst = steps.singleWhere((step) => step.id == first.id);
      final withoutDeadline = currentFirst.edit(
        title: currentFirst.title,
        notes: currentFirst.notes,
        isRequired: currentFirst.isRequired,
        at: UtcInstant.fromMicrosecondsSinceEpoch(
          start.microsecondsSinceEpoch + 1,
        ),
        priority: currentFirst.priority,
        deadline: null,
        clearDeadline: true,
      );
      await commands.updatePlanStep(withoutDeadline);
      expect(
        (await application.scheduling.watchSteps(planId).first)
            .singleWhere((step) => step.id == first.id)
            .deadline,
        isNull,
      );

      await expectLater(
        commands.reorderPlanSteps(
          planId: planId,
          orderedStepIds: [first.id, first.id],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        (await application.scheduling.watchSteps(planId).first).map(
          (step) => step.id,
        ),
        [second.id, first.id],
      );
    },
  );

  test(
    'pending task deletion is atomic and refuses dependency removal',
    () async {
      final application = app();
      final container = containerFor(application);
      addTearDown(container.dispose);
      final dependency = PlanStepDependency(
        planId: planId,
        prerequisiteStepId: firstTaskId,
        dependentStepId: secondTaskId,
      );
      await application.scheduling.savePlanAggregate(
        plan: draft(),
        steps: [
          task(firstTaskId, 'Prepare a place'),
          task(secondTaskId, 'Bring a gift', sequence: 1),
          task(thirdTaskId, 'Pick some music', sequence: 2),
        ],
        dependencies: [dependency],
      );
      final commands = container.read(schedulingCommandsProvider(application));

      await expectLater(
        commands.deletePlanStep(planId: planId, stepId: firstTaskId),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        (await application.scheduling.watchSteps(planId).first).map(
          (e) => e.id,
        ),
        [firstTaskId, secondTaskId, thirdTaskId],
      );

      final startNext = UtcInstant.fromMicrosecondsSinceEpoch(
        start.microsecondsSinceEpoch + 1,
      );
      await expectLater(
        commands.completePlanStep(
          planId: planId,
          stepId: secondTaskId,
          at: startNext,
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        (await application.scheduling.watchSteps(planId).first)
            .singleWhere((step) => step.id == secondTaskId)
            .status,
        PlanStepStatus.pending,
      );

      await commands.deletePlanStep(planId: planId, stepId: thirdTaskId);
      expect(
        (await application.scheduling.watchSteps(planId).first).map(
          (e) => e.id,
        ),
        [firstTaskId, secondTaskId],
      );
    },
  );

  test(
    'reopening prerequisite is rejected while a dependent has advanced',
    () async {
      final application = app();
      final container = containerFor(application);
      addTearDown(container.dispose);
      final first = task(firstTaskId, 'Prepare a place');
      final second = task(secondTaskId, 'Bring a gift', sequence: 1);
      final dependency = PlanStepDependency(
        planId: planId,
        prerequisiteStepId: firstTaskId,
        dependentStepId: secondTaskId,
      );
      await application.scheduling.savePlanAggregate(
        plan: draft(),
        steps: [
          first.complete(at: start),
          second,
        ],
        dependencies: [dependency],
      );
      final commands = container.read(schedulingCommandsProvider(application));

      await commands.completePlanStep(
        planId: planId,
        stepId: secondTaskId,
        at: UtcInstant.fromMicrosecondsSinceEpoch(
          start.microsecondsSinceEpoch + 1,
        ),
      );
      await expectLater(
        commands.reopenPlanStep(
          planId: planId,
          stepId: firstTaskId,
          at: UtcInstant.fromMicrosecondsSinceEpoch(
            start.microsecondsSinceEpoch + 2,
          ),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      final persisted = await application.scheduling.watchSteps(planId).first;
      expect(persisted.first.status, PlanStepStatus.completed);
      expect(persisted.last.status, PlanStepStatus.completed);
    },
  );

  test('dependency mutations, readiness and task start are atomic', () async {
    final application = app();
    final container = containerFor(application);
    addTearDown(container.dispose);
    await application.scheduling.savePlanAggregate(
      plan: draft(),
      steps: const [],
      dependencies: const [],
    );
    final commands = container.read(schedulingCommandsProvider(application));

    Future<PlanStep> add(UuidV4 id, String title, {int sequence = 0}) =>
        commands.savePlanStepAndDependencies(
          step: PlanStep(
            id: id,
            planId: planId,
            title: title,
            isRequired: true,
            sequence: sequence,
            createdAt: start,
            updatedAt: start,
          ),
          prerequisiteStepIds: const [],
        );

    final first = await add(firstTaskId, 'Prepare the place');
    final second = await commands.savePlanStepAndDependencies(
      step: PlanStep(
        id: secondTaskId,
        planId: planId,
        title: 'Set the table',
        isRequired: true,
        sequence: 1,
        createdAt: start,
        updatedAt: start,
      ),
      prerequisiteStepIds: [firstTaskId],
    );
    final third = await commands.savePlanStepAndDependencies(
      step: PlanStep(
        id: thirdTaskId,
        planId: planId,
        title: 'Serve dinner',
        isRequired: true,
        sequence: 2,
        createdAt: start,
        updatedAt: start,
      ),
      prerequisiteStepIds: [secondTaskId],
    );
    var steps = await application.scheduling.watchSteps(planId).first;
    var edges = await commands.dependenciesForPlan(planId);
    var graph = PlanDependencyGraph(planId, edges, steps: steps);
    expect(graph.readinessFor(first.id), PlanStepReadiness.ready);
    expect(graph.readinessFor(second.id), PlanStepReadiness.blocked);
    expect(graph.readinessFor(third.id), PlanStepReadiness.blocked);

    final attemptedCycle = first.edit(
      title: first.title,
      notes: null,
      isRequired: first.isRequired,
      at: UtcInstant.fromMicrosecondsSinceEpoch(
        start.microsecondsSinceEpoch + 1,
      ),
    );
    await expectLater(
      commands.savePlanStepAndDependencies(
        step: attemptedCycle,
        prerequisiteStepIds: [thirdTaskId],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    await expectLater(
      commands.savePlanStepAndDependencies(
        step: third.edit(
          title: third.title,
          notes: null,
          isRequired: third.isRequired,
          at: UtcInstant.fromMicrosecondsSinceEpoch(
            start.microsecondsSinceEpoch + 1,
          ),
        ),
        prerequisiteStepIds: [thirdTaskId],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    final otherPlanId = UuidV4.parse('00000000-0000-4000-8000-000000000215');
    final otherTaskId = UuidV4.parse('00000000-0000-4000-8000-000000000216');
    await application.scheduling.savePlanAggregate(
      plan: MomentPlan(
        id: otherPlanId,
        title: 'Another plan',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: MomentPlanStatus.draft,
        createdAt: start,
        modifiedAt: start,
      ),
      steps: [
        PlanStep(
          id: otherTaskId,
          planId: otherPlanId,
          title: 'Different plan task',
          isRequired: true,
        ),
      ],
      dependencies: const [],
    );
    await expectLater(
      commands.savePlanStepAndDependencies(
        step: third.edit(
          title: third.title,
          notes: null,
          isRequired: third.isRequired,
          at: UtcInstant.fromMicrosecondsSinceEpoch(
            start.microsecondsSinceEpoch + 1,
          ),
        ),
        prerequisiteStepIds: [otherTaskId],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    await expectLater(
      commands.savePlanStepAndDependencies(
        step: third.edit(
          title: third.title,
          notes: null,
          isRequired: third.isRequired,
          at: UtcInstant.fromMicrosecondsSinceEpoch(
            start.microsecondsSinceEpoch + 1,
          ),
        ),
        prerequisiteStepIds: [secondTaskId, secondTaskId],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(await commands.dependenciesForPlan(planId), edges);

    await expectLater(
      commands.startPlanStep(planId: planId, stepId: secondTaskId, at: start),
      throwsA(isA<RepositoryFailure>()),
    );
    await expectLater(
      commands.completePlanStep(planId: planId, stepId: thirdTaskId, at: start),
      throwsA(isA<RepositoryFailure>()),
    );

    final later = UtcInstant.fromMicrosecondsSinceEpoch(
      start.microsecondsSinceEpoch + 1,
    );
    await commands.completePlanStep(
      planId: planId,
      stepId: firstTaskId,
      at: later,
    );
    steps = await application.scheduling.watchSteps(planId).first;
    edges = await commands.dependenciesForPlan(planId);
    graph = PlanDependencyGraph(planId, edges, steps: steps);
    expect(graph.readinessFor(secondTaskId), PlanStepReadiness.ready);
    expect(graph.readinessFor(thirdTaskId), PlanStepReadiness.blocked);

    final started = await commands.startPlanStep(
      planId: planId,
      stepId: secondTaskId,
      at: UtcInstant.fromMicrosecondsSinceEpoch(
        start.microsecondsSinceEpoch + 2,
      ),
    );
    expect(started.status, PlanStepStatus.inProgress);
    await commands.completePlanStep(
      planId: planId,
      stepId: secondTaskId,
      at: UtcInstant.fromMicrosecondsSinceEpoch(
        start.microsecondsSinceEpoch + 3,
      ),
    );
    steps = await application.scheduling.watchSteps(planId).first;
    graph = PlanDependencyGraph(
      planId,
      await commands.dependenciesForPlan(planId),
      steps: steps,
    );
    expect(graph.readinessFor(thirdTaskId), PlanStepReadiness.ready);

    await commands.savePlanStepAndDependencies(
      step: third.edit(
        title: third.title,
        notes: null,
        isRequired: third.isRequired,
        at: UtcInstant.fromMicrosecondsSinceEpoch(
          start.microsecondsSinceEpoch + 5,
        ),
      ),
      prerequisiteStepIds: const [],
    );
    expect(
      (await commands.dependenciesForPlan(planId))
          .where((edge) => edge.dependentStepId == thirdTaskId),
      isEmpty,
    );
  });

  test(
    'reopening a prerequisite preserves dependent schedule history',
    () async {
      final application = app();
      final container = containerFor(application);
      addTearDown(container.dispose);
      final revision = PlanStepScheduleRevision(
        id: thirdTaskId,
        planId: planId,
        stepId: secondTaskId,
        sequence: 1,
        date: LocalDate(2027, 1, 2),
        time: null,
        timeZoneId: null,
        createdAt: start,
        reason: 'Existing task schedule',
      );
      final prerequisite = task(
        firstTaskId,
        'Prepare the place',
      ).complete(at: start);
      final dependent = PlanStep(
        id: secondTaskId,
        planId: planId,
        title: 'Set the table',
        isRequired: true,
        sequence: 1,
        scheduleRevisions: [revision],
      );
      await application.scheduling.savePlanAggregate(
        plan: draft(),
        steps: [prerequisite, dependent],
        dependencies: [
          PlanStepDependency(
            planId: planId,
            prerequisiteStepId: firstTaskId,
            dependentStepId: secondTaskId,
          ),
        ],
      );
      final commands = container.read(schedulingCommandsProvider(application));
      await expectLater(
        commands.reopenPlanStep(
          planId: planId,
          stepId: firstTaskId,
          at: UtcInstant.fromMicrosecondsSinceEpoch(
            start.microsecondsSinceEpoch + 1,
          ),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(await application.scheduling.watchSteps(planId).first, [
        prerequisite,
        dependent,
      ]);
    },
  );

  test('closed persistence gate keeps task commands session-backed', () async {
    final application = app();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        planningRepositoryProvider.overrideWith(
          (_) => throw StateError('database repository must remain closed'),
        ),
      ],
    );
    addTearDown(container.dispose);
    await application.scheduling.savePlanAggregate(
      plan: draft(),
      steps: const [],
      dependencies: const [],
    );
    await container
        .read(schedulingCommandsProvider(application))
        .createPlanStep(
          PlanStep(
            id: firstTaskId,
            planId: planId,
            title: 'Write a note',
            isRequired: false,
            createdAt: start,
            updatedAt: start,
          ),
        );
    expect(
      (await application.scheduling.watchSteps(planId).first).single.title,
      'Write a note',
    );
  });

  test(
    'budget commands preserve exact amounts and lock currency with expenses',
    () async {
      final application = app();
      final container = containerFor(application);
      addTearDown(container.dispose);
      await application.scheduling.savePlanAggregate(
        plan: draft(),
        steps: const [],
        dependencies: const [],
      );
      final commands = container.read(schedulingCommandsProvider(application));
      final budget = PlanBudget(
        planId: planId,
        currencyCode: 'IRR',
        spendingLimitMinorUnits: 0,
        createdAt: start,
        updatedAt: start,
      );
      await commands.savePlanBudget(budget);
      final expense = PlanExpense(
        id: thirdTaskId,
        planId: planId,
        name: 'Flowers',
        category: PlanExpenseCategory.flowersAndDecorations,
        estimatedAmountMinorUnits: null,
        actualAmountMinorUnits: 0,
        actualSpendingDate: LocalDate(2026, 12, 14),
        notes: 'Paid in person',
        createdAt: start,
        updatedAt: start,
      );
      await commands.createPlanExpense(expense);
      expect(await application.scheduling.watchPlanExpenses(planId).first, [
        expense,
      ]);

      final later = UtcInstant.fromMicrosecondsSinceEpoch(
        start.microsecondsSinceEpoch + 1,
      );
      await expectLater(
        commands.savePlanBudget(
          budget.edit(
            currencyCode: 'USD',
            spendingLimitMinorUnits: null,
            at: later,
          ),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      await commands.savePlanBudget(
        budget.edit(
          currencyCode: 'IRR',
          spendingLimitMinorUnits: null,
          at: later,
        ),
      );
      expect(
        (await application.scheduling.watchPlanBudget(planId).first)
            ?.currencyCode,
        'IRR',
      );
      expect(
        (await application.scheduling.watchPlanExpenses(planId).first)
            .single
            .actualAmountMinorUnits,
        0,
      );

      await commands.deletePlanAggregate(planId);
      expect(
        await application.scheduling.watchPlanBudget(planId).first,
        isNull,
      );
      expect(
        await application.scheduling.watchPlanExpenses(planId).first,
        isEmpty,
      );
    },
  );
}
