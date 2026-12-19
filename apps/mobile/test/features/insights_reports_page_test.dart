import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/insights_reports_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final now = DateTime(2026, 12, 15, 9);

  testWidgets('report derives current and previous month from action history', (
    tester,
  ) async {
    final sessions = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    sessions.recordedActions.append(
      _action('00000000-0000-4000-8000-000000000301', 'Shared tea', 12, 3),
    );
    sessions.recordedActions.append(
      _action('00000000-0000-4000-8000-000000000302', 'Morning walk', 11, 12),
    );

    await tester.pumpWidget(_app(sessions));
    await tester.pumpAndSettle();

    expect(find.text('1 recorded moment this month'), findsOneWidget);
    expect(
      find.text('Same period last month: 1 recorded moment.'),
      findsOneWidget,
    );
    expect(find.text('Care'), findsOneWidget);
    expect(find.text('No moments were recorded in this period.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('report distinguishes measured zero from unavailable history', (
    tester,
  ) async {
    final sessions = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    final action = _action(
      '00000000-0000-4000-8000-000000000303',
      'Synthetic moment',
      12,
      2,
    );
    sessions.recordedActions.append(action);
    sessions.recordedActions.deleteCorrectionChain(action.id);

    await tester.pumpWidget(_app(sessions));
    await tester.pumpAndSettle();

    expect(find.text('0 recorded moments this month'), findsOneWidget);
    expect(
      find.text('No moments were recorded in this period.'),
      findsOneWidget,
    );
    expect(
      find.text('No complete activity history is available.'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _app(ApplicationSessions sessions) => ProviderScope(
  overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: TogetherTheme.light(),
    home: InsightsReportsPage(
      sessions: sessions,
      clock: sessions.clock,
      onBack: () {},
      bottomPadding: 24,
    ),
  ),
);

RecordedAction _action(String id, String name, int month, int day) {
  final date = LocalDate(2026, month, day);
  final snapshot = ActivitySnapshot(
    activityName: name,
    categoryCode: ActivityCategoryCode.careComfort,
    contextCodes: [ActivityContextCode.anyTime],
    estimatedDurationMinutes: null,
    requiresPreparation: false,
  );
  return RecordedAction(
    id: UuidV4.parse(id),
    occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, month, day, 9)),
    originalLocalDate: date,
    timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    snapshot: snapshot,
    categoryCode: snapshot.categoryCode,
    origin: RecordedActionOrigin.selfInitiated,
  );
}
