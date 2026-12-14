import 'value_types.dart';
import 'recorded_actions.dart';

/// Reference to one external event occurrence; event details are not copied
/// into Together's planning domain.
final class CalendarEventOccurrenceReference {
  CalendarEventOccurrenceReference({
    required this.sourceId,
    required String providerId,
    required String accountScope,
    required String calendarId,
    required String eventId,
    required String occurrenceKey,
  }) : providerId = _required(providerId, 'providerId'),
       accountScope = _required(accountScope, 'accountScope'),
       calendarId = _required(calendarId, 'calendarId'),
       eventId = _required(eventId, 'eventId'),
       occurrenceKey = _required(occurrenceKey, 'occurrenceKey');

  final UuidV4 sourceId;
  final String providerId;
  final String accountScope;
  final String calendarId;
  final String eventId;
  final String occurrenceKey;

  String get stableKey =>
      '$providerId|$accountScope|$calendarId|$eventId|$occurrenceKey';
}

enum OccasionOrigin { manuallyCreated, externalCalendar }

/// User-created occasion or a lightweight association to a read-only Android
/// calendar occurrence. Display names are not identity.
final class Occasion {
  Occasion({
    required this.id,
    required String title,
    required this.date,
    this.time,
    this.timeZoneId,
    this.externalReference,
    this.origin = OccasionOrigin.manuallyCreated,
  }) : title = _required(title, 'title') {
    if ((time == null) != (timeZoneId == null)) {
      throw ArgumentError('Timed occasions require both time and timezone.');
    }
    if ((origin == OccasionOrigin.externalCalendar) !=
        (externalReference != null)) {
      throw ArgumentError(
        'External occasions require exactly one event reference.',
      );
    }
  }

  final UuidV4 id;
  final String title;
  final LocalDate date;
  final LocalTime? time;
  final TimeZoneId? timeZoneId;
  final CalendarEventOccurrenceReference? externalReference;
  final OccasionOrigin origin;
}

enum PlanAnchorKind { standalone, occasion }

/// The user-selected organization type for a plan.
///
/// This remains nullable on [MomentPlan] so records written before type
/// classification can stay explicitly unclassified instead of being guessed.
enum PlanType {
  simple('simple'),
  special('special');

  const PlanType(this.code);

  final String code;

  static PlanType? tryParse(String? code) => switch (code) {
    'simple' => PlanType.simple,
    'special' => PlanType.special,
    null => null,
    _ => throw FormatException('Unknown plan type code: $code.'),
  };
}

/// Structured subtype for Special Plans. The nullable value on [MomentPlan]
/// keeps older, unclassified Special Plans intact.
enum SpecialPlanCategory {
  celebration('celebration'),
  anniversary('anniversary'),
  birthday('birthday'),
  trip('trip'),
  surprise('surprise'),
  other('other');

  const SpecialPlanCategory(this.code);

  final String code;

  static SpecialPlanCategory? tryParse(String? code) => switch (code) {
    'celebration' => SpecialPlanCategory.celebration,
    'anniversary' => SpecialPlanCategory.anniversary,
    'birthday' => SpecialPlanCategory.birthday,
    'trip' => SpecialPlanCategory.trip,
    'surprise' => SpecialPlanCategory.surprise,
    'other' => SpecialPlanCategory.other,
    null => null,
    _ => throw FormatException('Unknown Special Plan category code: $code.'),
  };
}

final class PlanScheduleAnchor {
  PlanScheduleAnchor._({
    required this.kind,
    this.date,
    this.time,
    this.timeZoneId,
    this.occasionId,
  });

  factory PlanScheduleAnchor.standalone({
    LocalDate? date,
    LocalTime? time,
    TimeZoneId? timeZoneId,
  }) {
    if ((time == null) != (timeZoneId == null)) {
      throw ArgumentError('Timed anchors require both time and timezone.');
    }
    if (time != null && date == null) {
      throw ArgumentError('Timed standalone anchors require a date.');
    }
    return PlanScheduleAnchor._(
      kind: PlanAnchorKind.standalone,
      date: date,
      time: time,
      timeZoneId: timeZoneId,
    );
  }

  factory PlanScheduleAnchor.occasion(UuidV4 occasionId) =>
      PlanScheduleAnchor._(
        kind: PlanAnchorKind.occasion,
        occasionId: occasionId,
      );

  final PlanAnchorKind kind;
  final LocalDate? date;
  final LocalTime? time;
  final TimeZoneId? timeZoneId;
  final UuidV4? occasionId;
}

