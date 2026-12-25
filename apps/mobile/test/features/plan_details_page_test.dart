import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/plan_details_page.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000151');
  final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  ApplicationSessions app() => ApplicationSessions.create(
    clock: () => DateTime.utc(2026, 12, 6),
    demoSettings: const DemoSettings(),
  );

  MomentPlan plan({MomentPlanStatus status = MomentPlanStatus.draft}) =>
      MomentPlan(
        id: planId,
        title: 'A quiet walk',
        description: 'Take a little time together.',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: status,
        createdAt: now,
        modifiedAt: now,
        completedAt: status == MomentPlanStatus.completed ? now : null,
      );

  Future<void> pumpDetails(
    WidgetTester tester,
    ApplicationSessions app, {
    bool dark = false,
    double textScale = 1,
    List<MomentPlan>? plansOverride,
  }) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: ProviderScope(
          overrides: [
            databasePersistenceGateProvider.overrideWithValue(false),
            if (plansOverride != null)
              planningPlansProvider.overrideWith(
                (ref, _) => Stream.value(plansOverride),
              ),
            if (plansOverride != null)
              planningStepsProvider.overrideWith((ref, _) => Stream.value([])),
          ],
          child: MaterialApp(
            theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlanDetailsPage(
              application: app,
              planId: planId,
              onProfile: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> revealWorkspaceTarget(WidgetTester tester, Finder target) async {
    final workspace = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(
              const PageStorageKey<String>('special-plan-workspace'),
            ),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final viewportHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (var attempt = 0; attempt < 12; attempt++) {
      final rect = tester.getRect(target);
      if (rect.top >= 0 && rect.bottom <= viewportHeight) return;
      final next = rect.top < 0
          ? (workspace.position.pixels - 220).clamp(
              workspace.position.minScrollExtent,
              workspace.position.maxScrollExtent,
            )
          : (workspace.position.pixels + 220).clamp(
              workspace.position.minScrollExtent,
              workspace.position.maxScrollExtent,
            );
      workspace.position.jumpTo(next.toDouble());
      await tester.pumpAndSettle();
    }
  }

  testWidgets('details show empty checklist until explicit completion', (
    tester,
  ) async {
    final application = app();
    await application.scheduling.savePlanAggregate(
      plan: plan(),
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application);

    expect(find.text('A quiet walk'), findsOneWidget);
    expect(find.text('No preparation tasks yet.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('special-plan-workspace-sections')),
      findsNothing,
    );
    expect(find.text('Date not decided'), findsOneWidget);
    expect(find.text('Draft'), findsWidgets);
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.draft,
    );

    await tester.scrollUntilVisible(find.text('Mark as planned'), 300);
    await tester.tap(find.text('Mark as planned'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.planned,
    );
    await tester.tap(find.text('Start plan'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.active,
    );

    await tester.tap(find.text('Mark complete'));
    await tester.pumpAndSettle();
    expect(find.text('Complete this plan?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirmation-safe-action')));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.active,
    );

    await tester.tap(find.text('Mark complete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Complete plan'));
    await tester.pumpAndSettle();
    final completed = await application.scheduling.findPlan(planId);
    expect(completed?.status, MomentPlanStatus.completed);
    expect(completed?.completedAt, isNotNull);
  });

  testWidgets('completed and cancelled plans reopen explicitly as planned', (
    tester,
  ) async {
    final application = app();
    final draft = plan();
    await application.scheduling.savePlanAggregate(
      plan: draft,
      steps: const [],
      dependencies: const [],
    );
    final planned = draft.plan(
      at: UtcInstant.fromMicrosecondsSinceEpoch(now.microsecondsSinceEpoch + 1),
    );
    await application.scheduling.savePlanAggregate(
      plan: planned,
      steps: const [],
      dependencies: const [],
    );
    final active = planned.activate(
      at: UtcInstant.fromMicrosecondsSinceEpoch(now.microsecondsSinceEpoch + 2),
    );
    await application.scheduling.savePlanAggregate(
      plan: active,
      steps: const [],
      dependencies: const [],
    );
    final completed = active.complete(
      at: UtcInstant.fromMicrosecondsSinceEpoch(now.microsecondsSinceEpoch + 3),
      stepGraph: PlanDependencyGraph(active.id, const [], steps: const []),
    );
    await application.scheduling.savePlanAggregate(
      plan: completed,
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application);
    await tester.scrollUntilVisible(find.text('Reopen as planned'), 300);
    await tester.tap(find.text('Reopen as planned'));
    await tester.pumpAndSettle();
    expect(find.text('Reopen this plan?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Reopen plan'));
    await tester.pumpAndSettle();
    final reopened = await application.scheduling.findPlan(planId);
    expect(reopened?.status, MomentPlanStatus.planned);
    expect(reopened?.completedAt, isNull);

    await tester.ensureVisible(find.text('Cancel plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel plan'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.cancelled,
    );
    await tester.tap(find.text('Reopen as planned'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reopen plan'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.planned,
    );
  });

  testWidgets('simple editor preserves plan identity and preparation records', (
    tester,
  ) async {
    final application = app();
    final step = PlanStep(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000152'),
      planId: planId,
      title: 'Choose a nearby trail',
      isRequired: false,
    );
    await application.scheduling.savePlanAggregate(
      plan: plan(),
      steps: [step],
      dependencies: const [],
    );
    await pumpDetails(tester, application);
    await tester.tap(find.byKey(const ValueKey('plan-details-overflow')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit plan'));
    await tester.pumpAndSettle();

    final titleField = tester.widget<TextField>(
      find.byKey(const ValueKey('simple-plan-name')),
    );
    expect(titleField.controller?.text, 'A quiet walk');
    expect(find.text('Choose a nearby trail'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('simple-plan-add-task')), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'A longer walk',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    final updated = await application.scheduling.findPlan(planId);
    expect(updated?.title, 'A longer walk');
    expect(updated?.id, planId);
    expect(updated?.createdAt, now);
    expect(await application.scheduling.watchSteps(planId).first, [step]);
    expect(find.text('A longer walk'), findsOneWidget);
  });

  testWidgets('special plan details preserve and present its category', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'Anniversary dinner',
      description: 'A synthetic planning example.',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.anniversary,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.planned,
      createdAt: now,
      modifiedAt: now,
    );
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: const [],
      dependencies: const [],
    );

    await pumpDetails(tester, application);

    expect(find.text('Anniversary dinner'), findsOneWidget);
    expect(find.text('Special plan'), findsOneWidget);
    expect(find.text('Anniversary'), findsOneWidget);
    expect(find.text('Date not decided'), findsOneWidget);
    expect(find.text('No preparation tasks yet'), findsOneWidget);
    expect(
      (await application.scheduling.findPlan(planId))?.specialPlanCategory,
      SpecialPlanCategory.anniversary,
    );
  });

  testWidgets('inspiration links and unlinks a canonical Saved Idea', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'A quiet celebration',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.draft,
      createdAt: now,
      modifiedAt: now,
    );
    final idea = SavedIdea(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000152'),
      title: 'Garden picnic',
      createdAt: now,
      modifiedAt: now,
    );
    application.savedIdeas.save(idea);
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application);
    await tester.ensureVisible(find.text('Link inspiration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Link inspiration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garden picnic'));
    await tester.pumpAndSettle();
    expect(find.text('Garden picnic'), findsOneWidget);
    expect(
      (await application.scheduling.watchPlanInspirationLinks(planId).first),
      hasLength(1),
    );

    await tester.ensureVisible(find.byTooltip('Remove link'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove link'));
    await tester.pumpAndSettle();
    expect(
      await application.scheduling.watchPlanInspirationLinks(planId).first,
      isEmpty,
    );
    expect(application.savedIdeas.findById(idea.id), same(idea));
  });

  testWidgets('special workspace derives task sections from canonical steps', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'A garden celebration',
      description: 'Gather a few things we both enjoy.',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.planned,
      createdAt: now,
      modifiedAt: now,
    );
    final steps = [
      PlanStep(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000153'),
        planId: planId,
        title: 'Choose a garden',
        isRequired: true,
        sequence: 0,
        status: PlanStepStatus.completed,
      ),
      PlanStep(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000154'),
        planId: planId,
        title: 'Pack a blanket',
        isRequired: false,
        sequence: 1,
      ),
      PlanStep(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000155'),
        planId: planId,
        title: 'Bring flowers',
        isRequired: true,
        sequence: 2,
        status: PlanStepStatus.skipped,
        requiredSkipApproved: true,
      ),
      PlanStep(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000156'),
        planId: planId,
        title: 'Set up music',
        isRequired: false,
        sequence: 3,
        status: PlanStepStatus.cancelled,
      ),
    ];
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: steps,
      dependencies: const [],
    );
    await pumpDetails(tester, application);

    expect(find.text('The intention'), findsOneWidget);
    expect(find.text('1 of 4 completed · 1 ready · 0 blocked'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('special-plan-workspace-sections')),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('special-plan-preparation-heading')),
      240,
      scrollable: find
          .descendant(
            of: find.byKey(
              const PageStorageKey<String>('special-plan-workspace'),
            ),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      find.byKey(const ValueKey('special-plan-preparation-heading')),
      findsOneWidget,
    );

    await revealWorkspaceTarget(
      tester,
      find.byKey(const ValueKey('special-plan-preparation-summary')),
    );
    await tester.tap(
      find.byKey(const ValueKey('special-plan-preparation-summary')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('Remaining'), findsOneWidget);
    expect(find.textContaining('1 of 4 tasks completed'), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.textContaining('25%'), findsOneWidget);
    expect(find.text('What you can do next'), findsOneWidget);
    expect(find.text('Needs your attention'), findsOneWidget);
    await tester.dragFrom(const Offset(400, 550), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Pack a blanket'));
    await tester.tap(find.text('Pack a blanket'));
    await tester.pumpAndSettle();
    expect(find.text('Pack a blanket'), findsWidgets);
    await tester.tap(find.byTooltip('Close task details'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.planned,
    );
  });

  testWidgets('empty and legacy unclassified Special Plans stay supported', (
    tester,
  ) async {
    final application = app();
    final unclassified = MomentPlan(
      id: planId,
      title: 'A small birthday plan',
      planType: PlanType.special,
      scheduleAnchor: PlanScheduleAnchor.standalone(
        date: LocalDate(2027, 1, 12),
      ),
      status: MomentPlanStatus.draft,
      createdAt: now,
      modifiedAt: now,
      allowLegacyUnclassifiedSpecialPlan: true,
    );
    await pumpDetails(tester, application, plansOverride: [unclassified]);

    expect(find.text('Special plan'), findsOneWidget);
    expect(find.text('Birthday'), findsNothing);
    expect(find.textContaining('January 12, 2027'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('special-plan-preparation-summary')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No tasks to measure yet'), findsOneWidget);
    expect(find.text('No required tasks'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('Progress reacts to task creation and explicit completion', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'A synthetic celebration',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.planned,
      createdAt: now,
      modifiedAt: now,
    );
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application);
    await tester.tap(
      find.byKey(const ValueKey('special-plan-preparation-summary')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No tasks to measure yet'), findsOneWidget);

    final taskId = UuidV4.parse('00000000-0000-4000-8000-000000000157');
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: [
        PlanStep(
          id: taskId,
          planId: planId,
          title: 'Prepare a small surprise',
          isRequired: true,
        ),
      ],
      dependencies: const [],
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of 1 tasks completed · 0%'), findsOneWidget);
    expect(find.text('Prepare a small surprise'), findsOneWidget);

    await application.scheduling.completePlanStep(
      planId: planId,
      stepId: taskId,
      at: now,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('1 of 1 tasks completed · 100%'),
      findsOneWidget,
    );
    expect(find.text('No required tasks'), findsNothing);
  });

  testWidgets('unified workspace renders in dark mode at large text scale', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'A dark-mode dinner celebration',
      description: 'A little plan, with room for every word.',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.planned,
      createdAt: now,
      modifiedAt: now,
    );
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application, dark: true, textScale: 2);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('special-plan-preparation-summary')),
      240,
      scrollable: find
          .descendant(
            of: find.byKey(
              const PageStorageKey<String>('special-plan-workspace'),
            ),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await revealWorkspaceTarget(
      tester,
      find.byKey(const ValueKey('special-plan-preparation-summary')),
    );
    await tester.tap(
      find.byKey(const ValueKey('special-plan-preparation-summary')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No tasks to measure yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Special Plan lifecycle remains explicit in Overview', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'A synthetic special plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.surprise,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.draft,
      createdAt: now,
      modifiedAt: now,
    );
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application);

    await tester.scrollUntilVisible(find.text('Mark as planned'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as planned'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Start plan'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start plan'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Cancel plan'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel plan'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.cancelled,
    );

    await tester.scrollUntilVisible(find.text('Reopen as planned'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reopen as planned'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reopen plan'));
    await tester.pumpAndSettle();
    expect(
      (await application.scheduling.findPlan(planId))?.status,
      MomentPlanStatus.planned,
    );

    final workspace = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(
              const PageStorageKey<String>('special-plan-workspace'),
            ),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    workspace.position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-details-overflow')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete plan'));
    await tester.pumpAndSettle();
    expect(await application.scheduling.findPlan(planId), isNull);
  });

  testWidgets('special edit preserves identity, creation time and category', (
    tester,
  ) async {
    final application = app();
    final special = MomentPlan(
      id: planId,
      title: 'Anniversary dinner',
      description: 'First description.',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.anniversary,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      status: MomentPlanStatus.planned,
      createdAt: now,
      modifiedAt: now,
    );
    await application.scheduling.savePlanAggregate(
      plan: special,
      steps: const [],
      dependencies: const [],
    );
    await pumpDetails(tester, application);
    await tester.ensureVisible(
      find.byKey(const ValueKey('plan-details-overflow')),
    );
    await tester.tap(find.byKey(const ValueKey('plan-details-overflow')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit plan'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('special-plan-name')))
          .controller
          ?.text,
      'Anniversary dinner',
    );
    await tester.drag(
      find.byKey(const PageStorageKey<String>('special-plan-editor')),
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    final description = find.byKey(const ValueKey('special-plan-description'));
    await tester.enterText(description, 'Updated synthetic description.');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    final updated = await application.scheduling.findPlan(planId);
    expect(updated?.id, planId);
    expect(updated?.createdAt, now);
    expect(updated?.title, 'Anniversary dinner');
    expect(updated?.description, 'Updated synthetic description.');
    expect(updated?.specialPlanCategory, SpecialPlanCategory.anniversary);
    await tester.scrollUntilVisible(
      find.text('No preparation tasks yet.'),
      240,
    );
    expect(find.text('No preparation tasks yet.'), findsOneWidget);
    expect(find.text('The intention'), findsOneWidget);
  });

  testWidgets(
    'aggregate deletion requires confirmation and preserves on cancel',
    (tester) async {
      final application = app();
      await application.scheduling.savePlanAggregate(
        plan: plan(),
        steps: const [],
        dependencies: const [],
      );
      await pumpDetails(tester, application);

      await tester.tap(find.byKey(const ValueKey('plan-details-overflow')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete plan'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this plan?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirmation-safe-action')));
      await tester.pumpAndSettle();
      expect(await application.scheduling.findPlan(planId), isNotNull);

      await tester.tap(find.byKey(const ValueKey('plan-details-overflow')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete plan'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('confirmation-primary-action')),
      );
      await tester.pumpAndSettle();
      expect(await application.scheduling.findPlan(planId), isNull);
    },
  );
}
