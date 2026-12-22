import 'activity_definition.dart';
import 'availability_models.dart';
import 'calendar_source.dart';
import 'canonical_care_models.dart';
import 'insights_goals.dart';
import 'inventory_item.dart';
import 'insights_models.dart';
import 'planning_models.dart';
import 'planning_budget.dart';
import 'personal_message.dart';
import 'plan_inspiration_link.dart';
import 'recorded_actions.dart';
import 'message_reminder.dart';
import 'reminder_models.dart';
import 'reminder_reconciliation.dart';
import 'saved_idea.dart';
import 'value_types.dart';

/// Repository conventions: an absent ID lookup returns null; an empty query
/// returns an empty list. Watch streams first emit the current immutable
/// snapshot and then later snapshots; expected failures are emitted as
/// [RepositoryFailure] stream errors. Mutations complete only after their
/// repository-level write boundary has completed. Implementations preserve
/// IDs and creation timestamps, validate canonical invariants, and never
/// expose database/plugin types. Cross-repository atomic work belongs to an
/// explicit application command contract.

/// Expected repository failures are stable and contain no raw platform,
/// database, query, or personal-data detail.
enum RepositoryFailureCode {
  persistenceDisabled,
  storageNotReady,
  notFound,
  conflict,
  constraintViolation,
  consentRequired,
  integrityFailure,
  unsupportedDataVersion,
  unsupportedOperation,
  temporarilyUnavailable,
}

/// Typed error contract for expected repository and lifecycle failures.
/// Implementations must not attach SQL, paths, raw exceptions, or entity data.
final class RepositoryFailure implements Exception {
  const RepositoryFailure(this.code);

  final RepositoryFailureCode code;

  bool get isRetryable =>
      code == RepositoryFailureCode.storageNotReady ||
      code == RepositoryFailureCode.temporarilyUnavailable;

  @override
  String toString() => 'RepositoryFailure(${code.name})';
}

/// Inclusive local-calendar date range used by history-oriented queries.
final class RepositoryDateRange {
  RepositoryDateRange(this.startInclusive, this.endInclusive) {
    if (startInclusive.compareTo(endInclusive) > 0) {
      throw ArgumentError('Repository date range is reversed.');
    }
  }

  final LocalDate startInclusive;
  final LocalDate endInclusive;

  bool contains(LocalDate date) =>
      date.compareTo(startInclusive) >= 0 && date.compareTo(endInclusive) <= 0;

  @override
  bool operator ==(Object other) =>
      other is RepositoryDateRange &&
      startInclusive == other.startInclusive &&
      endInclusive == other.endInclusive;

  @override
  int get hashCode => Object.hash(startInclusive, endInclusive);
}

/// Filter values are canonical codes, never localized display labels.
final class ActivityDefinitionQuery {
  ActivityDefinitionQuery({
    this.categoryCode,
    this.careCategoryCode,
    Iterable<ActivityContextCode> contexts = const [],
    this.planningAvailable,
  }) : contexts = Set.unmodifiable(contexts);

  final ActivityCategoryCode? categoryCode;
  final ActivityCategoryCode? careCategoryCode;

  /// Matches when any requested stable context applies to the definition.
  final Set<ActivityContextCode> contexts;
  final bool? planningAvailable;
}

final class RecordedActionQuery {
  const RecordedActionQuery({
    required this.dateRange,
    this.categoryCode,
    this.includeCorrectedVersions = false,
  });

  final RepositoryDateRange dateRange;
  final ActivityCategoryCode? categoryCode;

  /// Analytics callers leave this false; only effective action versions are
  /// returned unless an explicit history view requests superseded versions.
  final bool includeCorrectedVersions;
}

final class ReminderOccurrenceQuery {
  const ReminderOccurrenceQuery({required this.dateRange, this.reminderId});

  final RepositoryDateRange dateRange;
  final UuidV4? reminderId;

