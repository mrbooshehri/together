import 'availability_models.dart';
import 'calendar_source.dart';
import 'canonical_care_models.dart';
import 'inventory_item.dart';
import 'planning_models.dart';
import 'planning_budget.dart';
import 'plan_inspiration_link.dart';
import 'reminder_models.dart';
import 'recorded_actions.dart';
import 'saved_idea.dart';
import 'serialization_contract.dart';
import 'value_types.dart';

/// Entity-specific JSON contracts for canonical models that are not tied to a
/// storage engine. Transient queries and external event contents intentionally
/// have no persistent codec.
abstract final class CanonicalDeserializer {
  static PlanInspirationLink planInspirationLink(Map<String, Object?> json) {
    _version(json, 'PlanInspirationLink');
    return PlanInspirationLink(
      id: UuidV4.fromJson(json['id']),
      planId: UuidV4.fromJson(json['planId']),
      source: PlanInspirationSource.parse(_string(json, 'sourceCode')),
      sourceId: UuidV4.fromJson(json['sourceId']),
      linkedAt: UtcInstant.fromJson(json['linkedAtMicros']),
    );
  }

  static PartnerPreference partnerPreference(Map<String, Object?> json) {
    _version(json, 'PartnerPreference');
    return PartnerPreference(
      id: UuidV4.fromJson(json['id']),
      title: _string(json, 'title'),
      type: _preferenceType(json['type']),
      categoryCode: ActivityCategoryCode.fromJson(json['categoryCode']),
      contextCodes: _list(
        json,
        'contextCodes',
      ).map(ActivityContextCode.fromJson),
      authoredBy: _preferenceAuthor(json['authoredBy']),
      provenance: _preferenceProvenance(json['provenance']),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAtMicros']),
      notes: _nullableString(json, 'notes'),
      expiresOn: _nullableLocalDate(json['expiresOn']),
    );
  }

  static CycleConsentEvent cycleConsentEvent(Map<String, Object?> json) {
    _version(json, 'CycleConsentEvent');
    return CycleConsentEvent(
      id: UuidV4.fromJson(json['id']),
      action: _consentAction(json['action']),
      occurredAt: UtcInstant.fromJson(json['occurredAtMicros']),
      sequence: _integer(json, 'sequence'),
      consentVersion: _nullableString(json, 'consentVersion'),
      provenance: _nullableConsentProvenance(json['provenance']),
    );
  }

  static CycleConsentHistory cycleConsentHistory(Map<String, Object?> json) {
    _version(json, 'CycleConsentHistory');
    return CycleConsentHistory(
      _list(
        json,
        'events',
      ).map((item) => cycleConsentEvent(_map(item, 'event'))),
    );
  }

  static CycleTrackingSettings cycleTrackingSettings(
    Map<String, Object?> json,
  ) {
    _version(json, 'CycleTrackingSettings');
    return CycleTrackingSettings(
      trackingEnabled: _boolean(json, 'trackingEnabled'),
      estimatesEnabled: _boolean(json, 'estimatesEnabled'),
      preparationWindowDays: _integer(json, 'preparationWindowDays'),
      privacyConcealed: _boolean(json, 'privacyConcealed'),
    );
  }

  static CycleRecord cycleRecord(Map<String, Object?> json) {
    _version(json, 'CycleRecord');
    return CycleRecord(
      id: UuidV4.fromJson(json['id']),
      startDate: LocalDate.fromJson(json['startDate']),
      endDate: _nullableLocalDate(json['endDate']),
      consentEventId: json['consentEventId'] == null
          ? null
          : UuidV4.fromJson(json['consentEventId']),
      notes: _nullableString(json, 'notes'),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAtMicros']),
    );
  }

  static CycleRecordSet cycleRecordSet(Map<String, Object?> json) {
    _version(json, 'CycleRecordSet');
    return CycleRecordSet(
      _list(json, 'records').map((item) => cycleRecord(_map(item, 'record'))),
    );
  }

  static CycleDataState cycleDataState(Map<String, Object?> json) {
    _version(json, 'CycleDataState');
    return CycleDataState(
      records: _list(
        json,
        'records',
      ).map((item) => cycleRecord(_map(item, 'record'))),
      consentEvents: _list(
        json,
        'consentEvents',
      ).map((item) => cycleConsentEvent(_map(item, 'consent event'))),
      settings: cycleTrackingSettings(_map(json['settings'], 'settings')),
    );
  }

  static InventoryItem inventoryItem(Map<String, Object?> json) {
    _version(json, 'InventoryItem');
    return InventoryItem(
      id: UuidV4.fromJson(json['id']),
      name: _string(json, 'name'),
      categoryCode: ActivityCategoryCode.fromJson(json['categoryCode']),
      quantity: _nullableInt(json, 'quantity'),
      minimumQuantity: _integer(json, 'minimumQuantity'),
      unitCode: _string(json, 'unitCode'),
      brand: _nullableString(json, 'brand'),
      notes: _nullableString(json, 'notes'),
      expiryDate: _nullableLocalDate(json['expiryDate']),
      lastCheckedAt: _nullableInstant(json['lastCheckedAtMicros']),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAtMicros']),
    );
  }

  static CalendarSourceConfiguration calendarSource(Map<String, Object?> json) {
    _version(json, 'CalendarSourceConfiguration');
    return CalendarSourceConfiguration(
      id: UuidV4.fromJson(json['id']),
      providerId: _string(json, 'providerId'),
      accountScope: _string(json, 'accountScope'),
      providerCalendarId: _string(json, 'providerCalendarId'),
      displayName: _string(json, 'displayName'),
      enabled: _boolean(json, 'enabled'),
      state: _calendarSourceState(json['state']),
      lastSeenAt: _nullableInstant(json['lastSeenAtMicros']),
    );
  }

  static AvailabilityRule availabilityRule(Map<String, Object?> json) {
    _version(json, 'AvailabilityRule');
    return AvailabilityRule(
      id: UuidV4.fromJson(json['id']),
      subject: _availabilitySubject(json['subject']),
      provenance: _availabilityProvenance(json['provenance']),
      weekdays: _list(
        json,
        'weekdays',
      ).map((value) => _intValue(value, 'weekday')),
      startTime: LocalTime.fromJson(json['startTime']),
      endTime: LocalTime.fromJson(json['endTime']),
      timeZoneId: TimeZoneId.fromJson(json['timeZoneId']),
      isAvailable: _boolean(json, 'isAvailable'),
      effectiveFrom: _nullableLocalDate(json['effectiveFrom']),
      expiresOn: _nullableLocalDate(json['expiresOn']),
    );
  }

