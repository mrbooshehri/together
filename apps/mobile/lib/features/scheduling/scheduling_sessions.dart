import 'dart:async';

import '../../domain/availability_models.dart';
import '../../domain/calendar_source.dart';
import '../../domain/message_reminder.dart';
import '../../domain/planning_models.dart';
import '../../domain/plan_inspiration_link.dart';
import '../../domain/planning_budget.dart';
import '../../domain/reminder_models.dart';
import '../../domain/reminder_reconciliation.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';

/// Ephemeral canonical scheduling state used while persistence is closed.
/// Demo fixtures are never copied into this session.
final class SchedulingApplicationSession {
  SchedulingApplicationSession({UuidV4Generator? uuidGenerator})
    : _uuidGenerator = uuidGenerator ?? SecureUuidV4Generator();

  final UuidV4Generator _uuidGenerator;
  final List<MomentPlan> _plans = [];
  final Map<UuidV4, List<PlanStep>> _steps = {};
  final Map<UuidV4, List<PlanStepDependency>> _dependencies = {};
  final Map<UuidV4, List<PlanMilestone>> _milestones = {};
  final Map<UuidV4, List<PlanMilestoneEvent>> _milestoneEvents = {};
  final Map<UuidV4, List<PlanMilestoneTaskAssociation>>
  _milestoneTaskAssociations = {};
  final Map<UuidV4, PlanBudget> _planBudgets = {};
  final Map<UuidV4, List<PlanExpense>> _planExpenses = {};
  final Map<UuidV4, List<PlanInspirationLink>> _planInspirations = {};
  final List<Occasion> _occasions = [];
  final List<ReminderDefinition> _reminders = [];
  final List<MessageReminder> _messageReminders = [];
  final List<ReminderOccurrence> _occurrences = [];
  final Map<UuidV4, ReminderOutcomeHistory> _outcomes = {};
  AvailabilityRepositorySnapshot _availability =
      AvailabilityRepositorySnapshot();
  final List<CalendarSourceConfiguration> _calendarSources = [];
  final Set<void Function()> _listeners = {};

  Stream<List<MomentPlan>> watchPlans(MomentPlanQuery query) => _watch(
    () => List.unmodifiable(
      _plans.where(
        (plan) =>
            query.statuses.isEmpty || query.statuses.contains(plan.status),
      ),
    ),
  );

  Stream<List<PlanStep>> watchSteps(UuidV4 planId) =>
      _watch(() => List.unmodifiable(_steps[planId] ?? const []));

  Stream<List<PlanInspirationLink>> watchPlanInspirationLinks(UuidV4 planId) =>
      _watch(() => List.unmodifiable(_planInspirations[planId] ?? const []));

