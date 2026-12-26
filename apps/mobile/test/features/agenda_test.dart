import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/main.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/features/agenda/agenda_data.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/calendar/calendar_fixtures.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_event_details.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/agenda/agenda_page.dart';

void main() {
  testWidgets('Today opens agenda and back returns to Today', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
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
    await tester.ensureVisible(find.text('View agenda'));
    await tester.tap(find.text('View agenda'));
    await tester.pumpAndSettle();
    expect(find.byType(AgendaPage), findsOneWidget);
    expect(find.text('Your day.'), findsOneWidget);
    if (DemoConfiguration.today) {
      expect(find.text('Personal appointment'), findsOneWidget);
      expect(find.text('Nothing scheduled for this day.'), findsNothing);
    } else {
      expect(find.text('Personal appointment'), findsNothing);
      expect(find.text('Nothing scheduled for this day.'), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(AgendaPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Monday-first weekly card keeps a historical week and Today resets it',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: AgendaPage(
            initialDate: DateTime(2026, 12, 30),
            clock: () => DateTime(2026, 11, 30),
            onBack: () {},
            onProfile: () {},
            bottomPadding: 100,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      expect(find.text('Wednesday'), findsOneWidget);
      expect(find.text('December 30, 2026'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('agenda-date-2027-01-03')),
        findsOneWidget,
      );
      expect(find.byTooltip('Previous week'), findsOneWidget);
      expect(find.byTooltip('Go to today'), findsOneWidget);
      await tester.tap(find.byTooltip('Go to today'));
      await tester.pumpAndSettle();
      expect(find.text('Monday'), findsOneWidget);
      expect(find.text('November 30, 2026'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('agenda-date-2026-12-06')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'date selection keeps the rolling window and empty days hide progress',
    (tester) async {
      final today = DateTime(2026, 11, 30);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AgendaPage(
            initialDate: DateTime(2026, 12, 1),
            clock: () => today,
            items: demoAgenda(today),
            onBack: () {},
            onProfile: () {},
            bottomPadding: 100,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      expect(
        find.byKey(const ValueKey('agenda-date-2026-11-30')),
        findsOneWidget,
      );
      expect(find.text('December 1, 2026'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('agenda-completion-progress')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('agenda-date-2026-12-02')));
      await tester.pumpAndSettle();
      expect(find.text('December 2, 2026'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('agenda-date-2026-11-30')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final use24 in [false, true]) {
    testWidgets('system time format and equal strip tiles, 24h=$use24', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final date = DateTime(2026, 11, 30);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24),
            child: child!,
          ),
          home: AgendaPage(
            initialDate: date,
            clock: () => date,
            items: demoAgenda(date),
            onBack: () {},
            onProfile: () {},
            bottomPadding: 100,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      expect(
        find.text(use24 ? 'Before 12:00' : 'Before 12 PM'),
        findsOneWidget,
      );
      expect(
        find.text(use24 ? '12:00 – 18:00' : '12 PM – 6 PM'),
        findsOneWidget,
      );
      expect(find.text(use24 ? 'After 18:00' : 'After 6 PM'), findsOneWidget);
      expect(find.text(use24 ? '19:00' : '7:00 PM'), findsOneWidget);
      expect(find.byTooltip('Go to today'), findsNothing);
      final sizes = [
        for (var i = 0; i < 7; i++)
          tester.getSize(
            find.byKey(
              ValueKey(
                'agenda-date-2026-12-0$i'.replaceFirst(
                  '2026-12-00',
                  '2026-11-30',
                ),
              ),
            ),
          ),
      ];
      expect(sizes.toSet().length, 1);
      final firstDateCell = tester.getRect(
        find.byKey(const ValueKey('agenda-date-2026-11-30')),
      );
      final secondDateCell = tester.getRect(
        find.byKey(const ValueKey('agenda-date-2026-12-01')),
      );
      expect(secondDateCell.left - firstDateCell.right, 4);
      expect(find.byTooltip('Previous week'), findsOneWidget);
      expect(find.byTooltip('Next week'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Agenda Today action appears only off the current day', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 24);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AgendaPage(
          initialDate: today,
          clock: () => today,
          items: const [],
          onBack: () {},
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('agenda-date-2026-12-25')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsOneWidget);
    await tester.tap(find.byTooltip('Go to today'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('weekly navigation moves seven days and keeps selected weekday', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 25);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AgendaPage(
          initialDate: today,
          clock: () => today,
          items: const [],
          onBack: () {},
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Friday'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(
      tester.getSize(
        find.byKey(const ValueKey('agenda-period-navigation-capsule')),
      ),
      const Size(96, 32),
    );

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('Friday'), findsOneWidget);
    expect(find.text('January 1, 2027'), findsOneWidget);
    expect(find.text('Dec 28 – Jan 3\n2026–2027'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsOneWidget);
    expect(
      tester.getSize(
        find.byKey(const ValueKey('agenda-period-navigation-capsule')),
      ),
      const Size(144, 32),
    );

    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();
    expect(find.text('December 25, 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cross-year week keeps range and navigator on one header row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final day = DateTime(2026, 12, 31);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AgendaPage(
          initialDate: day,
          clock: () => day,
          items: const [],
          onBack: () {},
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final label = find.byKey(const ValueKey('agenda-week-range-label'));
    final navigator = find.byKey(
      const ValueKey('agenda-period-navigation-slot'),
    );
    expect(find.text('Dec 28 – Jan 3\n2026–2027'), findsOneWidget);
    expect(
      tester.getTopLeft(label).dy,
      lessThan(tester.getTopLeft(navigator).dy + 8),
    );
    expect(
      tester.getBottomLeft(label).dy,
      greaterThan(tester.getTopLeft(navigator).dy),
    );
    final semantics = tester.getSemantics(
      find.byKey(const ValueKey('agenda-week-range-semantics')),
    );
    expect(semantics.label, contains('December 28, 2026'));
    expect(semantics.label, contains('January 3, 2027'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cross-year range reflows only for width and text constraints', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const sizes = [320.0, 360.0, 393.0, 430.0, 600.0];
    for (final (width, scale) in [
      for (final width in sizes) (width, 1.0),
      for (final width in sizes) (width, 2.0),
    ]) {
      tester.view.physicalSize = Size(width, 900);
      final day = DateTime(2026, 12, 31);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: AgendaPage(
            initialDate: day,
            clock: () => day,
            items: const [],
            onBack: () {},
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final label = find.byKey(const ValueKey('agenda-week-range-label'));
      final navigator = find.byKey(
        const ValueKey('agenda-period-navigation-slot'),
      );
      final labelRect = tester.getRect(label);
      final navigatorRect = tester.getRect(navigator);
      final availableCardWidth = width - 80;
      final staysInline = availableCardWidth >= 144 + 8 + (112 * scale);
      if (staysInline) {
        expect(
          (labelRect.center.dy - navigatorRect.center.dy).abs(),
          lessThanOrEqualTo(24),
          reason: '$width dp at ${scale}x keeps the date range beside nav.',
        );
      } else {
        expect(
          navigatorRect.top,
          greaterThanOrEqualTo(labelRect.bottom),
          reason: '$width dp at ${scale}x stacks only under real pressure.',
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Jalali weekly range and selected day use the same local week', (
    tester,
  ) async {
    final deyFourth = DateTime(2026, 12, 25);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CalendarDateSystemScope(
          system: CalendarDateSystem.jalali,
          child: AgendaPage(
            initialDate: deyFourth,
            clock: () => deyFourth,
            items: const [],
            onBack: () {},
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(DateTime(2026, 12, 25).weekday, DateTime.friday);
    expect(find.text('30 Azar – 6 Dey\n1405'), findsOneWidget);
    expect(find.textContaining('4 Dey 1405'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('agenda-date-2026-12-25')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('weekly card fits compact width and large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final day = DateTime(2026, 12, 25);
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
        home: AgendaPage(
          initialDate: day,
          clock: () => day,
          items: const [],
          onBack: () {},
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agenda-week-card')), findsOneWidget);
    for (var index = 0; index < 7; index++) {
      expect(
        find.byKey(
          ValueKey(
            'agenda-date-${DateFormat('yyyy-MM-dd').format(DateTime(2026, 12, 21 + index))}',
          ),
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Agenda follows today across midnight and preserves history', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 24, 23, 59, 59);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AgendaPage(
          initialDate: DateTime(2026, 12, 24),
          clock: () => now,
          items: const [],
          onBack: () {},
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('December 24, 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('agenda-date-2026-12-25')));
    await tester.pumpAndSettle();
    expect(find.text('December 25, 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsOneWidget);

    now = DateTime(2026, 12, 25, 0, 0, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('December 25, 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);

    now = DateTime(2026, 12, 26, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('December 25, 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsOneWidget);
    await tester.tap(find.byTooltip('Go to today'));
    await tester.pumpAndSettle();
    expect(find.text('December 26, 2026'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'groups chronological activities and completes only actionable items',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final date = DateTime(2026, 11, 30);
      AgendaItem item(
        String title,
        TimeOfDay? time, {
        bool external = false,
        bool flexible = false,
      }) => AgendaItem(
        CalendarEvent(
          title: title,
          date: date,
          category: CalendarCategory.plan,
          source: external ? 'Example external' : 'Together activities',
          time: time,
        ),
        flexible: flexible,
      );
      final items = [
        item('Evening event', const TimeOfDay(hour: 18, minute: 0)),
        item('Noon', const TimeOfDay(hour: 12, minute: 0)),
        item(
          'Morning event',
          const TimeOfDay(hour: 11, minute: 59),
          external: true,
        ),
        item('All day example', null),
        item('Flexible example', null, flexible: true),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AgendaPage(
            initialDate: date,
            items: items,
            onBack: () {},
            onProfile: () {},
            bottomPadding: 100,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      expect(agendaForDay(items, date).map((x) => x.event.title).toList(), [
        'All day example',
        'Morning event',
        'Noon',
        'Evening event',
        'Flexible example',
      ]);
      expect(find.text('5 scheduled events'), findsOneWidget);
      expect(find.text('All day'), findsOneWidget);
      expect(find.text('0 of 4 completed'), findsOneWidget);
      expect(find.byTooltip('Complete Morning event'), findsNothing);
      await tester.tap(find.byTooltip('Complete All day example'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 4 completed'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byKey(const ValueKey('agenda-completion-progress')),
            )
            .value,
        .25,
      );
      expect(find.byType(CalendarEventDetails), findsNothing);
      await tester.tap(find.byTooltip('Mark All day example incomplete'));
      await tester.pumpAndSettle();
      expect(find.text('0 of 4 completed'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byKey(const ValueKey('agenda-completion-progress')),
            )
            .value,
        0,
      );
      await tester.tap(find.text('All day example'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarEventDetails), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Flexible example'));
      await tester.tap(find.text('Flexible example'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(CalendarEventDetails),
          matching: find.text('Flexible'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(CalendarEventDetails),
          matching: find.text('All day'),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
  if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
    testWidgets(
      'Calendar daily sheet opens agenda and back preserves Calendar',
      (tester) async {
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
        final now = DateTime.now();
        await tester.tap(
          find.byKey(
            ValueKey('CellContent-${now.year}-${now.month}-${now.day}'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open agenda'));
        await tester.pumpAndSettle();
        expect(find.byType(AgendaPage), findsOneWidget);
        expect(
          tester.widget<AgendaPage>(find.byType(AgendaPage)).initialDate.day,
          now.day,
        );
        await tester.ensureVisible(find.text('Personal appointment'));
        await tester.tap(find.text('Personal appointment'));
        await tester.pumpAndSettle();
        expect(find.byType(CalendarEventDetails), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(CalendarEventDetails), findsNothing);
        expect(find.byType(AgendaPage), findsOneWidget);
        tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(AgendaPage),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position
            .jumpTo(0);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.byType(AgendaPage), findsNothing);
        expect(find.text('Month'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final dark in [false, true]) {
        testWidgets('agenda layout $width at $scale dark=$dark', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final date = DateTime(2026, 11, 30);
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: AgendaPage(
                initialDate: date,
                items: demoAgenda(date),
                onBack: () {},
                onProfile: () {},
                bottomPadding: 170,
              ),
            ),
          );
          await tester.pumpAndSettle();
          await enterTestApplication(tester);
          await tester.pumpAndSettle();
          expect(find.text('Your day.'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
