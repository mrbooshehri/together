import 'package:flutter/services.dart';

const _calendarChannel = MethodChannel('dev.together.together/calendar_v1');

final class DeviceCalendarSummary {
  const DeviceCalendarSummary({
    required this.calendarId,
    required this.displayName,
    required this.accountType,
  });

  final String calendarId;
  final String displayName;
  final String accountType;

  /// Android local calendars omit ACCOUNT_TYPE; give them a stable local scope.
  String get accountScope => accountType.isEmpty ? 'local' : accountType;

  factory DeviceCalendarSummary.fromMap(Map<Object?, Object?> map) =>
      DeviceCalendarSummary(
        calendarId: map['calendarId']! as String,
        displayName: map['displayName']! as String,
        accountType: map['accountType'] as String? ?? '',
      );
}

final class DeviceCalendarDiscovery {
  const DeviceCalendarDiscovery({
    required this.permissionGranted,
    required this.calendars,
  });

  final bool permissionGranted;
  final List<DeviceCalendarSummary> calendars;
}

final class DeviceCalendarEvent {
  const DeviceCalendarEvent({
    required this.calendarId,
    required this.eventId,
    required this.occurrenceKey,
    required this.title,
    required this.start,
    required this.end,
    required this.isAllDay,
    required this.timeZoneId,
  });

  final String calendarId;
  final String eventId;
  final String occurrenceKey;
  final String title;
  final DateTime start;
  final DateTime end;
  final bool isAllDay;
  final String timeZoneId;

  /// Final displayed civil date for an event. Calendar Provider represents
  /// all-day DTEND as the exclusive following date, so normalize that boundary
  /// before projecting the event into Together's inclusive date model.
  DateTime? get inclusiveEndDate {
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = isAllDay
        ? DateTime(end.year, end.month, end.day - 1)
        : DateTime(end.year, end.month, end.day);
    if (startDate.year == endDate.year &&
        startDate.month == endDate.month &&
        startDate.day == endDate.day) {
      return null;
    }
    return endDate;
  }

  factory DeviceCalendarEvent.fromMap(Map<Object?, Object?> map) {
    final title = map['title'] as String?;
    final startMillis = map['startMillis'] as int?;
    final endMillis = map['endMillis'] as int?;
    final isAllDay = map['allDay'] as bool? ?? false;
    if (title == null ||
        title.trim().isEmpty ||
        startMillis == null ||
        endMillis == null ||
        endMillis <= startMillis) {
      throw const FormatException('Device calendar event is invalid.');
    }
    return DeviceCalendarEvent(
      calendarId: map['calendarId']! as String,
      eventId: map['eventId']! as String,
      occurrenceKey: map['occurrenceKey']! as String,
      title: title.trim(),
      start: DateTime.fromMillisecondsSinceEpoch(startMillis, isUtc: isAllDay),
      end: DateTime.fromMillisecondsSinceEpoch(endMillis, isUtc: isAllDay),
      isAllDay: isAllDay,
      timeZoneId: map['timeZoneId'] as String? ?? '',
    );
  }
}

final class DeviceCalendarEventQuery {
  const DeviceCalendarEventQuery({
    required this.permissionGranted,
    required this.events,
  });

  final bool permissionGranted;
  final List<DeviceCalendarEvent> events;
}

abstract final class AndroidCalendarBridge {
  static Future<bool> hasReadPermission() async =>
      await _calendarChannel.invokeMethod<bool>('hasReadPermission') ?? false;

  static Future<DeviceCalendarDiscovery> discoverCalendars() async {
    final response = await _calendarChannel.invokeMapMethod<Object?, Object?>(
      'discoverCalendars',
    );
    if (response == null) {
      throw PlatformException(
        code: 'CalendarDiscoveryFailed',
        message: 'Device calendars could not be read',
      );
    }
    final rawCalendars = response['calendars'] as List<Object?>? ?? const [];
    return DeviceCalendarDiscovery(
      permissionGranted: response['granted'] as bool? ?? false,
      calendars: [
        for (final raw in rawCalendars)
          if (raw is Map<Object?, Object?>) DeviceCalendarSummary.fromMap(raw),
      ],
    );
  }

  /// Reads only event title and time fields from explicitly enabled calendars.
  /// This never requests permission; discovery owns the user-initiated prompt.
  static Future<DeviceCalendarEventQuery> queryEvents({
    required List<String> calendarIds,
    required DateTime start,
    required DateTime end,
  }) async {
    if (calendarIds.isEmpty) {
      return const DeviceCalendarEventQuery(
        permissionGranted: false,
        events: [],
      );
    }
    final response = await _calendarChannel.invokeMapMethod<Object?, Object?>(
      'queryEvents',
      {
        'calendarIds': calendarIds,
        'startMillis': start.millisecondsSinceEpoch,
        'endMillis': end.millisecondsSinceEpoch,
      },
    );
    if (response == null) {
      throw PlatformException(
        code: 'CalendarEventQueryFailed',
        message: 'Device calendar events could not be read',
      );
    }
    final rawEvents = response['events'] as List<Object?>? ?? const [];
    return DeviceCalendarEventQuery(
      permissionGranted: response['granted'] as bool? ?? false,
      events: [
        for (final raw in rawEvents)
          if (raw is Map<Object?, Object?>) DeviceCalendarEvent.fromMap(raw),
      ],
    );
  }
}