  @override
  bool operator ==(Object other) =>
      other is ReminderOccurrenceQuery &&
      dateRange == other.dateRange &&
      reminderId == other.reminderId;

  @override
  int get hashCode => Object.hash(dateRange, reminderId);
}

final class PartnerPreferenceQuery {
  const PartnerPreferenceQuery({
    this.categoryCode,
    this.effectiveOn,
    this.type,
  });

  final ActivityCategoryCode? categoryCode;
  final LocalDate? effectiveOn;
  final PartnerPreferenceType? type;
}

final class MomentPlanQuery {
  MomentPlanQuery({Iterable<MomentPlanStatus> statuses = const []})
    : statuses = Set.unmodifiable(statuses);

  final Set<MomentPlanStatus> statuses;
}

/// A consistent snapshot of availability inputs, not a persisted entity or a
/// claim that partner availability is guaranteed.
final class AvailabilityRepositorySnapshot {
  AvailabilityRepositorySnapshot({
    Iterable<AvailabilityRule> rules = const [],
    Iterable<AvailabilityException> exceptions = const [],
    Iterable<KnownCommitment> commitments = const [],
  }) : rules = List.unmodifiable(rules),
       exceptions = List.unmodifiable(exceptions),
       commitments = List.unmodifiable(commitments);

  final List<AvailabilityRule> rules;
  final List<AvailabilityException> exceptions;
  final List<KnownCommitment> commitments;
}

/// Shared activity-definition library contract. Deleting a definition must
/// not delete recorded-action snapshots that reference its ID.
abstract interface class ActivityRepository {
  Future<ActivityDefinition?> findById(UuidV4 id);
  Stream<List<ActivityDefinition>> watchDefinitions(
    ActivityDefinitionQuery query,
  );
  Future<void> save(ActivityDefinition activity);
  Future<void> deleteById(UuidV4 id);
}

/// Immutable historical records. `append` adds a root or a correction;
/// deletion always removes the whole correction chain.
abstract interface class RecordedActionRepository {
  Future<RecordedAction?> findEffectiveForAnyVersionId(UuidV4 actionId);
  Future<RecordedActionHistory?> findCorrectionHistory(UuidV4 actionId);
  Future<List<RecordedAction>> queryEffective(RecordedActionQuery query);
  Stream<List<RecordedAction>> watchEffective(RecordedActionQuery query);
  Future<void> append(RecordedAction action);
  Future<void> deleteCorrectionChain(UuidV4 anyVersionId);
}

/// Reminder definitions, occurrences, delivery state and outcome history have
/// separate operations. Outcome corrections append; pending/unknown outcomes
/// are never treated as failures.
abstract interface class ReminderRepository {
  Future<ReminderDefinition?> findDefinition(UuidV4 id);
  Stream<List<ReminderDefinition>> watchDefinitions();
  Future<void> saveDefinition(ReminderDefinition definition);

  /// Stops future occurrence generation while retaining the definition and
  /// all existing occurrences/outcomes.
  Future<void> disableDefinition(UuidV4 id);

  Future<ReminderOccurrence?> findOccurrence(UuidV4 id);
  Stream<List<ReminderOccurrence>> watchOccurrences(
    ReminderOccurrenceQuery query,
  );

  /// Enforces uniqueness by the canonical logical occurrence identity.
  Future<void> appendOccurrence(ReminderOccurrence occurrence);

  /// Atomically materializes missing pending occurrences and cancels pending
  /// or scheduled occurrences that are no longer desired in this window.
  /// This operation never invokes a platform scheduler or notification API.
  Future<ReminderOccurrenceReconciliationResult> reconcileOccurrenceWindow({
    required LocalDate startInclusive,
    required LocalDate endInclusive,
    required bool cycleConsentGranted,
  });

  /// Persists allowed delivery transitions and scheduling decisions without
  /// changing the occurrence's stable identity.
  Future<void> updateOccurrence(ReminderOccurrence occurrence);