  static AvailabilityException availabilityException(
    Map<String, Object?> json,
  ) {
    _version(json, 'AvailabilityException');
    return AvailabilityException(
      id: UuidV4.fromJson(json['id']),
      subject: _availabilitySubject(json['subject']),
      provenance: _availabilityProvenance(json['provenance']),
      date: LocalDate.fromJson(json['date']),
      startTime: _nullableLocalTime(json['startTime']),
      endTime: _nullableLocalTime(json['endTime']),
      isAvailable: _boolean(json, 'isAvailable'),
      expiresOn: _nullableLocalDate(json['expiresOn']),
    );
  }

  static KnownCommitment knownCommitment(Map<String, Object?> json) {
    _version(json, 'KnownCommitment');
    return KnownCommitment(
      id: UuidV4.fromJson(json['id']),
      subject: _availabilitySubject(json['subject']),
      provenance: _availabilityProvenance(json['provenance']),
      date: LocalDate.fromJson(json['date']),
      startTime: LocalTime.fromJson(json['startTime']),
      endDate: _nullableLocalDate(json['endDate']),
      endTime: LocalTime.fromJson(json['endTime']),
      timeZoneId: TimeZoneId.fromJson(json['timeZoneId']),
      expiresOn: _nullableLocalDate(json['expiresOn']),
    );
  }

  static SavedIdea savedIdea(Map<String, Object?> json) {
    _version(json, 'SavedIdea');
    return SavedIdea(
      id: UuidV4.fromJson(json['id']),
      title: _string(json, 'title'),
      type: json['type'] == null
          ? SavedIdeaType.other
          : SavedIdeaType.fromCode(json['type']),
      description: _nullableString(json, 'description'),
      categoryCode: json['categoryCode'] == null
          ? null
          : ActivityCategoryCode.fromJson(json['categoryCode']),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAtMicros']),
    );
  }

  static CalendarEventOccurrenceReference calendarEventReference(
    Map<String, Object?> json,
  ) {
    _version(json, 'CalendarEventOccurrenceReference');
    return CalendarEventOccurrenceReference(
      sourceId: UuidV4.fromJson(json['sourceId']),
      providerId: _string(json, 'providerId'),
      accountScope: _string(json, 'accountScope'),
      calendarId: _string(json, 'calendarId'),
      eventId: _string(json, 'eventId'),
      occurrenceKey: _string(json, 'occurrenceKey'),
    );
  }

  static Occasion occasion(Map<String, Object?> json) {
    _version(json, 'Occasion');
    return Occasion(
      id: UuidV4.fromJson(json['id']),
      title: _string(json, 'title'),
      date: LocalDate.fromJson(json['date']),
      time: _nullableLocalTime(json['time']),
      timeZoneId: json['timeZoneId'] == null
          ? null
          : TimeZoneId.fromJson(json['timeZoneId']),
      externalReference: json['externalReference'] == null
          ? null
          : calendarEventReference(
              _map(json['externalReference'], 'externalReference'),
            ),
      origin: _occasionOrigin(json['origin']),
    );
  }

  static PlanScheduleAnchor planAnchor(Map<String, Object?> json) {
    _version(json, 'PlanScheduleAnchor');
    return switch (json['kind']) {
      'standalone' => PlanScheduleAnchor.standalone(
        date: json['date'] == null ? null : LocalDate.fromJson(json['date']),
        time: _nullableLocalTime(json['time']),
        timeZoneId: json['timeZoneId'] == null
            ? null
            : TimeZoneId.fromJson(json['timeZoneId']),
      ),
      'occasion' => PlanScheduleAnchor.occasion(
        UuidV4.fromJson(json['occasionId']),
      ),
      final value => throw FormatException('Unknown plan anchor kind: $value.'),
    };
  }

  static MomentPlan momentPlan(Map<String, Object?> json) {
    final actualType = json['entityType'];
    if (actualType != 'MomentPlan') {
      throw const FormatException('Expected MomentPlan entityType.');
    }
    final version = json['schemaVersion'];
    if (version is! int) {
      throw const FormatException(
        'MomentPlan schemaVersion must be an integer.',
      );
    }
    if (version != 1 && version != MomentPlan.serializationVersion) {
      throw UnsupportedEntityVersion(
        entity: 'MomentPlan',
        version: version,
        rawPayload: json,
      );
    }
    if (version == MomentPlan.serializationVersion &&
        !json.containsKey('specialPlanCategoryCode')) {
      throw const FormatException(
        'MomentPlan specialPlanCategoryCode must be present.',
      );
    }
    final planType = PlanType.tryParse(_nullableString(json, 'planTypeCode'));
    final specialPlanCategory = SpecialPlanCategory.tryParse(
      _nullableString(json, 'specialPlanCategoryCode'),
    );
    return MomentPlan(
      id: UuidV4.fromJson(json['id']),
      title: _string(json, 'title'),
      description: _nullableString(json, 'description'),
      scheduleAnchor: planAnchor(
        _map(json['scheduleAnchor'], 'scheduleAnchor'),
      ),
      planType: planType,
      specialPlanCategory: specialPlanCategory,
      allowLegacyUnclassifiedSpecialPlan:
          planType == PlanType.special && specialPlanCategory == null,
      status: _planStatus(json['status']),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAtMicros']),
      approvedAt: _nullableInstant(json['approvedAtMicros']),
      completedAt: _nullableInstant(json['completedAtMicros']),
    );
  }

  static PlanMilestone planMilestone(Map<String, Object?> json) {
    final version = json['schemaVersion'];
    if (json['entityType'] != 'PlanMilestone' || version is! int) {
      throw const FormatException('Invalid PlanMilestone envelope.');
    }
    if (version != PlanMilestone.serializationVersion) {
      throw UnsupportedEntityVersion(
        entity: 'PlanMilestone',
        version: version,
        rawPayload: json,
      );
    }
    return PlanMilestone(
      id: UuidV4.fromJson(json['id']),
      planId: UuidV4.fromJson(json['planId']),
      name: _string(json, 'name'),
      targetDate: _nullableLocalDate(json['targetDate']),
      notes: _nullableString(json, 'notes'),
      status: PlanMilestoneStatus.parse(_string(json, 'status')),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      updatedAt: UtcInstant.fromJson(json['updatedAtMicros']),
    );
  }

  static PlanBudget planBudget(Map<String, Object?> json) {
    _version(json, 'PlanBudget');
    return PlanBudget(
      planId: UuidV4.fromJson(json['planId']),
      currencyCode: _string(json, 'currencyCode'),
      spendingLimitMinorUnits: _nullableInt(json, 'spendingLimitMinorUnits'),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      updatedAt: UtcInstant.fromJson(json['updatedAtMicros']),
    );
  }

