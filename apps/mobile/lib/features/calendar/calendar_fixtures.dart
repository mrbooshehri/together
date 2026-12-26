import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'calendar_category.dart';

class CalendarEvent {
  const CalendarEvent({
    required this.title,
    required this.date,
    required this.category,
    required this.source,
    this.id,
    this.endDate,
    this.time,
    this.endTime,
    this.location,
    this.reminder,
    this.notes,
    this.actionable,
    this.eligibleForLookingAhead = false,
  });
  final String title;

  /// Stable identifier when supplied by a source or a shared demo fixture.
  final String? id;
  final DateTime date;

  /// Inclusive final civil date for an event spanning more than one day.
  final DateTime? endDate;
  final CalendarCategory category;
  final String source;
  final TimeOfDay? time;
  final TimeOfDay? endTime;
  final String? location;
  final String? reminder;
  final String? notes;

  /// Only explicit, temporary demo activities may be completed from Agenda.
  final bool? actionable;

  /// Whether this record is eligible for the non-committal Today preview.
  final bool eligibleForLookingAhead;
  bool get isAllDay => time == null;

  String timeLabel(BuildContext context) => time == null
      ? AppLocalizations.of(context)!.calendarAllDay
      : MaterialLocalizations.of(context).formatTimeOfDay(time!);

  String timeRangeLabel(BuildContext context) {
    final start = timeLabel(context);
    final end = endTime;
    if (time == null || end == null) return start;
    final localizations = MaterialLocalizations.of(context);
    return '${localizations.formatTimeOfDay(time!)} – '
        '${localizations.formatTimeOfDay(end)}';
  }
}

int compareCalendarEvents(CalendarEvent a, CalendarEvent b) {
  final date = DateUtils.dateOnly(a.date).compareTo(DateUtils.dateOnly(b.date));
  if (date != 0) return date;
  if (a.isAllDay != b.isAllDay) return a.isAllDay ? -1 : 1;
  if (a.isAllDay) return 0;
  return (a.time!.hour * 60 + a.time!.minute).compareTo(
    b.time!.hour * 60 + b.time!.minute,
  );
}

class CalendarDemoFixtures {
  const CalendarDemoFixtures._();
  static List<CalendarEvent> events(DateTime today) => [
    CalendarEvent(
      id: 'demo-personal-appointment',
      title: 'Personal appointment',
      date: today,
      time: const TimeOfDay(hour: 10, minute: 0),
      category: CalendarCategory.calendar,
      source: 'Personal calendar — Example',
    ),
    CalendarEvent(
      id: 'demo-together-call',
      title: 'Give her a call',
      date: today,
      time: const TimeOfDay(hour: 12, minute: 30),
      category: CalendarCategory.plan,
      source: 'Together activities',
      actionable: true,
    ),
    CalendarEvent(
      id: 'demo-dinner-together',
      title: 'Dinner together',
      date: today,
      time: const TimeOfDay(hour: 19, minute: 0),
      category: CalendarCategory.plan,
      source: 'Together activities',
      actionable: true,
    ),
    CalendarEvent(
      id: 'demo-work-focus',
      title: 'Work focus block',
      date: DateTime(today.year + 1, today.month, today.day),
      time: const TimeOfDay(hour: 14, minute: 0),
      category: CalendarCategory.calendar,
      source: 'Work calendar — Example',
    ),
  ];
}
