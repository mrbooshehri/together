import 'recorded_actions.dart';
import 'value_types.dart';

enum ReminderRecurrenceFrequency { once, daily, weekly, monthly }

/// Recurrence dates are local calendar dates. The original monthly anchor is
/// retained even when a short month requires clamping.
final class ReminderRecurrenceRule {
  ReminderRecurrenceRule._({
    required this.frequency,
    required this.interval,
    required this.anchorDate,
    required this.weekdays,
    required this.monthlyAnchorDay,
  });

  factory ReminderRecurrenceRule.once({required LocalDate date}) =>
      ReminderRecurrenceRule._(
        frequency: ReminderRecurrenceFrequency.once,
        interval: 1,
        anchorDate: date,
        weekdays: const {},
        monthlyAnchorDay: date.day,
      );

  factory ReminderRecurrenceRule.daily({
    required LocalDate anchorDate,
    int interval = 1,
  }) => _recurrence(ReminderRecurrenceFrequency.daily, anchorDate, interval);

  factory ReminderRecurrenceRule.weekly({
    required LocalDate anchorDate,
    int interval = 1,
    Set<int> weekdays = const {},
  }) {
    if (weekdays.any((day) => day < DateTime.monday || day > DateTime.sunday)) {
      throw ArgumentError(
        'Weekly weekdays must use Monday=1 through Sunday=7.',
      );
    }
    return ReminderRecurrenceRule._(
      frequency: ReminderRecurrenceFrequency.weekly,
      interval: _positive(interval, 'interval'),
      anchorDate: anchorDate,
      weekdays: Set.unmodifiable(weekdays),
      monthlyAnchorDay: anchorDate.day,
    );
  }

  factory ReminderRecurrenceRule.monthly({
    required LocalDate anchorDate,
    int interval = 1,
  }) => _recurrence(ReminderRecurrenceFrequency.monthly, anchorDate, interval);

  final ReminderRecurrenceFrequency frequency;
  final int interval;
  final LocalDate anchorDate;
  final Set<int> weekdays;
  final int monthlyAnchorDay;

  /// An empty weekly weekday set means the anchor date's weekday.
  Set<int> get effectiveWeekdays =>
      frequency == ReminderRecurrenceFrequency.weekly && weekdays.isEmpty
      ? {DateTime(anchorDate.year, anchorDate.month, anchorDate.day).weekday}
      : weekdays;

  LocalDate monthlyDate(int year, int month) {
    if (frequency != ReminderRecurrenceFrequency.monthly) {
      throw StateError('Only monthly recurrence has a monthly date.');
    }
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    return LocalDate(year, month, monthlyAnchorDay.clamp(1, lastDay));
  }

  /// Returns recurrence dates within an inclusive, bounded local-date window.
  /// This is a pure planning operation; it does not allocate IDs or schedule
  /// platform notifications. A repository reconciler can use logical identity
  /// to insert only missing occurrences transactionally.
  List<LocalDate> datesWithin(
    LocalDate startInclusive,
    LocalDate endInclusive, {
    int maximumDates = 1000,
  }) {
    if (startInclusive.compareTo(endInclusive) > 0) {
      throw ArgumentError('Recurrence date window is reversed.');
    }
    if (maximumDates < 1) {
      throw ArgumentError.value(maximumDates, 'maximumDates');
    }
    final start = DateTime.utc(
      startInclusive.year,
      startInclusive.month,
      startInclusive.day,
    );
    final end = DateTime.utc(
      endInclusive.year,
      endInclusive.month,
      endInclusive.day,
    );
    if (end.difference(start).inDays > 3660) {
      throw ArgumentError('Recurrence window cannot exceed ten years.');
    }
    final first =
        start.isAfter(
          DateTime.utc(anchorDate.year, anchorDate.month, anchorDate.day),
        )
        ? start
        : DateTime.utc(anchorDate.year, anchorDate.month, anchorDate.day);
    final dates = <LocalDate>[];
    for (
      var day = first;
      !day.isAfter(end);
      day = day.add(const Duration(days: 1))
    ) {
      final date = LocalDate(day.year, day.month, day.day);
      final matches = switch (frequency) {
        ReminderRecurrenceFrequency.once => date == anchorDate,
        ReminderRecurrenceFrequency.daily =>
          day
                      .difference(
                        DateTime.utc(
                          anchorDate.year,
                          anchorDate.month,
                          anchorDate.day,
                        ),
                      )
                      .inDays %
                  interval ==
              0,
        ReminderRecurrenceFrequency.weekly => _matchesWeek(date, day),
        ReminderRecurrenceFrequency.monthly =>
          ((date.year - anchorDate.year) * 12 + date.month - anchorDate.month) %
                      interval ==
                  0 &&
              date == monthlyDate(date.year, date.month),
      };
      if (!matches) continue;
      if (dates.length == maximumDates) {
        throw StateError('Recurrence window exceeds maximum occurrence count.');
      }
      dates.add(date);
    }
    return List.unmodifiable(dates);
  }

