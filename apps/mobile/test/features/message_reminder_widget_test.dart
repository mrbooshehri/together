import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/message_reminder.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
import 'package:together/features/messages/message_treasury_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final now = DateTime.utc(2029, 1, 1, 12);

  ApplicationSessions createApplication() {
    final app = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    app.messages.save(
      PersonalMessage(
        id: UuidV4.parse('11111111-1111-4111-8111-111111111111'),
        title: 'A note',
        body: 'Thinking of you.',
        category: MessageCategory.builtIn(MessageBuiltInCategory.justBecause),
        privateNote: null,
        occasionId: null,
        status: MessageStatus.saved,
        createdAt: UtcInstant.fromDateTime(now),
        modifiedAt: UtcInstant.fromDateTime(now),
      ),
      isNew: true,
    );
    return app;
  }

  Widget harness(
    ApplicationSessions app, {
    bool failFirstTimeZoneLookup = false,
  }) {
    var shouldFailTimeZoneLookup = failFirstTimeZoneLookup;
    return ProviderScope(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        appClockProvider.overrideWithValue(() => now),
        localTimeZoneIdProvider.overrideWith((ref) async {
          if (shouldFailTimeZoneLookup) {
            shouldFailTimeZoneLookup = false;
            throw StateError('Synthetic transient time-zone failure');
          }
          return TimeZoneId.parse('UTC');
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        darkTheme: TogetherTheme.dark(),
        home: MessageTreasuryPage(
          application: app,
          onBack: () {},
          onProfile: () {},
          bottomPadding: 80,
        ),
      ),
    );
  }

  testWidgets('details explains reminder purpose and opens the editor', (
    tester,
  ) async {
    final app = createApplication();
    await tester.pumpWidget(harness(app));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(ValueKey('message-card-${app.messages.messages.single.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('A moment to share'), findsOneWidget);
    expect(find.text('No reminders for this message yet.'), findsOneWidget);
    final add = find.byKey(const ValueKey('message-reminder-add'));
    await tester.ensureVisible(add);
    final addTapTarget = find.descendant(
      of: add,
      matching: find.byType(InkWell),
    );
    await tester.tap(addTapTarget);
    await tester.pumpAndSettle();

    expect(find.text('Add reminder'), findsWidgets);
    expect(find.text('Specific date'), findsOneWidget);
    expect(
      find.textContaining('This reminder is stored on this device'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing from message details opens the existing editor', (
    tester,
  ) async {
    final app = createApplication();
    final message = app.messages.messages.single;
    await tester.pumpWidget(harness(app));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('message-card-${message.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit message'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('message-body-field')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resuming a paused reminder awaits the device time zone', (
    tester,
  ) async {
    final app = createApplication();
    final message = app.messages.messages.single;
    final zone = TimeZoneId.parse('UTC');
    final at = UtcInstant.fromDateTime(now);
    final reminder = MessageReminder.specificDate(
      id: UuidV4.parse('22222222-2222-4222-8222-222222222222'),
      messageId: message.id,
      date: LocalDate(2029, 1, 3),
      time: LocalTime(20, 0),
      timeZoneId: zone,
      createdAt: at,
      modifiedAt: at,
      status: MessageReminderStatus.paused,
    );
    await app.scheduling.saveMessageReminder(
      reminder,
      now: at,
      currentTimeZone: zone,
    );

    await tester.pumpWidget(harness(app, failFirstTimeZoneLookup: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('message-card-${message.id}')));
    await tester.pumpAndSettle();
    final card = find.byKey(ValueKey('message-reminder-${reminder.id.value}'));
    await tester.ensureVisible(card);
    await tester.tap(
      find.descendant(of: card, matching: find.byType(ExpansionTile)),
    );
    await tester.pumpAndSettle();
    final resume = find.text('Resume');
    await tester.ensureVisible(resume);
    await tester.tap(resume);
    await tester.pumpAndSettle();
    expect(find.text('The device time zone is unavailable.'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();

    expect(find.text('The device time zone is unavailable.'), findsNothing);
    expect(
      app.scheduling.messageRemindersForMessage(message.id).single.status,
      MessageReminderStatus.active,
    );
  });
}
