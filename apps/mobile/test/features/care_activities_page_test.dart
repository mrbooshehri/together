import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_activity_library.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_page.dart';
import 'package:together/features/care/care_activities_page.dart';
import 'package:together/features/care/care_preferences_model.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

import '../support/activity_definition_builder.dart';

Widget libraryApp({
  required CareActivitySession session,
  double scale = 1,
  bool dark = false,
  bool rtl = false,
  ActivityLibraryPresentation presentation = ActivityLibraryPresentation.care,
  List<CarePreference> preferences = const [],
  bool allowCycleContexts = false,
  DateTime Function()? clock,
  VoidCallback? onOpenReminders,
}) => ProviderScope(
  child: MaterialApp(
    theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
    ),
    home: CareActivitiesPage(
      session: session,
      presentation: presentation,
      preferences: preferences,
      allowCycleContexts: allowCycleContexts,
      clock: clock,
      onOpenReminders: onOpenReminders,
    ),
  ),
);

Widget careApp() => ProviderScope(
  child: MaterialApp(
    theme: TogetherTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: CarePage(
      onProfile: () {},
      bottomPadding: 160,
      clock: () => DateTime(2026, 12, 1),
      fixture: const CareFixture(scenario: CareScenario.disabled),
    ),
  ),
);

ActivityDefinition activity(
  String id,
  String name, {
  ActivityCategory category = ActivityCategory.comfort,
  CareContext context = CareContext.anyTime,
  String? notes,
  bool available = true,
  int? duration,
}) => testActivityDefinition(
  id: id,
  name: name,
  category: category,
  context: context,
  estimatedDurationMinutes: duration,
  personalNotes: notes,
  planningAvailable: available,
  createdAt: DateTime(2026, 11, 1),
  lastModifiedAt: DateTime(2026, 11, 1),
);

Future<void> revealLibrary(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  if (find
      .ancestor(
        of: finder,
        matching: find.byKey(
          const ValueKey('activity-category-filters-scroll'),
        ),
      )
      .evaluate()
      .isNotEmpty) {
    await tester.ensureVisible(finder);
  }
  await tester.scrollUntilVisible(
    finder,
    240,
    scrollable: find
        .descendant(
          of: find.byKey(
            const PageStorageKey<String>('care-activities-library'),
          ),
          matching: find.byType(Scrollable),
        )
        .first,
  );
}

Future<void> revealActivityForm(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    180,
    scrollable: find
        .ancestor(of: finder, matching: find.byType(Scrollable))
        .first,
  );
}

Future<void> openActivityForm(WidgetTester tester, {bool empty = true}) async {
  if (empty) {
    await revealLibrary(
      tester,
      find.byKey(const ValueKey('activity-add-first')),
    );
    await tester.tap(find.byKey(const ValueKey('activity-add-first')));
  } else {
    await revealLibrary(tester, find.byKey(const ValueKey('activity-add')));
    await tester.tap(find.byKey(const ValueKey('activity-add')));
  }
  await tester.pumpAndSettle();
}

Future<void> revealCare(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      240,
      scrollable: find
          .descendant(
            of: find.byType(CarePage),
            matching: find.byType(Scrollable),
          )
          .first,
    );

