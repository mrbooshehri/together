import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/domain/message_reminder.dart';
import 'package:together/features/messages/message_treasury_session.dart';
import 'package:together/features/messages/message_treasury_providers.dart';
import 'package:together/features/scheduling/scheduling_sessions.dart';

void main() {
  test(
    'message session publishes saved content and rejects duplicate categories',
    () async {
      final session = MessageTreasurySession();
      final values = <List<PersonalMessage>>[];
      final subscription = session.watchAll().listen(values.add);
      final category = session.addCustomCategory(
        name: 'Letters',
        id: UuidV4.parse('123e4567-e89b-42d3-a456-426614174000'),
      );
      expect(category.name, 'Letters');
      expect(
        () => session.addCustomCategory(
          name: ' letters ',
          id: UuidV4.parse('223e4567-e89b-42d3-a456-426614174000'),
        ),
        throwsA(isA<Exception>()),
      );
      final message = PersonalMessage(
        id: UuidV4.parse('323e4567-e89b-42d3-a456-426614174000'),
        title: 'A note',
        body: 'Thank you.',
        category: category,
        privateNote: null,
        occasionId: null,
        status: MessageStatus.saved,
        createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
        modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(2),
      );
      session.save(message, isNew: true);
      await Future<void>.delayed(Duration.zero);
      expect(values.last.single, message);
      await subscription.cancel();
    },
  );

  test(
    'sent, archive and delete choices coordinate pending reminders',
    () async {
      final messages = MessageTreasurySession();
      final scheduling = SchedulingApplicationSession();
      final commands = MessageTreasuryCommands(messages, scheduling);
      final now = UtcInstant.fromDateTime(DateTime.now());
      final messageId = UuidV4.parse('423e4567-e89b-42d3-a456-426614174000');
      final message = PersonalMessage(
        id: messageId,
        title: 'A note',
        body: 'Thinking of you.',
        category: MessageCategory.builtIn(MessageBuiltInCategory.justBecause),
        privateNote: null,
        occasionId: null,
        status: MessageStatus.saved,
        createdAt: now,
        modifiedAt: now,
      );
      messages.save(message, isNew: true);

      MessageReminder createReminder(String id) => MessageReminder.specificDate(
        id: UuidV4.parse(id),
        messageId: messageId,
        date: LocalDate(now.toDateTime().year + 1, 1, 1),
        time: LocalTime(10, 0),
        timeZoneId: TimeZoneId.parse('UTC'),
        createdAt: now,
        modifiedAt: now,
      );

      final sentReminder = createReminder(
        '523e4567-e89b-42d3-a456-426614174000',
      );
      await scheduling.saveMessageReminder(
        sentReminder,
        now: now,
        currentTimeZone: sentReminder.timeZoneId,
      );
      await commands.markSent(messageId, now, completePendingReminders: true);
      expect(messages.findById(messageId)!.sentAt, now);
      expect(
        (await scheduling.findMessageReminder(sentReminder.id))!.status,
        MessageReminderStatus.completed,
      );

      final archivedReminder = createReminder(
        '623e4567-e89b-42d3-a456-426614174000',
      );
      await scheduling.saveMessageReminder(
        archivedReminder,
        now: now,
        currentTimeZone: archivedReminder.timeZoneId,
      );
      await commands.archive(messageId, now, cancelPendingReminders: false);
      expect(
        (await scheduling.findMessageReminder(archivedReminder.id))!.status,
        MessageReminderStatus.active,
      );
      await commands.delete(messageId, now);
      expect(messages.findById(messageId), isNull);
      expect(
        (await scheduling.findMessageReminder(archivedReminder.id))!.status,
        MessageReminderStatus.cancelled,
      );
    },
  );
}