  Future<ReminderOutcomeHistory?> findOutcomeHistory(UuidV4 occurrenceId);
  Future<void> appendOutcomeRevision(ReminderOutcomeRevision revision);
  Future<void> deleteOccurrenceHistory(UuidV4 occurrenceId);

  /// Commits a follow-through revision and recorded action as one retry-safe
  /// operation. A replay with a different payload is rejected.
  Future<CompleteAndLogResult> completeAndLog(
    CompleteReminderAndLogCommand command,
  );

  /// Explicitly deletes a definition and all linked occurrence/outcome history.
  Future<void> deleteReminderAndHistory(UuidV4 reminderId);
}

/// Together-owned plans and occasions. Saving a plan aggregate persists its
/// steps and dependencies together. External calendar content is not copied.
abstract interface class PlanningRepository {
  Future<MomentPlan?> findPlan(UuidV4 id);
  Stream<List<MomentPlan>> watchPlans(MomentPlanQuery query);
  Stream<List<PlanInspirationLink>> watchPlanInspirationLinks(UuidV4 planId);
  Future<void> addPlanInspirationLink(PlanInspirationLink link);
  Future<void> deletePlanInspirationLink({
    required UuidV4 planId,
    required UuidV4 linkId,
  });
  Stream<List<PlanMilestone>> watchPlanMilestones(UuidV4 specialPlanId);
  Stream<List<PlanMilestoneEvent>> watchPlanMilestoneEvents(UuidV4 milestoneId);
  Future<PlanMilestone> createPlanMilestone(PlanMilestone milestone);
  Future<PlanMilestone> updatePlanMilestone(PlanMilestone milestone);
  Future<PlanMilestone> reachPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  });
  Future<PlanMilestone> reopenPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  });
  Future<void> deletePlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
  });
  Stream<List<PlanMilestoneTaskAssociation>> watchPlanMilestoneTaskAssociations(
    UuidV4 planId,
  );

  /// Atomically replaces all task links for one milestone. The full candidate
  /// set is validated before any existing links are changed.
  Future<void> replaceMilestoneTasks({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required List<UuidV4> stepIds,
  });

  /// Atomically replaces all milestone links for one task. Both endpoint
  /// commands update the same canonical association collection.
  Future<void> replaceStepMilestones({
    required UuidV4 planId,
    required UuidV4 stepId,
    required List<UuidV4> milestoneIds,
  });
  Stream<PlanBudget?> watchPlanBudget(UuidV4 specialPlanId);
  Future<void> savePlanBudget(PlanBudget budget);
  Stream<List<PlanExpense>> watchPlanExpenses(UuidV4 specialPlanId);
  Future<PlanExpense> createPlanExpense(PlanExpense expense);
  Future<PlanExpense> updatePlanExpense(PlanExpense expense);
  Future<void> deletePlanExpense({
    required UuidV4 planId,
    required UuidV4 expenseId,
  });
  Stream<List<PlanStep>> watchSteps(UuidV4 planId);
  Stream<List<PlanStepDependency>> watchDependenciesForPlan(UuidV4 planId);
  Future<List<PlanStepDependency>> dependenciesForPlan(UuidV4 planId);

  /// Adds a task to an editable plan. Implementations assign its next stable
  /// display sequence and persist its creation metadata atomically.
  Future<PlanStep> createPlanStep(PlanStep step);

  /// Edits task content while preserving identity, creation metadata and all
  /// schedule, dependency and historical relationships.
  Future<PlanStep> updatePlanStep(PlanStep step);

  /// Creates or edits one task and replaces only its prerequisite set in the
  /// same atomic aggregate mutation. Existing task identity, history and all
  /// relationships outside this task's prerequisite set are preserved.
  Future<PlanStep> savePlanStepAndDependencies({
    required PlanStep step,
    required List<UuidV4> prerequisiteStepIds,
  });

  /// Atomically changes only presentation sequence for this exact task set.
  /// Dependencies, task content and historical records are unchanged.
  Future<void> reorderPlanSteps({
    required UuidV4 planId,
    required List<UuidV4> orderedStepIds,
  });

  /// Explicitly completes a task without creating a Recorded Action.
  Future<PlanStep> completePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  });

  /// Starts a pending task only when every prerequisite is completed.
  Future<PlanStep> startPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  });

  /// Reopens a completed task only when dependencies and parent lifecycle
  /// permit it. Existing history and independent Recorded Actions are kept.
  Future<PlanStep> reopenPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  });

  /// Deletes an eligible task atomically; protected history and relationships
  /// cause a conflict rather than being silently detached or removed.
  Future<void> deletePlanStep({required UuidV4 planId, required UuidV4 stepId});

  /// The aggregate write validates ownership, dependency acyclicity and plan
  /// lifecycle, and is one repository-level atomic boundary. A plan may have no
  /// steps or dependencies; dependencies, when present, must reference steps in
  /// that plan. Material changes to approved/active plans must preserve
  /// `reviewRequired` semantics.
  Future<void> savePlanAggregate({
    required MomentPlan plan,
    required List<PlanStep> steps,
    required List<PlanStepDependency> dependencies,
  });

  /// Atomically removes a plan and its exclusively owned preparation
  /// aggregate. Independent recorded actions remain intact; implementations
  /// reject deletion if another owned record cannot be safely preserved.
  Future<void> deletePlanAggregate(UuidV4 planId);

  /// Commits step completion and action creation in one idempotent boundary.
  Future<CompleteAndLogResult> completeAndLog(CompleteAndLogCommand command);

  Future<Occasion?> findOccasion(UuidV4 id);
  Stream<List<Occasion>> watchOccasions();

  /// Material occasion changes require linked approved/active plans to be
  /// reviewed. Deletion never cascades plans and conflicts while plans still
  /// require the occasion; external provider disappearance is not this delete.
  Future<void> saveOccasion(Occasion occasion);
  Future<void> deleteOccasion(UuidV4 id);
}

