import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/canonical_relationship_validation.dart';
import 'package:together/domain/insights_goals.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';

import '../support/activity_definition_builder.dart';

void main() {
  final ids = _Ids();
  final time = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_123);
  final zone = TimeZoneId.parse('Asia/Tehran');

  test('definition edits and deletion cannot alter action snapshot', () {
    final definition = testActivityDefinition(
      id: 'snapshot-history',
      name: 'Make tea',
      personalNotes: 'Private preference',
      requiresPreparation: true,
      preparationNotes: 'Private details',
    );
    final action = RecordedAction(
      id: ids.next(),
      occurredAt: time,
      originalLocalDate: LocalDate(2026, 12, 3),
      timeZoneId: zone,
      snapshot: ActivitySnapshot.fromDefinition(definition),
      categoryCode: definition.categoryCode,
      origin: RecordedActionOrigin.selfInitiated,
      actionNotes: 'I brought it after work.',
    );
    final edited = definition.copyWith(name: 'Bring herbal tea');
    expect(edited.name, isNot(action.snapshot.activityName));
    expect(action.snapshot.activityName, 'Make tea');
    expect(action.snapshot.toJson(), isNot(contains('personalNotes')));
    expect(action.snapshot.toJson(), isNot(contains('preparationNotes')));
    expect(action.actionNotes, 'I brought it after work.');
  });

  test('effective corrected action contributes once and whole-chain removal is final', () {
    final definition = testActivityDefinition(id: 'counted', name: 'Call');
    final original = RecordedAction(
      id: ids.next(),
      occurredAt: time,
      originalLocalDate: LocalDate(2026, 12, 3),
      timeZoneId: zone,
      snapshot: ActivitySnapshot.fromDefinition(definition),
      categoryCode: definition.categoryCode,
      origin: RecordedActionOrigin.selfInitiated,
    );
    final correction = original.corrected(
      id: ids.next(),
      occurredAt: time,
      originalLocalDate: original.originalLocalDate,
      timeZoneId: zone,
      snapshot: original.snapshot,
      categoryCode: original.categoryCode,
      origin: original.origin,
    );
    final history = RecordedActionHistory([original, correction]);
    final goal = PersonalGoal(
      id: ids.next(),
      title: 'Log a thoughtful moment',
      targetCount: 1,
      frequency: InsightsGoalFrequency.monthly,
      createdAt: time,
    );
    final progress = InsightsGoalCalculator.calculateRecorded(
      goal: goal,
      history: history,
      now: DateTime(2026, 12, 3),
    );
    expect(history.effectiveActions, hasLength(1));
    expect(progress.actionCount, 1);
    expect(history.deleteChainFor(correction.id).effectiveActions, isEmpty);
  });

  test('plans distinguish standalone and occasion anchors and preserve completed steps', () {
    final planId = ids.next();
    final stepId = ids.next();
    final completed = PlanStep(
      id: stepId,
      planId: planId,
      title: 'Book a table',
      isRequired: true,
      status: PlanStepStatus.completed,
      recordedActionId: ids.next(),
    );
    final revision = PlanStepScheduleRevision(
      id: ids.next(),
      planId: planId,
      stepId: ids.next(),
      sequence: 1,
      date: LocalDate(2026, 12, 1),
      time: null,
      timeZoneId: null,
      createdAt: time,
      reason: 'Moved preparation date',
    );
    final pending = PlanStep(
      id: revision.stepId,
      planId: planId,
      title: 'Prepare a note',
      isRequired: false,
    ).reschedule(revision);
    expect(completed.status, PlanStepStatus.completed);
    expect(completed.scheduleRevisions, isEmpty);
    expect(pending.scheduleRevisionCount, 1);
    expect(
      PlanScheduleAnchor.standalone(date: LocalDate(2026, 12, 3)).kind,
      PlanAnchorKind.standalone,
    );
    expect(
      PlanScheduleAnchor.occasion(ids.next()).kind,
      PlanAnchorKind.occasion,
    );
    final occasionId = ids.next();
    final occasion = Occasion(
      id: occasionId,
      title: 'Anniversary',
      date: LocalDate(2026, 12, 12),
    );
    final anchoredPlan = MomentPlan(
      id: ids.next(),
      title: 'Prepare together',
      planType: PlanType.simple,
      scheduleAnchor: PlanScheduleAnchor.occasion(occasionId),
      createdAt: time,
      modifiedAt: time,
    );
    expect(
      () => CanonicalRelationshipValidation.plan(plan: anchoredPlan),
      throwsArgumentError,
    );
    expect(
      () => CanonicalRelationshipValidation.plan(
        plan: anchoredPlan,
        occasions: [occasion],
      ),
      returnsNormally,
    );
  });

  test('logical reminder identity ignores delivery-time revision and keeps month anchor', () {
    final reminderId = ids.next();
    final occurrenceId = ids.next();
    final occurrence = ReminderOccurrence(
      id: occurrenceId,
      reminderId: reminderId,
      recurrenceDate: LocalDate(2026, 2, 28),
      stageId: 'main',
      decision: ReminderSchedulingDecision(
        selectedDate: LocalDate(2026, 2, 28),
        selectedTime: LocalTime(19, 0),
        timeZoneId: zone,
        decidedAt: time,
        inputFingerprint: 'synthetic-v1',
        randomSelectionSeed: 7,
      ),
    );
    final moved = occurrence.copyWith(notificationId: 17);
    expect(moved.logicalIdentity, occurrence.logicalIdentity);
    final monthly = ReminderRecurrenceRule.monthly(
      anchorDate: LocalDate(2024, 1, 31),
    );
    expect(monthly.monthlyDate(2024, 2), LocalDate(2024, 2, 29));
    expect(monthly.monthlyDate(2025, 2), LocalDate(2025, 2, 28));
    final eventReminder = ReminderDefinition(
      id: reminderId,
      title: 'Anniversary preparation',
      trigger: EventReminderTrigger(
        occasionId: ids.next(),
        stages: [
          ReminderTriggerStage(id: 'week_before', offsetMinutes: -10080),
        ],
      ),
      recurrence: ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 12)),
      createdAt: time,
      modifiedAt: time,
    );
    expect(
      () => CanonicalRelationshipValidation.reminder(definition: eventReminder),
      throwsArgumentError,
    );
  });

  test(
    'cycle withdrawal, history deletion, and all-data deletion stay distinct',
    () {
      final consent = CycleConsentEvent(
        id: ids.next(),
        action: CycleConsentAction.granted,
        occurredAt: time,
        sequence: 0,
        consentVersion: 'v1',
        provenance: ConsentProvenance.explicitAgreement,
      );
      final record = CycleRecord(
        id: ids.next(),
        startDate: LocalDate(2026, 11, 1),
        endDate: LocalDate(2026, 11, 3),
        createdAt: time,
        modifiedAt: time,
        consentEventId: consent.id,
      );
      final active = CycleDataState(
        records: [record],
        consentEvents: [consent],
        settings: CycleTrackingSettings(trackingEnabled: true),
      );
      expect(active.recordsEligibleForProcessing, [record]);
      final withdrawal = CycleConsentEvent(
        id: ids.next(),
        action: CycleConsentAction.withdrawn,
        occurredAt: UtcInstant.fromMicrosecondsSinceEpoch(
          time.microsecondsSinceEpoch + 1,
        ),
        sequence: 0,
      );
      final withdrawn = active.withdrawConsent(withdrawal);
      expect(
        withdrawn.settings.processingAllowed(withdrawn.consentHistory),
        isFalse,
      );
      expect(withdrawn.recordsEligibleForProcessing, isEmpty);
      expect(withdrawn.records, [record]);
      expect(withdrawn.deleteHistory().records, isEmpty);
      expect(withdrawn.deleteHistory().consentHistory.ordered, hasLength(2));
      expect(withdrawn.deleteAllCycleData().consentHistory.ordered, isEmpty);

      final renewed = CycleConsentEvent(
        id: ids.next(),
        action: CycleConsentAction.granted,
        occurredAt: UtcInstant.fromMicrosecondsSinceEpoch(
          time.microsecondsSinceEpoch + 2,
        ),
        sequence: 0,
        consentVersion: 'v2',
        provenance: ConsentProvenance.explicitAgreement,
      );
      final legacyUnlinked = CycleRecord(
        id: ids.next(),
        startDate: LocalDate(2026, 11, 4),
        createdAt: time,
        modifiedAt: time,
      );
      final reenabled = CycleDataState(
        records: [record, legacyUnlinked],
        consentEvents: [consent, withdrawal, renewed],
        settings: CycleTrackingSettings(trackingEnabled: true),
      );
      expect(reenabled.recordsEligibleForProcessing, [record]);
    },
  );

  test(
    'explicit preference boundaries block only matching unexpired contexts',
    () {
      final boundary = PartnerPreference(
        id: ids.next(),
        title: 'No surprise visits',
        type: PartnerPreferenceType.boundary,
        categoryCode: ActivityCategoryCode('preference.boundary'),
        contextCodes: [ActivityContextCode.periodPreparation],
        authoredBy: PreferenceAuthor.user,
        provenance: PreferenceProvenance.explicit,
        createdAt: time,
        modifiedAt: time,
        expiresOn: LocalDate(2026, 12, 3),
      );
      expect(
        boundary.isHardBoundaryFor(
          context: ActivityContextCode.periodPreparation,
          date: LocalDate(2026, 12, 3),
        ),
        isTrue,
      );
      expect(
        boundary.isHardBoundaryFor(
          context: ActivityContextCode.everydayCare,
          date: LocalDate(2026, 12, 3),
        ),
        isFalse,
      );
      expect(
        boundary.isHardBoundaryFor(
          context: ActivityContextCode.periodPreparation,
          date: LocalDate(2026, 12, 4),
        ),
        isFalse,
      );
    },
  );

  test('measured zero differs from unavailable history and local report date is stable', () {
    final goal = PersonalGoal(
      id: ids.next(),
      title: 'A monthly habit',
      targetCount: 2,
      frequency: InsightsGoalFrequency.monthly,
      createdAt: time,
    );
    final definition = testActivityDefinition(id: 'tz-stable', name: 'Visit');
    final action = RecordedAction(
      id: ids.next(),
      occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 3, 23)),
      originalLocalDate: LocalDate(2026, 12, 4),
      timeZoneId: zone,
      snapshot: ActivitySnapshot.fromDefinition(definition),
      categoryCode: definition.categoryCode,
      origin: RecordedActionOrigin.unknown,
    );
    final history = RecordedActionHistory([action]);
    final recorded = InsightsGoalCalculator.calculateRecorded(
      goal: goal,
      history: history,
      now: DateTime(2026, 12, 4),
    );
    expect(recorded.actionCount, 1);
    expect(recorded.window.contains(DateTime(2026, 12, 4)), isTrue);
    expect(
      InsightsGoalCalculator.calculateRecorded(
        goal: goal,
        history: null,
        now: DateTime(2026, 12, 4),
      ).actionCount,
      isNull,
    );
    expect(
      InsightsGoalCalculator.calculateRecorded(
        goal: goal,
        history: RecordedActionHistory([]),
        now: DateTime(2026, 12, 4),
      ).actionCount,
      0,
    );
  });
}

final class _Ids implements UuidV4Generator {
  int _next = 100;
  @override
  UuidV4 next() => UuidV4.parse(
    '550e8400-e29b-41d4-a716-${(_next++).toRadixString(16).padLeft(12, '0')}',
  );
}
