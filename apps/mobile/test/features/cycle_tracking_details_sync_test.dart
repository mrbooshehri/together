import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/cycle_calendar_history.dart';
import 'package:together/features/care/cycle_details_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  final today = DateTime(2026, 12, 1);

  testWidgets(
    'disabling hides Cycle calendar and record actions but keeps history',
    (tester) async {
      final record = CycleRecord(
        id: 'preserved',
        start: DateTime(2026, 10, 2),
        end: DateTime(2026, 10, 6),
        notes: 'Fictional note shared for testing.',
        createdAt: DateTime(2026, 10, 2),
        updatedAt: DateTime(2026, 10, 6),
      );
      final session = CycleSession(
        enabled: true,
        consent: true,
        records: [record],
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CycleDetailsPage(
            session: session,
            clock: () => today,
            summary: (_) => Text(
              session.enabled
                  ? 'Cycle summary visible'
                  : 'Cycle tracking disabled',
            ),
            onChange: () {},
          ),
        ),
      );
      expect(find.byType(CycleCalendar), findsOneWidget);
      expect(find.byTooltip('Cycle settings'), findsOneWidget);

      await tester.tap(find.byTooltip('Cycle settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cycle-tracking-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disable tracking'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Cycle tracking disabled'), findsOneWidget);
      expect(find.byType(CycleCalendar), findsNothing);
      expect(find.text('Record period'), findsNothing);
      expect(find.text('Record period end'), findsNothing);
      expect(session.enabled, isFalse);
      expect(session.consent, isFalse);
      expect(session.records.single.id, record.id);
      expect(session.records.single.notes, record.notes);
      expect(session.hidden, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
