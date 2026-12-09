import 'package:flutter_test/flutter_test.dart';

import 'package:together/domain/message_reminder.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/scheduling_sessions.dart';

void main() {
  final messageId = UuidV4.parse('11111111-1111-4111-8111-111111111111');
  final created = UtcInstant.fromMicrosecondsSinceEpoch(1000);

  MessageReminder reminder(
    String id, {
    UuidV4? target,
    MessageReminderStatus status = MessageReminderStatus.active,
  }) => MessageReminder.specificDate(
    id: UuidV4.parse(id),
    messageId: target ?? messageId,
    date: LocalDate(2030, 5, 10),
    time: LocalTime(10, 0),
    timeZoneId: TimeZoneId.parse('UTC'),
    createdAt: created,
    modifiedAt: created,
    status: status,
  );

  test('one message can own multiple independent reminders', () async {
    final session = SchedulingApplicationSession();
    final first = reminder('22222222-2222-4222-8222-222222222222');
    final second = reminder('33333333-3333-4333-8333-333333333333');
    await session.saveMessageReminder(
      first,
      now: created,
      currentTimeZone: first.timeZoneId,
    );
    await session.saveMessageReminder(
      second,
      now: created,
      currentTimeZone: second.timeZoneId,
    );

    final values = await session.watchMessageReminders(messageId).first;
    expect(values.map((item) => item.id).toSet(), {first.id, second.id});

    await session.updateMessageReminder(
      first.pause(created),
      now: created,
      currentTimeZone: first.timeZoneId,
    );
    final updated = await session.watchMessageReminders(messageId).first;
    expect(
      updated.singleWhere((item) => item.id == first.id).status,
      MessageReminderStatus.paused,
    );
    expect(
      updated.singleWhere((item) => item.id == second.id).status,
      MessageReminderStatus.active,
    );
  });

  test('message lifecycle operations affect only pending reminders', () async {
    final session = SchedulingApplicationSession();
    final pending = reminder('22222222-2222-4222-8222-222222222222');
    final done = reminder(
      '33333333-3333-4333-8333-333333333333',
      status: MessageReminderStatus.completed,
    );
    await session.saveMessageReminder(
      pending,
      now: created,
      currentTimeZone: pending.timeZoneId,
    );
    await session.saveMessageReminder(
      done,
      now: created,
      currentTimeZone: done.timeZoneId,
    );
    await session.completeMessageReminders(messageId, created);

    final values = await session.watchMessageReminders(messageId).first;
    expect(
      values.singleWhere((item) => item.id == pending.id).status,
      MessageReminderStatus.completed,
    );
    expect(
      values.singleWhere((item) => item.id == done.id).status,
      MessageReminderStatus.completed,
    );
  });

  test('deleting an occasion suspends linked message reminders', () async {
    final session = SchedulingApplicationSession();
    final occasionId = UuidV4.parse('44444444-4444-4444-8444-444444444444');
    final linked = MessageReminder.occasionRelative(
      id: UuidV4.parse('22222222-2222-4222-8222-222222222222'),
      messageId: messageId,
      occasionId: occasionId,
      offset: MessageReminderOffset.oneDayBefore,
      time: LocalTime(10, 0),
      timeZoneId: TimeZoneId.parse('UTC'),
      createdAt: created,
      modifiedAt: created,
    );
    await session.saveOccasion(
      Occasion(
        id: occasionId,
        title: 'Anniversary',
        date: LocalDate(2030, 5, 10),
      ),
    );
    await session.saveMessageReminder(
      linked,
      now: created,
      currentTimeZone: linked.timeZoneId,
    );
    await session.deleteOccasion(occasionId, at: created);

    final values = await session.watchMessageReminders(messageId).first;
    expect(values.single.status, MessageReminderStatus.suspended);
  });

  test('occasion date edits recalculate the message reminder date', () async {
    final session = SchedulingApplicationSession();
    final occasionId = UuidV4.parse('45555555-5555-4555-8555-555555555555');
    final linked = MessageReminder.occasionRelative(
      id: UuidV4.parse('25555555-5555-4555-8555-555555555555'),
      messageId: messageId,
      occasionId: occasionId,
      offset: MessageReminderOffset.threeDaysBefore,
      time: LocalTime(10, 0),
      timeZoneId: TimeZoneId.parse('UTC'),
      createdAt: created,
      modifiedAt: created,
    );
    await session.saveOccasion(
      Occasion(
        id: occasionId,
        title: 'Anniversary',
        date: LocalDate(2030, 5, 10),
      ),
    );
    await session.saveMessageReminder(
      linked,
      now: created,
      currentTimeZone: linked.timeZoneId,
    );
    expect(
      linked.resolveDate((await session.findOccasion(occasionId))!.date),
      LocalDate(2030, 5, 7),
    );

    await session.saveOccasion(
      Occasion(
        id: occasionId,
        title: 'Anniversary',
        date: LocalDate(2030, 5, 20),
      ),
    );
    final current = await session.findMessageReminder(linked.id);
    expect(
      current!.resolveDate((await session.findOccasion(occasionId))!.date),
      LocalDate(2030, 5, 17),
    );
    expect(current.id, linked.id);
  });

  test(
    'active reminder creation rejects past schedules and unknown zones',
    () async {
      final session = SchedulingApplicationSession();
      final now = UtcInstant.fromDateTime(DateTime.now());
      final localNow = now.toDateTime().toLocal();
      final yesterdayDate = DateTime(
        localNow.year,
        localNow.month,
        localNow.day - 1,
      );
      final yesterday = LocalDate(
        yesterdayDate.year,
        yesterdayDate.month,
        yesterdayDate.day,
      );
      final past = MessageReminder.specificDate(
        id: UuidV4.parse('52222222-2222-4222-8222-222222222222'),
        messageId: messageId,
        date: yesterday,
        time: LocalTime(0, 0),
        timeZoneId: TimeZoneId.parse('UTC'),
        createdAt: now,
        modifiedAt: now,
      );
      await expectLater(
        session.saveMessageReminder(
          past,
          now: now,
          currentTimeZone: past.timeZoneId,
        ),
        throwsA(
          isA<RepositoryFailure>().having(
            (value) => value.code,
            'failure code',
            RepositoryFailureCode.constraintViolation,
          ),
        ),
      );

      final zoneMismatch = reminder('62222222-2222-4222-8222-222222222222');
      await expectLater(
        session.saveMessageReminder(
          zoneMismatch,
          now: now,
          currentTimeZone: TimeZoneId.parse('Europe/Tehran'),
        ),
        throwsA(
          isA<RepositoryFailure>().having(
            (value) => value.code,
            'failure code',
            RepositoryFailureCode.temporarilyUnavailable,
          ),
        ),
      );
    },
  );
}