/// Single shared preference owner consumed by Care and planning.
abstract interface class PartnerPreferenceRepository {
  Future<PartnerPreference?> findById(UuidV4 id);
  Stream<List<PartnerPreference>> watch(PartnerPreferenceQuery query);
  Future<void> save(PartnerPreference preference);
  Future<void> delete(UuidV4 id);
}

/// Sensitive Cycle data and consent lifecycle share one aggregate boundary.
abstract interface class CycleDataRepository {
  Future<CycleDataState> load();
  Stream<CycleDataState> watch();
  Future<void> saveRecord(CycleRecord record);
  Future<void> deleteRecord(UuidV4 id);

  /// Consent events are append-only. A grant does not enable tracking.
  Future<void> appendConsentGrant(CycleConsentEvent event);

  /// Appends a withdrawal and disables processing atomically. It never deletes
  /// cycle records or prior consent events. Once reminder repositories exist,
  /// the application command must also invalidate pending consent-dependent
  /// work in its cross-domain transaction.
  Future<void> withdrawConsent(CycleConsentEvent event);

  Future<void> saveTrackingSettings(CycleTrackingSettings settings);

  /// Deletes records while retaining settings and consent provenance.
  Future<void> deleteCycleHistory();

  /// Explicitly deletes records, settings, and consent events together.
  Future<void> deleteAllCycleData();
}

abstract interface class CareInventoryRepository {
  Future<InventoryItem?> findById(UuidV4 id);
  Stream<List<InventoryItem>> watchAll();
  Future<void> save(InventoryItem item);
  Future<void> delete(UuidV4 id);
}

/// Saved ideas remain independent of plans, reminders, and action history.
abstract interface class SavedIdeaRepository {
  Future<SavedIdea?> findById(UuidV4 id);
  Stream<List<SavedIdea>> watchAll();
  Future<void> save(SavedIdea idea);
  Future<void> delete(UuidV4 id);
}

