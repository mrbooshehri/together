import 'reminder_models.dart';
import 'value_types.dart';

/// A missing occurrence identified without allocating an ID or scheduling it.
final class ReminderOccurrenceCandidate {
  const ReminderOccurrenceCandidate({
    required this.reminderId,
    required this.recurrenceDate,
    required this.stageId,
  });

  final UuidV4 reminderId;
  final LocalDate recurrenceDate;
  final String stageId;

  String get logicalIdentity => '${reminderId.value}|$recurrenceDate|$stageId';
}

/// A pure desired-state delta. Consumers must persist it transactionally
/// before considering any platform delivery; this type performs no I/O.
final class ReminderOccurrenceReconciliation {
  ReminderOccurrenceReconciliation({
    required Iterable<ReminderOccurrenceCandidate> additions,
    required Iterable<ReminderOccurrence> cancellations,
  }) : additions = List.unmodifiable(additions),
       cancellations = List.unmodifiable(cancellations);

  final List<ReminderOccurrenceCandidate> additions;
  final List<ReminderOccurrence> cancellations;
}

/// Committed occurrence changes from a desired-state reconciliation.
///
/// [created] contains newly persisted pending occurrences. [cancelled]
/// contains prior pending or scheduled occurrences that were cancelled. This
/// result does not imply that anything was delivered to the platform.
final class ReminderOccurrenceReconciliationResult {
  ReminderOccurrenceReconciliationResult({
    required Iterable<ReminderOccurrence> created,
    required Iterable<ReminderOccurrence> cancelled,
  }) : created = List.unmodifiable(created),
       cancelled = List.unmodifiable(cancelled);

  final List<ReminderOccurrence> created;
  final List<ReminderOccurrence> cancelled;
}

ReminderOccurrenceReconciliation planReminderOccurrenceReconciliation({
  required Iterable<ReminderDefinition> definitions,
  required Iterable<ReminderOccurrence> existing,
  required LocalDate startInclusive,
  required LocalDate endInclusive,
  required bool cycleConsentGranted,
}) {
  final byId = <UuidV4, ReminderDefinition>{};
  for (final definition in definitions) {
    if (byId.containsKey(definition.id)) {
      throw ArgumentError('Reminder definitions must have unique IDs.');
    }
    byId[definition.id] = definition;
  }
  final current = ReminderOccurrenceSet(existing).occurrences;
  final existingKeys = current.map((item) => item.logicalIdentity).toSet();
  final additions = <ReminderOccurrenceCandidate>[];

  for (final reminder in byId.values) {
    if (!reminder.enabled || _blockedByConsent(reminder, cycleConsentGranted)) {
      continue;
    }
    final stages = switch (reminder.trigger) {
      EventReminderTrigger(:final stages) => stages.map((stage) => stage.id),
      _ => const ['default'],
    };
    for (final date in reminder.recurrence.datesWithin(
      startInclusive,
      endInclusive,
    )) {
      for (final stageId in stages) {
        final candidate = ReminderOccurrenceCandidate(
          reminderId: reminder.id,
          recurrenceDate: date,
          stageId: stageId,
        );
        if (!existingKeys.contains(candidate.logicalIdentity)) {
          additions.add(candidate);
        }
      }
    }
  }

  additions.sort((a, b) {
    final reminder = a.reminderId.value.compareTo(b.reminderId.value);
    if (reminder != 0) return reminder;
    final date = a.recurrenceDate.compareTo(b.recurrenceDate);
    return date != 0 ? date : a.stageId.compareTo(b.stageId);
  });

  final cancellations = current
      .where((occurrence) {
        if (occurrence.deliveryState != ReminderDeliveryState.pending &&
            occurrence.deliveryState != ReminderDeliveryState.scheduled) {
          return false;
        }
        final reminder = byId[occurrence.reminderId];
        return reminder == null ||
            !reminder.enabled ||
            _blockedByConsent(reminder, cycleConsentGranted);
      })
      .toList(growable: false);

  return ReminderOccurrenceReconciliation(
    additions: additions,
    cancellations: cancellations,
  );
}

bool _blockedByConsent(ReminderDefinition reminder, bool consentGranted) {
  if (consentGranted) return false;
  final trigger = reminder.trigger;
  return trigger is ContextReminderTrigger &&
      trigger.conditions.any((condition) => condition.requiresCycleConsent);
}
