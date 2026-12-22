import 'package:flutter_test/flutter_test.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GatedReminderNotificationScheduler', () {
    test(
      'closed gate never calls platform scheduler or permission state',
      () async {
        final delegate = _RecordingScheduler();
        final scheduler = GatedReminderNotificationScheduler(
          gateOpen: false,
          delegate: delegate,
        );

        expect(
          await scheduler.permissionState(),
          ReminderNotificationPermission.gateClosed,
        );
        expect(
          await scheduler.schedule(_request()),
          ReminderNotificationResult.unavailable,
        );
        expect(
          await scheduler.cancel(42),
          ReminderNotificationResult.cancelled,
        );
        expect(delegate.permissionReads, 0);
        expect(delegate.requests, isEmpty);
        expect(delegate.cancellations, [42]);
      },
    );

    test(
      'open gate forwards stable schedule and cancellation requests',
      () async {
        final delegate = _RecordingScheduler();
        final scheduler = GatedReminderNotificationScheduler(
          gateOpen: true,
          delegate: delegate,
        );
        final request = _request();

        expect(
          await scheduler.permissionState(),
          ReminderNotificationPermission.granted,
        );
        expect(
          await scheduler.schedule(request),
          ReminderNotificationResult.scheduled,
        );
        expect(
          await scheduler.cancel(request.notificationId),
          ReminderNotificationResult.cancelled,
        );
        expect(delegate.requests, [request]);
        expect(delegate.cancellations, [request.notificationId]);
      },
    );
  });

  test('platform map has only generic visible copy and canonical identity', () {
    final map = _request().toPlatformMap();
    expect(map['occurrenceId'], '00000000-0000-4000-8000-000000000001');
    expect(map['notificationId'], 42);
    expect(map['title'], 'Together reminder');
    expect(map['body'], 'You have a reminder.');
    expect(map.toString(), isNot(contains('secret reminder')));
  });
}

ReminderNotificationRequest _request() => const ReminderNotificationRequest(
  occurrenceId: '00000000-0000-4000-8000-000000000001',
  notificationId: 42,
  year: 2026,
  month: 12,
  day: 23,
  hour: 9,
  minute: 30,
  timeZoneId: 'Asia/Tehran',
);

final class _RecordingScheduler implements ReminderNotificationScheduler {
  int permissionReads = 0;
  int lifecycleReads = 0;
  final List<ReminderNotificationRequest> requests = [];
  final List<int> cancellations = [];

  @override
  Future<bool> consumeLifecycleReconciliationRequest() async {
    lifecycleReads++;
    return false;
  }

  @override
  Future<ReminderNotificationPermission> permissionState() async {
    permissionReads++;
    return ReminderNotificationPermission.granted;
  }

  @override
  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  ) async {
    requests.add(request);
    return ReminderNotificationResult.scheduled;
  }

  @override
  Future<ReminderNotificationResult> cancel(int notificationId) async {
    cancellations.add(notificationId);
    return ReminderNotificationResult.cancelled;
  }
}
