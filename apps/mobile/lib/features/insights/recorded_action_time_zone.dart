import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/recorded_actions.dart';
import '../../domain/value_types.dart';

const _actionTimeChannel = MethodChannel(
  'dev.together.together/action_time_v1',
);

/// Reads the device's actual zone identifier from Android instead of guessing
/// an IANA zone from a localized or ambiguous time-zone abbreviation.
final localTimeZoneIdProvider = FutureProvider.autoDispose<TimeZoneId>((
  ref,
) async {
  final value = await _actionTimeChannel.invokeMethod<String>(
    'currentTimeZoneId',
  );
  if (value == null) {
    throw const FormatException('Android returned no time-zone identifier.');
  }
  return TimeZoneId.parse(value);
});

/// Resolves an existing action's wall-clock fields in its original zone for
/// accurate history display and correction drafts after device-zone changes.
final recordedActionLocalTimeFieldsProvider =
    FutureProvider.family<LocalDateTimeFields, RecordedAction>((
      ref,
      action,
    ) async {
      final result = await _actionTimeChannel.invokeMapMethod<String, Object?>(
        'localDateTimeForInstant',
        {
          'instantMicros': action.occurredAt.microsecondsSinceEpoch,
          'timeZoneId': action.timeZoneId.value,
        },
      );
      if (result == null) {
        throw const FormatException('Android returned no local date and time.');
      }
      return LocalDateTimeFields.fromPlatformMap(result);
    });

final class LocalDateTimeFields {
  const LocalDateTimeFields({
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
  });

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;

  LocalDate get date => LocalDate(year, month, day);
  LocalTime get time => LocalTime(hour, minute);

  factory LocalDateTimeFields.fromPlatformMap(Map<String, Object?> value) {
    int number(String key) {
      final field = value[key];
      if (field is! int) {
        throw FormatException('Android returned an invalid $key field.');
      }
      return field;
    }

    return LocalDateTimeFields(
      year: number('year'),
      month: number('month'),
      day: number('day'),
      hour: number('hour'),
      minute: number('minute'),
    );
  }
}

final recordedActionIdGeneratorProvider = Provider<UuidV4Generator>(
  (ref) => SecureUuidV4Generator(),
);
