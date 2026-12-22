import '../../domain/reminder_models.dart';
import '../../domain/reminder_reconciliation.dart';
import '../../domain/value_types.dart';
import 'reminder_notification_scheduler.dart';

/// Applies committed canonical occurrence changes to an injectable platform
/// scheduler. Canonical reconciliation remains responsible for consent,
/// recurrence, occasion changes and durable occurrence state.
final class ReminderNotificationReconciliation {
  const ReminderNotificationReconciliation({
    required this.scheduler,
    required this.persistOccurrence,
  });

  final ReminderNotificationScheduler scheduler;
  final Future<void> Function(ReminderOccurrence occurrence) persistOccurrence;

  Future<void> applyChanges(
    ReminderOccurrenceReconciliationResult changes,
  ) async {
    for (final occurrence in changes.cancelled) {
      final id = occurrence.notificationId;
      if (id != null) await scheduler.cancel(id);
    }
    await syncCurrent([...changes.created, ...changes.reactivated]);
  }

  /// Re-upserts canonical eligible work after startup or a platform lifecycle
  /// signal. Repeating this method is safe because notification IDs are stable.
  Future<void> syncCurrent(Iterable<ReminderOccurrence> values) async {
    final occurrences = values.toList(growable: false);
    final permission = await scheduler.permissionState();
    if (permission != ReminderNotificationPermission.granted) {
      for (final occurrence in occurrences) {
        final id = occurrence.notificationId;
        if (id != null &&
            occurrence.deliveryState == ReminderDeliveryState.scheduled) {
          await scheduler.cancel(id);
        }
      }
      return;
    }

    final occupied = <int, UuidV4>{};
    for (final occurrence in occurrences) {
      final decision = occurrence.decision;
      if (decision == null ||
          (occurrence.deliveryState != ReminderDeliveryState.pending &&
              occurrence.deliveryState != ReminderDeliveryState.scheduled)) {
        continue;
      }
      final id = occurrence.notificationId ?? _stableNotificationId(occurrence);
      final prior = occupied[id];
      if (prior != null && prior != occurrence.id) {
        // A collision is exceedingly unlikely, but fail closed rather than
        // overwrite another canonical occurrence's platform work.
        continue;
      }
      occupied[id] = occurrence.id;
    }

    for (final occurrence in occurrences) {
      final decision = occurrence.decision;
      final current =
          occurrence.deliveryState == ReminderDeliveryState.pending ||
          occurrence.deliveryState == ReminderDeliveryState.scheduled;
      if (!current || decision == null) {
        final id = occurrence.notificationId;
        if (id != null) await scheduler.cancel(id);
        continue;
      }

      final id = occurrence.notificationId ?? _stableNotificationId(occurrence);
      if (occupied[id] != occurrence.id) continue;
      final result = await scheduler.schedule(
        ReminderNotificationRequest(
          occurrenceId: occurrence.id.value,
          notificationId: id,
          year: decision.selectedDate.year,
          month: decision.selectedDate.month,
          day: decision.selectedDate.day,
          hour: decision.selectedTime.hour,
          minute: decision.selectedTime.minute,
          timeZoneId: decision.timeZoneId.value,
        ),
      );
      if (result != ReminderNotificationResult.scheduled ||
          occurrence.deliveryState == ReminderDeliveryState.scheduled) {
        continue;
      }
      await persistOccurrence(
        ReminderOccurrence(
          id: occurrence.id,
          reminderId: occurrence.reminderId,
          recurrenceDate: occurrence.recurrenceDate,
          stageId: occurrence.stageId,
          decision: occurrence.decision,
          notificationId: id,
          deliveryState: ReminderDeliveryState.scheduled,
        ),
      );
    }
  }

  static int _stableNotificationId(ReminderOccurrence occurrence) {
    // FNV-1a is stable across Dart processes. Collision detection above keeps
    // the native 31-bit notification identifier from replacing another item.
    var hash = 0x811c9dc5;
    for (final byte in occurrence.id.value.codeUnits) {
      hash = ((hash ^ byte) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
