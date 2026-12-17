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
}