enum MomentPlanStatus {
  draft,
  planned,
  proposed,
  awaitingApproval,
  approved,
  active,
  reviewRequired,
  completed,
  cancelled,
}

enum PlanMilestoneStatus {
  upcoming('upcoming'),
  reached('reached');

  const PlanMilestoneStatus(this.code);
  final String code;

  static PlanMilestoneStatus parse(String code) => switch (code) {
    'upcoming' => PlanMilestoneStatus.upcoming,
    'reached' => PlanMilestoneStatus.reached,
    _ => throw FormatException('Unknown milestone status code: $code.'),
  };
}

enum PlanMilestoneEventType {
  reached('reached'),
  reopened('reopened');

  const PlanMilestoneEventType(this.code);
  final String code;

  static PlanMilestoneEventType parse(String code) => switch (code) {
    'reached' => PlanMilestoneEventType.reached,
    'reopened' => PlanMilestoneEventType.reopened,
    _ => throw FormatException('Unknown milestone event code: $code.'),
  };
}

/// A milestone is independently owned by a Special Plan, not a preparation
/// task. Reaching is always explicit; target dates never change its status.
final class PlanMilestone {
  static const serializationVersion = 1;

  PlanMilestone({
    required this.id,
    required this.planId,
    required String name,
    required this.targetDate,
    required String? notes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  }) : name = _required(name, 'name'),
       notes = _optional(notes) {
    if (updatedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Milestone update cannot predate creation.');
    }
  }

  final UuidV4 id;
  final UuidV4 planId;
  final String name;
  final LocalDate? targetDate;
  final String? notes;
  final PlanMilestoneStatus status;
  final UtcInstant createdAt;
  final UtcInstant updatedAt;

  PlanMilestone edit({
    required String name,
    required LocalDate? targetDate,
    required String? notes,
    required UtcInstant at,
  }) {
    if (at.compareTo(updatedAt) < 0) {
      throw ArgumentError('Milestone update time must be monotonic.');
    }
    return PlanMilestone(
      id: id,
      planId: planId,
      name: name,
      targetDate: targetDate,
      notes: notes,
      status: status,
      createdAt: createdAt,
      updatedAt: at,
    );
  }
}

/// Append-only explicit lifecycle evidence. Sequence disambiguates events at
/// the same timestamp and is assigned atomically by PlanningRepository.
final class PlanMilestoneEvent {
  PlanMilestoneEvent({
    required this.id,
    required this.milestoneId,
    required this.sequence,
    required this.type,
    required this.occurredAt,
  }) {
    if (sequence < 1) throw ArgumentError.value(sequence, 'sequence');
  }

  final UuidV4 id;
  final UuidV4 milestoneId;
  final int sequence;
  final PlanMilestoneEventType type;
  final UtcInstant occurredAt;
}

/// Canonical many-to-many link between a Special Plan milestone and one of
/// that plan's preparation tasks. This relationship is independent of task
/// prerequisite dependencies and stores no copied task or milestone data.
final class PlanMilestoneTaskAssociation {
  static const serializationVersion = 1;

  const PlanMilestoneTaskAssociation({
    required this.planId,
    required this.milestoneId,
    required this.stepId,
  });

  final UuidV4 planId;
  final UuidV4 milestoneId;
  final UuidV4 stepId;

  @override
  bool operator ==(Object other) =>
      other is PlanMilestoneTaskAssociation &&
      other.planId == planId &&
      other.milestoneId == milestoneId &&
      other.stepId == stepId;

  @override
  int get hashCode => Object.hash(planId, milestoneId, stepId);
}

final class MomentPlan {
  static const serializationVersion = 2;

