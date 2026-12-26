import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/design_system/components/date_time_controls.dart';
import 'package:together/design_system/theme/together_theme.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/agenda/agenda_page.dart';
import 'package:together/features/today/today_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  test(
    'global calendar preference restores and persists the existing value',
    () async {
      final storage = _MemoryCalendarDateSystemStorage(value: 'jalali');
      final container = ProviderContainer(
        overrides: [
          calendarDateSystemStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      await container.read(calendarDateSystemProvider.notifier).restore();
      expect(
        container.read(calendarDateSystemProvider),
        CalendarDateSystem.jalali,
      );

      container
          .read(calendarDateSystemProvider.notifier)
          .setSystem(CalendarDateSystem.gregorian);
      await container.read(calendarDateSystemProvider.notifier).flushWrites();
      expect(storage.value, 'gregorian');
    },
  );

  testWidgets(
    'date picker follows Jalali month boundaries and returns canonical day',
    (tester) async {
      DateTime? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: CalendarDateSystemScope(
            system: CalendarDateSystem.jalali,
            child: Scaffold(
              body: Builder(
                builder: (context) => TogetherDateField(
                  label: 'Date',
                  value: null,
                  placeholder: 'Choose a date',
                  selectedDate: DateTime(2026, 3, 21),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035, 12, 31),
                  onDateSelected: (date) => selected = date,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1 Farvardin 1405'));
      await tester.pumpAndSettle();
      expect(find.text('Farvardin 1405'), findsOneWidget);

      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      expect(selected, DateTime(2026, 3, 22));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Today date tile follows the global Jalali preference', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CalendarDateSystemScope(
            system: CalendarDateSystem.jalali,
            child: TodayPage(
              onProfile: () {},
              onCalendar: () {},
              onInsights: () {},
              onPlanning: () {},
              bottomPadding: 24,
              clock: () => DateTime(2026, 12, 24),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.text('DEY'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today uses a one-line localized short Gregorian month badge', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CalendarDateSystemScope(
            system: CalendarDateSystem.gregorian,
            child: TodayPage(
              onProfile: () {},
              onCalendar: () {},
              onInsights: () {},
              onPlanning: () {},
              bottomPadding: 24,
              clock: () => DateTime(2026, 12, 24),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final abbreviatedMonth = tester.widget<Text>(
      find.byKey(const ValueKey('today-date-month-abbreviation')),
    );
    expect(abbreviatedMonth.data, 'DEC');
    expect(abbreviatedMonth.maxLines, 1);
    expect(abbreviatedMonth.softWrap, isFalse);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('today-date-tile'))).label,
      contains('December'),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Agenda date cells follow the global Jalali preference', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CalendarDateSystemScope(
          system: CalendarDateSystem.jalali,
          child: AgendaPage(
            initialDate: DateTime(2026, 3, 21),
            onBack: () {},
            onProfile: () {},
            bottomPadding: 24,
            clock: () => DateTime(2026, 3, 21),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 Farvardin 1405'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryCalendarDateSystemStorage implements CalendarDateSystemStorage {
  _MemoryCalendarDateSystemStorage({this.value});

  String? value;

  @override
  Future<String?> readCalendarDateSystem() async => value;

  @override
  Future<void> writeCalendarDateSystem(String next) async => value = next;
}
