import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/cycle_details_page.dart';
import 'package:together/features/care/cycle_data_providers.dart';

void main() {
  testWidgets('repository save failure leaves the Cycle form draft open', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 1);
    final session = CycleSession(enabled: true, consent: true);
    final commands = CycleDataCommands(
      session: session,
      repository: () =>
          throw const RepositoryFailure(RepositoryFailureCode.storageNotReady),
      clock: () => now,
      ids: SecureUuidV4Generator(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CycleDetailsPage(
          session: session,
          commands: commands,
          clock: () => now,
          summary: (_) => const SizedBox(),
          onChange: () {},
        ),
      ),
    );
    final action = find.widgetWithText(FilledButton, 'Record period');
    await tester.scrollUntilVisible(
      action,
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(action);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Draft remains here');
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();

    expect(find.text('Record a period.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Draft remains here',
    );
    expect(session.records, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Record period opens form and saves through shared session', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 1);
    final session = CycleSession(enabled: true, consent: true);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CycleDetailsPage(
          session: session,
          clock: () => now,
          summary: (_) => const SizedBox(),
          onChange: () {},
        ),
      ),
    );
    final action = find.widgetWithText(FilledButton, 'Record period');
    await tester.scrollUntilVisible(
      action,
      350,
      scrollable: find.byType(Scrollable).first,
    );
    expect(action, findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('Start date'), findsOneWidget);
    expect(find.text('Still ongoing'), findsOneWidget);
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();
    expect(session.records, hasLength(1));
    expect(session.records.single.start, now);
    expect(session.records.single.end, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completing an ongoing record updates the same record', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 1);
    final start = DateTime(2026, 11, 28);
    final ongoing = CycleRecord(
      id: 'ongoing-id',
      start: start,
      createdAt: start,
      updatedAt: start,
    );
    final session = CycleSession(
      enabled: true,
      consent: true,
      records: [ongoing],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CycleDetailsPage(
          session: session,
          clock: () => now,
          summary: (_) => const SizedBox(),
          onChange: () {},
        ),
      ),
    );
    final action = find.widgetWithText(FilledButton, 'Record period end');
    await tester.scrollUntilVisible(
      action,
      450,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('Record period end.'), findsOneWidget);
    expect(find.text('Recorded start'), findsOneWidget);
    expect(find.text('November 28, 2026'), findsOneWidget);
    expect(find.text('Start date'), findsNothing);
    expect(find.text('Still ongoing'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an end date.'), findsOneWidget);
    expect(session.records.single.end, isNull);
    await tester.tap(find.text('Choose an end date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('December 1, 2026'), findsNWidgets(2));
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();
    expect(session.records, hasLength(1));
    expect(session.records.single.id, 'ongoing-id');
    expect(session.records.single.start, start);
    expect(session.records.single.end, DateTime(2026, 12, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing an ongoing record stays in edit mode', (tester) async {
    final now = DateTime(2026, 12, 1);
    final start = DateTime(2026, 11, 28);
    final ongoing = CycleRecord(
      id: 'ongoing-edit-id',
      start: start,
      createdAt: start,
      updatedAt: start,
    );
    final session = CycleSession(
      enabled: true,
      consent: true,
      records: [ongoing],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CycleDetailsPage(
          session: session,
          clock: () => now,
          summary: (_) => const SizedBox(),
          onChange: () {},
        ),
      ),
    );
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit period record'));
    await tester.pumpAndSettle();
    expect(find.text('Edit period record.'), findsOneWidget);
    expect(find.text('Still ongoing'), findsOneWidget);
    expect(find.text('Recorded start'), findsNothing);
    expect(find.byType(Switch), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing prepopulates and updates the existing record', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 1);
    final start = DateTime(2026, 11, 10);
    final end = DateTime(2026, 11, 14);
    final item = CycleRecord(
      id: 'edit-id',
      start: start,
      end: end,
      notes: 'Existing note',
      createdAt: start,
      updatedAt: end,
    );
    final session = CycleSession(enabled: true, consent: true, records: [item]);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: CycleDetailsPage(
          session: session,
          clock: () => now,
          summary: (_) => const SizedBox(),
          onChange: () {},
        ),
      ),
    );
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit period record'));
    await tester.pumpAndSettle();
    expect(find.text('Edit period record.'), findsOneWidget);
    expect(find.text('November 10, 2026'), findsOneWidget);
    expect(find.text('November 14, 2026'), findsOneWidget);
    expect(find.text('Existing note'), findsOneWidget);
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();
    expect(session.records, hasLength(1));
    expect(session.records.single.id, 'edit-id');
    expect(session.records.single.start, start);
    expect(session.records.single.end, end);
    expect(session.records.single.notes, 'Existing note');
    expect(tester.takeException(), isNull);
  });
}
