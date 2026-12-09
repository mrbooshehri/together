import 'package:flutter_test/flutter_test.dart';

import 'package:together/domain/message_reminder.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final messageId = UuidV4.parse('11111111-1111-4111-8111-111111111111');
  final reminderId = UuidV4.parse('22222222-2222-4222-8222-222222222222');
  final occasionId = UuidV4.parse('33333333-3333-4333-8333-333333333333');
  final created = UtcInstant.fromMicrosecondsSinceEpoch(1000);
  final date = LocalDate(2030, 5, 10);
  final time = LocalTime(9, 30);

  test('specific message reminder preserves identity and schedule', () {
    final reminder = MessageReminder.specificDate(
      id: reminderId,
      messageId: messageId,
      date: date,
      time: time,
      timeZoneId: TimeZoneId.parse('UTC'),
      createdAt: created,
      modifiedAt: created,
    );

    expect(reminder.id, reminderId);
    expect(reminder.messageId, messageId);
    expect(reminder.resolveDate(null), date);
    expect(reminder.resolvedTime, time);
    expect(reminder.status, MessageReminderStatus.active);
  });

  test('occasion reminder resolves offset and rejects missing occasion', () {
    final reminder = MessageReminder.occasionRelative(
      id: reminderId,
      messageId: messageId,
      occasionId: occasionId,
      offset: MessageReminderOffset.threeDaysBefore,
      time: time,
      timeZoneId: TimeZoneId.parse('UTC'),
      createdAt: created,
      modifiedAt: created,
    );

    expect(reminder.resolveDate(LocalDate(2030, 5, 10)), LocalDate(2030, 5, 7));
    expect(() => reminder.resolveDate(null), throwsStateError);
  });

  test('status transitions do not silently reactivate cancelled reminders', () {
    final reminder = MessageReminder.specificDate(
      id: reminderId,
      messageId: messageId,
      date: date,
      time: time,
      timeZoneId: TimeZoneId.parse('UTC'),
      createdAt: created,
      modifiedAt: created,
    );

    expect(reminder.pause(created).status, MessageReminderStatus.paused);
    expect(
      reminder.cancel(created).resume(created).status,
      MessageReminderStatus.cancelled,
    );
  });
}
