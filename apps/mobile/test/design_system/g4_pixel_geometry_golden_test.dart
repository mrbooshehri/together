import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/calendar_date_format.dart';
import 'package:together/domain/calendar_week.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/agenda/agenda_data.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_components.dart';
import 'package:together/features/calendar/calendar_month_view.dart';
import 'package:together/features/calendar/calendar_fixtures.dart';
import 'package:together/features/calendar/calendar_year_view.dart';
import 'package:together/features/today/today_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

import 'test_font_loader.dart';

final _fixtureToday = DateTime(2026, 12, 25, 12);

void main() {
  setUpAll(loadTogetherTestFonts);
  testWidgets('G4 393dp navigation comparison, light and dark', (tester) async {
    tester.view.physicalSize = const Size(393, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        _fixtureApp(
          theme: theme,
          child: ColoredBox(
            key: const ValueKey('g4-navigation-board'),
            color: theme.scaffoldBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final destination in [
                    AppDestination.today,
                    AppDestination.plans,
                    AppDestination.insights,
                  ])
                    TogetherNavigationDock(
                      selected: destination,
                      onSelect: (_) {},
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('g4-navigation-board')),
        matchesGoldenFile('goldens/g4_navigation_$name.png'),
      );
    }
  });

  testWidgets('G4 393dp Calendar Month and Year content, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 2100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      final gregorian = _firstMonthsWithFiveAndSixWeeks(
        CalendarDateSystem.gregorian,
      );
      final jalali = _firstMonthsWithFiveAndSixWeeks(CalendarDateSystem.jalali);
      final panels = <Widget>[
        for (final entry in gregorian.entries)
          _calendarPanel(
            displayed: entry.value,
            dateSystem: CalendarDateSystem.gregorian,
            yearView: false,
          ),
        for (final entry in jalali.entries)
          _calendarPanel(
            displayed: entry.value,
            dateSystem: CalendarDateSystem.jalali,
            yearView: false,
          ),
      ];
      await tester.pumpWidget(
        _fixtureApp(
          theme: theme,
          child: ColoredBox(
            key: const ValueKey('g4-calendar-month-board'),
            color: theme.scaffoldBackgroundColor,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < panels.length; index++) ...[
                    if (index > 0) const SizedBox(height: 16),
                    panels[index],
                  ],
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('g4-calendar-month-board')),
        matchesGoldenFile('goldens/g4_calendar_months_$name.png'),
      );
    }
  });

  testWidgets('G4 393dp Year empty and populated indicators, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        _fixtureApp(
          theme: theme,
          child: ColoredBox(
            key: const ValueKey('g4-calendar-year-board'),
            color: theme.scaffoldBackgroundColor,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _calendarPanel(
                    displayed: DateTime(2026, 1, 15),
                    dateSystem: CalendarDateSystem.gregorian,
                    yearView: true,
                  ),
                  const SizedBox(height: 16),
                  _calendarPanel(
                    displayed: DateTime(2026, 1, 15),
                    dateSystem: CalendarDateSystem.gregorian,
                    yearView: true,
                    populated: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('g4-calendar-year-board')),
        matchesGoldenFile('goldens/g4_calendar_year_$name.png'),
      );
    }
  });

  testWidgets('G4 393dp all Calendar filter selected states, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        _fixtureApp(
          theme: theme,
          child: ColoredBox(
            key: const ValueKey('g4-calendar-filter-board'),
            color: theme.scaffoldBackgroundColor,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final selected in [
                    'All',
                    'Occasions',
                    'Plans',
                    'Care',
                    'Reminders',
                    'Calendar',
                  ]) ...[
                    CalendarFilterChips(selected: selected, onSelected: (_) {}),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('g4-calendar-filter-board')),
        matchesGoldenFile('goldens/g4_calendar_filters_$name.png'),
      );
    }
  });

  testWidgets('G4 actual Today page date badge in both calendar systems', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (appearance, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      for (final system in CalendarDateSystem.values) {
        await tester.pumpWidget(
          _fixtureApp(
            theme: theme,
            completeOnboarding: true,
            child: RepaintBoundary(
              key: const ValueKey('g4-today-page'),
              child: CalendarDateSystemScope(
                system: system,
                child: TodayPage(
                  onProfile: () {},
                  onCalendar: () {},
                  onInsights: () {},
                  onPlanning: () {},
                  bottomPadding: 24,
                  clock: () => _fixtureToday,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final shortMonth = system == CalendarDateSystem.gregorian
            ? 'DEC'
            : 'DEY';
        expect(find.text(shortMonth), findsOneWidget);
        await expectLater(
          find.byKey(const ValueKey('g4-today-page')),
          matchesGoldenFile(
            'goldens/g4_today_${appearance}_${system.name}.png',
          ),
        );
      }
    }
  });

  testWidgets('G5 actual Today populated agenda and journal, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (appearance, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      final application = ApplicationSessions.create(
        clock: () => _fixtureToday,
        demoSettings: const DemoSettings(),
      );
      await application.scheduling.saveOccasion(
        Occasion(
          id: UuidV4.parse('00000000-0000-4000-8000-000000000801'),
          title: 'Anniversary gathering',
          date: LocalDate(2026, 12, 29),
        ),
      );
      for (final (id, title, day) in [
        ('00000000-0000-4000-8000-000000000811', 'Favorite coffee', 25),
        ('00000000-0000-4000-8000-000000000812', 'A thoughtful note', 24),
      ]) {
        final snapshot = ActivitySnapshot(
          activityName: title,
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [ActivityContextCode.anyTime],
          estimatedDurationMinutes: null,
          requiresPreparation: false,
        );
        application.recordedActions.append(
          RecordedAction(
            id: UuidV4.parse(id),
            occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, day, 9)),
            originalLocalDate: LocalDate(2026, 12, day),
            timeZoneId: TimeZoneId.parse('Asia/Tehran'),
            snapshot: snapshot,
            categoryCode: snapshot.categoryCode,
            origin: RecordedActionOrigin.selfInitiated,
          ),
        );
      }
      final agenda = AgendaSession(
        items: [
          AgendaItem(
            CalendarEvent(
              title: 'A quiet anniversary',
              date: _fixtureToday,
              category: CalendarCategory.occasion,
              source: 'Together occasions',
            ),
          ),
          AgendaItem(
            CalendarEvent(
              title: 'Dinner together',
              date: _fixtureToday,
              time: const TimeOfDay(hour: 19, minute: 0),
              endTime: const TimeOfDay(hour: 20, minute: 0),
              category: CalendarCategory.plan,
              source: 'Together plans',
              actionable: true,
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        _fixtureApp(
          theme: theme,
          completeOnboarding: true,
          child: RepaintBoundary(
            key: ValueKey('g5-today-populated-$appearance'),
            child: TodayPage(
              onProfile: () {},
              onCalendar: () {},
              onInsights: () {},
              onPlanning: () {},
              bottomPadding: 24,
              clock: application.clock,
              sessions: application,
              agendaSession: agenda,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A quiet anniversary'), findsOneWidget);
      expect(find.text('Dinner together'), findsOneWidget);
      await expectLater(
        find.byKey(ValueKey('g5-today-populated-$appearance')),
        matchesGoldenFile('goldens/g5_today_populated_$appearance.png'),
      );
      await tester.scrollUntilVisible(
        find.text('Favorite coffee'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Favorite coffee'), findsOneWidget);
      expect(find.text('A thoughtful note'), findsOneWidget);
      await expectLater(
        find.byKey(ValueKey('g5-today-populated-$appearance')),
        matchesGoldenFile('goldens/g5_today_journal_$appearance.png'),
      );
    }
  });
}

Widget _fixtureApp({
  required ThemeData theme,
  required Widget child,
  bool completeOnboarding = false,
}) => MaterialApp(
  theme: theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: ProviderScope(
    overrides: completeOnboarding
        ? [
            databasePersistenceGateProvider.overrideWithValue(false),
            onboardingSettingsStorageProvider.overrideWithValue(
              _CompletedOnboardingStorage(),
            ),
          ]
        : const [],
    child: Scaffold(
      body: ColoredBox(color: theme.scaffoldBackgroundColor, child: child),
    ),
  ),
);

final class _CompletedOnboardingStorage implements OnboardingSettingsStorage {
  @override
  Future<bool> readCompleted() async => true;

  @override
  Future<void> writeCompleted(bool completed) async {}
}

Widget _calendarPanel({
  required DateTime displayed,
  required CalendarDateSystem dateSystem,
  required bool yearView,
  bool populated = false,
}) => Builder(
  builder: (context) {
    final selected = DateTime(
      displayed.year,
      displayed.month,
      displayed.day + (yearView ? 14 : 14),
    );
    final events = yearView
        ? populated
              ? <CalendarYearEvent>[
                  (
                    date: DateTime(2026, 1, 15),
                    category: CalendarCategory.plan,
                  ),
                  (
                    date: DateTime(2026, 1, 15),
                    category: CalendarCategory.calendar,
                  ),
                  (
                    date: DateTime(2026, 2, 14),
                    category: CalendarCategory.occasion,
                  ),
                ]
              : <CalendarYearEvent>[]
        : <CalendarYearEvent>[
            (date: selected, category: CalendarCategory.calendar),
            (
              date: DateTime(selected.year, selected.month, selected.day + 5),
              category: CalendarCategory.plan,
            ),
          ];
    final locale = Localizations.localeOf(context).toString();
    final year = dateSystem.yearOf(displayed);
    final monthHeight = CalendarMonthView.reservedBodyHeight(
      context,
      displayed: displayed,
      dateSystem: dateSystem,
    );
    final yearHeight = CalendarYearView.reservedBodyHeight(
      context,
      width: constraintsWidth(context) - 40,
      year: year,
      dateSystem: dateSystem,
      events: events,
    );
    final bodyHeight = math.max(monthHeight, yearHeight);
    final monthTitle = formatDateInCalendar(
      displayed,
      system: dateSystem,
      locale: locale,
      style: CalendarDateFormatStyle.monthYear,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalendarModeControls(yearView: yearView, onYearViewChanged: (_) {}),
        const SizedBox(height: 12),
        CalendarUnifiedViewCard(
          yearView: yearView,
          periodTitle: yearView ? 'Year $year' : monthTitle,
          longestMonthTitle: monthTitle,
          showToday: true,
          onPrevious: () {},
          onNext: () {},
          onToday: () {},
          bodyHeight: bodyHeight,
          monthView: CalendarMonthView(
            displayed: displayed,
            selected: selected,
            events: events,
            today: _fixtureToday,
            dateSystem: dateSystem,
            bodyHeight: bodyHeight,
            onPick: (_) {},
            onMove: (_) {},
          ),
          yearContent: CalendarYearView(
            year: year,
            dateSystem: dateSystem,
            current: _fixtureToday,
            events: events,
            onPick: (_) {},
            bodyHeight: bodyHeight,
          ),
        ),
      ],
    );
  },
);

double constraintsWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width - 48;

Map<int, DateTime> _firstMonthsWithFiveAndSixWeeks(CalendarDateSystem system) {
  final months = <int, DateTime>{};
  final firstYear = system == CalendarDateSystem.gregorian ? 2020 : 1399;
  final lastYear = system == CalendarDateSystem.gregorian ? 2035 : 1414;
  for (var year = firstYear; year <= lastYear && months.length < 2; year++) {
    for (var month = 1; month <= 12 && months.length < 2; month++) {
      final first = system.firstDayOfMonth(year, month);
      final weeks =
          (calendarWeekdayOffset(first) +
              system.daysInMonth(year, month) +
              6) ~/
          7;
      if (weeks == 5 || weeks == 6) months.putIfAbsent(weeks, () => first);
    }
  }
  return months;
}
