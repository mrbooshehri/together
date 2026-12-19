import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/reminders_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('general reminder saves a deterministic interval definition', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 17),
      demoSettings: const DemoSettings(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RemindersPage(application: app, onBack: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No reminders yet.'), findsOneWidget);

    await tester.tap(find.text('Add a general reminder'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Plan a small surprise');
    await tester.tap(find.text('About every week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About every 3 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Plan a small surprise'), findsWidgets);
    expect(find.textContaining('Delivery not scheduled'), findsWidgets);
    expect(find.textContaining('Dec 17, 2026'), findsOneWidget);
    final reminders = await app.scheduling.watchReminderDefinitions().first;
    expect(reminders, hasLength(1));
    final trigger = reminders.single.trigger as SpontaneousReminderTrigger;
    expect(trigger.minimumIntervalDays, 3);
    expect(trigger.maximumIntervalDays, 3);
    expect(
      reminders.single.recurrence.frequency,
      ReminderRecurrenceFrequency.daily,
    );
    expect(reminders.single.recurrence.interval, 3);
    expect(reminders.single.enabled, isTrue);
  });

  testWidgets('occasion reminder saves and can be disabled', (tester) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 17),
      demoSettings: const DemoSettings(),
    );
    final occasion = Occasion(
      id: UuidV4.parse('12345678-1234-4234-8234-123456789abc'),
      title: 'Synthetic anniversary',
      date: LocalDate(2026, 12, 24),
    );
    await app.scheduling.saveOccasion(occasion);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RemindersPage(application: app, onBack: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add an occasion reminder'));
    await tester.pumpAndSettle();
    expect(find.text('1 hour before'), findsNothing);
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Occasion reminder'), findsOneWidget);
    expect(find.text('Enter a reminder name to continue.'), findsOneWidget);
    expect(await app.scheduling.watchReminderDefinitions().first, isEmpty);
    await tester.enterText(find.byType(TextField), 'Synthetic reminder');
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Occasion reminder'), findsNothing);
    expect(
      (await app.scheduling.watchReminderDefinitions().first).single.title,
      'Synthetic reminder',
    );
    expect(find.text('Synthetic reminder'), findsWidgets);
    expect(find.textContaining('Delivery not scheduled'), findsWidgets);
    expect(find.textContaining('Dec 23, 2026'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disable reminder'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Disabled'), findsOneWidget);
  });
}
