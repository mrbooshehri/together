import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'restores the Jalali choice and displays the same selected date',
    (tester) async {
      final storage = _MemoryCalendarDateSystemStorage(value: 'jalali');
      await tester.pumpWidget(_app(storage));
      await tester.pumpAndSettle();

      expect(find.text('Jalali'), findsOneWidget);
      expect(find.text('1405'), findsOneWidget);
      expect(find.text('Farvardin'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('calendar-jalali-day-1405-1-1')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('changes and restores the non-sensitive display preference', (
    tester,
  ) async {
    final storage = _MemoryCalendarDateSystemStorage();
    await tester.pumpWidget(_app(storage));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('calendar-settings')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('calendar-date-system-selector')),
        matching: find.text('Jalali'),
      ),
    );
    await tester.pumpAndSettle();

    expect(storage.value, 'jalali');
    expect(find.text('Farvardin'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(storage));
    await tester.pumpAndSettle();

    expect(find.text('1405'), findsOneWidget);
    expect(find.text('Farvardin'), findsOneWidget);
  });

  testWidgets('storage failures leave Gregorian Calendar usable', (
    tester,
  ) async {
    final storage = _MemoryCalendarDateSystemStorage(
      readError: StateError('read failed'),
      writeError: StateError('write failed'),
    );
    await tester.pumpWidget(_app(storage));
    await tester.pumpAndSettle();

    expect(find.text('March'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('calendar-settings')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('calendar-date-system-selector')),
        matching: find.text('Jalali'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Farvardin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(CalendarDateSystemStorage storage) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: TogetherTheme.light(),
  home: CalendarPage(
    clock: () => DateTime(2026, 3, 21),
    onProfile: () {},
    bottomPadding: 24,
    calendarDateSystemStorage: storage,
  ),
);

class _MemoryCalendarDateSystemStorage implements CalendarDateSystemStorage {
  _MemoryCalendarDateSystemStorage({
    this.value,
    this.readError,
    this.writeError,
  });

  String? value;
  final Object? readError;
  final Object? writeError;

  @override
  Future<String?> readCalendarDateSystem() async {
    if (readError case final error?) throw error;
    return value;
  }

  @override
  Future<void> writeCalendarDateSystem(String value) async {
    if (writeError case final error?) throw error;
    this.value = value;
  }
}
