import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/app_shell.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
import 'package:together/l10n/app_localizations.dart';
import "package:together/main.dart";

void main() {
  testWidgets('switching sections does not create Android Back history', (
    tester,
  ) async {
    await tester.pumpWidget(const TogetherApp());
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
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();

    final planningHost = find.byWidgetPredicate(
      (widget) =>
          widget is Offstage &&
          widget.child is Navigator &&
          (widget.child as Navigator).key is GlobalKey<NavigatorState>,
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
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('Every moment starts somewhere.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-filter-simple')));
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
    await tester.tap(find.byTooltip('Profile and settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Your space.'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Planning'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Make the little things count.'), findsOneWidget);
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
    final simpleFilter = tester.widget<TogetherFilterPill>(
      find.byKey(const ValueKey('planning-filter-simple')),
    );
    expect(simpleFilter.selected, isTrue);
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
    await tester.pumpWidget(const TogetherApp());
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
    await tester.pumpWidget(const TogetherApp());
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
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile full-page destinations return to the Profile sheet', (
    tester,
  ) async {
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gift ideas'));
    await tester.pumpAndSettle();

    expect(find.text('Saved ideas.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Your space.'), findsOneWidget);
    expect(find.text('Gift ideas'), findsOneWidget);
  });

  testWidgets("starts on Today and switches destinations", (tester) async {
    await tester.pumpWidget(const TogetherApp());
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
  testWidgets('Insights opens the Goals workflow without changing Today', (
    tester,
  ) async {
    await tester.pumpWidget(const TogetherApp());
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
    expect(find.byType(TogetherNavigationDock), findsOneWidget);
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
  testWidgets("quick actions and appearance work", (tester) async {
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("Quick actions"));
    await tester.pumpAndSettle();
    expect(find.text("Log a gesture"), findsOneWidget);
    expect(find.text("Save an idea"), findsOneWidget);
    await tester.tap(find.text('Log a gesture'));
    final viewportHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    var footerVisible = false;
    for (var frame = 0; frame < 12 && !footerVisible; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
      final sheet = find.byType(BottomSheet);
      footerVisible =
          find.text('Log an action').evaluate().isNotEmpty &&
          sheet.evaluate().isNotEmpty &&
          tester.getRect(sheet.last).bottom <= viewportHeight;
    }
    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Log an action'), findsOneWidget);
    expect(footerVisible, isTrue);
    expect(find.byType(TogetherNavigationDock).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('cancel-action')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.tap(find.byTooltip("Profile and settings"));
    await tester.pumpAndSettle();
    expect(find.text("Your space."), findsOneWidget);
    await tester.ensureVisible(find.text("Dark"));
    await tester.tap(find.text("Dark"));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text("Your space."))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('profile entries and all appearance choices', (tester) async {
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    for (final label in [
      'Preferences',
      'Gift ideas',
      'Activity library',
      'History',
      'Working hours',
      'Settings & privacy',
      'Appearance',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Light'));
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Your space.'))).brightness,
      Brightness.light,
    );
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
  });

  testWidgets('Profile opens the shared general activity library', (
    tester,
  ) async {
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity library'));
    await tester.pumpAndSettle();

    expect(find.text('Activity library.'), findsOneWidget);
    expect(find.text('Little ways to make her feel loved.'), findsOneWidget);
    expect(
      find.text('This feature is awaiting design and implementation.'),
      findsNothing,
    );
    final addFirst = find.byKey(const ValueKey('activity-add-first'));
    await tester.ensureVisible(addFirst);
    await tester.tap(addFirst);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(TogetherNavigationDock).hitTestable(), findsNothing);
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile opens the Saved Ideas collection', (tester) async {
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gift ideas'));
    await tester.pumpAndSettle();

    expect(find.text('Saved ideas.'), findsOneWidget);
    expect(find.text('A few thoughts to come back to.'), findsOneWidget);
    expect(find.text('No ideas saved yet'), findsOneWidget);
    expect(
      find.text('This feature is awaiting design and implementation.'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'General library definitions are shared with Care and Quick Log',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localTimeZoneIdProvider.overrideWith(
              (_) async => TimeZoneId.parse('Asia/Tehran'),
            ),
          ],
          child: const TogetherApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Activity library'));
      await tester.pumpAndSettle();
      expect(find.byType(TogetherSecondaryPageHeader), findsOneWidget);
      expect(find.text('together.'), findsOneWidget);
      expect(find.byTooltip('Profile and settings'), findsOneWidget);
      final addFirst = find.byKey(const ValueKey('activity-add-first'));
      await tester.ensureVisible(addFirst);
      await tester.tap(addFirst);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('activity-name-field')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('activity-name-field')),
        'Offer a warm drink',
      );
      final categoryDropdown = find.byKey(
        const ValueKey('activity-general-category-dropdown'),
      );
      // The shared dropdown interaction is covered by activity-form tests;
      // this nested-sheet workflow focuses on cross-feature definition reuse.
      tester
          .widget<TogetherDropdownField<ActivityGeneralCategory>>(
            categoryDropdown,
          )
          .onChanged!(ActivityGeneralCategory.romance);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();
      expect(find.text('Offer a warm drink'), findsOneWidget);

      // The library is a full page above the Profile sheet. Back restores the
      // Profile sheet, and dismissing it restores the originating Today route.
      final shellContext = tester.element(
        find.byType(TogetherAppShell, skipOffstage: false),
      );
      Navigator.of(shellContext, rootNavigator: true).pop();
      await tester.pumpAndSettle();
      expect(find.text('Your space.'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Quick actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log a gesture'));
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find.text('Log an action').evaluate().isNotEmpty &&
            find.text('Offer a warm drink').evaluate().isNotEmpty) {
          break;
        }
      }
      expect(find.text('Log an action'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('recorded-action-activity')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Offer a warm drink').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-action')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('Offer a warm drink'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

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