  static PlanExpense planExpense(Map<String, Object?> json) {
    _version(json, 'PlanExpense');
    return PlanExpense(
      id: UuidV4.fromJson(json['id']),
      planId: UuidV4.fromJson(json['planId']),
      name: _string(json, 'name'),
      category: PlanExpenseCategory.parse(_string(json, 'categoryCode')),
      estimatedAmountMinorUnits: _nullableInt(
        json,
        'estimatedAmountMinorUnits',
      ),
      actualAmountMinorUnits: _nullableInt(json, 'actualAmountMinorUnits'),
      actualSpendingDate: _nullableLocalDate(json['actualSpendingDate']),
      notes: _nullableString(json, 'notes'),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      updatedAt: UtcInstant.fromJson(json['updatedAtMicros']),
    );
  }

  static PlanMilestoneEvent planMilestoneEvent(Map<String, Object?> json) {
    _version(json, 'PlanMilestoneEvent');
    return PlanMilestoneEvent(
      id: UuidV4.fromJson(json['id']),
      milestoneId: UuidV4.fromJson(json['milestoneId']),
      sequence: _integer(json, 'sequence'),
      type: PlanMilestoneEventType.parse(_string(json, 'type')),
      occurredAt: UtcInstant.fromJson(json['occurredAtMicros']),
    );
  }

  static PlanMilestoneTaskAssociation planMilestoneTaskAssociation(
    Map<String, Object?> json,
  ) {
    final version = json['schemaVersion'];
    if (json['entityType'] != 'PlanMilestoneTaskAssociation' ||
        version is! int) {
      throw const FormatException(
        'Invalid PlanMilestoneTaskAssociation envelope.',
      );
    }
    if (version != PlanMilestoneTaskAssociation.serializationVersion) {
      throw UnsupportedEntityVersion(
        entity: 'PlanMilestoneTaskAssociation',
        version: version,
        rawPayload: json,
      );
    }
    return PlanMilestoneTaskAssociation(
      planId: UuidV4.fromJson(json['planId']),
      milestoneId: UuidV4.fromJson(json['milestoneId']),
      stepId: UuidV4.fromJson(json['stepId']),
    );
  }

  static PlanStepScheduleRevision planStepScheduleRevision(
    Map<String, Object?> json,
  ) {
    _version(json, 'PlanStepScheduleRevision');
    return PlanStepScheduleRevision(
      id: UuidV4.fromJson(json['id']),
      planId: UuidV4.fromJson(json['planId']),
      stepId: UuidV4.fromJson(json['stepId']),
      sequence: _integer(json, 'sequence'),
      date: LocalDate.fromJson(json['date']),
      time: _nullableLocalTime(json['time']),
      timeZoneId: json['timeZoneId'] == null
          ? null
          : TimeZoneId.fromJson(json['timeZoneId']),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      reason: _string(json, 'reason'),
    );
  }

  static PlanStep planStep(Map<String, Object?> json) {
    if (json['entityType'] != 'PlanStep') {
      throw const FormatException('Expected PlanStep entityType.');
    }
    final version = json['schemaVersion'];
    if (version is! int) {
      throw const FormatException('PlanStep schemaVersion must be an integer.');
    }
    if (version != 1 &&
        version != 2 &&
        version != PlanStep.serializationVersion) {
      throw UnsupportedEntityVersion(
        entity: 'PlanStep',
        version: version,
        rawPayload: json,
      );
    }
    if (version >= 2 &&
        !const {
          'notes',
          'createdAtMicros',
          'updatedAtMicros',
          'hasCompletionHistory',
        }.every(json.containsKey)) {
      throw const FormatException('PlanStep v2 metadata fields are required.');
    }
    if (version == 3 &&
        !const {'priority', 'deadline'}.every(json.containsKey)) {
      throw const FormatException(
        'PlanStep v3 organization fields are required.',
      );
    }
    return PlanStep(
      id: UuidV4.fromJson(json['id']),
      planId: UuidV4.fromJson(json['planId']),
      title: _string(json, 'title'),
      isRequired: _boolean(json, 'isRequired'),
      sequence: _integer(json, 'sequence'),
      status: _planStepStatus(json['status']),
      requiredSkipApproved: _boolean(json, 'requiredSkipApproved'),
      relativeOffsetMinutes: _nullableInt(json, 'relativeOffsetMinutes'),
      notes: version == 1 ? null : _nullableString(json, 'notes'),
      priority: version < 3
          ? PlanStepPriority.normal
          : PlanStepPriorityCode.fromCode(json['priority']),
      deadline: version < 3 || json['deadline'] == null
          ? null
          : LocalDate.fromJson(json['deadline']),
      createdAt: version == 1
          ? null
          : _nullableInstant(json['createdAtMicros']),
      updatedAt: version == 1
          ? null
          : _nullableInstant(json['updatedAtMicros']),
      hasCompletionHistory: version == 1
          ? _planStepStatus(json['status']) == PlanStepStatus.completed
          : _boolean(json, 'hasCompletionHistory'),
      scheduleRevisions: _list(json, 'scheduleRevisions').map(
        (item) => planStepScheduleRevision(_map(item, 'schedule revision')),
      ),
      recordedActionId: json['recordedActionId'] == null
          ? null
          : UuidV4.fromJson(json['recordedActionId']),
    );
  }

  static PlanStepDependency planStepDependency(Map<String, Object?> json) {
    _version(json, 'PlanStepDependency');
    return PlanStepDependency(
      planId: UuidV4.fromJson(json['planId']),
      prerequisiteStepId: UuidV4.fromJson(json['prerequisiteStepId']),
      dependentStepId: UuidV4.fromJson(json['dependentStepId']),
    );
  }

  static PlanDependencyGraph planDependencyGraph(Map<String, Object?> json) {
    _version(json, 'PlanDependencyGraph');
    return PlanDependencyGraph(
      UuidV4.fromJson(json['planId']),
      _list(
        json,
        'dependencies',
      ).map((item) => planStepDependency(_map(item, 'dependency'))),
      steps: _list(json, 'steps').map((item) => planStep(_map(item, 'step'))),
    );
  }

  static CompleteAndLogCommand completeAndLogCommand(
    Map<String, Object?> json,
  ) {
    _version(json, 'CompleteAndLogCommand');
    return CompleteAndLogCommand(
      idempotencyKey: UuidV4.fromJson(json['idempotencyKey']),
      planId: UuidV4.fromJson(json['planId']),
      stepId: UuidV4.fromJson(json['stepId']),
      completedAt: UtcInstant.fromJson(json['completedAtMicros']),
      action: RecordedAction.fromJson(_map(json['action'], 'action')),
    );
  }

