import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('revoked device calendar access clears events on resume', (
    tester,
  ) async {
    const channel = MethodChannel('dev.together.together/calendar_v1');
    var permissionGranted = true;
    var permissionChecks = 0;
    var queryCalls = 0;
    final start = DateTime(2026, 12, 18, 10);
    final end = DateTime(2026, 12, 18, 11);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) {
      if (call.method == 'hasReadPermission') {
        permissionChecks++;
        return Future<Object?>.value(permissionGranted);
      }
      if (call.method == 'queryEvents') {
        queryCalls++;
        return Future<Object?>.value({
          'granted': true,
          'events': [
            {
              'calendarId': '12',
              'eventId': '7',
              'occurrenceKey': '2026-12-18T10:00',
              'title': 'Synthetic calendar event',
              'startMillis': start.millisecondsSinceEpoch,
              'endMillis': end.millisecondsSinceEpoch,
              'allDay': false,
              'timeZoneId': 'UTC',
            },
          ],
        });
      }
      return Future<Object?>.error(
        StateError('Unexpected calendar method ${call.method}'),
      );
    });

    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 12, 17),
      demoSettings: const DemoSettings(),
    );
    final source = CalendarSourceConfiguration(
      id: SecureUuidV4Generator().next(),
      providerId: 'android-calendar-provider',
      accountScope: 'local',
      providerCalendarId: '12',
      displayName: 'Personal calendar',
      enabled: true,
    );
    await app.scheduling.saveCalendarSource(source);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CalendarPage(
            onProfile: () {},
            bottomPadding: 24,
            clock: () => DateTime(2026, 12, 17),
            sessions: app,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(queryCalls, 1);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.text('Synthetic calendar event'), findsOneWidget);

    permissionGranted = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(permissionChecks, 2);
    expect(find.text('Synthetic calendar event'), findsNothing);
    final revoked = await app.scheduling.findCalendarSource(source.id);
    expect(revoked?.state, CalendarSourceState.permissionRevoked);
    expect(revoked?.enabled, isFalse);
    expect(tester.takeException(), isNull);
  });
}
