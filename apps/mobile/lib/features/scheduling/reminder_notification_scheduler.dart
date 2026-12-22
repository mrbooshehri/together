import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/database_providers.dart';

enum ReminderNotificationResult { scheduled, cancelled, unavailable, failed }

enum ReminderNotificationPermission {
  granted,
  denied,
  disabled,
  gateClosed,
  unavailable,
}

/// Android permission state, deliberately independent from Together's
/// production notification-delivery gate.
enum NotificationPermissionState {
  notRequested,
  granted,
  denied,
  dismissed,
  revoked,
  disabled,
  unavailable,
}

enum NotificationPermissionRequestResult {
  granted,
  denied,
  dismissed,
  settingsRequired,
  unavailable,
}

abstract interface class NotificationPermissionController {
  Future<NotificationPermissionState> state();

  Future<NotificationPermissionRequestResult> request();

  Future<bool> openSettings();
}

final class AndroidNotificationPermissionController
    implements NotificationPermissionController {
  AndroidNotificationPermissionController({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName);

  static const _channelName = 'dev.together.together/reminder_notifications_v1';
  final MethodChannel _channel;

  @override
  Future<NotificationPermissionState> state() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return NotificationPermissionState.unavailable;
    }
    try {
      return switch (await _channel.invokeMethod<String>(
        'notificationPermissionState',
      )) {
        'notRequested' => NotificationPermissionState.notRequested,
        'granted' => NotificationPermissionState.granted,
        'denied' => NotificationPermissionState.denied,
        'dismissed' => NotificationPermissionState.dismissed,
        'revoked' => NotificationPermissionState.revoked,
        'disabled' => NotificationPermissionState.disabled,
        _ => NotificationPermissionState.unavailable,
      };
    } on PlatformException {
      return NotificationPermissionState.unavailable;
    } on MissingPluginException {
      return NotificationPermissionState.unavailable;
    }
  }

  @override
  Future<NotificationPermissionRequestResult> request() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return NotificationPermissionRequestResult.unavailable;
    }
    try {
      return switch (await _channel.invokeMethod<String>(
        'requestNotificationPermission',
      )) {
        'granted' => NotificationPermissionRequestResult.granted,
        'denied' => NotificationPermissionRequestResult.denied,
        'dismissed' => NotificationPermissionRequestResult.dismissed,
        'settingsRequired' =>
          NotificationPermissionRequestResult.settingsRequired,
        _ => NotificationPermissionRequestResult.unavailable,
      };
    } on PlatformException {
      return NotificationPermissionRequestResult.unavailable;
    } on MissingPluginException {
      return NotificationPermissionRequestResult.unavailable;
    }
  }

  @override
  Future<bool> openSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('openNotificationSettings') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final notificationPermissionControllerProvider =
    Provider<NotificationPermissionController>(
      (ref) => AndroidNotificationPermissionController(),
    );

/// Platform request derived from a committed, timed canonical occurrence.
/// Visible copy is intentionally generic and contains no reminder title.
@immutable
final class ReminderNotificationRequest {
  const ReminderNotificationRequest({
    required this.occurrenceId,
    required this.notificationId,
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    required this.timeZoneId,
  });

  final String occurrenceId;
  final int notificationId;
  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;
  final String timeZoneId;

  Map<String, Object> toPlatformMap() => {
    'occurrenceId': occurrenceId,
    'notificationId': notificationId,
    'year': year,
    'month': month,
    'day': day,
    'hour': hour,
    'minute': minute,
    'timeZoneId': timeZoneId,
    'title': 'Together reminder',
    'body': 'You have a reminder.',
  };
}

abstract interface class ReminderNotificationScheduler {
  Future<bool> consumeLifecycleReconciliationRequest();

  Future<ReminderNotificationPermission> permissionState();

  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  );

  Future<ReminderNotificationResult> cancel(int notificationId);
}

/// Normal mode stays inert until encrypted persistence and its security gate
/// are accepted. It never prompts for notification permission.
final class GatedReminderNotificationScheduler
    implements ReminderNotificationScheduler {
  const GatedReminderNotificationScheduler({
    required this.gateOpen,
    required this.delegate,
  });

  final bool gateOpen;
  final ReminderNotificationScheduler delegate;

  @override
  Future<bool> consumeLifecycleReconciliationRequest() =>
      delegate.consumeLifecycleReconciliationRequest();

  @override
  Future<ReminderNotificationPermission> permissionState() => gateOpen
      ? delegate.permissionState()
      : Future.value(ReminderNotificationPermission.gateClosed);

  @override
  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  ) => gateOpen
      ? delegate.schedule(request)
      : Future.value(ReminderNotificationResult.unavailable);

  @override
  // Cancellation is permitted even after the delivery gate closes so stale
  // platform work can be removed without scheduling or prompting.
  Future<ReminderNotificationResult> cancel(int notificationId) =>
      delegate.cancel(notificationId);
}

final class AndroidReminderNotificationScheduler
    implements ReminderNotificationScheduler {
  AndroidReminderNotificationScheduler({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName);

  static const _channelName = 'dev.together.together/reminder_notifications_v1';
  final MethodChannel _channel;

  @override
  Future<bool> consumeLifecycleReconciliationRequest() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'consumeReconciliationRequest',
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<ReminderNotificationPermission> permissionState() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return ReminderNotificationPermission.unavailable;
    }
    try {
      final result = await _channel.invokeMethod<String>('permissionState');
      return switch (result) {
        'granted' => ReminderNotificationPermission.granted,
        'denied' => ReminderNotificationPermission.denied,
        'disabled' => ReminderNotificationPermission.disabled,
        _ => ReminderNotificationPermission.unavailable,
      };
    } on PlatformException {
      return ReminderNotificationPermission.unavailable;
    } on MissingPluginException {
      return ReminderNotificationPermission.unavailable;
    }
  }

  @override
  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  ) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return ReminderNotificationResult.unavailable;
    }
    try {
      final result = await _channel.invokeMethod<String>(
        'schedule',
        request.toPlatformMap(),
      );
      return result == 'scheduled'
          ? ReminderNotificationResult.scheduled
          : ReminderNotificationResult.unavailable;
    } on PlatformException {
      return ReminderNotificationResult.failed;
    } on MissingPluginException {
      return ReminderNotificationResult.unavailable;
    }
  }

  @override
  Future<ReminderNotificationResult> cancel(int notificationId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return ReminderNotificationResult.unavailable;
    }
    try {
      await _channel.invokeMethod<void>('cancel', {
        'notificationId': notificationId,
      });
      return ReminderNotificationResult.cancelled;
    } on PlatformException {
      return ReminderNotificationResult.failed;
    } on MissingPluginException {
      return ReminderNotificationResult.unavailable;
    }
  }
}

final reminderNotificationSchedulerProvider =
    Provider<ReminderNotificationScheduler>(
      (ref) => GatedReminderNotificationScheduler(
        gateOpen: ref.watch(databasePersistenceGateProvider),
        delegate: AndroidReminderNotificationScheduler(),
      ),
    );