  static ReminderRecurrenceRule reminderRecurrence(Map<String, Object?> json) {
    _version(json, 'ReminderRecurrenceRule');
    final anchor = LocalDate.fromJson(json['anchorDate']);
    final interval = _integer(json, 'interval');
    final rule = switch (json['frequency']) {
      'once' => ReminderRecurrenceRule.once(date: anchor),
      'daily' => ReminderRecurrenceRule.daily(
        anchorDate: anchor,
        interval: interval,
      ),
      'weekly' => ReminderRecurrenceRule.weekly(
        anchorDate: anchor,
        interval: interval,
        weekdays: _list(
          json,
          'weekdays',
        ).map((item) => _intValue(item, 'weekday')).toSet(),
      ),
      'monthly' => ReminderRecurrenceRule.monthly(
        anchorDate: anchor,
        interval: interval,
      ),
      final value => throw FormatException(
        'Unknown reminder recurrence code: $value.',
      ),
    };
    if (_integer(json, 'monthlyAnchorDay') != rule.monthlyAnchorDay) {
      throw const FormatException(
        'Monthly anchor day conflicts with anchorDate.',
      );
    }
    return rule;
  }

  static ReminderTriggerStage reminderTriggerStage(Map<String, Object?> json) {
    _version(json, 'ReminderTriggerStage');
    return ReminderTriggerStage(
      id: _string(json, 'id'),
      offsetMinutes: _integer(json, 'offsetMinutes'),
      isRequired: _boolean(json, 'isRequired'),
    );
  }

  static ContextCondition contextCondition(Map<String, Object?> json) {
    _version(json, 'ContextCondition');
    return ContextCondition(
      kind: _contextConditionKind(json['kind']),
      validUntil: _nullableInstant(json['validUntilMicros']),
      requiresCycleConsent: _boolean(json, 'requiresCycleConsent'),
    );
  }

  static ReminderTrigger reminderTrigger(Map<String, Object?> json) {
    final strategy = json['strategy'];
    _version(json, 'ReminderTrigger');
    return switch (strategy) {
      'event' => EventReminderTrigger(
        occasionId: UuidV4.fromJson(json['occasionId']),
        stages: _list(
          json,
          'stages',
        ).map((item) => reminderTriggerStage(_map(item, 'stage'))),
      ),
      'habit' => HabitReminderTrigger(
        minimumIntervalDays: _integer(json, 'minimumIntervalDays'),
        maximumIntervalDays: _integer(json, 'maximumIntervalDays'),
        resetAfterRecordedAction: _boolean(json, 'resetAfterRecordedAction'),
      ),
      'spontaneous' => SpontaneousReminderTrigger(
        minimumIntervalDays: _integer(json, 'minimumIntervalDays'),
        maximumIntervalDays: _integer(json, 'maximumIntervalDays'),
        cooldownDays: _integer(json, 'cooldownDays'),
        eligibleContexts: _list(
          json,
          'eligibleContexts',
        ).map(ActivityContextCode.fromJson),
      ),
      'context' => ContextReminderTrigger(
        conditions: _list(
          json,
          'conditions',
        ).map((item) => contextCondition(_map(item, 'condition'))),
      ),
      final value => throw FormatException(
        'Unknown reminder trigger strategy code: $value.',
      ),
    };
  }

  static ReminderDefinition reminderDefinition(Map<String, Object?> json) {
    _version(json, 'ReminderDefinition');
    return ReminderDefinition(
      id: UuidV4.fromJson(json['id']),
      title: _string(json, 'title'),
      trigger: reminderTrigger(_map(json['trigger'], 'trigger')),
      recurrence: reminderRecurrence(_map(json['recurrence'], 'recurrence')),
      enabled: _boolean(json, 'enabled'),
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAtMicros']),
    );
  }

  static ReminderSchedulingDecision reminderSchedulingDecision(
    Map<String, Object?> json,
  ) {
    _version(json, 'ReminderSchedulingDecision');
    return ReminderSchedulingDecision(
      selectedDate: LocalDate.fromJson(json['selectedDate']),
      selectedTime: LocalTime.fromJson(json['selectedTime']),
      timeZoneId: TimeZoneId.fromJson(json['timeZoneId']),
      decidedAt: UtcInstant.fromJson(json['decidedAtMicros']),
      inputFingerprint: _string(json, 'inputFingerprint'),
      randomSelectionSeed: _nullableInt(json, 'randomSelectionSeed'),
    );
  }

  static ReminderOccurrence reminderOccurrence(Map<String, Object?> json) {
    _version(json, 'ReminderOccurrence');
    return ReminderOccurrence(
      id: UuidV4.fromJson(json['id']),
      reminderId: UuidV4.fromJson(json['reminderId']),
      recurrenceDate: LocalDate.fromJson(json['recurrenceDate']),
      stageId: _string(json, 'stageId'),
      decision: json['decision'] == null
          ? null
          : reminderSchedulingDecision(_map(json['decision'], 'decision')),
      notificationId: _nullableInt(json, 'notificationId'),
      deliveryState: _deliveryState(json['deliveryState']),
    );
  }

  static ReminderOccurrenceSet reminderOccurrenceSet(
    Map<String, Object?> json,
  ) {
    _version(json, 'ReminderOccurrenceSet');
    return ReminderOccurrenceSet(
      _list(
        json,
        'occurrences',
      ).map((item) => reminderOccurrence(_map(item, 'occurrence'))),
    );
  }

  static ReminderOutcomeRevision reminderOutcomeRevision(
    Map<String, Object?> json,
  ) {
    _version(json, 'ReminderOutcomeRevision');
    return ReminderOutcomeRevision(
      id: UuidV4.fromJson(json['id']),
      occurrenceId: UuidV4.fromJson(json['occurrenceId']),
      outcome: _reminderOutcome(json['outcome']),
      recordedAt: UtcInstant.fromJson(json['recordedAtMicros']),
      correctsRevisionId: json['correctsRevisionId'] == null
          ? null
          : UuidV4.fromJson(json['correctsRevisionId']),
    );
  }

  static CompleteReminderAndLogCommand completeReminderAndLogCommand(
    Map<String, Object?> json,
  ) {
    _version(json, 'CompleteReminderAndLogCommand');
    return CompleteReminderAndLogCommand(
      idempotencyKey: UuidV4.fromJson(json['idempotencyKey']),
      occurrenceId: UuidV4.fromJson(json['occurrenceId']),
      completedAt: UtcInstant.fromJson(json['completedAtMicros']),
      action: RecordedAction.fromJson(_map(json['action'], 'action')),
      outcomeRevision: reminderOutcomeRevision(
        _map(json['outcomeRevision'], 'outcomeRevision'),
      ),
    );
  }

  static ReminderOutcomeHistory reminderOutcomeHistory(
    Map<String, Object?> json,
  ) {
    _version(json, 'ReminderOutcomeHistory');
    return ReminderOutcomeHistory(
      _list(
        json,
        'revisions',
      ).map((item) => reminderOutcomeRevision(_map(item, 'outcome revision'))),
    );
  }
}

