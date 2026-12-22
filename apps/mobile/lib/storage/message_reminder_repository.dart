import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/message_reminder.dart';
import '../domain/reminder_models.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

/// SQLCipher-backed reminder metadata and occurrence state. Message text is
/// never read by or copied into this repository.
final class DriftMessageReminderRepository
    implements MessageReminderRepository {
  DriftMessageReminderRepository(this.database, this.accessGuard);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<MessageReminder?> findById(UuidV4 id) => _guarded(() async {
    final rows = await database
        .customSelect(
          'SELECT * FROM message_reminders WHERE id = ?',
          variables: [Variable.withString(id.value)],
        )
        .get();
    return rows.isEmpty ? null : _reminder(rows.single.data);
  });

  @override
  Stream<List<MessageReminder>> watchAll() {
    accessGuard.ensureReady();
    final query = database.customSelect(
      'SELECT * FROM message_reminders ORDER BY created_at_micros, id',
      readsFrom: {database.messageReminders},
    );
    return query.watch().transform(
      StreamTransformer.fromHandlers(
        handleData: (rows, sink) {
          try {
            accessGuard.ensureReady();
            sink.add(List.unmodifiable(rows.map((row) => _reminder(row.data))));
          } on RepositoryFailure catch (failure) {
            sink.addError(failure);
          } on Object {
            sink.addError(
              const RepositoryFailure(RepositoryFailureCode.integrityFailure),
            );
          }
        },
        handleError: (_, _, sink) => sink.addError(
          const RepositoryFailure(RepositoryFailureCode.integrityFailure),
        ),
      ),
    );
  }

  @override
  Stream<List<MessageReminder>> watchForMessage(UuidV4 messageId) {
    accessGuard.ensureReady();
    final query = database.customSelect(
      'SELECT * FROM message_reminders WHERE message_id = ? ORDER BY created_at_micros, id',
      variables: [Variable.withString(messageId.value)],
      readsFrom: {database.messageReminders},
    );
    return query.watch().transform(
      StreamTransformer.fromHandlers(
        handleData: (rows, sink) {
          try {
            accessGuard.ensureReady();
            sink.add(List.unmodifiable(rows.map((row) => _reminder(row.data))));
          } on RepositoryFailure catch (failure) {
            sink.addError(failure);
          } on Object {
            sink.addError(
              const RepositoryFailure(RepositoryFailureCode.integrityFailure),
            );
          }
        },
        handleError: (_, _, sink) => sink.addError(
          const RepositoryFailure(RepositoryFailureCode.integrityFailure),
        ),
      ),
    );
  }

  @override
  Future<void> save(MessageReminder reminder, {required bool isNew}) =>
      _guarded(() async {
        final exists = await database
            .customSelect(
              'SELECT id FROM personal_messages WHERE id = ?',
              variables: [Variable.withString(reminder.messageId.value)],
            )
            .getSingleOrNull();
        if (exists == null) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
        final prior = await findById(reminder.id);
        if (isNew && prior != null || !isNew && prior == null) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        if (prior != null && prior.messageId != reminder.messageId) {
          throw const RepositoryFailure(
            RepositoryFailureCode.constraintViolation,
          );
        }
        final args = [
          reminder.id.value,
          reminder.messageId.value,
          reminder.scheduleKind.name,
          reminder.date?.toString(),
          reminder.occasionId?.value,
          reminder.offset?.daysBefore,
          reminder.time.toString(),
          reminder.timeZoneId.value,
          reminder.status.name,
          reminder.createdAt.microsecondsSinceEpoch,
          reminder.modifiedAt.microsecondsSinceEpoch,
        ];
        if (isNew) {
          await database.customStatement(
            'INSERT INTO message_reminders (id,message_id,schedule_kind_code,local_date,occasion_id,offset_days,local_time,time_zone_id,status_code,created_at_micros,modified_at_micros) VALUES (?,?,?,?,?,?,?,?,?,?,?)',
            args,
          );
        } else {
          await database.customStatement(
            'UPDATE message_reminders SET schedule_kind_code=?, local_date=?, occasion_id=?, offset_days=?, local_time=?, time_zone_id=?, status_code=?, modified_at_micros=? WHERE id=?',
            [
              reminder.scheduleKind.name,
              reminder.date?.toString(),
              reminder.occasionId?.value,
              reminder.offset?.daysBefore,
              reminder.time.toString(),
              reminder.timeZoneId.value,
              reminder.status.name,
              reminder.modifiedAt.microsecondsSinceEpoch,
              reminder.id.value,
            ],
          );
        }
      });

  @override
  Future<void> deleteForMessage(UuidV4 messageId) => _guarded(() async {
    await database.customStatement(
      'DELETE FROM message_reminders WHERE message_id = ?',
      [messageId.value],
    );
  });

  @override
  Future<void> suspendForOccasion(UuidV4 occasionId, UtcInstant at) =>
      _guarded(() async {
        await database.customStatement(
          "UPDATE message_reminders SET status_code='suspended', modified_at_micros=? WHERE occasion_id=? AND status_code IN ('active','paused','suspended')",
          [at.microsecondsSinceEpoch, occasionId.value],
        );
      });

  @override
  Future<List<ReminderOccurrence>> occurrences(
    ReminderOccurrenceQuery query,
  ) => _guarded(() async {
    final rows = await database
        .customSelect(
          'SELECT * FROM message_reminder_occurrences WHERE recurrence_date BETWEEN ? AND ?${query.reminderId == null ? '' : ' AND reminder_id = ?'} ORDER BY recurrence_date, reminder_id',
          variables: [
            Variable.withString(query.dateRange.startInclusive.toString()),
            Variable.withString(query.dateRange.endInclusive.toString()),
            if (query.reminderId != null)
              Variable.withString(query.reminderId!.value),
          ],
        )
        .get();
    return List.unmodifiable(rows.map((row) => _occurrence(row.data)));
  });

  @override
  Future<void> reconcile({
    required Iterable<MessageReminder> reminders,
    required Map<UuidV4, LocalDate> occasionDates,
    required LocalDate startInclusive,
    required LocalDate endInclusive,
    required UtcInstant now,
  }) => _guarded(() async {
    await database.transaction(() async {
      final desired = <String, (MessageReminder, LocalDate)>{};
      for (final reminder in reminders) {
        if (reminder.status != MessageReminderStatus.active) continue;
        LocalDate date;
        try {
          date = reminder.resolveDate(
            reminder.occasionId == null
                ? null
                : occasionDates[reminder.occasionId],
          );
        } on StateError {
          continue;
        }
        if (date.compareTo(startInclusive) < 0 ||
            date.compareTo(endInclusive) > 0) {
          continue;
        }
        // A date/time remains a civil-time decision for the Android adapter;
        // avoid comparing it to device-local time under a different zone.
        desired['${reminder.id.value}|$date'] = (reminder, date);
      }

      final existing = await database
          .customSelect('SELECT * FROM message_reminder_occurrences')
          .get();
      final known = {
        for (final row in existing)
          '${row.read<String>('reminder_id')}|${row.read<String>('recurrence_date')}':
              row.data,
      };
      for (final entry in desired.entries) {
        final (reminder, date) = entry.value;
        final old = known[entry.key];
        final id =
            old?['id'] as String? ?? SecureUuidV4Generator().next().value;
        final priorNotification = old?['notification_id'] as int?;
        final oldState = old?['delivery_state_code'] as String?;
        final state = switch (oldState) {
          'delivered' => 'delivered',
          'scheduled' => 'scheduled',
          'pending' => 'pending',
          _ => 'pending',
        };
        final decision = _decision(reminder, date, now);
        if (old == null) {
          await database.customStatement(
            'INSERT INTO message_reminder_occurrences (id,reminder_id,recurrence_date,decision_json,notification_id,delivery_state_code) VALUES (?,?,?,?,?,?)',
            [
              id,
              reminder.id.value,
              date.toString(),
              jsonEncode(decision),
              null,
              state,
            ],
          );
        } else {
          await database.customStatement(
            'UPDATE message_reminder_occurrences SET decision_json=?, notification_id=?, delivery_state_code=? WHERE id=?',
            [jsonEncode(decision), priorNotification, state, id],
          );
        }
      }
      final desiredKeys = desired.keys.toSet();
      for (final row in existing) {
        final key =
            '${row.read<String>('reminder_id')}|${row.read<String>('recurrence_date')}';
        if (!desiredKeys.contains(key) &&
            (row.read<String>('delivery_state_code') == 'pending' ||
                row.read<String>('delivery_state_code') == 'scheduled')) {
          await database.customStatement(
            "UPDATE message_reminder_occurrences SET delivery_state_code='cancelled' WHERE id=?",
            [row.read<String>('id')],
          );
        }
      }
    });
  });

  @override
  Future<void> updateOccurrence(ReminderOccurrence occurrence) =>
      _guarded(() async {
        await database.customStatement(
          'UPDATE message_reminder_occurrences SET notification_id=?, delivery_state_code=? WHERE id=?',
          [
            occurrence.notificationId,
            occurrence.deliveryState.name,
            occurrence.id.value,
          ],
        );
      });

  static Map<String, Object?> _decision(
    MessageReminder reminder,
    LocalDate date,
    UtcInstant now,
  ) => {
    'date': date.toString(),
    'time': reminder.time.toString(),
    'timeZoneId': reminder.timeZoneId.value,
    'decidedAt': now.microsecondsSinceEpoch,
    'inputFingerprint':
        '${reminder.scheduleKind.name}|${date.toString()}|${reminder.time}|${reminder.timeZoneId.value}',
  };

  static MessageReminder _reminder(Map<String, dynamic> row) {
    final kind = MessageReminderScheduleKind.values.byName(
      row['schedule_kind_code'] as String,
    );
    final common = {
      'id': UuidV4.fromJson(row['id']),
      'messageId': UuidV4.fromJson(row['message_id']),
      'time': LocalTime.parse(row['local_time'] as String),
      'timeZoneId': TimeZoneId.parse(row['time_zone_id'] as String),
      'createdAt': UtcInstant.fromMicrosecondsSinceEpoch(
        row['created_at_micros'] as int,
      ),
      'modifiedAt': UtcInstant.fromMicrosecondsSinceEpoch(
        row['modified_at_micros'] as int,
      ),
      'status': MessageReminderStatus.values.byName(
        row['status_code'] as String,
      ),
    };
    if (kind == MessageReminderScheduleKind.specificDate) {
      return MessageReminder.specificDate(
        id: common['id'] as UuidV4,
        messageId: common['messageId'] as UuidV4,
        date: LocalDate.parse(row['local_date'] as String),
        time: common['time'] as LocalTime,
        timeZoneId: common['timeZoneId'] as TimeZoneId,
        createdAt: common['createdAt'] as UtcInstant,
        modifiedAt: common['modifiedAt'] as UtcInstant,
        status: common['status'] as MessageReminderStatus,
      );
    }
    final days = row['offset_days'] as int;
    return MessageReminder.occasionRelative(
      id: common['id'] as UuidV4,
      messageId: common['messageId'] as UuidV4,
      occasionId: UuidV4.fromJson(row['occasion_id']),
      offset: MessageReminderOffset.values.firstWhere(
        (value) => value.daysBefore == days,
      ),
      time: common['time'] as LocalTime,
      timeZoneId: common['timeZoneId'] as TimeZoneId,
      createdAt: common['createdAt'] as UtcInstant,
      modifiedAt: common['modifiedAt'] as UtcInstant,
      status: common['status'] as MessageReminderStatus,
    );
  }

  static ReminderOccurrence _occurrence(Map<String, dynamic> row) {
    final decisionData = row['decision_json'] == null
        ? null
        : jsonDecode(row['decision_json'] as String) as Map<String, dynamic>;
    final decision = decisionData == null
        ? null
        : ReminderSchedulingDecision(
            selectedDate: LocalDate.parse(decisionData['date'] as String),
            selectedTime: LocalTime.parse(decisionData['time'] as String),
            timeZoneId: TimeZoneId.parse(decisionData['timeZoneId'] as String),
            decidedAt: UtcInstant.fromMicrosecondsSinceEpoch(
              decisionData['decidedAt'] as int,
            ),
            inputFingerprint: decisionData['inputFingerprint'] as String,
          );
    return ReminderOccurrence(
      id: UuidV4.fromJson(row['id']),
      reminderId: UuidV4.fromJson(row['reminder_id']),
      recurrenceDate: LocalDate.parse(row['recurrence_date'] as String),
      stageId: 'message',
      decision: decision,
      notificationId: row['notification_id'] as int?,
      deliveryState: ReminderDeliveryState.values.byName(
        row['delivery_state_code'] as String,
      ),
    );
  }

  Future<T> _guarded<T>(Future<T> Function() work) async {
    accessGuard.ensureReady();
    try {
      final result = await work();
      accessGuard.ensureReady();
      return result;
    } on RepositoryFailure {
      rethrow;
    } on Object {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
  }
}
