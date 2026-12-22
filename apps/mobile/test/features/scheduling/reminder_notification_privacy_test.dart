import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/reminder_reconciliation.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/reminder_notification_reconciliation.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';

void main() {
  test(
    'withdrawn or concealed Cycle work is canceled by committed changes',
    () async {
      final scheduler = _RecordingScheduler();
      final reconciliation = ReminderNotificationReconciliation(
        scheduler: scheduler,
        persistOccurrence: (_) async {},
      );
      final canceled = ReminderOccurrence(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000011'),
        reminderId: UuidV4.parse('10000000-0000-4000-8000-000000000011'),
        recurrenceDate: LocalDate(2026, 12, 23),
        stageId: 'default',
        decision: ReminderSchedulingDecision(
          selectedDate: LocalDate(2026, 12, 23),
          selectedTime: LocalTime(9, 0),
          timeZoneId: TimeZoneId.parse('Asia/Tehran'),
          decidedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 22)),
          inputFingerprint: 'synthetic-cycle-dependent',
        ),
        notificationId: 51,
        deliveryState: ReminderDeliveryState.cancelled,
      );

      await reconciliation.applyChanges(
        ReminderOccurrenceReconciliationResult(
          created: const [],
          reactivated: const [],
          cancelled: [canceled],
        ),
      );

      expect(scheduler.cancellations, [51]);
      expect(scheduler.requests, isEmpty);
    },
  );
}

final class _RecordingScheduler implements ReminderNotificationScheduler {
  final List<ReminderNotificationRequest> requests = [];
  final List<int> cancellations = [];

  @override
  Future<bool> consumeLifecycleReconciliationRequest() async => false;

  @override
  Future<ReminderNotificationPermission> permissionState() async =>
      ReminderNotificationPermission.granted;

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