extension PartnerPreferenceJson on PartnerPreference {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PartnerPreference'),
    'id': id.toJson(),
    'title': title,
    'type': type.code,
    'categoryCode': categoryCode.toJson(),
    'contextCodes': contextCodes.map((item) => item.toJson()).toList()..sort(),
    'notes': notes,
    'expiresOn': expiresOn?.toJson(),
    'authoredBy': _authorCode(authoredBy),
    'provenance': _preferenceProvenanceCode(provenance),
    'createdAtMicros': createdAt.toJson(),
    'modifiedAtMicros': modifiedAt.toJson(),
  };
}

extension CycleConsentEventJson on CycleConsentEvent {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CycleConsentEvent'),
    'id': id.toJson(),
    'action': _consentActionCode(action),
    'occurredAtMicros': occurredAt.toJson(),
    'sequence': sequence,
    'consentVersion': consentVersion,
    'provenance': provenance == null
        ? null
        : _consentProvenanceCode(provenance!),
  };
}

extension CycleConsentHistoryJson on CycleConsentHistory {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CycleConsentHistory'),
    'events': ordered.map((item) => item.toCanonicalJson()).toList(),
  };
}

extension CycleTrackingSettingsJson on CycleTrackingSettings {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CycleTrackingSettings'),
    'trackingEnabled': trackingEnabled,
    'estimatesEnabled': estimatesEnabled,
    'preparationWindowDays': preparationWindowDays,
    'privacyConcealed': privacyConcealed,
  };
}

extension CycleRecordJson on CycleRecord {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CycleRecord'),
    'id': id.toJson(),
    'startDate': startDate.toJson(),
    'endDate': endDate?.toJson(),
    'consentEventId': consentEventId?.toJson(),
    'notes': notes,
    'createdAtMicros': createdAt.toJson(),
    'modifiedAtMicros': modifiedAt.toJson(),
  };
}

extension CycleRecordSetJson on CycleRecordSet {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CycleRecordSet'),
    'records': records.map((item) => item.toCanonicalJson()).toList(),
  };
}

extension CycleDataStateJson on CycleDataState {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CycleDataState'),
    'records': records.map((item) => item.toCanonicalJson()).toList(),
    'consentEvents': consentHistory.ordered
        .map((item) => item.toCanonicalJson())
        .toList(),
    'settings': settings.toCanonicalJson(),
  };
}

extension InventoryItemJson on InventoryItem {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('InventoryItem'),
    'id': id.toJson(),
    'name': name,
    'categoryCode': categoryCode.toJson(),
    'quantity': quantity,
    'minimumQuantity': minimumQuantity,
    'unitCode': unitCode,
    'brand': brand,
    'notes': notes,
    'expiryDate': expiryDate?.toJson(),
    'lastCheckedAtMicros': lastCheckedAt?.toJson(),
    'createdAtMicros': createdAt.toJson(),
    'modifiedAtMicros': modifiedAt.toJson(),
  };
}

extension CalendarSourceConfigurationJson on CalendarSourceConfiguration {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CalendarSourceConfiguration'),
    'id': id.toJson(),
    'providerId': providerId,
    'accountScope': accountScope,
    'providerCalendarId': providerCalendarId,
    'displayName': displayName,
    'enabled': enabled,
    'state': _calendarSourceStateCode(state),
    'lastSeenAtMicros': lastSeenAt?.toJson(),
  };
}

extension AvailabilityRuleJson on AvailabilityRule {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('AvailabilityRule'),
    'id': id.toJson(),
    'subject': _subjectCode(subject),
    'provenance': _availabilityProvenanceCode(provenance),
    'weekdays': weekdays.toList()..sort(),
    'startTime': startTime.toJson(),
    'endTime': endTime.toJson(),
    'timeZoneId': timeZoneId.toJson(),
    'isAvailable': isAvailable,
    'effectiveFrom': effectiveFrom?.toJson(),
    'expiresOn': expiresOn?.toJson(),
  };
}

extension AvailabilityExceptionJson on AvailabilityException {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('AvailabilityException'),
    'id': id.toJson(),
    'subject': _subjectCode(subject),
    'provenance': _availabilityProvenanceCode(provenance),
    'date': date.toJson(),
    'startTime': startTime?.toJson(),
    'endTime': endTime?.toJson(),
    'isAvailable': isAvailable,
    'expiresOn': expiresOn?.toJson(),
  };
}

extension KnownCommitmentJson on KnownCommitment {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('KnownCommitment'),
    'id': id.toJson(),
    'subject': _subjectCode(subject),
    'provenance': _availabilityProvenanceCode(provenance),
    'date': date.toJson(),
    'startTime': startTime.toJson(),
    'endDate': endDate?.toJson(),
    'endTime': endTime.toJson(),
    'timeZoneId': timeZoneId.toJson(),
    'expiresOn': expiresOn?.toJson(),
  };
}

extension SavedIdeaJson on SavedIdea {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('SavedIdea'),
    'id': id.toJson(),
    'title': title,
    'type': type.code,
    'description': description,
    'categoryCode': categoryCode?.toJson(),
    'createdAtMicros': createdAt.toJson(),
    'modifiedAtMicros': modifiedAt.toJson(),
  };
}

extension CalendarEventOccurrenceReferenceJson
    on CalendarEventOccurrenceReference {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CalendarEventOccurrenceReference'),
    'sourceId': sourceId.toJson(),
    'providerId': providerId,
    'accountScope': accountScope,
    'calendarId': calendarId,
    'eventId': eventId,
    'occurrenceKey': occurrenceKey,
  };
}

extension OccasionJson on Occasion {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('Occasion'),
    'id': id.toJson(),
    'title': title,
    'date': date.toJson(),
    'time': time?.toJson(),
    'timeZoneId': timeZoneId?.toJson(),
    'externalReference': externalReference?.toCanonicalJson(),
    'origin': _occasionOriginCode(origin),
  };
}

extension PlanScheduleAnchorJson on PlanScheduleAnchor {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanScheduleAnchor'),
    'kind': _planAnchorCode(kind),
    'date': date?.toJson(),
    'time': time?.toJson(),
    'timeZoneId': timeZoneId?.toJson(),
    'occasionId': occasionId?.toJson(),
  };
}

extension MomentPlanJson on MomentPlan {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('MomentPlan'),
    'schemaVersion': MomentPlan.serializationVersion,
    'id': id.toJson(),
    'title': title,
    'description': description,
    'scheduleAnchor': scheduleAnchor.toCanonicalJson(),
    'planTypeCode': planType?.code,
    'specialPlanCategoryCode': specialPlanCategory?.code,
    'status': _planStatusCode(status),
    'createdAtMicros': createdAt.toJson(),
    'modifiedAtMicros': modifiedAt.toJson(),
    'approvedAtMicros': approvedAt?.toJson(),
    'completedAtMicros': completedAt?.toJson(),
  };
}

