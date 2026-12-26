import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/features/calendar/calendar_event_card.dart';
import 'package:together/features/calendar/calendar_daily_sheet.dart';
import 'package:together/features/calendar/calendar_fixtures.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_components.dart';
import 'package:together/features/calendar/calendar_upcoming.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';
import 'package:together/app/shell_widgets.dart';

void main() {
  testWidgets('details show supplied metadata and omit unavailable editing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final event = CalendarEvent(
      title: 'A deliberately long event title that spans multiple lines',
      date: DateTime(2026, 11, 15),
      category: CalendarCategory.calendar,
      source: 'Example read-only source',
      location: 'Example location',
      reminder: '15 minutes before',
      notes: List.filled(15, 'Synthetic notes.').join(' '),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showTogetherModal<void>(
                context,
                (_) => CalendarEventDetails(event: event),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CalendarEventDetails)).width, 390);
    expect(find.text(event.title), findsOneWidget);
    expect(find.text('All day'), findsOneWidget);
    expect(find.text('Example read-only source'), findsOneWidget);
    expect(find.text('Example location'), findsOneWidget);
    expect(find.text('15 minutes before'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text(event.notes!), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    final scroll = find.descendant(
      of: find.byType(CalendarEventDetails),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scroll).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.drag(scroll, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventDetails), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details support close, back, swipe and safe-area clearance', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final event = CalendarEvent(
      title: 'Example',
      date: DateTime(2026, 11, 15),
      category: CalendarCategory.calendar,
      source: 'Example calendar',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: const EdgeInsets.only(bottom: 24)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showTogetherModal<void>(
                context,
                (_) => CalendarEventDetails(event: event),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    Future<void> open() async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarEventDetails), findsOneWidget);
    }

    await open();
    expect(
      tester.getBottomLeft(find.text('Example calendar')).dy,
      lessThanOrEqualTo(776),
    );
    expect(find.text('Done'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventDetails), findsNothing);
    await open();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventDetails), findsNothing);
    await open();
    await tester.tapAt(const Offset(10, 50));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventDetails), findsNothing);
    await open();
    final top = tester.getTopLeft(find.byType(BottomSheet));
    await tester.dragFrom(Offset(195, top.dy + 20), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventDetails), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details show timed range and omit absent fields', (
    tester,
  ) async {
    final event = CalendarEvent(
      title: 'Timed example',
      date: DateTime(2026, 11, 15),
      category: CalendarCategory.plan,
      source: 'Together activities',
      time: const TimeOfDay(hour: 10, minute: 0),
      endTime: const TimeOfDay(hour: 11, minute: 30),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: Scaffold(body: CalendarEventDetails(event: event)),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(find.text('10:00 AM – 11:30 AM'), findsOneWidget);
    expect(find.text('Location'), findsNothing);
    expect(find.text('Reminder'), findsNothing);
    expect(find.text('Notes'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('event detail preserves an inclusive multiday date range', (
    tester,
  ) async {
    final event = CalendarEvent(
      title: 'Synthetic trip',
      date: DateTime(2026, 12, 26),
      endDate: DateTime(2026, 12, 28),
      category: CalendarCategory.plan,
      source: 'Together activities',
      time: const TimeOfDay(hour: 10, minute: 0),
      endTime: const TimeOfDay(hour: 11, minute: 0),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: Scaffold(body: CalendarEventDetails(event: event)),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(find.text('December 26, 2026 – December 28, 2026'), findsOneWidget);
    expect(find.text('10:00 AM – 11:00 AM'), findsOneWidget);
    expect(find.text('Together activities'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final dark in [false, true]) {
    testWidgets(
      'compact accessible event date and neutral close, dark: $dark',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final semantics = tester.ensureSemantics();
        final theme = dark ? TogetherTheme.dark() : TogetherTheme.light();
        final event = CalendarEvent(
          title: 'A long example event title that wraps gracefully',
          date: DateTime(2026, 11, 30),
          category: CalendarCategory.plan,
          source: 'Example source',
          time: const TimeOfDay(hour: 19, minute: 0),
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: Scaffold(body: CalendarEventDetails(event: event)),
          ),
        );
        await tester.pumpAndSettle();
        await enterTestApplication(tester);
        await tester.pumpAndSettle();
        expect(find.text('November 30, 2026'), findsOneWidget);
        expect(find.text('Monday · 2026'), findsNothing);
        expect(
          find.bySemanticsLabel('November 30, 2026, 7:00 PM'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.access_time_outlined), findsOneWidget);
        expect(find.text('Done'), findsNothing);
        final close = tester.widget<IconButton>(find.byType(IconButton));
        expect(
          close.style!.backgroundColor!.resolve({}),
          theme.colorScheme.surfaceContainerHighest,
        );
        expect(
          tester.getSize(find.byTooltip('Close')).width,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSize(find.byTooltip('Close')).height,
          greaterThanOrEqualTo(48),
        );
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );
  }
  testWidgets(
    'compact header uses the shared recessed capsule and 48 dp targets',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: CalendarPage(
            clock: () => DateTime(2026, 11, 15),
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      final slot = find.byKey(
        const ValueKey('calendar-period-navigation-slot'),
      );
      final capsule = find.byKey(
        const ValueKey('calendar-period-navigation-capsule'),
      );
      final shortcut = find.byKey(
        const ValueKey('calendar-current-period-button'),
      );
      expect(tester.getSize(slot), const Size(144, 48));
      expect(tester.getSize(capsule), const Size(96, 32));
      expect(find.text('Today'), findsNothing);
      expect(find.byTooltip('Go to today'), findsNothing);
      expect(tester.widget<IconButton>(shortcut).onPressed, isNull);
      expect(tester.getSize(find.byTooltip('Previous month')).width, 48);
      expect(tester.getSize(find.byTooltip('Next month')).width, 48);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Calendar title and Schedule action adapt to available width', (
    tester,
  ) async {
    for (final width in [320.0, 900.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: CalendarPage(
            onProfile: () {},
            onSchedule: (_) {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      final title = tester.getRect(find.text('Calendar.'));
      final action = tester.getRect(
        find.byKey(const ValueKey('calendar-open-schedule')),
      );
      if (width == 320) {
        expect(action.top, greaterThan(title.bottom));
        final stackedHeader = find
            .ancestor(
              of: find.byKey(const ValueKey('calendar-open-schedule')),
              matching: find.byType(Column),
            )
            .first;
        expect(action.width, closeTo(tester.getSize(stackedHeader).width, 0.1));
      } else {
        expect(action.center.dy, closeTo(title.center.dy, 0.1));
      }
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
  if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
    testWidgets('event details occupy the full mobile width', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: CalendarPage(
            clock: () => DateTime(2026, 11, 15),
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Dinner together'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Dinner together'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dinner together'));
      await tester.pumpAndSettle();
      final sheetSurface = find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Material),
          )
          .first;
      expect(tester.getSize(sheetSurface).width, 390);
      expect(find.byType(CalendarEventDetails), findsOneWidget);
      expect(tester.getSize(find.byType(CalendarEventDetails)).width, 390);
      expect(tester.takeException(), isNull);
    });
    testWidgets('daily sheet is above the shell dock', (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const TogetherApp(
          authenticationPlatform: TestAuthenticationPlatform(),
          onboardingStorage: CompletedTestOnboardingStorage(),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      final today = DateTime.now();
      final day = find.byKey(
        ValueKey('CellContent-${today.year}-${today.month}-${today.day}'),
      );
      await tester.tap(day);
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDailySheet), findsOneWidget);
      expect(find.text('Done'), findsNothing);
      expect(find.byTooltip('Close'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(BottomSheet)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byTooltip('Quick actions')).dy,
        ),
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDailySheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
    testWidgets('source selection filters events and markers', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: CalendarPage(
            clock: () => DateTime(2026, 11, 15),
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      final outer = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      outer.jumpTo(outer.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendar sources'));
      await tester.pumpAndSettle();
      expect(find.text('3 of 3 calendars visible'), findsOneWidget);
      expect(
        find.text('Example sources are not connected device calendars.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Personal calendar — Example'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 3 calendars visible'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('calendar-marker-2026-11-15-calendar')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('calendar-marker-2026-11-15-plan')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('CellContent-2026-11-15')));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDailySheet), findsOneWidget);
      expect(find.text('2 events'), findsOneWidget);
      expect(find.text('Personal appointment'), findsNothing);
      expect(tester.takeException(), isNull);
    });
    testWidgets('narrow large-text Month and daily sheet do not overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: TogetherTheme.light(),
            home: CalendarPage(
              clock: () => DateTime(2026, 11, 15),
              onProfile: () {},
              bottomPadding: 24,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(850);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('CellContent-2026-11-15')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CalendarDailySheet), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDailySheet), findsNothing);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'populated date opens daily sheet and dismissal keeps selection',
      (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final today = DateTime(2026, 11, 15);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: TogetherTheme.light(),
            home: CalendarPage(
              clock: () => today,
              onProfile: () {},
              bottomPadding: 24,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await enterTestApplication(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('CellContent-2026-11-16')));
        await tester.pumpAndSettle();
        expect(find.byType(CalendarDailySheet), findsNothing);
        final todayCell = find.byKey(const ValueKey('CellContent-2026-11-15'));
        expect(
          find.descendant(
            of: todayCell,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).border != null,
            ),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('CellContent-2026-11-15')));
        await tester.pumpAndSettle();
        expect(find.byType(CalendarDailySheet), findsOneWidget);
        expect(find.text('Sunday, November 15, 2026'), findsOneWidget);
        expect(find.text('3 events'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        final calendar = tester.widget<TableCalendar<void>>(
          find.byType(TableCalendar<void>),
        );
        expect(calendar.selectedDayPredicate!(today), isTrue);
        expect(find.byType(CalendarDailySheet), findsNothing);
        await tester.tap(find.byKey(const ValueKey('CellContent-2026-11-15')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(CalendarDailySheet),
            matching: find.text('Personal appointment'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CalendarDailySheet), findsNothing);
        expect(find.byType(CalendarEventDetails), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(CalendarEventDetails), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('Month upcoming respects category and displayed month', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: CalendarPage(
            clock: () => DateTime(2026, 11, 15),
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Plans'));
      await tester.tap(find.text('Plans'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Coming up'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(CalendarEventCard), findsNWidgets(2));
      expect(find.text('Give her a call'), findsOneWidget);
      expect(find.text('Personal appointment'), findsNothing);
      await tester.scrollUntilVisible(
        find.byTooltip('Next month'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('No upcoming events.'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No upcoming events.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'selected day keeps distinct category markers below its background',
      (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: TogetherTheme.light(),
            home: CalendarPage(
              clock: () => DateTime(2026, 11, 15),
              onProfile: () {},
              bottomPadding: 24,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await enterTestApplication(tester);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final cell = find.byKey(const ValueKey('CellContent-2026-11-15'));
        final background = find.descendant(
          of: cell,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).color ==
                    TogetherColors.sage,
          ),
        );
        expect(background, findsOneWidget);
        final plan = find.byKey(
          const ValueKey('calendar-marker-2026-11-15-plan'),
        );
        final calendar = find.byKey(
          const ValueKey('calendar-marker-2026-11-15-calendar'),
        );
        expect(plan, findsOneWidget);
        expect(calendar, findsOneWidget);
        expect(
          tester.getTopLeft(plan).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(background).dy),
        );
      },
    );
  }
  testWidgets('upcoming shows three and expands or collapses', (tester) async {
    final events = [
      for (var i = 0; i < 4; i++)
        CalendarEvent(
          title: 'Event $i',
          date: DateTime(2026, 11, 15 + i),
          category: CalendarCategory.plan,
          source: 'Together activities',
          time: const TimeOfDay(hour: 10, minute: 0),
        ),
    ];
    var expanded = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, update) => CalendarUpcoming(
                events: events,
                showAll: expanded,
                onToggle: () => update(() => expanded = !expanded),
                onEvent: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventCard), findsNWidgets(3));
    await tester.tap(find.text('All events'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventCard), findsNWidgets(4));
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventCard), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
  testWidgets('daily sheet orders all-day before timed events', (tester) async {
    final date = DateTime(2026, 11, 15);
    final events = [
      CalendarEvent(
        title: 'Later',
        date: date,
        category: CalendarCategory.plan,
        source: 'Together activities',
        time: const TimeOfDay(hour: 19, minute: 0),
      ),
      CalendarEvent(
        title: 'All day item',
        date: date,
        category: CalendarCategory.care,
        source: 'Together activities',
      ),
      CalendarEvent(
        title: 'Earlier',
        date: date,
        category: CalendarCategory.calendar,
        source: 'Personal calendar — Example',
        time: const TimeOfDay(hour: 9, minute: 0),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: CalendarDailySheet(date: date, events: events),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('All day'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('All day item')).dy,
      lessThan(tester.getTopLeft(find.text('Earlier')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Earlier')).dy,
      lessThan(tester.getTopLeft(find.text('Later')).dy),
    );
  });
  testWidgets('Today selects the current date without opening a sheet', (
    tester,
  ) async {
    final today = DateTime(2026, 11, 15);
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: CalendarPage(
          clock: () => today,
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    final shortcut = find.byKey(
      const ValueKey('calendar-current-period-button'),
    );
    final slot = find.byKey(const ValueKey('calendar-period-navigation-slot'));
    final capsule = find.byKey(
      const ValueKey('calendar-period-navigation-capsule'),
    );
    final slotSize = tester.getSize(slot);
    final slotPosition = tester.getTopLeft(slot);
    expect(tester.getSize(capsule), const Size(96, 32));
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.widget<IconButton>(shortcut).onPressed, isNull);
    final previous = find.descendant(
      of: find.byTooltip('Previous month'),
      matching: find.byType(InkWell),
    );
    final next = find.descendant(
      of: find.byTooltip('Next month'),
      matching: find.byType(InkWell),
    );
    final previousX = tester.getCenter(previous).dx;
    final nextX = tester.getCenter(next).dx;

    await tester.tap(find.text('16'));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getSize(capsule).width, greaterThan(96));
    expect(tester.getSize(capsule).width, lessThan(144));
    expect(tester.getCenter(previous).dx, previousX);
    expect(tester.getCenter(next).dx, nextX);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsOneWidget);
    expect(tester.getSize(capsule), const Size(144, 32));
    expect(tester.getSize(slot), slotSize);
    expect(tester.getTopLeft(slot), slotPosition);
    await tester.tap(shortcut);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getSize(capsule).width, greaterThan(96));
    expect(tester.getSize(capsule).width, lessThan(144));
    expect(tester.getCenter(previous).dx, previousX);
    expect(tester.getCenter(next).dx, nextX);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.getSize(capsule), const Size(96, 32));

    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsOneWidget);
    expect(tester.getSize(capsule), const Size(144, 32));
    expect(tester.getSize(slot), slotSize);
    expect(tester.getTopLeft(slot), slotPosition);
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(find.text('November 2026'), findsOneWidget);
    expect(tester.getSize(capsule), const Size(96, 32));
    expect(tester.getSize(slot), slotSize);
    expect(tester.getTopLeft(slot), slotPosition);
    expect(tester.takeException(), isNull);
    final calendar = tester.widget<TableCalendar<void>>(
      find.byType(TableCalendar<void>),
    );
    expect(calendar.focusedDay.month, 11);
    expect(calendar.selectedDayPredicate!(today), isTrue);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('year navigation and selection share the Today shortcut', (
    tester,
  ) async {
    final today = DateTime(2026, 11, 15);
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.dark(),
        home: CalendarPage(
          clock: () => today,
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    final shortcut = find.byKey(
      const ValueKey('calendar-current-period-button'),
    );
    final capsule = find.byKey(
      const ValueKey('calendar-period-navigation-capsule'),
    );
    expect(tester.getSize(capsule), const Size(96, 32));
    expect(find.byTooltip('Go to today'), findsNothing);

    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsNothing);
    await tester.tap(find.byTooltip('Next year'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsOneWidget);
    expect(tester.getSize(capsule), const Size(144, 32));
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.getSize(capsule), const Size(96, 32));

    await tester.tap(find.byTooltip('Next year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('January').last);
    await tester.pumpAndSettle();

    expect(find.text('January 2027'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsOneWidget);
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
