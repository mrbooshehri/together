import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

Finder _day(DateTime date) =>
    find.byKey(ValueKey('CellContent-${date.year}-${date.month}-${date.day}'));

void _expectMonth({
  required String label,
  required DateTime first,
  required DateTime last,
  required int weeks,
}) {
  expect(find.text(label), findsOneWidget);
  final cells = find.byWidgetPredicate(
    (widget) =>
        widget.key is ValueKey<String> &&
        (widget.key! as ValueKey<String>).value.startsWith('CellContent-'),
  );
  expect(cells, findsNWidgets(weeks * 7), reason: '$label week rows');
  expect(_day(first), findsOneWidget, reason: '$label first visible day');
  expect(_day(last), findsOneWidget, reason: '$label last visible day');
  expect(_day(DateTime(2020, 1, 1)), findsNothing);
}

Future<void> _move(WidgetTester tester, IconData icon, [int count = 1]) async {
  for (var i = 0; i < count; i++) {
    await tester.ensureVisible(find.byIcon(icon));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  testWidgets('month pages retain their dates and correct week rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: CalendarPage(
          clock: () => DateTime(2026, 11, 15),
          onProfile: () {},
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    _expectMonth(
      label: 'November',
      first: DateTime(2026, 10, 26),
      last: DateTime(2026, 12, 6),
      weeks: 6,
    );
    await tester.drag(_day(DateTime(2026, 11, 15)), const Offset(-280, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    _expectMonth(
      label: 'December',
      first: DateTime(2026, 11, 30),
      last: DateTime(2027, 1, 3),
      weeks: 5,
    );
    await tester.drag(_day(DateTime(2026, 12, 15)), const Offset(280, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    _expectMonth(
      label: 'November',
      first: DateTime(2026, 10, 26),
      last: DateTime(2026, 12, 6),
      weeks: 6,
    );

    // Save the outer ListView offset before changing the calendar page.
    await tester.drag(
      find.byKey(const PageStorageKey('calendar')),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await _move(tester, Icons.chevron_right);
    _expectMonth(
      label: 'December',
      first: DateTime(2026, 11, 30),
      last: DateTime(2027, 1, 3),
      weeks: 5,
    );
    await _move(tester, Icons.chevron_left);
    _expectMonth(
      label: 'November',
      first: DateTime(2026, 10, 26),
      last: DateTime(2026, 12, 6),
      weeks: 6,
    );
    await _move(tester, Icons.chevron_right, 3);
    _expectMonth(
      label: 'February',
      first: DateTime(2027, 2, 1),
      last: DateTime(2027, 2, 28),
      weeks: 4,
    );
    expect(_day(DateTime(2027, 3, 1)), findsNothing);
    await _move(tester, Icons.chevron_right, 12);
    _expectMonth(
      label: 'February',
      first: DateTime(2028, 1, 31),
      last: DateTime(2028, 3, 5),
      weeks: 5,
    );
    expect(_day(DateTime(2028, 2, 29)), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Year'),
      -300,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('calendar')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    _expectMonth(
      label: 'February',
      first: DateTime(2028, 1, 31),
      last: DateTime(2028, 3, 5),
      weeks: 5,
    );
    await tester.ensureVisible(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    _expectMonth(
      label: 'March',
      first: DateTime(2028, 2, 28),
      last: DateTime(2028, 4, 2),
      weeks: 5,
    );
  });

  testWidgets(
    'destination switching retains the calendar and its scroll offset',
    (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const TogetherApp(
          authenticationPlatform: const TestAuthenticationPlatform(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      final list = find.byKey(const PageStorageKey('calendar'));
      final scrollable = find
          .descendant(of: list, matching: find.byType(Scrollable))
          .first;
      await tester.dragFrom(const Offset(30, 500), const Offset(0, -300));
      await tester.pumpAndSettle();
      final before = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(before, greaterThan(0));
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.state<ScrollableState>(scrollable).position.pixels, before);
      final today = DateTime.now();
      expect(_day(DateTime(today.year, today.month, 1)), findsOneWidget);
    },
  );

  testWidgets('outer calendar scroll offset restores after recreation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bucket = PageStorageBucket();
    var showCalendar = true;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        home: PageStorage(
          bucket: bucket,
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                TextButton(
                  onPressed: () => setState(() => showCalendar = !showCalendar),
                  child: const Text('Toggle calendar'),
                ),
                Expanded(
                  child: showCalendar
                      ? CalendarPage(
                          clock: () => DateTime(2026, 11, 15),
                          onProfile: () {},
                          bottomPadding: 24,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    final list = find.byKey(const PageStorageKey('calendar'));
    final scrollable = find
        .descendant(of: list, matching: find.byType(Scrollable))
        .first;
    await tester.dragFrom(const Offset(30, 500), const Offset(0, -300));
    await tester.pumpAndSettle();
    final before = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(before, greaterThan(0));
    await tester.tap(find.text('Toggle calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toggle calendar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.state<ScrollableState>(scrollable).position.pixels, before);
    _expectMonth(
      label: 'November',
      first: DateTime(2026, 10, 26),
      last: DateTime(2026, 12, 6),
      weeks: 6,
    );
  });
}