  bool _matchesWeek(LocalDate date, DateTime day) {
    final anchor = DateTime.utc(
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
    );
    final anchorMonday = anchor.subtract(Duration(days: anchor.weekday - 1));
    final dateMonday = day.subtract(Duration(days: day.weekday - 1));
    final week = dateMonday.difference(anchorMonday).inDays ~/ 7;
    return date.compareTo(anchorDate) >= 0 &&
        week % interval == 0 &&
        effectiveWeekdays.contains(day.weekday);
  }

  static ReminderRecurrenceRule _recurrence(
    ReminderRecurrenceFrequency frequency,
    LocalDate anchorDate,
    int interval,
  ) => ReminderRecurrenceRule._(
    frequency: frequency,
    interval: _positive(interval, 'interval'),
    anchorDate: anchorDate,
    weekdays: const {},
    monthlyAnchorDay: anchorDate.day,
  );
}

enum ReminderTriggerStrategy { event, habit, spontaneous, context }

sealed class ReminderTrigger {
  const ReminderTrigger();
  ReminderTriggerStrategy get strategy;
  String get strategyCode => switch (strategy) {
    ReminderTriggerStrategy.event => 'event',
    ReminderTriggerStrategy.habit => 'habit',
    ReminderTriggerStrategy.spontaneous => 'spontaneous',
    ReminderTriggerStrategy.context => 'context',
  };
}

final class ReminderTriggerStage {
  ReminderTriggerStage({
    required String id,
    required this.offsetMinutes,
    this.isRequired = true,
  }) : id = _required(id, 'id');

  final String id;
  final int offsetMinutes;
  final bool isRequired;
}

final class EventReminderTrigger extends ReminderTrigger {
  EventReminderTrigger({
    required this.occasionId,
    required Iterable<ReminderTriggerStage> stages,
  }) : stages = List.unmodifiable(stages) {
    if (this.stages.isEmpty) {
      throw ArgumentError('Event trigger needs a stage.');
    }
    if (this.stages.map((stage) => stage.id).toSet().length !=
        this.stages.length) {
      throw ArgumentError('Reminder stage IDs must be unique.');
    }
  }
  final UuidV4 occasionId;
  final List<ReminderTriggerStage> stages;
  @override
  ReminderTriggerStrategy get strategy => ReminderTriggerStrategy.event;
}

final class HabitReminderTrigger extends ReminderTrigger {
  HabitReminderTrigger({
    required this.minimumIntervalDays,
    required this.maximumIntervalDays,
    this.resetAfterRecordedAction = false,
  }) {
    _positive(minimumIntervalDays, 'minimumIntervalDays');
    _positive(maximumIntervalDays, 'maximumIntervalDays');
    if (maximumIntervalDays < minimumIntervalDays) {
      throw ArgumentError('Maximum habit interval must be >= minimum.');
    }
  }
  final int minimumIntervalDays;
  final int maximumIntervalDays;
  final bool resetAfterRecordedAction;
  @override
  ReminderTriggerStrategy get strategy => ReminderTriggerStrategy.habit;
}