  MomentPlan({
    required this.id,
    required String title,
    required this.scheduleAnchor,
    required this.planType,
    required this.createdAt,
    required this.modifiedAt,
    String? description,
    this.status = MomentPlanStatus.draft,
    this.approvedAt,
    this.completedAt,
    this.specialPlanCategory,
    bool allowLegacyUnclassifiedSpecialPlan = false,
  }) : title = _required(title, 'title'),
       description = _optional(description) {
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Plan modification cannot predate creation.');
    }
    if (scheduleAnchor.kind == PlanAnchorKind.occasion &&
        scheduleAnchor.occasionId == null) {
      throw ArgumentError('Occasion anchor requires an occasion ID.');
    }
    if (status == MomentPlanStatus.approved && approvedAt == null) {
      throw ArgumentError('Approved plans require approval metadata.');
    }
    if (specialPlanCategory != null && planType != PlanType.special) {
      throw ArgumentError(
        'Only Special Plans may have a Special Plan category.',
      );
    }
    if (planType == PlanType.special &&
        specialPlanCategory == null &&
        !allowLegacyUnclassifiedSpecialPlan) {
      throw ArgumentError('New Special Plans require a category.');
    }
  }

  final UuidV4 id;
  final String title;
  final String? description;
  final PlanScheduleAnchor scheduleAnchor;
  final PlanType? planType;
  final SpecialPlanCategory? specialPlanCategory;
  final MomentPlanStatus status;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;
  final UtcInstant? approvedAt;
  final UtcInstant? completedAt;

  MomentPlan approve({required UtcInstant at}) {
    if (status != MomentPlanStatus.awaitingApproval &&
        status != MomentPlanStatus.proposed &&
        status != MomentPlanStatus.reviewRequired) {
      throw StateError('Only proposed plans can be approved.');
    }
    return _copy(
      status: MomentPlanStatus.approved,
      approvalTimestamp: at,
      modifiedAt: at,
    );
  }

  MomentPlan plan({required UtcInstant at}) {
    if (status != MomentPlanStatus.draft) {
      throw StateError('Only draft plans can be planned directly.');
    }
    return _copy(status: MomentPlanStatus.planned, modifiedAt: at);
  }

  MomentPlan activate({required UtcInstant at}) {
    if (status != MomentPlanStatus.planned &&
        status != MomentPlanStatus.approved) {
      throw StateError('A plan must be planned or approved before activation.');
    }
    return _copy(status: MomentPlanStatus.active, modifiedAt: at);
  }

  MomentPlan requireReviewForMaterialChange({UtcInstant? at}) {
    if (status != MomentPlanStatus.approved &&
        status != MomentPlanStatus.active) {
      return this;
    }
    return _copy(
      status: MomentPlanStatus.reviewRequired,
      modifiedAt: at ?? modifiedAt,
    );
  }

  MomentPlan reviseMaterially({
    String? title,
    String? description,
    bool clearDescription = false,
    PlanScheduleAnchor? scheduleAnchor,
    PlanType? planType,
    SpecialPlanCategory? specialPlanCategory,
    bool clearSpecialPlanCategory = false,
    required UtcInstant modifiedAt,
  }) {
    if (status == MomentPlanStatus.completed ||
        status == MomentPlanStatus.cancelled) {
      throw StateError('A terminal plan cannot be materially revised.');
    }
    return MomentPlan(
      id: id,
      title: _required(title ?? this.title, 'title'),
      description: clearDescription ? null : description ?? this.description,
      scheduleAnchor: scheduleAnchor ?? this.scheduleAnchor,
      planType: planType ?? this.planType,
      specialPlanCategory: (planType ?? this.planType) == PlanType.special
          ? clearSpecialPlanCategory
                ? null
                : specialPlanCategory ?? this.specialPlanCategory
          : null,
      allowLegacyUnclassifiedSpecialPlan:
          (planType ?? this.planType) == PlanType.special &&
          this.planType == PlanType.special &&
          this.specialPlanCategory == null &&
          (clearSpecialPlanCategory ||
              (specialPlanCategory ?? this.specialPlanCategory) == null),
      status:
          status == MomentPlanStatus.approved ||
              status == MomentPlanStatus.active
          ? MomentPlanStatus.reviewRequired
          : status,
      createdAt: createdAt,
      modifiedAt: modifiedAt,
      approvedAt: approvedAt,
      completedAt: completedAt,
    );
  }

  /// Checks creation-only requirements while allowing legacy unclassified
  /// Special Plans to remain readable and editable.
  void validateForCreation() {
    if (planType == PlanType.special && specialPlanCategory == null) {
      throw ArgumentError('New Special Plans require a category.');
    }
    if (status == MomentPlanStatus.completed ||
        status == MomentPlanStatus.cancelled) {
      throw ArgumentError('New plans cannot begin in a terminal state.');
    }
  }

  MomentPlan complete({
    required UtcInstant at,
    required PlanDependencyGraph stepGraph,
  }) {
    if (status != MomentPlanStatus.active) {
      throw StateError('Only active plans can complete.');
    }
    if (stepGraph.planId != id) {
      throw ArgumentError('Plan completion received another plan graph.');
    }
    if (stepGraph.steps.any(
      (step) =>
          step.isRequired &&
          step.status != PlanStepStatus.completed &&
          !(step.status == PlanStepStatus.skipped && step.requiredSkipApproved),
    )) {
      throw StateError('All required steps must be completed first.');
    }
    return _copy(
      status: MomentPlanStatus.completed,
      modifiedAt: at,
      completionTimestamp: at,
    );
  }

  MomentPlan cancel({required UtcInstant at}) {
    if (status == MomentPlanStatus.completed ||
        status == MomentPlanStatus.cancelled) {
      throw StateError('A terminal plan cannot transition again.');
    }
    return _copy(status: MomentPlanStatus.cancelled, modifiedAt: at);
  }

  MomentPlan reopen({required UtcInstant at}) {
    if (status != MomentPlanStatus.completed &&
        status != MomentPlanStatus.cancelled) {
      throw StateError('Only completed or cancelled plans can be reopened.');
    }
    return MomentPlan(
      id: id,
      title: title,
      description: description,
      scheduleAnchor: scheduleAnchor,
      planType: planType,
      specialPlanCategory: specialPlanCategory,
      allowLegacyUnclassifiedSpecialPlan:
          planType == PlanType.special && specialPlanCategory == null,
      status: MomentPlanStatus.planned,
      createdAt: createdAt,
      modifiedAt: at,
      // Reopening starts a new lifecycle; prior completion is no longer the
      // current completion timestamp. Step identity/history is untouched.
      approvedAt: approvedAt,
    );
  }

  MomentPlan _copy({
    required MomentPlanStatus status,
    required UtcInstant modifiedAt,
    UtcInstant? approvalTimestamp,
    UtcInstant? completionTimestamp,
  }) => MomentPlan(
    id: id,
    title: title,
    description: description,
    scheduleAnchor: scheduleAnchor,
    planType: planType,
    specialPlanCategory: specialPlanCategory,
    allowLegacyUnclassifiedSpecialPlan:
        planType == PlanType.special && specialPlanCategory == null,
    status: status,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
    approvedAt: approvalTimestamp ?? approvedAt,
    completedAt: completionTimestamp ?? completedAt,
  );
}

