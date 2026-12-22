import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/reminder_notification_reconciliation.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';

void main() {
  test(
    'startup, reboot and time-zone reconciliation upsert one stable item',
    () async {
      final scheduler = _RecordingScheduler();
      ReminderOccurrence? persisted;
      final reconciliation = ReminderNotificationReconciliation(
        scheduler: scheduler,
        persistOccurrence: (value) async => persisted = value,
      );
      final occurrence = _occurrence(TimeZoneId.parse('Asia/Tehran'));

      await reconciliation.syncCurrent([occurrence]); // app startup
      final scheduled = persisted!;
      await reconciliation.syncCurrent([scheduled]); // simulated reboot
      final changedZone = _occurrence(
        TimeZoneId.parse('UTC'),
        notificationId: scheduled.notificationId,
        state: ReminderDeliveryState.scheduled,
      );
      await reconciliation.syncCurrent([changedZone]); // simulated zone change

      expect(scheduler.requests, hasLength(3));
      expect(
        scheduler.requests.map((request) => request.notificationId).toSet(),
        {scheduled.notificationId!},
      );
      expect(scheduler.requests.last.timeZoneId, 'UTC');
    },
  );

  test(
    'permission revoke cancels existing work and grant can reconcile again',
    () async {
      final scheduler = _RecordingScheduler();
      ReminderOccurrence? persisted;
      final reconciliation = ReminderNotificationReconciliation(
        scheduler: scheduler,
        persistOccurrence: (value) async => persisted = value,
      );
      final occurrence = _occurrence(TimeZoneId.parse('Asia/Tehran'));
      await reconciliation.syncCurrent([occurrence]);
      final scheduled = _occurrence(
        TimeZoneId.parse('Asia/Tehran'),
        notificationId: persisted!.notificationId,
        state: ReminderDeliveryState.scheduled,
      );
      final notificationId = scheduled.notificationId!;

      scheduler.permission = ReminderNotificationPermission.denied;
      await reconciliation.syncCurrent([scheduled]);
      expect(scheduler.cancellations, [notificationId]);

      scheduler.permission = ReminderNotificationPermission.granted;
      await reconciliation.syncCurrent([scheduled]);
      expect(scheduler.requests, hasLength(2));
      expect(
        scheduler.requests.map((request) => request.notificationId).toSet(),
        {notificationId},
      );
    },
  );
}

ReminderOccurrence _occurrence(
  TimeZoneId zone, {
  int? notificationId,
  ReminderDeliveryState state = ReminderDeliveryState.pending,
}) => ReminderOccurrence(
  id: UuidV4.parse('00000000-0000-4000-8000-000000000061'),
  reminderId: UuidV4.parse('10000000-0000-4000-8000-000000000061'),
  recurrenceDate: LocalDate(2026, 12, 23),
  stageId: 'default',
  decision: ReminderSchedulingDecision(
    selectedDate: LocalDate(2026, 12, 23),
    selectedTime: LocalTime(9, 30),
    timeZoneId: zone,
    decidedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 22)),
    inputFingerprint: zone.value,
  ),
  notificationId: notificationId,
  deliveryState: state,
);

final class _RecordingScheduler implements ReminderNotificationScheduler {
  ReminderNotificationPermission permission =
      ReminderNotificationPermission.granted;
  final Map<int, ReminderNotificationRequest> desired = {};
  final List<ReminderNotificationRequest> requests = [];
  final List<int> cancellations = [];

  @override
  Future<bool> consumeLifecycleReconciliationRequest() async => false;

  @override
  Future<ReminderNotificationPermission> permissionState() async => permission;

  @override
  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  ) async {
    desired[request.notificationId] = request;
    requests.add(request);
    return ReminderNotificationResult.scheduled;
  }

  @override
  Future<ReminderNotificationResult> cancel(int notificationId) async {
    desired.remove(notificationId);
    cancellations.add(notificationId);
    return ReminderNotificationResult.cancelled;
  }
}