final class SpontaneousReminderTrigger extends ReminderTrigger {
  SpontaneousReminderTrigger({
    required this.minimumIntervalDays,
    required this.maximumIntervalDays,
    required Iterable<ActivityContextCode> eligibleContexts,
    this.cooldownDays = 0,
  }) : eligibleContexts = Set.unmodifiable(eligibleContexts) {
    _positive(minimumIntervalDays, 'minimumIntervalDays');
    _positive(maximumIntervalDays, 'maximumIntervalDays');
    if (maximumIntervalDays < minimumIntervalDays || cooldownDays < 0) {
      throw ArgumentError('Invalid spontaneous interval or cooldown.');
    }
  }
  final int minimumIntervalDays;
  final int maximumIntervalDays;
  final int cooldownDays;
  final Set<ActivityContextCode> eligibleContexts;
  @override
  ReminderTriggerStrategy get strategy => ReminderTriggerStrategy.spontaneous;
}

enum ContextConditionKind {
  carePreparation('care_preparation'),
  inventoryReady('inventory_ready'),
  userAvailable('user_available'),
  partnerLikelyFree('partner_likely_free'),
  preferenceApplicable('preference_applicable');

  const ContextConditionKind(this.code);
  final String code;
}

final class ContextCondition {
  const ContextCondition({
    required this.kind,
    this.validUntil,
    this.requiresCycleConsent = false,
  });

  final ContextConditionKind kind;
  String get code => kind.code;
  final UtcInstant? validUntil;
  final bool requiresCycleConsent;

  bool isValidFor({required bool cycleConsentGranted, UtcInstant? at}) =>
      (!requiresCycleConsent || cycleConsentGranted) &&
      (validUntil == null || (at != null && at.compareTo(validUntil!) <= 0));
}

final class ContextReminderTrigger extends ReminderTrigger {
  ContextReminderTrigger({required Iterable<ContextCondition> conditions})
    : conditions = List.unmodifiable(conditions) {
    if (this.conditions.isEmpty) {
      throw ArgumentError('Context trigger needs conditions.');
    }
  }
  final List<ContextCondition> conditions;
  @override
  ReminderTriggerStrategy get strategy => ReminderTriggerStrategy.context;

  bool invalidatedByCycleConsentWithdrawal() =>
      conditions.any((condition) => condition.requiresCycleConsent);
}

final class ReminderDefinition {
  ReminderDefinition({
    required this.id,
    required String title,
    required this.trigger,
    required this.recurrence,
    required this.createdAt,
    required this.modifiedAt,
    this.enabled = true,
  }) : title = _required(title, 'title') {
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Reminder modification cannot predate creation.');
    }
    if (trigger is EventReminderTrigger &&
        recurrence.frequency != ReminderRecurrenceFrequency.once) {
      // Repeating event-linked triggers may recur against a recurring occasion;
      // the association semantics must be provided by that occasion.
    }
  }

  final UuidV4 id;
  final String title;
  final ReminderTrigger trigger;
  final ReminderRecurrenceRule recurrence;
  final bool enabled;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;
}

/// A selected scheduling result, retained with an occurrence so a future
/// scheduler can reuse it after restart instead of rerandomizing.
final class ReminderSchedulingDecision {
  ReminderSchedulingDecision({
    required this.selectedDate,
    required this.selectedTime,
    required this.timeZoneId,
    required this.decidedAt,
    required String inputFingerprint,
    this.randomSelectionSeed,
  }) : inputFingerprint = _required(inputFingerprint, 'inputFingerprint');

  final LocalDate selectedDate;
  final LocalTime selectedTime;
  final TimeZoneId timeZoneId;
  final UtcInstant decidedAt;
  final String inputFingerprint;
  final int? randomSelectionSeed;

  ReminderSchedulingDecision copyWith({LocalDate? selectedDate}) =>
      ReminderSchedulingDecision(
        selectedDate: selectedDate ?? this.selectedDate,
        selectedTime: selectedTime,
        timeZoneId: timeZoneId,
        decidedAt: decidedAt,
        inputFingerprint: inputFingerprint,
        randomSelectionSeed: randomSelectionSeed,
      );
}

enum ReminderDeliveryState { pending, scheduled, delivered, cancelled, failed }

enum ReminderOutcome {
  unknown,
  pending,
  followedThrough,
  notFollowedThrough,
  dismissed;