enum PlanStepStatus { pending, inProgress, completed, skipped, cancelled }

/// Derived from a task's canonical status and its current prerequisites.
/// `blocked` is never persisted as a PlanStepStatus.
enum PlanStepReadiness {
  ready,
  blocked,
  inProgress,
  completed,
  skipped,
  cancelled,
}

enum PlanStepPriority { low, normal, high }

extension PlanStepPriorityCode on PlanStepPriority {
  String get code => switch (this) {
    PlanStepPriority.low => 'low',
    PlanStepPriority.normal => 'normal',
    PlanStepPriority.high => 'high',
  };

  static PlanStepPriority fromCode(Object? code) => switch (code) {
    'low' => PlanStepPriority.low,
    'normal' => PlanStepPriority.normal,
    'high' => PlanStepPriority.high,
    _ => throw FormatException('Unsupported PlanStep priority code: $code'),
  };
}

final class PlanStep {
  static const serializationVersion = 3;

  PlanStep({
    required this.id,
    required this.planId,
    required String title,
    required this.isRequired,
    this.sequence = 0,
    this.status = PlanStepStatus.pending,
    this.requiredSkipApproved = false,
    this.relativeOffsetMinutes,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.priority = PlanStepPriority.normal,
    this.deadline,
    bool? hasCompletionHistory,
    Iterable<PlanStepScheduleRevision> scheduleRevisions = const [],
    this.recordedActionId,
  }) : title = _required(title, 'title'),
       hasCompletionHistory =
           hasCompletionHistory ?? status == PlanStepStatus.completed,
       scheduleRevisions = List.unmodifiable(scheduleRevisions) {
    if (sequence < 0) throw ArgumentError.value(sequence, 'sequence');
    if (createdAt != null &&
        updatedAt != null &&
        updatedAt!.compareTo(createdAt!) < 0) {
      throw ArgumentError('Task updatedAt cannot precede createdAt.');
    }
    if (status == PlanStepStatus.completed && !this.hasCompletionHistory) {
      throw ArgumentError('Completed tasks must retain completion history.');
    }
    if (isRequired &&
        status == PlanStepStatus.skipped &&
        !requiredSkipApproved) {
      throw ArgumentError('Required skipped steps need explicit approval.');
    }
    if (requiredSkipApproved &&
        (!isRequired || status != PlanStepStatus.skipped)) {
      throw ArgumentError(
        'Required-skip approval applies only to a skipped required step.',
      );
    }
    if (status == PlanStepStatus.completed && recordedActionId == null) {
      // Completion and logging are distinct; completion can have no action.
    }
    for (var i = 0; i < this.scheduleRevisions.length; i++) {
      final revision = this.scheduleRevisions[i];
      if (revision.stepId != id ||
          revision.planId != planId ||
          revision.sequence != i + 1) {
        throw ArgumentError(
          'Schedule revisions must be ordered for this step.',
        );
      }
    }
  }

