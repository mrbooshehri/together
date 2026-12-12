import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/plan_details_page.dart';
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

  Future<void> pumpDetails(WidgetTester tester, ApplicationSessions app) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlanDetailsPage(
            application: app,
            planId: planId,
            onProfile: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
    await tester.tap(find.widgetWithText(TextButton, 'Keep plan'));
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
    expect(find.text('No preparation tasks yet.'), findsOneWidget);
    expect(
      (await application.scheduling.findPlan(planId))?.specialPlanCategory,
      SpecialPlanCategory.anniversary,
    );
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
      await tester.tap(find.widgetWithText(TextButton, 'Keep plan'));
      await tester.pumpAndSettle();
      expect(await application.scheduling.findPlan(planId), isNotNull);

      await tester.tap(find.byKey(const ValueKey('plan-details-overflow')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete plan'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete plan'));
      await tester.pumpAndSettle();
      expect(await application.scheduling.findPlan(planId), isNull);
    },
  );
}
