import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/message_reminder.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/reminders_page.dart';
import 'package:together/features/calendar/calendar_event_card.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets(
    'message reminders appear without exposing message content and open their owner',
    (tester) async {
      final now = DateTime.utc(2026, 12, 17, 12);
      final app = ApplicationSessions.create(
        clock: () => now,
        demoSettings: const DemoSettings(),
      );
      final messageId = UuidV4.parse('12345678-1234-4234-8234-000000000051');
      app.messages.save(
        PersonalMessage(
          id: messageId,
          title: 'Private synthetic title',
          body: 'Private synthetic body',
          category: MessageCategory.builtIn(MessageBuiltInCategory.justBecause),
          privateNote: null,
          occasionId: null,
          status: MessageStatus.saved,
          createdAt: UtcInstant.fromDateTime(now),
          modifiedAt: UtcInstant.fromDateTime(now),
        ),
        isNew: true,
      );
      await app.scheduling.saveMessageReminder(
        MessageReminder.specificDate(
          id: UuidV4.parse('12345678-1234-4234-8234-000000000052'),
          messageId: messageId,
          date: LocalDate(2026, 12, 25),
          time: LocalTime(10, 30),
          timeZoneId: TimeZoneId.parse('UTC'),
          createdAt: UtcInstant.fromDateTime(now),
          modifiedAt: UtcInstant.fromDateTime(now),
        ),
        now: UtcInstant.fromDateTime(now),
        currentTimeZone: TimeZoneId.parse('UTC'),
      );
      UuidV4? opened;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RemindersPage(
              application: app,
              onBack: () {},
              onOpenMessage: (id) => opened = id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final messageReminder = find.text('Message reminder');
      await tester.scrollUntilVisible(
        messageReminder,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(messageReminder);
      await tester.pumpAndSettle();
      expect(messageReminder, findsOneWidget);
      expect(find.textContaining('Dec 25, 2026'), findsOneWidget);
      expect(find.textContaining('10:30'), findsOneWidget);
      expect(find.text('Private synthetic title'), findsNothing);
      expect(find.text('Private synthetic body'), findsNothing);
      await tester.tap(messageReminder);
      expect(opened, messageId);
      await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
      await tester.pumpAndSettle();
      final generalFilter = find.byKey(
        const ValueKey('reminder-filter-general'),
      );
      expect(generalFilter, findsOneWidget);
      await tester.tap(generalFilter);
      await tester.pumpAndSettle();
      expect(find.text('Message reminder'), findsNothing);
      final messagesFilter = find.byKey(
        const ValueKey('reminder-filter-messages'),
      );
      await tester.ensureVisible(messagesFilter);
      await tester.pumpAndSettle();
      await tester.tap(messagesFilter);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        messageReminder,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(messageReminder);
      await tester.pumpAndSettle();
      expect(messageReminder, findsOneWidget);
      expect(
        (await app.scheduling.watchMessageReminders(messageId).first),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'Messages filter gives an empty state and canonical Message Treasury access',
    (tester) async {
      final app = ApplicationSessions.create(
        clock: () => DateTime.utc(2026, 12, 17),
        demoSettings: const DemoSettings(),
      );
      var openedTreasury = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RemindersPage(
              application: app,
              onBack: () {},
              onOpenMessageTreasury: () => openedTreasury = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final filter = find.byKey(const ValueKey('reminder-filter-messages'));
      await tester.ensureVisible(filter);
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();

      expect(find.text('No message reminders yet.'), findsOneWidget);
      expect(find.text('Open Message Treasury'), findsOneWidget);
      expect(find.text('Coming up'), findsNothing);
      await tester.ensureVisible(find.text('Open Message Treasury'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Message Treasury'));
      expect(openedTreasury, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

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
    expect(
      find.byKey(const ValueKey('reminder-delivery-unavailable-notice')),
      findsOneWidget,
    );
    expect(find.text('No reminders yet.'), findsOneWidget);
    expect(find.text('Message reminders'), findsNothing);
    expect(find.text('Coming up'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('No reminders yet.'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No reminders yet.'), findsOneWidget);

    await tester.ensureVisible(find.text('Add reminder'));
    await tester.tap(find.text('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('General reminder'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Plan a small surprise');
    await tester.tap(find.text('About every week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About every 3 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Plan a small surprise'), findsWidgets);
    expect(find.textContaining('Delivery not scheduled'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Coming up'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(CalendarCompactDateTile), findsWidgets);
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
    final reminderId = reminders.single.id;

    await tester.ensureVisible(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Edit general reminder'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Plan a gentle surprise');
    await tester.tap(find.text('About every 3 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About every 2 weeks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update reminder'));
    await tester.pumpAndSettle();

    final updated =
        (await app.scheduling.watchReminderDefinitions().first).single;
    expect(updated.id, reminderId);
    expect(updated.title, 'Plan a gentle surprise');
    expect(updated.recurrence.anchorDate, LocalDate(2026, 12, 17));
    expect(updated.recurrence.interval, 14);
    final updatedTrigger = updated.trigger as SpontaneousReminderTrigger;
    expect(updatedTrigger.minimumIntervalDays, 14);
    expect(updatedTrigger.maximumIntervalDays, 14);
  });

  testWidgets(
    'occasion reminder option stays unavailable without an occasion',
    (tester) async {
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
      await tester.tap(find.text('Add reminder'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Add an occasion in Calendar'),
        findsOneWidget,
      );
      final occasionOption = find.ancestor(
        of: find.text('Occasion reminder'),
        matching: find.byType(InkWell),
      );
      expect(tester.widget<InkWell>(occasionOption.first).onTap, isNull);
      expect(await app.scheduling.watchReminderDefinitions().first, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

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
    await tester.ensureVisible(find.text('Add reminder'));
    await tester.tap(find.text('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Occasion reminder'));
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
    expect(find.text('Save reminder'), findsNothing);
    expect(
      (await app.scheduling.watchReminderDefinitions().first).single.title,
      'Synthetic reminder',
    );
    expect(find.text('Synthetic reminder'), findsWidgets);
    expect(find.textContaining('Delivery not scheduled'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('23'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('DEC'), findsWidgets);

    await tester.ensureVisible(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Edit occasion reminder'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Updated synthetic reminder',
    );
    await tester.tap(find.text('1 day before'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('On the day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update reminder'));
    await tester.pumpAndSettle();
    final updated =
        (await app.scheduling.watchReminderDefinitions().first).single;
    expect(updated.title, 'Updated synthetic reminder');
    expect(
      (updated.trigger as EventReminderTrigger).stages.single.offsetMinutes,
      0,
    );
    expect(find.text('24'), findsWidgets);

    await tester.ensureVisible(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disable reminder'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Disabled'), findsOneWidget);
    await tester.tap(find.byTooltip('Reminder options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable reminder'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enabled'), findsOneWidget);
  });

  testWidgets('upcoming reminders are ordered by projected date', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 17),
      demoSettings: const DemoSettings(),
    );
    for (final (suffix, title, day) in [
      (51, 'Later reminder', 20),
      (52, 'Earlier reminder', 18),
    ]) {
      final date = LocalDate(2026, 12, day);
      await app.scheduling.saveReminder(
        ReminderDefinition(
          id: UuidV4.parse(
            '12345678-1234-4234-8234-${suffix.toString().padLeft(12, '0')}',
          ),
          title: title,
          trigger: HabitReminderTrigger(
            minimumIntervalDays: 1,
            maximumIntervalDays: 1,
          ),
          recurrence: ReminderRecurrenceRule.once(date: date),
          createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
          modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
        ),
      );
    }
    final reconciled = app.scheduling.reconcileOccurrenceWindow(
      startInclusive: LocalDate(2026, 12, 17),
      endInclusive: LocalDate(2027, 1, 15),
      cycleConsentGranted: false,
    );
    expect(reconciled.created, hasLength(2));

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

    await tester.scrollUntilVisible(
      find.text('Earlier reminder'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Earlier reminder'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Coming up'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Coming up'));
    await tester.pumpAndSettle();
    final earlier = tester.getTopLeft(
      find.byKey(
        const ValueKey('reminder-preview-12345678-1234-4234-8234-000000000052'),
      ),
    );
    final later = tester.getTopLeft(
      find.byKey(
        const ValueKey('reminder-preview-12345678-1234-4234-8234-000000000051'),
      ),
    );
    expect(earlier.dy, lessThan(later.dy));
  });

  testWidgets(
    'Coming up groups by definition identity and expands exact additional occurrences',
    (tester) async {
      tester.view.physicalSize = const Size(393, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime(2026, 12, 17, 9);
      final app = ApplicationSessions.create(
        clock: () => now,
        demoSettings: const DemoSettings(),
      );
      final recurringId = UuidV4.parse('12345678-1234-4234-8234-000000000061');
      final onceId = UuidV4.parse('12345678-1234-4234-8234-000000000062');
      for (final (id, recurrence) in [
        (
          recurringId,
          ReminderRecurrenceRule.weekly(anchorDate: LocalDate(2026, 12, 18)),
        ),
        (onceId, ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 19))),
        (
          UuidV4.parse('12345678-1234-4234-8234-000000000063'),
          ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 20)),
        ),
        (
          UuidV4.parse('12345678-1234-4234-8234-000000000064'),
          ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 21)),
        ),
      ]) {
        await app.scheduling.saveReminder(
          ReminderDefinition(
            id: id,
            title: 'Same title, separate record',
            trigger: HabitReminderTrigger(
              minimumIntervalDays: 1,
              maximumIntervalDays: 1,
            ),
            recurrence: recurrence,
            createdAt: UtcInstant.fromDateTime(now),
            modifiedAt: UtcInstant.fromDateTime(now),
          ),
        );
      }
      final reconciliation = app.scheduling.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 17),
        endInclusive: LocalDate(2027, 1, 15),
        cycleConsentGranted: false,
      );
      expect(reconciliation.created, hasLength(8));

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
      await tester.scrollUntilVisible(
        find.text('Coming up'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final recurringCard = find.byKey(
        const ValueKey('reminder-preview-12345678-1234-4234-8234-000000000061'),
      );
      final onceCard = find.byKey(
        const ValueKey('reminder-preview-12345678-1234-4234-8234-000000000062'),
      );
      expect(recurringCard, findsOneWidget);
      expect(onceCard, findsOneWidget);
      expect(
        find.descendant(
          of: recurringCard,
          matching: find.text('Same title, separate record'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: onceCard,
          matching: find.text('Same title, separate record'),
        ),
        findsOneWidget,
      );
      expect(find.text('4 more occurrences'), findsOneWidget);
      expect(
        find.descendant(
          of: onceCard,
          matching: find.textContaining('occurrence'),
        ),
        findsNothing,
      );
      await tester.tap(find.text('4 more occurrences'));
      await tester.pump(const Duration(milliseconds: 240));
      await tester.pumpAndSettle();
      expect(find.text('Show less'), findsOneWidget);
      expect(find.textContaining('Dec 25, 2026'), findsOneWidget);
      expect(find.textContaining('Jan 1, 2027'), findsOneWidget);
      expect(find.text('View all 4 reminders'), findsOneWidget);
      await tester.ensureVisible(find.text('View all 4 reminders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View all 4 reminders'));
      await tester.pump(const Duration(milliseconds: 240));
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          const ValueKey(
            'reminder-preview-12345678-1234-4234-8234-000000000064',
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'unresolved occasion occurrences are not shown as expected dates',
    (tester) async {
      final now = DateTime(2026, 12, 17, 9);
      final app = ApplicationSessions.create(
        clock: () => now,
        demoSettings: const DemoSettings(),
      );
      final id = UuidV4.parse('12345678-1234-4234-8234-000000000075');
      await app.scheduling.saveReminder(
        ReminderDefinition(
          id: id,
          title: 'Unresolved synthetic reminder',
          trigger: EventReminderTrigger(
            occasionId: UuidV4.parse('12345678-1234-4234-8234-000000000076'),
            stages: [
              ReminderTriggerStage(id: 'occasion_lead', offsetMinutes: 0),
            ],
          ),
          recurrence: ReminderRecurrenceRule.once(
            date: LocalDate(2026, 12, 20),
          ),
          createdAt: UtcInstant.fromDateTime(now),
          modifiedAt: UtcInstant.fromDateTime(now),
        ),
      );
      app.scheduling.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 17),
        endInclusive: LocalDate(2027, 1, 15),
        cycleConsentGranted: false,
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
      await tester.scrollUntilVisible(
        find.text('Coming up'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey('reminder-preview-${id.value}')),
        findsNothing,
      );
      expect(
        find.text('Nothing coming up in the next 30 days.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
