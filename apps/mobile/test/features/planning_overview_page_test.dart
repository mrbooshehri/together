import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/planning_overview_page.dart';
import 'package:together/features/scheduling/special_plan_editor_page.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('Plans and Goals are peer tabs and keep each workspace', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    expect(find.text('Plans'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('planning-create-first-plan')),
      findsOneWidget,
    );
    final selectorRect = tester.getRect(
      find.byKey(const ValueKey('together-segmented-track')),
    );
    final plansEmptyCard = find
        .ancestor(
          of: find.byKey(const ValueKey('planning-create-first-plan')),
          matching: find.byType(TogetherCard),
        )
        .first;
    final plansCardTop = tester.getTopLeft(plansEmptyCard).dy;
    final selectorToPlans = plansCardTop - selectorRect.bottom;
    final selection = find.byKey(
      const ValueKey('together-segmented-selection-position'),
    );
    final selectionElement = tester.element(selection);
    final initialSelectionRect = tester.getRect(selection);
    final goalsTab = find.byKey(const ValueKey('planning-workspace-goals'));
    await tester.tap(goalsTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.element(selection), same(selectionElement));
    expect(
      tester.getRect(selection).left,
      greaterThan(initialSelectionRect.left),
    );
    expect(
      tester.getRect(selection).left,
      lessThan(tester.getRect(goalsTab).left),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('goals-create')), findsOneWidget);
    expect(
      find.byIcon(TogetherIconography.of(TogetherSymbol.flag)),
      findsOneWidget,
    );
    final goalsEmptyCard = find
        .ancestor(
          of: find.text('No goals yet.'),
          matching: find.byType(TogetherCard),
        )
        .first;
    final selectorToGoals =
        tester.getTopLeft(goalsEmptyCard).dy -
        tester
            .getRect(find.byKey(const ValueKey('together-segmented-track')))
            .bottom;
    expect(selectorToGoals, closeTo(selectorToPlans, .5));
    expect(
      find.byKey(const ValueKey('planning-create-first-plan')),
      findsNothing,
    );
    await tester.tap(find.text('Plans'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('planning-create-first-plan')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('goals-create')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty collection and type selection do not create a plan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    expect(find.text('No plans yet.'), findsOneWidget);
    expect(find.text('New plan'), findsOneWidget);
    expect(find.text('No plans match this filter.'), findsNothing);
    final workspaceSelector = tester.widget<TogetherSegmentedControl<int>>(
      find.byKey(const ValueKey('planning-workspace-selector')),
    );
    expect(
      workspaceSelector.segments.map((segment) => segment.icon),
      everyElement(isNull),
    );
    final action = find.byKey(const ValueKey('planning-create-first-plan'));
    final card = find
        .ancestor(of: action, matching: find.byType(TogetherCard))
        .first;
    final cardRect = tester.getRect(card);
    final buttonRect = tester.getRect(action);
    expect(cardRect.left, 24);
    expect(cardRect.right, 369);
    expect(buttonRect.left, cardRect.left + TogetherSpacing.card);
    expect(
      buttonRect.width,
      lessThan(cardRect.width - 2 * TogetherSpacing.card),
    );
    expect(buttonRect.height, greaterThanOrEqualTo(48));

    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    expect(find.text('Simple plan'), findsOneWidget);
    expect(find.text('Special plan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    expect(find.text('Plan a little moment'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('simple-plan-cancel')));
    await tester.pumpAndSettle();
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Special Plan validates name and category before creation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = _application();
    await tester.pumpWidget(_app(application, textScale: 1.8));
    await tester.pumpAndSettle();
    final newPlan = find.text('New plan');
    await tester.ensureVisible(newPlan);
    await tester.pumpAndSettle();
    await tester.tap(newPlan);
    await tester.pumpAndSettle();
    final specialType = find.byKey(const ValueKey('plan-type-special'));
    await tester.ensureVisible(specialType);
    await tester.pumpAndSettle();
    await tester.tap(specialType);
    await tester.pumpAndSettle();
    final continueButton = find.byKey(const ValueKey('continue-special-plan'));
    await tester.ensureVisible(continueButton);
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.byType(SpecialPlanEditorPage), findsOneWidget);
    expect(find.text('Make it memorable.'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final semantics = tester.ensureSemantics();
    final saveLabel = find.text('Create special plan');
    await tester.ensureVisible(saveLabel);
    await tester.tap(saveLabel);
    await tester.pumpAndSettle();
    expect(find.text('Enter a plan name.'), findsOneWidget);
    expect(find.text('Choose a plan category.'), findsOneWidget);
    final nameError = find.byKey(const ValueKey('special-plan-name-error'));
    final categoryError = find.byKey(
      const ValueKey('special-plan-category-error'),
    );
    expect(tester.getRect(nameError).bottom, lessThanOrEqualTo(500));
    expect(tester.getRect(categoryError).bottom, lessThanOrEqualTo(500));
    final nameField = find.byKey(const ValueKey('special-plan-name'));
    await tester.scrollUntilVisible(
      nameField,
      120,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey<String>('special-plan-editor')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(nameField).validationResult,
      SemanticsValidationResult.invalid,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('special-plan-name-error-semantics')),
          )
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('special-plan-category-error-semantics')),
          )
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    semantics.dispose();
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Special Plan editor adapts to dark mode and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = _application();
    await tester.pumpWidget(
      _specialEditorApp(application, dark: true, textScale: 1.8),
    );
    await tester.pumpAndSettle();

    expect(find.text('Make it memorable.'), findsOneWidget);
    expect(find.byKey(const ValueKey('special-plan-save')), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Make it memorable.'))).brightness,
      Brightness.dark,
    );
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const PageStorageKey<String>('special-plan-editor')),
      const Offset(0, -650),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('special-plan-category-trip')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const PageStorageKey<String>('special-plan-editor')),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(find.text('One thing at a time.'), findsOneWidget);
    expect(find.byKey(const ValueKey('special-plan-save')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Special Plan creates an undated categorized plan without tasks',
    (tester) async {
      final application = _application();
      await tester.pumpWidget(
        _app(application, idGenerator: _SpecialFixedPlanIds()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('New plan'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('plan-type-special')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-special-plan')));
      await tester.pumpAndSettle();
      for (final category in SpecialPlanCategory.values) {
        expect(
          find.byKey(ValueKey('special-plan-category-${category.code}')),
          findsOneWidget,
        );
      }
      await tester.tap(
        find.byKey(const ValueKey('special-plan-category-birthday')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('special-plan-name')),
        'A birthday dinner',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('special-plan-save')));
      await tester.pumpAndSettle();

      final plans = await application.scheduling
          .watchPlans(MomentPlanQuery())
          .first;
      expect(plans, hasLength(1));
      expect(plans.single.planType, PlanType.special);
      expect(plans.single.specialPlanCategory, SpecialPlanCategory.birthday);
      expect(plans.single.scheduleAnchor.date, isNull);
      expect(plans.single.status, MomentPlanStatus.draft);
      expect(
        await application.scheduling.watchSteps(plans.single.id).first,
        isEmpty,
      );
      expect(find.text('A birthday dinner'), findsOneWidget);
      expect(find.text('Birthday'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Special Plan date toggle supports a date-only plan', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(
      _app(application, idGenerator: _SpecialFixedPlanIds()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-special')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-special-plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('special-plan-category-trip')));
    await tester.enterText(
      find.byKey(const ValueKey('special-plan-name')),
      'A weekend trip',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const PageStorageKey<String>('special-plan-editor')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('special-plan-date-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('special-plan-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('special-plan-save')));
    await tester.pumpAndSettle();
    final plan =
        (await application.scheduling.watchPlans(MomentPlanQuery()).first)
            .single;
    expect(plan.specialPlanCategory, SpecialPlanCategory.trip);
    expect(plan.scheduleAnchor.date, LocalDate(2026, 12, 20));
    expect(plan.scheduleAnchor.time, isNull);
    expect(find.text('A weekend trip'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Special Plan dirty cancel confirms discard', (tester) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-special')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-special-plan')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('special-plan-name')),
      'Unsaved celebration',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('special-plan-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keep-special-plan-editing')));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved celebration'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('special-plan-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discard-special-plan')));
    await tester.pumpAndSettle();
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(find.text('Planning'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('collection filters preserve type, lifecycle and date meaning', (
    tester,
  ) async {
    final application = _application();
    await _save(
      application,
      _plan(
        1,
        title: 'A little walk',
        type: PlanType.simple,
        status: MomentPlanStatus.active,
        date: LocalDate(2026, 12, 12),
      ),
    );
    await _save(
      application,
      _plan(
        2,
        title: 'A future celebration',
        type: PlanType.special,
        status: MomentPlanStatus.draft,
      ),
    );
    await _save(
      application,
      _plan(
        3,
        title: 'An older unclassified plan',
        status: MomentPlanStatus.proposed,
        date: LocalDate(2026, 12, 20),
      ),
    );

    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
    expect(find.text('A little walk'), findsOneWidget);
    expect(find.text('A future celebration'), findsOneWidget);
    expect(find.text('An older unclassified plan'), findsOneWidget);
    expect(find.text('Dec 12, 2026'), findsOneWidget);
    expect(find.text('Date not decided'), findsOneWidget);
    expect(find.text('Plan type not recorded'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-filter-simple')));
    await tester.pumpAndSettle();
    expect(find.text('A little walk'), findsOneWidget);
    expect(find.text('A future celebration'), findsNothing);
    expect(find.text('An older unclassified plan'), findsNothing);

    final specialFilter = find.byKey(const ValueKey('planning-filter-special'));
    await tester.ensureVisible(specialFilter);
    await tester.tap(specialFilter);
    await tester.pumpAndSettle();
    expect(find.text('A future celebration'), findsOneWidget);
    expect(find.text('A little walk'), findsNothing);

    final filterSort = find.byKey(const ValueKey('planning-filter-sort'));
    await tester.ensureVisible(filterSort);
    await tester.pumpAndSettle();
    await tester.tap(filterSort);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('planning-status-option-draft')),
    );
    await tester.tap(find.byKey(const ValueKey('planning-apply-filters')));
    await tester.pumpAndSettle();
    expect(find.text('A future celebration'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('planning-status-option-draft')),
    );
    await tester.tap(find.byKey(const ValueKey('planning-apply-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('planning-filter-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A little walk'));
    await tester.pumpAndSettle();
    expect(find.text('A little walk'), findsOneWidget);
    expect(find.text('Preparation checklist'), findsOneWidget);
    expect(find.text('Synthetic planning step'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small dark layout adapts to large text', (tester) async {
    final application = _application();
    final plan = _plan(
      4,
      title: 'Unclassified',
      status: MomentPlanStatus.proposed,
    );
    await _save(application, plan);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(application, dark: true, textScale: 1.8));
    await tester.pumpAndSettle();
    expect(find.text('Planning'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('planning-workspace-plans')),
      findsOneWidget,
    );
    expect(find.text('Unclassified'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final specialFilter = find.byKey(const ValueKey('planning-filter-special'));
    await tester.scrollUntilVisible(
      specialFilter,
      120,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey<String>('planning-workspace')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(specialFilter.hitTestable(), findsOneWidget);
    await tester.tap(specialFilter);
    await tester.pumpAndSettle();
    expect(find.text('No plans match this filter.'), findsOneWidget);
    expect(find.text('Every moment starts somewhere.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search matches title and description without case sensitivity', (
    tester,
  ) async {
    final application = _application();
    await _save(
      application,
      _plan(
        11,
        title: 'A Quiet Evening',
        description: 'A walk beneath the moon',
        type: PlanType.simple,
        status: MomentPlanStatus.active,
      ),
    );
    await _save(
      application,
      _plan(
        12,
        title: 'A Small Picnic',
        description: 'Pack something for the garden',
        type: PlanType.special,
        status: MomentPlanStatus.draft,
      ),
    );

    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('planning-search'));
    await tester.enterText(search, 'EVENING');
    await tester.pumpAndSettle();
    expect(find.text('A Quiet Evening'), findsOneWidget);
    expect(find.text('A Small Picnic'), findsNothing);
    expect(find.text('Showing 1 of 2 plans'), findsOneWidget);

    await tester.enterText(search, 'MOON');
    await tester.pumpAndSettle();
    expect(find.text('A Quiet Evening'), findsOneWidget);
    expect(find.text('Showing 1 of 2 plans'), findsOneWidget);

    await tester.enterText(search, 'not present');
    await tester.pumpAndSettle();
    expect(find.text('No plans match this filter.'), findsOneWidget);
    expect(find.text('Every moment starts somewhere.'), findsNothing);
    expect(find.text('Showing 0 of 2 plans'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-clear-search')));
    await tester.pumpAndSettle();
    expect(find.text('A Quiet Evening'), findsOneWidget);
    expect(find.text('A Small Picnic'), findsOneWidget);
  });

  testWidgets('status filters are multi-select, removable and clearable', (
    tester,
  ) async {
    final application = _application();
    await _save(
      application,
      _plan(21, title: 'Written later', status: MomentPlanStatus.draft),
    );
    await _save(
      application,
      _plan(22, title: 'In progress plan', status: MomentPlanStatus.active),
    );
    final finished = _plan(
      23,
      title: 'Finished plan',
      status: MomentPlanStatus.draft,
    );
    final finishedStep = PlanStep(
      id: _id(100023),
      planId: finished.id,
      title: 'Synthetic planning step',
      isRequired: true,
    );
    await application.scheduling.savePlanAggregate(
      plan: finished,
      steps: [finishedStep],
      dependencies: const [],
    );
    final plannedFinished = finished.plan(
      at: UtcInstant.fromMicrosecondsSinceEpoch(
        finished.modifiedAt.microsecondsSinceEpoch + 1,
      ),
    );
    await application.scheduling.savePlanAggregate(
      plan: plannedFinished,
      steps: [finishedStep],
      dependencies: const [],
    );
    final activeFinished = plannedFinished.activate(
      at: UtcInstant.fromMicrosecondsSinceEpoch(
        plannedFinished.modifiedAt.microsecondsSinceEpoch + 1,
      ),
    );
    await application.scheduling.savePlanAggregate(
      plan: activeFinished,
      steps: [finishedStep],
      dependencies: const [],
    );
    final completedAt = UtcInstant.fromMicrosecondsSinceEpoch(
      activeFinished.modifiedAt.microsecondsSinceEpoch + 1,
    );
    await application.scheduling.completePlanStep(
      planId: activeFinished.id,
      stepId: finishedStep.id,
      at: completedAt,
    );
    final completedSteps = await application.scheduling
        .watchSteps(activeFinished.id)
        .first;
    final completedFinished = activeFinished.complete(
      at: completedAt,
      stepGraph: PlanDependencyGraph(
        activeFinished.id,
        const [],
        steps: completedSteps,
      ),
    );
    await application.scheduling.savePlanAggregate(
      plan: completedFinished,
      steps: completedSteps,
      dependencies: const [],
    );

    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('planning-status-option-draft')),
    );
    await tester.tap(
      find.byKey(const ValueKey('planning-status-option-active')),
    );
    await tester.tap(find.byKey(const ValueKey('planning-apply-filters')));
    await tester.pumpAndSettle();

    expect(find.text('Written later'), findsOneWidget);
    expect(find.text('In progress plan'), findsOneWidget);
    expect(find.text('Finished plan'), findsNothing);
    expect(find.text('Showing 2 of 3 plans'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('planning-active-status-draft')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('planning-active-status-draft')),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Written later'), findsNothing);
    expect(find.text('In progress plan'), findsOneWidget);
    expect(find.text('Showing 1 of 3 plans'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('planning-clear-filters')));
    await tester.pumpAndSettle();
    expect(find.text('Written later'), findsOneWidget);
    expect(find.text('In progress plan'), findsOneWidget);
    expect(find.text('Finished plan'), findsOneWidget);
    expect(find.text('Showing 3 of 3 plans'), findsOneWidget);
  });

  testWidgets('sort options are deterministic and keep undated plans', (
    tester,
  ) async {
    final application = _application();
    for (final plan in [
      _plan(
        31,
        title: 'Zebra future',
        status: MomentPlanStatus.proposed,
        date: LocalDate(2026, 12, 3),
      ),
      _plan(
        32,
        title: 'Alpha future',
        status: MomentPlanStatus.proposed,
        date: LocalDate(2026, 12, 2),
      ),
      _plan(
        33,
        title: 'Recent past',
        status: MomentPlanStatus.proposed,
        date: LocalDate(2026, 11, 30),
      ),
      _plan(
        34,
        title: 'Older past',
        status: MomentPlanStatus.proposed,
        date: LocalDate(2026, 11, 20),
      ),
      _plan(35, title: 'Zebra undated', status: MomentPlanStatus.proposed),
      _plan(36, title: 'Alpha undated', status: MomentPlanStatus.proposed),
    ]) {
      await _save(application, plan);
    }

    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    expect(_visiblePlanOrder(tester), [
      'Alpha future',
      'Zebra future',
      'Recent past',
      'Older past',
      'Alpha undated',
      'Zebra undated',
    ]);

    await _selectSort(tester, _PlanSortOptionTest.undatedFirst);
    expect(_visiblePlanOrder(tester), [
      'Alpha undated',
      'Zebra undated',
      'Older past',
      'Recent past',
      'Alpha future',
      'Zebra future',
    ]);

    await _selectSort(tester, _PlanSortOptionTest.nameAZ);
    expect(_visiblePlanOrder(tester), [
      'Alpha future',
      'Alpha undated',
      'Older past',
      'Recent past',
      'Zebra future',
      'Zebra undated',
    ]);

    await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('planning-reset')));
    await tester.pumpAndSettle();
    expect(_visiblePlanOrder(tester).first, 'Alpha future');
    expect(_visiblePlanOrder(tester).last, 'Zebra undated');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Simple Plan requires a non-blank name before saving', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('simple-plan-save'));
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Enter a plan name.'), findsOneWidget);
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed repository save retains the entered draft', (
    tester,
  ) async {
    final application = _application();
    final commands = SchedulingCommands(
      session: application.scheduling,
      messageExists: (_) => false,
      planningRepository: () =>
          throw const RepositoryFailure(RepositoryFailureCode.storageNotReady),
      reminderRepository: null,
      availabilityRepository: null,
      calendarSourceRepository: null,
    );
    await tester.pumpWidget(_app(application, commands: commands));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    final name = find.byKey(const ValueKey('simple-plan-name'));
    await tester.enterText(name, 'Keep this draft after failure');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-save')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(name).controller!.text,
      'Keep this draft after failure',
    );
    expect(
      find.text('Planning is temporarily unavailable. Try saving again.'),
      findsOneWidget,
    );
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('undated Simple Plan saves preparation steps once and is shown', (
    tester,
  ) async {
    final application = _application();
    await _save(
      application,
      _plan(700, title: 'A hidden older plan', status: MomentPlanStatus.draft),
    );
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('planning-search')),
      'will not match',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'A quiet walk together',
    );
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-description')),
      'Take the river path after lunch.',
    );
    await tester.tap(find.byKey(const ValueKey('simple-plan-add-task')));
    await tester.pumpAndSettle();
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-task-0')),
      'Choose a nearby trail',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-add-task')));
    await tester.pumpAndSettle();
    final removeSecondTask = find.byKey(
      const ValueKey('simple-plan-remove-task-1'),
    );
    await tester.ensureVisible(removeSecondTask);
    await tester.tap(find.byKey(const ValueKey('simple-plan-remove-task-1')));
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('simple-plan-save'));
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();

    final plans = await application.scheduling
        .watchPlans(MomentPlanQuery())
        .first;
    expect(plans, hasLength(2));
    final plan = plans.singleWhere(
      (value) => value.title == 'A quiet walk together',
    );
    expect(plan.planType, PlanType.simple);
    expect(plan.status, MomentPlanStatus.draft);
    expect(plan.description, 'Take the river path after lunch.');
    expect(plan.scheduleAnchor.date, isNull);
    expect(plan.scheduleAnchor.time, isNull);
    expect(plan.scheduleAnchor.timeZoneId, isNull);
    expect(plan.createdAt, UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1)));
    expect(plan.modifiedAt, plan.createdAt);
    expect(plan.id, _id(800000));
    final steps = await application.scheduling.watchSteps(plan.id).first;
    expect(steps, hasLength(1));
    expect(steps.single.id, _id(800001));
    expect(steps.single.title, 'Choose a nearby trail');
    expect(steps.single.isRequired, isFalse);
    expect(find.text('A quiet walk together'), findsOneWidget);
    expect(find.text('Showing 2 of 2 plans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('date-only Simple Plan preserves its selected date', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'A date-only plan',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-date-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('December 12, 2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('simple-plan-save')));
    await tester.pumpAndSettle();
    expect(find.text('Plan a little moment'), findsNothing);
    expect(find.text('Choose a target date.'), findsNothing);

    final plans = await application.scheduling
        .watchPlans(MomentPlanQuery())
        .first;
    final dateOnly = plans.single;
    expect(dateOnly.title, 'A date-only plan');
    expect(dateOnly.scheduleAnchor.date, LocalDate(2026, 12, 12));
    expect(dateOnly.scheduleAnchor.time, isNull);
    expect(dateOnly.scheduleAnchor.timeZoneId, isNull);
    expect(find.text('Plan a little moment'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('timed Simple Plan stores local time and time-zone ID', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'A timed plan',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-date-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('13').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('simple-plan-time-toggle')),
    );
    await tester.tap(find.byKey(const ValueKey('simple-plan-time-toggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('simple-plan-time')));
    await tester.tap(find.byKey(const ValueKey('simple-plan-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-save')));
    await tester.pumpAndSettle();

    final timed =
        (await application.scheduling.watchPlans(MomentPlanQuery()).first)
            .single;
    expect(timed.title, 'A timed plan');
    expect(timed.scheduleAnchor.date, LocalDate(2026, 12, 13));
    expect(timed.scheduleAnchor.time, LocalTime(12, 0));
    expect(timed.scheduleAnchor.timeZoneId, TimeZoneId.parse('Asia/Tehran'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cancel protects dirty form and creates no records', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'Unsaved walk',
    );
    await tester.tap(find.byKey(const ValueKey('simple-plan-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keep-simple-plan-editing')));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved walk'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('simple-plan-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discard-simple-plan')));
    await tester.pumpAndSettle();
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });
}

enum _PlanSortOptionTest { undatedFirst, nameAZ }

Future<void> _selectSort(
  WidgetTester tester,
  _PlanSortOptionTest option,
) async {
  await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
  await tester.pumpAndSettle();
  final sortOption = find.byKey(ValueKey('planning-sort-${option.name}'));
  await tester.ensureVisible(sortOption);
  await tester.tap(sortOption);
  await tester.tap(find.byKey(const ValueKey('planning-apply-filters')));
  await tester.pumpAndSettle();
}

List<String> _visiblePlanOrder(WidgetTester tester) {
  const names = [
    'Alpha future',
    'Zebra future',
    'Recent past',
    'Older past',
    'Zebra undated',
    'Alpha undated',
  ];
  final positions = <String, double>{
    for (final name in names) name: tester.getTopLeft(find.text(name)).dy,
  };
  return positions.keys.toList()
    ..sort((left, right) => positions[left]!.compareTo(positions[right]!));
}

Widget _app(
  ApplicationSessions application, {
  bool dark = false,
  double textScale = 1,
  UuidV4Generator? idGenerator,
  SchedulingCommands? commands,
}) => ProviderScope(
  overrides: [
    databasePersistenceGateProvider.overrideWithValue(false),
    if (commands != null)
      schedulingCommandsProvider(application).overrideWithValue(commands),
    localTimeZoneIdProvider.overrideWith(
      (ref) async => TimeZoneId.parse('Asia/Tehran'),
    ),
  ],
  child: MaterialApp(
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: PlanningOverviewPage(
      application: application,
      onBack: () {},
      onProfile: () {},
      idGenerator: idGenerator ?? _FixedPlanIds(),
    ),
  ),
);

Widget _specialEditorApp(
  ApplicationSessions application, {
  required bool dark,
  required double textScale,
}) => ProviderScope(
  overrides: [
    databasePersistenceGateProvider.overrideWithValue(false),
    localTimeZoneIdProvider.overrideWith(
      (ref) async => TimeZoneId.parse('Asia/Tehran'),
    ),
  ],
  child: MaterialApp(
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: SpecialPlanEditorPage(
      application: application,
      onBack: () {},
      onProfile: () {},
    ),
  ),
);

ApplicationSessions _application() => ApplicationSessions.create(
  clock: () => DateTime.utc(2026, 12, 1),
  demoSettings: const DemoSettings(),
);

MomentPlan _plan(
  int suffix, {
  required String title,
  PlanType? type,
  String? description,
  required MomentPlanStatus status,
  LocalDate? date,
}) => MomentPlan(
  id: _id(suffix),
  title: title,
  description: description,
  planType: type,
  specialPlanCategory: type == PlanType.special
      ? SpecialPlanCategory.anniversary
      : null,
  scheduleAnchor: PlanScheduleAnchor.standalone(date: date),
  status: status,
  createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000),
  modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000),
);

Future<void> _save(ApplicationSessions application, MomentPlan plan) =>
    application.scheduling.savePlanAggregate(
      plan: plan,
      steps: [
        PlanStep(
          id: _id(
            100000 + int.parse(plan.id.toString().substring(24), radix: 16),
          ),
          planId: plan.id,
          title: 'Synthetic planning step',
          isRequired: plan.status != MomentPlanStatus.completed,
        ),
      ],
      dependencies: const [],
    );

UuidV4 _id(int suffix) => UuidV4.parse(
  '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
);

final class _FixedPlanIds implements UuidV4Generator {
  var _next = 800000;

  @override
  UuidV4 next() => _id(_next++);
}

final class _SpecialFixedPlanIds implements UuidV4Generator {
  var _next = 900000;

  @override
  UuidV4 next() => _id(_next++);
}