void useMobileViewport(
  WidgetTester tester, {
  Size size = const Size(390, 900),
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets(
    'Care activity details opens shared reminders without changing activity',
    (tester) async {
      useMobileViewport(tester);
      final item = testActivityDefinition(
        id: 'reminder-entry',
        name: 'Prepare a quiet evening',
        category: ActivityCategory.preparation,
        context: CareContext.everydayCare,
        requiresPreparation: true,
        preparationNotes: 'Set out the blankets.',
        createdAt: DateTime(2026, 12, 1),
        lastModifiedAt: DateTime(2026, 12, 1),
      );
      final session = CareActivitySession(activities: [item]);
      var opened = false;
      await tester.pumpWidget(
        libraryApp(session: session, onOpenReminders: () => opened = true),
      );
      await tester.pumpAndSettle();
      await revealLibrary(tester, find.text(item.name));
      await tester.tap(find.text(item.name));
      await tester.pumpAndSettle();

      expect(find.text('Set out the blankets.'), findsWidgets);
      expect(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
      );
      await tester.pumpAndSettle();

      expect(opened, isTrue);
      expect(
        find.byKey(const ValueKey('activity-details-sheet')),
        findsNothing,
      );
      expect(session.activities, [item]);
      expect(tester.takeException(), isNull);
    },
  );

  final activities = [
    activity('comfort', 'Make her favorite tea', notes: 'Her blue mug.'),
    activity(
      'practical',
      'Take care of dinner',
      category: ActivityCategory.practicalHelp,
      context: CareContext.everydayCare,
    ),
    activity(
      'preparation',
      'Prepare her essentials',
      category: ActivityCategory.preparation,
      context: CareContext.periodPreparation,
    ),
    activity(
      'quality',
      'Plan a quiet evening',
      category: ActivityCategory.qualityTime,
      context: CareContext.anyTime,
      available: false,
    ),
    activity(
      'gesture',
      'Ask what would help',
      category: ActivityCategory.personalGestures,
      context: CareContext.duringRecordedPeriod,
    ),
  ];

  testWidgets('Care Overview opens the secondary library and back returns', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(careApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealCare(tester, find.text('Care activities'));
    await tester.drag(
      find.byKey(const PageStorageKey<String>('care')),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Care activities'));
    await tester.tap(find.text('Care activities'));
    await tester.pumpAndSettle();

    expect(find.text('Your care library.'), findsOneWidget);
    expect(find.text('Care activities.'), findsOneWidget);
    expect(find.byType(CareActivitiesPage), findsOneWidget);
    expect(tester.getTopLeft(find.text('together.')).dy, greaterThan(0));
    expect(
      tester.getTopLeft(find.text('Care activities.')).dy,
      greaterThan(tester.getTopLeft(find.text('together.')).dy),
    );
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(CarePage), findsOneWidget);
    expect(find.byKey(const PageStorageKey<String>('care')), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Care.'), findsOneWidget);
    expect(find.byType(CareActivitiesPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('normal mode displays an honest empty library', (tester) async {
    useMobileViewport(tester);
    final session = CareActivitySession();
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text('0').first);
    await revealLibrary(tester, find.text('Nothing saved yet.'));
    expect(find.text('Nothing saved yet.'), findsOneWidget);
    expect(
      find.text('Start with a simple gesture that you know she appreciates.'),
      findsOneWidget,
    );
    expect(find.text('Add your first activity'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('Comfort'), findsOneWidget); // The filter remains visible.
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo fixture displays saved examples and derived totals', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession(
      activities: careActivityDemoFixtures(DateTime(2026, 12, 1)),
    );
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text('5').first);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    for (final name in [
      'Make her favorite tea',
      'Take care of dinner',
      'Prepare her essentials',
      'Ask what would help',
      'Plan a quiet evening',
    ]) {
      await revealLibrary(tester, find.text(name));
      expect(find.text(name), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('category filters use typed categories and counts stay global', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession(activities: activities);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    for (final (category, visibleName) in [
      (ActivityCategory.comfort, 'Make her favorite tea'),
      (ActivityCategory.practicalHelp, 'Take care of dinner'),
      (ActivityCategory.preparation, 'Prepare her essentials'),
      (ActivityCategory.qualityTime, 'Plan a quiet evening'),
      (ActivityCategory.personalGestures, 'Ask what would help'),
    ]) {
      final filter = find.byKey(ValueKey('activity-filter-${category.name}'));
      await revealLibrary(tester, filter);
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await revealLibrary(tester, find.text(visibleName));
      expect(find.text(visibleName), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'General Library filters explicit categories and labels legacy rows',
    (tester) async {
      useMobileViewport(tester);
      final communication = activity('communication', 'Write a thoughtful note')
          .copyWith(
            categoryCode: ActivityCategoryCode.activityCommunication,
            clearCareCategoryCode: true,
          );
      final romance = activity('romance', 'Plan a date').copyWith(
        categoryCode: ActivityCategoryCode.activityRomance,
        clearCareCategoryCode: true,
      );
      final unclassified = ActivityDefinition(
        id: UuidV4.parse(testActivityId('legacy-unclassified')),
        name: 'Legacy activity',
        categoryCode: ActivityCategoryCode.relationshipQualityTime,
        contextCodes: [ActivityContextCode.anyTime],
        createdAt: UtcInstant.fromDateTime(DateTime(2026, 11, 1)),
        modifiedAt: UtcInstant.fromDateTime(DateTime(2026, 11, 1)),
      );
      await tester.pumpWidget(
        libraryApp(
          session: CareActivitySession(
            activities: [communication, romance, unclassified],
          ),
          presentation: ActivityLibraryPresentation.general,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();

      await revealLibrary(tester, find.text('Legacy activity'));
      expect(find.text('Unclassified'), findsOneWidget);
      final filter = find.byKey(
        const ValueKey('general-activity-filter-communication'),
      );
      await revealLibrary(tester, filter);
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await revealLibrary(tester, find.text('Write a thoughtful note'));
      expect(find.text('Write a thoughtful note'), findsOneWidget);
      expect(find.text('Plan a date'), findsNothing);
      expect(find.text('Legacy activity'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Care Library includes non-Care categories with Care contexts', (
    tester,
  ) async {
    useMobileViewport(tester);
    final romance =
        activity(
          'care-context-romance',
          'Plan a comforting evening',
          context: CareContext.duringRecordedPeriod,
        ).copyWith(
          categoryCode: ActivityCategoryCode.activityRomance,
          clearCareCategoryCode: true,
        );
    final generalOnly = activity('general-only', 'Write a love note').copyWith(
      categoryCode: ActivityCategoryCode.activityRomance,
      clearCareCategoryCode: true,
      contextCodes: [ActivityContextCode.anyTime],
    );
    await tester.pumpWidget(
      libraryApp(
        session: CareActivitySession(activities: [romance, generalOnly]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text('Plan a comforting evening'));
    expect(find.text('Plan a comforting evening'), findsOneWidget);
    expect(find.text('Write a love note'), findsNothing);
    expect(find.text('Romance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'category filters scroll horizontally with compact visual pills',
    (tester) async {
      useMobileViewport(tester, size: const Size(320, 900));
      await tester.pumpWidget(
        libraryApp(
          session: CareActivitySession(
            activities: careActivityDemoFixtures(DateTime(2026, 12, 1)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();

      final allFilter = find.byKey(const ValueKey('activity-filter-all'));
      await revealLibrary(tester, allFilter);
      expect(tester.getSize(allFilter).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(allFilter).width, lessThan(120));
      expect(tester.getSize(allFilter).height, greaterThanOrEqualTo(48));
      final allChip = find.byKey(const ValueKey('activity-filter-chip-All'));
      expect(tester.getSize(allChip).height, closeTo(32, 2));
      final viewport = tester.getRect(
        find.byKey(const ValueKey('activity-category-filters-scroll')),
      );
      final allLabel = tester.getRect(find.text('All').first);
      final comfortLabel = tester.getRect(find.text('Comfort').first);
      expect(allLabel.top, closeTo(comfortLabel.top, 0.1));
      final filterScrollable = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(
                const ValueKey('activity-category-filters-scroll'),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      filterScrollable.position.jumpTo(
        filterScrollable.position.maxScrollExtent,
      );
      await tester.pumpAndSettle();
      final finalFilter = find.byKey(
        const ValueKey('activity-filter-personalGestures'),
      );
      expect(
        tester.getRect(finalFilter).left,
        greaterThanOrEqualTo(viewport.left),
      );
      expect(
        tester.getRect(finalFilter).right,
        lessThanOrEqualTo(viewport.right),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('category filters remain reachable in RTL at increased scale', (
    tester,
  ) async {
    useMobileViewport(tester, size: const Size(320, 1000));
    await tester.pumpWidget(
      libraryApp(
        session: CareActivitySession(activities: activities),
        scale: 2,
        rtl: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    final filters = find.byKey(
      const ValueKey('activity-category-filters-scroll'),
    );
    final lastFilter = find.byKey(
      const ValueKey('activity-filter-personalGestures'),
    );
    await revealLibrary(tester, filters);
    await tester.ensureVisible(lastFilter);
    await tester.pumpAndSettle();
    final viewport = tester.getRect(filters);
    final lastRect = tester.getRect(lastFilter);
    expect(lastRect.left, greaterThanOrEqualTo(viewport.left));
    expect(lastRect.right, lessThanOrEqualTo(viewport.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty category can return to all activities', (tester) async {
    useMobileViewport(tester);
    final session = CareActivitySession(activities: [activities.first]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    final filter = find.byKey(const ValueKey('activity-filter-preparation'));
    await revealLibrary(tester, filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();

    await revealLibrary(
      tester,
      find.text('No activities in this category yet.'),
    );
    expect(find.text('No activities in this category yet.'), findsOneWidget);
    expect(find.text('View all activities'), findsOneWidget);
    await tester.tap(find.text('View all activities'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text('Make her favorite tea'));
    expect(find.text('Make her favorite tea'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cards show actual context and available or paused status', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession(activities: activities);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text('Make her favorite tea'));
    expect(find.text('Available'), findsWidgets);
    expect(find.text('Her blue mug.'), findsOneWidget);
    await revealLibrary(tester, find.text('Paused'));
    expect(find.text('Paused'), findsOneWidget);
    await revealLibrary(tester, find.text('Everyday care'));
    expect(find.text('Everyday care'), findsOneWidget);
    await revealLibrary(tester, find.text('Period preparation'));
    expect(find.text('Period preparation'), findsOneWidget);
    await revealLibrary(tester, find.text('During a recorded period'));
    expect(find.text('During a recorded period'), findsOneWidget);
    await revealLibrary(tester, find.text('Make her favorite tea'));
    expect(find.text('Make her favorite tea'), findsOneWidget);
    expect(find.text('Her favorite tea'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('featured activity card title keeps contrast in dark theme', (
    tester,
  ) async {
    useMobileViewport(tester);
    final item = activity('dark-title', 'A thoughtful activity');
    await tester.pumpWidget(
      libraryApp(session: CareActivitySession(activities: [item]), dark: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text(item.name));
    final title = tester.widget<Text>(find.text(item.name));
    expect(title.style?.color, TogetherColors.ink);
    final category = find.byKey(const ValueKey('activity-category-meta'));
    expect(
      tester
          .widget<Text>(
            find.descendant(of: category, matching: find.byType(Text)),
          )
          .style
          ?.color,
      TogetherColors.ink,
    );
    final categoryPill = tester.widget<Container>(
      find.descendant(of: category, matching: find.byType(Container)).first,
    );
    expect(
      (categoryPill.decoration! as BoxDecoration).color,
      TogetherColors.canvas,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('duration is in the lower metadata row and omitted when absent', (
    tester,
  ) async {
    useMobileViewport(tester);
    final timed = activity(
      'duration-card',
      'Prepare a thoughtful evening',
      context: CareContext.duringRecordedPeriod,
      duration: 35,
    );
    final untimed = activity('untimed-card', 'Offer a kind gesture');
    await tester.pumpWidget(
      libraryApp(session: CareActivitySession(activities: [timed, untimed])),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text(timed.name));
    final duration = find.byKey(const ValueKey('activity-duration-meta'));
    expect(duration, findsOneWidget);
    expect(
      find.ancestor(of: duration, matching: find.byType(Wrap)),
      findsOneWidget,
    );
    expect(find.text('35 min'), findsWidgets);
    expect(
      find.byKey(const ValueKey('activity-duration-icon')),
      findsOneWidget,
    );

    await revealLibrary(tester, find.text(untimed.name));
    final untimedCard = find
        .ancestor(
          of: find.text(untimed.name),
          matching: find.byType(TogetherCard),
        )
        .first;
    expect(
      find.descendant(
        of: untimedCard,
        matching: find.byKey(const ValueKey('activity-duration-meta')),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('duration metadata reflows on a narrow dark screen at 2x', (
    tester,
  ) async {
    useMobileViewport(tester, size: const Size(320, 1000));
    final item = activity(
      'long-metadata',
      'Offer a thoughtful practical gesture with a long title',
      context: CareContext.duringRecordedPeriod,
      duration: 125,
    );
    await tester.pumpWidget(
      libraryApp(
        session: CareActivitySession(activities: [item]),
        scale: 2,
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(item.name));
    expect(
      find.byKey(const ValueKey('activity-duration-meta')),
      findsOneWidget,
    );
    expect(find.text('During a recorded period'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a category selection retains the shared session instance', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession(activities: activities);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    final filter = find.byKey(const ValueKey('activity-filter-comfort'));
    await revealLibrary(tester, filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();

    expect(session.totalCount, 5);
    expect(session.planningAvailableCount, 4);
    expect(session.activities.first.name, 'Make her favorite tea');
    expect(tester.takeException(), isNull);
  });

  testWidgets('long names reflow on a narrow dark screen at 2x text scale', (
    tester,
  ) async {
    useMobileViewport(tester, size: const Size(320, 1120));
    final longName = 'A thoughtful activity name that wraps across lines';
    final session = CareActivitySession(
      activities: [activity('long', longName)],
    );
    await tester.pumpWidget(libraryApp(session: session, scale: 2, dark: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text(longName));
    expect(find.text(longName), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('creation form opens with defaults and saves to shared session', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession();
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await openActivityForm(tester);

    expect(find.text('Add a care activity.'), findsOneWidget);
    expect(find.text('Save activity'), findsOneWidget);
    expect(
      tester
          .widget<TogetherDropdownField<ActivityCategory>>(
            find.byKey(const ValueKey('activity-care-category-dropdown')),
          )
          .value,
      ActivityCategory.comfort,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('activity-context-option-anyTime')).first,
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );
    expect(
      tester
          .widget<Switch>(
            find.byKey(const ValueKey('activity-preparation-switch')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<Switch>(
            find.byKey(const ValueKey('activity-availability-switch')),
          )
          .value,
      isTrue,
    );
    expect(session.totalCount, 0);

    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an activity name.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      '  Offer a quiet evening  ',
    );
    await revealActivityForm(
      tester,
      find.byKey(const ValueKey('activity-duration-field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('activity-duration-field')),
      '1.5',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a positive whole number of minutes.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('activity-duration-field')),
      '25',
    );
    await revealActivityForm(
      tester,
      find.byKey(const ValueKey('activity-notes-field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('activity-notes-field')),
      'Bring the board game.',
    );
    final category = find.byKey(
      const ValueKey('activity-care-category-dropdown'),
    );
    await revealActivityForm(tester, category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    expect(find.text('Quality time'), findsAtLeastNWidgets(2));
    await tester.tap(find.text('Quality time').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TogetherDropdownField<ActivityCategory>>(category).value,
      ActivityCategory.qualityTime,
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();

    expect(session.totalCount, 1);
    expect(session.planningAvailableCount, 1);
    expect(session.activities.single.name, 'Offer a quiet evening');
    expect(session.activities.single.estimatedDurationMinutes, 25);
    expect(session.activities.single.personalNotes, 'Bring the board game.');
    expect(session.activities.single.category, ActivityCategory.qualityTime);
    expect(find.text('Add a care activity.'), findsNothing);
    await revealLibrary(tester, find.text('Offer a quiet evening'));
    expect(find.text('Offer a quiet evening'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'activity form uses compact shared category and context controls',
    (tester) async {
      useMobileViewport(tester);
      await tester.pumpWidget(libraryApp(session: CareActivitySession()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await openActivityForm(tester);

      expect(find.text('Relevant situations'), findsOneWidget);
      expect(
        find.text('Choose when this activity is relevant.'),
        findsOneWidget,
      );

      final category = find.byKey(
        const ValueKey('activity-care-category-dropdown'),
      );
      expect(category, findsOneWidget);
      expect(
        tester
            .widget<TogetherDropdownField<ActivityGeneralCategory>>(
              find.byKey(const ValueKey('activity-general-category-dropdown')),
            )
            .value,
        ActivityGeneralCategory.care,
      );
      expect(
        find.byType(TogetherDropdownField<ActivityCategory>),
        findsOneWidget,
      );

      final anyTime = find.byKey(
        const ValueKey('activity-context-option-anyTime'),
      );
      expect(anyTime, findsOneWidget);
      expect(
        tester.getSemantics(anyTime).flagsCollection.isSelected.toString(),
        'Tristate.isTrue',
      );

      await tester.tap(category);
      await tester.pumpAndSettle();
      final qualityTimeOption = find.text('Quality time').last;
      expect(qualityTimeOption, findsOneWidget);
      await tester.tap(qualityTimeOption);
      await tester.pumpAndSettle();
      expect(find.text('Quality time').first, findsOneWidget);

      await tester.tap(anyTime);
      await tester.pumpAndSettle();
      final everyday = find.byKey(
        const ValueKey('activity-context-option-everydayCare'),
      );
      await tester.tap(everyday);
      await tester.pumpAndSettle();
      final periodPreparation = find.byKey(
        const ValueKey('activity-context-option-periodPreparation'),
      );
      await tester.tap(periodPreparation);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(everyday).flagsCollection.isSelected.toString(),
        'Tristate.isTrue',
      );
      expect(
        tester
            .getSemantics(periodPreparation)
            .flagsCollection
            .isSelected
            .toString(),
        'Tristate.isTrue',
      );
      expect(
        tester.getSemantics(anyTime).flagsCollection.isSelected.toString(),
        'Tristate.isFalse',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'General form requires purpose and conditionally shows Care type',
    (tester) async {
      useMobileViewport(tester);
      final session = CareActivitySession();
      await tester.pumpWidget(
        libraryApp(
          session: session,
          presentation: ActivityLibraryPresentation.general,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await openActivityForm(tester);

      final general = find.byKey(
        const ValueKey('activity-general-category-dropdown'),
      );
      final care = find.byKey(
        const ValueKey('activity-care-category-dropdown'),
      );
      expect(
        tester
            .widget<TogetherDropdownField<ActivityGeneralCategory>>(general)
            .value,
        isNull,
      );
      expect(care, findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('activity-name-field')),
        'Prepare a meaningful surprise',
      );
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a general activity category.'), findsOneWidget);

      await tester.tap(general);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      expect(care, findsOneWidget);

      await tester.tap(general);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Romance').last);
      await tester.pumpAndSettle();
      expect(care, findsNothing);

      await tester.tap(general);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      await tester.tap(care);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preparation').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();

      expect(
        session.activities.single.generalCategory,
        ActivityGeneralCategory.care,
      );
      expect(session.activities.single.category, ActivityCategory.preparation);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('general and Care library views react to the same session', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession();
    await tester.pumpWidget(
      libraryApp(
        session: session,
        presentation: ActivityLibraryPresentation.general,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('Activity library.'), findsOneWidget);

    final saved = activity('shared-general', 'Offer a warm drink');
    session.create(saved, now: DateTime(2026, 12, 1));
    await tester.pumpAndSettle();
    expect(find.text('Offer a warm drink'), findsOneWidget);

    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('Care activities.'), findsOneWidget);
    expect(find.text('Offer a warm drink'), findsOneWidget);

    session.update(
      saved.copyWith(name: 'Bring a warm drink'),
      now: DateTime(2026, 12, 2),
    );
    await tester.pumpAndSettle();
    expect(find.text('Offer a warm drink'), findsNothing);
    expect(find.text('Bring a warm drink'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Care eligibility remains context based for General activities', (
    tester,
  ) async {
    useMobileViewport(tester);
    final contextRelevantRomance =
        activity('context-romance', 'Synthetic thoughtful walk').copyWith(
          categoryCode: ActivityCategoryCode.activityRomance,
          clearCareCategoryCode: true,
          contextCodes: [ActivityContextCode.everydayCare],
        );
    final session = CareActivitySession(activities: [contextRelevantRomance]);

    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(find.text('Synthetic thoughtful walk'), findsOneWidget);
    expect(find.text('Romance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'preparation notes are conditional and stored only when enabled',
    (tester) async {
      useMobileViewport(tester);
      final session = CareActivitySession();
      await tester.pumpWidget(libraryApp(session: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await openActivityForm(tester);

      final preparation = find.byKey(
        const ValueKey('activity-preparation-switch'),
      );
      await revealActivityForm(tester, preparation);
      await tester.tap(preparation);
      await tester.pumpAndSettle();
      await revealActivityForm(
        tester,
        find.byKey(const ValueKey('activity-preparation-notes-field')),
      );
      expect(
        find.byKey(const ValueKey('activity-preparation-notes-field')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('activity-name-field')),
        'Prepare her favorite tea',
      );
      await tester.enterText(
        find.byKey(const ValueKey('activity-preparation-notes-field')),
        'Use the blue cup.',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await revealActivityForm(tester, preparation);
      await tester.tap(preparation);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('activity-preparation-notes-field')),
        findsNothing,
      );
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();
      expect(session.activities.single.requiresPreparation, isFalse);
      expect(session.activities.single.preparationNotes, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'editing prepopulates values and preserves identity and creation time',
    (tester) async {
      useMobileViewport(tester);
      final original = testActivityDefinition(
        id: 'existing-id',
        name: 'Make her favorite tea',
        category: ActivityCategory.comfort,
        context: CareContext.everydayCare,
        estimatedDurationMinutes: 12,
        personalNotes: 'Use her blue mug.',
        requiresPreparation: true,
        preparationNotes: 'Check the pantry first.',
        planningAvailable: false,
        createdAt: DateTime(2026, 10, 4),
        lastModifiedAt: DateTime(2026, 11, 3),
      );
      final session = CareActivitySession(activities: [original]);
      await tester.pumpWidget(libraryApp(session: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await revealLibrary(tester, find.text(original.name));
      await tester.tap(find.text(original.name));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('activity-details-sheet')),
        findsOneWidget,
      );
      expect(find.text('Everyday care'), findsWidgets);
      await tester.tap(find.text('Edit activity'));
      await tester.pumpAndSettle();

      expect(find.text('Edit care activity.'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('activity-name-field')),
            )
            .controller!
            .text,
        original.name,
      );
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('activity-duration-field')),
            )
            .controller!
            .text,
        '12',
      );
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('activity-notes-field')),
            )
            .controller!
            .text,
        'Use her blue mug.',
      );
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('activity-preparation-notes-field')),
            )
            .controller!
            .text,
        'Check the pantry first.',
      );
      expect(
        tester
            .widget<TogetherDropdownField<ActivityCategory>>(
              find.byKey(const ValueKey('activity-care-category-dropdown')),
            )
            .value,
        ActivityCategory.comfort,
      );
      expect(
        tester
            .getSemantics(
              find.byKey(
                const ValueKey('activity-context-option-everydayCare'),
              ),
            )
            .flagsCollection
            .isSelected
            .toString(),
        'Tristate.isTrue',
      );
      expect(
        tester
            .widget<Switch>(
              find.byKey(const ValueKey('activity-preparation-switch')),
            )
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<Switch>(
              find.byKey(const ValueKey('activity-availability-switch')),
            )
            .value,
        isFalse,
      );
      await tester.enterText(
        find.byKey(const ValueKey('activity-name-field')),
        'Make her favorite tea together',
      );
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();

      expect(session.totalCount, 1);
      expect(session.activities.single.id, original.id);
      expect(session.activities.single.createdAt, original.createdAt);
      expect(session.activities.single.modifiedAt, isNot(original.modifiedAt));
      expect(session.activities.single.personalNotes, original.personalNotes);
      expect(
        session.activities.single.preparationNotes,
        original.preparationNotes,
      );
      await revealLibrary(tester, find.text('Make her favorite tea together'));
      expect(find.text('Make her favorite tea together'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('editing preserves multiple applicable contexts', (tester) async {
    useMobileViewport(tester);
    final original = testActivityDefinition(
      id: 'multi-context',
      name: 'Offer a flexible check-in',
      contexts: [CareContext.everydayCare, CareContext.periodPreparation],
      createdAt: DateTime(2026, 10, 4),
      lastModifiedAt: DateTime(2026, 11, 3),
    );
    final session = CareActivitySession(activities: [original]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(original.name));
    await tester.tap(find.text(original.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit activity'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Offer a flexible check-in together',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();

    expect(session.activities.single.contextCodes, original.contextCodes);
    expect(tester.takeException(), isNull);
  });

  testWidgets('creation supports multiple contexts and any-time exclusivity', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession();
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await openActivityForm(tester);

    final anyTimePill = find.byKey(
      const ValueKey('activity-context-option-anyTime'),
    );
    final everydayPill = find.byKey(
      const ValueKey('activity-context-option-everydayCare'),
    );
    expect(
      (tester.getTopLeft(anyTimePill).dy - tester.getTopLeft(everydayPill).dy)
          .abs(),
      lessThan(12),
      reason: 'Compact context choices should share a row when they fit.',
    );
    expect(tester.getSize(anyTimePill).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(everydayPill).height, greaterThanOrEqualTo(48));

    await tester.tap(
      find.byKey(const ValueKey('activity-context-option-everydayCare')),
    );
    await tester.pump();
    await revealActivityForm(
      tester,
      find.byKey(const ValueKey('activity-context-option-periodPreparation')),
    );
    await tester.tap(
      find.byKey(const ValueKey('activity-context-option-periodPreparation')),
    );
    await tester.pump();
    expect(
      tester
          .getSemantics(
            find
                .byKey(const ValueKey('activity-context-option-everydayCare'))
                .first,
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );
    expect(
      tester
          .getSemantics(
            find
                .byKey(
                  const ValueKey('activity-context-option-periodPreparation'),
                )
                .first,
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );

    await revealActivityForm(
      tester,
      find.byKey(const ValueKey('activity-context-option-anyTime')),
    );
    await tester.tap(
      find.byKey(const ValueKey('activity-context-option-anyTime')),
    );
    await tester.pump();
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('activity-context-option-anyTime')).first,
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );
    expect(
      tester
          .getSemantics(
            find
                .byKey(const ValueKey('activity-context-option-everydayCare'))
                .first,
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isFalse',
    );

    await revealActivityForm(
      tester,
      find.byKey(const ValueKey('activity-context-option-everydayCare')),
    );
    await tester.tap(
      find.byKey(const ValueKey('activity-context-option-everydayCare')),
    );
    await revealActivityForm(
      tester,
      find.byKey(const ValueKey('activity-context-option-periodPreparation')),
    );
    await tester.tap(
      find.byKey(const ValueKey('activity-context-option-periodPreparation')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Prepare a quiet evening',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();

    expect(session.activities.single.contextCodes, {
      ActivityContextCode.everydayCare,
      ActivityContextCode.periodPreparation,
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('details show saved metadata and omit unavailable fields', (
    tester,
  ) async {
    useMobileViewport(tester);
    final complete = testActivityDefinition(
      id: 'details-full',
      name: 'Prepare a quiet evening',
      category: ActivityCategory.qualityTime,
      context: CareContext.everydayCare,
      estimatedDurationMinutes: 35,
      personalNotes: 'Ask which film she wants.',
      requiresPreparation: true,
      preparationNotes: 'Set out the blankets.',
      createdAt: DateTime(2026, 11, 1),
      lastModifiedAt: DateTime(2026, 11, 2),
    );
    final minimal = activity('details-minimal', 'Offer a kind gesture');
    final session = CareActivitySession(activities: [complete, minimal]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text(complete.name));
    await tester.tap(find.text(complete.name));
    await tester.pumpAndSettle();
    expect(find.text('Everyday care'), findsWidgets);
    expect(find.text('35 min'), findsNWidgets(2));
    expect(find.text('Requires preparation'), findsOneWidget);
    expect(find.text('Ask which film she wants.'), findsNWidgets(2));
    expect(find.text('Set out the blankets.'), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('activity-details-close')));
    await tester.pumpAndSettle();

    await revealLibrary(tester, find.text(minimal.name));
    await tester.tap(find.text(minimal.name));
    await tester.pumpAndSettle();
    expect(find.text('Any time'), findsWidgets);
    expect(find.text('Estimated duration'), findsNothing);
    expect(find.text('Personal notes'), findsNothing);
    expect(find.text('Preparation notes'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details distinguish General category from Care subtype', (
    tester,
  ) async {
    useMobileViewport(tester);
    final item = activity('classified-detail', 'Offer a warm drink');
    final session = CareActivitySession(activities: [item]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(item.name));
    await tester.tap(find.text(item.name));
    await tester.pumpAndSettle();

    expect(find.text('General category'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);
    expect(find.text('Care category (optional)'), findsOneWidget);
    expect(find.text('Comfort'), findsWidgets);
    expect(find.byKey(const ValueKey('activity-detail-edit')), findsOneWidget);
    expect(find.byKey(const ValueKey('activity-detail-pause')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('activity-detail-duplicate')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('activity-detail-delete')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('activity details show explicit matching preference notes', (
    tester,
  ) async {
    useMobileViewport(tester);
    final item = activity(
      'preference-context',
      'Offer a calm evening',
      context: CareContext.everydayCare,
    );
    final preference = CarePreference(
      id: 'preference-context-note',
      title: 'Quiet evenings feel good',
      category: PreferenceCategory.comfort,
      type: PreferenceType.like,
      context: PreferenceContext.everyday,
      duration: PreferenceDuration.untilChanged,
      createdAt: DateTime(2026, 11, 1),
      updatedAt: DateTime(2026, 11, 1),
      notes: 'Let her choose the music.',
    );
    final session = CareActivitySession(activities: [item]);
    await tester.pumpWidget(
      libraryApp(
        session: session,
        preferences: [preference],
        clock: () => DateTime(2026, 12, 1),
      ),
    );
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(item.name));
    await tester.tap(find.text(item.name));
    await tester.pumpAndSettle();
    expect(
      find.text('Your recorded preferences for this context'),
      findsOneWidget,
    );
    expect(find.text('like: Quiet evenings feel good'), findsOneWidget);
    expect(find.text('Let her choose the music.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pause and resume update details and available summary', (
    tester,
  ) async {
    useMobileViewport(tester);
    final item = activity('pause-resume', 'Make her favorite tea');
    final session = CareActivitySession(activities: [item]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(item.name));
    await tester.tap(find.text(item.name));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('activity-detail-pause')));
    await tester.pumpAndSettle();
    expect(session.activities.single.planningAvailable, isFalse);
    expect(session.planningAvailableCount, 0);
    expect(find.text('Paused'), findsNWidgets(2));
    expect(find.text('Resume activity'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('activity-detail-resume')));
    await tester.pumpAndSettle();
    expect(session.activities.single.planningAvailable, isTrue);
    expect(session.planningAvailableCount, 1);
    expect(find.text('Available for planning'), findsNWidgets(2));
    expect(find.text('Pause activity'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('duplicate is an independent draft until saved', (tester) async {
    useMobileViewport(tester);
    final original = testActivityDefinition(
      id: 'duplicate-source',
      name: 'Make her favorite tea',
      category: ActivityCategory.comfort,
      contexts: [CareContext.everydayCare, CareContext.periodPreparation],
      estimatedDurationMinutes: 14,
      personalNotes: 'Use the blue cup.',
      requiresPreparation: true,
      preparationNotes: 'Check the pantry.',
      planningAvailable: false,
      createdAt: DateTime(2026, 10, 4),
      lastModifiedAt: DateTime(2026, 11, 3),
    );
    final session = CareActivitySession(activities: [original]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(original.name));
    await tester.tap(find.text(original.name));
    await tester.pumpAndSettle();
    final duplicate = find.byKey(const ValueKey('activity-detail-duplicate'));
    await tester.ensureVisible(duplicate);
    await tester.tap(duplicate);
    await tester.pumpAndSettle();

    expect(find.text('Add a care activity.'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('activity-name-field')),
          )
          .controller!
          .text,
      original.name,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('activity-duration-field')),
          )
          .controller!
          .text,
      '14',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('activity-notes-field')),
          )
          .controller!
          .text,
      original.personalNotes,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('activity-preparation-notes-field')),
          )
          .controller!
          .text,
      original.preparationNotes,
    );
    expect(
      tester
          .widget<TogetherDropdownField<ActivityCategory>>(
            find.byKey(const ValueKey('activity-care-category-dropdown')),
          )
          .value,
      original.category,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('activity-context-option-everydayCare')),
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );
    expect(
      tester
          .getSemantics(
            find.byKey(
              const ValueKey('activity-context-option-periodPreparation'),
            ),
          )
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );
    expect(
      tester
          .widget<Switch>(
            find.byKey(const ValueKey('activity-preparation-switch')),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<Switch>(
            find.byKey(const ValueKey('activity-availability-switch')),
          )
          .value,
      isFalse,
    );
    expect(session.totalCount, 1);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(session.totalCount, 1);
    expect(session.activities.single.id, original.id);

    await revealLibrary(tester, find.text(original.name));
    await tester.tap(find.text(original.name));
    await tester.pumpAndSettle();
    await tester.ensureVisible(duplicate);
    await tester.tap(duplicate);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Share her favorite tea',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();

    expect(session.totalCount, 2);
    expect(session.activities.first.name, original.name);
    expect(session.activities.first.planningAvailable, isFalse);
    expect(session.activities.last.name, 'Share her favorite tea');
    expect(session.activities.last.id, isNot(original.id));
    expect(session.activities.last.createdAt, isNot(original.createdAt));
    expect(session.activities.last.estimatedDurationMinutes, 14);
    expect(session.activities.last.personalNotes, original.personalNotes);
    expect(session.activities.last.contextCodes, original.contextCodes);
    expect(session.activities.last.requiresPreparation, isTrue);
    expect(session.activities.last.preparationNotes, original.preparationNotes);
    expect(session.activities.last.planningAvailable, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'delete cancellation preserves activity and confirmation removes it',
    (tester) async {
      useMobileViewport(tester);
      final item = activity('delete-one', 'Make her favorite tea');
      final other = activity(
        'delete-other',
        'Take care of dinner',
        category: ActivityCategory.practicalHelp,
      );
      final session = CareActivitySession(activities: [item, other]);
      await tester.pumpWidget(libraryApp(session: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await revealLibrary(tester, find.text(item.name));
      await tester.tap(find.text(item.name));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('activity-detail-delete')));
      await tester.pumpAndSettle();
      expect(find.text('Delete this activity?'), findsOneWidget);
      expect(find.text('Make her favorite tea'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(session.totalCount, 2);
      expect(session.activities.any((value) => value.id == item.id), isTrue);

      await revealLibrary(tester, find.text(item.name));
      await tester.tap(find.text(item.name));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('activity-detail-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('activity-delete-confirm')));
      await tester.pumpAndSettle();

      expect(session.totalCount, 1);
      expect(session.planningAvailableCount, 1);
      expect(session.activities.single.id, other.id);
      expect(find.text('Make her favorite tea'), findsNothing);
      expect(find.text('Take care of dinner'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('deleting the last activity shows library empty state', (
    tester,
  ) async {
    useMobileViewport(tester);
    final item = activity('last-comfort', 'Make her favorite tea');
    final session = CareActivitySession(activities: [item]);
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    final filter = find.byKey(const ValueKey('activity-filter-comfort'));
    await revealLibrary(tester, filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(item.name));
    await tester.tap(find.text(item.name));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-detail-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-delete-confirm')));
    await tester.pumpAndSettle();

    expect(session.totalCount, 0);
    expect(find.text('Nothing saved yet.'), findsOneWidget);
    expect(find.text('Add your first activity'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details reflow on a narrow dark screen at increased scale', (
    tester,
  ) async {
    useMobileViewport(tester, size: const Size(320, 900));
    final longTitle = 'A thoughtful activity title that wraps naturally';
    final session = CareActivitySession(
      activities: [
        activity('long-details', longTitle, notes: 'A longer note.'),
      ],
    );
    await tester.pumpWidget(libraryApp(session: session, scale: 2, dark: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text(longTitle));
    await tester.tap(find.text(longTitle));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('activity-details-sheet')),
      findsOneWidget,
    );
    expect(find.text(longTitle), findsWidgets);
    expect(find.text('Delete activity'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'adding from a category preselects it and reveals a changed category',
    (tester) async {
      useMobileViewport(tester);
      final session = CareActivitySession();
      await tester.pumpWidget(libraryApp(session: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      final comfort = find.byKey(const ValueKey('activity-filter-comfort'));
      await revealLibrary(tester, comfort);
      await tester.tap(comfort);
      await tester.pumpAndSettle();
      await openActivityForm(tester, empty: false);

      expect(
        tester
            .widget<TogetherDropdownField<ActivityCategory>>(
              find.byKey(const ValueKey('activity-care-category-dropdown')),
            )
            .value,
        ActivityCategory.comfort,
      );
      await tester.enterText(
        find.byKey(const ValueKey('activity-name-field')),
        'Ask what would help',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      final category = find.byKey(
        const ValueKey('activity-care-category-dropdown'),
      );
      await revealActivityForm(tester, category);
      await tester.ensureVisible(category);
      await tester.tap(category);
      await tester.pumpAndSettle();
      expect(find.text('Practical help'), findsAtLeastNWidgets(2));
      await tester.tap(find.text('Practical help').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();

      expect(
        session.activities.single.category,
        ActivityCategory.practicalHelp,
      );
      expect(find.text('Ask what would help'), findsOneWidget);
      expect(
        tester
            .getSemantics(
              find.byKey(const ValueKey('activity-filter-practicalHelp')),
            )
            .flagsCollection
            .isSelected
            .toString(),
        'Tristate.isTrue',
      );
      final filterViewport = tester.getRect(
        find.byKey(const ValueKey('activity-category-filters-scroll')),
      );
      final selectedFilter = tester.getRect(
        find.byKey(const ValueKey('activity-filter-practicalHelp')),
      );
      expect(selectedFilter.left, greaterThanOrEqualTo(filterViewport.left));
      expect(selectedFilter.right, lessThanOrEqualTo(filterViewport.right));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancel and system back protect unsaved edits', (tester) async {
    useMobileViewport(tester);
    final session = CareActivitySession();
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await openActivityForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'A thoughtful activity',
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Add a care activity.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Add a care activity.'), findsNothing);
    expect(session.totalCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('outside taps cannot dismiss an unsaved activity', (
    tester,
  ) async {
    useMobileViewport(tester);
    final session = CareActivitySession();
    await tester.pumpWidget(libraryApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await openActivityForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'A thoughtful activity',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Add a care activity.'), findsOneWidget);
    expect(session.totalCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'form footer stays fixed above keyboard and adapts to narrow dark scale',
    (tester) async {
      useMobileViewport(tester, size: const Size(320, 900));
      await tester.pumpWidget(
        libraryApp(session: CareActivitySession(), scale: 2, dark: true),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await openActivityForm(tester);
      final footer = find.byKey(const ValueKey('activity-form-footer'));
      final body = find.byKey(const ValueKey('care-activity-form-scroll'));
      final before = tester.getRect(footer);
      await tester.drag(body, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(tester.getRect(footer), before);
      addTearDown(tester.view.resetViewInsets);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getRect(footer).bottom, lessThanOrEqualTo(600));
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Save activity'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('activity session survives navigation away and back', (
    tester,
  ) async {
    useMobileViewport(tester, size: const Size(390, 1200));
    await tester.pumpWidget(careApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealCare(tester, find.text('Care activities'));
    await tester.tap(find.text('Care activities'));
    await tester.pumpAndSettle();
    await openActivityForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Offer a kind gesture',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    final back = find.byTooltip('Back');
    await revealLibrary(tester, back);
    await tester.tap(back);
    await tester.pumpAndSettle();
    await revealCare(tester, find.text('Care activities'));
    await tester.tap(find.text('Care activities'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text('Offer a kind gesture'));
    expect(find.text('Offer a kind gesture'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved library survives permanent shell destination switches', (
    tester,
  ) async {
    useMobileViewport(tester, size: const Size(390, 2000));
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: const TestAuthenticationPlatform(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onSelect(AppDestination.care);
    await tester.pumpAndSettle();

    await revealCare(tester, find.text('Build your care library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build your care library'));
    await tester.pumpAndSettle();
    await openActivityForm(tester);
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'A gesture kept across tabs',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onSelect(AppDestination.today);
    await tester.pumpAndSettle();
    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onSelect(AppDestination.care);
    await tester.pumpAndSettle();
    await revealCare(tester, find.text('View care activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View care activities'));
    await tester.pumpAndSettle();
    await revealLibrary(tester, find.text('A gesture kept across tabs'));

    expect(find.text('A gesture kept across tabs'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
