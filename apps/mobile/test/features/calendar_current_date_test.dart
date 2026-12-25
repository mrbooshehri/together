import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_month_view.dart';
import 'package:together/features/calendar/calendar_year_view.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets('Calendar advances the followed day at local midnight', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime(2026, 12, 24, 23, 59, 59);
    await tester.pumpWidget(_calendarApp(clock: () => now));
    await tester.pumpAndSettle();

    final state = tester.state<CalendarPageState>(find.byType(CalendarPage));
    expect(state.today, DateTime(2026, 12, 24));
    expect(state.selected, DateTime(2026, 12, 24));
    expect(
      find.byKey(const ValueKey('calendar-jalali-day-1405-10-3')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNull,
    );

    state.month(-1);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNotNull,
    );
    state.month(1);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(
      find.byKey(const ValueKey('calendar-jalali-day-1405-10-2')),
    );
    await tester.pumpAndSettle();
    expect(state.selected, DateTime(2026, 12, 23));
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(
      find.byKey(const ValueKey('calendar-current-period-button')),
    );
    await tester.pumpAndSettle();
    expect(state.selected, DateTime(2026, 12, 24));

    now = DateTime(2026, 12, 25, 0, 0, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(state.today, DateTime(2026, 12, 25));
    expect(state.selected, DateTime(2026, 12, 25));
    expect(state.displayed, DateTime(2026, 12, 22));
    expect(
      find.byKey(const ValueKey('calendar-jalali-day-1405-10-4')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    await tester.pump();
  });

  testWidgets('resume preserves deliberate history and Today resynchronizes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime(2026, 12, 25, 12);
    await tester.pumpWidget(_calendarApp(clock: () => now));
    await tester.pumpAndSettle();
    final state = tester.state<CalendarPageState>(find.byType(CalendarPage));

    await tester.tap(
      find.byKey(const ValueKey('calendar-jalali-day-1405-10-3')),
    );
    await tester.pumpAndSettle();
    expect(state.selected, DateTime(2026, 12, 24));
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNotNull,
    );

    now = DateTime(2026, 12, 26, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(state.today, DateTime(2026, 12, 26));
    expect(state.selected, DateTime(2026, 12, 24));
    final todayCell = find.byKey(
      const ValueKey('calendar-jalali-day-1405-10-5'),
    );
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

    await tester.tap(
      find.byKey(const ValueKey('calendar-current-period-button')),
    );
    await tester.pumpAndSettle();
    expect(state.today, DateTime(2026, 12, 26));
    expect(state.selected, DateTime(2026, 12, 26));
    expect(state.displayed, DateTime(2026, 12, 22));
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('calendar-current-period-button')),
          )
          .onPressed,
      isNull,
    );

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
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calendar refreshes on a relevant parent widget update', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime(2026, 12, 25, 12);
    await tester.pumpWidget(_calendarApp(clock: () => now));
    await tester.pumpAndSettle();
    final state = tester.state<CalendarPageState>(find.byType(CalendarPage));

    await tester.tap(
      find.byKey(const ValueKey('calendar-jalali-day-1405-10-3')),
    );
    await tester.pumpAndSettle();
    expect(state.selected, DateTime(2026, 12, 24));

    now = DateTime(2026, 12, 26, 12);
    await tester.pumpWidget(_calendarApp(clock: () => now));
    await tester.pumpAndSettle();
    expect(state.today, DateTime(2026, 12, 26));
    expect(state.selected, DateTime(2026, 12, 24));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'historical selection survives opening and returning from Agenda',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var now = DateTime(2026, 12, 25, 12);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CalendarPage(
            clock: () => now,
            initialDateSystem: CalendarDateSystem.jalali,
            onGlobalDateSystemChanged: (_) {},
            onProfile: () {},
            bottomPadding: 24,
            onAgenda: (date, _) {
              Navigator.of(tester.element(find.byType(CalendarPage)))
                  .push<void>(
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        body: Center(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Agenda ${date.day}'),
                          ),
                        ),
                      ),
                    ),
                  );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final state = tester.state<CalendarPageState>(find.byType(CalendarPage));

      await tester.tap(
        find.byKey(const ValueKey('calendar-jalali-day-1405-10-3')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Agenda 24'), findsOneWidget);
      await tester.tap(find.text('Agenda 24'));
      await tester.pumpAndSettle();

      expect(state.selected, DateTime(2026, 12, 24));
      expect(state.today, DateTime(2026, 12, 25));
      expect(
        tester
            .widget<IconButton>(
              find.byKey(const ValueKey('calendar-current-period-button')),
            )
            .onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('month and year current periods use the active calendar', (
    tester,
  ) async {
    final december = DateTime(2026, 12, 30);
    final january = DateTime(2027, 1, 2);
    expect(CalendarDateSystem.jalali.yearOf(december), 1405);
    expect(CalendarDateSystem.jalali.yearOf(january), 1405);
    expect(CalendarDateSystem.jalali.monthOf(december), 10);
    expect(CalendarDateSystem.jalali.monthOf(january), 10);
    expect(december.year, isNot(january.year));

    for (final system in CalendarDateSystem.values) {
      for (final today in [DateTime(2026, 4, 2), january]) {
        final periodStart = system.firstDayOfMonth(
          system.yearOf(today),
          system.monthOf(today),
        );
        final periodYear = system.yearOf(today);

        await tester.pumpWidget(
          MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListView(
                children: [
                  CalendarMonthView(
                    displayed: periodStart,
                    selected: today,
                    events: const <CalendarYearEvent>[],
                    today: today,
                    dateSystem: system,
                    onPick: (_) {},
                    onMove: (_) {},
                    onToday: () {},
                  ),
                  CalendarYearView(
                    year: periodYear,
                    dateSystem: system,
                    current: today,
                    selected: today,
                    events: const <CalendarYearEvent>[],
                    onPick: (_) {},
                    onYearChange: (_) {},
                    onToday: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final shortcuts = find.byKey(
          const ValueKey('calendar-current-period-button'),
        );
        expect(shortcuts, findsNWidgets(2));
        expect(
          tester
              .widgetList<IconButton>(shortcuts)
              .map((button) => button.onPressed),
          everyElement(isNull),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });
}

Widget _calendarApp({required DateTime Function() clock}) => MaterialApp(
  theme: TogetherTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: CalendarPage(
    clock: clock,
    initialDateSystem: CalendarDateSystem.jalali,
    onGlobalDateSystemChanged: (_) {},
    onProfile: () {},
    bottomPadding: 24,
  ),
);
