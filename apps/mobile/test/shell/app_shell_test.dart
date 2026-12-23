import '../support/test_authentication_platform.dart';

import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/app_shell.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/canonical_care_models.dart'
    show PreferenceAuthor, PreferenceProvenance;
import 'package:together/domain/repository_contracts.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/features/space/your_space_page.dart';
import 'package:together/features/care/care_activity_adapter.dart';
import 'package:together/features/care/care_preferences_model.dart';
import 'package:together/features/scheduling/planning_overview_page.dart';
import "package:together/main.dart";

void scrollToEnd(WidgetTester tester, Finder scrollable) {
  final state = tester.state<ScrollableState>(scrollable);
  state.position.jumpTo(state.position.maxScrollExtent);
}

void main() {
  testWidgets('switching sections does not create Android Back history', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Make the little things count.'), findsOneWidget);
    expect(find.text('The little things add up.'), findsNothing);
  });

  testWidgets('Planning navigator retains its synthetic nested route', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    final planningHost = find.byWidgetPredicate(
      (widget) =>
          widget is Offstage &&
          widget.child is Navigator &&
          (widget.child as Navigator).key is GlobalKey<NavigatorState> &&
          widget.key == const ValueKey('planning-navigator-layer'),
      skipOffstage: false,
    );
    expect(planningHost, findsOneWidget);
    final navigatorWidget =
        (planningHost.evaluate().single.widget as Offstage).child as Navigator;
    final planningNavigator = Navigator.of(
      tester.element(find.byKey(navigatorWidget.key!, skipOffstage: false)),
    );
    planningNavigator.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Synthetic planning child')),
      ),
    );
    await tester.pumpAndSettle();
    expect(planningNavigator.canPop(), isTrue);

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care').last);
    await tester.pumpAndSettle();
    expect(planningNavigator.canPop(), isTrue);

    planningNavigator.pop();
    await tester.pumpAndSettle();
    expect(planningNavigator.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today opens retained Planning and Back returns to Today', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-plans')),
      160,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('today')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('Every moment starts somewhere.'), findsOneWidget);

    final simpleFilterFinder = find.byKey(
      const ValueKey('planning-filter-simple'),
    );
    await tester.ensureVisible(simpleFilterFinder);
    await tester.ensureVisible(simpleFilterFinder);
    await tester.pumpAndSettle();
    await tester.tap(simpleFilterFinder);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('planning-search')),
      'remember this search',
    );
    await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('planning-status-option-draft')),
    );
    final nameSort = find.byKey(const ValueKey('planning-sort-nameAZ'));
    await tester.ensureVisible(nameSort);
    await tester.tap(nameSort);
    await tester.tap(find.byKey(const ValueKey('planning-apply-filters')));
    await tester.pumpAndSettle();
    final planningScroll = find
        .descendant(
          of: find.byType(PlanningOverviewPage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(planningScroll, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const PageStorageKey('today')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('Make the little things count.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-plans')),
      160,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('today')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('planning-search')))
          .controller
          ?.text,
      'remember this search',
    );
    expect(
      find.byKey(const ValueKey('planning-active-status-draft')),
      findsOneWidget,
    );
    final simpleFilterPill = tester.widget<TogetherFilterPill>(
      find.byKey(const ValueKey('planning-filter-simple')),
    );
    expect(simpleFilterPill.selected, isTrue);
    await tester.tap(find.byKey(const ValueKey('planning-filter-sort')));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RadioListTile &&
            widget.value.toString() == '_PlanSortOption.nameAZ' &&
            widget.selected,
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('planning-apply-filters')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Plan a moment opens the shared plan type selection sheet', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quick actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan a moment'));
    await tester.pumpAndSettle();
    expect(find.text('Simple plan'), findsOneWidget);
    expect(find.text('Special plan'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('plan-type-special')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-special-plan')));
    await tester.pumpAndSettle();
    expect(find.text('Make it memorable.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('special-plan-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Make the little things count.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Quick Action creates a Simple Plan and opens it in Planning', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quick actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan a moment'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    expect(find.text('Plan a little moment'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'A small shared adventure',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-save')));
    await tester.pumpAndSettle();

    final application = ProviderScope.containerOf(
      tester.element(find.byType(TogetherAppShell)),
    ).read(applicationSessionsProvider).sessions;
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      hasLength(1),
    );
    expect(find.text('A small shared adventure'), findsOneWidget);
    expect(find.text('Showing 1 of 1 plans'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('1 saved plans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your plans creation is reflected on Today', (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-plans')),
      160,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('today')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create your first plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create your first plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'Today connected synthetic plan',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-save')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.textContaining('1 saved plans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your Space retains its child route and returns to origin', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(find.text('Make time for what matters.'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    expect(find.text('Your Space'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Saved Ideas'),
      180,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('Saved ideas.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.drag(spaceScroll, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Your Space'), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    expect(find.text('Make time for what matters.'), findsOneWidget);
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.calendar,
    );
  });

  testWidgets("starts on Today and switches destinations", (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(find.text("Make the little things count."), findsOneWidget);
    await tester.tap(find.text("Calendar").last);
    await tester.pumpAndSettle();
    expect(find.text("Make time for what matters."), findsOneWidget);
    await tester.tap(find.text("Care").last);
    await tester.pumpAndSettle();
    expect(
      find.text("Thoughtfulness starts with the little things."),
      findsOneWidget,
    );
    await tester.tap(find.text("Insights").last);
    await tester.pumpAndSettle();
    expect(find.text("The little things add up."), findsOneWidget);
  });

  testWidgets(
    'Calendar Reminders entry is honest and Back returns to Calendar',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Reminders'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('navigation-dock-surface')),
        findsNothing,
      );
      expect(find.byTooltip('Quick actions'), findsNothing);
      expect(find.text('Reminders'), findsOneWidget);
      expect(
        find.textContaining('Delivery is not scheduled yet.'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Make time for what matters.'),
        160,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('calendar')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Make time for what matters.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Insights opens the Goals workflow without changing Today', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    final manageGoals = find.byKey(const ValueKey('insights-manage-goals'));
    await tester.scrollUntilVisible(
      manageGoals,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(manageGoals);
    await tester.pumpAndSettle();
    await tester.tap(manageGoals);
    await tester.pumpAndSettle();
    expect(find.text('Goals'), findsOneWidget);
    expect(find.byType(TogetherSecondaryPageHeader), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    expect(find.byTooltip('Back'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    expect(find.byType(TogetherNavigationDock).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('goal-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    expect(find.text('Make the little things count.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Insights opens the read-only session report and returns', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(TogetherActionRow, 'Reports'),
      220,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(
      find.byKey(const ValueKey('insights-page-scroll')),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TogetherActionRow, 'Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Reports.'), findsOneWidget);
    expect(find.text('0 recorded moments this month'), findsOneWidget);
    expect(
      find.text('No complete activity history is available.'),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const ValueKey('insights-page-scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('The little things add up.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets("four Quick Actions and appearance work", (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("Quick actions"));
    await tester.pumpAndSettle();
    expect(find.text("Log an action"), findsOneWidget);
    expect(find.text("Create a reminder"), findsOneWidget);
    expect(find.text("Plan a moment"), findsOneWidget);
    expect(find.text("Remember something"), findsOneWidget);
    expect(find.byType(TogetherActionRow), findsNWidgets(4));
    expect(find.text("Write a message"), findsNothing);
    expect(find.text("Save an idea"), findsNothing);
    expect(find.text("Add an occasion"), findsNothing);
    expect(
      find.text(
        'Save a reminder for later; notification delivery is not scheduled.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('workflow is not available yet.'), findsNothing);
    expect(
      find.textContaining('management is not available yet.'),
      findsNothing,
    );
    await tester.tap(find.text('Log an action'));
    final viewportHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    var footerVisible = false;
    for (var frame = 0; frame < 12 && !footerVisible; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
      final sheet = find.byType(BottomSheet);
      footerVisible =
          find
              .text('Record something that has already happened.')
              .evaluate()
              .isNotEmpty &&
          sheet.evaluate().isNotEmpty &&
          tester.getRect(sheet.last).bottom <= viewportHeight;
    }
    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      find.text('Record something that has already happened.'),
      findsOneWidget,
    );
    expect(footerVisible, isTrue);
    expect(find.byType(TogetherNavigationDock).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('cancel-action')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.tap(find.byTooltip("Profile and settings"));
    await tester.pumpAndSettle();
    expect(find.text("Your Space"), findsOneWidget);
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    scrollToEnd(tester, spaceScroll);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("Dark"));
    await tester.tap(find.text("Dark"));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text("Appearance"))).brightness,
      Brightness.dark,
    );
  });

  testWidgets(
    'Quick Action opens the general reminder editor directly and preserves origin',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Quick actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create a reminder'));
      await tester.pumpAndSettle();

      expect(find.text('General reminder'), findsOneWidget);
      expect(find.text('Reminders'), findsNothing);
      await tester.enterText(
        find.byType(TextField),
        'Synthetic quick reminder',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save reminder'));
      await tester.pumpAndSettle();

      final application = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      ).read(applicationSessionsProvider).sessions;
      final reminders = await application.scheduling
          .watchReminderDefinitions()
          .first;
      expect(reminders, hasLength(1));
      expect(reminders.single.title, 'Synthetic quick reminder');
      expect(find.text('Make the little things count.'), findsOneWidget);
      expect(find.byTooltip('Quick actions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('secondary route hides root dock and Back restores it', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('navigation-dock-surface')),
      findsOneWidget,
    );
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('navigation-dock-surface')),
      findsOneWidget,
    );
    await tester.tap(find.text('Occasions'));
    await tester.pumpAndSettle();
    expect(find.text('No occasions yet.'), findsOneWidget);
    expect(find.byKey(const ValueKey('navigation-dock-surface')), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('navigation-dock-surface')),
      findsOneWidget,
    );
    expect(find.text('Calendar'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your Space connects About her and Settings', (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    expect(find.text('Your Space'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('your-space-about-her')));
    await tester.pumpAndSettle();
    final aboutScroll = find
        .descendant(
          of: find.byType(AboutHerPage),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(
      find.text('A place for details she has chosen to share.'),
      findsOneWidget,
    );
    scrollToEnd(tester, aboutScroll);
    await tester.pumpAndSettle();
    expect(find.text('Boundaries'), findsOneWidget);
    tester.state<ScrollableState>(aboutScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    scrollToEnd(tester, spaceScroll);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-privacy-status')),
    );
    expect(
      find.textContaining('Encrypted production storage is not enabled yet.'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Use synthetic data until the required security checks pass.',
      ),
      findsOneWidget,
    );
    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsPage),
          matching: find.byType(Scrollable),
        )
        .first;
    scrollToEnd(tester, settingsScroll);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-application-lock')),
    );
    expect(
      find.byKey(const ValueKey('application-lock-toggle')),
      findsOneWidget,
    );
    expect(find.text('1 minute of inactivity'), findsOneWidget);
    expect(find.text('Lock now'), findsOneWidget);
    tester.state<ScrollableState>(settingsScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.dark,
    );
    scrollToEnd(tester, settingsScroll);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('notification-permission-panel')),
      findsOneWidget,
    );
    expect(find.text('Notifications'), findsOneWidget);
    await tester.ensureVisible(find.text('Data management'));
    await tester.tap(find.text('Data management'));
    await tester.pumpAndSettle();
    scrollToEnd(tester, find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Encrypted production storage is currently disabled.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings Calendar status opens existing Calendar controls', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();

    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    scrollToEnd(tester, spaceScroll);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-settings')));
    await tester.pumpAndSettle();

    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsPage),
          matching: find.byType(Scrollable),
        )
        .first;
    scrollToEnd(tester, settingsScroll);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.descendant(
        of: find.byType(SettingsPage),
        matching: find.text('Calendar'),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(SettingsPage),
        matching: find.text('Calendar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UnavailableDestinationPage), findsOneWidget);
    expect(
      find.text('Calendar access remains optional and read-only.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open Calendar'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('calendar-date-system-selector')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('calendar-settings')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('calendar-date-system-selector')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Remember something saves to the shared About her collection', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Quick actions'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Remember something'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Remember something'));
    await tester.pumpAndSettle();
    expect(find.text('Remember something'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('about-her-title')));
    await tester.enterText(
      find.byKey(const ValueKey('about-her-title')),
      'Synthetic favorite place',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('about-her-save')));
    await tester.pumpAndSettle();

    final application = ProviderScope.containerOf(
      tester.element(find.byType(TogetherAppShell)),
    ).read(applicationSessionsProvider).sessions;
    expect(application.care.preferences, hasLength(1));
    expect(
      application.care.preferences.single.title,
      'Synthetic favorite place',
    );
    expect(
      application.care.preferences.single.canonicalCategoryCode?.value,
      'about.interests',
    );
    expect(find.text('Today'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-about-her')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interests & wishes').first);
    await tester.pumpAndSettle();
    expect(find.text('Synthetic favorite place'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Saved Ideas retains local idea creation after shortcut removal',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Saved Ideas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved Ideas'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('idea-add')));
      await tester.pumpAndSettle();

      expect(find.text('What are you thinking?'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('idea-title-field')),
        'A synthetic idea',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('idea-save')));
      await tester.pumpAndSettle();

      final application = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      ).read(applicationSessionsProvider).sessions;
      expect(application.savedIdeas.ideas, hasLength(1));
      expect(application.savedIdeas.ideas.single.title, 'A synthetic idea');
      expect(find.text('Saved ideas.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Message Treasury and Calendar retain local message and occasion creation',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Message Treasury'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Message Treasury'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-add')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('message-add')));
      await tester.pumpAndSettle();
      expect(find.text('Write a message').last, findsOneWidget);
      expect(
        find.byKey(const ValueKey('navigation-dock-surface')),
        findsNothing,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Message Treasury'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Calendar exposes local occasion creation without the dock', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();

    final occasionsEntry = find.widgetWithText(ActionChip, 'Occasions');
    await tester.ensureVisible(occasionsEntry);
    await tester.pumpAndSettle();
    await tester.tap(occasionsEntry);
    await tester.pumpAndSettle();
    expect(find.text('No occasions yet.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.tap(find.text('Add an occasion'));
    await tester.pumpAndSettle();
    expect(find.text('Add an occasion'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Care activity details opens canonical Reminders and Back preserves activity',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      );
      final application = container.read(applicationSessionsProvider).sessions;
      const activityName = 'Synthetic preparation reminder route';
      const preparationNotes = 'Keep the synthetic notes exactly as written.';
      final now = DateTime(2026, 12, 23);
      final activity = createCareActivityDefinition(
        id: '00000000-0000-4000-8000-000000000910',
        name: activityName,
        category: ActivityCategory.preparation,
        context: CareContext.everydayCare,
        requiresPreparation: true,
        preparationNotes: preparationNotes,
        createdAt: now,
        lastModifiedAt: now,
      );
      expect(application.care.activities.create(activity, now: now), isNull);

      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      final careLibraryEntry = find.byKey(
        const ValueKey('care-hub-activities'),
      );
      await tester.drag(
        find
            .descendant(
              of: find.byKey(const PageStorageKey('care')),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      await tester.tap(careLibraryEntry);
      await tester.pumpAndSettle();
      expect(find.text('Care activities.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(activityName),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(
                const PageStorageKey<String>('care-activities-library'),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text(activityName));
      await tester.pumpAndSettle();

      expect(find.text(preparationNotes), findsWidgets);
      expect(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reminders'), findsOneWidget);
      expect(
        find.textContaining('Delivery is not scheduled yet.'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('No reminders yet.'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No reminders yet.'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Care activities.'), findsOneWidget);
      expect(find.text(activityName), findsOneWidget);
      final recovered = application.care.activities.activities.single;
      expect(recovered.id, activity.id);
      expect(recovered.preparationNotes, preparationNotes);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Your Space opens the shared general activity library', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Activity Library'),
      180,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(find.text('Activity Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity Library'));
    await tester.pumpAndSettle();
    expect(find.text('Activity library.'), findsOneWidget);
    expect(find.text('Little ways to make her feel loved.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'About her contextual preference reaches activity details through both app routes',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      );
      final application = container.read(applicationSessionsProvider).sessions;
      const activityName = 'Offer synthetic chamomile tea';
      final now = DateTime(2026, 12, 22);
      final activity = createCareActivityDefinition(
        id: '00000000-0000-4000-8000-000000000101',
        name: activityName,
        context: CareContext.everydayCare,
        createdAt: now,
        lastModifiedAt: now,
      );
      expect(application.care.activities.create(activity, now: now), isNull);

      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('your-space-about-her')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Likes & dislikes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add detail'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('about-her-title')),
        'Synthetic chamomile preference',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is DropdownButtonFormField<PreferenceContext>,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Everyday care').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('about-her-save')));
      await tester.pumpAndSettle();

      final preference = application.care.preferences.single;
      expect(preference.title, 'Synthetic chamomile preference');
      expect(preference.canonicalCategoryCode?.value, 'about.likes');
      expect(preference.contexts, {PreferenceContext.everyday});
      expect(preference.authoredBy, PreferenceAuthor.user);
      expect(preference.provenance, PreferenceProvenance.explicit);

      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      final spaceScroll = find
          .descendant(
            of: find.byType(YourSpacePage),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Activity Library'),
        180,
        scrollable: spaceScroll,
      );
      await tester.tap(find.text('Activity Library'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(activityName),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text(activityName));
      await tester.pumpAndSettle();
      expect(
        find.text('Your recorded preferences for this context'),
        findsOneWidget,
      );
      expect(find.text('like: Synthetic chamomile preference'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('activity-details-close')));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      final careLibraryEntry = find.byKey(
        const ValueKey('care-hub-activities'),
      );
      await tester.drag(
        find
            .descendant(
              of: find.byKey(const PageStorageKey('care')),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      await tester.tap(careLibraryEntry);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(activityName),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text(activityName));
      await tester.pumpAndSettle();
      expect(
        find.text('Your recorded preferences for this context'),
        findsOneWidget,
      );
      expect(find.text('like: Synthetic chamomile preference'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Your Space opens the Saved Ideas collection', (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Saved Ideas'),
      180,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('Saved ideas.'), findsOneWidget);
    expect(find.text('A few thoughts to come back to.'), findsOneWidget);
    expect(find.text('No ideas saved yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile appearance spacing adapts and remains theme-aware', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Widget app() => ProviderScope(
      overrides: [
        appearanceSettingsStorageProvider.overrideWithValue(
          _TestAppearanceStorage(),
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: TogetherTheme.light(),
          darkTheme: TogetherTheme.dark(),
          themeMode: ref.watch(appearanceControllerProvider),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: TextButton(
                  onPressed: () => showTogetherModal<void>(
                    context,
                    (_) => const ProfileSheet(),
                  ),
                  child: const Text('Open profile'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();
    final appearanceHeading = find.text('Appearance');
    final appearanceControl = find.byType(TogetherSegmentedControl<ThemeMode>);
    final settingsRow = find.ancestor(
      of: find.text('Settings & privacy'),
      matching: find.byType(ListTile),
    );
    await tester.ensureVisible(appearanceHeading);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(appearanceHeading).dy -
          tester.getBottomLeft(settingsRow.first).dy,
      24,
    );
    expect(
      tester.getTopLeft(appearanceControl).dy -
          tester.getBottomLeft(appearanceHeading).dy,
      12,
    );
    final scroll = find
        .ancestor(
          of: appearanceHeading,
          matching: find.byType(SingleChildScrollView),
        )
        .first;
    expect(
      tester
          .widget<SingleChildScrollView>(scroll)
          .padding!
          .resolve(TextDirection.ltr)
          .bottom,
      16,
    );
    expect(
      Theme.of(tester.element(appearanceHeading)).brightness,
      Brightness.light,
    );

    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(appearanceHeading)).brightness,
      Brightness.dark,
    );
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _TestAppearanceStorage implements AppearanceSettingsStorage {
  @override
  Future<String?> readAppearance() async => null;

  @override
  Future<void> writeAppearance(String value) async {}
}

Widget _returningUserApp() => TogetherApp(
  authenticationPlatform: TestAuthenticationPlatform(),
  onboardingStorage: _CompletedOnboardingStorage(),
);

class _CompletedOnboardingStorage implements OnboardingSettingsStorage {
  @override
  Future<bool> readCompleted() async => true;

  @override
  Future<void> writeCompleted(bool completed) async {}
}