extension PlanMilestoneJson on PlanMilestone {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanMilestone', version: PlanMilestone.serializationVersion),
    'id': id.toJson(),
    'planId': planId.toJson(),
    'name': name,
    'targetDate': targetDate?.toJson(),
    'notes': notes,
    'status': status.code,
    'createdAtMicros': createdAt.toJson(),
    'updatedAtMicros': updatedAt.toJson(),
  };
}

extension PlanBudgetJson on PlanBudget {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanBudget', version: PlanBudget.serializationVersion),
    'planId': planId.toJson(),
    'currencyCode': currencyCode,
    'spendingLimitMinorUnits': spendingLimitMinorUnits,
    'createdAtMicros': createdAt.toJson(),
    'updatedAtMicros': updatedAt.toJson(),
  };
}

extension PlanExpenseJson on PlanExpense {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanExpense', version: PlanExpense.serializationVersion),
    'id': id.toJson(),
    'planId': planId.toJson(),
    'name': name,
    'categoryCode': category.code,
    'estimatedAmountMinorUnits': estimatedAmountMinorUnits,
    'actualAmountMinorUnits': actualAmountMinorUnits,
    'actualSpendingDate': actualSpendingDate?.toJson(),
    'notes': notes,
    'createdAtMicros': createdAt.toJson(),
    'updatedAtMicros': updatedAt.toJson(),
  };
}

extension PlanInspirationLinkJson on PlanInspirationLink {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope(
      'PlanInspirationLink',
      version: PlanInspirationLink.serializationVersion,
    ),
    'id': id.toJson(),
    'planId': planId.toJson(),
    'sourceCode': source.code,
    'sourceId': sourceId.toJson(),
    'linkedAtMicros': linkedAt.toJson(),
  };
}

extension PlanMilestoneEventJson on PlanMilestoneEvent {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanMilestoneEvent'),
    'id': id.toJson(),
    'milestoneId': milestoneId.toJson(),
    'sequence': sequence,
    'type': type.code,
    'occurredAtMicros': occurredAt.toJson(),
  };
}

extension PlanMilestoneTaskAssociationJson on PlanMilestoneTaskAssociation {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope(
      'PlanMilestoneTaskAssociation',
      version: PlanMilestoneTaskAssociation.serializationVersion,
    ),
    'planId': planId.toJson(),
    'milestoneId': milestoneId.toJson(),
    'stepId': stepId.toJson(),
  };
}

extension PlanStepScheduleRevisionJson on PlanStepScheduleRevision {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanStepScheduleRevision'),
    'id': id.toJson(),
    'planId': planId.toJson(),
    'stepId': stepId.toJson(),
    'sequence': sequence,
    'date': date.toJson(),
    'time': time?.toJson(),
    'timeZoneId': timeZoneId?.toJson(),
    'createdAtMicros': createdAt.toJson(),
    'reason': reason,
  };
}

extension PlanStepJson on PlanStep {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanStep', version: PlanStep.serializationVersion),
    'id': id.toJson(),
    'planId': planId.toJson(),
    'title': title,
    'isRequired': isRequired,
    'sequence': sequence,
    'status': _planStepStatusCode(status),
    'relativeOffsetMinutes': relativeOffsetMinutes,
    'notes': notes,
    'priority': priority.code,
    'deadline': deadline?.toJson(),
    'createdAtMicros': createdAt?.toJson(),
    'updatedAtMicros': updatedAt?.toJson(),
    'hasCompletionHistory': hasCompletionHistory,
    'requiredSkipApproved': requiredSkipApproved,
    'scheduleRevisions': scheduleRevisions
        .map((item) => item.toCanonicalJson())
        .toList(),
    'recordedActionId': recordedActionId?.toJson(),
  };
}

extension PlanStepDependencyJson on PlanStepDependency {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanStepDependency'),
    'planId': planId.toJson(),
    'prerequisiteStepId': prerequisiteStepId.toJson(),
    'dependentStepId': dependentStepId.toJson(),
  };
}

extension PlanDependencyGraphJson on PlanDependencyGraph {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('PlanDependencyGraph'),
    'planId': planId.toJson(),
    'dependencies': dependencies.map((item) => item.toCanonicalJson()).toList(),
    'steps': steps.map((item) => item.toCanonicalJson()).toList(),
  };
}

extension CompleteAndLogCommandJson on CompleteAndLogCommand {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CompleteAndLogCommand'),
    'idempotencyKey': idempotencyKey.toJson(),
    'planId': planId.toJson(),
    'stepId': stepId.toJson(),
    'completedAtMicros': completedAt.toJson(),
    'action': action.toJson(),
  };
}

extension ReminderRecurrenceJson on ReminderRecurrenceRule {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderRecurrenceRule'),
    'frequency': _recurrenceCode(frequency),
    'interval': interval,
    'anchorDate': anchorDate.toJson(),
    'weekdays': weekdays.toList()..sort(),
    'monthlyAnchorDay': monthlyAnchorDay,
  };
}

extension ReminderTriggerStageJson on ReminderTriggerStage {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderTriggerStage'),
    'id': id,
    'offsetMinutes': offsetMinutes,
    'isRequired': isRequired,
  };
}

extension ContextConditionJson on ContextCondition {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ContextCondition'),
    'kind': kind.code,
    'validUntilMicros': validUntil?.toJson(),
    'requiresCycleConsent': requiresCycleConsent,
  };
}

extension ReminderTriggerJson on ReminderTrigger {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderTrigger'),
    'strategy': strategyCode,
    if (this is EventReminderTrigger) ...{
      'occasionId': (this as EventReminderTrigger).occasionId.toJson(),
      'stages': (this as EventReminderTrigger).stages
          .map((item) => item.toCanonicalJson())
          .toList(),
    },
    if (this is HabitReminderTrigger) ...{
      'minimumIntervalDays': (this as HabitReminderTrigger).minimumIntervalDays,
      'maximumIntervalDays': (this as HabitReminderTrigger).maximumIntervalDays,
      'resetAfterRecordedAction':
          (this as HabitReminderTrigger).resetAfterRecordedAction,
    },
    if (this is SpontaneousReminderTrigger) ...{
      'minimumIntervalDays':
          (this as SpontaneousReminderTrigger).minimumIntervalDays,
      'maximumIntervalDays':
          (this as SpontaneousReminderTrigger).maximumIntervalDays,
      'cooldownDays': (this as SpontaneousReminderTrigger).cooldownDays,
      'eligibleContexts':
          (this as SpontaneousReminderTrigger).eligibleContexts
              .map((item) => item.toJson())
              .toList()
            ..sort(),
    },
    if (this is ContextReminderTrigger)
      'conditions': (this as ContextReminderTrigger).conditions
          .map((item) => item.toCanonicalJson())
          .toList(),
  };
}

