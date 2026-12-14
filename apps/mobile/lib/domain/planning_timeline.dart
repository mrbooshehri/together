import 'planning_models.dart';
import 'value_types.dart';

enum PlanTimelineEntryKind { task, milestone, planDate }

/// A read-only, derived item in a Special Plan's local-date timeline.
final class PlanTimelineEntry {
  const PlanTimelineEntry._({
    required this.kind,
    required this.date,
    required this.title,
    required this.id,
    required this.status,
    this.task,
    this.milestone,
    this.readiness,
    this.overdue = false,
  });

  factory PlanTimelineEntry.task(
    PlanStep task, {
    required PlanStepReadiness readiness,
    required LocalDate today,
  }) => PlanTimelineEntry._(
    kind: PlanTimelineEntryKind.task,
    date: task.deadline,
    title: task.title,
    id: task.id,
    status: task.status.name,
    task: task,
    readiness: readiness,
    overdue:
        (task.status == PlanStepStatus.pending ||
            task.status == PlanStepStatus.inProgress) &&
        task.deadline != null &&
        task.deadline!.compareTo(today) < 0,
  );

  factory PlanTimelineEntry.milestone(
    PlanMilestone milestone, {
    required LocalDate today,
  }) => PlanTimelineEntry._(
    kind: PlanTimelineEntryKind.milestone,
    date: milestone.targetDate,
    title: milestone.name,
    id: milestone.id,
    status: milestone.status.name,
    milestone: milestone,
    overdue:
        milestone.status == PlanMilestoneStatus.upcoming &&
        milestone.targetDate != null &&
        milestone.targetDate!.compareTo(today) < 0,
  );

  final PlanTimelineEntryKind kind;
  final LocalDate? date;
  final String title;
  final UuidV4 id;
  final String status;
  final PlanStep? task;
  final PlanMilestone? milestone;
  final PlanStepReadiness? readiness;
  final bool overdue;

  bool get unresolved => switch (kind) {
    PlanTimelineEntryKind.task =>
      task!.status == PlanStepStatus.pending ||
          task!.status == PlanStepStatus.inProgress,
    PlanTimelineEntryKind.milestone =>
      milestone!.status == PlanMilestoneStatus.upcoming,
    PlanTimelineEntryKind.planDate =>
      status != 'completed' && status != 'cancelled',
  };
}

final class PlanTimelineProjection {
  PlanTimelineProjection._({
    required this.dated,
    required this.undated,
    required this.today,
    required this.planTargetDate,
  });

  factory PlanTimelineProjection.calculate({
    required MomentPlan plan,
    required Iterable<PlanStep> tasks,
    required Iterable<PlanStepDependency> dependencies,
    required Iterable<PlanMilestone> milestones,
    required LocalDate today,
    LocalDate? occasionTargetDate,
  }) {
    final taskValues = tasks.where((task) => task.planId == plan.id).toList();
    final graph = PlanDependencyGraph(plan.id, dependencies, steps: taskValues);
    final planTargetDate = plan.scheduleAnchor.kind == PlanAnchorKind.occasion
        ? occasionTargetDate
        : plan.scheduleAnchor.date;
    final entries = <PlanTimelineEntry>[
      for (final task in taskValues)
        if (task.deadline != null)
          PlanTimelineEntry.task(
            task,
            readiness: graph.readinessFor(task.id)!,
            today: today,
          ),
      for (final milestone in milestones.where(
        (item) => item.planId == plan.id,
      ))
        if (milestone.targetDate != null)
          PlanTimelineEntry.milestone(milestone, today: today),
      if (planTargetDate != null)
        PlanTimelineEntry._(
          kind: PlanTimelineEntryKind.planDate,
          date: planTargetDate,
          title: plan.title,
          id: plan.id,
          status: plan.status.name,
        ),
    ]..sort(_compareEntries);
    final undated = <PlanTimelineEntry>[
      for (final task in taskValues)
        if (task.deadline == null)
          PlanTimelineEntry.task(
            task,
            readiness: graph.readinessFor(task.id)!,
            today: today,
          ),
      for (final milestone in milestones.where(
        (item) => item.planId == plan.id,
      ))
        if (milestone.targetDate == null)
          PlanTimelineEntry.milestone(milestone, today: today),
    ]..sort(_compareUndated);
    return PlanTimelineProjection._(
      dated: List.unmodifiable(entries),
      undated: List.unmodifiable(undated),
      today: today,
      planTargetDate: planTargetDate,
    );
  }

  final List<PlanTimelineEntry> dated;
  final List<PlanTimelineEntry> undated;
  final LocalDate today;
  final LocalDate? planTargetDate;

  int get taskCount =>
      dated.where((e) => e.kind == PlanTimelineEntryKind.task).length +
      undated.where((e) => e.kind == PlanTimelineEntryKind.task).length;
  int get milestoneCount =>
      dated.where((e) => e.kind == PlanTimelineEntryKind.milestone).length +
      undated.where((e) => e.kind == PlanTimelineEntryKind.milestone).length;

  PlanTimelineEntry? get nextUpcoming => dated
      .where((entry) => entry.unresolved && entry.date!.compareTo(today) >= 0)
      .firstOrNull;
}

int _compareEntries(PlanTimelineEntry a, PlanTimelineEntry b) {
  final date = a.date!.compareTo(b.date!);
  if (date != 0) return date;
  final kind = a.kind.index.compareTo(b.kind.index);
  if (kind != 0) return kind;
  return a.id.value.compareTo(b.id.value);
}

int _compareUndated(PlanTimelineEntry a, PlanTimelineEntry b) {
  final kind = a.kind.index.compareTo(b.kind.index);
  if (kind != 0) return kind;
  return a.id.value.compareTo(b.id.value);
}
