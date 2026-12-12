import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/canonical_serializers.dart';
import 'package:together/domain/inventory_item.dart' as canonical_inventory;
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/compatibility_adapters.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/serialization_contract.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_inventory.dart' as legacy_inventory;
import 'package:together/features/care/care_preferences_model.dart'
    as legacy_care;
import 'package:together/features/care/care_fixtures.dart' as legacy_cycle;

import '../support/activity_definition_builder.dart';

void main() {
  test('activity definition has explicit schema version and round trips', () {
    final activity = testActivityDefinition(
      id: 'versioned-activity',
      name: 'Bring tea',
    );
    final json = activity.toJson();
    expect(
      json['schemaVersion'],
      ActivityDefinition.currentSerializationVersion,
    );
    expect(ActivityDefinition.fromJson(json), activity);
    final legacyPayload = Map<String, Object?>.of(json)
      ..['schemaVersion'] = 1
      ..['categoryCode'] = 'care.comfort'
      ..remove('careCategoryCode');
    final legacy = ActivityDefinition.fromJson(legacyPayload);
    expect(legacy.generalCategory, isNull);
    expect(legacy.categoryCode, ActivityCategoryCode.careComfort);
    expect(legacy.careCategoryCode, isNull);
    final futurePayload = Map<String, Object?>.of(json)..['schemaVersion'] = 7;
    try {
      ActivityDefinition.fromJson(futurePayload);
      fail('A future version must not be decoded by dropping unknown fields.');
    } on UnsupportedEntityVersion catch (error) {
      expect(error.rawPayload, futurePayload);
    }
  });

  test('unsupported entity version retains an immutable raw payload', () {
    final error = UnsupportedEntityVersion(
      entity: 'TestEntity',
      version: 99,
      rawPayload: {
        'schemaVersion': 99,
        'future': [
          1,
          {'x': true},
        ],
      },
    );
    expect(error.rawPayload['schemaVersion'], 99);
    expect(
      () => (error.rawPayload['future'] as List).add(2),
      throwsUnsupportedError,
    );
  });

  test(
    'Care preference mapping preserves explicit data and unknown authorship',
    () {
      final result = CanonicalCompatibilityAdapters.carePreference(
        legacy_care.CarePreference(
          id: '550e8400-e29b-41d4-a716-446655440000',
          title: ' Tea ',
          category: legacy_care.PreferenceCategory.food,
          type: legacy_care.PreferenceType.like,
          context: legacy_care.PreferenceContext.everyday,
          duration: legacy_care.PreferenceDuration.temporary,
          expiresOn: DateTime(2026, 12, 31),
          createdAt: DateTime(2026, 12, 1, 10),
          updatedAt: DateTime(2026, 12, 2, 11),
          notes: '  Mint  ',
        ),
        source: CompatibilitySource.userAuthored,
      );
      expect(result.status, MappingStatus.mapped);
      expect(result.value!.authoredBy.name, 'unknown');
      expect(result.value!.provenance.name, 'unknownLegacy');
      expect(result.value!.expiresOn, LocalDate(2026, 12, 31));
      expect(result.value!.notes, 'Mint');
    },
  );

  test('demo fixture is excluded and unknown inventory remains unmapped', () {
    const item = legacy_inventory.InventoryItem(
      id: 'demo-item',
      name: 'Tea',
      category: legacy_inventory.InventoryCategory.food,
      quantity: null,
      minimum: 1,
      unit: 'packs',
    );
    expect(
      CanonicalCompatibilityAdapters.careInventoryItem(
        item,
        source: CompatibilitySource.demoFixture,
      ).status,
      MappingStatus.excludedDemo,
    );
    final unresolved = CanonicalCompatibilityAdapters.careInventoryItem(
      item,
      source: CompatibilitySource.userAuthored,
    );
    expect(unresolved.status, MappingStatus.requiresInformation);
    expect(unresolved.value, isNull);
    expect(
      unresolved.missingInformation,
      contains('original inventory creation timestamp'),
    );
    final created = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_123);
    final mapped = CanonicalCompatibilityAdapters.careInventoryItem(
      const legacy_inventory.InventoryItem(
        id: '550e8400-e29b-41d4-a716-446655440012',
        name: 'Tea',
        category: legacy_inventory.InventoryCategory.food,
        quantity: null,
        minimum: 1,
        unit: 'packs',
      ),
      source: CompatibilitySource.userAuthored,
      createdAt: created,
      modifiedAt: created,
    );
    expect(mapped.status, MappingStatus.mapped);
    expect(mapped.value!.quantity, isNull);
    expect(mapped.value!.unitCode, 'packs');
  });

  test(
    'legacy Cycle consent and missing Insights provenance are never inferred',
    () {
      final legacySession = legacy_cycle.CycleSession(
        consent: true,
        enabled: true,
        preparationDays: 5,
      );
      final settings = CanonicalCompatibilityAdapters.cycleSettings(
        legacySession,
        source: CompatibilitySource.userAuthored,
      );
      expect(settings.status, MappingStatus.requiresInformation);
      expect(settings.value!.trackingEnabled, isFalse);
      expect(
        settings.missingInformation,
        contains('versioned consent event with verified provenance'),
      );

      final oldCycle = legacy_cycle.CycleRecord(
        id: 'legacy-cycle-1',
        start: DateTime(2026, 11, 2),
        end: DateTime(2026, 11, 6),
        notes: 'Recorded note',
        createdAt: DateTime(2026, 11, 2, 8),
        updatedAt: DateTime(2026, 11, 6, 8),
      );
      expect(
        CanonicalCompatibilityAdapters.cycleRecord(
          oldCycle,
          source: CompatibilitySource.demoFixture,
        ).status,
        MappingStatus.excludedDemo,
      );
      final cycleMapping = CanonicalCompatibilityAdapters.cycleRecord(
        legacy_cycle.CycleRecord(
          id: '550e8400-e29b-41d4-a716-446655440011',
          start: DateTime(2026, 11, 2),
          end: DateTime(2026, 11, 6),
          notes: 'Recorded note',
          createdAt: DateTime(2026, 11, 2, 8),
          updatedAt: DateTime(2026, 11, 6, 8),
        ),
        source: CompatibilitySource.userAuthored,
      );
      expect(cycleMapping.status, MappingStatus.requiresInformation);
      expect(cycleMapping.value!.startDate, LocalDate(2026, 11, 2));
      expect(cycleMapping.value!.notes, 'Recorded note');
      expect(cycleMapping.value!.consentEventId, isNull);

      final insufficient = CanonicalCompatibilityAdapters.insightAction(
        InsightActionRecord(
          id: 'legacy-action',
          occurredAt: DateTime(2026, 12, 3),
        ),
        source: CompatibilitySource.userAuthored,
      );
      expect(insufficient.status, MappingStatus.requiresInformation);
      expect(insufficient.value, isNull);
    },
  );

  test('action correction chain serializes as one validated history', () {
    final definition = testActivityDefinition(
      id: 'snapshot-source',
      name: 'Make tea',
    );
    final root = RecordedAction(
      id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440001'),
      occurredAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_123),
      originalLocalDate: LocalDate(2026, 12, 3),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: ActivitySnapshot.fromDefinition(definition),
      categoryCode: definition.categoryCode,
      origin: RecordedActionOrigin.selfInitiated,
      actionNotes: '  Explicit note  ',
    );
    final corrected = root.corrected(
      id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440002'),
      occurredAt: root.occurredAt,
      originalLocalDate: root.originalLocalDate,
      timeZoneId: root.timeZoneId,
      snapshot: root.snapshot,
      categoryCode: root.categoryCode,
      origin: root.origin,
    );
    final history = RecordedActionHistory([root, corrected]);
    final decoded = RecordedActionHistory.fromJson(history.toJson());
    expect(decoded.effectiveActions.single.id, corrected.id);
    expect(decoded.effectiveActions.single.actionNotes, isNull);
    expect(decoded.actions.first.actionNotes, 'Explicit note');
  });

  test(
    'care serializers preserve consent order and null-versus-zero inventory',
    () {
      final id = UuidV4.parse('550e8400-e29b-41d4-a716-446655440010');
      final created = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_123);
      final grant = CycleConsentEvent(
        id: id,
        action: CycleConsentAction.granted,
        occurredAt: created,
        sequence: 0,
        consentVersion: 'consent-v1',
        provenance: ConsentProvenance.explicitAgreement,
      );
      final cycleRecord = CycleRecord(
        id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440013'),
        startDate: LocalDate(2026, 12, 1),
        createdAt: created,
        modifiedAt: created,
        consentEventId: id,
      );
      final state = CycleDataState(
        records: [cycleRecord],
        consentEvents: [grant],
        settings: CycleTrackingSettings(trackingEnabled: true),
      );
      final decoded = CanonicalDeserializer.cycleDataState(
        state.toCanonicalJson(),
      );
      expect(decoded.consentHistory.isAuthorized, isTrue);
      expect(
        decoded.settings.processingAllowed(decoded.consentHistory),
        isTrue,
      );
      expect(decoded.recordsEligibleForProcessing.single.consentEventId, id);

      final preference = PartnerPreference(
        id: id,
        title: 'No peanuts',
        type: PartnerPreferenceType.boundary,
        categoryCode: ActivityCategoryCode('preference.food'),
        contextCodes: [ActivityContextCode.anyTime],
        authoredBy: PreferenceAuthor.unknown,
        provenance: PreferenceProvenance.unknownLegacy,
        createdAt: created,
        modifiedAt: created,
        expiresOn: LocalDate(2026, 12, 31),
      );
      final decodedPreference = CanonicalDeserializer.partnerPreference(
        preference.toCanonicalJson(),
      );
      expect(decodedPreference.type, PartnerPreferenceType.boundary);
      expect(decodedPreference.isEffectiveOn(LocalDate(2026, 12, 31)), isTrue);
      expect(decodedPreference.isEffectiveOn(LocalDate(2027, 1, 1)), isFalse);

      canonical_inventory.InventoryItem inventory(int? quantity) =>
          canonical_inventory.InventoryItem(
            id: id,
            name: 'Tea',
            categoryCode: ActivityCategoryCode('care.inventory.food'),
            quantity: quantity,
            minimumQuantity: 0,
            unitCode: 'packs',
            createdAt: created,
            modifiedAt: created,
          );
      expect(
        CanonicalDeserializer.inventoryItem(inventory(null).toCanonicalJson())
            .quantity,
        isNull,
      );
      expect(
        CanonicalDeserializer.inventoryItem(inventory(0).toCanonicalJson())
            .quantity,
        0,
      );
    },
  );

  test(
    'availability and calendar configuration round trips preserve identity',
    () {
      final id = UuidV4.parse('550e8400-e29b-41d4-a716-446655440020');
      final rule = AvailabilityRule(
        id: id,
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        weekdays: [DateTime.friday],
        startTime: LocalTime(22, 0),
        endTime: LocalTime(6, 0),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      );
      final decodedRule = CanonicalDeserializer.availabilityRule(
        rule.toCanonicalJson(),
      );
      expect(
        decodedRule.appliesAt(LocalDate(2026, 12, 4), LocalTime(23, 0)),
        isTrue,
      );
      expect(
        decodedRule.appliesAt(LocalDate(2026, 12, 5), LocalTime(2, 0)),
        isTrue,
      );
      final exception = AvailabilityException(
        id: id,
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        date: LocalDate(2026, 12, 5),
        startTime: LocalTime(1, 0),
        endTime: LocalTime(2, 0),
        isAvailable: false,
      );
      expect(
        CanonicalDeserializer.availabilityException(exception.toCanonicalJson())
            .isAvailable,
        isFalse,
      );
      final commitment = KnownCommitment(
        id: id,
        subject: AvailabilitySubject.partner,
        provenance: AvailabilityProvenance.partnerSharedManually,
        date: LocalDate(2026, 12, 4),
        startTime: LocalTime(22, 0),
        endTime: LocalTime(6, 0),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      );
      expect(
        CanonicalDeserializer.knownCommitment(commitment.toCanonicalJson())
            .effectiveEndDate,
        LocalDate(2026, 12, 5),
      );

      final source = CalendarSourceConfiguration(
        id: id,
        providerId: 'android.calendar',
        accountScope: 'synthetic-account',
        providerCalendarId: 'provider-calendar-1',
        displayName: 'Work',
      );
      final renamed = source.rename('Personal');
      final seenAt = UtcInstant.fromMicrosecondsSinceEpoch(1_801_234_567_890);
      final decodedSource = CanonicalDeserializer.calendarSource(
        renamed.seenAt(seenAt).toCanonicalJson(),
      );
      expect(decodedSource.id, source.id);
      expect(decodedSource.displayName, 'Personal');
      expect(decodedSource.enabled, isFalse);
      expect(decodedSource.lastSeenAt, seenAt);
    },
  );

  test(
    'planning, reminder and idea serializers preserve their relationships',
    () {
      final id = UuidV4.parse('550e8400-e29b-41d4-a716-446655440030');
      final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_123);
      final plan = MomentPlan(
        id: id,
        title: 'Anniversary preparations',
        scheduleAnchor: PlanScheduleAnchor.occasion(id),
        planType: PlanType.simple,
        status: MomentPlanStatus.approved,
        createdAt: now,
        modifiedAt: now,
        approvedAt: now,
      );
      expect(
        CanonicalDeserializer.momentPlan(plan.toCanonicalJson())
            .scheduleAnchor
            .occasionId,
        id,
      );
      final decodedPlan = CanonicalDeserializer.momentPlan(
        plan.toCanonicalJson(),
      );
      expect(decodedPlan.planType, PlanType.simple);

      final planned = MomentPlan(
        id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440038'),
        title: 'Planned moment',
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        planType: PlanType.simple,
        status: MomentPlanStatus.planned,
        createdAt: now,
        modifiedAt: now,
      );
      expect(planned.toCanonicalJson()['status'], 'planned');
      expect(
        CanonicalDeserializer.momentPlan(planned.toCanonicalJson()).status,
        MomentPlanStatus.planned,
      );

      final undated = MomentPlan(
        id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440031'),
        title: 'An undecided moment',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.other,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: now,
        modifiedAt: now,
      );
      final encodedUndated = undated.toCanonicalJson();
      expect(((encodedUndated['scheduleAnchor'] as Map)['date']), isNull);
      expect(
        CanonicalDeserializer.momentPlan(encodedUndated).planType,
        PlanType.special,
      );

      final legacyUndated = Map<String, Object?>.of(encodedUndated)
        ..['schemaVersion'] = 1
        ..remove('specialPlanCategoryCode');
      final legacyPlan = CanonicalDeserializer.momentPlan(legacyUndated);
      expect(legacyPlan.planType, PlanType.special);
      expect(legacyPlan.specialPlanCategory, isNull);
      expect(
        legacyPlan.toCanonicalJson()['schemaVersion'],
        MomentPlan.serializationVersion,
      );

      for (final category in SpecialPlanCategory.values) {
        final categorized = MomentPlan(
          id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440037'),
          title: 'Classified special plan',
          planType: PlanType.special,
          specialPlanCategory: category,
          scheduleAnchor: PlanScheduleAnchor.standalone(),
          createdAt: now,
          modifiedAt: now,
        );
        final json = categorized.toCanonicalJson();
        expect(json['schemaVersion'], MomentPlan.serializationVersion);
        expect(json['specialPlanCategoryCode'], category.code);
        expect(
          CanonicalDeserializer.momentPlan(json).specialPlanCategory,
          category,
        );
      }

      final rule = ReminderRecurrenceRule.monthly(
        anchorDate: LocalDate(2024, 1, 31),
        interval: 1,
      );
      final definition = ReminderDefinition(
        id: id,
        title: 'Monthly reminder',
        trigger: HabitReminderTrigger(
          minimumIntervalDays: 2,
          maximumIntervalDays: 5,
        ),
        recurrence: rule,
        createdAt: now,
        modifiedAt: now,
      );
      final decodedReminder = CanonicalDeserializer.reminderDefinition(
        definition.toCanonicalJson(),
      );
      expect(decodedReminder.recurrence.monthlyAnchorDay, 31);
      expect(
        decodedReminder.recurrence.monthlyDate(2024, 2),
        LocalDate(2024, 2, 29),
      );
      final eventTrigger = EventReminderTrigger(
        occasionId: id,
        stages: [ReminderTriggerStage(id: 'week', offsetMinutes: -10080)],
      );
      final decodedEventTrigger = CanonicalDeserializer.reminderTrigger(
        eventTrigger.toCanonicalJson(),
      ) as EventReminderTrigger;
      expect(decodedEventTrigger.stages.single.offsetMinutes, -10080);
      final contextTrigger = ContextReminderTrigger(
        conditions: [
          ContextCondition(
            kind: ContextConditionKind.carePreparation,
            validUntil: now,
            requiresCycleConsent: true,
          ),
        ],
      );
      final decodedContextTrigger = CanonicalDeserializer.reminderTrigger(
        contextTrigger.toCanonicalJson(),
      ) as ContextReminderTrigger;
      expect(
        decodedContextTrigger.invalidatedByCycleConsentWithdrawal(),
        isTrue,
      );

      final occurrence = ReminderOccurrence(
        id: id,
        reminderId: id,
        recurrenceDate: LocalDate(2024, 2, 29),
        stageId: 'main',
        decision: ReminderSchedulingDecision(
          selectedDate: LocalDate(2024, 2, 28),
          selectedTime: LocalTime(19, 30),
          timeZoneId: TimeZoneId.parse('Asia/Tehran'),
          decidedAt: now,
          inputFingerprint: 'synthetic-choice-v1',
          randomSelectionSeed: 42,
        ),
        deliveryState: ReminderDeliveryState.delivered,
      );
      final unknownOutcome = ReminderOutcomeRevision(
        id: id,
        occurrenceId: id,
        outcome: ReminderOutcome.unknown,
        recordedAt: now,
      );
      final history = ReminderOutcomeHistory([unknownOutcome]);
      final decodedHistory = CanonicalDeserializer.reminderOutcomeHistory(
        history.toCanonicalJson(),
      );
      expect(decodedHistory.effectiveOutcome, ReminderOutcome.unknown);
      expect(decodedHistory.effectiveOutcome!.isFailure, isFalse);
      expect(
        CanonicalDeserializer.reminderOccurrence(occurrence.toCanonicalJson())
            .logicalIdentity,
        occurrence.logicalIdentity,
      );
      expect(
        CanonicalDeserializer.reminderOccurrence(occurrence.toCanonicalJson())
            .decision!
            .randomSelectionSeed,
        42,
      );

      final graphStep = PlanStep(
        id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440031'),
        planId: id,
        title: 'Review',
        isRequired: true,
      );
      final graph = PlanDependencyGraph(id, const [], steps: [graphStep]);
      expect(
        CanonicalDeserializer.planDependencyGraph(graph.toCanonicalJson())
            .steps
            .single
            .id,
        graphStep.id,
      );
      final action = RecordedAction(
        id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440032'),
        occurredAt: now,
        originalLocalDate: LocalDate(2026, 12, 3),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        snapshot: ActivitySnapshot(
          activityName: 'Review',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [ActivityContextCode.anyTime],
          estimatedDurationMinutes: null,
          requiresPreparation: false,
        ),
        categoryCode: ActivityCategoryCode.careComfort,
        origin: RecordedActionOrigin.planned,
        planStepId: graphStep.id,
      );
      final command = CompleteAndLogCommand(
        idempotencyKey: UuidV4.parse('550e8400-e29b-41d4-a716-446655440033'),
        planId: id,
        stepId: graphStep.id,
        completedAt: now,
        action: action,
      );
      final decodedCommand = CanonicalDeserializer.completeAndLogCommand(
        command.toCanonicalJson(),
      );
      expect(decodedCommand.idempotencyKey, command.idempotencyKey);
      expect(decodedCommand.action.id, action.id);

      final reminderAction = RecordedAction(
        id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440034'),
        occurredAt: now,
        originalLocalDate: LocalDate(2026, 12, 3),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        snapshot: ActivitySnapshot(
          activityName: 'Review',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [ActivityContextCode.anyTime],
          estimatedDurationMinutes: null,
          requiresPreparation: false,
        ),
        categoryCode: ActivityCategoryCode.careComfort,
        origin: RecordedActionOrigin.reminder,
        reminderOccurrenceId: id,
      );
      final reminderCommand = CompleteReminderAndLogCommand(
        idempotencyKey: UuidV4.parse('550e8400-e29b-41d4-a716-446655440035'),
        occurrenceId: id,
        completedAt: now,
        action: reminderAction,
        outcomeRevision: ReminderOutcomeRevision(
          id: UuidV4.parse('550e8400-e29b-41d4-a716-446655440036'),
          occurrenceId: id,
          outcome: ReminderOutcome.followedThrough,
          recordedAt: now,
        ),
      );
      final decodedReminderCommand =
          CanonicalDeserializer.completeReminderAndLogCommand(
            reminderCommand.toCanonicalJson(),
          );
      expect(
        decodedReminderCommand.idempotencyKey,
        reminderCommand.idempotencyKey,
      );
      expect(
        decodedReminderCommand.outcomeRevision.id,
        reminderCommand.outcomeRevision.id,
      );
      expect(decodedReminderCommand.action.reminderOccurrenceId, id);

      final invalid = Map<String, Object?>.of(plan.toCanonicalJson())
        ..['status'] = 'future_status';
      expect(
        () => CanonicalDeserializer.momentPlan(invalid),
        throwsFormatException,
      );
      final unknownSpecialCategory = Map<String, Object?>.of(
        undated.toCanonicalJson(),
      )..['specialPlanCategoryCode'] = 'future_category';
      expect(
        () => CanonicalDeserializer.momentPlan(unknownSpecialCategory),
        throwsFormatException,
      );
      final missingSpecialCategoryField = Map<String, Object?>.of(
        undated.toCanonicalJson(),
      )..remove('specialPlanCategoryCode');
      expect(
        () => CanonicalDeserializer.momentPlan(missingSpecialCategoryField),
        throwsFormatException,
      );

      final idea = SavedIdea(
        id: id,
        title: 'Quiet evening',
        createdAt: now,
        modifiedAt: now,
      );
      expect(
        CanonicalDeserializer.savedIdea(idea.toCanonicalJson()).title,
        'Quiet evening',
      );
    },
  );
}
