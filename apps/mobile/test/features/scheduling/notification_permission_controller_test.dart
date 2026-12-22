import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(
    'dev.together.together/reminder_notifications_v1',
  );

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'permission state is read independently from the delivery gate',
    () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return 'granted';
          });
      final controller = AndroidNotificationPermissionController(
        channel: channel,
      );
      final gated = GatedReminderNotificationScheduler(
        gateOpen: false,
        delegate: _RecordingScheduler(),
      );

      expect(await controller.state(), NotificationPermissionState.granted);
      expect(
        await gated.permissionState(),
        ReminderNotificationPermission.gateClosed,
      );
      expect(calls, ['notificationPermissionState']);
    },
  );

  test(
    'request and Android settings use distinct explicit channel calls',
    () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return switch (call.method) {
              'requestNotificationPermission' => 'dismissed',
              'openNotificationSettings' => true,
              _ => 'dismissed',
            };
          });
      final controller = AndroidNotificationPermissionController(
        channel: channel,
      );

      expect(
        await controller.request(),
        NotificationPermissionRequestResult.dismissed,
      );
      expect(await controller.openSettings(), isTrue);
      expect(calls, [
        'requestNotificationPermission',
        'openNotificationSettings',
      ]);
    },
  );

  test('unrecognized status and platform failures stay unavailable', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => 'future-value');
    final controller = AndroidNotificationPermissionController(
      channel: channel,
    );

    expect(await controller.state(), NotificationPermissionState.unavailable);
    expect(
      await controller.request(),
      NotificationPermissionRequestResult.unavailable,
    );
  });

  test(
    'maps revoked, denied and dismissed Android permission states',
    () async {
      var status = 'revoked';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => status);
      final controller = AndroidNotificationPermissionController(
        channel: channel,
      );

      expect(await controller.state(), NotificationPermissionState.revoked);
      status = 'denied';
      expect(await controller.state(), NotificationPermissionState.denied);
      status = 'dismissed';
      expect(await controller.state(), NotificationPermissionState.dismissed);
    },
  );
}

final class _RecordingScheduler implements ReminderNotificationScheduler {
  @override
  Future<bool> consumeLifecycleReconciliationRequest() async => false;

  @override
  Future<ReminderNotificationPermission> permissionState() async =>
      ReminderNotificationPermission.granted;

  @override
  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  ) async => ReminderNotificationResult.scheduled;

  @override
  Future<ReminderNotificationResult> cancel(int notificationId) async =>
      ReminderNotificationResult.cancelled;
}
