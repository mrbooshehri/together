import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/care/cycle_calendar_history.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_month_view.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'event dots stay inside selected date cells without shifting dates',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final selected = DateTime(2026, 12, 25);

      Widget surface(List<CalendarYearEvent> events, double textScale) =>
          MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: CalendarMonthView(
                  bodyHeight: 400,
                  displayed: selected,
                  selected: selected,
                  today: DateTime(2026, 12, 26),
                  dateSystem: CalendarDateSystem.gregorian,
                  events: events,
                  onPick: (_) {},
                  onMove: (_) {},
                ),
              ),
            ),
          );

      await tester.pumpWidget(surface(const [], 1));
      await tester.pumpAndSettle();
      final emptyCell = find.byKey(
        const ValueKey('calendar-day-cell-2026-12-25'),
      );
      final emptyCellRect = tester.getRect(emptyCell);
      final emptyNumberRect = tester.getRect(find.text('25'));

      final categories = CalendarCategory.values
          .map((category) => (date: selected, category: category))
          .toList();
      await tester.pumpWidget(surface(categories, 1));
      await tester.pumpAndSettle();
      final populatedCell = find.byKey(
        const ValueKey('calendar-day-cell-2026-12-25'),
      );
      final populatedCellRect = tester.getRect(populatedCell);
      final populatedNumberRect = tester.getRect(find.text('25'));
      expect(populatedCellRect, emptyCellRect);
      expect(populatedNumberRect, emptyNumberRect);
      final selectedCell = tester.widget<Container>(populatedCell);
      expect(
        (selectedCell.decoration! as BoxDecoration).color,
        TogetherColors.sage,
      );
      for (final category in CalendarCategory.values) {
        final marker = find.byKey(
          ValueKey('calendar-marker-2026-12-25-${category.name}'),
        );
        expect(marker, findsOneWidget);
        final markerRect = tester.getRect(marker);
        expect(
          populatedCellRect.contains(markerRect.topLeft) &&
              populatedCellRect.contains(markerRect.bottomRight),
          isTrue,
          reason: '${category.name} marker stays within the selected cell.',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('selected date and category markers fit at large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final selected = DateTime(2026, 12, 25);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CalendarMonthView(
              bodyHeight: 400,
              displayed: selected,
              selected: selected,
              today: selected,
              dateSystem: CalendarDateSystem.gregorian,
              events: [
                for (final category in CalendarCategory.values)
                  (date: selected, category: category),
              ],
              onPick: (_) {},
              onMove: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('calendar-day-cell-2026-12-25')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jalali calendar and Cycle place Dey 4 in the Friday column', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(350, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final day = DateTime(2026, 12, 25);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CalendarMonthView(
                    bodyHeight: 400,
                    displayed: day,
                    selected: day,
                    today: day,
                    dateSystem: CalendarDateSystem.jalali,
                    events: const [],
                    onPick: (_) {},
                    onMove: (_) {},
                  ),
                ),
                CycleCalendar(session: CycleSession(), clock: () => day),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final calendarCell = tester.getCenter(
      find.byKey(const ValueKey('calendar-jalali-cell-1405-10-4')),
    );
    final cycleCell = tester.getCenter(
      find.byKey(const ValueKey('cycle-day-2026-12-25')),
    );
    expect(calendarCell.dx, closeTo(cycleCell.dx, 0.5));
    expect(day.weekday, DateTime.friday);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jalali six-week grid handles two-times text without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final day = DateTime(2026, 12, 25);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CalendarMonthView(
              bodyHeight: 400,
              displayed: day,
              selected: day,
              today: day,
              dateSystem: CalendarDateSystem.jalali,
              events: const [],
              onPick: (_) {},
              onMove: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('calendar-jalali-cell-1405-10-4')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
