import 'package:drift/drift.dart';

import 'activity_action_tables.dart';

@DataClassName('CalendarSourceRow')
@TableIndex(
  name: 'idx_calendar_sources_enabled_state',
  columns: {#enabled, #stateCode},
)
class CalendarSources extends Table {
  @override
  String get tableName => 'calendar_sources';

  TextColumn get id => text()();
  TextColumn get providerId => text()();
  TextColumn get accountScope => text()();
  TextColumn get providerCalendarId => text()();
  TextColumn get displayName => text()();
  BoolColumn get enabled => boolean()();
  TextColumn get stateCode => text()();
  IntColumn get lastSeenAtMicros => integer().nullable()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {providerId, accountScope, providerCalendarId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(provider_id)) > 0)',
    'CHECK (length(trim(account_scope)) > 0)',
    'CHECK (length(trim(provider_calendar_id)) > 0)',
    'CHECK (length(trim(display_name)) > 0)',
    'CHECK (state_code IN (\'available\', \'missing\', \'removed\', \'permission_revoked\', \'rediscovered_needs_review\'))',
    'CHECK (state_code = \'available\' OR enabled = 0)',
  ];
}

@DataClassName('OccasionRow')
@TableIndex(name: 'idx_occasions_date', columns: {#date})
class Occasions extends Table {
  @override
  String get tableName => 'occasions';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get date => text()();
  TextColumn get originCode => text()();
  TextColumn get time => text().nullable()();
  TextColumn get timeZoneId => text().nullable()();
  TextColumn get sourceId => text().nullable().references(
    CalendarSources,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get externalStableKey => text().nullable()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {externalStableKey},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (length(date) = 10)',
    'CHECK (origin_code IN (\'manual\', \'external_calendar\'))',
    'CHECK ((time IS NULL) = (time_zone_id IS NULL))',
    'CHECK ((origin_code = \'external_calendar\') = (source_id IS NOT NULL AND external_stable_key IS NOT NULL))',
  ];
}

@DataClassName('MomentPlanRow')
@TableIndex(
  name: 'idx_moment_plans_status',
  columns: {#statusCode, #anchorDate},
)
class MomentPlans extends Table {
  @override
  String get tableName => 'moment_plans';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get statusCode => text()();
  TextColumn get planTypeCode => text().nullable()();
  TextColumn get specialPlanCategoryCode => text().nullable().customConstraint(
    "CHECK (special_plan_category_code IS NULL OR "
    "(special_plan_category_code IN "
    "('celebration', 'anniversary', 'birthday', 'trip', 'surprise', 'other') "
    "AND plan_type_code = 'special'))",
  )();
  TextColumn get anchorKindCode => text()();
  TextColumn get anchorDate => text().nullable()();
  TextColumn get anchorTime => text().nullable()();
  TextColumn get anchorTimeZoneId => text().nullable()();
  TextColumn get occasionId => text().nullable().references(
    Occasions,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (status_code IN (\'draft\', \'planned\', \'proposed\', \'awaiting_approval\', \'approved\', \'active\', \'review_required\', \'completed\', \'cancelled\'))',
    'CHECK (plan_type_code IS NULL OR plan_type_code IN (\'simple\', \'special\'))',
    'CHECK (anchor_kind_code IN (\'standalone\', \'occasion\'))',
    'CHECK ((anchor_kind_code = \'standalone\' AND occasion_id IS NULL) OR '
        '(anchor_kind_code = \'occasion\' AND occasion_id IS NOT NULL '
        'AND anchor_date IS NULL AND anchor_time IS NULL '
        'AND anchor_time_zone_id IS NULL))',
    'CHECK ((anchor_time IS NULL) = (anchor_time_zone_id IS NULL))',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}

@DataClassName('PlanInspirationLinkRow')
@TableIndex(name: 'idx_plan_inspiration_plan', columns: {#planId})
class PlanInspirationLinks extends Table {
  @override
  String get tableName => 'plan_inspiration_links';

  TextColumn get id => text()();
  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceCode => text()();
  TextColumn get sourceId => text()();
  IntColumn get linkedAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(plan_id) = 36)',
    'CHECK (length(source_id) = 36)',
    "CHECK (source_code IN ('saved_idea', 'message'))",
    'UNIQUE (plan_id, source_code, source_id)',
  ];
}

@DataClassName('PlanMilestoneRow')
@TableIndex(
  name: 'idx_plan_milestones_plan_status',
  columns: {#planId, #statusCode},
)
@TableIndex(
  name: 'idx_plan_milestones_plan_date',
  columns: {#planId, #targetDate},
)
class PlanMilestones extends Table {
  @override
  String get tableName => 'plan_milestones';

  TextColumn get id => text()();
  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get statusCode => text()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(plan_id) = 36)',
    'CHECK (length(trim(name)) > 0)',
    'CHECK (target_date IS NULL OR length(target_date) = 10)',
    "CHECK (status_code IN ('upcoming', 'reached'))",
    'CHECK (updated_at_micros >= created_at_micros)',
  ];
}

@DataClassName('PlanMilestoneEventRow')
@TableIndex(
  name: 'idx_plan_milestone_events_milestone_sequence',
  columns: {#milestoneId, #sequence},
)
class PlanMilestoneEvents extends Table {
  @override
  String get tableName => 'plan_milestone_events';

  TextColumn get id => text()();
  TextColumn get milestoneId =>
      text().references(PlanMilestones, #id, onDelete: KeyAction.cascade)();
  IntColumn get sequence => integer()();
  TextColumn get typeCode => text()();
  IntColumn get occurredAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {milestoneId, sequence},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (sequence >= 1)',
    "CHECK (type_code IN ('reached', 'reopened'))",
  ];
}

@DataClassName('PlanMilestoneTaskAssociationRow')
@TableIndex(
  name: 'idx_plan_milestone_task_links_milestone',
  columns: {#planId, #milestoneId},
)
@TableIndex(
  name: 'idx_plan_milestone_task_links_step',
  columns: {#planId, #stepId},
)
class PlanMilestoneTaskAssociations extends Table {
  @override
  String get tableName => 'plan_milestone_task_links';

  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get milestoneId =>
      text().references(PlanMilestones, #id, onDelete: KeyAction.cascade)();
  TextColumn get stepId =>
      text().references(PlanSteps, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {planId, milestoneId, stepId};

  @override
  List<Set<Column>> get uniqueKeys => [
    {milestoneId, stepId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(plan_id) = 36)',
    'CHECK (length(milestone_id) = 36)',
    'CHECK (length(step_id) = 36)',
  ];
}

@DataClassName('PlanStepRow')
@TableIndex(name: 'idx_plan_steps_plan_sequence', columns: {#planId, #sequence})
class PlanSteps extends Table {
  @override
  String get tableName => 'plan_steps';

  TextColumn get id => text()();
  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get sequence => integer()();
  BoolColumn get isRequired => boolean()();
  TextColumn get statusCode => text()();
  BoolColumn get requiredSkipApproved => boolean()();
  IntColumn get relativeOffsetMinutes => integer().nullable()();
  TextColumn get recordedActionId => text().nullable().references(
    RecordedActions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {planId, sequence},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (sequence >= 0)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (status_code IN (\'pending\', \'in_progress\', \'completed\', \'skipped\', \'cancelled\'))',
    'CHECK (required_skip_approved = 0 OR (is_required = 1 AND status_code = \'skipped\'))',
    'CHECK (is_required = 0 OR status_code <> \'skipped\' OR required_skip_approved = 1)',
  ];
}

@DataClassName('PlanStepDependencyRow')
class PlanStepDependencies extends Table {
  @override
  String get tableName => 'plan_step_dependencies';

  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get prerequisiteStepId =>
      text().references(PlanSteps, #id, onDelete: KeyAction.cascade)();
  TextColumn get dependentStepId =>
      text().references(PlanSteps, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {
    planId,
    prerequisiteStepId,
    dependentStepId,
  };

  @override
  List<String> get customConstraints => [
    'CHECK (prerequisite_step_id <> dependent_step_id)',
  ];
}

@DataClassName('PlanStepScheduleRevisionRow')
@TableIndex(
  name: 'idx_plan_step_revisions_step_sequence',
  columns: {#stepId, #sequence},
)
class PlanStepScheduleRevisions extends Table {
  @override
  String get tableName => 'plan_step_schedule_revisions';

  TextColumn get id => text()();
  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get stepId =>
      text().references(PlanSteps, #id, onDelete: KeyAction.cascade)();
  IntColumn get sequence => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {stepId, sequence},
  ];

  @override
  List<String> get customConstraints => ['CHECK (sequence >= 1)'];
}

@DataClassName('PlanBudgetRow')
class PlanBudgets extends Table {
  @override
  String get tableName => 'plan_budgets';

  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get currencyCode => text()();
  IntColumn get minorUnits => integer()();
  IntColumn get spendingLimitMinorUnits => integer().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {planId};

  @override
  List<String> get customConstraints => [
    'CHECK (length(plan_id) = 36)',
    "CHECK (length(currency_code) = 3 AND currency_code GLOB '[A-Z][A-Z][A-Z]')",
    'CHECK (minor_units BETWEEN 0 AND 4)',
    'CHECK (spending_limit_minor_units IS NULL OR '
        'spending_limit_minor_units BETWEEN 0 AND 9223372036854775807)',
    'CHECK (updated_at_micros >= created_at_micros)',
  ];
}

@DataClassName('PlanExpenseRow')
@TableIndex(
  name: 'idx_plan_expenses_plan_category',
  columns: {#planId, #categoryCode},
)
@TableIndex(
  name: 'idx_plan_expenses_plan_updated',
  columns: {#planId, #updatedAtMicros},
)
class PlanExpenses extends Table {
  @override
  String get tableName => 'plan_expenses';

  TextColumn get id => text()();
  TextColumn get planId =>
      text().references(MomentPlans, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get categoryCode => text()();
  IntColumn get estimatedAmountMinorUnits => integer().nullable()();
  IntColumn get actualAmountMinorUnits => integer().nullable()();
  TextColumn get actualSpendingDate => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(plan_id) = 36)',
    'CHECK (length(trim(name)) > 0)',
    "CHECK (category_code IN ('gifts', 'food_dining', 'flowers_decorations', "
        "'travel_transport', 'accommodation', 'activities', 'venue', 'other'))",
    'CHECK (estimated_amount_minor_units IS NULL OR '
        'estimated_amount_minor_units BETWEEN 0 AND 9223372036854775807)',
    'CHECK (actual_amount_minor_units IS NULL OR '
        'actual_amount_minor_units BETWEEN 0 AND 9223372036854775807)',
    'CHECK (estimated_amount_minor_units IS NOT NULL OR '
        'actual_amount_minor_units IS NOT NULL)',
    'CHECK (actual_spending_date IS NULL OR '
        '(actual_amount_minor_units IS NOT NULL AND '
        'length(actual_spending_date) = 10))',
    'CHECK (updated_at_micros >= created_at_micros)',
  ];
}

@DataClassName('ReminderDefinitionRow')
@TableIndex(
  name: 'idx_reminder_definitions_enabled',
  columns: {#enabled, #strategyCode},
)
@TableIndex(name: 'idx_reminder_definitions_occasion', columns: {#occasionId})
class ReminderDefinitions extends Table {
  @override
  String get tableName => 'reminder_definitions';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get strategyCode => text()();
  TextColumn get recurrenceCode => text()();
  TextColumn get recurrenceAnchorDate => text()();
  BoolColumn get enabled => boolean()();
  TextColumn get occasionId => text().nullable().references(
    Occasions,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get createdAtMicros => integer()();
  IntColumn get modifiedAtMicros => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(title)) > 0)',
    'CHECK (strategy_code IN (\'event\', \'habit\', \'spontaneous\', \'context\'))',
    'CHECK (recurrence_code IN (\'once\', \'daily\', \'weekly\', \'monthly\'))',
    'CHECK ((strategy_code = \'event\') = (occasion_id IS NOT NULL))',
    'CHECK (modified_at_micros >= created_at_micros)',
  ];
}

@DataClassName('ReminderOccurrenceRow')
@TableIndex(
  name: 'idx_reminder_occurrences_date_state',
  columns: {#recurrenceDate, #deliveryStateCode},
)
@TableIndex(
  name: 'idx_reminder_occurrences_reminder',
  columns: {#reminderId, #recurrenceDate},
)
class ReminderOccurrences extends Table {
  @override
  String get tableName => 'reminder_occurrences';

  TextColumn get id => text()();
  TextColumn get reminderId => text().references(
    ReminderDefinitions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get recurrenceDate => text()();
  TextColumn get stageId => text()();
  IntColumn get notificationId => integer().nullable()();
  TextColumn get deliveryStateCode => text()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {reminderId, recurrenceDate, stageId},
    {notificationId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (length(trim(stage_id)) > 0)',
    'CHECK (length(recurrence_date) = 10)',
    'CHECK (delivery_state_code IN (\'pending\', \'scheduled\', \'delivered\', \'cancelled\', \'failed\'))',
    'CHECK (notification_id IS NULL OR notification_id BETWEEN -2147483648 AND 2147483647)',
  ];
}

@DataClassName('ReminderOutcomeRevisionRow')
@TableIndex(name: 'idx_reminder_outcomes_occurrence', columns: {#occurrenceId})
class ReminderOutcomeRevisions extends Table {
  @override
  String get tableName => 'reminder_outcome_revisions';

  TextColumn get id => text()();
  TextColumn get occurrenceId => text().references(
    ReminderOccurrences,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get outcomeCode => text()();
  IntColumn get recordedAtMicros => integer()();
  TextColumn get correctsRevisionId => text().nullable().references(
    ReminderOutcomeRevisions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {correctsRevisionId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(id) = 36)',
    'CHECK (outcome_code IN (\'unknown\', \'pending\', \'followed_through\', \'not_followed_through\', \'dismissed\'))',
    'CHECK (corrects_revision_id IS NULL OR corrects_revision_id <> id)',
  ];
}

@DataClassName('CompletionIdempotencyRow')
class CompletionIdempotency extends Table {
  @override
  String get tableName => 'completion_idempotency';

  TextColumn get idempotencyKey => text()();
  TextColumn get operationKind => text()();
  TextColumn get aggregateId => text()();
  TextColumn get childId => text()();
  TextColumn get actionId => text()();
  IntColumn get completedAtMicros => integer()();
  TextColumn get revisionId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {idempotencyKey};

  @override
  List<String> get customConstraints => [
    'CHECK (length(idempotency_key) = 36)',
    'CHECK (operation_kind IN (\'plan_step\', \'reminder_occurrence\'))',
  ];
}

@DataClassName('AvailabilityRuleRow')
@TableIndex(
  name: 'idx_availability_rules_subject_expiry',
  columns: {#subjectCode, #expiresOn},
)
class AvailabilityRules extends Table {
  @override
  String get tableName => 'availability_rules';

  TextColumn get id => text()();
  TextColumn get subjectCode => text()();
  TextColumn get provenanceCode => text()();
  TextColumn get effectiveFrom => text().nullable()();
  TextColumn get expiresOn => text().nullable()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (subject_code IN (\'user\', \'partner\'))',
    'CHECK (provenance_code IN (\'user_entered\', \'partner_shared_manually\', \'unknown_legacy\'))',
    'CHECK (effective_from IS NULL OR expires_on IS NULL OR expires_on >= effective_from)',
  ];
}

@DataClassName('AvailabilityExceptionRow')
@TableIndex(
  name: 'idx_availability_exceptions_subject_date',
  columns: {#subjectCode, #date},
)
class AvailabilityExceptions extends Table {
  @override
  String get tableName => 'availability_exceptions';

  TextColumn get id => text()();
  TextColumn get subjectCode => text()();
  TextColumn get provenanceCode => text()();
  TextColumn get date => text()();
  TextColumn get expiresOn => text().nullable()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (subject_code IN (\'user\', \'partner\'))',
    'CHECK (provenance_code IN (\'user_entered\', \'partner_shared_manually\', \'unknown_legacy\'))',
    'CHECK (length(date) = 10)',
    'CHECK (expires_on IS NULL OR expires_on >= date)',
  ];
}

@DataClassName('KnownCommitmentRow')
@TableIndex(
  name: 'idx_known_commitments_subject_date',
  columns: {#subjectCode, #date, #endDate},
)
class KnownCommitments extends Table {
  @override
  String get tableName => 'known_commitments';

  TextColumn get id => text()();
  TextColumn get subjectCode => text()();
  TextColumn get provenanceCode => text()();
  TextColumn get date => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get timeZoneId => text()();
  TextColumn get expiresOn => text().nullable()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (subject_code IN (\'user\', \'partner\'))',
    'CHECK (provenance_code IN (\'user_entered\', \'partner_shared_manually\', \'unknown_legacy\'))',
    'CHECK (length(date) = 10)',
    'CHECK (end_date IS NULL OR end_date >= date)',
  ];
}