  final UuidV4 id;
  final UuidV4 planId;
  final String title;
  final bool isRequired;
  final int sequence;
  final PlanStepStatus status;
  final bool requiredSkipApproved;
  final int? relativeOffsetMinutes;
  final String? notes;
  final UtcInstant? createdAt;
  final UtcInstant? updatedAt;
  final PlanStepPriority priority;
  final LocalDate? deadline;
  final bool hasCompletionHistory;
  final List<PlanStepScheduleRevision> scheduleRevisions;
  final UuidV4? recordedActionId;

  int get scheduleRevisionCount => scheduleRevisions.length;

  /// Changes only the collection display order.
  PlanStep withSequence(int value) => PlanStep(
    id: id,
    planId: planId,
    title: title,
    isRequired: isRequired,
    sequence: value,
    status: status,
    requiredSkipApproved: requiredSkipApproved,
    relativeOffsetMinutes: relativeOffsetMinutes,
    notes: notes,
    priority: priority,
    deadline: deadline,
    createdAt: createdAt,
    updatedAt: updatedAt,
    hasCompletionHistory: hasCompletionHistory,
    scheduleRevisions: scheduleRevisions,
    recordedActionId: recordedActionId,
  );

  PlanStep complete({UuidV4? recordedActionId, UtcInstant? at}) {
    if (status != PlanStepStatus.pending &&
        status != PlanStepStatus.inProgress) {
      throw StateError('Only pending or in-progress steps can complete.');
    }
    return _copy(
      status: PlanStepStatus.completed,
      recordedActionId: recordedActionId ?? this.recordedActionId,
      updatedAt: at ?? updatedAt,
      hasCompletionHistory: true,
    );
  }

  PlanStep edit({
    required String title,
    required String? notes,
    required bool isRequired,
    required UtcInstant at,
    PlanStepPriority? priority,
    LocalDate? deadline,
    bool clearDeadline = false,
  }) {
    if (status != PlanStepStatus.pending &&
        status != PlanStepStatus.inProgress) {
      throw StateError('Only open tasks can be edited.');
    }
    return PlanStep(
      id: id,
      planId: planId,
      title: _required(title, 'title'),
      isRequired: isRequired,
      sequence: sequence,
      status: status,
      requiredSkipApproved: requiredSkipApproved,
      relativeOffsetMinutes: relativeOffsetMinutes,
      notes: notes,
      priority: priority ?? this.priority,
      deadline: clearDeadline ? null : deadline ?? this.deadline,
      createdAt: createdAt,
      updatedAt: at,
      hasCompletionHistory: hasCompletionHistory,
      scheduleRevisions: scheduleRevisions,
      recordedActionId: recordedActionId,
    );
  }

  PlanStep reopen({required UtcInstant at}) {
    if (status != PlanStepStatus.completed) {
      throw StateError('Only completed tasks can be reopened.');
    }
    return _copy(
      status: PlanStepStatus.pending,
      recordedActionId: recordedActionId,
      updatedAt: at,
    );
  }

  PlanStep start({required UtcInstant at}) {
    if (status != PlanStepStatus.pending) {
      throw StateError('Only pending steps can start.');
    }
    return _copy(status: PlanStepStatus.inProgress, updatedAt: at);
  }

  PlanStep cancel() {
    if (status == PlanStepStatus.completed ||
        status == PlanStepStatus.skipped) {
      throw StateError('Completed or skipped steps cannot be cancelled.');
    }
    return _copy(status: PlanStepStatus.cancelled);
  }

  PlanStep skip({bool explicitlyApproved = false}) {
    if (isRequired && !explicitlyApproved) {
      throw StateError('Skipping a required step needs explicit approval.');
    }
    if (status == PlanStepStatus.completed) {
      throw StateError('Completed steps cannot be skipped.');
    }
    return PlanStep(
      id: id,
      planId: planId,
      title: title,
      isRequired: isRequired,
      sequence: sequence,
      status: PlanStepStatus.skipped,
      requiredSkipApproved: isRequired && explicitlyApproved,
      relativeOffsetMinutes: relativeOffsetMinutes,
      notes: notes,
      priority: priority,
      deadline: deadline,
      createdAt: createdAt,
      updatedAt: updatedAt,
      hasCompletionHistory: hasCompletionHistory,
      scheduleRevisions: scheduleRevisions,
      recordedActionId: recordedActionId,
    );
  }

