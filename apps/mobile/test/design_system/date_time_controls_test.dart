import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

Finder _wheelItem(String column, int index) =>
    find.byKey(ValueKey('together-time-wheel-$column-item-$index'));

TextStyle _wheelItemStyle(WidgetTester tester, String column, int index) =>
    tester.widget<AnimatedDefaultTextStyle>(_wheelItem(column, index)).style;

FixedExtentScrollController _wheelController(
  WidgetTester tester,
  String column,
) =>
    tester
            .widget<CupertinoPicker>(
              find.byKey(ValueKey('together-time-wheel-$column-column')),
            )
            .scrollController
        as FixedExtentScrollController;

void _expectWheelItemCentered(WidgetTester tester, String column, int index) {
  final item = tester.getRect(_wheelItem(column, index));
  final selection = tester.getRect(
    find.byKey(const ValueKey('together-time-wheel-selection-band')),
  );
  expect((item.center.dy - selection.center.dy).abs(), lessThan(1));
}

Future<void> _openSharedTimePicker(
  WidgetTester tester, {
  required TimeOfDay initialTime,
  required TogetherTimeFormatPreference formatPreference,
  required ValueChanged<TimeOfDay?> onSelected,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: TogetherTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => onSelected(
              await showTogetherTimePicker(
                context: context,
                initialTime: initialTime,
                formatPreference: formatPreference,
              ),
            ),
            child: const Text('Open shared time'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open shared time'));
  await tester.pumpAndSettle();
}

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
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-minute')))
          .controller!
          .text,
      '32',
    );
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
      final weekEnd = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-6')),
      );
      final nextWeekStart = tester.getRect(
        find.byKey(const ValueKey('together-range-band-2026-12-7')),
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
      expect(sameWeekInterior.right, closeTo(weekEnd.left, 0.1));
      expect(weekEnd.right, closeTo(firstWeek.right, 0.1));
      expect(nextWeekStart.left, closeTo(secondWeek.left, 0.1));
      expect(nextWeekStart.right, closeTo(endBand.left, 0.1));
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
    final weekEnd = tester.getRect(
      find.byKey(const ValueKey('together-range-band-2026-12-6')),
    );
    final nextWeekStart = tester.getRect(
      find.byKey(const ValueKey('together-range-band-2026-12-7')),
    );
    final firstWeek = tester.getRect(
      find.byKey(const ValueKey('together-calendar-week-0')),
    );
    final secondWeek = tester.getRect(
      find.byKey(const ValueKey('together-calendar-week-1')),
    );
    expect(startBand.left, closeTo(sameWeekInterior.right, 0.1));
    expect(weekEnd.left, closeTo(firstWeek.left, 0.1));
    expect(nextWeekStart.right, closeTo(secondWeek.right, 0.1));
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
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-hour')))
          .controller!
          .text,
      '9',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-minute')))
          .controller!
          .text,
      '32',
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 21, minute: 32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Exact mode restores aligned vertical AM/PM selection', (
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
                  initialTime: const TimeOfDay(hour: 9, minute: 0),
                  formatPreference: TogetherTimeFormatPreference.twelveHour,
                  initialPrecision: TogetherTimePrecision.exact,
                );
              },
              child: const Text('Open vertical Exact picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open vertical Exact picker'));
    await tester.pumpAndSettle();

    final hourRect = tester.getRect(
      find.byKey(const ValueKey('exact-time-hour')),
    );
    final minuteRect = tester.getRect(
      find.byKey(const ValueKey('exact-time-minute')),
    );
    final colonRect = tester.getRect(
      find.byKey(const ValueKey('exact-time-colon')),
    );
    final amRect = tester.getRect(
      find.byKey(const ValueKey('exact-time-period-AM-surface')),
    );
    final pmRect = tester.getRect(
      find.byKey(const ValueKey('exact-time-period-PM-surface')),
    );
    expect(hourRect.size.width, closeTo(minuteRect.size.width, 0.1));
    expect(hourRect.size.height, closeTo(minuteRect.size.height, 0.1));
    expect(colonRect.center.dy, closeTo(hourRect.center.dy, 0.1));
    expect(amRect.size.width, closeTo(pmRect.size.width, 0.1));
    expect(amRect.size.height, closeTo(pmRect.size.height, 0.1));
    expect(amRect.bottom, lessThan(pmRect.top));
    expect(find.byType(TogetherSegmentedControl<DayPeriod>), findsNothing);

    final amSurface = tester.widget<Material>(
      find.byKey(const ValueKey('exact-time-period-AM-surface')),
    );
    final pmSurface = tester.widget<Material>(
      find.byKey(const ValueKey('exact-time-period-PM-surface')),
    );
    expect(amSurface.color, TogetherColors.sage);
    expect(pmSurface.color, isNot(TogetherColors.sage));
    final amText = tester.widget<Text>(find.text('AM'));
    final pmText = tester.widget<Text>(find.text('PM'));
    expect(amText.style?.fontWeight, FontWeight.w600);
    expect(pmText.style?.fontWeight, FontWeight.w500);

    await tester.tap(find.text('PM'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-hour')))
          .controller!
          .text,
      '09',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-minute')))
          .controller!
          .text,
      '00',
    );
    expect(
      tester
          .widget<Material>(
            find.byKey(const ValueKey('exact-time-period-PM-surface')),
          )
          .color,
      TogetherColors.sage,
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 21, minute: 0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('vertical Exact period selector adapts without reflow rows', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      tester.view.physicalSize = Size(width * 2, 1600);
      tester.view.devicePixelRatio = 2;
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 800),
              textScaler: const TextScaler.linear(1.5),
            ),
            child: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showTogetherTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 9, minute: 17),
                    formatPreference: TogetherTimeFormatPreference.twelveHour,
                    initialPrecision: TogetherTimePrecision.exact,
                  ),
                  child: const Text('Open responsive Exact picker'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open responsive Exact picker'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exact-time-period-column')),
        findsOneWidget,
      );
      expect(
        tester
            .getRect(find.byKey(const ValueKey('exact-time-period-AM-surface')))
            .bottom,
        lessThan(
          tester
              .getRect(
                find.byKey(const ValueKey('exact-time-period-PM-surface')),
              )
              .top,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'width $width');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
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
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('exact-time-hour')))
            .controller!
            .text,
        '09',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('exact-time-minute')))
            .controller!
            .text,
        '32',
      );
      await tester.tap(find.text('5 min'));
      await tester.pumpAndSettle();
      expect(find.textContaining('not on a 5-minute step'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('exact-time-minute')))
            .controller!
            .text,
        '32',
      );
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
    DateTime? value = DateTime.now();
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
    final initialSize = tester.getSize(field);
    expect(initialSize.height, greaterThanOrEqualTo(56));
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Today'), findsNothing);
    expect(tester.getSize(field).width, initialSize.width);
    expect(tester.getSize(field).height, initialSize.height);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear date'));
    await tester.pumpAndSettle();
    expect(tester.getSize(field).width, initialSize.width);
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

  testWidgets('date edit and cancel preserve committed value before clearing', (
    tester,
  ) async {
    DateTime? value = DateTime(2026, 12, 15);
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
              onDateSelected: (date) => setState(() => value = date),
              onClear: () => setState(() => value = null),
            ),
          ),
        ),
      ),
    );

    final field = find.byKey(const ValueKey('together-date-time-control-Date'));
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text('18').last);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(value, DateTime(2026, 12, 15));

    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').last);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(value, DateTime(2026, 12, 20));

    await tester.tap(find.byTooltip('Clear date'));
    await tester.pumpAndSettle();
    expect(value, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('single-date picker enforces inclusive configured bounds', (
    tester,
  ) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 15),
                  firstDate: DateTime(2026, 12, 10),
                  lastDate: DateTime(2026, 12, 20),
                );
              },
              child: const Text('Open bounded date'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open bounded date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9').last);
    await tester.tap(find.text('10').last);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2026, 12, 10));

    await tester.tap(find.text('Open bounded date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('21').last);
    await tester.tap(find.text('20').last);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2026, 12, 20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('date picker Today stays visible and updates only its draft', (
    tester,
  ) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 11, 12),
                  firstDate: DateTime(2026, 1, 1),
                  lastDate: DateTime(2027, 12, 31),
                  currentDate: DateTime(2026, 12, 26),
                );
              },
              child: const Text('Open date picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open date picker'));
    await tester.pumpAndSettle();
    final today = find.byKey(
      const ValueKey('date-picker-current-period-button'),
    );
    expect(today, findsOneWidget);
    await tester.tap(today);
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('26').last, findsOneWidget);
    expect(
      today,
      findsNothing,
      reason: 'Today hides after draft synchronization',
    );
    expect(selected, isNull, reason: 'Today changes only the picker draft');
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2026, 12, 26));
    expect(tester.takeException(), isNull);
  });

  testWidgets('date picker hides Today when the current day is selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTogetherDatePicker(
                context: context,
                initialDate: DateTime(2026, 12, 26),
                firstDate: DateTime(2026, 1, 1),
                lastDate: DateTime(2027, 12, 31),
                currentDate: DateTime(2026, 12, 26),
              ),
              child: const Text('Open current-day picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open current-day picker'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('date-picker-current-period-button')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('calendar-month-navigation-pill')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('five-minute wheel steps and 12-hour noon/midnight are exact', (
    tester,
  ) async {
    TimeOfDay? wheelResult;
    TimeOfDay? exactResult;
    var exactInitial = const TimeOfDay(hour: 0, minute: 0);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () async {
                    wheelResult = await showTogetherTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 9, minute: 0),
                      formatPreference:
                          TogetherTimeFormatPreference.twentyFourHour,
                    );
                  },
                  child: const Text('Open five-minute wheel'),
                ),
                TextButton(
                  onPressed: () async {
                    exactResult = await showTogetherTimePicker(
                      context: context,
                      initialTime: exactInitial,
                      formatPreference: TogetherTimeFormatPreference.twelveHour,
                      initialPrecision: TogetherTimePrecision.exact,
                    );
                  },
                  child: const Text('Open midnight and noon'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open five-minute wheel'));
    await tester.pumpAndSettle();
    await tester.drag(find.bySemanticsLabel('Minute'), const Offset(0, -55));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(wheelResult?.hour, 9);
    expect(wheelResult!.minute, greaterThan(0));
    expect(wheelResult!.minute % 5, 0);

    await tester.tap(find.text('Open midnight and noon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(exactResult, const TimeOfDay(hour: 12, minute: 0));

    exactInitial = const TimeOfDay(hour: 0, minute: 0);
    await tester.tap(find.text('Open midnight and noon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(exactResult, const TimeOfDay(hour: 0, minute: 0));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '12-hour wheel keeps centered hour styling after changing AM to PM',
    (tester) async {
      TimeOfDay? result;
      await _openSharedTimePicker(
        tester,
        initialTime: const TimeOfDay(hour: 9, minute: 0),
        formatPreference: TogetherTimeFormatPreference.twelveHour,
        onSelected: (value) => result = value,
      );

      final hourWheel = _wheelController(tester, 'hour');
      expect(hourWheel.selectedItem, 8);
      _expectWheelItemCentered(tester, 'hour', 8);
      expect(_wheelItemStyle(tester, 'hour', 8).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'hour', 7).fontWeight, FontWeight.w400);
      expect(_wheelItemStyle(tester, 'minute', 0).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'period', 0).fontWeight, FontWeight.w600);

      _wheelController(tester, 'period').animateToItem(
        1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
      await tester.pumpAndSettle();
      expect(hourWheel.selectedItem, 8);
      _expectWheelItemCentered(tester, 'hour', 8);
      expect(_wheelItemStyle(tester, 'hour', 8).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'hour', 7).fontWeight, FontWeight.w400);
      expect(_wheelItemStyle(tester, 'minute', 0).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'period', 1).fontWeight, FontWeight.w600);

      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(result, const TimeOfDay(hour: 21, minute: 0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'hour and minute wheel changes keep every selected column synchronized',
    (tester) async {
      TimeOfDay? result;
      await _openSharedTimePicker(
        tester,
        initialTime: const TimeOfDay(hour: 9, minute: 0),
        formatPreference: TogetherTimeFormatPreference.twelveHour,
        onSelected: (value) => result = value,
      );

      final hourWheel = _wheelController(tester, 'hour');
      final minuteWheel = _wheelController(tester, 'minute');
      hourWheel.animateToItem(
        9,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
      await tester.pumpAndSettle();
      expect(hourWheel.selectedItem, 9);
      _expectWheelItemCentered(tester, 'hour', 9);
      expect(_wheelItemStyle(tester, 'hour', 9).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'hour', 8).fontWeight, FontWeight.w400);
      expect(_wheelItemStyle(tester, 'minute', 0).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'period', 0).fontWeight, FontWeight.w600);

      minuteWheel.animateToItem(
        1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
      await tester.pumpAndSettle();
      expect(hourWheel.selectedItem, 9);
      _expectWheelItemCentered(tester, 'hour', 9);
      expect(_wheelItemStyle(tester, 'hour', 9).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'hour', 8).fontWeight, FontWeight.w400);
      expect(_wheelItemStyle(tester, 'minute', 1).fontWeight, FontWeight.w600);
      expect(_wheelItemStyle(tester, 'period', 0).fontWeight, FontWeight.w600);

      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(result, const TimeOfDay(hour: 10, minute: 5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('12-hour boundaries and 24-hour values select exact rows', (
    tester,
  ) async {
    TimeOfDay? result;
    await _openSharedTimePicker(
      tester,
      initialTime: const TimeOfDay(hour: 0, minute: 0),
      formatPreference: TogetherTimeFormatPreference.twelveHour,
      onSelected: (value) => result = value,
    );
    final midnightWheel = _wheelController(tester, 'hour');
    expect(midnightWheel.selectedItem, 11);
    _expectWheelItemCentered(tester, 'hour', 11);
    expect(_wheelItemStyle(tester, 'hour', 11).fontWeight, FontWeight.w600);
    expect(_wheelItemStyle(tester, 'period', 0).fontWeight, FontWeight.w600);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 0, minute: 0));

    result = null;
    await _openSharedTimePicker(
      tester,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
      formatPreference: TogetherTimeFormatPreference.twelveHour,
      onSelected: (value) => result = value,
    );
    final noonWheel = _wheelController(tester, 'hour');
    expect(noonWheel.selectedItem, 11);
    _expectWheelItemCentered(tester, 'hour', 11);
    expect(_wheelItemStyle(tester, 'hour', 11).fontWeight, FontWeight.w600);
    expect(_wheelItemStyle(tester, 'period', 1).fontWeight, FontWeight.w600);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 12, minute: 0));

    result = null;
    await _openSharedTimePicker(
      tester,
      initialTime: const TimeOfDay(hour: 23, minute: 0),
      formatPreference: TogetherTimeFormatPreference.twentyFourHour,
      onSelected: (value) => result = value,
    );
    final twentyFourHourWheel = _wheelController(tester, 'hour');
    expect(twentyFourHourWheel.selectedItem, 23);
    _expectWheelItemCentered(tester, 'hour', 23);
    expect(_wheelItemStyle(tester, 'hour', 23).fontWeight, FontWeight.w600);
    expect(_wheelItemStyle(tester, 'hour', 22).fontWeight, FontWeight.w400);
    expect(
      find.byKey(const ValueKey('together-time-wheel-period-column')),
      findsNothing,
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 23, minute: 0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid wheel retargeting confirms the final centered hour', (
    tester,
  ) async {
    TimeOfDay? result;
    await _openSharedTimePicker(
      tester,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      formatPreference: TogetherTimeFormatPreference.twelveHour,
      onSelected: (value) => result = value,
    );
    final hourWheel = _wheelController(tester, 'hour');
    hourWheel.animateToItem(
      9,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
    hourWheel.animateToItem(
      10,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
    await tester.pumpAndSettle();
    expect(hourWheel.selectedItem, 10);
    _expectWheelItemCentered(tester, 'hour', 10);
    expect(_wheelItemStyle(tester, 'hour', 10).fontWeight, FontWeight.w600);
    expect(_wheelItemStyle(tester, 'hour', 9).fontWeight, FontWeight.w400);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 11, minute: 0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('wheel and Exact mode stay synchronized across mode switches', (
    tester,
  ) async {
    TimeOfDay? result;
    await _openSharedTimePicker(
      tester,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      formatPreference: TogetherTimeFormatPreference.twelveHour,
      onSelected: (value) => result = value,
    );

    _wheelController(tester, 'hour').animateToItem(
      9,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
    _wheelController(tester, 'minute').animateToItem(
      1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exact'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-hour')))
          .controller!
          .text,
      '10',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('exact-time-minute')))
          .controller!
          .text,
      '05',
    );

    await tester.enterText(find.byKey(const ValueKey('exact-time-hour')), '11');
    await tester.pump();
    await tester.tap(find.text('5 min'));
    await tester.pumpAndSettle();
    final hourWheel = _wheelController(tester, 'hour');
    expect(hourWheel.selectedItem, 10);
    expect(_wheelController(tester, 'minute').selectedItem, 1);
    _expectWheelItemCentered(tester, 'hour', 10);
    expect(_wheelItemStyle(tester, 'hour', 10).fontWeight, FontWeight.w600);
    expect(_wheelItemStyle(tester, 'hour', 9).fontWeight, FontWeight.w400);
    expect(_wheelItemStyle(tester, 'period', 0).fontWeight, FontWeight.w600);

    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 11, minute: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('overnight interval requires the explicit enabled choice', (
    tester,
  ) async {
    TogetherTimeInterval? result;
    const reverse = TogetherTimeInterval(
      start: TimeOfDay(hour: 22, minute: 0),
      end: TimeOfDay(hour: 2, minute: 0),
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
                  initialValue: reverse,
                  allowOvernight: true,
                  formatPreference: TogetherTimeFormatPreference.twentyFourHour,
                );
              },
              child: const Text('Open overnight interval'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open overnight interval'));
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
    await tester.tap(find.text('This interval crosses midnight'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TogetherButton>(
            find
                .ancestor(of: apply, matching: find.byType(TogetherButton))
                .first,
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result?.start, const TimeOfDay(hour: 22, minute: 0));
    expect(result?.end, const TimeOfDay(hour: 2, minute: 0));
    expect(result?.crossesMidnight, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled date time and interval fields cannot open pickers', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: const Scaffold(
          body: Column(
            children: [
              TogetherDateField(
                label: 'Disabled date',
                value: null,
                placeholder: 'Choose date',
                enabled: false,
                onDateSelected: _ignoreDate,
              ),
              TogetherTimeField(
                label: 'Disabled time',
                value: null,
                placeholder: 'Choose time',
                enabled: false,
                onChanged: _ignoreTime,
              ),
              TogetherTimeIntervalField(
                label: 'Disabled interval',
                value: TogetherTimeInterval(),
                enabled: false,
                onChanged: _ignoreInterval,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('together-date-time-control-Disabled date')),
      warnIfMissed: false,
    );
    await tester.tap(
      find.byKey(const ValueKey('together-date-time-control-Disabled time')),
      warnIfMissed: false,
    );
    await tester.tap(
      find.byKey(
        const ValueKey('together-date-time-control-Disabled interval'),
      ),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('together-calendar-swipe-area')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('shared-time-wheel')), findsNothing);
    expect(find.text('Select time interval'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _ignoreDate(DateTime value) {}

void _ignoreTime(TimeOfDay? value) {}

void _ignoreInterval(TogetherTimeInterval? value) {}
