import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

void main() {
  testWidgets('date field opens provisional picker and clear is separate', (
    tester,
  ) async {
    DateTime? value = DateTime(2026, 12, 4);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: TogetherDateField(
              label: 'Date',
              value: null,
              selectedDate: value,
              placeholder: 'Choose date',
              firstDate: DateTime(2026, 12, 1),
              lastDate: DateTime(2026, 12, 31),
              showShortcuts: true,
              onPressed: null,
              onDateSelected: (date) => setState(() => value = date),
              onClear: () => setState(() => value = null),
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('Clear date'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear date'));
    await tester.pumpAndSettle();
    expect(value, isNull);
    await tester.tap(find.text('Choose date'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('together-calendar-swipe-area')),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(value, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'date range applies both endpoints together and permits same day',
    (tester) async {
      TogetherDateRange? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showTogetherDateRangePicker(
                    context: context,
                    initialRange: const TogetherDateRange(),
                    firstDate: DateTime(2026, 12, 1),
                    lastDate: DateTime(2026, 12, 31),
                    currentDate: DateTime(2026, 12, 2),
                  );
                },
                child: const Text('Open range'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open range'));
      await tester.pumpAndSettle();
      expect(result, isNull);
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('End'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result?.start, DateTime(2026, 12, 5));
      expect(result?.end, DateTime(2026, 12, 5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('range cancellation leaves previous committed range untouched', (
    tester,
  ) async {
    final committed = TogetherDateRange(
      start: DateTime(2026, 12, 3),
      end: DateTime(2026, 12, 8),
    );
    TogetherDateRange? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDateRangePicker(
                  context: context,
                  initialRange: committed,
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                );
              },
              child: const Text('Open range'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open range'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('range field clears the optional range without nested actions', (
    tester,
  ) async {
    TogetherDateRange? value = TogetherDateRange(
      start: DateTime(2026, 12, 3),
      end: DateTime(2026, 12, 8),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: TogetherDateRangeField(
              label: 'Date range',
              value: value ?? const TogetherDateRange(),
              placeholder: 'Choose a range',
              firstDate: DateTime(2026, 12, 1),
              lastDate: DateTime(2026, 12, 31),
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('Clear dates'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear dates'));
    await tester.pumpAndSettle();
    expect(value, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing range start clears an earlier end and prevents apply', (
    tester,
  ) async {
    TogetherDateRange? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDateRangePicker(
                  context: context,
                  initialRange: TogetherDateRange(
                    start: DateTime(2026, 12, 3),
                    end: DateTime(2026, 12, 10),
                  ),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                );
              },
              child: const Text('Open range'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open range'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12').last);
    await tester.pumpAndSettle();
    final apply = find.text('Apply');
    expect(
      tester
          .widget<TogetherButton>(
            find
                .ancestor(of: apply, matching: find.byType(TogetherButton))
                .first,
          )
          .onPressed,
      isNull,
    );
    expect(result, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('time picker retains exact minutes and supports 12 hour format', (
    tester,
  ) async {
    TimeOfDay? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 21, minute: 32),
                  formatPreference: TogetherTimeFormatPreference.twelveHour,
                  initialPrecision: TogetherTimePrecision.exact,
                );
              },
              child: const Text('Open time'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open time'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PM'), findsWidgets);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 21, minute: 32));
    expect(tester.takeException(), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exact time input validates and applies minute precision', (
    tester,
  ) async {
    TimeOfDay? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 30),
                  formatPreference: TogetherTimeFormatPreference.twentyFourHour,
                );
              },
              child: const Text('Open exact'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open exact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exact'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('exact-time-hour')), '09');
    await tester.enterText(
      find.byKey(const ValueKey('exact-time-minute')),
      '32',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 9, minute: 32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('non-five-minute values stay exact instead of being rounded', (
    tester,
  ) async {
    TimeOfDay? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 32),
                  formatPreference: TogetherTimeFormatPreference.twentyFourHour,
                );
              },
              child: const Text('Open five-minute time'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open five-minute time'));
    await tester.pumpAndSettle();
    expect(find.text('09:32'), findsOneWidget);
    expect(find.text('Exact'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('exact time keyboard keeps footer reachable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTogetherTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 9, minute: 30),
                formatPreference: TogetherTimeFormatPreference.twentyFourHour,
              ),
              child: const Text('Open keyboard time'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open keyboard time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exact'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exact-time-hour')));
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
    expect(tester.getBottomLeft(find.text('Select')).dy, lessThan(800));
    expect(tester.takeException(), isNull);
  });

  testWidgets('interval preserves null and midnight as distinct values', (
    tester,
  ) async {
    TogetherTimeInterval? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimeIntervalPicker(
                  context: context,
                  initialValue: const TogetherTimeInterval(
                    start: TimeOfDay(hour: 0, minute: 0),
                    end: null,
                  ),
                );
              },
              child: const Text('Open interval'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open interval'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(
      const TogetherTimeInterval(start: TimeOfDay(hour: 0, minute: 0)).start,
      isNotNull,
    );
    expect(const TogetherTimeInterval().start, isNull);
  });

  testWidgets('interval uses one wheel sheet and preserves endpoint values', (
    tester,
  ) async {
    TogetherTimeInterval? result;
    const initial = TogetherTimeInterval(
      start: TimeOfDay(hour: 9, minute: 30),
      end: TimeOfDay(hour: 10, minute: 0),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimeIntervalPicker(
                  context: context,
                  initialValue: initial,
                  formatPreference: TogetherTimeFormatPreference.twentyFourHour,
                );
              },
              child: const Text('Open interval'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open interval'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shared-time-wheel')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('together-time-wheel-selection-band')),
      findsOneWidget,
    );
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('Exact'), findsOneWidget);
    await tester.tap(find.text('End time'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shared-time-wheel')), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result?.start, initial.start);
    expect(result?.end, initial.end);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'range band joins date cells and continues across a week in LTR',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTogetherDateRangePicker(
                  context: context,
                  initialRange: TogetherDateRange(
                    start: DateTime(2026, 12, 4),
                    end: DateTime(2026, 12, 8),
                  ),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                ),
                child: const Text('Open range'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open range'));
      await tester.pumpAndSettle();
      final startBand = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-4')),
      );
      final sameWeekInterior = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-5')),
      );
      final nextWeekInterior = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-6')),
      );
      final endBand = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-8')),
      );
      expect(startBand.right, closeTo(sameWeekInterior.left, 0.1));
      final firstWeek = tester.getRect(
        find.byKey(const ValueKey('together-calendar-week-0')),
      );
      final secondWeek = tester.getRect(
        find.byKey(const ValueKey('together-calendar-week-1')),
      );
      expect(startBand.left, lessThan(firstWeek.right));
      expect(sameWeekInterior.right, closeTo(firstWeek.right, 0.1));
      expect(sameWeekInterior.right, closeTo(firstWeek.right, 0.1));
      expect(nextWeekInterior.left, closeTo(secondWeek.left, 0.1));
      final nextWeekNeighbor = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-7')),
      );
      expect(nextWeekInterior.right, closeTo(nextWeekNeighbor.left, 0.1));
      expect(nextWeekNeighbor.right, closeTo(endBand.left, 0.1));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('range band mirrors in RTL and same-day keeps only sage marker', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTogetherDateRangePicker(
                  context: context,
                  initialRange: TogetherDateRange(
                    start: DateTime(2026, 12, 4),
                    end: DateTime(2026, 12, 8),
                  ),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                ),
                child: const Text('Open RTL range'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open RTL range'));
    await tester.pumpAndSettle();
    final startBand = tester.getRect(
      find.byKey(const ValueKey('together-range-band-2026-12-4')),
    );
    final sameWeekInterior = tester.getRect(
      find.byKey(const ValueKey('together-range-band-2026-12-5')),
    );
    final firstWeek = tester.getRect(
      find.byKey(const ValueKey('together-calendar-week-0')),
    );
    final secondWeek = tester.getRect(
      find.byKey(const ValueKey('together-calendar-week-1')),
    );
    expect(startBand.left, closeTo(sameWeekInterior.right, 0.1));
    expect(sameWeekInterior.left, closeTo(firstWeek.left, 0.1));
    final nextWeekInterior = tester.getRect(
      find.byKey(const ValueKey('together-range-band-2026-12-6')),
    );
    expect(nextWeekInterior.right, closeTo(secondWeek.right, 0.1));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTogetherDateRangePicker(
                context: context,
                initialRange: TogetherDateRange(
                  start: DateTime(2026, 12, 8),
                  end: DateTime(2026, 12, 8),
                ),
                firstDate: DateTime(2026, 12, 1),
                lastDate: DateTime(2026, 12, 31),
              ),
              child: const Text('Open same-day range'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open same-day range'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('together-range-band-2026-12-8')),
      findsNothing,
    );
    expect(find.text('8'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('12-hour exact entry uses numeric fields and explicit AM/PM', (
    tester,
  ) async {
    TimeOfDay? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 5),
                  formatPreference: TogetherTimeFormatPreference.twelveHour,
                  initialPrecision: TogetherTimePrecision.exact,
                );
              },
              child: const Text('Open exact period'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open exact period'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exact-time-hour')), findsOneWidget);
    expect(find.byKey(const ValueKey('exact-time-minute')), findsOneWidget);
    expect(find.text('AM'), findsOneWidget);
    expect(find.text('PM'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('exact-time-hour')), '9');
    await tester.enterText(
      find.byKey(const ValueKey('exact-time-minute')),
      '32',
    );
    await tester.tap(find.text('PM'));
    await tester.pumpAndSettle();
    expect(find.text('9:32 PM'), findsOneWidget);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 21, minute: 32));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '24-hour exact entry omits AM/PM and precision switch does not round',
    (tester) async {
      TimeOfDay? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showTogetherTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 9, minute: 32),
                    formatPreference:
                        TogetherTimeFormatPreference.twentyFourHour,
                  );
                },
                child: const Text('Open non-step time'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open non-step time'));
      await tester.pumpAndSettle();
      expect(find.text('Exact'), findsOneWidget);
      expect(find.text('AM'), findsNothing);
      expect(find.text('PM'), findsNothing);
      expect(find.text('09:32'), findsOneWidget);
      await tester.tap(find.text('5 min'));
      await tester.pumpAndSettle();
      expect(find.textContaining('not on a 5-minute step'), findsOneWidget);
      expect(find.text('09:32'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isNull);
    },
  );

  testWidgets('interval endpoint tiles preserve unset state and exact values', (
    tester,
  ) async {
    TogetherTimeInterval? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherTimeIntervalPicker(
                  context: context,
                  initialValue: const TogetherTimeInterval(),
                  formatPreference: TogetherTimeFormatPreference.twentyFourHour,
                );
              },
              child: const Text('Open empty interval'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open empty interval'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('interval-endpoint-start-time')),
        matching: find.text('Choose time'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('interval-endpoint-end-time')),
        matching: find.text('Choose time'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('active-interval-endpoint-summary')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TogetherButton>(
            find
                .ancestor(
                  of: find.text('Apply'),
                  matching: find.byType(TogetherButton),
                )
                .first,
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('interval-endpoint-end-time')));
    await tester.tap(find.text('Exact'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('exact-time-hour')), '10');
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('exact-time-minute')),
      '17',
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('interval-endpoint-end-time')),
        matching: find.textContaining('10:17'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('interval-endpoint-start-time')),
        matching: find.text('Choose time'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('5 min'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not on a 5-minute step'), findsOneWidget);
    expect(
      tester
          .widget<TogetherButton>(
            find
                .ancestor(
                  of: find.text('Apply'),
                  matching: find.byType(TogetherButton),
                )
                .first,
          )
          .onPressed,
      isNull,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('interval-endpoint-end-time')),
        matching: find.textContaining('10:17'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('interval-endpoint-start-time')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('exact-time-hour')), '9');
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('exact-time-minute')),
      '45',
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('interval-endpoint-start-time')),
        matching: find.textContaining('09:45'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('active-interval-endpoint-summary')),
      findsNothing,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('date-time fields share geometry and clear keeps width stable', (
    tester,
  ) async {
    DateTime? value;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: TogetherDateField(
                label: 'Date',
                value: null,
                selectedDate: value,
                placeholder: 'Choose date',
                showShortcuts: true,
                onPressed: () {},
                onClear: () => setState(() => value = null),
                onDateSelected: (date) => setState(() => value = date),
              ),
            ),
          ),
        ),
      ),
    );
    final field = find.byKey(const ValueKey('together-date-time-control-Date'));
    final emptySize = tester.getSize(field);
    expect(emptySize.height, greaterThanOrEqualTo(56));
    await tester.tap(find.text('Choose date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today'));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(tester.getSize(field).width, emptySize.width);
    expect(tester.getSize(field).height, emptySize.height);
    await tester.tap(find.byTooltip('Clear date'));
    await tester.pumpAndSettle();
    expect(tester.getSize(field).width, emptySize.width);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'date and time fields adapt through widths, scale, RTL and themes',
    (tester) async {
      for (final width in [320.0, 375.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.5, 2.0]) {
          for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
            await tester.binding.setSurfaceSize(Size(width, 900));
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: MediaQuery(
                  data: const MediaQueryData(textScaler: TextScaler.linear(1)),
                  child: Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.linear(scale)),
                      child: const Directionality(
                        textDirection: TextDirection.rtl,
                        child: Scaffold(
                          body: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                TogetherDateField(
                                  label: 'Date',
                                  value: null,
                                  placeholder: 'Choose a date',
                                  onPressed: null,
                                ),
                                TogetherTimeField(
                                  label: 'Time',
                                  value: null,
                                  placeholder: 'Choose a time',
                                  onChanged: null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: '$width / $scale');
          }
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );
}