  Future<void> addPlanInspirationLink(PlanInspirationLink link) async {
    final plan = _plans.where((item) => item.id == link.planId).firstOrNull;
    if (plan == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (plan.planType != PlanType.special ||
        (_planInspirations[link.planId] ?? const []).any(
          (existing) =>
              existing.source == link.source &&
              existing.sourceId == link.sourceId,
        ) ||
        _planInspirations.values.any(
          (items) => items.any((existing) => existing.id == link.id),
        )) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    _planInspirations[link.planId] = [...?_planInspirations[link.planId], link];
    _publish();
  }

  Future<void> deletePlanInspirationLink({
    required UuidV4 planId,
    required UuidV4 linkId,
  }) async {
    final links = _planInspirations[planId];
    if (links == null || !links.any((link) => link.id == linkId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _planInspirations[planId] = links
        .where((link) => link.id != linkId)
        .toList();
    _publish();
  }

  Stream<PlanBudget?> watchPlanBudget(UuidV4 planId) =>
      _watch(() => _planBudgets[planId]);

  Stream<List<PlanExpense>> watchPlanExpenses(UuidV4 planId) => _watch(() {
    final values = [...?_planExpenses[planId]]
      ..sort((a, b) {
        final byCategory = a.category.code.compareTo(b.category.code);
        if (byCategory != 0) return byCategory;
        final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return byName != 0 ? byName : a.id.value.compareTo(b.id.value);
      });
    return List.unmodifiable(values);
  });

  Stream<List<PlanStepDependency>> watchDependenciesForPlan(UuidV4 planId) =>
      _watch(() => List.unmodifiable(_dependencies[planId] ?? const []));

  Stream<List<Occasion>> watchOccasions() =>
      _watch(() => List.unmodifiable(_occasions));

  Stream<List<ReminderDefinition>> watchReminderDefinitions() =>
      _watch(() => List.unmodifiable(_reminders));

  Stream<List<MessageReminder>> watchMessageReminders(UuidV4 messageId) =>
      _watch(
        () => List.unmodifiable(
          _messageReminders.where((item) => item.messageId == messageId),
        ),
      );

  /// Read projection across authored messages; records remain owned by the
  /// message-reminder repository and retain their message IDs.
  Stream<List<MessageReminder>> watchAllMessageReminders() =>
      _watch(() => List.unmodifiable(_messageReminders));

  Stream<List<ReminderOccurrence>> watchReminderOccurrences(
    ReminderOccurrenceQuery query,
  ) => _watch(
    () => List.unmodifiable(
      _occurrences.where((occurrence) {
        final matchesDate = query.dateRange.contains(occurrence.recurrenceDate);
        return matchesDate &&
            (query.reminderId == null ||
                occurrence.reminderId == query.reminderId);
      }),
    ),
  );

  Stream<AvailabilityRepositorySnapshot> watchAvailability() =>
      _watch(() => _availability);

  Stream<List<CalendarSourceConfiguration>> watchCalendarSources() =>
      _watch(() => List.unmodifiable(_calendarSources));

  Future<MomentPlan?> findPlan(UuidV4 id) async =>
      _plans.where((plan) => plan.id == id).firstOrNull;

  Stream<List<PlanMilestone>> watchPlanMilestones(UuidV4 planId) => _watch(() {
    final values = [...?_milestones[planId]]..sort(_compareMilestones);
    return List.unmodifiable(values);
  });

  Stream<List<PlanMilestoneEvent>> watchPlanMilestoneEvents(
    UuidV4 milestoneId,
  ) => _watch(() {
    final values = [...?_milestoneEvents[milestoneId]]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    return List.unmodifiable(values);
  });

  Future<PlanMilestone> createPlanMilestone(PlanMilestone milestone) async {
    final plan = _planForMilestoneMutation(_plans, milestone.planId);
    if (plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (milestone.status != PlanMilestoneStatus.upcoming ||
        milestone.createdAt != milestone.updatedAt ||
        _milestones.values.any(
          (items) => items.any((item) => item.id == milestone.id),
        )) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    _milestones[milestone.planId] = List.unmodifiable([
      ...?_milestones[milestone.planId],
      milestone,
    ]);
    _milestoneEvents[milestone.id] = const [];
    _publish();
    return milestone;
  }

  Future<PlanMilestone> updatePlanMilestone(PlanMilestone milestone) async {
    final plan = _planForMilestoneMutation(_plans, milestone.planId);
    if (plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final old = _requirePlanMilestone(
      _milestones[milestone.planId],
      milestone.id,
    );
    if (old.createdAt != milestone.createdAt ||
        old.status != milestone.status ||
        milestone.updatedAt.compareTo(old.updatedAt) < 0 ||
        milestone.updatedAt == old.updatedAt &&
            (old.name != milestone.name ||
                old.notes != milestone.notes ||
                old.targetDate != milestone.targetDate)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final next = [
      for (final item in _milestones[milestone.planId]!)
        item.id == old.id ? milestone : item,
    ];
    _milestones[milestone.planId] = List.unmodifiable(next);
    _publish();
    return milestone;
  }

  Future<PlanMilestone> reachPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  }) => _transitionPlanMilestone(
    planId: planId,
    milestoneId: milestoneId,
    eventId: eventId,
    at: at,
    type: PlanMilestoneEventType.reached,
  );

  Future<PlanMilestone> reopenPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  }) => _transitionPlanMilestone(
    planId: planId,
    milestoneId: milestoneId,
    eventId: eventId,
    at: at,
    type: PlanMilestoneEventType.reopened,
  );

  Future<PlanMilestone> _transitionPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
    required PlanMilestoneEventType type,
  }) async {
    final plan = _planForMilestoneMutation(_plans, planId, allowActive: true);
    if (plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final old = _requirePlanMilestone(_milestones[planId], milestoneId);
    _validateMilestoneHistory(old, _milestoneEvents[milestoneId] ?? const []);
    final expected = type == PlanMilestoneEventType.reached
        ? PlanMilestoneStatus.upcoming
        : PlanMilestoneStatus.reached;
    if (old.status != expected) return old; // retry-safe, no duplicate event
    final events =
        _milestoneEvents[milestoneId] ?? const <PlanMilestoneEvent>[];
    if (at.compareTo(old.updatedAt) < 0 ||
        (events.isNotEmpty && at.compareTo(events.last.occurredAt) < 0)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (_milestoneEvents.values.any(
      (items) => items.any((item) => item.id == eventId),
    )) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final status = type == PlanMilestoneEventType.reached
        ? PlanMilestoneStatus.reached
        : PlanMilestoneStatus.upcoming;
    final updated = PlanMilestone(
      id: old.id,
      planId: old.planId,
      name: old.name,
      targetDate: old.targetDate,
      notes: old.notes,
      status: status,
      createdAt: old.createdAt,
      updatedAt: at,
    );
    final event = PlanMilestoneEvent(
      id: eventId,
      milestoneId: milestoneId,
      sequence: events.length + 1,
      type: type,
      occurredAt: at,
    );
    _milestones[planId] = List.unmodifiable([
      for (final item in _milestones[planId]!)
        item.id == milestoneId ? updated : item,
    ]);
    _milestoneEvents[milestoneId] = List.unmodifiable([...events, event]);
    _publish();
    return updated;
  }

  Future<void> deletePlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
  }) async {
    final plan = _planForMilestoneMutation(_plans, planId);
    if (plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    _requirePlanMilestone(_milestones[planId], milestoneId);
    _milestones[planId] = List.unmodifiable(
      _milestones[planId]!.where((item) => item.id != milestoneId),
    );
    _milestoneEvents.remove(milestoneId);
    _milestoneTaskAssociations[planId] = List.unmodifiable(
      (_milestoneTaskAssociations[planId] ?? const []).where(
        (item) => item.milestoneId != milestoneId,
      ),
    );
    _publish();
  }

  Stream<List<PlanMilestoneTaskAssociation>> watchPlanMilestoneTaskAssociations(
    UuidV4 planId,
  ) => _watch(() {
    final values = [...?_milestoneTaskAssociations[planId]]
      ..sort(_compareMilestoneTaskAssociation);
    return List.unmodifiable(values);
  });

  Future<void> savePlanBudget(PlanBudget budget) async {
    final plan = _budgetMutationPlan(_plans, budget.planId);
    if (plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final old = _planBudgets[budget.planId];
    if (old == null) {
      if (budget.createdAt != budget.updatedAt) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
    } else {
      if (budget.createdAt != old.createdAt ||
          budget.updatedAt.compareTo(old.updatedAt) < 0) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (old.currencyCode != budget.currencyCode &&
          (_planExpenses[budget.planId]?.isNotEmpty ?? false)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
    }
    _planBudgets[budget.planId] = budget;
    _publish();
  }

  Future<PlanExpense> createPlanExpense(PlanExpense expense) async {
    _budgetMutationPlan(_plans, expense.planId);
    if (!_planBudgets.containsKey(expense.planId)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (expense.createdAt != expense.updatedAt ||
        _planExpenses.values.any(
          (items) => items.any((item) => item.id == expense.id),
        )) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    _planExpenses[expense.planId] = List.unmodifiable([
      ...?_planExpenses[expense.planId],
      expense,
    ]);
    _publish();
    return expense;
  }

  Future<PlanExpense> updatePlanExpense(PlanExpense expense) async {
    _budgetMutationPlan(_plans, expense.planId);
    if (!_planBudgets.containsKey(expense.planId)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final existing = _planExpenses[expense.planId]
        ?.where((item) => item.id == expense.id)
        .firstOrNull;
    if (existing == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (existing.createdAt != expense.createdAt ||
        expense.updatedAt.compareTo(existing.updatedAt) < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final items = [...?_planExpenses[expense.planId]];
    items[items.indexOf(existing)] = expense;
    _planExpenses[expense.planId] = List.unmodifiable(items);
    _publish();
    return expense;
  }

  Future<void> deletePlanExpense({
    required UuidV4 planId,
    required UuidV4 expenseId,
  }) async {
    _budgetMutationPlan(_plans, planId);
    final items = _planExpenses[planId] ?? const <PlanExpense>[];
    if (!items.any((item) => item.id == expenseId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _planExpenses[planId] = List.unmodifiable(
      items.where((item) => item.id != expenseId),
    );
    _publish();
  }

  Future<void> replaceMilestoneTasks({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required List<UuidV4> stepIds,
  }) async {
    _planForMilestoneMutation(_plans, planId);
    _requirePlanMilestone(_milestones[planId], milestoneId);
    final steps = _steps[planId] ?? const <PlanStep>[];
    if (stepIds.toSet().length != stepIds.length ||
        stepIds.any((id) => !steps.any((step) => step.id == id))) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final old = _milestoneTaskAssociations[planId] ?? const [];
    final next = [
      ...old.where((item) => item.milestoneId != milestoneId),
      for (final stepId in stepIds)
        PlanMilestoneTaskAssociation(
          planId: planId,
          milestoneId: milestoneId,
          stepId: stepId,
        ),
    ]..sort(_compareMilestoneTaskAssociation);
    if (_sameMilestoneTaskAssociationSet(old, next)) return;
    _milestoneTaskAssociations[planId] = List.unmodifiable(next);
    _publish();
  }

  Future<void> replaceStepMilestones({
    required UuidV4 planId,
    required UuidV4 stepId,
    required List<UuidV4> milestoneIds,
  }) async {
    _planForMilestoneMutation(_plans, planId);
    if (!(_steps[planId] ?? const <PlanStep>[]).any(
      (step) => step.id == stepId,
    )) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final milestones = _milestones[planId] ?? const <PlanMilestone>[];
    if (milestoneIds.toSet().length != milestoneIds.length ||
        milestoneIds.any((id) => !milestones.any((item) => item.id == id))) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final old = _milestoneTaskAssociations[planId] ?? const [];
    final next = [
      ...old.where((item) => item.stepId != stepId),
      for (final milestoneId in milestoneIds)
        PlanMilestoneTaskAssociation(
          planId: planId,
          milestoneId: milestoneId,
          stepId: stepId,
        ),
    ]..sort(_compareMilestoneTaskAssociation);
    if (_sameMilestoneTaskAssociationSet(old, next)) return;
    _milestoneTaskAssociations[planId] = List.unmodifiable(next);
    _publish();
  }

  Future<List<PlanStepDependency>> dependenciesForPlan(UuidV4 planId) async =>
      List.unmodifiable(_dependencies[planId] ?? const []);

  Future<PlanStep> createPlanStep(PlanStep step) async {
    final plan = _planForTaskMutation(_plans, step.planId);
    final oldSteps = _steps[step.planId] ?? const <PlanStep>[];
    if (oldSteps.any((item) => item.id == step.id)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (step.status != PlanStepStatus.pending ||
        step.createdAt == null ||
        step.updatedAt == null ||
        step.createdAt != step.updatedAt ||
        step.scheduleRevisions.isNotEmpty ||
        step.recordedActionId != null) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final sequence = oldSteps.isEmpty
        ? 0
        : oldSteps
                  .map((item) => item.sequence)
                  .reduce((a, b) => a > b ? a : b) +
              1;
    final created = PlanStep(
      id: step.id,
      planId: step.planId,
      title: step.title,
      isRequired: step.isRequired,
      sequence: sequence,
      notes: step.notes,
      priority: step.priority,
      deadline: step.deadline,
      createdAt: step.createdAt,
      updatedAt: step.updatedAt,
    );
    _validatePlanStepGraph(plan.id, [
      ...oldSteps,
      created,
    ], _dependencies[plan.id] ?? const <PlanStepDependency>[]);
    _steps[plan.id] = List.unmodifiable([...oldSteps, created]);
    _publish();
    return created;
  }

  Future<PlanStep> updatePlanStep(PlanStep step) async {
    final plan = _planForTaskMutation(_plans, step.planId);
    final oldSteps = _steps[step.planId] ?? const <PlanStep>[];
    final old = _requirePlanStep(oldSteps, step.id);
    if (!_editablePlanStep(old) ||
        old.createdAt != step.createdAt ||
        old.sequence != step.sequence ||
        old.status != step.status ||
        old.requiredSkipApproved != step.requiredSkipApproved ||
        old.relativeOffsetMinutes != step.relativeOffsetMinutes ||
        !_samePlanStepHistory(old, step) ||
        step.updatedAt == null ||
        !_monotonicTaskTime(old, step.updatedAt!)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final updated = old.edit(
      title: step.title,
      notes: step.notes,
      isRequired: step.isRequired,
      at: step.updatedAt!,
      priority: step.priority,
      deadline: step.deadline,
      clearDeadline: step.deadline == null,
    );
    final next = [
      for (final item in oldSteps) item.id == old.id ? updated : item,
    ];
    _validatePlanStepGraph(
      plan.id,
      next,
      _dependencies[plan.id] ?? const <PlanStepDependency>[],
    );
    _steps[plan.id] = List.unmodifiable(next);
    _publish();
    return updated;
  }

  Future<PlanStep> savePlanStepAndDependencies({
    required PlanStep step,
    required List<UuidV4> prerequisiteStepIds,
  }) async {
    final plan = _planForTaskMutation(_plans, step.planId);
    final oldSteps = _steps[step.planId] ?? const <PlanStep>[];
    final oldDependencies =
        _dependencies[step.planId] ?? const <PlanStepDependency>[];
    final existing = oldSteps.where((item) => item.id == step.id).firstOrNull;
    final List<PlanStep> nextSteps;
    final PlanStep saved;
    if (existing == null) {
      if (step.status != PlanStepStatus.pending ||
          step.createdAt == null ||
          step.updatedAt == null ||
          step.createdAt != step.updatedAt ||
          step.scheduleRevisions.isNotEmpty ||
          step.recordedActionId != null) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      final sequence = oldSteps.isEmpty
          ? 0
          : oldSteps
                    .map((item) => item.sequence)
                    .reduce((a, b) => a > b ? a : b) +
                1;
      saved = PlanStep(
        id: step.id,
        planId: step.planId,
        title: step.title,
        isRequired: step.isRequired,
        sequence: sequence,
        notes: step.notes,
        priority: step.priority,
        deadline: step.deadline,
        createdAt: step.createdAt,
        updatedAt: step.updatedAt,
      );
      nextSteps = [...oldSteps, saved];
    } else {
      if (!_editablePlanStep(existing) ||
          existing.createdAt != step.createdAt ||
          existing.sequence != step.sequence ||
          existing.status != step.status ||
          existing.requiredSkipApproved != step.requiredSkipApproved ||
          existing.relativeOffsetMinutes != step.relativeOffsetMinutes ||
          !_samePlanStepHistory(existing, step) ||
          step.updatedAt == null ||
          !_monotonicTaskTime(existing, step.updatedAt!)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      saved = existing.edit(
        title: step.title,
        notes: step.notes,
        isRequired: step.isRequired,
        at: step.updatedAt!,
        priority: step.priority,
        deadline: step.deadline,
        clearDeadline: step.deadline == null,
      );
      nextSteps = [
        for (final item in oldSteps)
          if (item.id == existing.id) saved else item,
      ];
    }
    final previousPrerequisites = oldDependencies
        .where((edge) => edge.dependentStepId == step.id)
        .map((edge) => edge.prerequisiteStepId)
        .toSet();
    final nextPrerequisites = prerequisiteStepIds.toSet();
    if (nextPrerequisites.length != prerequisiteStepIds.length) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final prerequisitesChanged =
        previousPrerequisites.length != nextPrerequisites.length ||
        !previousPrerequisites.containsAll(nextPrerequisites);
    if (existing != null &&
        prerequisitesChanged &&
        (existing.status != PlanStepStatus.pending ||
            existing.hasCompletionHistory ||
            existing.recordedActionId != null ||
            existing.scheduleRevisions.isNotEmpty)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final nextDependencies = [
      ...oldDependencies.where((edge) => edge.dependentStepId != step.id),
      for (final prerequisiteId in prerequisiteStepIds)
        PlanStepDependency(
          planId: step.planId,
          prerequisiteStepId: prerequisiteId,
          dependentStepId: step.id,
        ),
    ];
    _validatePlanStepGraph(plan.id, nextSteps, nextDependencies);
    _steps[step.planId] = List.unmodifiable(nextSteps);
    _dependencies[step.planId] = List.unmodifiable(nextDependencies);
    _publish();
    return saved;
  }

  Future<void> reorderPlanSteps({
    required UuidV4 planId,
    required List<UuidV4> orderedStepIds,
  }) async {
    _planForTaskMutation(_plans, planId);
    final steps = _steps[planId] ?? const <PlanStep>[];
    _validatePlanStepReorder(steps, orderedStepIds);
    final byId = {for (final step in steps) step.id: step};
    _steps[planId] = List.unmodifiable([
      for (var index = 0; index < orderedStepIds.length; index++)
        byId[orderedStepIds[index]]!.withSequence(index),
    ]);
    _publish();
  }

  Future<PlanStep> completePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) async {
    final plan = _planForTaskMutation(_plans, planId, allowActive: true);
    final steps = _steps[planId] ?? const <PlanStep>[];
    final old = _requirePlanStep(steps, stepId);
    if (!_monotonicTaskTime(old, at)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final edges = _dependencies[planId] ?? const <PlanStepDependency>[];
    if (!PlanDependencyGraph(
      planId,
      edges,
      steps: steps,
    ).canStart(stepId, steps)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final updated = old.complete(at: at);
    final next = [for (final item in steps) item.id == stepId ? updated : item];
    _validatePlanStepGraph(plan.id, next, edges);
    _steps[planId] = List.unmodifiable(next);
    _publish();
    return updated;
  }

  Future<PlanStep> startPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) async {
    _planForTaskMutation(_plans, planId, allowActive: true);
    final steps = _steps[planId] ?? const <PlanStep>[];
    final old = _requirePlanStep(steps, stepId);
    final edges = _dependencies[planId] ?? const <PlanStepDependency>[];
    if (old.status != PlanStepStatus.pending ||
        !_monotonicTaskTime(old, at) ||
        !PlanDependencyGraph(
          planId,
          edges,
          steps: steps,
        ).canStart(stepId, steps)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final updated = old.start(at: at);
    _steps[planId] = List.unmodifiable([
      for (final item in steps)
        if (item.id == stepId) updated else item,
    ]);
    _publish();
    return updated;
  }

  Future<PlanStep> reopenPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) async {
    final plan = _planForTaskMutation(_plans, planId, allowActive: true);
    final steps = _steps[planId] ?? const <PlanStep>[];
    final old = _requirePlanStep(steps, stepId);
    final edges = _dependencies[planId] ?? const <PlanStepDependency>[];
    if (plan.status == MomentPlanStatus.approved ||
        plan.status == MomentPlanStatus.completed ||
        plan.status == MomentPlanStatus.cancelled ||
        old.scheduleRevisions.isNotEmpty ||
        !_monotonicTaskTime(old, at) ||
        edges.any(
          (edge) =>
              edge.prerequisiteStepId == stepId &&
              steps.any(
                (item) =>
                    item.id == edge.dependentStepId &&
                    (item.status != PlanStepStatus.pending ||
                        item.hasCompletionHistory ||
                        item.recordedActionId != null ||
                        item.scheduleRevisions.isNotEmpty),
              ),
        )) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final updated = old.reopen(at: at);
    final next = [for (final item in steps) item.id == stepId ? updated : item];
    _validatePlanStepGraph(plan.id, next, edges);
    _steps[planId] = List.unmodifiable(next);
    _publish();
    return updated;
  }

  Future<void> deletePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
  }) async {
    final plan = _planForTaskMutation(_plans, planId);
    final steps = _steps[planId] ?? const <PlanStep>[];
    final old = _requirePlanStep(steps, stepId);
    final edges = _dependencies[planId] ?? const <PlanStepDependency>[];
    if (old.status != PlanStepStatus.pending ||
        old.hasCompletionHistory ||
        old.recordedActionId != null ||
        old.scheduleRevisions.isNotEmpty ||
        edges.any(
          (edge) =>
              edge.prerequisiteStepId == stepId ||
              edge.dependentStepId == stepId,
        )) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final next = steps.where((item) => item.id != stepId).toList();
    _validatePlanStepGraph(plan.id, next, edges);
    _steps[planId] = List.unmodifiable(next);
    _milestoneTaskAssociations[planId] = List.unmodifiable(
      (_milestoneTaskAssociations[planId] ?? const []).where(
        (item) => item.stepId != stepId,
      ),
    );
    _publish();
  }

  Future<Occasion?> findOccasion(UuidV4 id) async =>
      _occasions.where((occasion) => occasion.id == id).firstOrNull;
  Future<ReminderDefinition?> findReminder(UuidV4 id) async =>
      _reminders.where((reminder) => reminder.id == id).firstOrNull;
  Future<MessageReminder?> findMessageReminder(UuidV4 id) async =>
      _messageReminders.where((reminder) => reminder.id == id).firstOrNull;
  List<MessageReminder> messageRemindersForMessage(UuidV4 messageId) =>
      List.unmodifiable(
        _messageReminders.where((reminder) => reminder.messageId == messageId),
      );
  Future<ReminderOccurrence?> findOccurrence(UuidV4 id) async =>
      _occurrences.where((occurrence) => occurrence.id == id).firstOrNull;
  Future<ReminderOutcomeHistory?> findOutcomeHistory(UuidV4 id) async =>
      _outcomes[id];
  Future<CalendarSourceConfiguration?> findCalendarSource(UuidV4 id) async =>
      _calendarSources.where((source) => source.id == id).firstOrNull;

  Future<void> savePlanAggregate({
    required MomentPlan plan,
    required List<PlanStep> steps,
    required List<PlanStepDependency> dependencies,
  }) async {
    if (_planBudgets.containsKey(plan.id) &&
        plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if ((_milestones[plan.id]?.isNotEmpty ?? false) &&
        plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (plan.scheduleAnchor.kind == PlanAnchorKind.occasion &&
        !_occasions.any((item) => item.id == plan.scheduleAnchor.occasionId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    var nextSteps = [...steps];
    final oldSteps = _steps[plan.id] ?? const <PlanStep>[];
    for (final old in oldSteps) {
      final candidate = nextSteps
          .where((step) => step.id == old.id)
          .firstOrNull;
      if (candidate != null && !_samePlanStepAggregate(old, candidate)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (old.status == PlanStepStatus.completed && candidate == null) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
    }
    final oldDependencies = _dependencies[plan.id] ?? const [];
    final incomingIds = nextSteps.map((step) => step.id).toSet();
    for (final removed in oldSteps.where(
      (step) => !incomingIds.contains(step.id),
    )) {
      if (removed.status != PlanStepStatus.pending ||
          removed.hasCompletionHistory ||
          removed.recordedActionId != null ||
          removed.scheduleRevisions.isNotEmpty ||
          oldDependencies.any(
            (edge) =>
                edge.prerequisiteStepId == removed.id ||
                edge.dependentStepId == removed.id,
          )) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
    }
    final existing = _plans.where((item) => item.id == plan.id).firstOrNull;
    if (existing == null) {
      try {
        plan.validateForCreation();
      } on ArgumentError {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
    }
    try {
      PlanDependencyGraph(plan.id, dependencies, steps: nextSteps);
    } on ArgumentError {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (plan.status == MomentPlanStatus.completed &&
        nextSteps.any(
          (step) =>
              step.isRequired &&
              step.status != PlanStepStatus.completed &&
              !(step.status == PlanStepStatus.skipped &&
                  step.requiredSkipApproved),
        )) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (existing != null) _validatePlanTransition(existing, plan);
    if (existing != null &&
        (existing.status == MomentPlanStatus.approved ||
            existing.status == MomentPlanStatus.active) &&
        _planChanged(
          existing,
          plan,
          oldSteps,
          nextSteps,
          _dependencies[plan.id] ?? const [],
          dependencies,
        ) &&
        plan.status != MomentPlanStatus.reviewRequired) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (existing == null) {
      _plans.add(plan);
    } else {
      _plans[_plans.indexOf(existing)] = plan;
    }
    _steps[plan.id] = List.unmodifiable(nextSteps);
    _dependencies[plan.id] = List.unmodifiable(dependencies);
    final retainedStepIds = nextSteps.map((step) => step.id).toSet();
    _milestoneTaskAssociations[plan.id] = List.unmodifiable(
      (_milestoneTaskAssociations[plan.id] ?? const []).where(
        (association) => retainedStepIds.contains(association.stepId),
      ),
    );
    _publish();
  }

  Future<void> deletePlanAggregate(UuidV4 planId) async {
    final index = _plans.indexWhere((item) => item.id == planId);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    // Preparation records belong exclusively to the plan. Recorded actions
    // referenced by completed steps are independent and remain untouched.
    _plans.removeAt(index);
    _steps.remove(planId);
    _dependencies.remove(planId);
    _milestoneTaskAssociations.remove(planId);
    _planBudgets.remove(planId);
    _planExpenses.remove(planId);
    _planInspirations.remove(planId);
    for (final milestone
        in _milestones.remove(planId) ?? const <PlanMilestone>[]) {
      _milestoneEvents.remove(milestone.id);
    }
    _publish();
  }

  Future<void> saveOccasion(Occasion occasion) async {
    final existing = _occasions
        .where((item) => item.id == occasion.id)
        .firstOrNull;
    final changed = existing != null && !_sameOccasion(existing, occasion);
    if (existing == null) {
      _occasions.add(occasion);
    } else {
      _occasions[_occasions.indexOf(existing)] = occasion;
    }
    if (changed) {
      for (var index = 0; index < _plans.length; index++) {
        final plan = _plans[index];
        if (plan.scheduleAnchor.occasionId == occasion.id &&
            (plan.status == MomentPlanStatus.approved ||
                plan.status == MomentPlanStatus.active)) {
          _plans[index] = plan.requireReviewForMaterialChange();
        }
      }
    }
    _publish();
  }

  Future<void> deleteOccasion(UuidV4 id, {required UtcInstant at}) async {
    final linkedPlan = _plans.any(
      (plan) => plan.scheduleAnchor.occasionId == id,
    );
    final linkedReminder = _reminders.any(
      (reminder) =>
          reminder.trigger is EventReminderTrigger &&
          (reminder.trigger as EventReminderTrigger).occasionId == id,
    );
    if (linkedPlan || linkedReminder) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!_occasions.any((occasion) => occasion.id == id)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    for (var index = 0; index < _messageReminders.length; index++) {
      final reminder = _messageReminders[index];
      if (reminder.occasionId == id && reminder.isPending) {
        _messageReminders[index] = reminder.suspend(at);
      }
    }
    _occasions.removeWhere((occasion) => occasion.id == id);
    _publish();
  }

  Future<void> saveReminder(ReminderDefinition reminder) async {
    final index = _reminders.indexWhere((item) => item.id == reminder.id);
    if (index < 0) {
      _reminders.add(reminder);
    } else {
      final old = _reminders[index];
      if (reminder.modifiedAt.compareTo(old.modifiedAt) < 0) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      _reminders[index] = ReminderDefinition(
        id: reminder.id,
        title: reminder.title,
        trigger: reminder.trigger,
        recurrence: reminder.recurrence,
        enabled: reminder.enabled,
        createdAt: old.createdAt,
        modifiedAt: reminder.modifiedAt,
      );
    }
    _publish();
  }

  Future<void> saveMessageReminder(
    MessageReminder reminder, {
    required UtcInstant now,
    required TimeZoneId currentTimeZone,
  }) async {
    _validateMessageReminderSchedule(reminder, now, currentTimeZone);
    final index = _messageReminders.indexWhere(
      (item) => item.id == reminder.id,
    );
    if (index < 0) {
      _messageReminders.add(reminder);
    } else {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    _publish();
  }

  Future<void> updateMessageReminder(
    MessageReminder reminder, {
    required UtcInstant now,
    required TimeZoneId currentTimeZone,
  }) async {
    final index = _messageReminders.indexWhere(
      (item) => item.id == reminder.id,
    );
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final old = _messageReminders[index];
    if (reminder.modifiedAt.compareTo(old.modifiedAt) < 0 ||
        reminder.messageId != old.messageId ||
        reminder.createdAt != old.createdAt) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (reminder.status == MessageReminderStatus.active) {
      _validateMessageReminderSchedule(reminder, now, currentTimeZone);
    }
    await _replaceMessageReminder(reminder, index);
  }

  Future<void> _replaceMessageReminder(
    MessageReminder reminder,
    int index,
  ) async {
    _messageReminders[index] = reminder;
    _publish();
  }

  void _validateMessageReminderSchedule(
    MessageReminder reminder,
    UtcInstant now,
    TimeZoneId currentTimeZone,
  ) {
    if (reminder.status != MessageReminderStatus.active) return;
    if (reminder.timeZoneId.value != currentTimeZone.value) {
      throw const RepositoryFailure(
        RepositoryFailureCode.temporarilyUnavailable,
      );
    }
    final occasion = reminder.occasionId == null
        ? null
        : _occasions
              .where((item) => item.id == reminder.occasionId)
              .firstOrNull;
    if (reminder.occasionId != null && occasion == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final date = reminder.resolveDate(occasion?.date);
    final target = DateTime(
      date.year,
      date.month,
      date.day,
      reminder.time.hour,
      reminder.time.minute,
    );
    if (!target.isAfter(now.toDateTime().toLocal())) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
  }

  Future<void> cancelMessageReminders(UuidV4 messageId, UtcInstant at) async {
    for (var index = 0; index < _messageReminders.length; index++) {
      final reminder = _messageReminders[index];
      if (reminder.messageId == messageId && reminder.isPending) {
        _messageReminders[index] = reminder.cancel(at);
      }
    }
    _publish();
  }

  Future<void> completeMessageReminders(UuidV4 messageId, UtcInstant at) async {
    for (var index = 0; index < _messageReminders.length; index++) {
      final reminder = _messageReminders[index];
      if (reminder.messageId == messageId && reminder.isPending) {
        _messageReminders[index] = reminder.complete(at);
      }
    }
    _publish();
  }

  Future<void> suspendMessageRemindersForOccasion(
    UuidV4 occasionId,
    UtcInstant at,
  ) async {
    for (var index = 0; index < _messageReminders.length; index++) {
      final reminder = _messageReminders[index];
      if (reminder.occasionId == occasionId && reminder.isPending) {
        _messageReminders[index] = reminder.suspend(at);
      }
    }
    _publish();
  }

  Future<void> disableReminder(UuidV4 id) async {
    final index = _reminders.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final item = _reminders[index];
    final disabled = ReminderDefinition(
      id: item.id,
      title: item.title,
      trigger: item.trigger,
      recurrence: item.recurrence,
      createdAt: item.createdAt,
      modifiedAt: item.modifiedAt,
      enabled: false,
    );
    _reminders[index] = disabled;
    _publish();
  }

  Future<void> appendOccurrence(ReminderOccurrence occurrence) async {
    if (!_reminders.any((item) => item.id == occurrence.reminderId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (_occurrences.any(
      (item) =>
          item.id == occurrence.id ||
          item.logicalIdentity == occurrence.logicalIdentity,
    )) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    _occurrences.add(occurrence);
    _publish();
  }

  ReminderOccurrenceReconciliationResult reconcileOccurrenceWindow({
    required LocalDate startInclusive,
    required LocalDate endInclusive,
    required bool cycleConsentGranted,
  }) {
    final plan = planReminderOccurrenceReconciliation(
      definitions: _reminders,
      occasions: _occasions,
      existing: _occurrences,
      startInclusive: startInclusive,
      endInclusive: endInclusive,
      cycleConsentGranted: cycleConsentGranted,
      outcomeOccurrenceIds: _outcomes.keys,
    );
    final reactivated = <ReminderOccurrence>[];
    for (final occurrence in plan.reactivations) {
      final value = occurrence.reactivatePending();
      _occurrences[_occurrences.indexWhere((item) => item.id == value.id)] =
          value;
      reactivated.add(value);
    }
    final cancelled = <ReminderOccurrence>[];
    for (final occurrence in plan.cancellations) {
      final value = occurrence.transitionDeliveryTo(
        ReminderDeliveryState.cancelled,
      );
      _occurrences[_occurrences.indexWhere((item) => item.id == value.id)] =
          value;
      cancelled.add(value);
    }
    final created = <ReminderOccurrence>[];
    for (final candidate in plan.additions) {
      final value = ReminderOccurrence(
        id: _uuidGenerator.next(),
        reminderId: candidate.reminderId,
        recurrenceDate: candidate.recurrenceDate,
        stageId: candidate.stageId,
      );
      _occurrences.add(value);
      created.add(value);
    }
    if (created.isNotEmpty || reactivated.isNotEmpty || cancelled.isNotEmpty) {
      _publish();
    }
    return ReminderOccurrenceReconciliationResult(
      created: created,
      reactivated: reactivated,
      cancelled: cancelled,
    );
  }

  Future<void> updateOccurrence(ReminderOccurrence occurrence) async {
    final index = _occurrences.indexWhere((item) => item.id == occurrence.id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (_occurrences[index].logicalIdentity != occurrence.logicalIdentity) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final old = _occurrences[index];
    if (old.notificationId != null &&
        old.notificationId != occurrence.notificationId) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (old.deliveryState != occurrence.deliveryState) {
      try {
        old.transitionDeliveryTo(occurrence.deliveryState);
      } on StateError {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
    }
    _occurrences[index] = occurrence;
    _publish();
  }

  Future<void> appendOutcome(ReminderOutcomeRevision revision) async {
    if (!_occurrences.any((item) => item.id == revision.occurrenceId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final existing = _outcomes[revision.occurrenceId];
    try {
      _outcomes[revision.occurrenceId] = existing == null
          ? ReminderOutcomeHistory([revision])
          : existing.appendCorrection(revision);
    } on ArgumentError {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    _publish();
  }

  Future<void> deleteReminderAndHistory(UuidV4 reminderId) async {
    final index = _reminders.indexWhere((item) => item.id == reminderId);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _reminders.removeAt(index);
    final occurrenceIds = _occurrences
        .where((item) => item.reminderId == reminderId)
        .map((item) => item.id)
        .toSet();
    _occurrences.removeWhere((item) => item.reminderId == reminderId);
    for (final id in occurrenceIds) {
      _outcomes.remove(id);
    }
    _publish();
  }

  void saveAvailabilityRule(AvailabilityRule value) => _updateAvailability(
    rules: _replace(_availability.rules, value, (item) => item.id),
  );
  void deleteAvailabilityRule(UuidV4 id) => _updateAvailability(
    rules: _availability.rules.where((item) => item.id != id),
  );
  void saveAvailabilityException(AvailabilityException value) =>
      _updateAvailability(
        exceptions: _replace(
          _availability.exceptions,
          value,
          (item) => item.id,
        ),
      );
  void deleteAvailabilityException(UuidV4 id) => _updateAvailability(
    exceptions: _availability.exceptions.where((item) => item.id != id),
  );
  void saveCommitment(KnownCommitment value) => _updateAvailability(
    commitments: _replace(_availability.commitments, value, (item) => item.id),
  );
  void deleteCommitment(UuidV4 id) => _updateAvailability(
    commitments: _availability.commitments.where((item) => item.id != id),
  );

  void _updateAvailability({
    Iterable<AvailabilityRule>? rules,
    Iterable<AvailabilityException>? exceptions,
    Iterable<KnownCommitment>? commitments,
  }) {
    _availability = AvailabilityRepositorySnapshot(
      rules: rules ?? _availability.rules,
      exceptions: exceptions ?? _availability.exceptions,
      commitments: commitments ?? _availability.commitments,
    );
    _publish();
  }

  Future<void> saveCalendarSource(CalendarSourceConfiguration source) async {
    final duplicate = _calendarSources.any(
      (item) =>
          item.id != source.id &&
          item.providerScopedIdentity == source.providerScopedIdentity,
    );
    if (duplicate) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final index = _calendarSources.indexWhere((item) => item.id == source.id);
    if (index < 0) {
      _calendarSources.add(source);
    } else {
      _calendarSources[index] = source;
    }
    _publish();
  }

  Future<void> setCalendarSourceEnabled(UuidV4 id, bool enabled) async {
    final index = _calendarSources.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _calendarSources[index] = _calendarSources[index].setEnabled(enabled);
    _publish();
  }

  Future<void> removeCalendarSource(UuidV4 id) async {
    final index = _calendarSources.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _calendarSources[index] = _calendarSources[index].markRemoved();
    _publish();
  }

  Stream<T> _watch<T>(T Function() snapshot) => Stream.multi((output) {
    void publish() => output.add(snapshot());
    _listeners.add(publish);
    output.onCancel = () => _listeners.remove(publish);
    publish();
  });

  void _publish() {
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }
}

bool _planChanged(
  MomentPlan oldPlan,
  MomentPlan nextPlan,
  List<PlanStep> oldSteps,
  List<PlanStep> nextSteps,
  List<PlanStepDependency> oldDependencies,
  List<PlanStepDependency> nextDependencies,
) {
  final planContentChanged =
      oldPlan.title != nextPlan.title ||
      oldPlan.description != nextPlan.description ||
      !_sameAnchor(oldPlan.scheduleAnchor, nextPlan.scheduleAnchor);
  final oldById = {for (final step in oldSteps) step.id: step};
  final nextById = {for (final step in nextSteps) step.id: step};
  final stepsChanged =
      oldById.length != nextById.length ||
      oldById.entries.any((entry) {
        final next = nextById[entry.key];
        return next == null || !_sameStep(entry.value, next);
      });
  final oldDependencySet = oldDependencies.toSet();
  final nextDependencySet = nextDependencies.toSet();
  final dependenciesChanged =
      oldDependencySet.length != nextDependencySet.length ||
      !oldDependencySet.containsAll(nextDependencySet);
  return planContentChanged || stepsChanged || dependenciesChanged;
}

bool _sameAnchor(PlanScheduleAnchor a, PlanScheduleAnchor b) =>
    a.kind == b.kind &&
    a.date == b.date &&
    a.time == b.time &&
    a.timeZoneId == b.timeZoneId &&
    a.occasionId == b.occasionId;

void _validatePlanTransition(MomentPlan old, MomentPlan next) {
  if (old.status == next.status) return;
  final allowed = switch (old.status) {
    MomentPlanStatus.draft => {
      MomentPlanStatus.planned,
      MomentPlanStatus.proposed,
      MomentPlanStatus.awaitingApproval,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.proposed => {
      MomentPlanStatus.awaitingApproval,
      MomentPlanStatus.approved,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.awaitingApproval => {
      MomentPlanStatus.approved,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.approved => {
      MomentPlanStatus.active,
      MomentPlanStatus.reviewRequired,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.active => {
      MomentPlanStatus.reviewRequired,
      MomentPlanStatus.completed,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.reviewRequired => {
      MomentPlanStatus.approved,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.planned => {
      MomentPlanStatus.active,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.completed ||
    MomentPlanStatus.cancelled => {MomentPlanStatus.planned},
  };
  if (!allowed.contains(next.status)) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

bool _sameOccasion(Occasion a, Occasion b) =>
    a.id == b.id &&
    a.title == b.title &&
    a.date == b.date &&
    a.time == b.time &&
    a.timeZoneId == b.timeZoneId &&
    a.origin == b.origin &&
    a.externalReference?.sourceId == b.externalReference?.sourceId &&
    a.externalReference?.stableKey == b.externalReference?.stableKey;

bool _sameStep(PlanStep a, PlanStep b, {bool includeLifecycle = false}) {
  final sameContent =
      a.id == b.id &&
      a.planId == b.planId &&
      a.title == b.title &&
      a.isRequired == b.isRequired &&
      a.sequence == b.sequence &&
      a.relativeOffsetMinutes == b.relativeOffsetMinutes &&
      a.notes == b.notes &&
      a.priority == b.priority &&
      a.deadline == b.deadline &&
      a.createdAt == b.createdAt &&
      _sameScheduleRevisions(a.scheduleRevisions, b.scheduleRevisions);
  if (!includeLifecycle) return sameContent;
  return sameContent &&
      a.status == b.status &&
      a.requiredSkipApproved == b.requiredSkipApproved &&
      a.recordedActionId == b.recordedActionId &&
      a.hasCompletionHistory == b.hasCompletionHistory;
}

bool _samePlanStepAggregate(PlanStep left, PlanStep right) =>
    left.updatedAt == right.updatedAt &&
    _sameStep(left, right, includeLifecycle: true);

MomentPlan _planForTaskMutation(
  List<MomentPlan> plans,
  UuidV4 planId, {
  bool allowActive = false,
}) {
  final plan = plans.where((item) => item.id == planId).firstOrNull;
  if (plan == null) {
    throw const RepositoryFailure(RepositoryFailureCode.notFound);
  }
  if (plan.status == MomentPlanStatus.completed ||
      plan.status == MomentPlanStatus.cancelled ||
      plan.status == MomentPlanStatus.proposed ||
      plan.status == MomentPlanStatus.awaitingApproval ||
      (!allowActive &&
          (plan.status == MomentPlanStatus.approved ||
              plan.status == MomentPlanStatus.active))) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  return plan;
}

MomentPlan _planForMilestoneMutation(
  List<MomentPlan> plans,
  UuidV4 planId, {
  bool allowActive = false,
}) {
  final plan = _planForTaskMutation(plans, planId, allowActive: allowActive);
  if (plan.planType != PlanType.special) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  return plan;
}

PlanMilestone _requirePlanMilestone(List<PlanMilestone>? values, UuidV4 id) {
  final matches = values?.where((item) => item.id == id).toList() ?? const [];
  if (matches.length != 1) {
    throw const RepositoryFailure(RepositoryFailureCode.notFound);
  }
  return matches.single;
}

void _validateMilestoneHistory(
  PlanMilestone milestone,
  List<PlanMilestoneEvent> events,
) {
  var status = PlanMilestoneStatus.upcoming;
  var sequence = 0;
  UtcInstant? lastTime;
  for (final event in events) {
    if (event.milestoneId != milestone.id ||
        event.sequence != ++sequence ||
        (lastTime != null && event.occurredAt.compareTo(lastTime) < 0)) {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
    final expectedType = status == PlanMilestoneStatus.upcoming
        ? PlanMilestoneEventType.reached
        : PlanMilestoneEventType.reopened;
    if (event.type != expectedType) {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
    status = event.type == PlanMilestoneEventType.reached
        ? PlanMilestoneStatus.reached
        : PlanMilestoneStatus.upcoming;
    lastTime = event.occurredAt;
  }
  if (milestone.status != status ||
      (lastTime != null && milestone.updatedAt.compareTo(lastTime) < 0)) {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  }
}

int _compareMilestones(PlanMilestone a, PlanMilestone b) {
  final target = a.targetDate == null
      ? (b.targetDate == null ? 0 : 1)
      : (b.targetDate == null ? -1 : a.targetDate!.compareTo(b.targetDate!));
  if (target != 0) return target;
  final name = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return name != 0 ? name : a.id.value.compareTo(b.id.value);
}

int _compareMilestoneTaskAssociation(
  PlanMilestoneTaskAssociation a,
  PlanMilestoneTaskAssociation b,
) {
  final milestone = a.milestoneId.value.compareTo(b.milestoneId.value);
  return milestone != 0 ? milestone : a.stepId.value.compareTo(b.stepId.value);
}

bool _sameMilestoneTaskAssociationSet(
  Iterable<PlanMilestoneTaskAssociation> a,
  Iterable<PlanMilestoneTaskAssociation> b,
) {
  final left = [...a]..sort(_compareMilestoneTaskAssociation);
  final right = [...b]..sort(_compareMilestoneTaskAssociation);
  return left.length == right.length &&
      left.asMap().entries.every((entry) => entry.value == right[entry.key]);
}

PlanStep _requirePlanStep(List<PlanStep> steps, UuidV4 stepId) {
  final matches = steps.where((item) => item.id == stepId).toList();
  if (matches.length != 1) {
    throw const RepositoryFailure(RepositoryFailureCode.notFound);
  }
  return matches.single;
}

void _validatePlanStepReorder(List<PlanStep> current, List<UuidV4> requested) {
  if (requested.length != current.length ||
      requested.toSet().length != requested.length ||
      !requested.toSet().containsAll(current.map((step) => step.id))) {
    throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
  }
}

void _validatePlanStepGraph(
  UuidV4 planId,
  List<PlanStep> steps,
  List<PlanStepDependency> dependencies,
) {
  try {
    PlanDependencyGraph(planId, dependencies, steps: steps);
  } on ArgumentError {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

bool _editablePlanStep(PlanStep step) =>
    step.status == PlanStepStatus.pending ||
    step.status == PlanStepStatus.inProgress;

bool _monotonicTaskTime(PlanStep step, UtcInstant at) =>
    (step.createdAt == null || at.compareTo(step.createdAt!) >= 0) &&
    (step.updatedAt == null || at.compareTo(step.updatedAt!) >= 0);

bool _samePlanStepHistory(PlanStep left, PlanStep right) {
  if (left.recordedActionId != right.recordedActionId ||
      left.hasCompletionHistory != right.hasCompletionHistory ||
      left.scheduleRevisions.length != right.scheduleRevisions.length) {
    return false;
  }
  for (var index = 0; index < left.scheduleRevisions.length; index++) {
    final a = left.scheduleRevisions[index];
    final b = right.scheduleRevisions[index];
    if (a.id != b.id ||
        a.planId != b.planId ||
        a.stepId != b.stepId ||
        a.sequence != b.sequence ||
        a.date != b.date ||
        a.time != b.time ||
        a.timeZoneId != b.timeZoneId ||
        a.createdAt != b.createdAt ||
        a.reason != b.reason) {
      return false;
    }
  }
  return true;
}

bool _sameScheduleRevisions(
  List<PlanStepScheduleRevision> a,
  List<PlanStepScheduleRevision> b,
) {
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index++) {
    final left = a[index];
    final right = b[index];
    if (left.id != right.id ||
        left.planId != right.planId ||
        left.stepId != right.stepId ||
        left.sequence != right.sequence ||
        left.date != right.date ||
        left.time != right.time ||
        left.timeZoneId != right.timeZoneId ||
        left.createdAt != right.createdAt ||
        left.reason != right.reason) {
      return false;
    }
  }
  return true;
}

List<T> _replace<T, I>(Iterable<T> values, T next, I Function(T) id) => [
  for (final value in values)
    if (id(value) != id(next)) value,
  next,
];

MomentPlan _budgetMutationPlan(List<MomentPlan> plans, UuidV4 planId) {
  final plan = plans.where((item) => item.id == planId).firstOrNull;
  if (plan == null) {
    throw const RepositoryFailure(RepositoryFailureCode.notFound);
  }
  if (plan.planType != PlanType.special ||
      plan.status == MomentPlanStatus.proposed ||
      plan.status == MomentPlanStatus.awaitingApproval ||
      plan.status == MomentPlanStatus.approved ||
      plan.status == MomentPlanStatus.completed ||
      plan.status == MomentPlanStatus.cancelled) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  return plan;
}
