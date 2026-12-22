import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/reminder_notification_reconciliation.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';

void main() {
  group('ReminderNotificationReconciliation', () {
    test(
      'upserts timed canonical occurrences once with generic content',
      () async {
        final scheduler = _RecordingScheduler();
        final persisted = <ReminderOccurrence>[];
        final reconciliation = ReminderNotificationReconciliation(
          scheduler: scheduler,
          persistOccurrence: (value) async => persisted.add(value),
        );
        final occurrence = _occurrence('00000000-0000-4000-8000-000000000001');

        await reconciliation.syncCurrent([occurrence]);
        final markedScheduled = persisted.single;
        await reconciliation.syncCurrent([markedScheduled]);
        await reconciliation.syncCurrent([markedScheduled]);

        expect(scheduler.requests, hasLength(3));
        expect(
          scheduler.requests.map((item) => item.notificationId).toSet(),
          hasLength(1),
        );
        expect(scheduler.desired, hasLength(1));
        expect(markedScheduled.deliveryState, ReminderDeliveryState.scheduled);
        expect(markedScheduled.notificationId, isNotNull);
        expect(
          scheduler.requests.first.toPlatformMap()['title'],
          'Together reminder',
        );
      },
    );

    test('does not invent a time for a date-only occurrence', () async {
      final scheduler = _RecordingScheduler();
      final reconciliation = ReminderNotificationReconciliation(
        scheduler: scheduler,
        persistOccurrence: (_) async {},
      );

      await reconciliation.syncCurrent([
        ReminderOccurrence(
          id: UuidV4.parse('00000000-0000-4000-8000-000000000002'),
          reminderId: _reminderId,
          recurrenceDate: LocalDate(2026, 12, 23),
          stageId: 'default',
        ),
      ]);

      expect(scheduler.requests, isEmpty);
    });

    test(
      'cancels only obsolete IDs and preserves unrelated scheduled work',
      () async {
        final scheduler = _RecordingScheduler();
        final reconciliation = ReminderNotificationReconciliation(
          scheduler: scheduler,
          persistOccurrence: (_) async {},
        );
        final obsolete = _occurrence(
          '00000000-0000-4000-8000-000000000003',
          notificationId: 31,
          state: ReminderDeliveryState.cancelled,
        );
        final stillCurrent = _occurrence(
          '00000000-0000-4000-8000-000000000004',
          notificationId: 32,
          state: ReminderDeliveryState.scheduled,
        );

        await reconciliation.syncCurrent([obsolete, stillCurrent]);

        expect(scheduler.cancellations, [31]);
        expect(scheduler.requests.map((item) => item.notificationId), [32]);
      },
    );

    test(
      'an edited occurrence replaces its existing stable notification',
      () async {
        final scheduler = _RecordingScheduler();
        final reconciliation = ReminderNotificationReconciliation(
          scheduler: scheduler,
          persistOccurrence: (_) async {},
        );
        final original = _occurrence(
          '00000000-0000-4000-8000-000000000007',
          notificationId: 71,
          state: ReminderDeliveryState.scheduled,
        );
        final edited = ReminderOccurrence(
          id: original.id,
          reminderId: original.reminderId,
          recurrenceDate: original.recurrenceDate,
          stageId: original.stageId,
          notificationId: original.notificationId,
          deliveryState: original.deliveryState,
          decision: ReminderSchedulingDecision(
            selectedDate: LocalDate(2026, 12, 24),
            selectedTime: LocalTime(10, 15),
            timeZoneId: TimeZoneId.parse('Asia/Tehran'),
            decidedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 22)),
            inputFingerprint: 'edited-reminder-decision',
          ),
        );

        await reconciliation.syncCurrent([edited]);

        expect(scheduler.desired, hasLength(1));
        expect(scheduler.desired[71]?.day, 24);
        expect(scheduler.desired[71]?.hour, 10);
        expect(scheduler.desired[71]?.minute, 15);
      },
    );

    test(
      'permission loss cancels prior scheduled work and never schedules',
      () async {
        final scheduler = _RecordingScheduler(
          permission: ReminderNotificationPermission.denied,
        );
        final reconciliation = ReminderNotificationReconciliation(
          scheduler: scheduler,
          persistOccurrence: (_) async {},
        );

        await reconciliation.syncCurrent([
          _occurrence(
            '00000000-0000-4000-8000-000000000005',
            notificationId: 41,
            state: ReminderDeliveryState.scheduled,
          ),
          _occurrence('00000000-0000-4000-8000-000000000006'),
        ]);

        expect(scheduler.requests, isEmpty);
        expect(scheduler.cancellations, [41]);
      },
    );
  });
}

final _reminderId = UuidV4.parse('10000000-0000-4000-8000-000000000001');

ReminderOccurrence _occurrence(
  String id, {
  int? notificationId,
  ReminderDeliveryState state = ReminderDeliveryState.pending,
}) => ReminderOccurrence(
  id: UuidV4.parse(id),
  reminderId: _reminderId,
  recurrenceDate: LocalDate(2026, 12, 23),
  stageId: 'default',
  decision: ReminderSchedulingDecision(
    selectedDate: LocalDate(2026, 12, 23),
    selectedTime: LocalTime(9, 30),
    timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    decidedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 22)),
    inputFingerprint: 'synthetic-reminder-decision',
  ),
  notificationId: notificationId,
  deliveryState: state,
);

final class _RecordingScheduler implements ReminderNotificationScheduler {
  _RecordingScheduler({
    this.permission = ReminderNotificationPermission.granted,
  });

  ReminderNotificationPermission permission;
  final List<ReminderNotificationRequest> requests = [];
  final List<int> cancellations = [];
  final Map<int, ReminderNotificationRequest> desired = {};

  @override
  Future<bool> consumeLifecycleReconciliationRequest() async => false;

  @override
  Future<ReminderNotificationPermission> permissionState() async => permission;

  @override
  Future<ReminderNotificationResult> schedule(
    ReminderNotificationRequest request,
  ) async {
    requests.add(request);
    desired[request.notificationId] = request;
    return ReminderNotificationResult.scheduled;
  }

  @override
  Future<ReminderNotificationResult> cancel(int notificationId) async {
    cancellations.add(notificationId);
    desired.remove(notificationId);
    return ReminderNotificationResult.cancelled;
  }
}
