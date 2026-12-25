import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_components.dart';
import 'package:together/features/calendar/calendar_fixtures.dart';
import 'package:together/features/calendar/calendar_year_view.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets('Month and Year share card, filter and Coming up geometry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('calendar-unified-view-card'));
    final modeSelector = find.byKey(const ValueKey('calendar-view-selector'));
    final filters = find.byKey(const ValueKey('calendar-category-filters'));
    final comingUp = find.text('Coming up');
    final monthCardRect = tester.getRect(card);
    final modeRect = tester.getRect(modeSelector);
    expect(modeRect.top, lessThan(monthCardRect.top));
    expect(modeRect.left, monthCardRect.left);
    expect(modeRect.width, monthCardRect.width);
    expect(find.ancestor(of: modeSelector, matching: card), findsNothing);
    final monthFilterTop = tester.getTopLeft(filters).dy;
    final monthComingTop = tester.getTopLeft(comingUp).dy;
    final reservedBody = tester.getSize(
      find.byKey(const ValueKey('calendar-reserved-body')),
    );

    await tester.tap(find.text('Year'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(tester.getRect(card), monthCardRect);
    expect(tester.getTopLeft(filters).dy, monthFilterTop);
    expect(tester.getTopLeft(comingUp).dy, monthComingTop);
    expect(find.byType(TogetherFilterPill), findsNWidgets(6));
    expect(
      tester.getSize(find.byKey(const ValueKey('calendar-reserved-body'))),
      reservedBody,
    );
    expect(find.byType(CalendarYearView), findsOneWidget);
    expect(find.text('No events'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category chips filter Month, Year and Coming up consistently', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(demoSettings: const DemoSettings(calendar: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Personal appointment'), findsOneWidget);
    expect(find.text('Give her a call'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('calendar-marker-2026-1-15-calendar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('calendar-marker-2026-1-15-plan')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('calendar-filter-Calendar')));
    await tester.pumpAndSettle();
    expect(find.text('Personal appointment'), findsOneWidget);
    expect(find.text('Give her a call'), findsNothing);
    expect(
      find.byKey(const ValueKey('calendar-marker-2026-1-15-calendar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('calendar-marker-2026-1-15-plan')),
      findsNothing,
    );

    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    final january = find.byKey(const ValueKey('calendar-year-month-2026-1'));
    expect(
      find.descendant(
        of: january,
        matching: find.byKey(
          const ValueKey('calendar-year-marker-2026-1-calendar'),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: january,
        matching: find.byKey(
          const ValueKey('calendar-year-marker-2026-1-plan'),
        ),
      ),
      findsNothing,
    );
    expect(find.text('Personal appointment'), findsOneWidget);
    expect(find.text('Give her a call'), findsNothing);
    expect(
      tester
          .widget<TogetherFilterPill>(
            find.byKey(const ValueKey('calendar-filter-Calendar')),
          )
          .selected,
      isTrue,
    );
    await tester.tap(find.byTooltip('Next year'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TogetherFilterPill>(
            find.byKey(const ValueKey('calendar-filter-Calendar')),
          )
          .selected,
      isTrue,
    );
    await tester.tap(find.byTooltip('Previous year'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('calendar-filter-Plans')));
    await tester.pumpAndSettle();
    expect(find.text('Personal appointment'), findsNothing);
    expect(find.text('Give her a call'), findsOneWidget);
    expect(
      find.descendant(
        of: january,
        matching: find.byKey(
          const ValueKey('calendar-year-marker-2026-1-plan'),
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('calendar-filter-All')));
    await tester.pumpAndSettle();
    expect(find.text('Personal appointment'), findsOneWidget);
    expect(find.text('Give her a call'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'each category filter maps to its event category and All restores all',
    () {
      final events = [
        for (final category in CalendarCategory.values)
          CalendarEvent(
            title: category.label,
            date: DateTime(2026, 1, 15),
            category: category,
            source: 'Synthetic source',
          ),
      ];
      for (final (label, category) in [
        ('Occasions', CalendarCategory.occasion),
        ('Plans', CalendarCategory.plan),
        ('Care', CalendarCategory.care),
        ('Reminders', CalendarCategory.reminder),
        ('Calendar', CalendarCategory.calendar),
      ]) {
        expect(
          filterCalendarEvents(
            events,
            label,
          ).map((event) => event.category).toList(),
          [category],
        );
      }
      expect(filterCalendarEvents(events, 'All'), hasLength(5));
    },
  );

  testWidgets('five- and six-week months distribute into the same body', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final state = tester.state<CalendarPageState>(find.byType(CalendarPage));
    final card = find.byKey(const ValueKey('calendar-unified-view-card'));
    final filters = find.byKey(const ValueKey('calendar-category-filters'));
    final comingUp = find.text('Coming up');
    final cardRect = tester.getRect(card);
    final filterTop = tester.getTopLeft(filters).dy;
    final comingTop = tester.getTopLeft(comingUp).dy;
    final fiveWeekHeight = tester
        .getSize(find.byType(TableCalendar<void>))
        .height;

    // January 2026 has five Monday-based rows; August has six.
    state.month(7);
    await tester.pumpAndSettle();
    final sixWeekHeight = tester
        .getSize(find.byType(TableCalendar<void>))
        .height;
    expect(sixWeekHeight, closeTo(fiveWeekHeight, 0.5));
    expect(tester.getRect(card), cardRect);
    expect(tester.getTopLeft(filters).dy, filterTop);
    expect(tester.getTopLeft(comingUp).dy, comingTop);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calendar filters form a balanced adaptive grid', (tester) async {
    tester.view.physicalSize = const Size(320, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final keys = ['All', 'Occasions', 'Plans', 'Care', 'Reminders', 'Calendar'];
    final tops = [
      for (final label in keys)
        tester.getTopLeft(find.byKey(ValueKey('calendar-filter-$label'))).dy,
    ];
    expect(tops.toSet().length, 3, reason: '320 dp uses two columns');
    expect(tops[0], tops[1], reason: 'first row shares two columns');
    expect(tops[0], lessThan(tops[2]));
    for (final label in keys) {
      expect(
        tester
            .widget<TogetherFilterPill>(
              find.byKey(ValueKey('calendar-filter-$label')),
            )
            .selected,
        label == 'All',
      );
    }
    final occasions = tester.widget<TogetherFilterPill>(
      find.byKey(const ValueKey('calendar-filter-Occasions')),
    );
    expect(occasions.indicatorColor, CalendarCategory.occasion.color);
    expect(occasions.visualHeight, 42);
    expect(occasions.fullWidth, isTrue);
    final all = tester.widget<TogetherFilterPill>(
      find.byKey(const ValueKey('calendar-filter-All')),
    );
    expect(all.selectedBackgroundColor, TogetherColors.sage);
    expect(all.selectedForegroundColor, TogetherColors.ink);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('calendar-filter-Calendar')),
        matching: find.byType(SingleChildScrollView),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calendar filters use three columns where labels fit', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      tester.view.physicalSize = Size(width.toDouble(), 1800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      final tops = [
        for (final label in [
          'All',
          'Occasions',
          'Plans',
          'Care',
          'Reminders',
          'Calendar',
        ])
          tester.getTopLeft(find.byKey(ValueKey('calendar-filter-$label'))).dy,
      ];
      if (width <= 320) {
        expect(tops.toSet().length, 3, reason: '$width dp');
        expect(tops[0], tops[1], reason: '$width dp');
      } else {
        expect(tops.toSet().length, 2, reason: '$width dp');
        expect(tops[0], tops[1], reason: '$width dp');
        expect(tops[1], tops[2], reason: '$width dp');
      }
      final rects = [
        for (final label in [
          'All',
          'Occasions',
          'Plans',
          'Care',
          'Reminders',
          'Calendar',
        ])
          tester.getRect(find.byKey(ValueKey('calendar-filter-$label'))),
      ];
      for (final rect in rects.skip(1)) {
        expect(rect.width, closeTo(rects.first.width, 0.5));
        expect(rect.height, rects.first.height);
      }
      expect(rects.first.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull, reason: '$width dp');
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Calendar filter surfaces keep semantic colors in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      await tester.pumpWidget(_app(theme: theme));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -320));
      await tester.pumpAndSettle();
      final selectedSurface = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('calendar-filter-surface-All')),
      );
      expect(
        (selectedSurface.decoration as BoxDecoration).color,
        TogetherColors.sage,
      );
      final selectedLabel = tester.widget<Text>(find.text('All'));
      expect(selectedLabel.style?.color, TogetherColors.ink);

      final unselectedSurface = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('calendar-filter-surface-Occasions')),
      );
      expect(
        (unselectedSurface.decoration as BoxDecoration).color,
        theme.colorScheme.surface,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Month and Year share a compact content-balanced body', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final body = find.byKey(const ValueKey('calendar-reserved-body'));
    final fiveWeekHeight = tester.getSize(body).height;
    expect(fiveWeekHeight, inInclusiveRange(260, 280));
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    final yearHeight = tester.getSize(body).height;
    expect(yearHeight, fiveWeekHeight);
    final yearRows = find.byKey(const ValueKey('calendar-year-grid'));
    expect(yearRows, findsOneWidget);
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('calendar-year-month-2026-1')),
          )
          .label,
      contains('Current month'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Year month selection opens Month without opening Agenda', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var agendaOpens = 0;
    await tester.pumpWidget(_app(onAgenda: (_, _) => agendaOpens++));
    await tester.pumpAndSettle();
    final state = tester.state<CalendarPageState>(find.byType(CalendarPage));
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-year-month-2026-2')));
    await tester.pumpAndSettle();
    expect(state.yearView, isFalse);
    expect(state.displayed, DateTime(2026, 2));
    expect(state.selected, DateTime(2026, 2));
    expect(agendaOpens, 0);
    expect(find.text('February 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gregorian and Jalali views keep correct period labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final stateClock = DateTime(2026, 3, 21, 12);
    await tester.pumpWidget(_app(clock: () => stateClock));
    await tester.pumpAndSettle();
    expect(find.text('March 2026'), findsOneWidget);
    final state = tester.state<CalendarPageState>(find.byType(CalendarPage));
    state.setDateSystemFromSettings(CalendarDateSystem.jalali);
    await tester.pumpAndSettle();
    expect(find.text('Farvardin 1405'), findsOneWidget);
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.text('Year 1405'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous year'));
    await tester.pumpAndSettle();
    expect(find.text('Year 1404'), findsOneWidget);
    await tester.tap(find.byTooltip('Next year'));
    await tester.pumpAndSettle();
    expect(find.text('Year 1405'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Month and Year transitions fit supported widths and themes', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
          tester.view.physicalSize = Size(width.toDouble(), 1800);
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(_app(theme: theme, textScale: scale));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Year'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$width dp, $scale×');
          expect(find.text('September'), findsOneWidget);
          await tester.tap(find.text('Month'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$width dp, $scale×');
        }
      }
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('filter grid adapts across widths, text scales and themes', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
          await tester.pumpWidget(
            _filterHarness(width: width, textScale: scale, theme: theme),
          );
          await tester.pumpAndSettle();
          final rects = [
            for (final label in [
              'All',
              'Occasions',
              'Plans',
              'Care',
              'Reminders',
              'Calendar',
            ])
              tester.getRect(find.byKey(ValueKey('calendar-filter-$label'))),
          ];
          expect(
            rects.map((rect) => rect.top).toSet().length,
            anyOf(2, 3),
            reason: '$width dp, $scale×, ${theme.brightness}',
          );
          for (final rect in rects.skip(1)) {
            expect(rect.width, closeTo(rects.first.width, 0.5));
            expect(rect.height, rects.first.height);
          }
          expect(rects.first.height, greaterThanOrEqualTo(48));
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  testWidgets('calendar content transition respects reduced motion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Year'));
    await tester.pump(const Duration(milliseconds: 60));
    final transition = tester.widget<AnimatedSwitcher>(
      find.byType(AnimatedSwitcher),
    );
    expect(transition.duration, const Duration(milliseconds: 180));

    await tester.pumpWidget(_app(disableAnimations: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Year'));
    await tester.pump();
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _filterHarness({
  required double width,
  required double textScale,
  required ThemeData theme,
}) => MaterialApp(
  theme: theme,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: CalendarFilterChips(selected: 'All', onSelected: (_) {}),
        ),
      ),
    ),
  ),
);

Widget _app({
  DateTime Function()? clock,
  DemoSettings demoSettings = const DemoSettings(),
  ThemeData? theme,
  double textScale = 1,
  bool disableAnimations = false,
  void Function(DateTime, Object?)? onAgenda,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: theme ?? TogetherTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: disableAnimations,
    ),
    child: CalendarPage(
      key: ValueKey('calendar-page-$disableAnimations-$textScale'),
      clock: clock ?? () => DateTime(2026, 1, 15, 12),
      demoSettings: demoSettings,
      initialDateSystem: CalendarDateSystem.gregorian,
      onGlobalDateSystemChanged: (_) {},
      onProfile: () {},
      bottomPadding: 24,
      onAgenda: onAgenda == null
          ? null
          : (date, session) => onAgenda(date, session),
    ),
  ),
);
