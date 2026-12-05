import 'planning_models.dart';
import 'value_types.dart';

enum CalendarSourceState {
  available,
  missing,
  removed,
  permissionRevoked,
  rediscoveredNeedsReview,
}

/// Persistent configuration metadata only. Provider identifiers are scoped to
/// an Android provider/account and are not assumed stable across reinstall,
/// account replacement or provider database recreation.
final class CalendarSourceConfiguration {
  CalendarSourceConfiguration({
    required this.id,
    required String providerId,
    required String accountScope,
    required String providerCalendarId,
    required String displayName,
    this.enabled = false,
    this.state = CalendarSourceState.available,
    this.lastSeenAt,
  }) : providerId = _required(providerId, 'providerId'),
       accountScope = _required(accountScope, 'accountScope'),
       providerCalendarId = _required(providerCalendarId, 'providerCalendarId'),
       displayName = _required(displayName, 'displayName');

  final UuidV4 id;
  final String providerId;
  final String accountScope;
  final String providerCalendarId;
  final String displayName;
  final bool enabled;
  final CalendarSourceState state;
  final UtcInstant? lastSeenAt;

  String get providerScopedIdentity =>
      '$providerId|$accountScope|$providerCalendarId';

  CalendarSourceConfiguration setEnabled(bool value) {
    if (state != CalendarSourceState.available) {
      throw StateError('Only an available calendar source can be toggled.');
    }
    return _copy(enabled: value);
  }

  CalendarSourceConfiguration rename(String name) =>
      _copy(displayName: _required(name, 'displayName'));
  CalendarSourceConfiguration markMissing() =>
      _copy(state: CalendarSourceState.missing, enabled: false);
  CalendarSourceConfiguration markRemoved() =>
      _copy(state: CalendarSourceState.removed, enabled: false);
  CalendarSourceConfiguration revokePermission() =>
      _copy(state: CalendarSourceState.permissionRevoked, enabled: false);

  /// Same provider-scoped identity returning after disappearance is disabled
  /// pending user review; different identity must be a new source record.
  CalendarSourceConfiguration rediscover({
    required String displayName,
    required String scopedIdentity,
  }) {
    if (scopedIdentity != providerScopedIdentity) {
      throw ArgumentError('Rediscovered source identity does not match.');
    }
    return _copy(
      displayName: _required(displayName, 'displayName'),
      state: CalendarSourceState.rediscoveredNeedsReview,
      enabled: false,
    );
  }

  CalendarSourceConfiguration confirmRediscovered({required bool enable}) {
    if (state != CalendarSourceState.rediscoveredNeedsReview) {
      throw StateError('Only a rediscovered source requires review.');
    }
    return _copy(state: CalendarSourceState.available, enabled: enable);
  }

  CalendarSourceConfiguration seenAt(UtcInstant instant) =>
      _copy(lastSeenAt: instant, clearLastSeenAt: false);

  CalendarSourceConfiguration _copy({
    String? displayName,
    bool? enabled,
    CalendarSourceState? state,
    UtcInstant? lastSeenAt,
    bool clearLastSeenAt = false,
  }) => CalendarSourceConfiguration(
    id: id,
    providerId: providerId,
    accountScope: accountScope,
    providerCalendarId: providerCalendarId,
    displayName: displayName ?? this.displayName,
    enabled: enabled ?? this.enabled,
    state: state ?? this.state,
    lastSeenAt: clearLastSeenAt ? null : lastSeenAt ?? this.lastSeenAt,
  );
}

/// Event content obtained from Android is a transient, read-only projection;
/// it is not itself a persistence entity. All-day occurrences have dates and
/// no times/time zone; timed occurrences require all three local-time fields.
final class ExternalCalendarEventProjection {
  ExternalCalendarEventProjection({
    required this.reference,
    required String title,
    required this.startDate,
    this.startTime,
    required this.endDate,
    this.endTime,
    this.timeZoneId,
  }) : title = _required(title, 'title') {
    final start = startTime;
    final end = endTime;
    final zone = timeZoneId;
    if ((start == null) != (end == null) || (start == null) != (zone == null)) {
      throw ArgumentError(
        'Timed event projections require start/end times and time zone.',
      );
    }
    final order = endDate.compareTo(startDate);
    if (order < 0 ||
        (order == 0 && start != null && _minutes(end!) <= _minutes(start))) {
      throw ArgumentError('External event end must follow start.');
    }
  }

  final CalendarEventOccurrenceReference reference;
  final String title;
  final LocalDate startDate;
  final LocalTime? startTime;
  final LocalDate endDate;
  final LocalTime? endTime;
  final TimeZoneId? timeZoneId;
}

int _minutes(LocalTime time) => time.hour * 60 + time.minute;
String _required(String value, String name) {
  final text = value.trim();
  if (text.isEmpty) throw ArgumentError('$name must not be blank.');
  return text;
}
