import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/cycle_calendar_history.dart';
import 'package:together/features/care/cycle_details_page.dart';

void main() {
  final today = DateTime(2026, 12, 1);
  CycleRecord record(String id, int month, int day, {int? end}) => CycleRecord(
    id: id,
    start: DateTime(2026, month, day),
    end: end == null ? null : DateTime(2026, month, end),
    createdAt: today,
    updatedAt: today,
  );
  CycleSession session() => CycleSession(
    enabled: true,
    consent: true,
    typicalCycleLength: 30,
    records: [record('a', 10, 7, end: 11), record('b', 11, 6, end: 10)],
  );
  test(
    'recorded dates precede estimates and disabled tracking has no estimates',
    () {
      final s = session();
      expect(
        cycleDayStatus(s, DateTime(2026, 11, 6), today),
        CycleDayStatus.recorded,
      );
      expect(
        cycleDayStatus(s, DateTime(2026, 12, 6), today),
        CycleDayStatus.estimated,
      );
      expect(
        cycleDayStatus(s, DateTime(2026, 12, 4), today),
        CycleDayStatus.preparation,
      );
      s.enabled = false;
      expect(
        cycleDayStatus(s, DateTime(2026, 12, 6), today),
        CycleDayStatus.ordinary,
      );
    },
  );
  test(
    'estimate preference suppresses forecasts but preserves recorded ranges',
    () {
      final upcoming = session();
      final cycleAverage = upcoming.calculations.averageCycleLength;
      final periodAverage = upcoming.calculations.averagePeriodDuration;
      expect(
        cycleDayStatus(upcoming, DateTime(2026, 12, 6), today),
        CycleDayStatus.estimated,
      );
      expect(
        cycleDayStatus(upcoming, DateTime(2026, 12, 4), today),
        CycleDayStatus.preparation,
      );

      upcoming.estimatesEnabled = false;
      expect(
        cycleDayStatus(upcoming, DateTime(2026, 12, 6), today),
        CycleDayStatus.ordinary,
      );
      expect(
        cycleDayStatus(upcoming, DateTime(2026, 12, 4), today),
        CycleDayStatus.ordinary,
      );
      expect(
        cycleDayStatus(upcoming, DateTime(2026, 11, 6), today),
        CycleDayStatus.recorded,
      );
      expect(upcoming.calculations.averageCycleLength, cycleAverage);
      expect(upcoming.calculations.averagePeriodDuration, periodAverage);

      final ongoing = exampleCycleSession(CareScenario.ongoing, today);
      expect(
        cycleDayStatus(ongoing, DateTime(2026, 12, 2), today),
        CycleDayStatus.estimated,
      );
      ongoing.estimatesEnabled = false;
      expect(
        cycleDayStatus(ongoing, DateTime(2026, 12, 1), today),
        CycleDayStatus.recorded,
      );
      expect(
        cycleDayStatus(ongoing, DateTime(2026, 12, 2), today),
        CycleDayStatus.ordinary,
      );
    },
  );
  testWidgets('calendar navigates, resets today and describes selected date', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CycleCalendar(session: session(), clock: () => today),
          ),
        ),
      ),
    );
    expect(find.text('December 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cycle-day-2026-11-6')));
    await tester.pumpAndSettle();
    expect(find.text('November 6, 2026'), findsOneWidget);
    expect(find.text('Recorded period'), findsOneWidget);
    expect(find.text('Recorded period · November 6–10'), findsOneWidget);
    await tester.tap(find.byTooltip('Go to today'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('cycle calendar uses the global Jalali month and day', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CalendarDateSystemScope(
          system: CalendarDateSystem.jalali,
          child: Scaffold(
            body: SingleChildScrollView(
              child: CycleCalendar(
                session: CycleSession(),
                clock: () => DateTime(2026, 12, 24),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dey 1405'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cycle-day-2026-12-24')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Cycle month navigation follows Jalali calendar boundaries', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 25);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CalendarDateSystemScope(
          system: CalendarDateSystem.jalali,
          child: Scaffold(
            body: SingleChildScrollView(
              child: CycleCalendar(session: session(), clock: () => today),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dey 1405'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Azar 1405'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('Dey 1405'), findsOneWidget);
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cycle calendar fits compact large-text dark layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: CycleCalendar(session: session(), clock: () => today),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Previous month'), findsOneWidget);
    expect(find.byTooltip('Next month'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('cycle calendar header stays in one row at phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: CycleCalendar(session: session(), clock: () => today),
            ),
          ),
        ),
      ),
    );
    final title = tester.getCenter(find.text('Dec 2026'));
    final navigator = tester.getCenter(
      find.byKey(const ValueKey('cycle-period-navigation-capsule')),
    );
    expect((title.dy - navigator.dy).abs(), lessThan(2));
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('cycle-period-navigation-capsule')),
          )
          .height,
      32,
    );
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('history orders records and separates ongoing period', (
    tester,
  ) async {
    final s = session()..records.add(record('ongoing', 11, 29));
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(child: CycleHistory(session: s)),
        ),
      ),
    );
    expect(find.text('2 completed periods'), findsOneWidget);
    expect(find.text('Ongoing period.'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Nov 6, 2026')).dy,
      lessThan(tester.getTopLeft(find.text('Oct 7, 2026')).dy),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('empty history and calculated statistics are honest', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                CycleInformation(session: CycleSession(), onHistory: () {}),
                CycleHistory(session: CycleSession()),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('No past periods yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('range edges split on week boundaries and round a single day', () {
    final acrossMonth = CycleSession(
      enabled: true,
      consent: true,
      records: [
        CycleRecord(
          id: 'cross-month',
          start: DateTime(2026, 11, 29),
          end: DateTime(2026, 12, 1),
          createdAt: today,
          updatedAt: today,
        ),
      ],
    );
    final sunday = cycleRangeEdges(acrossMonth, DateTime(2026, 11, 29), today)!;
    final monday = cycleRangeEdges(acrossMonth, DateTime(2026, 11, 30), today)!;
    final tuesday = cycleRangeEdges(acrossMonth, DateTime(2026, 12, 1), today)!;

    expect(sunday.status, CycleDayStatus.recorded);
    expect(sunday.continuesLeft, isFalse);
    expect(sunday.continuesRight, isFalse);
    expect(monday.continuesLeft, isFalse);
    expect(monday.continuesRight, isTrue);
    expect(tuesday.continuesLeft, isTrue);
    expect(tuesday.continuesRight, isFalse);
    expect(
      cycleDayDescription(acrossMonth, DateTime(2026, 12, 1), today, 'en_US'),
      'Recorded period · Nov 29, 2026 – Dec 1, 2026',
    );

    final singleDay = CycleSession(
      enabled: true,
      consent: true,
      records: [record('single', 12, 1, end: 1)],
    );
    final single = cycleRangeEdges(singleDay, today, today)!;
    expect(single.continuesLeft, isFalse);
    expect(single.continuesRight, isFalse);
  });

  test(
    'ongoing ranges stop recorded days at today and project only if known',
    () {
      final ongoing = exampleCycleSession(CareScenario.ongoing, today);
      final record = ongoing.records.last;
      expect(record.end, isNull);
      expect(record.start, DateTime(2026, 11, 27));
      expect(
        cycleDayStatus(ongoing, DateTime(2026, 12, 1), today),
        CycleDayStatus.recorded,
      );
      expect(
        cycleDayStatus(ongoing, DateTime(2026, 12, 2), today),
        CycleDayStatus.estimated,
      );
      expect(
        cycleDayDescription(ongoing, DateTime(2026, 12, 2), today, 'en_US'),
        'Estimated continuation · Dec 2, 2026',
      );

      final unknown = CycleSession(
        enabled: true,
        consent: true,
        records: [
          CycleRecord(
            id: record.id,
            start: record.start,
            createdAt: record.createdAt,
            updatedAt: record.updatedAt,
          ),
        ],
      );
      expect(
        cycleDayStatus(unknown, DateTime(2026, 12, 2), today),
        CycleDayStatus.ordinary,
      );
      expect(cycleDayRange(unknown, DateTime(2026, 12, 2), today), isNull);
    },
  );

  test('demo histories derive varied averages and state-specific ranges', () {
    final upcoming = exampleCycleSession(CareScenario.upcoming, today);
    expect(upcoming.records, hasLength(3));
    expect(upcoming.records.every((item) => item.end != null), isTrue);
    expect(upcoming.calculations.averageCycleLength, 30);
    expect(upcoming.calculations.averagePeriodDuration, 5);
    expect(upcoming.calculations.estimatedNextStart, DateTime(2026, 12, 6));
    expect(
      cycleDayStatus(upcoming, DateTime(2026, 12, 3), today),
      CycleDayStatus.preparation,
    );
    expect(
      cycleDayStatus(upcoming, DateTime(2026, 12, 6), today),
      CycleDayStatus.estimated,
    );

    final ongoing = exampleCycleSession(CareScenario.ongoing, today);
    final ongoingRecord = ongoing.records.last;
    for (final end in [
      DateTime(2026, 11, 27),
      DateTime(2026, 11, 29),
      DateTime(2026, 12, 1),
    ]) {
      final candidate = CycleRecord(
        id: ongoingRecord.id,
        start: ongoingRecord.start,
        end: end,
        createdAt: ongoingRecord.createdAt,
        updatedAt: today,
      );
      expect(validateCycleRecord(candidate, ongoing.records, today), isNull);
    }

    final everyday = exampleCycleSession(CareScenario.everyday, today);
    expect(everyday.records, hasLength(3));
    expect(everyday.records.every((item) => item.end != null), isTrue);
    expect(
      cycleDayStatus(everyday, DateTime(2026, 12, 2), today),
      CycleDayStatus.ordinary,
    );

    final disabled = exampleCycleSession(CareScenario.disabled, today);
    expect(disabled.enabled, isFalse);
    expect(disabled.consent, isFalse);
    expect(disabled.records, isEmpty);
    expect(
      cycleDayStatus(disabled, DateTime(2026, 12, 3), today),
      CycleDayStatus.ordinary,
    );
  });

  test('record edits and deletion recalculate estimated ranges', () {
    final cycleSession = exampleCycleSession(CareScenario.upcoming, today);
    final latest = cycleSession.records.last;
    expect(
      cycleDayRange(cycleSession, DateTime(2026, 12, 10), today)?.status,
      CycleDayStatus.estimated,
    );
    final shorter = CycleRecord(
      id: latest.id,
      start: latest.start,
      end: DateTime(
        latest.start.year,
        latest.start.month,
        latest.start.day + 2,
      ),
      createdAt: latest.createdAt,
      updatedAt: today,
    );
    expect(cycleSession.save(shorter, today), isNull);
    expect(cycleSession.records, hasLength(3));
    expect(cycleSession.records.last.id, latest.id);
    expect(cycleSession.calculations.averagePeriodDuration, 4);
    expect(
      cycleDayStatus(cycleSession, DateTime(2026, 12, 10), today),
      CycleDayStatus.ordinary,
    );

    cycleSession.delete(latest.id);
    expect(cycleSession.records, hasLength(2));
    expect(
      cycleDayStatus(cycleSession, DateTime(2026, 12, 6), today),
      CycleDayStatus.ordinary,
    );
  });

  testWidgets('selected outline stays visible above recorded range', (
    tester,
  ) async {
    final cycleSession = CycleSession(
      enabled: true,
      consent: true,
      records: [
        CycleRecord(
          id: 'selected-range',
          start: DateTime(2026, 11, 29),
          end: today,
          createdAt: today,
          updatedAt: today,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CycleCalendar(session: cycleSession, clock: () => today),
          ),
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('cycle-range-background-2026-12-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('cycle-selected-outline-2026-12-1')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('range backgrounds and legend use matching rounded geometry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CycleCalendar(session: session(), clock: () => today),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();

    final rangeKeys = [
      const ValueKey('cycle-range-background-2026-11-6'),
      const ValueKey('cycle-range-background-2026-12-4'),
      const ValueKey('cycle-range-background-2026-12-6'),
    ];
    final backgrounds = rangeKeys.map((key) => find.byKey(key)).toList();
    for (final finder in backgrounds) {
      expect(finder, findsOneWidget);
      expect(tester.getSize(finder).height, greaterThan(0));
    }
    final sizes = backgrounds.map(tester.getSize).toSet();
    expect(sizes, hasLength(1));
    final radii = backgrounds
        .map((finder) => tester.widget<DecoratedBox>(finder).decoration)
        .map((decoration) => (decoration as BoxDecoration).borderRadius)
        .cast<BorderRadius>()
        .toList();
    final visibleCornerRadii = radii
        .expand(
          (radius) => [
            radius.topLeft.x,
            radius.topRight.x,
            radius.bottomLeft.x,
            radius.bottomRight.x,
          ],
        )
        .where((radius) => radius > 0)
        .toSet();
    expect(visibleCornerRadii, {10});

    final markers = [
      find.byKey(const ValueKey('cycle-legend-marker-recorded')),
      find.byKey(const ValueKey('cycle-legend-marker-estimated')),
      find.byKey(const ValueKey('cycle-legend-marker-preparation')),
    ];
    expect(markers.every((finder) => finder.evaluate().length == 1), isTrue);
    expect(markers.map(tester.getSize).toSet(), hasLength(1));
    final markerRadii = markers
        .map((finder) => tester.widget<Container>(finder).decoration)
        .map((decoration) => (decoration as BoxDecoration).borderRadius)
        .toSet();
    expect(markerRadii, hasLength(1));
    expect(
      tester.getSize(
        find.byKey(const ValueKey('cycle-range-background-2026-12-6')),
      ),
      tester.getSize(
        find.byKey(const ValueKey('cycle-range-outline-2026-12-6')),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('privacy concealment hides Cycle Calendar until shown', (
    tester,
  ) async {
    final cycleSession = exampleCycleSession(CareScenario.upcoming, today)
      ..hidden = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: CycleDetailsPage(
          session: cycleSession,
          clock: () => today,
          summary: (_) => const Text('Sensitive cycle summary'),
          onChange: () {},
        ),
      ),
    );
    expect(find.byType(CycleCalendar), findsNothing);
    expect(find.text('December 6, 2026'), findsNothing);
    await tester.tap(find.byTooltip('Show cycle information'));
    await tester.pumpAndSettle();
    expect(find.byType(CycleCalendar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('cycle calendar responsive $width at $scale', (tester) async {
        tester.view.physicalSize = Size(width, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: TogetherTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: CycleCalendar(session: session(), clock: () => today),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
