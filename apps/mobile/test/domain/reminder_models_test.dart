import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/reminder_reconciliation.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final ids = _Ids();
  final date = LocalDate(2024, 1, 31);
  final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  test('reminder occurrence windows count inclusive civil dates', () {
    final start = LocalDate(2026, 12, 6);
    expect(reminderOccurrenceWindowEndInclusive(start, 1), start);
    expect(
      reminderOccurrenceWindowEndInclusive(start, 30),
      LocalDate(2027, 1, 4),
    );
    expect(
      reminderOccurrenceWindowEndInclusive(start, 366),
      LocalDate(2027, 12, 6),
    );
    expect(
      () => reminderOccurrenceWindowEndInclusive(start, 0),
      throwsArgumentError,
    );
  });

  test('reconciliation reactivates only unallocated cancelled occurrences', () {
    final reminderId = ids.next();
    final reminder = ReminderDefinition(
      id: reminderId,
      title: 'Synthetic reminder',
      trigger: HabitReminderTrigger(
        minimumIntervalDays: 1,
        maximumIntervalDays: 1,
      ),
      recurrence: ReminderRecurrenceRule.once(date: LocalDate(2024, 2, 1)),
      createdAt: now,
      modifiedAt: now,
    );
    final cancelled = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: LocalDate(2024, 2, 1),
      stageId: 'default',
      deliveryState: ReminderDeliveryState.cancelled,
    );
    final plan = planReminderOccurrenceReconciliation(
      definitions: [reminder],
      existing: [cancelled],
      startInclusive: LocalDate(2024, 2, 1),
      endInclusive: LocalDate(2024, 2, 1),
      cycleConsentGranted: false,
    );
    expect(plan.reactivations, [cancelled]);
    expect(plan.additions, isEmpty);
    final withOutcome = planReminderOccurrenceReconciliation(
      definitions: [reminder],
      existing: [cancelled],
      startInclusive: LocalDate(2024, 2, 1),
      endInclusive: LocalDate(2024, 2, 1),
      cycleConsentGranted: false,
      outcomeOccurrenceIds: [cancelled.id],
    );
    expect(withOutcome.reactivations, isEmpty);
    expect(withOutcome.additions, isEmpty);

    final allocated = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: LocalDate(2024, 2, 1),
      stageId: 'default',
      notificationId: 42,
      deliveryState: ReminderDeliveryState.cancelled,
    );
    final protected = planReminderOccurrenceReconciliation(
      definitions: [reminder],
      existing: [allocated],
      startInclusive: LocalDate(2024, 2, 1),
      endInclusive: LocalDate(2024, 2, 1),
      cycleConsentGranted: false,
    );
    expect(protected.reactivations, isEmpty);
    expect(protected.additions, isEmpty);
    expect(() => allocated.reactivatePending(), throwsStateError);
  });

  test(
    'recurrence is independent from trigger strategy and clamps monthly dates',
    () {
      final recurrence = ReminderRecurrenceRule.monthly(anchorDate: date);
      expect(recurrence.monthlyDate(2024, 2), LocalDate(2024, 2, 29));
      expect(recurrence.monthlyDate(2025, 2), LocalDate(2025, 2, 28));
      expect(recurrence.anchorDate.day, 31);
      expect(
        ReminderRecurrenceRule.weekly(anchorDate: LocalDate(2024, 1, 31))
            .effectiveWeekdays,
        {DateTime.wednesday},
      );
      expect(
        ReminderDefinition(
          id: ids.next(),
          title: 'Anniversary preparation',
          trigger: SpontaneousReminderTrigger(
            minimumIntervalDays: 10,
            maximumIntervalDays: 20,
            eligibleContexts: const [],
          ),
          recurrence: recurrence,
          createdAt: now,
          modifiedAt: now,
        ).recurrence.frequency,
        ReminderRecurrenceFrequency.monthly,
      );
    },
  );

  test('recurrence date expansion is deterministic and inclusive', () {
    final daily = ReminderRecurrenceRule.daily(
      anchorDate: LocalDate(2026, 12, 1),
      interval: 2,
    );
    expect(daily.datesWithin(LocalDate(2026, 12, 2), LocalDate(2026, 12, 7)), [
      LocalDate(2026, 12, 3),
      LocalDate(2026, 12, 5),
      LocalDate(2026, 12, 7),
    ]);

    final weekly = ReminderRecurrenceRule.weekly(
      anchorDate: LocalDate(2026, 12, 2),
      interval: 2,
      weekdays: {DateTime.monday, DateTime.wednesday},
    );
    expect(
      weekly.datesWithin(LocalDate(2026, 12, 1), LocalDate(2026, 12, 20)),
      [
        LocalDate(2026, 12, 2),
        LocalDate(2026, 12, 14),
        LocalDate(2026, 12, 16),
      ],
    );

    expect(
      ReminderRecurrenceRule.monthly(anchorDate: LocalDate(2024, 1, 31))
          .datesWithin(LocalDate(2024, 2, 1), LocalDate(2024, 3, 31)),
      [LocalDate(2024, 2, 29), LocalDate(2024, 3, 31)],
    );
  });

  test('recurrence expansion rejects reversed and excessive windows', () {
    final recurrence = ReminderRecurrenceRule.daily(
      anchorDate: LocalDate(2026, 1, 1),
    );
    expect(
      () =>
          recurrence.datesWithin(LocalDate(2026, 2, 1), LocalDate(2026, 1, 1)),
      throwsArgumentError,
    );
    expect(
      () => recurrence.datesWithin(
        LocalDate(2026, 1, 1),
        LocalDate(2026, 1, 4),
        maximumDates: 2,
      ),
      throwsStateError,
    );
  });

  test('occurrence reconciliation returns only missing identities', () {
    final reminderId = ids.next();
    final reminder = ReminderDefinition(
      id: reminderId,
      title: 'Weekly thought',
      trigger: SpontaneousReminderTrigger(
        minimumIntervalDays: 1,
        maximumIntervalDays: 1,
        eligibleContexts: const [],
      ),
      recurrence: ReminderRecurrenceRule.daily(
        anchorDate: LocalDate(2026, 12, 1),
      ),
      createdAt: now,
      modifiedAt: now,
    );
    final existing = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: LocalDate(2026, 12, 2),
      stageId: 'default',
      deliveryState: ReminderDeliveryState.scheduled,
    );
    final plan = planReminderOccurrenceReconciliation(
      definitions: [reminder],
      existing: [existing],
      startInclusive: LocalDate(2026, 12, 1),
      endInclusive: LocalDate(2026, 12, 3),
      cycleConsentGranted: false,
    );
    expect(plan.additions.map((candidate) => candidate.logicalIdentity), [
      '${reminderId.value}|2026-12-01|default',
      '${reminderId.value}|2026-12-03|default',
    ]);
    expect(plan.cancellations, isEmpty);
  });

  test('reconciliation plans cancellation for disabled reminder only', () {
    final reminderId = ids.next();
    final reminder = ReminderDefinition(
      id: reminderId,
      title: 'Private context reminder',
      trigger: ContextReminderTrigger(
        conditions: const [
          ContextCondition(
            kind: ContextConditionKind.carePreparation,
            requiresCycleConsent: true,
          ),
        ],
      ),
      recurrence: ReminderRecurrenceRule.once(date: date),
      createdAt: now,
      modifiedAt: now,
    );
    final occurrence = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: date,
      stageId: 'default',
      deliveryState: ReminderDeliveryState.scheduled,
    );
    final plan = planReminderOccurrenceReconciliation(
      definitions: [reminder],
      existing: [occurrence],
      startInclusive: date,
      endInclusive: date,
      cycleConsentGranted: false,
    );
    expect(plan.additions, isEmpty);
    expect(plan.cancellations, [same(occurrence)]);
  });

  test('reconciliation cancels stale future dates outside its materialization window', () {
    final reminderId = ids.next();
    final reminder = ReminderDefinition(
      id: reminderId,
      title: 'Weekly preparation',
      trigger: SpontaneousReminderTrigger(
        minimumIntervalDays: 1,
        maximumIntervalDays: 1,
        eligibleContexts: const [],
      ),
      recurrence: ReminderRecurrenceRule.weekly(
        anchorDate: LocalDate(2026, 12, 1),
        weekdays: {DateTime.tuesday},
      ),
      createdAt: now,
      modifiedAt: now,
    );
    final staleFuture = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: LocalDate(2026, 12, 3),
      stageId: 'default',
    );
    final materializedAnchor = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: LocalDate(2026, 12, 1),
      stageId: 'default',
    );
    final validFuture = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: LocalDate(2026, 12, 8),
      stageId: 'default',
    );

    final plan = planReminderOccurrenceReconciliation(
      definitions: [reminder],
      existing: [staleFuture, materializedAnchor, validFuture],
      startInclusive: LocalDate(2026, 12, 1),
      endInclusive: LocalDate(2026, 12, 1),
      cycleConsentGranted: false,
    );

    expect(plan.cancellations, [same(staleFuture)]);
    expect(plan.additions, isEmpty);
  });

  test('event triggers support multiple relative stages', () {
    final trigger = EventReminderTrigger(
      occasionId: ids.next(),
      stages: [
        ReminderTriggerStage(id: 'one_week', offsetMinutes: -10080),
        ReminderTriggerStage(id: 'one_day', offsetMinutes: -1440),
      ],
    );
    expect(trigger.stages, hasLength(2));
    expect(trigger.strategyCode, 'event');
  });

  test(
    'event occurrence reconciliation follows the canonical occasion date',
    () {
      final occasionId = ids.next();
      final reminderId = ids.next();
      final reminder = ReminderDefinition(
        id: reminderId,
        title: 'Occasion preparation',
        trigger: EventReminderTrigger(
          occasionId: occasionId,
          stages: [
            ReminderTriggerStage(id: 'week', offsetMinutes: -10080),
            ReminderTriggerStage(id: 'day', offsetMinutes: -1440),
          ],
        ),
        recurrence: ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 10)),
        createdAt: now,
        modifiedAt: now,
      );
      final oldPending = ReminderOccurrence(
        id: ids.next(),
        reminderId: reminderId,
        recurrenceDate: LocalDate(2026, 12, 10),
        stageId: 'week',
      );
      final oldDelivered = ReminderOccurrence(
        id: ids.next(),
        reminderId: reminderId,
        recurrenceDate: LocalDate(2026, 12, 10),
        stageId: 'day',
        deliveryState: ReminderDeliveryState.delivered,
      );

      final plan = planReminderOccurrenceReconciliation(
        definitions: [reminder],
        occasions: [
          Occasion(
            id: occasionId,
            title: 'Synthetic occasion',
            date: LocalDate(2026, 12, 20),
          ),
        ],
        existing: [oldPending, oldDelivered],
        startInclusive: LocalDate(2026, 12, 20),
        endInclusive: LocalDate(2026, 12, 31),
        cycleConsentGranted: false,
      );

      expect(plan.additions, hasLength(2));
      expect(plan.additions.map((item) => item.recurrenceDate).toSet(), {
        LocalDate(2026, 12, 20),
      });
      expect(plan.cancellations, [same(oldPending)]);
    },
  );

  test(
    'habit occurrence decisions retain selected local schedule across restarts',
    () {
      final decision = ReminderSchedulingDecision(
        selectedDate: LocalDate(2026, 12, 9),
        selectedTime: LocalTime(18, 30),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        decidedAt: now,
        inputFingerprint: 'rule-v1|context-v2',
      );
      final occurrence = ReminderOccurrence(
        id: ids.next(),
        reminderId: ids.next(),
        recurrenceDate: LocalDate(2026, 12, 3),
        stageId: 'default',
        decision: decision,
        notificationId: 2147483647,
      );
      expect(occurrence.logicalIdentity, contains('2026-12-03'));
      expect(occurrence.decision!.selectedDate, LocalDate(2026, 12, 9));
      expect(
        () => occurrence.copyWith(notificationId: 2147483648),
        throwsArgumentError,
      );
      expect(
        occurrence
            .transitionDeliveryTo(ReminderDeliveryState.scheduled)
            .deliveryState,
        ReminderDeliveryState.scheduled,
      );
    },
  );

  test('notification identifiers are signed 32-bit and duplicate occurrence keys reject', () {
    expect(
      () => ReminderOccurrence(
        id: ids.next(),
        reminderId: ids.next(),
        recurrenceDate: date,
        stageId: 'default',
        notificationId: -2147483649,
      ),
      throwsArgumentError,
    );
    final reminderId = ids.next();
    final first = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: date,
      stageId: 'default',
    );
    final duplicate = ReminderOccurrence(
      id: ids.next(),
      reminderId: reminderId,
      recurrenceDate: date,
      stageId: 'default',
    );
    expect(
      () => ReminderOccurrenceSet([first, duplicate]),
      throwsArgumentError,
    );
  });

  test('consent withdrawal invalidates cycle-dependent context conditions', () {
    const condition = ContextCondition(
      kind: ContextConditionKind.carePreparation,
      requiresCycleConsent: true,
    );
    expect(condition.isValidFor(cycleConsentGranted: false), isFalse);
    expect(condition.isValidFor(cycleConsentGranted: true), isTrue);
    final expiring = ContextCondition(
      kind: ContextConditionKind.carePreparation,
      validUntil: now,
    );
    expect(expiring.isValidFor(cycleConsentGranted: true), isFalse);
    expect(expiring.isValidFor(cycleConsentGranted: true, at: now), isTrue);
    expect(
      expiring.isValidFor(
        cycleConsentGranted: true,
        at: UtcInstant.fromMicrosecondsSinceEpoch(
          now.microsecondsSinceEpoch + 1,
        ),
      ),
      isFalse,
    );
  });

  test(
    'outcome corrections expose one effective value and unknown is not failure',
    () {
      final first = ReminderOutcomeRevision(
        id: ids.next(),
        occurrenceId: ids.next(),
        outcome: ReminderOutcome.unknown,
        recordedAt: now,
      );
      final correction = ReminderOutcomeRevision(
        id: ids.next(),
        occurrenceId: first.occurrenceId,
        outcome: ReminderOutcome.followedThrough,
        recordedAt: now,
        correctsRevisionId: first.id,
      );
      final history = ReminderOutcomeHistory([first])
          .appendCorrection(correction);
      expect(history.effectiveOutcome, ReminderOutcome.followedThrough);
      expect(history.effectiveRevision!.id, correction.id);
      expect(history.revisions, hasLength(2));
      expect(ReminderOutcome.unknown.isFailure, isFalse);
      expect(ReminderOutcome.pending.isFailure, isFalse);
    },
  );

  test('outcome correction history rejects cycles', () {
    final occurrenceId = ids.next();
    final firstId = ids.next();
    final secondId = ids.next();
    final first = ReminderOutcomeRevision(
      id: firstId,
      occurrenceId: occurrenceId,
      outcome: ReminderOutcome.unknown,
      recordedAt: now,
      correctsRevisionId: secondId,
    );
    final second = ReminderOutcomeRevision(
      id: secondId,
      occurrenceId: occurrenceId,
      outcome: ReminderOutcome.followedThrough,
      recordedAt: now,
      correctsRevisionId: firstId,
    );
    expect(() => ReminderOutcomeHistory([first, second]), throwsArgumentError);
  });

  test('one occurrence cannot have multiple independent outcome roots', () {
    final occurrenceId = ids.next();
    expect(
      () => ReminderOutcomeHistory([
        ReminderOutcomeRevision(
          id: ids.next(),
          occurrenceId: occurrenceId,
          outcome: ReminderOutcome.unknown,
          recordedAt: now,
        ),
        ReminderOutcomeRevision(
          id: ids.next(),
          occurrenceId: occurrenceId,
          outcome: ReminderOutcome.followedThrough,
          recordedAt: now,
        ),
      ]),
      throwsArgumentError,
    );
  });
}

final class _Ids implements UuidV4Generator {
  var value = 1;

  @override
  UuidV4 next() {
    final tail = (value++).toString().padLeft(12, '0');
    return UuidV4.parse('00000000-0000-4000-8000-$tail');
  }
}