/// Canonical repository for personally authored Message Treasury records.
/// Content remains local and encrypted by the configured SQLCipher database.
abstract interface class MessageTreasuryRepository {
  Future<PersonalMessage?> findById(UuidV4 id);
  Stream<List<PersonalMessage>> watchAll();
  Stream<List<MessageCategory>> watchCustomCategories();
  Future<void> saveCustomCategory(MessageCategory category);
  Future<void> save(PersonalMessage message, {required bool isNew});
  Future<void> delete(UuidV4 id);
}

/// Durable, content-free message reminder metadata. Authored content remains
/// owned exclusively by [MessageTreasuryRepository].
abstract interface class MessageReminderRepository {
  Future<MessageReminder?> findById(UuidV4 id);
  Stream<List<MessageReminder>> watchAll();
  Stream<List<MessageReminder>> watchForMessage(UuidV4 messageId);
  Future<void> save(MessageReminder reminder, {required bool isNew});
  Future<void> deleteForMessage(UuidV4 messageId);
  Future<void> suspendForOccasion(UuidV4 occasionId, UtcInstant at);
  Future<List<ReminderOccurrence>> occurrences(ReminderOccurrenceQuery query);
  Future<void> reconcile({
    required Iterable<MessageReminder> reminders,
    required Map<UuidV4, LocalDate> occasionDates,
    required LocalDate startInclusive,
    required LocalDate endInclusive,
    required UtcInstant now,
  });
  Future<void> updateOccurrence(ReminderOccurrence occurrence);
}

/// Raw availability inputs are observed as one consistent configuration
/// snapshot; results are derived by the pure-Dart AvailabilityResolver.
abstract interface class AvailabilityRepository {
  Future<AvailabilityRepositorySnapshot> loadConfiguration();
  Stream<AvailabilityRepositorySnapshot> watchConfiguration();
  Future<void> saveRule(AvailabilityRule rule);
  Future<void> deleteRule(UuidV4 id);
  Future<void> saveException(AvailabilityException exception);
  Future<void> deleteException(UuidV4 id);
  Future<void> saveCommitment(KnownCommitment commitment);
  Future<void> deleteCommitment(UuidV4 id);
}

/// Stores user-controlled configuration for Android calendar sources only;
/// event contents stay transient and read-only.
abstract interface class CalendarSourceRepository {
  Future<CalendarSourceConfiguration?> findById(UuidV4 id);
  Stream<List<CalendarSourceConfiguration>> watchAll();
  Future<void> save(CalendarSourceConfiguration source);

  /// Marks a provider source removed while retaining its scoped identity for
  /// possible rediscovery/review. It does not erase the identity row.
  Future<void> markRemoved(UuidV4 id);
}

/// Stores goal definitions only. Progress is always derived from effective
/// recorded actions and is never authoritative repository state.
abstract interface class PersonalGoalRepository {
  Future<PersonalGoal?> findById(UuidV4 id);
  Stream<List<PersonalGoal>> watchAll();
  Stream<List<PersonalGoal>> watch(PersonalGoalQuery query);
  Future<void> save(PersonalGoal goal);
  Future<void> delete(UuidV4 id);
  Future<InsightsGoalProgress?> progressFor(UuidV4 id, {required DateTime now});
  Stream<InsightsGoalProgress?> watchProgress(
    UuidV4 id, {
    required DateTime now,
  });
}

/// Filters goal definitions without changing their ownership or progress.
final class PersonalGoalQuery {
  PersonalGoalQuery({
    Iterable<PersonalGoalStatus> statuses = const [],
    this.category,
    this.frequency,
  }) : statuses = Set.unmodifiable(statuses);

  final Set<PersonalGoalStatus> statuses;
  final InsightsCategory? category;
  final InsightsGoalFrequency? frequency;
}
