import 'dart:convert';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/space/your_space_page.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('availability shows bundled Iran holidays with dual dates', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 3, 23, 12),
      demoSettings: const DemoSettings(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: CalendarDateSystemScope(
          system: CalendarDateSystem.jalali,
          child: MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AvailabilityPage(application: app, onBack: () {}),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final holidaysEntry = find.byKey(
      const ValueKey('availability-public-holidays'),
    );
    await tester.scrollUntilVisible(
      holidaysEntry,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(holidaysEntry);
    await tester.pumpAndSettle();
    final holidayDisclosure = find.byKey(const ValueKey('holiday-about-dates'));
    await tester.scrollUntilVisible(
      holidayDisclosure,
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(holidayDisclosure);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Nearby weekends are not automatically official holidays',
      ),
      findsOneWidget,
    );
    expect(find.text('Coverage'), findsOneWidget);
    expect(find.textContaining('future years'), findsOneWidget);
    expect(find.textContaining('1405'), findsWidgets);
    expect(find.text('CC0-1.0'), findsOneWidget);
    final firstJalaliMonth = find.byKey(const ValueKey('holiday-month-1405-1'));
    expect(firstJalaliMonth, findsOneWidget);
    await tester.scrollUntilVisible(
      firstJalaliMonth,
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(firstJalaliMonth);
    await tester.pumpAndSettle();
    expect(
      find.text('2 remaining of 4 consecutive official holidays'),
      findsOneWidget,
    );
    expect(find.textContaining('3 Farvardin 1405'), findsWidgets);
    expect(find.textContaining('عید سعید فطر'), findsNothing);
    expect(find.textContaining('عید نوروز - روز سوم'), findsOneWidget);
    final thirdJalaliMonth = find.byKey(const ValueKey('holiday-month-1405-3'));
    await tester.scrollUntilVisible(
      thirdJalaliMonth,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(thirdJalaliMonth);
    await tester.pumpAndSettle();
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('holiday-month-toggle-1405-1')),
          )
          .getSemanticsData()
          .flagsCollection
          .isExpanded,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('holiday-month-toggle-1405-3')),
          )
          .getSemanticsData()
          .flagsCollection
          .isExpanded,
      Tristate.isTrue,
    );
    expect(find.textContaining('6 Khordad 1405'), findsOneWidget);
  });

  testWidgets('availability page saves and removes working hours', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 17),
      demoSettings: const DemoSettings(),
    );
    final commitment = KnownCommitment(
      id: SecureUuidV4Generator().next(),
      subject: AvailabilitySubject.user,
      provenance: AvailabilityProvenance.userEntered,
      date: LocalDate(2026, 12, 17),
      startTime: LocalTime(9, 0),
      endTime: LocalTime(10, 0),
      timeZoneId: TimeZoneId.parse('UTC'),
    );
    app.scheduling.saveCommitment(commitment);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          localTimeZoneIdProvider.overrideWith(
            (_) async => TimeZoneId.parse('Asia/Tehran'),
          ),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AvailabilityPage(
            application: app,
            onBack: () {},
            timezoneSearchIndex: TogetherTimezoneSearchIndex.parseFixtureJson(
              jsonEncode({
                'locations': const [],
                'timezoneIds': const [
                  ['UTC', 'UTC'],
                  ['Asia/Tehran', 'Asia/Tehran'],
                ],
              }),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('availability-create-my-schedule')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Save hours'), findsOneWidget);
    await _chooseTimezone(
      tester,
      const ValueKey('working-hours-timezone'),
      'UTC',
      const ValueKey('timezone-option-UTC-UTC'),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('working-hours-save')),
    );
    await tester.tap(find.byKey(const ValueKey('working-hours-save')));
    await tester.pumpAndSettle();
    final savedRule =
        (await app.scheduling.watchAvailability().first).rules.single;
    expect(savedRule.startTime, LocalTime(9, 0));
    expect(savedRule.endTime, LocalTime(17, 0));
    expect(find.text('UTC'), findsOneWidget);

    var values = await app.scheduling.watchAvailability().first;
    final originalRule = values.rules.single;
    final myScheduleMenu = find.byTooltip('More actions for my schedule');
    await tester.ensureVisible(myScheduleMenu);
    await tester.tap(myScheduleMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Update hours'), findsOneWidget);
    await _chooseTimezone(
      tester,
      const ValueKey('working-hours-timezone'),
      'Asia/Tehran',
      const ValueKey('timezone-option-Asia/Tehran-Asia/Tehran'),
    );
    await tester.tap(find.byKey(const ValueKey('working-hours-save')));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(1));
    expect(values.rules.single.id, originalRule.id);
    expect(values.rules.single.timeZoneId.value, 'Asia/Tehran');

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('availability-create-her-shared-schedule')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('availability-create-her-shared-schedule')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Shared working hours'), findsOneWidget);
    expect(
      find.textContaining('Her timezone must be supplied, not inferred.'),
      findsOneWidget,
    );
    expect(find.text('Save hours'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('working-hours-save')));
    await tester.pumpAndSettle();
    expect(find.text('Shared working hours'), findsOneWidget);
    await _chooseTimezone(
      tester,
      const ValueKey('working-hours-timezone'),
      'Asia/Tehran',
      const ValueKey('timezone-option-Asia/Tehran-Asia/Tehran'),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('working-hours-save')),
    );
    await tester.tap(find.byKey(const ValueKey('working-hours-save')));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(2));
    expect(values.rules.last.subject, AvailabilitySubject.partner);
    expect(
      values.rules.last.provenance,
      AvailabilityProvenance.partnerSharedManually,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('availability-unavailable-days')),
    );
    await tester.tap(
      find.byKey(const ValueKey('availability-unavailable-days')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add unavailable day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.exceptions, hasLength(1));
    final originalException = values.exceptions.single;
    final exceptionCard = find.byKey(
      ValueKey('availability-exception-${originalException.id.value}'),
    );
    await tester.ensureVisible(exceptionCard);
    await tester.tap(exceptionCard);
    await tester.pumpAndSettle();
    await tester.tap(find.text('18'));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.exceptions, hasLength(1));
    expect(values.exceptions.single.id, originalException.id);
    expect(values.exceptions.single.date.year, 2026);
    expect(values.exceptions.single.date.month, 12);
    expect(values.exceptions.single.date.day, 18);
    expect(find.byTooltip('More actions for unavailable day'), findsOneWidget);

    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(2));
    expect(values.exceptions, hasLength(1));

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('availability-known-commitments')),
    );
    await tester.tap(
      find.byKey(const ValueKey('availability-known-commitments')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('2026').first);
    await tester.tap(find.textContaining('2026').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit commitment'), findsOneWidget);
    await _chooseTimezone(
      tester,
      const ValueKey('commitment-timezone'),
      'Asia/Tehran',
      const ValueKey('timezone-option-Asia/Tehran-Asia/Tehran'),
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.commitments, hasLength(1));
    expect(values.commitments.single.id, commitment.id);
    expect(values.commitments.single.timeZoneId.value, 'Asia/Tehran');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('availability-known-commitments')),
    );
    await tester.tap(
      find.byKey(const ValueKey('availability-known-commitments')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions for commitment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete commitment'));
    await tester.pumpAndSettle();
    expect(find.text('Delete commitment?'), findsOneWidget);
    expect(values.commitments, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('commitment-confirm-delete')));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.commitments, isEmpty);
  });
}

Future<void> _chooseTimezone(
  WidgetTester tester,
  Key fieldKey,
  String query,
  Key resultKey,
) async {
  await tester.tap(find.byKey(fieldKey));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('together-timezone-search')),
    query,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(resultKey));
  await tester.pumpAndSettle();
}
