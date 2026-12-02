import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/cycle_settings_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  CycleRecord historyRecord() => CycleRecord(
    id: 'retained-record',
    start: DateTime(2026, 10, 2),
    end: DateTime(2026, 10, 6),
    notes: 'Fictional note shared for testing.',
    createdAt: DateTime(2026, 10, 2),
    updatedAt: DateTime(2026, 10, 6),
  );

  Widget settingsApp(CycleSession session, {bool dark = false}) => MaterialApp(
    theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: CycleSettingsPage(session: session, onChange: () {}),
  );

  Future<void> openEnableSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('cycle-tracking-switch')));
    await tester.pumpAndSettle();
    expect(find.text('Enable cycle tracking.'), findsOneWidget);
  }

  testWidgets('enable requires unchecked consent and cancel changes nothing', (
    tester,
  ) async {
    final session = CycleSession(records: [historyRecord()]);
    await tester.pumpWidget(settingsApp(session));
    expect(find.text('Tracking disabled'), findsOneWidget);
    expect(session.enabled, isFalse);
    expect(session.consent, isFalse);

    await openEnableSheet(tester);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    final enableButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Enable tracking'),
    );
    expect(enableButton.onPressed, isNull);

    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(session.enabled, isFalse);
    expect(session.consent, isFalse);
    expect(session.records.single.id, 'retained-record');
    expect(tester.takeException(), isNull);
  });

  testWidgets('consent sheet uses an untinted theme surface', (tester) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(settingsApp(CycleSession(), dark: dark));
      await openEnableSheet(tester);
      final sheetTheme = Theme.of(
        tester.element(find.byType(BottomSheet).first),
      ).bottomSheetTheme;
      expect(
        sheetTheme.backgroundColor,
        dark ? TogetherColors.darkSurface : TogetherColors.surface,
      );
      expect(sheetTheme.surfaceTintColor, Colors.transparent);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('confirmed consent enables tracking without inventing data', (
    tester,
  ) async {
    final session = CycleSession(hidden: true);
    await tester.pumpWidget(settingsApp(session));
    await openEnableSheet(tester);
    await tester.tap(find.text('She has agreed to cycle tracking.'));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Enable tracking'));
    await tester.pumpAndSettle();

    expect(session.enabled, isTrue);
    expect(session.consent, isTrue);
    expect(session.records, isEmpty);
    expect(session.typicalCycleLength, isNull);
    expect(session.typicalPeriodDuration, isNull);
    expect(session.hidden, isTrue);
    expect(find.text('Tracking enabled'), findsOneWidget);
    expect(find.text('Preparation.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Estimates.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Estimates.'), findsOneWidget);
    expect(find.text('Cycle information is concealed.'), findsOneWidget);
    expect(find.text('Not enough information'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'disable can cancel, then revoke consent while retaining history',
    (tester) async {
      final record = historyRecord();
      final session = CycleSession(
        enabled: true,
        consent: true,
        hidden: true,
        estimatesEnabled: false,
        preparationDays: 7,
        typicalCycleLength: 30,
        records: [record],
      );
      await tester.pumpWidget(settingsApp(session));
      expect(find.text('Tracking enabled'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('cycle-tracking-switch')));
      await tester.pumpAndSettle();
      expect(find.text('Disable cycle tracking?'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(session.enabled, isTrue);
      expect(session.consent, isTrue);
      expect(session.records.single.id, record.id);

      await tester.tap(find.byKey(const ValueKey('cycle-tracking-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disable tracking'));
      await tester.pumpAndSettle();

      expect(session.enabled, isFalse);
      expect(session.consent, isFalse);
      expect(session.records.single.id, record.id);
      expect(session.records.single.notes, record.notes);
      expect(session.hidden, isTrue);
      expect(find.text('Tracking disabled'), findsOneWidget);
      expect(find.text('Preparation.'), findsNothing);
      expect(find.text('Estimates.'), findsNothing);
      expect(find.text('1 period'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Unavailable'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Unavailable'), findsOneWidget);

      await openEnableSheet(tester);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Enable tracking'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('She has agreed to cycle tracking.'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Enable tracking'));
      await tester.pumpAndSettle();
      expect(session.enabled, isTrue);
      expect(session.consent, isTrue);
      expect(session.records.single.id, record.id);
      expect(session.hidden, isTrue);
      expect(session.estimatesEnabled, isFalse);
      expect(session.preparationDays, 7);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(find.text('Tracking enabled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('system dismissal leaves consent and tracking unchanged', (
    tester,
  ) async {
    final session = CycleSession();
    await tester.pumpWidget(settingsApp(session));
    await openEnableSheet(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(session.enabled, isFalse);
    expect(session.consent, isFalse);
    expect(session.records, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