extension ReminderDefinitionJson on ReminderDefinition {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderDefinition'),
    'id': id.toJson(),
    'title': title,
    'trigger': trigger.toCanonicalJson(),
    'recurrence': recurrence.toCanonicalJson(),
    'enabled': enabled,
    'createdAtMicros': createdAt.toJson(),
    'modifiedAtMicros': modifiedAt.toJson(),
  };
}

extension ReminderSchedulingDecisionJson on ReminderSchedulingDecision {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderSchedulingDecision'),
    'selectedDate': selectedDate.toJson(),
    'selectedTime': selectedTime.toJson(),
    'timeZoneId': timeZoneId.toJson(),
    'decidedAtMicros': decidedAt.toJson(),
    'inputFingerprint': inputFingerprint,
    'randomSelectionSeed': randomSelectionSeed,
  };
}

extension ReminderOccurrenceJson on ReminderOccurrence {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderOccurrence'),
    'id': id.toJson(),
    'reminderId': reminderId.toJson(),
    'recurrenceDate': recurrenceDate.toJson(),
    'stageId': stageId,
    'decision': decision?.toCanonicalJson(),
    'notificationId': notificationId,
    'deliveryState': _deliveryStateCode(deliveryState),
  };
}

extension ReminderOccurrenceSetJson on ReminderOccurrenceSet {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderOccurrenceSet'),
    'occurrences': occurrences.map((item) => item.toCanonicalJson()).toList(),
  };
}

extension ReminderOutcomeRevisionJson on ReminderOutcomeRevision {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderOutcomeRevision'),
    'id': id.toJson(),
    'occurrenceId': occurrenceId.toJson(),
    'outcome': _reminderOutcomeCode(outcome),
    'recordedAtMicros': recordedAt.toJson(),
    'correctsRevisionId': correctsRevisionId?.toJson(),
  };
}

extension CompleteReminderAndLogCommandJson on CompleteReminderAndLogCommand {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('CompleteReminderAndLogCommand'),
    'idempotencyKey': idempotencyKey.toJson(),
    'occurrenceId': occurrenceId.toJson(),
    'completedAtMicros': completedAt.toJson(),
    'action': action.toJson(),
    'outcomeRevision': outcomeRevision.toCanonicalJson(),
  };
}

extension ReminderOutcomeHistoryJson on ReminderOutcomeHistory {
  Map<String, Object?> toCanonicalJson() => {
    ..._envelope('ReminderOutcomeHistory'),
    'revisions': revisions.map((item) => item.toCanonicalJson()).toList(),
  };
}

Map<String, Object?> _envelope(
  String type, {
  int version = SerializationContract.currentVersion,
}) => {'entityType': type, 'schemaVersion': version};

void _version(Map<String, Object?> json, String type) {
  final actualType = json['entityType'];
  if (actualType != type) throw FormatException('Expected $type entityType.');
  SerializationContract.requireVersion(
    json,
    entity: type,
    supportedVersion: SerializationContract.currentVersion,
  );
}

Map<String, Object?> _map(Object? value, String field) {
  if (value is! Map) throw FormatException('$field must be an object.');
  return value.map((key, item) {
    if (key is! String) throw FormatException('$field keys must be strings.');
    return MapEntry(key, item);
  });
}

List<Object?> _list(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is! List) throw FormatException('$field must be a list.');
  return value.cast<Object?>();
}

String _string(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is! String) throw FormatException('$field must be a string.');
  return value;
}

String? _nullableString(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value != null && value is! String) {
    throw FormatException('$field must be a string or null.');
  }
  return value as String?;
}

int _integer(Map<String, Object?> json, String field) =>
    _intValue(json[field], field);
int _intValue(Object? value, String field) {
  if (value is! int) throw FormatException('$field must be an integer.');
  return value;
}

int? _nullableInt(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value != null && value is! int) {
    throw FormatException('$field must be an integer or null.');
  }
  return value as int?;
}

bool _boolean(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is! bool) throw FormatException('$field must be a boolean.');
  return value;
}

LocalDate? _nullableLocalDate(Object? value) =>
    value == null ? null : LocalDate.fromJson(value);
LocalTime? _nullableLocalTime(Object? value) =>
    value == null ? null : LocalTime.fromJson(value);
UtcInstant? _nullableInstant(Object? value) =>
    value == null ? null : UtcInstant.fromJson(value);

PartnerPreferenceType _preferenceType(Object? value) =>
    PartnerPreferenceType.values.firstWhere(
      (item) => item.code == value,
      orElse: () =>
          throw FormatException('Unknown preference type code: $value.'),
    );
PreferenceAuthor _preferenceAuthor(Object? value) => switch (value) {
  'user' => PreferenceAuthor.user,
  'partner' => PreferenceAuthor.partner,
  'unknown' => PreferenceAuthor.unknown,
  _ => throw FormatException('Unknown preference author code: $value.'),
};
String _authorCode(PreferenceAuthor value) => switch (value) {
  PreferenceAuthor.user => 'user',
  PreferenceAuthor.partner => 'partner',
  PreferenceAuthor.unknown => 'unknown',
};
PreferenceProvenance _preferenceProvenance(Object? value) => switch (value) {
  'explicit' => PreferenceProvenance.explicit,
  'imported_with_consent' => PreferenceProvenance.importedWithConsent,
  'unknown_legacy' => PreferenceProvenance.unknownLegacy,
  _ => throw FormatException('Unknown preference provenance code: $value.'),
};
String _preferenceProvenanceCode(PreferenceProvenance value) => switch (value) {
  PreferenceProvenance.explicit => 'explicit',
  PreferenceProvenance.importedWithConsent => 'imported_with_consent',
  PreferenceProvenance.unknownLegacy => 'unknown_legacy',
};
CycleConsentAction _consentAction(Object? value) => switch (value) {
  'granted' => CycleConsentAction.granted,
  'withdrawn' => CycleConsentAction.withdrawn,
  _ => throw FormatException('Unknown consent action code: $value.'),
};
String _consentActionCode(CycleConsentAction value) => switch (value) {
  CycleConsentAction.granted => 'granted',
  CycleConsentAction.withdrawn => 'withdrawn',
};
ConsentProvenance? _nullableConsentProvenance(Object? value) => value == null
    ? null
    : switch (value) {
        'explicit_agreement' => ConsentProvenance.explicitAgreement,
        'imported_documented' => ConsentProvenance.importedDocumented,
        'unknown_legacy' => ConsentProvenance.unknownLegacy,
        _ => throw FormatException('Unknown consent provenance code: $value.'),
      };
