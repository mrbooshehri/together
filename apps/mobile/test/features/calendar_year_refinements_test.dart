import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_components.dart';
import 'package:together/features/calendar/calendar_event_card.dart';
import 'package:together/features/calendar/calendar_year_view.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets('year controls remain tappable in dark mode', (tester) async {
    var delta = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CalendarYearView(
              year: 2026,
              current: DateTime(2026, 6),
              selected: DateTime(2026, 6),
              events: const [],
              onPick: (_) {},
              onYearChange: (value) => delta = value,
              onToday: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final previous = find.byTooltip('Previous year');
    final next = find.byTooltip('Next year');
    expect(tester.getSize(previous).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(next).height, greaterThanOrEqualTo(48));
    await tester.tap(previous);
    expect(delta, -1);
    await tester.tap(next);
    expect(delta, 1);
  });

  testWidgets(
    'month tiles count only their events and show matching categories',
    (tester) async {
      final events = <CalendarYearEvent>[
        (date: DateTime(2026, 1, 3), category: CalendarCategory.plan),
        (date: DateTime(2026, 1, 4), category: CalendarCategory.care),
        (date: DateTime(2026, 2, 1), category: CalendarCategory.occasion),
        (date: DateTime(2027, 1, 1), category: CalendarCategory.calendar),
      ];
      Widget app(double scale) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: SingleChildScrollView(
              child: CalendarYearView(
                year: 2026,
                current: DateTime(2026, 1),
                selected: DateTime(2026, 1),
                events: events,
                onPick: (_) {},
                onYearChange: (_) {},
                onToday: () {},
              ),
            ),
          ),
        ),
      );
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(app(1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final tiles = find.byType(CalendarYearMonthTile);
      final january = tiles.at(0);
      final february = tiles.at(1);
      final march = tiles.at(2);
      expect(
        find.descendant(of: january, matching: find.text('2 events')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: february, matching: find.text('1 event')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: march, matching: find.text('0 events')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: march, matching: find.text('—')),
        findsOneWidget,
      );
      for (final category in [CalendarCategory.plan, CalendarCategory.care]) {
        expect(
          find.descendant(
            of: january,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).color == category.color,
            ),
          ),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: january,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).color ==
                    CalendarCategory.calendar.color,
          ),
        ),
        findsNothing,
      );
      final normalHeight = tester.getSize(january).height;
      expect(normalHeight, greaterThanOrEqualTo(96));
      await tester.pumpWidget(app(2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(january).height, greaterThan(normalHeight));
    },
  );

  testWidgets(
    'Year navigation and empty tiles show their content at accessible sizes',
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
            clock: () => DateTime(2026, 6, 15),
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('2026 · 12 months'), findsOneWidget);
      expect(find.text('The year ahead'), findsNothing);
      const demo = bool.fromEnvironment('SHOW_CALENDAR_DEMO');
      expect(find.text('0 events'), findsNWidgets(demo ? 11 : 12));
      expect(find.text('—'), findsNWidgets(demo ? 11 : 12));
      if (demo) expect(find.text('3 events'), findsOneWidget);
    },
  );

  if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
    testWidgets('upcoming event cards have 12 dp gaps', (tester) async {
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
            clock: () => DateTime(2026, 6, 15),
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final cards = find.byType(CalendarEventCard);
      expect(cards, findsNWidgets(3));
      final heading = find
          .ancestor(of: find.text('Coming up'), matching: find.byType(Row))
          .first;
      expect(
        tester.getTopLeft(cards.first).dy - tester.getBottomLeft(heading).dy,
        16,
      );
      for (var i = 0; i < 2; i++) {
        expect(
          tester.getTopLeft(cards.at(i + 1)).dy -
              tester.getBottomLeft(cards.at(i)).dy,
          12,
        );
      }
      await tester.scrollUntilVisible(
        find.byType(CalendarOccasionCard),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(CalendarOccasionCard)).dy -
            tester.getBottomLeft(cards.last).dy,
        24,
      );
    });
  }
}
