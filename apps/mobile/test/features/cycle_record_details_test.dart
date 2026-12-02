import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/cycle_calendar_history.dart';
import 'package:together/features/care/cycle_details_page.dart';

void main() {
  final now = DateTime(2026, 12, 1);

  CycleRecord record(
    String id,
    DateTime start,
    DateTime? end, {
    String? notes,
  }) => CycleRecord(
    id: id,
    start: start,
    end: end,
    notes: notes,
    createdAt: start,
    updatedAt: end ?? start,
  );

  CycleSession session() => CycleSession(
    enabled: true,
    consent: true,
    records: [
      record(
        'october-record',
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 4),
        notes: 'Earlier record note',
      ),
      record(
        'november-record',
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 5),
        notes: 'A note she shared',
      ),
    ],
  );

  Future<void> openRecordDetails(
    WidgetTester tester,
    CycleSession cycleSession, {
    String cardLabel = 'Nov 1, 2026',
    VoidCallback? onChange,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CycleDetailsPage(
          session: cycleSession,
          clock: () => now,
          summary: (_) => const SizedBox(),
          onChange: onChange ?? () {},
        ),
      ),
    );
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    final card = find.text(cardLabel);
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  testWidgets('history card opens full record details with available values', (
    tester,
  ) async {
    final cycleSession = session();
    await openRecordDetails(tester, cycleSession);

    expect(find.text('Recorded period'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Start date'), findsOneWidget);
    expect(find.text('November 1, 2026'), findsOneWidget);
    expect(find.text('End date'), findsOneWidget);
    expect(find.text('November 5, 2026'), findsOneWidget);
    expect(find.text('Period duration'), findsOneWidget);
    expect(find.text('5 days'), findsOneWidget);
    expect(find.text('Cycle length'), findsOneWidget);
    expect(find.text('31 days'), findsOneWidget);
    expect(find.text('A note she shared'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ongoing record details do not invent an end or duration', (
    tester,
  ) async {
    final ongoing = record('ongoing-record', DateTime(2026, 11, 28), null);
    final cycleSession = CycleSession(
      enabled: true,
      consent: true,
      records: [ongoing],
    );
    await openRecordDetails(tester, cycleSession, cardLabel: 'Nov 28, 2026');

    expect(find.text('End date'), findsOneWidget);
    expect(find.text('Period duration'), findsOneWidget);
    // The History card remains beneath the modal and also labels this record.
    expect(find.text('Ongoing'), findsNWidgets(3));
    expect(find.text('November 29, 2026'), findsNothing);
    expect(find.text('1 day'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Edit record opens the existing edit form and preserves ID', (
    tester,
  ) async {
    final cycleSession = session();
    await openRecordDetails(tester, cycleSession);

    await tester.tap(find.byKey(const ValueKey('edit-cycle-record')));
    await tester.pumpAndSettle();
    expect(find.text('Edit period record.'), findsOneWidget);
    expect(find.text('November 1, 2026'), findsOneWidget);
    expect(find.text('November 5, 2026'), findsOneWidget);
    expect(find.text('A note she shared'), findsOneWidget);
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();

    expect(cycleSession.records, hasLength(2));
    expect(cycleSession.records.last.id, 'november-record');
    expect(cycleSession.records.last.start, DateTime(2026, 11, 1));
    expect(cycleSession.records.last.end, DateTime(2026, 11, 5));
    expect(cycleSession.records.last.notes, 'A note she shared');
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelling delete confirmation leaves record unchanged', (
    tester,
  ) async {
    final cycleSession = session();
    var changed = 0;
    await openRecordDetails(tester, cycleSession, onChange: () => changed++);

    await tester.tap(find.byKey(const ValueKey('delete-cycle-record')));
    await tester.pumpAndSettle();
    expect(find.text('Delete period record?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(cycleSession.records, hasLength(2));
    expect(cycleSession.records.last.id, 'november-record');
    expect(changed, 0);
    expect(find.text('1 completed period'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirmed deletion updates shared history and calculations', (
    tester,
  ) async {
    final cycleSession = session();
    var changed = 0;
    await openRecordDetails(tester, cycleSession, onChange: () => changed++);

    await tester.tap(find.byKey(const ValueKey('delete-cycle-record')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(cycleSession.records, hasLength(1));
    expect(cycleSession.records.single.id, 'october-record');
    expect(find.text('1 completed period'), findsOneWidget);
    expect(find.text('Nov 1, 2026'), findsNothing);
    expect(cycleSession.calculations.averageCycleLength, isNull);
    expect(
      cycleDayStatus(cycleSession, DateTime(2026, 11, 1), now),
      CycleDayStatus.ordinary,
    );
    expect(changed, 1);
    expect(tester.takeException(), isNull);
  });
}