String _consentProvenanceCode(ConsentProvenance value) => switch (value) {
  ConsentProvenance.explicitAgreement => 'explicit_agreement',
  ConsentProvenance.importedDocumented => 'imported_documented',
  ConsentProvenance.unknownLegacy => 'unknown_legacy',
};
AvailabilitySubject _availabilitySubject(Object? value) => switch (value) {
  'user' => AvailabilitySubject.user,
  'partner' => AvailabilitySubject.partner,
  _ => throw FormatException('Unknown availability subject code: $value.'),
};
String _subjectCode(AvailabilitySubject value) => switch (value) {
  AvailabilitySubject.user => 'user',
  AvailabilitySubject.partner => 'partner',
};
AvailabilityProvenance _availabilityProvenance(Object? value) =>
    switch (value) {
      'user_entered' => AvailabilityProvenance.userEntered,
      'partner_shared_manually' => AvailabilityProvenance.partnerSharedManually,
      'unknown_legacy' => AvailabilityProvenance.unknownLegacy,
      _ => throw FormatException(
        'Unknown availability provenance code: $value.',
      ),
    };
String _availabilityProvenanceCode(AvailabilityProvenance value) =>
    switch (value) {
      AvailabilityProvenance.userEntered => 'user_entered',
      AvailabilityProvenance.partnerSharedManually => 'partner_shared_manually',
      AvailabilityProvenance.unknownLegacy => 'unknown_legacy',
    };
CalendarSourceState _calendarSourceState(Object? value) => switch (value) {
  'available' => CalendarSourceState.available,
  'missing' => CalendarSourceState.missing,
  'removed' => CalendarSourceState.removed,
  'permission_revoked' => CalendarSourceState.permissionRevoked,
  'rediscovered_needs_review' => CalendarSourceState.rediscoveredNeedsReview,
  _ => throw FormatException('Unknown calendar source state code: $value.'),
};
String _calendarSourceStateCode(CalendarSourceState value) => switch (value) {
  CalendarSourceState.available => 'available',
  CalendarSourceState.missing => 'missing',
  CalendarSourceState.removed => 'removed',
  CalendarSourceState.permissionRevoked => 'permission_revoked',
  CalendarSourceState.rediscoveredNeedsReview => 'rediscovered_needs_review',
};

OccasionOrigin _occasionOrigin(Object? value) => switch (value) {
  'manual' => OccasionOrigin.manuallyCreated,
  'external_calendar' => OccasionOrigin.externalCalendar,
  _ => throw FormatException('Unknown occasion origin code: $value.'),
};
String _occasionOriginCode(OccasionOrigin value) => switch (value) {
  OccasionOrigin.manuallyCreated => 'manual',
  OccasionOrigin.externalCalendar => 'external_calendar',
};
String _planAnchorCode(PlanAnchorKind value) => switch (value) {
  PlanAnchorKind.standalone => 'standalone',
  PlanAnchorKind.occasion => 'occasion',
};
MomentPlanStatus _planStatus(Object? value) => switch (value) {
  'draft' => MomentPlanStatus.draft,
  'planned' => MomentPlanStatus.planned,
  'proposed' => MomentPlanStatus.proposed,
  'awaiting_approval' => MomentPlanStatus.awaitingApproval,
  'approved' => MomentPlanStatus.approved,
  'active' => MomentPlanStatus.active,
  'review_required' => MomentPlanStatus.reviewRequired,
  'completed' => MomentPlanStatus.completed,
  'cancelled' => MomentPlanStatus.cancelled,
  _ => throw FormatException('Unknown plan status code: $value.'),
};
String _planStatusCode(MomentPlanStatus value) => switch (value) {
  MomentPlanStatus.draft => 'draft',
  MomentPlanStatus.planned => 'planned',
  MomentPlanStatus.proposed => 'proposed',
  MomentPlanStatus.awaitingApproval => 'awaiting_approval',
  MomentPlanStatus.approved => 'approved',
  MomentPlanStatus.active => 'active',
  MomentPlanStatus.reviewRequired => 'review_required',
  MomentPlanStatus.completed => 'completed',
  MomentPlanStatus.cancelled => 'cancelled',
};
PlanStepStatus _planStepStatus(Object? value) => switch (value) {
  'pending' => PlanStepStatus.pending,
  'in_progress' => PlanStepStatus.inProgress,
  'completed' => PlanStepStatus.completed,
  'skipped' => PlanStepStatus.skipped,
  'cancelled' => PlanStepStatus.cancelled,
  _ => throw FormatException('Unknown plan step status code: $value.'),
};
String _planStepStatusCode(PlanStepStatus value) => switch (value) {
  PlanStepStatus.pending => 'pending',
  PlanStepStatus.inProgress => 'in_progress',
  PlanStepStatus.completed => 'completed',
  PlanStepStatus.skipped => 'skipped',
  PlanStepStatus.cancelled => 'cancelled',
};

String _recurrenceCode(ReminderRecurrenceFrequency value) => switch (value) {
  ReminderRecurrenceFrequency.once => 'once',
  ReminderRecurrenceFrequency.daily => 'daily',
  ReminderRecurrenceFrequency.weekly => 'weekly',
  ReminderRecurrenceFrequency.monthly => 'monthly',
};
ContextConditionKind _contextConditionKind(Object? value) =>
    ContextConditionKind.values.firstWhere(
      (item) => item.code == value,
      orElse: () =>
          throw FormatException('Unknown context condition code: $value.'),
    );
ReminderDeliveryState _deliveryState(Object? value) => switch (value) {
  'pending' => ReminderDeliveryState.pending,
  'scheduled' => ReminderDeliveryState.scheduled,
  'delivered' => ReminderDeliveryState.delivered,
  'cancelled' => ReminderDeliveryState.cancelled,
  'failed' => ReminderDeliveryState.failed,
  _ => throw FormatException('Unknown reminder delivery state code: $value.'),
};
String _deliveryStateCode(ReminderDeliveryState value) => switch (value) {
  ReminderDeliveryState.pending => 'pending',
  ReminderDeliveryState.scheduled => 'scheduled',
  ReminderDeliveryState.delivered => 'delivered',
  ReminderDeliveryState.cancelled => 'cancelled',
  ReminderDeliveryState.failed => 'failed',
};
ReminderOutcome _reminderOutcome(Object? value) => switch (value) {
  'unknown' => ReminderOutcome.unknown,
  'pending' => ReminderOutcome.pending,
  'followed_through' => ReminderOutcome.followedThrough,
  'not_followed_through' => ReminderOutcome.notFollowedThrough,
  'dismissed' => ReminderOutcome.dismissed,
  _ => throw FormatException('Unknown reminder outcome code: $value.'),
};
String _reminderOutcomeCode(ReminderOutcome value) => switch (value) {
  ReminderOutcome.unknown => 'unknown',
  ReminderOutcome.pending => 'pending',
  ReminderOutcome.followedThrough => 'followed_through',
  ReminderOutcome.notFollowedThrough => 'not_followed_through',
  ReminderOutcome.dismissed => 'dismissed',
};
