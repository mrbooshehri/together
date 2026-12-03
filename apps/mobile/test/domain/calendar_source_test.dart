import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';

void main() {
  test(
    'new sources default disabled and rename does not change source identity',
    () {
      final source = CalendarSourceConfiguration(
        id: _id(1),
        providerId: 'android.calendar',
        accountScope: 'account-7',
        providerCalendarId: 'calendar-12',
        displayName: 'Work',
      );
      final renamed = source.rename('Team');
      expect(source.enabled, isFalse);
      expect(renamed.providerScopedIdentity, source.providerScopedIdentity);
      expect(renamed.displayName, 'Team');
      expect(source.setEnabled(true).enabled, isTrue);
    },
  );

  test(
    'removed and revoked sources require disabled review on rediscovery',
    () {
      final source = CalendarSourceConfiguration(
        id: _id(2),
        providerId: 'android.calendar',
        accountScope: 'account-7',
        providerCalendarId: 'calendar-12',
        displayName: 'Personal',
        enabled: true,
      );
      final missing = source.revokePermission();
      final rediscovered = missing.rediscover(
        displayName: 'Personal again',
        scopedIdentity: source.providerScopedIdentity,
      );
      expect(rediscovered.state, CalendarSourceState.rediscoveredNeedsReview);
      expect(rediscovered.enabled, isFalse);
      expect(() => missing.setEnabled(true), throwsStateError);
      expect(rediscovered.confirmRediscovered(enable: true).enabled, isTrue);
      expect(
        () => missing.rediscover(
          displayName: 'Wrong',
          scopedIdentity: 'different',
        ),
        throwsArgumentError,
      );
    },
  );

  test('external event projection references one occurrence without source-copy semantics', () {
    final sourceId = _id(3);
    final reference = CalendarEventOccurrenceReference(
      sourceId: sourceId,
      providerId: 'android.calendar',
      accountScope: 'account-1',
      calendarId: 'cal-1',
      eventId: 'recurring-event',
      occurrenceKey: '2026-12-03T10:00',
    );
    final projection = ExternalCalendarEventProjection(
      reference: reference,
      title: 'Anniversary',
      startDate: LocalDate(2026, 12, 3),
      startTime: LocalTime(10, 0),
      endDate: LocalDate(2026, 12, 3),
      endTime: LocalTime(11, 0),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    );
    expect(projection.reference.sourceId, sourceId);
    expect(reference.stableKey, contains('2026-12-03T10:00'));
  });

  test('all-day projections omit times and partial timed events reject', () {
    final reference = CalendarEventOccurrenceReference(
      sourceId: _id(4),
      providerId: 'android.calendar',
      accountScope: 'account-1',
      calendarId: 'cal-1',
      eventId: 'all-day',
      occurrenceKey: '2026-12-04',
    );
    final allDay = ExternalCalendarEventProjection(
      reference: reference,
      title: 'Anniversary',
      startDate: LocalDate(2026, 12, 4),
      endDate: LocalDate(2026, 12, 4),
    );
    expect(allDay.startTime, isNull);
    expect(
      () => ExternalCalendarEventProjection(
        reference: reference,
        title: 'Incomplete event',
        startDate: LocalDate(2026, 12, 4),
        startTime: LocalTime(10, 0),
        endDate: LocalDate(2026, 12, 4),
      ),
      throwsArgumentError,
    );
  });
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);
