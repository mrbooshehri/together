import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets(
    'Jalali Month and Year selection open the same canonical synthetic records',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final date = DateTime(2026, 3, 21);
      final storage = _MemoryCalendarDateSystemStorage();
      final application = ApplicationSessions.create(
        clock: () => DateTime(2026, 3, 21, 9),
        demoSettings: const DemoSettings(),
      );
      final occasionId = UuidV4.parse('00000000-0000-4000-8000-000000000501');
      final planId = UuidV4.parse('00000000-0000-4000-8000-000000000502');
      final instant = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);
      await application.scheduling.saveOccasion(
        Occasion(
          id: occasionId,
          title: 'Synthetic Nowruz occasion',
          date: LocalDate(2026, 3, 21),
        ),
      );
      await application.scheduling.savePlanAggregate(
        plan: MomentPlan(
          id: planId,
          title: 'Synthetic Nowruz plan',
          planType: PlanType.simple,
          scheduleAnchor: PlanScheduleAnchor.standalone(
            date: LocalDate(2026, 3, 21),
          ),
          status: MomentPlanStatus.planned,
          createdAt: instant,
          modifiedAt: instant,
        ),
        steps: const [],
        dependencies: const [],
      );

      DateTime? agendaDate;
      List<String> agendaIds = const [];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: TogetherTheme.light(),
            home: CalendarPage(
              clock: () => date,
              onProfile: () {},
              bottomPadding: 24,
              sessions: application,
              calendarDateSystemStorage: storage,
              onAgenda: (opened, session) {
                agendaDate = opened;
                agendaIds =
                    session?.items.map((item) => item.id).toList() ?? [];
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('calendar-settings')));
      await tester.pumpAndSettle();
      await tester.tap(_dateSystemSegment('Jalali'));
      await tester.pumpAndSettle();
      expect(find.text('Farvardin'), findsOneWidget);

      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text('Esfand'), findsOneWidget);
      expect(find.text('1404'), findsOneWidget);
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('Farvardin'), findsOneWidget);
      expect(find.text('1405'), findsOneWidget);

      final nowruz = find.byKey(const ValueKey('calendar-jalali-day-1405-1-1'));
      await tester.ensureVisible(nowruz);
      await tester.tap(nowruz);
      await tester.pumpAndSettle();
      _expectCanonicalAgenda(agendaDate, agendaIds, date, occasionId, planId);

      await tester.drag(
        find.byKey(const PageStorageKey('calendar')),
        const Offset(0, 600),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calendar-settings')));
      await tester.pumpAndSettle();
      await tester.tap(_dateSystemSegment('Gregorian'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Year'));
      expect(find.text('March'), findsOneWidget);
      final month = tester.widget<TableCalendar<void>>(
        find.byType(TableCalendar<void>),
      );
      expect(month.selectedDayPredicate!(date), isTrue);
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('calendar-settings')));
      await tester.pumpAndSettle();
      await tester.tap(_dateSystemSegment('Jalali'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Previous year'));
      await tester.pumpAndSettle();
      expect(find.text('1404'), findsOneWidget);
      await tester.tap(find.byTooltip('Next year'));
      await tester.pumpAndSettle();
      expect(find.text('1405'), findsOneWidget);

      final yearMonth = find.byKey(
        const ValueKey('calendar-year-month-1405-1'),
      );
      await tester.ensureVisible(yearMonth);
      await tester.tap(yearMonth);
      await tester.pumpAndSettle();
      _expectCanonicalAgenda(agendaDate, agendaIds, date, occasionId, planId);
      expect(storage.value, 'jalali');
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _dateSystemSegment(String label) => find.descendant(
  of: find.byKey(const ValueKey('calendar-date-system-selector')),
  matching: find.text(label),
);

void _expectCanonicalAgenda(
  DateTime? actualDate,
  List<String> ids,
  DateTime expectedDate,
  UuidV4 occasionId,
  UuidV4 planId,
) {
  expect(DateUtils.isSameDay(actualDate, expectedDate), isTrue);
  expect(ids, contains('occasion:${occasionId.value}'));
  expect(ids, contains('plan:${planId.value}'));
}

class _MemoryCalendarDateSystemStorage implements CalendarDateSystemStorage {
  String? value;

  @override
  Future<String?> readCalendarDateSystem() async => value;

  @override
  Future<void> writeCalendarDateSystem(String value) async {
    this.value = value;
  }
}
