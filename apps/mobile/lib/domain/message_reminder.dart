import 'value_types.dart';

enum MessageReminderScheduleKind { specificDate, occasionRelative }

enum MessageReminderOffset {
  onTheDay(0, 'On the day'),
  oneDayBefore(1, '1 day before'),
  threeDaysBefore(3, '3 days before'),
  sevenDaysBefore(7, '7 days before');

  const MessageReminderOffset(this.daysBefore, this.label);
  final int daysBefore;
  final String label;
}

enum MessageReminderStatus { active, paused, suspended, cancelled, completed }

/// A session-only reminder associated with one authored message.
///
/// Notification delivery is deliberately outside this contract. The record
/// captures the user's configured schedule and its lifecycle only.
final class MessageReminder {
  MessageReminder._({
    required this.id,
    required this.messageId,
    required this.scheduleKind,
    required this.time,
    required this.timeZoneId,
    required this.createdAt,
    required this.modifiedAt,
    required this.status,
    this.date,
    this.occasionId,
    this.offset,
  }) {
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Reminder modification cannot predate creation.');
    }
    if (scheduleKind == MessageReminderScheduleKind.specificDate) {
      if (date == null || occasionId != null || offset != null) {
        throw ArgumentError('Specific reminders require only a date.');
      }
    } else if (date != null || occasionId == null || offset == null) {
      throw ArgumentError('Occasion reminders require an occasion and offset.');
    }
  }

  factory MessageReminder.specificDate({
    required UuidV4 id,
    required UuidV4 messageId,
    required LocalDate date,
    required LocalTime time,
    required TimeZoneId timeZoneId,
    required UtcInstant createdAt,
    required UtcInstant modifiedAt,
    MessageReminderStatus status = MessageReminderStatus.active,
  }) => MessageReminder._(
    id: id,
    messageId: messageId,
    scheduleKind: MessageReminderScheduleKind.specificDate,
    date: date,
    time: time,
    timeZoneId: timeZoneId,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
    status: status,
  );

  factory MessageReminder.occasionRelative({
    required UuidV4 id,
    required UuidV4 messageId,
    required UuidV4 occasionId,
    required MessageReminderOffset offset,
    required LocalTime time,
    required TimeZoneId timeZoneId,
    required UtcInstant createdAt,
    required UtcInstant modifiedAt,
    MessageReminderStatus status = MessageReminderStatus.active,
  }) => MessageReminder._(
    id: id,
    messageId: messageId,
    scheduleKind: MessageReminderScheduleKind.occasionRelative,
    occasionId: occasionId,
    offset: offset,
    time: time,
    timeZoneId: timeZoneId,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
    status: status,
  );

  final UuidV4 id;
  final UuidV4 messageId;
  final MessageReminderScheduleKind scheduleKind;
  final LocalDate? date;
  final UuidV4? occasionId;
  final MessageReminderOffset? offset;
  final LocalTime time;
  final TimeZoneId timeZoneId;
  final MessageReminderStatus status;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;

  bool get isPending =>
      status == MessageReminderStatus.active ||
      status == MessageReminderStatus.paused ||
      status == MessageReminderStatus.suspended;

  LocalTime get resolvedTime => time;

  LocalDate resolveDate(LocalDate? occasionDate) {
    if (scheduleKind == MessageReminderScheduleKind.specificDate) {
      return date!;
    }
    final source =
        occasionDate ?? (throw StateError('Occasion is unavailable.'));
    return _subtractDays(source, offset!.daysBefore);
  }

  MessageReminder pause(UtcInstant at) =>
      _with(status: MessageReminderStatus.paused, modifiedAt: at);
  MessageReminder suspend(UtcInstant at) =>
      _with(status: MessageReminderStatus.suspended, modifiedAt: at);
  MessageReminder cancel(UtcInstant at) =>
      _with(status: MessageReminderStatus.cancelled, modifiedAt: at);
  MessageReminder complete(UtcInstant at) =>
      _with(status: MessageReminderStatus.completed, modifiedAt: at);

  MessageReminder resume(UtcInstant at) {
    if (status == MessageReminderStatus.cancelled ||
        status == MessageReminderStatus.completed) {
      return this;
    }
    return _with(status: MessageReminderStatus.active, modifiedAt: at);
  }

  MessageReminder _with({
    required MessageReminderStatus status,
    required UtcInstant modifiedAt,
  }) => MessageReminder._(
    id: id,
    messageId: messageId,
    scheduleKind: scheduleKind,
    date: date,
    occasionId: occasionId,
    offset: offset,
    time: time,
    timeZoneId: timeZoneId,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
    status: status,
  );

  static LocalDate _subtractDays(LocalDate value, int days) {
    final result = DateTime.utc(value.year, value.month, value.day - days);
    return LocalDate(result.year, result.month, result.day);
  }
}
