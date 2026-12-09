import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/personal_message.dart';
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

  Widget harness(ApplicationSessions app) => ProviderScope(
    overrides: [
      databasePersistenceGateProvider.overrideWithValue(false),
      appClockProvider.overrideWithValue(() => now),
      localTimeZoneIdProvider.overrideWith(
        (ref) async => TimeZoneId.parse('UTC'),
      ),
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
}