  PlanStep reschedule(PlanStepScheduleRevision revision) {
    if (status == PlanStepStatus.completed ||
        status == PlanStepStatus.cancelled) {
      throw StateError('Completed or cancelled steps cannot be rescheduled.');
    }
    if (revision.planId != planId ||
        revision.stepId != id ||
        revision.sequence != scheduleRevisions.length + 1) {
      throw ArgumentError(
        'Schedule revision identity/sequence does not match.',
      );
    }
    return PlanStep(
      id: id,
      planId: planId,
      title: title,
      isRequired: isRequired,
      sequence: sequence,
      status: status,
      relativeOffsetMinutes: relativeOffsetMinutes,
      notes: notes,
      priority: priority,
      deadline: deadline,
      createdAt: createdAt,
      updatedAt: updatedAt,
      hasCompletionHistory: hasCompletionHistory,
      scheduleRevisions: [...scheduleRevisions, revision],
      recordedActionId: recordedActionId,
      requiredSkipApproved: requiredSkipApproved,
    );
  }

  PlanStep _copy({
    required PlanStepStatus status,
    UuidV4? recordedActionId,
    UtcInstant? updatedAt,
    bool? hasCompletionHistory,
  }) => PlanStep(
    id: id,
    planId: planId,
    title: title,
    isRequired: isRequired,
    sequence: sequence,
    status: status,
    requiredSkipApproved: requiredSkipApproved,
    relativeOffsetMinutes: relativeOffsetMinutes,
    notes: notes,
    priority: priority,
    deadline: deadline,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    hasCompletionHistory:
        hasCompletionHistory ??
        (this.hasCompletionHistory || status == PlanStepStatus.completed),
    scheduleRevisions: scheduleRevisions,
    recordedActionId: recordedActionId,
  );
}

final class PlanStepDependency {
  const PlanStepDependency({
    required this.planId,
    required this.prerequisiteStepId,
    required this.dependentStepId,
  });

  final UuidV4 planId;
  final UuidV4 prerequisiteStepId;
  final UuidV4 dependentStepId;

  @override
  bool operator ==(Object other) =>
      other is PlanStepDependency &&
      planId == other.planId &&
      prerequisiteStepId == other.prerequisiteStepId &&
      dependentStepId == other.dependentStepId;

  @override
  int get hashCode => Object.hash(planId, prerequisiteStepId, dependentStepId);
}

final class PlanDependencyGraph {
  PlanDependencyGraph(
    this.planId,
    Iterable<PlanStepDependency> dependencies, {
    required Iterable<PlanStep> steps,
  }) : dependencies = List.unmodifiable(dependencies),
       steps = List.unmodifiable(steps) {
    final unique = <PlanStepDependency>{};
    final adjacency = <UuidV4, List<UuidV4>>{};
    final stepById = <UuidV4, PlanStep>{};
    for (final step in this.steps) {
      if (step.planId != planId) {
        throw ArgumentError('A plan graph cannot contain a foreign step.');
      }
      if (stepById.containsKey(step.id)) {
        throw ArgumentError('Plan step IDs must be unique.');
      }
      stepById[step.id] = step;
    }
    for (final edge in this.dependencies) {
      if (edge.planId != planId) throw ArgumentError('Cross-plan dependency.');
      if (edge.prerequisiteStepId == edge.dependentStepId) {
        throw ArgumentError('A step cannot depend on itself.');
      }
      if (!unique.add(edge)) throw ArgumentError('Duplicate dependency.');
      for (final id in [edge.prerequisiteStepId, edge.dependentStepId]) {
        final step = stepById[id];
        if (step == null) {
          throw ArgumentError('Dependency must reference steps in this plan.');
        }
        if (step.planId != planId) {
          throw ArgumentError('Dependency step belongs to another plan.');
        }
      }
      adjacency
          .putIfAbsent(edge.prerequisiteStepId, () => [])
          .add(edge.dependentStepId);
    }
    _assertAcyclic(adjacency);
  }

  final UuidV4 planId;
  final List<PlanStepDependency> dependencies;
  final List<PlanStep> steps;

  List<PlanStep> get orderedSteps =>
      List.unmodifiable(steps.toList()..sort(_comparePlanSteps));