  bool get isFailure =>
      this == ReminderOutcome.notFollowedThrough ||
      this == ReminderOutcome.dismissed;
  bool get isKnown =>
      this != ReminderOutcome.unknown && this != ReminderOutcome.pending;
}

final class ReminderOccurrence {
  ReminderOccurrence({
    required this.id,
    required this.reminderId,
    required this.recurrenceDate,
    required String stageId,
    this.decision,
    int? notificationId,
    this.deliveryState = ReminderDeliveryState.pending,
  }) : stageId = _required(stageId, 'stageId'),
       notificationId = _validateNotificationId(notificationId);

  final UuidV4 id;
  final UuidV4 reminderId;
  final LocalDate recurrenceDate;
  final String stageId;
  final ReminderSchedulingDecision? decision;
  final int? notificationId;
  final ReminderDeliveryState deliveryState;

  String get logicalIdentity => '${reminderId.value}|$recurrenceDate|$stageId';

  ReminderOccurrence transitionDeliveryTo(ReminderDeliveryState next) {
    final allowed = switch (deliveryState) {
      ReminderDeliveryState.pending => {
        ReminderDeliveryState.scheduled,
        ReminderDeliveryState.cancelled,
      },
      ReminderDeliveryState.scheduled => {
        ReminderDeliveryState.delivered,
        ReminderDeliveryState.cancelled,
        ReminderDeliveryState.failed,
      },
      ReminderDeliveryState.delivered ||
      ReminderDeliveryState.cancelled ||
      ReminderDeliveryState.failed => const <ReminderDeliveryState>{},
    };
    if (!allowed.contains(next)) {
      throw StateError('Invalid reminder delivery transition.');
    }
    return ReminderOccurrence(
      id: id,
      reminderId: reminderId,
      recurrenceDate: recurrenceDate,
      stageId: stageId,
      decision: decision,
      notificationId: notificationId,
      deliveryState: next,
    );
  }

  /// Restores a cancelled occurrence only when no platform ID was allocated.
  /// Reconciliation separately excludes occurrences with recorded outcomes.
  ReminderOccurrence reactivatePending() {
    if (deliveryState != ReminderDeliveryState.cancelled ||
        notificationId != null) {
      throw StateError(
        'Only unallocated cancelled occurrences can reactivate.',
      );
    }
    return ReminderOccurrence(
      id: id,
      reminderId: reminderId,
      recurrenceDate: recurrenceDate,
      stageId: stageId,
      decision: decision,
      deliveryState: ReminderDeliveryState.pending,
    );
  }

  ReminderOccurrence copyWith({int? notificationId}) => ReminderOccurrence(
    id: id,
    reminderId: reminderId,
    recurrenceDate: recurrenceDate,
    stageId: stageId,
    decision: decision,
    notificationId: notificationId,
    deliveryState: deliveryState,
  );
}

final class ReminderOccurrenceSet {
  ReminderOccurrenceSet(Iterable<ReminderOccurrence> occurrences)
    : occurrences = List.unmodifiable(occurrences) {
    final identities = this.occurrences
        .map((item) => item.logicalIdentity)
        .toSet();
    if (identities.length != this.occurrences.length) {
      throw ArgumentError('Logical reminder occurrences must be unique.');
    }
    final ids = this.occurrences.map((item) => item.id).toSet();
    if (ids.length != this.occurrences.length) {
      throw ArgumentError('Reminder occurrence IDs must be unique.');
    }
  }
  final List<ReminderOccurrence> occurrences;
}

final class ReminderOutcomeRevision {
  const ReminderOutcomeRevision({
    required this.id,
    required this.occurrenceId,
    required this.outcome,
    required this.recordedAt,
    this.correctsRevisionId,
  });
  final UuidV4 id;
  final UuidV4 occurrenceId;
  final ReminderOutcome outcome;
  final UtcInstant recordedAt;
  final UuidV4? correctsRevisionId;
}

