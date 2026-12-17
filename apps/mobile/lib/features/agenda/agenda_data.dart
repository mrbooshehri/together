import 'package:flutter/material.dart';

import '../calendar/calendar_fixtures.dart';

class AgendaItem {
  const AgendaItem(this.event, {this.flexible = false});
  final CalendarEvent event;
  final bool flexible;
  String get id =>
      event.id ??
      [
        event.source,
        event.title,
        event.date.year,
        event.date.month,
        event.date.day,
        event.time?.hour ?? 'all-day',
        event.time?.minute ?? 0,
      ].join(':');
  bool get actionable =>
      event.actionable ?? event.source == 'Together activities';
}

/// A temporary schedule shared by a demo screen and its Agenda route.
/// Completion is local to this session and is not action history.
class AgendaSession {
  AgendaSession({Iterable<AgendaItem> items = const []})
    : items = List.unmodifiable(items);

  final List<AgendaItem> items;
  final Set<String> _completedIds = {};

  bool isCompleted(String id) => _completedIds.contains(id);

  void toggle(String id) {
    if (_completedIds.remove(id)) return;
    if (items.any((item) => item.id == id && item.actionable)) {
      _completedIds.add(id);
    }
  }
}

enum AgendaGroup { allDay, morning, afternoon, evening, flexible }

AgendaGroup agendaGroup(AgendaItem item) {
  if (item.flexible) return AgendaGroup.flexible;
  final time = item.event.time;
  if (time == null) return AgendaGroup.allDay;
  if (time.hour < 12) return AgendaGroup.morning;
  if (time.hour < 18) return AgendaGroup.afternoon;
  return AgendaGroup.evening;
}

List<AgendaItem> agendaForDay(List<AgendaItem> items, DateTime day) =>
    items.where((item) => DateUtils.isSameDay(item.event.date, day)).toList()
      ..sort((a, b) {
        final group = agendaGroup(a).index.compareTo(agendaGroup(b).index);
        return group != 0 ? group : compareCalendarEvents(a.event, b.event);
      });

List<AgendaItem> demoAgenda(DateTime today) =>
    CalendarDemoFixtures.events(today).map(AgendaItem.new).toList();
