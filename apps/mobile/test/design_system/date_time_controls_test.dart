import 'package:flutter/cupertino.dart';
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
    await tester.tap(find.text('Enter exact time'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '09:32');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 9, minute: 32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('five-minute default shows the same time as the wheel', (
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
    expect(find.text('09:30'), findsOneWidget);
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
    await tester.tap(find.text('Enter exact time'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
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
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(
      tester
          .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
          .minuteInterval,
      5,
    );
    await tester.tap(find.text('End time'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result?.start, initial.start);
    expect(result?.end, initial.end);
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
