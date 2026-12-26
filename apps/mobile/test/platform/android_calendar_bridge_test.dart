import 'package:flutter_test/flutter_test.dart';
import 'package:together/platform/android_calendar_bridge.dart';

void main() {
  group('DeviceCalendarEvent.inclusiveEndDate', () {
    test('omits the exclusive end of a one-day all-day event', () {
      final event = DeviceCalendarEvent(
        calendarId: 'synthetic-calendar',
        eventId: 'single-day',
        occurrenceKey: '20261225',
        title: 'Synthetic all-day event',
        start: DateTime.utc(2026, 12, 25),
        end: DateTime.utc(2026, 12, 26),
        isAllDay: true,
        timeZoneId: 'UTC',
      );

      expect(event.inclusiveEndDate, isNull);
    });

    test('keeps the last included civil date for a multiday all-day event', () {
      final event = DeviceCalendarEvent(
        calendarId: 'synthetic-calendar',
        eventId: 'multi-day',
        occurrenceKey: '20261225',
        title: 'Synthetic multiday event',
        start: DateTime.utc(2026, 12, 25),
        end: DateTime.utc(2026, 12, 28),
        isAllDay: true,
        timeZoneId: 'UTC',
      );

      expect(event.inclusiveEndDate, DateTime(2026, 12, 27));
    });

    test('keeps the final displayed civil date for timed events', () {
      final event = DeviceCalendarEvent(
        calendarId: 'synthetic-calendar',
        eventId: 'timed-event',
        occurrenceKey: '20261225T230000Z',
        title: 'Synthetic timed event',
        start: DateTime(2026, 12, 25, 23),
        end: DateTime(2026, 12, 26),
        isAllDay: false,
        timeZoneId: 'UTC',
      );

      expect(event.inclusiveEndDate, DateTime(2026, 12, 26));
    });
  });
}