  bool canStart(UuidV4 stepId, Iterable<PlanStep> steps) {
    if (!this.steps.any((step) => step.id == stepId)) return false;
    final supplied = steps.toList(growable: false);
    final byId = <UuidV4, PlanStep>{};
    for (final step in supplied) {
      if (step.planId != planId || byId.containsKey(step.id)) return false;
      final definition = this.steps.where((value) => value.id == step.id);
      if (definition.length != 1 ||
          definition.single.isRequired != step.isRequired) {
        return false;
      }
      byId[step.id] = step;
    }
    if (byId.length != this.steps.length) return false;
    for (final edge in dependencies.where(
      (edge) => edge.dependentStepId == stepId,
    )) {
      final prerequisite = byId[edge.prerequisiteStepId];
      if (prerequisite == null) return false;
      if (prerequisite.status != PlanStepStatus.completed) return false;
    }
    return true;
  }

  PlanStepReadiness? readinessFor(UuidV4 stepId) {
    final step = steps.where((item) => item.id == stepId).firstOrNull;
    if (step == null) return null;
    return switch (step.status) {
      PlanStepStatus.pending =>
        canStart(stepId, steps)
            ? PlanStepReadiness.ready
            : PlanStepReadiness.blocked,
      PlanStepStatus.inProgress =>
        canStart(stepId, steps)
            ? PlanStepReadiness.inProgress
            : PlanStepReadiness.blocked,
      PlanStepStatus.completed => PlanStepReadiness.completed,
      PlanStepStatus.skipped => PlanStepReadiness.skipped,
      PlanStepStatus.cancelled => PlanStepReadiness.cancelled,
    };
  }

  /// Whether adding prerequisite -> dependent would create a directed cycle.
  bool wouldIntroduceCycle({
    required UuidV4 prerequisiteStepId,
    required UuidV4 dependentStepId,
  }) {
    if (prerequisiteStepId == dependentStepId) return true;
    final adjacency = <UuidV4, List<UuidV4>>{};
    for (final edge in dependencies) {
      adjacency
          .putIfAbsent(edge.prerequisiteStepId, () => [])
          .add(edge.dependentStepId);
    }
    final pending = <UuidV4>[dependentStepId];
    final visited = <UuidV4>{};
    while (pending.isNotEmpty) {
      final current = pending.removeLast();
      if (current == prerequisiteStepId) return true;
      if (!visited.add(current)) continue;
      pending.addAll(adjacency[current] ?? const <UuidV4>[]);
    }
    return false;
  }

  static void _assertAcyclic(Map<UuidV4, List<UuidV4>> graph) {
    final visiting = <UuidV4>{};
    final visited = <UuidV4>{};
    void visit(UuidV4 id) {
      if (visiting.contains(id)) throw ArgumentError('Dependency cycle.');
      if (!visited.add(id)) return;
      visiting.add(id);
      for (final next in graph[id] ?? const <UuidV4>[]) {
        visit(next);
      }
      visiting.remove(id);
    }

    for (final id in graph.keys) {
      visit(id);
    }
  }
}

/// A point-in-time view of preparation derived from canonical task records.
///
/// The caller supplies [today] so deadline behavior is deterministic in tests
/// and follows the application's injected local-date source in the UI.
final class PlanPreparationProgress {
  PlanPreparationProgress._({
    required this.tasks,
    required this.completed,
    required this.pending,
    required this.inProgress,
    required this.skipped,
    required this.cancelled,
    required this.requiredCompleted,
    required this.requiredTotal,
    required this.ready,
    required this.blocked,
    required this.pastDeadline,
    required this.nextTasks,
  });

