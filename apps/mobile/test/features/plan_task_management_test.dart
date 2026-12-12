import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/plan_details_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000221');
  final taskId = UuidV4.parse('00000000-0000-4000-8000-000000000222');
  final createdAt = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  ApplicationSessions app() {
    var tick = 0;
    return ApplicationSessions.create(
      clock: () => createdAt.toDateTime().add(Duration(seconds: tick++)),
      demoSettings: const DemoSettings(),
    );
  }

  MomentPlan specialPlan({
    MomentPlanStatus status = MomentPlanStatus.planned,
    LocalDate? targetDate,
  }) => MomentPlan(
    id: planId,
    title: 'A garden celebration',
    description: 'A gentle afternoon together.',
    planType: PlanType.special,
    specialPlanCategory: SpecialPlanCategory.celebration,
    scheduleAnchor: PlanScheduleAnchor.standalone(date: targetDate),
    status: status,
    createdAt: createdAt,
    modifiedAt: createdAt,
  );

  Future<void> pumpPage(
    WidgetTester tester,
    ApplicationSessions application,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlanDetailsPage(
            application: application,
            planId: planId,
            onProfile: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder editorTextField(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  testWidgets(
    'shared task workflow creates edits completes reopens and deletes',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final application = app();
      final existing = PlanStep(
        id: taskId,
        planId: planId,
        title: 'Choose a garden',
        notes: 'Somewhere quiet',
        isRequired: true,
        sequence: 0,
        createdAt: createdAt,
        updatedAt: createdAt,
      );
      await application.scheduling.savePlanAggregate(
        plan: specialPlan(),
        steps: [existing],
        dependencies: const [],
      );
      await pumpPage(tester, application);
      await tester.ensureVisible(
        find.byKey(const ValueKey('special-plan-section-tasks')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('special-plan-section-tasks')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('add-plan-task')));
      await tester.pumpAndSettle();

      expect(find.text('Choose a garden'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('add-plan-task')));
      await tester.pumpAndSettle();
      await tester.enterText(
        editorTextField('plan-task-title'),
        'Pack a blanket',
      );
      await tester.enterText(
        editorTextField('plan-task-notes'),
        'For the grass',
      );
      await tester.tap(find.byKey(const ValueKey('plan-task-required')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-plan-task')));
      await tester.pumpAndSettle();

      var steps = await application.scheduling.watchSteps(planId).first;
      final created = steps.singleWhere(
        (step) => step.title == 'Pack a blanket',
      );
      expect(created.isRequired, isFalse);
      expect(created.notes, 'For the grass');
      expect(created.createdAt, isNotNull);
      expect(created.updatedAt, created.createdAt);
      expect(find.text('Pack a blanket'), findsOneWidget);

      final card = find.byKey(ValueKey('plan-task-card-${taskId.value}'));
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.text('Somewhere quiet'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('edit-plan-task')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(editorTextField('plan-task-title'))
            .controller!
            .text,
        'Choose a garden',
      );
      await tester.enterText(
        editorTextField('plan-task-title'),
        'Choose a quiet garden',
      );
      await tester.tap(find.byKey(const ValueKey('save-plan-task')));
      await tester.pumpAndSettle();
      steps = await application.scheduling.watchSteps(planId).first;
      final edited = steps.singleWhere((step) => step.id == taskId);
      expect(edited.title, 'Choose a quiet garden');
      expect(edited.id, taskId);
      expect(edited.createdAt, createdAt);
      expect(edited.updatedAt!.compareTo(createdAt), greaterThan(0));
      expect(edited.notes, 'Somewhere quiet');

      final toggle = find.byKey(ValueKey('plan-task-toggle-${taskId.value}'));
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      steps = await application.scheduling.watchSteps(planId).first;
      expect(
        steps.singleWhere((step) => step.id == taskId).status,
        PlanStepStatus.completed,
      );
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('edit-plan-task')), findsNothing);
      expect(
        find.byKey(const ValueKey('toggle-plan-task-status')),
        findsOneWidget,
      );
      expect(find.text('Reopen task'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('toggle-plan-task-status')),
      );
      await tester.tap(find.byKey(const ValueKey('toggle-plan-task-status')));
      await tester.pumpAndSettle();
      steps = await application.scheduling.watchSteps(planId).first;
      final reopened = steps.singleWhere((step) => step.id == taskId);
      expect(reopened.status, PlanStepStatus.pending);
      expect(reopened.hasCompletionHistory, isTrue);

      await tester.tap(find.byKey(const ValueKey('add-plan-task')));
      await tester.pumpAndSettle();
      await tester.enterText(
        editorTextField('plan-task-title'),
        'Bring a blanket',
      );
      await tester.tap(find.byKey(const ValueKey('save-plan-task')));
      await tester.pumpAndSettle();
      steps = await application.scheduling.watchSteps(planId).first;
      final second = steps.singleWhere(
        (step) => step.title == 'Bring a blanket',
      );
      await tester.pumpAndSettle();
      final secondCard = find.byKey(
        ValueKey('plan-task-card-${second.id.value}'),
      );
      await tester.ensureVisible(secondCard);
      await tester.pumpAndSettle();
      await tester.tap(secondCard);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('delete-plan-task')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('delete-plan-task')));
      await tester.pumpAndSettle();
      expect(find.text('Delete this task?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-delete-plan-task')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'This task cannot be changed while its plan or history is protected.',
        ),
        findsNothing,
      );
      steps = await application.scheduling.watchSteps(planId).first;
      expect(steps.map((step) => step.id), [taskId, created.id]);
      expect(
        steps.singleWhere((step) => step.id == taskId).hasCompletionHistory,
        isTrue,
      );
    },
  );

  testWidgets('Simple Plan Details uses shared task CRUD', (tester) async {
    final application = app();
    await application.scheduling.savePlanAggregate(
      plan: MomentPlan(
        id: planId,
        title: 'A little walk',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: MomentPlanStatus.draft,
        createdAt: createdAt,
        modifiedAt: createdAt,
      ),
      steps: const [],
      dependencies: const [],
    );
    await pumpPage(tester, application);
    expect(find.text('Preparation checklist'), findsOneWidget);
    final addButton = find.byKey(const ValueKey('add-plan-task'));
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      editorTextField('plan-task-title'),
      'Bring a thermos',
    );
    await tester.tap(find.byKey(const ValueKey('save-plan-task')));
    await tester.pumpAndSettle();
    var steps = await application.scheduling.watchSteps(planId).first;
    final created = steps.single;
    expect(created.createdAt, isNotNull);
    expect(created.updatedAt, created.createdAt);

    final card = find.byKey(ValueKey('plan-task-card-${created.id.value}'));
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('edit-plan-task')));
    await tester.pumpAndSettle();
    await tester.enterText(editorTextField('plan-task-notes'), 'For the walk');
    await tester.tap(find.byKey(const ValueKey('save-plan-task')));
    await tester.pumpAndSettle();
    steps = await application.scheduling.watchSteps(planId).first;
    expect(steps.single.id, created.id);
    expect(steps.single.notes, 'For the walk');
    expect(steps.single.createdAt, created.createdAt);
    expect(
      steps.single.updatedAt!.compareTo(created.createdAt!),
      greaterThan(0),
    );

    final toggle = find.byKey(ValueKey('plan-task-toggle-${created.id.value}'));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    steps = await application.scheduling.watchSteps(planId).first;
    expect(steps.single.status, PlanStepStatus.completed);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    steps = await application.scheduling.watchSteps(planId).first;
    expect(steps.single.status, PlanStepStatus.pending);
    expect(steps.single.hasCompletionHistory, isTrue);

    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      editorTextField('plan-task-title'),
      'Choose a route',
    );
    await tester.tap(find.byKey(const ValueKey('save-plan-task')));
    await tester.pumpAndSettle();
    final deletionCandidate =
        (await application.scheduling.watchSteps(planId).first).singleWhere(
          (step) => step.title == 'Choose a route',
        );
    final deletionCard = find.byKey(
      ValueKey('plan-task-card-${deletionCandidate.id.value}'),
    );
    await tester.tap(deletionCard);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('delete-plan-task')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete-plan-task')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-delete-plan-task')));
    await tester.pumpAndSettle();
    steps = await application.scheduling.watchSteps(planId).first;
    expect(steps.map((step) => step.id), [created.id]);
    expect(steps.single.hasCompletionHistory, isTrue);
  });

  testWidgets(
    'failed save keeps task draft and cancel asks before discarding',
    (tester) async {
      final application = app();
      await application.scheduling.savePlanAggregate(
        plan: specialPlan(status: MomentPlanStatus.draft),
        steps: const [],
        dependencies: const [],
      );
      await pumpPage(tester, application);
      await tester.ensureVisible(
        find.byKey(const ValueKey('special-plan-section-tasks')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('special-plan-section-tasks')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('add-plan-task')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-plan-task')));
      await tester.pumpAndSettle();
      await tester.enterText(
        editorTextField('plan-task-title'),
        'Keep this draft locally',
      );

      final planned = specialPlan(status: MomentPlanStatus.draft).plan(
        at: UtcInstant.fromMicrosecondsSinceEpoch(
          createdAt.microsecondsSinceEpoch + 1,
        ),
      );
      final commands = application.scheduling;
      await commands.savePlanAggregate(
        plan: planned,
        steps: const [],
        dependencies: const [],
      );
      await commands.savePlanAggregate(
        plan: planned.activate(
          at: UtcInstant.fromMicrosecondsSinceEpoch(
            createdAt.microsecondsSinceEpoch + 2,
          ),
        ),
        steps: const [],
        dependencies: const [],
      );

      await tester.tap(find.byKey(const ValueKey('save-plan-task')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(editorTextField('plan-task-title'))
            .controller!
            .text,
        'Keep this draft locally',
      );
      expect(find.textContaining('protected by its plan'), findsOneWidget);
      expect(await application.scheduling.watchSteps(planId).first, isEmpty);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Discard task changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(editorTextField('plan-task-title'))
            .controller!
            .text,
        'Keep this draft locally',
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard').last);
      await tester.pumpAndSettle();
      expect(await application.scheduling.watchSteps(planId).first, isEmpty);
    },
  );

  testWidgets('task organization saves priority deadline filters and order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = app();
    await application.scheduling.savePlanAggregate(
      plan: specialPlan(
        status: MomentPlanStatus.draft,
        targetDate: LocalDate(2000, 1, 1),
      ),
      steps: [
        PlanStep(
          id: taskId,
          planId: planId,
          title: 'Choose a place',
          isRequired: true,
          sequence: 0,
          priority: PlanStepPriority.high,
          deadline: LocalDate(2090, 2, 4),
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
        PlanStep(
          id: UuidV4.parse('00000000-0000-4000-8000-000000000223'),
          planId: planId,
          title: 'Pack a blanket',
          isRequired: false,
          sequence: 1,
          priority: PlanStepPriority.low,
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
      ],
      dependencies: const [],
    );
    final packId = UuidV4.parse('00000000-0000-4000-8000-000000000223');
    await application.scheduling.completePlanStep(
      planId: planId,
      stepId: packId,
      at: UtcInstant.fromMicrosecondsSinceEpoch(
        createdAt.microsecondsSinceEpoch + 1,
      ),
    );
    await pumpPage(tester, application);
    await tester.ensureVisible(
      find.byKey(const ValueKey('special-plan-section-tasks')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('special-plan-section-tasks')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('plan-task-filter-highPriority')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('plan-task-filter-highPriority')),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 tasks'), findsOneWidget);
    expect(find.text('Choose a place'), findsOneWidget);
    expect(find.text('Pack a blanket'), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey('plan-task-filter-open')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-task-filter-open')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 tasks'), findsOneWidget);
    expect(find.text('Choose a place'), findsOneWidget);
    expect(find.text('Pack a blanket'), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey('plan-task-filter-completed')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-task-filter-completed')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 tasks'), findsOneWidget);
    expect(find.text('Pack a blanket'), findsOneWidget);
    expect(find.text('Choose a place'), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey('plan-task-filter-all')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-task-filter-all')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('add-plan-task')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-plan-task')));
    await tester.pumpAndSettle();
    await tester.enterText(editorTextField('plan-task-title'), 'Bring flowers');
    await tester.drag(
      find.byKey(const ValueKey('plan-task-editor-content')),
      const Offset(0, -420),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-organization-section')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('plan-task-editor-content')),
      const Offset(0, -260),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('task-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-deadline')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(
      find.text('This deadline is after the plan date. You can still save it.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('save-plan-task')));
    await tester.pumpAndSettle();
    final created = (await application.scheduling.watchSteps(planId).first)
        .singleWhere((step) => step.title == 'Bring flowers');
    expect(created.priority, PlanStepPriority.high);
    expect(created.deadline, isNotNull);
    expect(created.isRequired, isTrue);

    await tester.ensureVisible(
      find.byKey(const ValueKey('toggle-plan-task-reorder')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('toggle-plan-task-reorder')));
    await tester.pumpAndSettle();
    final moveDown = find.byTooltip('Move task down').first;
    await tester.ensureVisible(moveDown);
    await tester.pumpAndSettle();
    await tester.tap(moveDown);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('save-plan-task-order')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-plan-task-order')));
    await tester.pumpAndSettle();
    final finalSteps = await application.scheduling.watchSteps(planId).first;
    expect(finalSteps.map((step) => step.id), [packId, taskId, created.id]);

    Finder taskCard(UuidV4 id) =>
        find.byKey(ValueKey('plan-task-card-${id.value}'));
    final sortButton = find.byKey(const ValueKey('plan-task-sort'));
    await tester.ensureVisible(sortButton);
    await tester.pumpAndSettle();
    await tester.tap(sortButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deadline first'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(taskCard(created.id)).dy,
      lessThan(tester.getTopLeft(taskCard(taskId)).dy),
    );
    expect(
      tester.getTopLeft(taskCard(taskId)).dy,
      lessThan(tester.getTopLeft(taskCard(packId)).dy),
    );

    await tester.ensureVisible(sortButton);
    await tester.pumpAndSettle();
    await tester.tap(sortButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priority first'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(taskCard(taskId)).dy,
      lessThan(tester.getTopLeft(taskCard(created.id)).dy),
    );
    expect(
      tester.getTopLeft(taskCard(created.id)).dy,
      lessThan(tester.getTopLeft(taskCard(packId)).dy),
    );
  });
}
