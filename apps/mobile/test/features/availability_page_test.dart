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
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('availability shows bundled Iran holidays with dual dates', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 17),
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
    await tester.pumpAndSettle();
    final holidaysEntry = find.text('Public holidays');
    await tester.scrollUntilVisible(
      holidaysEntry,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(holidaysEntry);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Nearby weekends are not counted as official holidays',
      ),
      findsOneWidget,
    );
    final firstJalaliMonth = find.byKey(const ValueKey('holiday-month-1405-1'));
    expect(firstJalaliMonth, findsOneWidget);
    await tester.tap(firstJalaliMonth);
    await tester.pumpAndSettle();
    expect(find.text('4 consecutive official holidays'), findsOneWidget);
    expect(
      find.text('Iran · Solar Hijri year 1405 (21 Mar 2026–20 Mar 2027)'),
      findsOneWidget,
    );
    expect(find.textContaining('1 Farvardin 1405'), findsOneWidget);
    expect(find.textContaining('عید سعید فطر'), findsWidgets);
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
    await tester.scrollUntilVisible(
      find.textContaining('CC0-1.0'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('CC0-1.0'), findsWidgets);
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
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AvailabilityPage(application: app, onBack: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('availability-add-personal-hours')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save working hours'));
    await tester.pumpAndSettle();
    expect(find.textContaining('09:00–17:00'), findsOneWidget);
    expect(find.textContaining('Timezone: UTC'), findsOneWidget);

    var values = await app.scheduling.watchAvailability().first;
    final originalRule = values.rules.single;
    await tester.ensureVisible(find.byTooltip('Edit working hours'));
    await tester.tap(find.byTooltip('Edit working hours'));
    await tester.pumpAndSettle();
    expect(find.text('Update working hours'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Asia/Tehran');
    await tester.tap(find.text('Update working hours'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(1));
    expect(values.rules.single.id, originalRule.id);
    expect(values.rules.single.timeZoneId.value, 'Asia/Tehran');

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('availability-add-shared-hours')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('availability-add-shared-hours')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Shared working hours'), findsOneWidget);
    await tester.tap(find.text('Save working hours'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(2));
    expect(values.rules.last.subject, AvailabilitySubject.partner);
    expect(
      values.rules.last.provenance,
      AvailabilityProvenance.partnerSharedManually,
    );

    await tester.tap(find.text('Add unavailable day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unavailable'), findsOneWidget);
    values = await app.scheduling.watchAvailability().first;
    expect(values.exceptions, hasLength(1));
    final originalException = values.exceptions.single;
    await tester.ensureVisible(find.byTooltip('Edit exception'));
    await tester.tap(find.byTooltip('Edit exception'));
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
    expect(find.byTooltip('Delete exception'), findsOneWidget);

    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(2));
    expect(values.exceptions, hasLength(1));

    await tester.ensureVisible(find.byTooltip('Edit commitment'));
    await tester.tap(find.byTooltip('Edit commitment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Asia/Tehran');
    await tester.tap(find.text('Update commitment'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.commitments, hasLength(1));
    expect(values.commitments.single.id, commitment.id);
    expect(values.commitments.single.timeZoneId.value, 'Asia/Tehran');

    await tester.ensureVisible(find.byTooltip('Delete commitment'));
    await tester.tap(find.byTooltip('Delete commitment'));
    await tester.pumpAndSettle();
    values = await app.scheduling.watchAvailability().first;
    expect(values.commitments, isEmpty);
  });
}