/// Retry-stable cross-domain operation. A repository adapter must atomically
/// append the action and outcome revision with this idempotency key.
final class CompleteReminderAndLogCommand {
  CompleteReminderAndLogCommand({
    required this.idempotencyKey,
    required this.occurrenceId,
    required this.completedAt,
    required this.action,
    required this.outcomeRevision,
  }) {
    if (action.reminderOccurrenceId != occurrenceId) {
      throw ArgumentError('Recorded action must reference the occurrence.');
    }
    if (outcomeRevision.occurrenceId != occurrenceId ||
        outcomeRevision.outcome != ReminderOutcome.followedThrough) {
      throw ArgumentError(
        'Completion must record follow-through for occurrence.',
      );
    }
  }

  final UuidV4 idempotencyKey;
  final UuidV4 occurrenceId;
  final UtcInstant completedAt;
  final RecordedAction action;
  final ReminderOutcomeRevision outcomeRevision;
}

final class ReminderOutcomeHistory {
  ReminderOutcomeHistory(Iterable<ReminderOutcomeRevision> revisions)
    : revisions = List.unmodifiable(revisions) {
    final byId = <UuidV4, ReminderOutcomeRevision>{};
    final children = <UuidV4, UuidV4>{};
    UuidV4? occurrence;
    for (final revision in this.revisions) {
      if (byId.containsKey(revision.id)) {
        throw ArgumentError('Outcome revision IDs must be unique.');
      }
      if (occurrence != null && occurrence != revision.occurrenceId) {
        throw ArgumentError('An outcome history belongs to one occurrence.');
      }
      occurrence = revision.occurrenceId;
      byId[revision.id] = revision;
      final parent = revision.correctsRevisionId;
      if (parent != null && children.containsKey(parent)) {
        throw ArgumentError('Outcome history cannot branch.');
      }
      if (parent != null) children[parent] = revision.id;
    }
    for (final revision in this.revisions) {
      final parent = revision.correctsRevisionId;
      if (parent != null && !byId.containsKey(parent)) {
        throw ArgumentError('Corrected outcome must exist.');
      }
    }
    final roots = this.revisions
        .where((revision) => revision.correctsRevisionId == null)
        .length;
    if (roots > 1) {
      throw ArgumentError('An occurrence can have only one outcome chain.');
    }
    for (final start in byId.keys) {
      final visited = <UuidV4>{};
      var current = start;
      while (byId[current]?.correctsRevisionId != null) {
        if (!visited.add(current)) {
          throw ArgumentError('Outcome correction history cannot cycle.');
        }
        current = byId[current]!.correctsRevisionId!;
      }
      if (!visited.add(current)) {
        throw ArgumentError('Outcome correction history cannot cycle.');
      }
    }
    _byId = Map.unmodifiable(byId);
    _children = Map.unmodifiable(children);
  }
  final List<ReminderOutcomeRevision> revisions;
  late final Map<UuidV4, ReminderOutcomeRevision> _byId;
  late final Map<UuidV4, UuidV4> _children;

  ReminderOutcome? get effectiveOutcome {
    if (revisions.isEmpty) return null;
    return effectiveRevision!.outcome;
  }

  ReminderOutcomeRevision? get effectiveRevision {
    if (revisions.isEmpty) return null;
    return revisions.firstWhere(
      (revision) => !_children.containsKey(revision.id),
    );
  }

  ReminderOutcomeHistory appendCorrection(ReminderOutcomeRevision correction) {
    final parent = correction.correctsRevisionId;
    if (parent == null ||
        !_byId.containsKey(parent) ||
        _children.containsKey(parent)) {
      throw ArgumentError(
        'A correction must append to the current effective outcome.',
      );
    }
    return ReminderOutcomeHistory([...revisions, correction]);
  }
}

int? _validateNotificationId(int? id) {
  if (id != null && (id < -2147483648 || id > 2147483647)) {
    throw ArgumentError.value(
      id,
      'notificationId',
      'Must fit signed 32-bit integer.',
    );
  }
  return id;
}

int _positive(int value, String name) {
  if (value <= 0) throw ArgumentError.value(value, name, 'Must be positive.');
  return value;
}

String _required(String value, String name) {
  final normalized = value.trim();
  if (normalized.isEmpty) throw ArgumentError('$name must not be blank.');
  return normalized;
}
