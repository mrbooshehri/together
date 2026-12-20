import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/features/care/care_activities_page.dart';
import 'package:together/features/care/care_activity_library.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

import '../support/activity_definition_builder.dart';

Widget careApp({
  CareFixture? fixture,
  CareActivitySession? activitySession,
  double scale = 1,
  bool dark = false,
  VoidCallback? onOpenReminders,
}) => ProviderScope(
  child: MaterialApp(
    theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: CarePage(
      onProfile: () {},
      bottomPadding: 180,
      clock: () => DateTime(2026, 11, 30),
      fixture: fixture,
      activitySession: activitySession,
      onOpenReminders: onOpenReminders,
    ),
  ),
);

ActivityDefinition overviewActivity(
  String id,
  String name, {
  bool available = true,
  String? notes,
}) => testActivityDefinition(
  id: id,
  name: name,
  category: ActivityCategory.comfort,
  context: CareContext.anyTime,
  personalNotes: notes,
  planningAvailable: available,
  createdAt: DateTime(2026, 11, 1),
  lastModifiedAt: DateTime(2026, 11, 1),
);

Future<void> revealCareOverview(WidgetTester tester, Finder finder) async {
  final outerScrollable = find
      .descendant(of: find.byType(CarePage), matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(finder, 250, scrollable: outerScrollable);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Care reminders open the canonical reminders destination', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(careApp(onOpenReminders: () => opened++));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    final entry = find.byKey(const ValueKey('care-reminders-entry'));
    await revealCareOverview(tester, entry);

    expect(entry, findsOneWidget);
    await tester.tap(entry);
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  for (final scenario in [CareScenario.everyday, CareScenario.disabled]) {
    testWidgets(
      'generic $scenario ideas have no completion or logging controls',
      (tester) async {
        tester.view.physicalSize = const Size(390, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final session = CareActivitySession();
        await tester.pumpWidget(
          careApp(
            fixture: CareFixture.example(scenario, DateTime(2026, 11, 30)),
            activitySession: session,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unlock Together'));
        await tester.pumpAndSettle();
        expect(find.text('Little ways to care.'), findsOneWidget);
        expect(
          find.text('Simple ideas for everyday thoughtfulness.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'General suggestions, not personalized recommendations or scheduled activities.',
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('care-completion-progress')),
          findsNothing,
        );
        expect(find.text('0 of 3'), findsNothing);
        expect(find.byIcon(Icons.lightbulb_outline), findsNWidgets(3));
        for (final title in [
          'Check in together',
          'Make a little time',
          'Offer a helping hand',
        ]) {
          expect(find.text(title), findsOneWidget);
          expect(find.byTooltip('Complete $title'), findsNothing);
        }
        expect(session.totalCount, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('generic Care ideas adapt to narrow dark 2x layouts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      careApp(
        fixture: CareFixture.example(
          CareScenario.disabled,
          DateTime(2026, 11, 30),
        ),
        scale: 2,
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(find.text('Little ways to care.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  final now = DateTime(2026, 11, 30);
  for (final (scenario, headline) in [
    (CareScenario.upcoming, 'In about 5 days.'),
    (CareScenario.ongoing, 'Here for her.'),
    (CareScenario.everyday, 'Everyday care.'),
    (CareScenario.disabled, 'Care, your way.'),
  ]) {
    testWidgets('renders $scenario without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        careApp(fixture: CareFixture.example(scenario, now)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      expect(find.text(headline), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('normal mode is honest and contains no fictional cycle data', (
    tester,
  ) async {
    if (const bool.fromEnvironment('SHOW_CARE_DEMO')) return;
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(careApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(find.text('Care, your way.'), findsOneWidget);
    expect(find.textContaining('Estimated next period'), findsNothing);
    expect(find.textContaining('Last recorded'), findsNothing);
    expect(find.text('Little ways to care.'), findsOneWidget);
    expect(
      find.text('Simple ideas for everyday thoughtfulness.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'General suggestions, not personalized recommendations or scheduled activities.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('care-completion-progress')),
      findsNothing,
    );
    expect(find.text('0 of 3'), findsNothing);
    expect(find.byTooltip(RegExp(r'^(Complete|Undo) ')), findsNothing);
    expect(find.textContaining('Estimated next period'), findsNothing);
    expect(find.textContaining('Last recorded'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty activity summary omits zero metrics', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = CareActivitySession();
    await tester.pumpWidget(careApp(activitySession: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    final summary = find.byKey(const ValueKey('care-activities-summary'));
    await revealCareOverview(tester, summary);
    expect(find.text('Care activities'), findsOneWidget);
    expect(
      find.text('Your collection of thoughtful gestures.'),
      findsOneWidget,
    );
    expect(find.text('Start with a little thing.'), findsOneWidget);
    expect(
      find.text('Save simple gestures that you know she appreciates.'),
      findsOneWidget,
    );
    expect(find.text('Build your care library'), findsOneWidget);
    expect(
      find.descendant(of: summary, matching: find.text('Saved activities')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: summary,
        matching: find.text('Available for planning'),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('populated activity summary derives counts without details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = CareActivitySession(
      activities: [
        overviewActivity(
          'overview-one',
          'Private activity name',
          notes: 'Private note',
        ),
        overviewActivity(
          'overview-two',
          'Another private activity',
          available: false,
        ),
      ],
    );
    await tester.pumpWidget(careApp(activitySession: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    final summary = find.byKey(const ValueKey('care-activities-summary'));
    await revealCareOverview(tester, summary);
    expect(find.text('Care in action.'), findsOneWidget);
    expect(
      find.text('Keep thoughtful gestures ready for the right moment.'),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summary, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summary, matching: find.text('1')),
      findsOneWidget,
    );
    expect(find.text('Private activity name'), findsNothing);
    expect(find.text('Private note'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all-paused activity summary shows actual zero availability', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = CareActivitySession(
      activities: [
        overviewActivity('paused-one', 'Private gesture', available: false),
      ],
    );
    await tester.pumpWidget(careApp(activitySession: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    final summary = find.byKey(const ValueKey('care-activities-summary'));
    await revealCareOverview(tester, summary);
    expect(find.text('Care at your own pace.'), findsOneWidget);
    expect(
      find.text(
        'Your saved activities are paused. Resume them whenever you want.',
      ),
      findsOneWidget,
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'summary navigation reuses session and reflects activity changes',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = CareActivitySession(
        activities: [
          overviewActivity('shared-activity', 'Make her favorite tea'),
        ],
      );
      await tester.pumpWidget(careApp(activitySession: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await revealCareOverview(tester, find.text('View care activities'));
      await tester.tap(find.text('View care activities'));
      await tester.pumpAndSettle();
      expect(find.byType(CareActivitiesPage), findsOneWidget);
      expect(
        tester
            .widget<CareActivitiesPage>(find.byType(CareActivitiesPage))
            .session,
        same(session),
      );

      await tester.scrollUntilVisible(
        find.text('Make her favorite tea'),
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
      await tester.tap(find.text('Make her favorite tea'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('activity-detail-pause')));
      await tester.pumpAndSettle();
      expect(session.planningAvailableCount, 0);
      await tester.tap(find.byKey(const ValueKey('activity-details-close')));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Care at your own pace.'), findsOneWidget);
      expect(
        find.text(
          'Your saved activities are paused. Resume them whenever you want.',
        ),
        findsOneWidget,
      );
      expect(find.text('0'), findsOneWidget);

      await revealCareOverview(tester, find.text('View care activities'));
      await tester.tap(find.text('View care activities'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Make her favorite tea'));
      await tester.tap(find.text('Make her favorite tea'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('activity-detail-resume')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('activity-details-close')));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Care in action.'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('editing duplication and deletion synchronize overview counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final original = overviewActivity(
      'overview-lifecycle',
      'Make her favorite tea',
    );
    final session = CareActivitySession(activities: [original]);
    await tester.pumpWidget(careApp(activitySession: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    Future<void> openLibrary() async {
      await revealCareOverview(tester, find.text('View care activities'));
      await tester.tap(find.text('View care activities'));
      await tester.pumpAndSettle();
    }

    await openLibrary();
    await tester.ensureVisible(find.text(original.name));
    await tester.tap(find.text(original.name));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-detail-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Make her favorite tea together',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(session.activities.single.id, original.id);
    expect(session.activities.single.createdAt, original.createdAt);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Care in action.'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));

    await openLibrary();
    await tester.ensureVisible(find.text('Make her favorite tea together'));
    await tester.tap(find.text('Make her favorite tea together'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-detail-duplicate')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Share her favorite tea',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(session.totalCount, 2);
    final duplicate = session.activities.last;
    expect(duplicate.id, isNot(original.id));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Care in action.'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2));

    await openLibrary();
    await tester.ensureVisible(find.text('Share her favorite tea'));
    await tester.tap(find.text('Share her favorite tea'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-detail-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity-delete-confirm')));
    await tester.pumpAndSettle();
    expect(session.totalCount, 1);
    expect(session.activities.single.id, original.id);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Care in action.'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('creating from the summary updates it after returning', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = CareActivitySession();
    await tester.pumpWidget(careApp(activitySession: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await revealCareOverview(tester, find.text('Build your care library'));
    await tester.tap(find.text('Build your care library'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('activity-add-first')),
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
    await tester.tap(find.byKey(const ValueKey('activity-add-first')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('activity-name-field')),
      'Offer a kind gesture',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(session.totalCount, 1);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Care in action.'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('Saved activities'), findsOneWidget);
    expect(find.text('Available for planning'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'three Care sections fill the available width with equal accessible targets',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        careApp(fixture: const CareFixture(scenario: CareScenario.disabled)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      final horizontal = find.byKey(
        const ValueKey('together-segmented-horizontal'),
      );
      final vertical = find.byKey(
        const ValueKey('together-segmented-vertical'),
      );
      expect(
        horizontal.evaluate().isNotEmpty ^ vertical.evaluate().isNotEmpty,
        isTrue,
      );
      expect(
        tester
            .widget<TogetherSegmentedControl<CareDestination>>(
              find.byType(TogetherSegmentedControl<CareDestination>),
            )
            .animateSelection,
        isTrue,
      );
      final controls = [
        find.byKey(const ValueKey('care-segment-overview')),
        find.byKey(const ValueKey('care-segment-kit')),
        find.byKey(const ValueKey('care-segment-activities')),
      ];
      final rectangles = controls.map(tester.getRect).toList();
      for (var index = 0; index < rectangles.length; index++) {
        final rectangle = rectangles[index];
        expect(rectangle.height, greaterThanOrEqualTo(48));
        if (horizontal.evaluate().isNotEmpty) {
          expect(rectangle.width, closeTo(342 / 3, 0.1));
        } else {
          expect(rectangle.left, 26);
          expect(rectangle.right, 364);
        }
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('cycle progress aligns Today and labels Day 1 and estimates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final scenario in [CareScenario.upcoming, CareScenario.ongoing]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        careApp(fixture: CareFixture.example(scenario, now)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      final today = tester.getCenter(
        find.byKey(const ValueKey('care-cycle-progress-today')),
      );
      final currentDayIndex = List.generate(30, (index) => index).firstWhere(
        (index) =>
            (tester
                        .widget<Container>(
                          find.byKey(ValueKey('care-cycle-segment-$index')),
                        )
                        .decoration!
                    as BoxDecoration)
                .color ==
            TogetherColors.ink,
      );
      final currentDay = tester.getCenter(
        find.byKey(ValueKey('care-cycle-segment-$currentDayIndex')),
      );
      if (scenario == CareScenario.upcoming) {
        expect(currentDayIndex, greaterThanOrEqualTo(20));
      } else {
        expect(currentDayIndex, lessThanOrEqualTo(5));
      }
      expect(today.dx, closeTo(currentDay.dx, 1));
      expect(find.text('Day 1'), findsOneWidget);
      expect(find.text('Estimated cycle'), findsOneWidget);
      final todayRect = tester.getRect(
        find.byKey(const ValueKey('care-cycle-progress-today')),
      );
      final startRect = tester.getRect(
        find.byKey(const ValueKey('care-cycle-progress-day1')),
      );
      final totalRect = tester.getRect(
        find.byKey(const ValueKey('care-cycle-progress-estimated')),
      );
      expect(todayRect.overlaps(startRect), isFalse);
      expect(todayRect.overlaps(totalRect), isFalse);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
    'unconfigured care offers honest setup and optional cycle information',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        careApp(fixture: const CareFixture(scenario: CareScenario.disabled)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.text('No supplies tracked yet.'), findsOneWidget);
      expect(
        find.text('Add her essentials and keep track of supplies.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.byIcon(Icons.volunteer_activism_outlined), findsOneWidget);
      await tester.tap(find.text('Explore cycle tracking'));
      await tester.pumpAndSettle();
      expect(find.text('Cycle settings.'), findsOneWidget);
      expect(find.text('Tracking disabled'), findsOneWidget);
      expect(find.text('Preparation.'), findsNothing);
      expect(find.text('Estimates.'), findsNothing);
      expect(find.textContaining('days'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('privacy hides and restores all cycle data', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      careApp(fixture: CareFixture.example(CareScenario.upcoming, now)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(find.text('In about 5 days.'), findsOneWidget);
    expect(find.text('Estimated next period · December 5'), findsOneWidget);
    expect(find.textContaining('Last recorded'), findsOneWidget);
    expect(find.byKey(const ValueKey('care-cycle-segment-29')), findsOneWidget);
    expect(find.byKey(const ValueKey('care-cycle-segment-30')), findsNothing);
    await tester.tap(find.byTooltip('Hide cycle information'));
    await tester.pumpAndSettle();
    expect(find.text('Cycle information hidden'), findsOneWidget);
    expect(find.text('Little ways to care.'), findsOneWidget);
    expect(find.text('Prepare with care.'), findsNothing);
    expect(find.text('Check care supplies'), findsNothing);
    expect(
      find.byKey(const ValueKey('care-completion-progress')),
      findsNothing,
    );
    expect(find.textContaining('5 days'), findsNothing);
    expect(find.textContaining('December 5'), findsNothing);
    expect(find.textContaining('Last recorded'), findsNothing);
    expect(find.bySemanticsLabel('30 day example cycle'), findsNothing);
    await tester.tap(find.byTooltip('Show cycle information'));
    await tester.pumpAndSettle();
    expect(find.text('Estimated next period · December 5'), findsOneWidget);
    if (const bool.fromEnvironment('SHOW_CARE_DEMO')) {
      expect(find.text('Prepare with care.'), findsOneWidget);
      expect(find.byTooltip('Complete Check care supplies'), findsOneWidget);
    } else {
      expect(find.text('Little ways to care.'), findsOneWidget);
      expect(find.byTooltip('Complete Check care supplies'), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('cycle segments and full-width details respect privacy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      careApp(fixture: CareFixture.example(CareScenario.upcoming, now)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    Color segment(int n) =>
        (tester
                    .widget<Container>(
                      find.byKey(ValueKey('care-cycle-segment-$n')),
                    )
                    .decoration!
                as BoxDecoration)
            .color!;
    expect(segment(0), const Color(0xff83ad8b));
    expect(segment(25), TogetherColors.ink);
    expect(segment(29), isNot(segment(0)));
    expect(find.text('Estimated cycle'), findsOneWidget);
    await tester.tap(find.text('Cycle details'));
    await tester.pumpAndSettle();
    expect(find.text('Cycle details.'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('3 completed periods'), findsOneWidget);
    await tester.tap(find.text('Overview').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hide cycle information').first);
    await tester.pumpAndSettle();
    expect(find.text('Cycle information hidden'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Cycle information hidden'), findsOneWidget);
    expect(find.byKey(const ValueKey('care-cycle-segment-25')), findsNothing);
    expect(find.text('Estimated cycle'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('completion and internal destination navigation', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      careApp(fixture: CareFixture.example(CareScenario.upcoming, now)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    if (const bool.fromEnvironment('SHOW_CARE_DEMO')) {
      expect(find.text('0 of 3'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byKey(const ValueKey('care-completion-progress')),
            )
            .value,
        0,
      );
      await tester.tap(find.byTooltip('Complete Check care supplies'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byKey(const ValueKey('care-completion-progress')),
            )
            .value,
        closeTo(1 / 3, 0.001),
      );
      await tester.tap(find.byTooltip('Undo Check care supplies'));
      await tester.pumpAndSettle();
      expect(find.text('0 of 3'), findsOneWidget);
    } else {
      expect(find.text('Little ways to care.'), findsOneWidget);
      expect(find.text('0 of 3'), findsNothing);
      expect(
        find.byKey(const ValueKey('care-completion-progress')),
        findsNothing,
      );
      expect(find.byTooltip('Complete Check care supplies'), findsNothing);
    }
    await revealCareOverview(tester, find.text('View care kit'));
    await tester.tap(find.text('View care kit'));
    await tester.pumpAndSettle();
    expect(find.text('Your care kit'), findsOneWidget);
    final careScroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const PageStorageKey('care')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    careScroll.position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('care-segment-overview')),
    );
    await tester.tap(find.byKey(const ValueKey('care-segment-overview')));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await revealCareOverview(tester, find.text('About her'));
    expect(find.text('About her'), findsOneWidget);
    expect(
      find.text('Preferences and personal details in one place.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  if (const bool.fromEnvironment('SHOW_CARE_DEMO')) {
    testWidgets('care privacy and completion survive destination switches', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const TogetherApp(
          authenticationPlatform: const TestAuthenticationPlatform(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Complete Check care supplies'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hide cycle information'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Today').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      expect(find.text('Cycle information hidden'), findsOneWidget);
      expect(find.text('Little ways to care.'), findsOneWidget);
      expect(find.text('Prepare with care.'), findsNothing);
      expect(
        find.byKey(const ValueKey('care-completion-progress')),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Show cycle information'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
      final scroll = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CarePage),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomRight(find.text('Remember what works for her.')).dy,
        lessThan(tester.getTopLeft(find.byTooltip('Quick actions')).dy),
      );
      expect(tester.takeException(), isNull);
    });
  }
  test('demo fixtures use supplied date and non-28 day cycle', () {
    final fixture = CareFixture.example(
      CareScenario.upcoming,
      DateTime(2027, 12, 29),
    );
    expect(fixture.nextPeriod, DateTime(2028, 1, 3));
    expect(fixture.cycleLength, 30);
    expect(CareFixture.example(CareScenario.disabled, now).nextPeriod, isNull);
  });
  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final dark in [false, true]) {
        testWidgets('care responsive $width $scale dark=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            careApp(
              fixture: CareFixture.example(CareScenario.upcoming, now),
              scale: scale,
              dark: dark,
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Unlock Together'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.drag(find.byType(ListView).first, const Offset(0, -700));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
