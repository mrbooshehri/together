import 'reminder_models.dart';
import 'planning_models.dart';
import 'value_types.dart';

/// Returns the inclusive final local date for a bounded count of civil dates.
/// A one-day window contains only [startInclusive].
LocalDate reminderOccurrenceWindowEndInclusive(
  LocalDate startInclusive,
  int windowDays,
) {
  if (windowDays < 1 || windowDays > 366) {
    throw ArgumentError.value(windowDays, 'windowDays', 'Expected 1–366 days.');
  }
  final end = DateTime.utc(
    startInclusive.year,
    startInclusive.month,
    startInclusive.day,
  ).add(Duration(days: windowDays - 1));
  return LocalDate(end.year, end.month, end.day);
}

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
    required Iterable<ReminderOccurrence> reactivations,
    required Iterable<ReminderOccurrence> cancellations,
  }) : additions = List.unmodifiable(additions),
       reactivations = List.unmodifiable(reactivations),
       cancellations = List.unmodifiable(cancellations);

  final List<ReminderOccurrenceCandidate> additions;
  final List<ReminderOccurrence> reactivations;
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
    required Iterable<ReminderOccurrence> reactivated,
    required Iterable<ReminderOccurrence> cancelled,
  }) : created = List.unmodifiable(created),
       reactivated = List.unmodifiable(reactivated),
       cancelled = List.unmodifiable(cancelled);

  final List<ReminderOccurrence> created;
  final List<ReminderOccurrence> reactivated;
  final List<ReminderOccurrence> cancelled;
}

ReminderOccurrenceReconciliation planReminderOccurrenceReconciliation({
  required Iterable<ReminderDefinition> definitions,
  Iterable<Occasion> occasions = const [],
  required Iterable<ReminderOccurrence> existing,
  required LocalDate startInclusive,
  required LocalDate endInclusive,
  required bool cycleConsentGranted,
  Iterable<UuidV4> outcomeOccurrenceIds = const [],
}) {
  final byId = <UuidV4, ReminderDefinition>{};
  for (final definition in definitions) {
    if (byId.containsKey(definition.id)) {
      throw ArgumentError('Reminder definitions must have unique IDs.');
    }
    byId[definition.id] = definition;
  }
  final current = ReminderOccurrenceSet(existing).occurrences;
  final occasionsById = {for (final item in occasions) item.id: item};
  final existingByKey = {
    for (final item in current) item.logicalIdentity: item,
  };
  final occurrencesWithOutcomes = outcomeOccurrenceIds.toSet();
  final desiredKeys = <String>{};
  final additions = <ReminderOccurrenceCandidate>[];
  final reactivations = <ReminderOccurrence>[];

  for (final reminder in byId.values) {
    if (!reminder.enabled || _blockedByConsent(reminder, cycleConsentGranted)) {
      continue;
    }
    late final Iterable<LocalDate> dates;
    late final Iterable<String> stages;
    if (reminder.trigger case final EventReminderTrigger trigger) {
      final occasion = occasionsById[trigger.occasionId];
      dates =
          occasion != null &&
              occasion.date.compareTo(startInclusive) >= 0 &&
              occasion.date.compareTo(endInclusive) <= 0
          ? [occasion.date]
          : const [];
      stages = trigger.stages.map((stage) => stage.id);
    } else {
      dates = reminder.recurrence.datesWithin(startInclusive, endInclusive);
      stages = const ['default'];
    }
    for (final date in dates) {
      for (final stageId in stages) {
        final candidate = ReminderOccurrenceCandidate(
          reminderId: reminder.id,
          recurrenceDate: date,
          stageId: stageId,
        );
        desiredKeys.add(candidate.logicalIdentity);
        final existingOccurrence = existingByKey[candidate.logicalIdentity];
        if (existingOccurrence == null) {
          additions.add(candidate);
        } else if (existingOccurrence.deliveryState ==
                ReminderDeliveryState.cancelled &&
            existingOccurrence.notificationId == null &&
            !occurrencesWithOutcomes.contains(existingOccurrence.id)) {
          reactivations.add(existingOccurrence);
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
        if (reminder == null ||
            !reminder.enabled ||
            _blockedByConsent(reminder, cycleConsentGranted)) {
          return true;
        }
        if (reminder.trigger case final EventReminderTrigger trigger) {
          final occasion = occasionsById[trigger.occasionId];
          return occasion == null ||
              occurrence.recurrenceDate != occasion.date ||
              !trigger.stages.any((stage) => stage.id == occurrence.stageId);
        }
        final recurrenceDate = occurrence.recurrenceDate;
        final inWindow =
            recurrenceDate.compareTo(startInclusive) >= 0 &&
            recurrenceDate.compareTo(endInclusive) <= 0;
        final stillMatchesDefinition =
            occurrence.stageId == 'default' &&
            reminder.recurrence
                .datesWithin(recurrenceDate, recurrenceDate)
                .contains(recurrenceDate);
        return !stillMatchesDefinition ||
            (inWindow && !desiredKeys.contains(occurrence.logicalIdentity));
      })
      .toList(growable: false);

  return ReminderOccurrenceReconciliation(
    additions: additions,
    reactivations: reactivations,
    cancellations: cancellations,
  );
}

bool _blockedByConsent(ReminderDefinition reminder, bool consentGranted) {
  if (consentGranted) return false;
  final trigger = reminder.trigger;
  return trigger is ContextReminderTrigger &&
      trigger.conditions.any((condition) => condition.requiresCycleConsent);
}