  factory PlanPreparationProgress.calculate({
    required UuidV4 planId,
    required Iterable<PlanStep> tasks,
    required Iterable<PlanStepDependency> dependencies,
    required LocalDate today,
  }) {
    final values = List<PlanStep>.unmodifiable(tasks);
    final graph = PlanDependencyGraph(planId, dependencies, steps: values);
    bool isOpen(PlanStep task) =>
        task.status == PlanStepStatus.pending ||
        task.status == PlanStepStatus.inProgress;
    bool isPastDeadline(PlanStep task) =>
        isOpen(task) &&
        task.deadline != null &&
        task.deadline!.compareTo(today) < 0;

    final readiness = {
      for (final task in values) task.id: graph.readinessFor(task.id),
    };
    final readyTasks =
        values
            .where(
              (task) =>
                  task.status == PlanStepStatus.pending &&
                  readiness[task.id] == PlanStepReadiness.ready,
            )
            .toList()
          ..sort((a, b) {
            final overdue = (isPastDeadline(b) ? 1 : 0).compareTo(
              isPastDeadline(a) ? 1 : 0,
            );
            if (overdue != 0) return overdue;
            final priority = b.priority.index.compareTo(a.priority.index);
            if (priority != 0) return priority;
            final aDeadline = a.deadline;
            final bDeadline = b.deadline;
            if (aDeadline == null && bDeadline != null) return 1;
            if (aDeadline != null && bDeadline == null) return -1;
            if (aDeadline != null && bDeadline != null) {
              final deadline = aDeadline.compareTo(bDeadline);
              if (deadline != 0) return deadline;
            }
            final sequence = a.sequence.compareTo(b.sequence);
            return sequence != 0 ? sequence : a.id.value.compareTo(b.id.value);
          });

    return PlanPreparationProgress._(
      tasks: values,
      completed: values
          .where((t) => t.status == PlanStepStatus.completed)
          .length,
      pending: values.where((t) => t.status == PlanStepStatus.pending).length,
      inProgress: values
          .where((t) => t.status == PlanStepStatus.inProgress)
          .length,
      skipped: values.where((t) => t.status == PlanStepStatus.skipped).length,
      cancelled: values
          .where((t) => t.status == PlanStepStatus.cancelled)
          .length,
      requiredCompleted: values
          .where((t) => t.isRequired && t.status == PlanStepStatus.completed)
          .length,
      requiredTotal: values.where((t) => t.isRequired).length,
      ready: values
          .where((t) => readiness[t.id] == PlanStepReadiness.ready)
          .length,
      blocked: values
          .where((t) => readiness[t.id] == PlanStepReadiness.blocked)
          .length,
      pastDeadline: values.where(isPastDeadline).length,
      nextTasks: List.unmodifiable(readyTasks.take(3)),
    );
  }

  final List<PlanStep> tasks;
  final int completed;
  final int pending;
  final int inProgress;
  final int skipped;
  final int cancelled;
  final int requiredCompleted;
  final int requiredTotal;
  final int ready;
  final int blocked;
  final int pastDeadline;
  final List<PlanStep> nextTasks;

  int get total => tasks.length;
  int get remaining => pending + inProgress;
  double? get completionFraction => total == 0 ? null : completed / total;
  double? get requiredCompletionFraction =>
      requiredTotal == 0 ? null : requiredCompleted / requiredTotal;
}

int _comparePlanSteps(PlanStep a, PlanStep b) {
  final sequence = a.sequence.compareTo(b.sequence);
  return sequence != 0 ? sequence : a.id.value.compareTo(b.id.value);
}

final class PlanStepScheduleRevision {
  PlanStepScheduleRevision({
    required this.id,
    required this.planId,
    required this.stepId,
    required this.sequence,
    required this.date,
    required this.time,
    required this.timeZoneId,
    required this.createdAt,
    required String reason,
  }) : reason = _required(reason, 'reason') {
    if (sequence < 1) throw ArgumentError.value(sequence, 'sequence');
    if ((time == null) != (timeZoneId == null)) {
      throw ArgumentError('Timed schedules require both time and timezone.');
    }
  }

  final UuidV4 id;
  final UuidV4 planId;
  final UuidV4 stepId;
  final int sequence;
  final LocalDate date;
  final LocalTime? time;
  final TimeZoneId? timeZoneId;
  final UtcInstant createdAt;
  final String reason;

  PlanStepScheduleRevision copyWith({int? sequence}) =>
      PlanStepScheduleRevision(
        id: id,
        planId: planId,
        stepId: stepId,
        sequence: sequence ?? this.sequence,
        date: date,
        time: time,
        timeZoneId: timeZoneId,
        createdAt: createdAt,
        reason: reason,
      );
}

/// A retry-stable request. A future adapter must commit step completion,
/// action insertion and the idempotency key atomically. Replaying the same key
/// with the same payload must return [CompleteAndLogResult.alreadyApplied];
/// reusing a key for a different payload must reject rather than mutate. This
/// value/port contract itself has no storage or transaction guarantee.
final class CompleteAndLogCommand {
  CompleteAndLogCommand({
    required this.idempotencyKey,
    required this.planId,
    required this.stepId,
    required this.completedAt,
    required this.action,
  }) {
    if (action.planStepId != stepId) {
      throw ArgumentError('Recorded action must reference the completed step.');
    }
  }
  final UuidV4 idempotencyKey;
  final UuidV4 planId;
  final UuidV4 stepId;
  final UtcInstant completedAt;
  final RecordedAction action;
}

enum CompleteAndLogResult { applied, alreadyApplied }

abstract interface class CompleteAndLogPort {
  Future<CompleteAndLogResult> completeAndLog(CompleteAndLogCommand command);
}

String _required(String value, String name) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) throw ArgumentError('$name must not be blank.');
  return trimmed;
}

String? _optional(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
