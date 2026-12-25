import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/features/calendar/calendar_components.dart';
import 'package:together/features/agenda/agenda_data.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

Widget _calendar({
  required double textScale,
  double width = 320,
  void Function(DateTime, AgendaSession?)? onAgenda,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: Size(width, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TogetherTheme.light(),
      home: CalendarPage(
        clock: () => DateTime(2026, 6, 15),
        onProfile: () {},
        bottomPadding: 24,
        onAgenda: onAgenda,
      ),
    ),
  );
}

void main() {
  testWidgets('selecting an empty month date opens its matching Agenda', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    DateTime? openedDate;
    AgendaSession? openedSession;
    await tester.pumpWidget(
      _calendar(
        textScale: 1,
        width: 390,
        onAgenda: (date, session) {
          openedDate = date;
          openedSession = session;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();

    expect(DateUtils.isSameDay(openedDate, DateTime(2026, 6, 20)), isTrue);
    expect(openedSession, isNotNull);
    expect(openedSession!.items, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calendar shows reconciled event preparation reminders', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    final occasion = Occasion(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000101'),
      title: 'Synthetic anniversary',
      date: LocalDate(2026, 6, 24),
      time: LocalTime(10, 0),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    );
    final reminder = ReminderDefinition(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000102'),
      title: 'Prepare for anniversary',
      trigger: EventReminderTrigger(
        occasionId: occasion.id,
        stages: [ReminderTriggerStage(id: 'one_day', offsetMinutes: -1440)],
      ),
      recurrence: ReminderRecurrenceRule.once(date: occasion.date),
      createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000),
      modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000),
    );
    await app.scheduling.saveOccasion(occasion);
    await app.scheduling.saveReminder(reminder);
    app.scheduling.reconcileOccurrenceWindow(
      startInclusive: LocalDate(2026, 6, 15),
      endInclusive: LocalDate(2027, 6, 16),
      cycleConsentGranted: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: TogetherTheme.light(),
            home: CalendarPage(
              clock: app.clock,
              onProfile: () {},
              bottomPadding: 24,
              sessions: app,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(CalendarFilterChips),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final remindersFilter = find.byKey(
      const ValueKey('calendar-filter-Reminders'),
    );
    await tester.ensureVisible(remindersFilter);
    await tester.tap(remindersFilter);
    await tester.pumpAndSettle();

    expect(find.text('Prepare for anniversary'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'production Calendar Month mode renders at normal and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(_calendar(textScale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Month mode at $scale');
        expect(find.byType(CalendarPage), findsOneWidget);
        expect(find.text('Month'), findsOneWidget);
        if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
          expect(find.text('Dinner together'), findsNothing);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('production Calendar Year tiles avoid fixed-height overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (width, scale) in [(320.0, 1.0), (390.0, 2.0)]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(_calendar(textScale: scale, width: width));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Month before Year at $scale',
      );
      final year = find.text('Year');
      await tester.scrollUntilVisible(
        year,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(year);
      await tester.pumpAndSettle();
      // Keep the guard strict so fixed-height tile regressions remain visible.
      expect(tester.takeException(), isNull, reason: 'Year mode at $scale');
      expect(find.text('Year'), findsOneWidget);
      expect(find.text('January'), findsOneWidget);
      expect(find.text('December'), findsOneWidget);
      if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
        expect(find.text('Dinner together'), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
