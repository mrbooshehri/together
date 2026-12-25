import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_year_view.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets('Year uses a three-column four-row full-name month grid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final events = <CalendarYearEvent>[
      (date: DateTime(2026, 1, 3), category: CalendarCategory.plan),
      (date: DateTime(2026, 1, 4), category: CalendarCategory.care),
      (date: DateTime(2026, 2, 1), category: CalendarCategory.occasion),
      (date: DateTime(2027, 1, 1), category: CalendarCategory.calendar),
    ];
    await tester.pumpWidget(_yearApp(events, scale: 1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final jan = find.byKey(const ValueKey('calendar-year-month-2026-1'));
    final feb = find.byKey(const ValueKey('calendar-year-month-2026-2'));
    final mar = find.byKey(const ValueKey('calendar-year-month-2026-3'));
    final apr = find.byKey(const ValueKey('calendar-year-month-2026-4'));
    expect(find.text('January'), findsOneWidget);
    expect(find.text('February'), findsOneWidget);
    expect(find.text('March'), findsOneWidget);
    expect(tester.getTopLeft(jan).dy, tester.getTopLeft(feb).dy);
    expect(tester.getTopLeft(feb).dy, tester.getTopLeft(mar).dy);
    expect(tester.getTopLeft(apr).dy, greaterThan(tester.getTopLeft(jan).dy));
    expect(find.textContaining('event'), findsNothing);
    expect(find.text('—'), findsNothing);
    for (final category in [CalendarCategory.plan, CalendarCategory.care]) {
      expect(
        find.descendant(
          of: jan,
          matching: find.byKey(
            ValueKey('calendar-year-marker-2026-1-${category.name}'),
          ),
        ),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: jan,
        matching: find.byKey(
          const ValueKey('calendar-year-marker-2026-1-calendar'),
        ),
      ),
      findsNothing,
    );
    await tester.tap(feb);
    expect(tester.takeException(), isNull);
  });

  testWidgets('three-column Year names adapt without overflow at large text', (
    tester,
  ) async {
    for (final width in [320.0, 360, 393, 430, 600]) {
      for (final scale in [1.0, 2.0]) {
        for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
          tester.view.physicalSize = Size(width.toDouble(), 1800);
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: theme,
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: SizedBox(
                      width: width.toDouble(),
                      child: CalendarYearView(
                        year: 2026,
                        current: DateTime(2026, 1),
                        dateSystem: CalendarDateSystem.gregorian,
                        events: const [],
                        onPick: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$width dp, $scale×');
          expect(find.text('September'), findsOneWidget);
          final jan = find.byKey(const ValueKey('calendar-year-month-2026-1'));
          final tileHeight = tester.getSize(jan).height;
          expect(tileHeight, greaterThanOrEqualTo(60));
          if (scale == 1) {
            expect(tileHeight, lessThanOrEqualTo(72), reason: '$width dp');
          }
          final columnXs = [
            tester.getTopLeft(jan).dx,
            tester
                .getTopLeft(
                  find.byKey(const ValueKey('calendar-year-month-2026-2')),
                )
                .dx,
            tester
                .getTopLeft(
                  find.byKey(const ValueKey('calendar-year-month-2026-3')),
                )
                .dx,
          ];
          expect(columnXs[1], greaterThan(columnXs[0]));
          expect(columnXs[2], greaterThan(columnXs[1]));
        }
      }
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}

Widget _yearApp(List<CalendarYearEvent> events, {required double scale}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TogetherTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 390,
              child: CalendarYearView(
                year: 2026,
                current: DateTime(2026, 1),
                dateSystem: CalendarDateSystem.gregorian,
                events: events,
                onPick: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
