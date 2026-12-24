import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';
import 'plan_milestones_page.dart';

/// Shared task collection and command boundary for Simple and Special Plans.
final class PlanTaskManagementSection extends ConsumerStatefulWidget {
  const PlanTaskManagementSection({
    super.key,
    required this.application,
    required this.plan,
    required this.steps,
    required this.idGenerator,
    required this.heading,
    this.onProfile,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final AsyncValue<List<PlanStep>> steps;
  final UuidV4Generator idGenerator;
  final String heading;
  final VoidCallback? onProfile;

  @override
  ConsumerState<PlanTaskManagementSection> createState() =>
      _PlanTaskManagementSectionState();
}

class _PlanTaskManagementSectionState
    extends ConsumerState<PlanTaskManagementSection>
    with AutomaticKeepAliveClientMixin<PlanTaskManagementSection> {
  bool _busy = false;
  bool _reorderMode = false;
  List<UuidV4> _reorderDraft = const [];
  _PlanTaskFilter _filter = _PlanTaskFilter.all;
  _PlanTaskSort _sort = _PlanTaskSort.myOrder;
  String? _error;

  List<PlanStep> _visibleSteps(
    List<PlanStep> source,
    PlanDependencyGraph graph,
  ) {
    final items = source.toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    final filtered = items
        .where(
          (task) => switch (_filter) {
            _PlanTaskFilter.all => true,
            _PlanTaskFilter.open =>
              task.status == PlanStepStatus.pending ||
                  task.status == PlanStepStatus.inProgress,
            _PlanTaskFilter.completed =>
              task.status == PlanStepStatus.completed,
            _PlanTaskFilter.highPriority =>
              task.priority == PlanStepPriority.high,
            _PlanTaskFilter.ready =>
              graph.readinessFor(task.id) == PlanStepReadiness.ready,
            _PlanTaskFilter.blocked =>
              graph.readinessFor(task.id) == PlanStepReadiness.blocked,
          },
        )
        .toList();
    switch (_sort) {
      case _PlanTaskSort.myOrder:
        break;
      case _PlanTaskSort.deadlineFirst:
        filtered.sort((a, b) {
          final byDate = a.deadline == null
              ? (b.deadline == null ? 0 : 1)
              : (b.deadline == null ? -1 : a.deadline!.compareTo(b.deadline!));
          return byDate != 0 ? byDate : a.sequence.compareTo(b.sequence);
        });
      case _PlanTaskSort.priorityFirst:
        int rank(PlanStepPriority priority) => switch (priority) {
          PlanStepPriority.high => 0,
          PlanStepPriority.normal => 1,
          PlanStepPriority.low => 2,
        };
        filtered.sort((a, b) {
          final byPriority = rank(a.priority).compareTo(rank(b.priority));
          return byPriority != 0
              ? byPriority
              : a.sequence.compareTo(b.sequence);
        });
    }
    return filtered;
  }

  @override
  bool get wantKeepAlive => true;

  bool get _canEdit => switch (widget.plan.status) {
    MomentPlanStatus.draft ||
    MomentPlanStatus.planned ||
    MomentPlanStatus.reviewRequired => true,
    _ => false,
  };

  bool get _canCompleteTask => switch (widget.plan.status) {
    MomentPlanStatus.draft ||
    MomentPlanStatus.planned ||
    MomentPlanStatus.approved ||
    MomentPlanStatus.active ||
    MomentPlanStatus.reviewRequired => true,
    _ => false,
  };

  bool get _canReopenTask => switch (widget.plan.status) {
    MomentPlanStatus.draft ||
    MomentPlanStatus.planned ||
    MomentPlanStatus.active ||
    MomentPlanStatus.reviewRequired => true,
    _ => false,
  };

  bool _canEditTask(PlanStep task) =>
      _canEdit &&
      (task.status == PlanStepStatus.pending ||
          task.status == PlanStepStatus.inProgress);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dependencyState = ref.watch(
      planningDependenciesProvider((widget.application, widget.plan.id)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.heading,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (_canEdit)
              TogetherAddButton(
                key: const ValueKey('add-plan-task'),
                label: 'Add task',
                onPressed: _busy ? null : () => unawaited(_editTask()),
              ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x8),
        widget.steps.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: TogetherSpacing.x16),
            child: Center(
              child: TogetherLoadingState(label: 'Loading preparation tasks'),
            ),
          ),
          error: (_, _) => const TogetherEmptyState(
            icon: Icons.checklist_outlined,
            title: 'Preparation tasks are unavailable.',
            description: 'You can still view the rest of this plan.',
          ),
          data: (items) => items.isEmpty
              ? const TogetherEmptyState(
                  icon: Icons.checklist_outlined,
                  title: 'No preparation tasks yet.',
                  description:
                      'Add a task whenever there is something to prepare.',
                )
              : dependencyState.when(
                  data: (edges) => _taskCollection(items, edges),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: TogetherSpacing.x16,
                    ),
                    child: Center(
                      child: TogetherLoadingState(
                        label: 'Loading task prerequisites',
                      ),
                    ),
                  ),
                  error: (_, _) => const TogetherEmptyState(
                    icon: Icons.link_off_rounded,
                    title: 'Task relationships are unavailable.',
                    description: 'Try again when Planning is available.',
                  ),
                ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: TogetherSpacing.x8),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  Widget _taskCollection(
    List<PlanStep> items,
    List<PlanStepDependency> dependencies,
  ) {
    final local = widget.application.clock().toLocal();
    final progress = PlanPreparationProgress.calculate(
      planId: widget.plan.id,
      tasks: items,
      dependencies: dependencies,
      today: LocalDate(local.year, local.month, local.day),
    );
    final graph = PlanDependencyGraph(
      widget.plan.id,
      dependencies,
      steps: items,
    );
    final visible = _visibleSteps(items, graph);
    final canReorder =
        _filter == _PlanTaskFilter.all && _sort == _PlanTaskSort.myOrder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${visible.length} of ${items.length} tasks · '
                '${progress.ready} ready · ${progress.blocked} blocked · '
                '${progress.completed} completed',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            PopupMenuButton<_PlanTaskSort>(
              key: const ValueKey('plan-task-sort'),
              tooltip: 'Sort tasks',
              icon: const Icon(Icons.sort_rounded),
              initialValue: _sort,
              onSelected: (value) => setState(() {
                _sort = value;
                _reorderMode = false;
              }),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _PlanTaskSort.myOrder,
                  child: Text('My order'),
                ),
                PopupMenuItem(
                  value: _PlanTaskSort.deadlineFirst,
                  child: Text('Deadline first'),
                ),
                PopupMenuItem(
                  value: _PlanTaskSort.priorityFirst,
                  child: Text('Priority first'),
                ),
              ],
            ),
            if (canReorder && _canEdit && !_reorderMode)
              TextButton.icon(
                key: const ValueKey('toggle-plan-task-reorder'),
                onPressed: () => setState(() {
                  _reorderMode = true;
                  _reorderDraft = items.map((item) => item.id).toList();
                }),
                icon: const Icon(Icons.reorder_rounded),
                label: const Text('Reorder'),
              ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in _PlanTaskFilter.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    key: ValueKey('plan-task-filter-${filter.name}'),
                    label: Text(filter.label),
                    selected: _filter == filter,
                    onSelected: (selected) => setState(() {
                      _filter = filter;
                      _reorderMode = false;
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x8),
        if (visible.isEmpty)
          TogetherEmptyState(
            icon: Icons.filter_list_off_rounded,
            title: 'No matching tasks.',
            description: 'Clear the filter to see all preparation tasks.',
            action: TogetherButton(
              label: 'Clear filter',
              variant: TogetherButtonVariant.secondary,
              onPressed: () => setState(() => _filter = _PlanTaskFilter.all),
            ),
          )
        else if (_reorderMode)
          ReorderableListView.builder(
            key: const ValueKey('plan-task-reorder-list'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _reorderDraft.length,
            onReorderItem: _moveTask,
            itemBuilder: (context, index) => KeyedSubtree(
              key: ValueKey('reorder-${_reorderDraft[index].value}'),
              child: Padding(
                padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
                child: _taskCard(
                  items.singleWhere((item) => item.id == _reorderDraft[index]),
                  readiness: graph.readinessFor(_reorderDraft[index])!,
                  allSteps: items,
                  dependencies: dependencies,
                  reorderIndex: index,
                  itemCount: visible.length,
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              for (final item in visible) ...[
                _taskCard(
                  item,
                  readiness: graph.readinessFor(item.id)!,
                  allSteps: items,
                  dependencies: dependencies,
                ),
                const SizedBox(height: TogetherSpacing.x12),
              ],
            ],
          ),
        if (_reorderMode) ...[
          const SizedBox(height: TogetherSpacing.x8),
          Row(
            children: [
              Expanded(
                child: TogetherButton(
                  label: 'Cancel',
                  variant: TogetherButtonVariant.outlined,
                  onPressed: () => setState(() {
                    _reorderMode = false;
                    _reorderDraft = const [];
                  }),
                ),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: TogetherButton(
                  key: const ValueKey('save-plan-task-order'),
                  label: 'Save order',
                  onPressed: _busy ? null : () => unawaited(_saveOrder()),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _moveTask(int oldIndex, int newIndex) async {
    final reordered = _reorderDraft.toList();
    final item = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, item);
    setState(() => _reorderDraft = reordered);
  }

  Future<void> _saveOrder() async {
    await _mutate(
      () => ref
          .read(schedulingCommandsProvider(widget.application))
          .reorderPlanSteps(
            planId: widget.plan.id,
            orderedStepIds: _reorderDraft,
          ),
    );
    if (mounted && _error == null) {
      setState(() {
        _reorderMode = false;
        _reorderDraft = const [];
      });
    }
  }

  Widget _taskCard(
    PlanStep task, {
    required PlanStepReadiness readiness,
    required List<PlanStep> allSteps,
    required List<PlanStepDependency> dependencies,
    int? reorderIndex,
    int? itemCount,
  }) => TogetherCard(
    padding: EdgeInsets.zero,
    child: InkWell(
      key: ValueKey('plan-task-card-${task.id.value}'),
      borderRadius: BorderRadius.circular(TogetherRadius.large),
      onTap: _busy
          ? null
          : () => unawaited(
              _showDetails(task, allSteps, dependencies, readiness),
            ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Row(
          children: [
            if (reorderIndex != null)
              ReorderableDragStartListener(
                index: reorderIndex,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.drag_handle_rounded),
                ),
              )
            else if (readiness == PlanStepReadiness.blocked)
              Semantics(
                label: 'Blocked while waiting for prerequisites',
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.lock_outline_rounded),
                ),
              )
            else if ((task.status == PlanStepStatus.completed
                    ? _canReopenTask
                    : _canCompleteTask) &&
                (task.status == PlanStepStatus.pending ||
                    task.status == PlanStepStatus.inProgress ||
                    task.status == PlanStepStatus.completed))
              Checkbox(
                key: ValueKey('plan-task-toggle-${task.id.value}'),
                value: task.status == PlanStepStatus.completed,
                onChanged: _busy
                    ? null
                    : (_) => unawaited(
                        task.status == PlanStepStatus.completed
                            ? _canReopenTask
                                  ? _reopen(task)
                                  : Future<void>.value()
                            : _canCompleteTask
                            ? _complete(task)
                            : Future<void>.value(),
                      ),
              )
            else
              Icon(_statusIcon(task.status)),
            const SizedBox(width: TogetherSpacing.x8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: TogetherSpacing.x4),
                  Wrap(
                    spacing: TogetherSpacing.x8,
                    runSpacing: TogetherSpacing.x4,
                    children: [
                      TogetherPill(
                        label: _statusLabel(task),
                        style: _statusStyle(task.status),
                      ),
                      if (task.isRequired)
                        const TogetherPill(
                          label: 'Required',
                          style: TogetherPillStyle.neutral,
                        ),
                      TogetherPill(
                        label: _priorityLabel(task.priority),
                        style: _priorityStyle(task.priority),
                      ),
                      if (task.deadline != null)
                        TogetherPill(
                          label: context.formatCalendarDate(
                            DateTime(
                              task.deadline!.year,
                              task.deadline!.month,
                              task.deadline!.day,
                            ),
                          ),
                          style: TogetherPillStyle.connection,
                        ),
                      if (readiness == PlanStepReadiness.blocked)
                        const TogetherPill(
                          label: 'Blocked',
                          style: TogetherPillStyle.warning,
                        ),
                    ],
                  ),
                  if (readiness == PlanStepReadiness.blocked) ...[
                    const SizedBox(height: TogetherSpacing.x4),
                    Text(
                      'Waiting for prerequisites',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            if (reorderIndex != null && itemCount != null)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Move task up',
                    onPressed: reorderIndex == 0
                        ? null
                        : () => _moveTask(reorderIndex, reorderIndex - 1),
                    icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                  ),
                  IconButton(
                    tooltip: 'Move task down',
                    onPressed: reorderIndex == itemCount - 1
                        ? null
                        : () => _moveTask(reorderIndex, reorderIndex + 1),
                    icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                  ),
                ],
              )
            else
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );

  Future<void> _editTask({PlanStep? existing}) async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => PlanTaskEditorSheet(
        application: widget.application,
        plan: widget.plan,
        idGenerator: widget.idGenerator,
        existing: existing,
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (saved == true && mounted) setState(() => _error = null);
  }

  Future<void> _showDetails(
    PlanStep task,
    List<PlanStep> allSteps,
    List<PlanStepDependency> dependencies,
    PlanStepReadiness readiness,
  ) async {
    final intent = await showTogetherModal<PlanTaskDetailsIntent>(
      context,
      (_) => PlanTaskDetailsSheet(
        application: widget.application,
        showMilestones: widget.plan.planType == PlanType.special,
        canManageMilestones: _canEdit,
        task: task,
        allSteps: allSteps,
        dependencies: dependencies,
        readiness: readiness,
        canEdit: _canEditTask(task),
        canComplete: _canCompleteTask,
        canStart: _canCompleteTask && readiness == PlanStepReadiness.ready,
        canReopen: _canReopenTask,
      ),
    );
    if (!mounted || intent == null) return;
    switch (intent.action) {
      case PlanTaskDetailsAction.edit:
        await _editTask(existing: task);
      case PlanTaskDetailsAction.start:
        await _start(task);
      case PlanTaskDetailsAction.complete:
        await _complete(task);
      case PlanTaskDetailsAction.reopen:
        await _reopen(task);
      case PlanTaskDetailsAction.delete:
        await _delete(task);
      case PlanTaskDetailsAction.manageMilestones:
        await _manageMilestones(task);
      case PlanTaskDetailsAction.openMilestone:
        if (intent.milestoneId != null) {
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => PlanMilestonesPage(
                application: widget.application,
                plan: widget.plan,
                idGenerator: widget.idGenerator,
                onProfile: widget.onProfile ?? () {},
                initialMilestoneId: intent.milestoneId!,
              ),
            ),
          );
        }
    }
  }

  Future<void> _manageMilestones(PlanStep task) async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => PlanStepMilestonesSheet(
        application: widget.application,
        plan: widget.plan,
        step: task,
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (saved == true && mounted) setState(() => _error = null);
  }

  Future<void> _complete(PlanStep task) async {
    if (!_canCompleteTask) return;
    await _mutate(
      () => ref
          .read(schedulingCommandsProvider(widget.application))
          .completePlanStep(
            planId: task.planId,
            stepId: task.id,
            at: UtcInstant.fromDateTime(widget.application.clock()),
          ),
    );
  }

  Future<void> _start(PlanStep task) async {
    if (!_canCompleteTask) return;
    await _mutate(
      () => ref
          .read(schedulingCommandsProvider(widget.application))
          .startPlanStep(
            planId: task.planId,
            stepId: task.id,
            at: UtcInstant.fromDateTime(widget.application.clock()),
          ),
    );
  }

  Future<void> _reopen(PlanStep task) async {
    if (!_canReopenTask) return;
    await _mutate(
      () => ref
          .read(schedulingCommandsProvider(widget.application))
          .reopenPlanStep(
            planId: task.planId,
            stepId: task.id,
            at: UtcInstant.fromDateTime(widget.application.clock()),
          ),
    );
  }

  Future<void> _delete(PlanStep task) async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this task?'),
        content: const Text(
          'This task will be removed from the preparation list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep task'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-plan-task'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete task'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _mutate(
      () => ref
          .read(schedulingCommandsProvider(widget.application))
          .deletePlanStep(planId: task.planId, stepId: task.id),
    );
  }

  Future<void> _mutate(Future<Object?> Function() operation) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await operation();
    } on RepositoryFailure catch (failure) {
      if (mounted) setState(() => _error = _failureMessage(failure));
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'The task could not be updated. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _failureMessage(RepositoryFailure failure) => switch (failure.code) {
    RepositoryFailureCode.persistenceDisabled =>
      'Planning is not available right now. Your task was not changed.',
    RepositoryFailureCode.storageNotReady ||
    RepositoryFailureCode.temporarilyUnavailable =>
      'Planning is temporarily unavailable. Try again.',
    RepositoryFailureCode.notFound => 'This task is no longer available.',
    RepositoryFailureCode.conflict ||
    RepositoryFailureCode.constraintViolation =>
      'This task cannot be changed while its plan or history is protected.',
    _ => 'The task could not be updated. Try again.',
  };
}

enum PlanTaskDetailsAction {
  edit,
  start,
  complete,
  reopen,
  delete,
  manageMilestones,
  openMilestone,
}

final class PlanTaskDetailsIntent {
  const PlanTaskDetailsIntent(this.action, {this.milestoneId});

  final PlanTaskDetailsAction action;
  final UuidV4? milestoneId;
}

final class PlanTaskDetailsSheet extends ConsumerWidget {
  const PlanTaskDetailsSheet({
    super.key,
    this.application,
    this.showMilestones = false,
    this.canManageMilestones = false,
    required this.task,
    required this.allSteps,
    required this.dependencies,
    required this.readiness,
    required this.canEdit,
    required this.canStart,
    required this.canComplete,
    required this.canReopen,
  });

  final ApplicationSessions? application;
  final bool showMilestones;
  final bool canManageMilestones;
  final PlanStep task;
  final List<PlanStep> allSteps;
  final List<PlanStepDependency> dependencies;
  final PlanStepReadiness readiness;
  final bool canEdit;
  final bool canStart;
  final bool canComplete;
  final bool canReopen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final date = task.createdAt == null
        ? null
        : context.formatCalendarDate(task.createdAt!.toDateTime().toLocal());
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  tooltip: 'Close task details',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
              TogetherPill(
                label: _statusLabel(task),
                style: _statusStyle(task.status),
              ),
              if (readiness == PlanStepReadiness.ready ||
                  readiness == PlanStepReadiness.blocked) ...[
                const SizedBox(height: TogetherSpacing.x8),
                TogetherPill(
                  label: readiness == PlanStepReadiness.ready
                      ? 'Ready'
                      : 'Blocked',
                  style: readiness == PlanStepReadiness.ready
                      ? TogetherPillStyle.connection
                      : TogetherPillStyle.warning,
                ),
              ],
              const SizedBox(height: TogetherSpacing.x12),
              Text(task.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: TogetherSpacing.x16),
              Wrap(
                spacing: TogetherSpacing.x8,
                runSpacing: TogetherSpacing.x8,
                children: [
                  TogetherPill(
                    label: task.isRequired ? 'Required for plan' : 'Optional',
                    style: TogetherPillStyle.neutral,
                  ),
                  if (date != null)
                    TogetherPill(
                      label: 'Added $date',
                      style: TogetherPillStyle.neutral,
                    ),
                  TogetherPill(
                    label: _priorityLabel(task.priority),
                    style: _priorityStyle(task.priority),
                  ),
                  if (task.deadline != null)
                    TogetherPill(
                      label:
                          'Due ${context.formatCalendarDate(DateTime(task.deadline!.year, task.deadline!.month, task.deadline!.day))}',
                      style: TogetherPillStyle.connection,
                    ),
                ],
              ),
              const SizedBox(height: TogetherSpacing.x24),
              Text('Prerequisites', style: theme.textTheme.titleMedium),
              const SizedBox(height: TogetherSpacing.x8),
              _prerequisiteDetails(),
              if (showMilestones && application != null) ...[
                const SizedBox(height: TogetherSpacing.x24),
                Text('Milestones', style: theme.textTheme.titleMedium),
                const SizedBox(height: TogetherSpacing.x8),
                _milestoneLinks(context, ref),
                if (canManageMilestones) ...[
                  const SizedBox(height: TogetherSpacing.x8),
                  TogetherButton(
                    key: const ValueKey('manage-task-milestones'),
                    label: 'Manage milestones',
                    variant: TogetherButtonVariant.secondary,
                    leading: Icons.link_rounded,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(
                      context,
                      const PlanTaskDetailsIntent(
                        PlanTaskDetailsAction.manageMilestones,
                      ),
                    ),
                  ),
                ],
              ],
              if (readiness == PlanStepReadiness.blocked) ...[
                const SizedBox(height: TogetherSpacing.x12),
                const TogetherCard(
                  child: Text(
                    'Waiting for prerequisites. Complete every prerequisite '
                    'before starting or completing this task.',
                  ),
                ),
              ],
              if (task.notes?.trim().isNotEmpty == true) ...[
                const SizedBox(height: TogetherSpacing.x24),
                Text('Notes', style: theme.textTheme.titleMedium),
                const SizedBox(height: TogetherSpacing.x8),
                TogetherCard(child: Text(task.notes!)),
              ],
              if (task.recordedActionId != null ||
                  task.scheduleRevisions.isNotEmpty ||
                  task.hasCompletionHistory) ...[
                const SizedBox(height: TogetherSpacing.x16),
                const Text(
                  'This task has protected history or scheduling records. '
                  'They remain attached to it.',
                ),
              ],
              const SizedBox(height: TogetherSpacing.x24),
              if (canEdit)
                TogetherButton(
                  key: const ValueKey('edit-plan-task'),
                  label: 'Edit task',
                  leading: Icons.edit_outlined,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(
                    context,
                    const PlanTaskDetailsIntent(PlanTaskDetailsAction.edit),
                  ),
                ),
              if (task.status == PlanStepStatus.pending && canStart) ...[
                const SizedBox(height: TogetherSpacing.x8),
                TogetherButton(
                  key: const ValueKey('start-plan-task'),
                  label: 'Start task',
                  variant: TogetherButtonVariant.secondary,
                  leading: Icons.play_arrow_rounded,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(
                    context,
                    const PlanTaskDetailsIntent(PlanTaskDetailsAction.start),
                  ),
                ),
              ],
              if ((task.status == PlanStepStatus.completed && canReopen) ||
                  ((task.status == PlanStepStatus.pending ||
                          task.status == PlanStepStatus.inProgress) &&
                      canComplete &&
                      readiness != PlanStepReadiness.blocked)) ...[
                const SizedBox(height: TogetherSpacing.x8),
                TogetherButton(
                  key: const ValueKey('toggle-plan-task-status'),
                  label: task.status == PlanStepStatus.completed
                      ? 'Reopen task'
                      : 'Mark complete',
                  variant: TogetherButtonVariant.secondary,
                  leading: task.status == PlanStepStatus.completed
                      ? Icons.undo_rounded
                      : Icons.check_rounded,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(
                    context,
                    PlanTaskDetailsIntent(
                      task.status == PlanStepStatus.completed
                          ? PlanTaskDetailsAction.reopen
                          : PlanTaskDetailsAction.complete,
                    ),
                  ),
                ),
              ],
              if (canEdit &&
                  task.status == PlanStepStatus.pending &&
                  !task.hasCompletionHistory &&
                  task.recordedActionId == null &&
                  task.scheduleRevisions.isEmpty) ...[
                const SizedBox(height: TogetherSpacing.x8),
                TogetherButton(
                  key: const ValueKey('delete-plan-task'),
                  label: 'Delete task',
                  variant: TogetherButtonVariant.text,
                  leading: Icons.delete_outline_rounded,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(
                    context,
                    const PlanTaskDetailsIntent(PlanTaskDetailsAction.delete),
                  ),
                ),
              ],
              const SizedBox(height: TogetherSpacing.x8),
              TogetherButton(
                label: 'Close',
                variant: TogetherButtonVariant.text,
                fullWidth: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _milestoneLinks(BuildContext context, WidgetRef ref) {
    final linkState = ref.watch(
      planningMilestoneTaskAssociationsProvider((application!, task.planId)),
    );
    final milestoneState = ref.watch(
      planningMilestonesProvider((application!, task.planId)),
    );
    final links = linkState.asData?.value
        .where((link) => link.stepId == task.id)
        .map((link) => link.milestoneId)
        .toSet();
    if (links == null || !milestoneState.hasValue) {
      return const TogetherCard(child: Text('Loading linked milestones'));
    }
    if (links.isEmpty) {
      return const TogetherCard(child: Text('No milestones linked yet.'));
    }
    final linked = milestoneState.requireValue
        .where((milestone) => links.contains(milestone.id))
        .toList();
    return Column(
      children: [
        for (final milestone in linked)
          TogetherCard(
            onTap: () => Navigator.pop(
              context,
              PlanTaskDetailsIntent(
                PlanTaskDetailsAction.openMilestone,
                milestoneId: milestone.id,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(milestone.name),
                      const SizedBox(height: TogetherSpacing.x4),
                      Text(
                        '${milestone.status == PlanMilestoneStatus.reached ? 'Reached' : 'Upcoming'} · '
                        '${milestone.targetDate == null ? 'Date not decided' : context.formatCalendarDate(DateTime(milestone.targetDate!.year, milestone.targetDate!.month, milestone.targetDate!.day))}',
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
      ],
    );
  }

  Widget _prerequisiteDetails() {
    final prerequisites =
        dependencies
            .where((edge) => edge.dependentStepId == task.id)
            .map(
              (edge) => allSteps
                  .where((step) => step.id == edge.prerequisiteStepId)
                  .firstOrNull,
            )
            .whereType<PlanStep>()
            .toList()
          ..sort((a, b) => a.sequence.compareTo(b.sequence));
    if (prerequisites.isEmpty) {
      return const Text('No prerequisites for this task.');
    }
    return Column(
      children: [
        for (final prerequisite in prerequisites)
          Padding(
            padding: const EdgeInsets.only(bottom: TogetherSpacing.x8),
            child: TogetherCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(_statusIcon(prerequisite.status), size: 20),
                  const SizedBox(width: TogetherSpacing.x8),
                  Expanded(child: Text(prerequisite.title)),
                  TogetherPill(
                    label: _statusLabel(prerequisite),
                    style: _statusStyle(prerequisite.status),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

final class PlanStepMilestonesSheet extends ConsumerStatefulWidget {
  const PlanStepMilestonesSheet({
    super.key,
    required this.application,
    required this.plan,
    required this.step,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final PlanStep step;

  @override
  ConsumerState<PlanStepMilestonesSheet> createState() =>
      _PlanStepMilestonesSheetState();
}

class _PlanStepMilestonesSheetState
    extends ConsumerState<PlanStepMilestonesSheet> {
  final Set<UuidV4> _selected = {};
  Set<UuidV4> _original = {};
  bool _initialized = false;
  bool _saving = false;
  bool _allowPop = false;
  String? _error;

  bool get _dirty =>
      _selected.length != _original.length || !_selected.containsAll(_original);

  @override
  Widget build(BuildContext context) {
    final milestoneState = ref.watch(
      planningMilestonesProvider((widget.application, widget.plan.id)),
    );
    final linkState = ref.watch(
      planningMilestoneTaskAssociationsProvider((
        widget.application,
        widget.plan.id,
      )),
    );
    if (!_initialized && linkState.hasValue) {
      _selected
        ..clear()
        ..addAll(
          linkState.requireValue
              .where((link) => link.stepId == widget.step.id)
              .map((link) => link.milestoneId),
        );
      _original = {..._selected};
      _initialized = true;
    }
    return PopScope<bool>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Link milestones',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: TogetherSpacing.x4),
                Text(
                  widget.step.title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: TogetherSpacing.x12),
                if (!milestoneState.hasValue || !_initialized)
                  const TogetherLoadingState(label: 'Loading milestones')
                else if (milestoneState.requireValue.isEmpty)
                  const TogetherCard(
                    child: Text(
                      'Create a milestone before linking it to a task.',
                    ),
                  )
                else
                  for (final milestone in milestoneState.requireValue)
                    CheckboxListTile(
                      value: _selected.contains(milestone.id),
                      title: Text(milestone.name),
                      subtitle: Text(
                        '${milestone.status == PlanMilestoneStatus.reached ? 'Reached' : 'Upcoming'} · '
                        '${milestone.targetDate == null ? 'Date not decided' : context.formatCalendarDate(DateTime(milestone.targetDate!.year, milestone.targetDate!.month, milestone.targetDate!.day))}',
                      ),
                      onChanged: _saving
                          ? null
                          : (value) => setState(() {
                              if (value == true) {
                                _selected.add(milestone.id);
                              } else {
                                _selected.remove(milestone.id);
                              }
                            }),
                    ),
                if (_error != null) ...[
                  const SizedBox(height: TogetherSpacing.x8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: TogetherSpacing.x12),
                Row(
                  children: [
                    Expanded(
                      child: TogetherButton(
                        label: 'Cancel',
                        variant: TogetherButtonVariant.secondary,
                        onPressed: _saving ? null : _requestClose,
                      ),
                    ),
                    const SizedBox(width: TogetherSpacing.x8),
                    Expanded(
                      child: TogetherButton(
                        label: 'Save links',
                        onPressed: _saving || !_initialized ? null : _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .replaceStepMilestones(
            planId: widget.plan.id,
            stepId: widget.step.id,
            milestoneIds: _selected.toList(),
          );
      if (mounted) {
        _allowPop = true;
        Navigator.pop(context, true);
      }
    } on RepositoryFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = switch (failure.code) {
            RepositoryFailureCode.notFound =>
              'The plan, task or milestone is no longer available.',
            RepositoryFailureCode.conflict ||
            RepositoryFailureCode.constraintViolation =>
              'These links cannot be changed in the current plan state.',
            _ => 'Milestone links could not be saved. Your selection is still here.',
          };
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Milestone links could not be saved. Your selection is still here.';
        });
      }
    }
  }

  Future<void> _requestClose() async {
    if (_saving || !mounted) return;
    if (_dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Discard link changes?'),
          content: const Text('Your unsaved milestone links will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    _allowPop = true;
    Navigator.pop(context, false);
  }
}

final class PlanTaskEditorSheet extends ConsumerStatefulWidget {
  const PlanTaskEditorSheet({
    super.key,
    required this.application,
    required this.plan,
    required this.idGenerator,
    this.existing,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final UuidV4Generator idGenerator;
  final PlanStep? existing;

  @override
  ConsumerState<PlanTaskEditorSheet> createState() =>
      _PlanTaskEditorSheetState();
}

class _PlanTaskEditorSheetState extends ConsumerState<PlanTaskEditorSheet> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  late final UuidV4 _draftId;
  Set<UuidV4> _selectedPrerequisites = {};
  bool _prerequisitesInitialized = false;
  bool _prerequisitesExpanded = false;
  bool _required = true;
  PlanStepPriority _priority = PlanStepPriority.normal;
  LocalDate? _deadline;
  bool _organizationExpanded = false;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  String? _titleError;
  String? _error;

  bool get _canChangePrerequisites {
    final task = widget.existing;
    return task == null ||
        (task.status == PlanStepStatus.pending &&
            !task.hasCompletionHistory &&
            task.recordedActionId == null &&
            task.scheduleRevisions.isEmpty);
  }

  @override
  void initState() {
    super.initState();
    final task = widget.existing;
    _draftId = task?.id ?? widget.idGenerator.next();
    if (task != null) {
      _title.text = task.title;
      _notes.text = task.notes ?? '';
      _required = task.isRequired;
      _priority = task.priority;
      _deadline = task.deadline;
    }
    _title.addListener(_onChanged);
    _notes.addListener(_onChanged);
  }

  @override
  void dispose() {
    _title.removeListener(_onChanged);
    _notes.removeListener(_onChanged);
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {
      _dirty = true;
      _error = null;
      if (_title.text.trim().isNotEmpty) _titleError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final allStepsState = ref.watch(
      planningStepsProvider((widget.application, widget.plan.id)),
    );
    final dependencyState = ref.watch(
      planningDependenciesProvider((widget.application, widget.plan.id)),
    );
    final currentDependencies = dependencyState.asData?.value;
    if (!_prerequisitesInitialized && currentDependencies != null) {
      _selectedPrerequisites = currentDependencies
          .where((edge) => edge.dependentStepId == _draftId)
          .map((edge) => edge.prerequisiteStepId)
          .toSet();
      _prerequisitesInitialized = true;
      _prerequisitesExpanded = _selectedPrerequisites.isNotEmpty;
    }
    return PopScope<bool>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(bottom: insets),
        child: LayoutBuilder(
          builder: (context, constraints) => ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (constraints.maxHeight - insets).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Material(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(TogetherRadius.large),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      key: const ValueKey('plan-task-editor-content'),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                      children: [
                        Text(
                          widget.existing == null ? 'Add task' : 'Edit task',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: TogetherSpacing.x4),
                        Text(
                          widget.existing == null
                              ? 'Choose one helpful next step.'
                              : 'Update this preparation task.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: TogetherSpacing.x24),
                        TogetherTextField(
                          key: const ValueKey('plan-task-title'),
                          controller: _title,
                          label: 'Task name',
                          hint: 'For example, choose a place',
                          error: _titleError,
                          enabled: !_saving,
                        ),
                        const SizedBox(height: TogetherSpacing.x16),
                        TogetherTextField(
                          key: const ValueKey('plan-task-notes'),
                          controller: _notes,
                          label: 'Notes (optional)',
                          hint: 'Anything you want to remember',
                          maxLines: 4,
                          enabled: !_saving,
                        ),
                        const SizedBox(height: TogetherSpacing.x8),
                        SwitchListTile.adaptive(
                          key: const ValueKey('plan-task-required'),
                          contentPadding: EdgeInsets.zero,
                          value: _required,
                          onChanged: _saving
                              ? null
                              : (value) => setState(() {
                                  _required = value;
                                  _dirty = true;
                                }),
                          title: const Text('Required for plan completion'),
                          subtitle: const Text(
                            'Optional tasks do not block completing the plan.',
                          ),
                        ),
                        const SizedBox(height: TogetherSpacing.x8),
                        ExpansionTile(
                          key: const ValueKey('task-prerequisites-section'),
                          initiallyExpanded: _prerequisitesExpanded,
                          onExpansionChanged: (value) =>
                              setState(() => _prerequisitesExpanded = value),
                          title: const Text('Prerequisites (optional)'),
                          subtitle: Text(
                            _selectedPrerequisites.isEmpty
                                ? 'Choose tasks that need to be completed first.'
                                : '${_selectedPrerequisites.length} prerequisite${_selectedPrerequisites.length == 1 ? '' : 's'} selected',
                          ),
                          childrenPadding: const EdgeInsets.only(
                            bottom: TogetherSpacing.x12,
                          ),
                          children: [
                            if (!_prerequisitesInitialized)
                              const Padding(
                                padding: EdgeInsets.all(12),
                                child: LinearProgressIndicator(),
                              )
                            else
                              allStepsState.when(
                                data: (allSteps) => dependencyState.when(
                                  data: (edges) =>
                                      _prerequisiteChoices(allSteps, edges),
                                  loading: () => const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: LinearProgressIndicator(),
                                  ),
                                  error: (_, _) => const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text(
                                      'Task prerequisites are unavailable. Try again.',
                                    ),
                                  ),
                                ),
                                loading: () => const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: LinearProgressIndicator(),
                                ),
                                error: (_, _) => const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    'Plan tasks are unavailable. Try again.',
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: TogetherSpacing.x8),
                        ExpansionTile(
                          key: const ValueKey('task-organization-section'),
                          initiallyExpanded: _organizationExpanded,
                          onExpansionChanged: (value) =>
                              setState(() => _organizationExpanded = value),
                          title: const Text('Organization'),
                          childrenPadding: const EdgeInsets.only(
                            bottom: TogetherSpacing.x12,
                          ),
                          children: [
                            TogetherDropdownField<PlanStepPriority>(
                              key: const ValueKey('task-priority'),
                              label: 'Priority',
                              value: _priority,
                              options: const [
                                TogetherDropdownOption(
                                  value: PlanStepPriority.low,
                                  label: 'Low',
                                ),
                                TogetherDropdownOption(
                                  value: PlanStepPriority.normal,
                                  label: 'Normal',
                                ),
                                TogetherDropdownOption(
                                  value: PlanStepPriority.high,
                                  label: 'High',
                                ),
                              ],
                              onChanged: _saving
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(() {
                                          _priority = value;
                                          _dirty = true;
                                        });
                                      }
                                    },
                            ),
                            const SizedBox(height: TogetherSpacing.x16),
                            TogetherDateField(
                              key: const ValueKey('task-deadline'),
                              label: 'Deadline (optional)',
                              value: _deadline == null
                                  ? null
                                  : context.formatCalendarDate(
                                      DateTime(
                                        _deadline!.year,
                                        _deadline!.month,
                                        _deadline!.day,
                                      ),
                                    ),
                              placeholder: 'No deadline',
                              onClear: _deadline == null
                                  ? null
                                  : () => setState(() {
                                      _deadline = null;
                                      _dirty = true;
                                    }),
                              onPressed: _saving ? null : _selectDeadline,
                            ),
                            if (_deadline != null &&
                                widget.plan.scheduleAnchor.date != null &&
                                _deadline!.compareTo(
                                      widget.plan.scheduleAnchor.date!,
                                    ) >
                                    0) ...[
                              const SizedBox(height: TogetherSpacing.x8),
                              const Text(
                                'This deadline is after the plan date. You can still save it.',
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_error case final error?) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                error,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                            const SizedBox(height: TogetherSpacing.x8),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: TogetherButton(
                                  label: 'Cancel',
                                  variant: TogetherButtonVariant.outlined,
                                  onPressed: _saving ? null : _requestClose,
                                ),
                              ),
                              const SizedBox(width: TogetherSpacing.x12),
                              Expanded(
                                child: TogetherButton(
                                  key: const ValueKey('save-plan-task'),
                                  label: 'Save task',
                                  loading: _saving,
                                  onPressed:
                                      _saving || !_prerequisitesInitialized
                                      ? null
                                      : _save,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _prerequisiteChoices(
    List<PlanStep> allSteps,
    List<PlanStepDependency> dependencies,
  ) {
    final graphSteps = allSteps.any((step) => step.id == _draftId)
        ? allSteps
        : [
            ...allSteps,
            PlanStep(
              id: _draftId,
              planId: widget.plan.id,
              title: _title.text.trim().isEmpty
                  ? 'New task'
                  : _title.text.trim(),
              isRequired: _required,
            ),
          ];
    final graph = PlanDependencyGraph(
      widget.plan.id,
      dependencies,
      steps: graphSteps,
    );
    final candidates =
        allSteps
            .where(
              (step) => step.planId == widget.plan.id && step.id != _draftId,
            )
            .toList()
          ..sort((a, b) => a.sequence.compareTo(b.sequence));
    if (candidates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Add another task in this plan to set a prerequisite.'),
      );
    }
    return Column(
      children: [
        for (final candidate in candidates)
          Builder(
            builder: (context) {
              final selected = _selectedPrerequisites.contains(candidate.id);
              final circular =
                  !selected &&
                  graph.wouldIntroduceCycle(
                    prerequisiteStepId: candidate.id,
                    dependentStepId: _draftId,
                  );
              return CheckboxListTile(
                key: ValueKey('task-prerequisite-${candidate.id.value}'),
                value: selected,
                onChanged: _saving || circular || !_canChangePrerequisites
                    ? null
                    : (value) => setState(() {
                        if (value == true) {
                          _selectedPrerequisites.add(candidate.id);
                        } else {
                          _selectedPrerequisites.remove(candidate.id);
                        }
                        _dirty = true;
                        _error = null;
                      }),
                title: Text(candidate.title),
                subtitle: Text(
                  !_canChangePrerequisites
                      ? 'Prerequisites are fixed after this task starts or has protected history.'
                      : circular
                      ? 'Would create a circular dependency.'
                      : _statusLabel(candidate),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              );
            },
          ),
      ],
    );
  }

  Future<void> _selectDeadline() async {
    final today = DateTime.now();
    final initial = _deadline == null
        ? today
        : DateTime(_deadline!.year, _deadline!.month, _deadline!.day);
    final selected = await showTogetherDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
      currentDate: today,
      purposeLabel: 'Select task deadline',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _deadline = LocalDate(selected.year, selected.month, selected.day);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final name = _title.text.trim();
    if (name.isEmpty) {
      setState(() => _titleError = 'Enter a task name.');
      return;
    }
    setState(() {
      _saving = true;
      _titleError = null;
      _error = null;
    });
    final now = UtcInstant.fromDateTime(widget.application.clock());
    try {
      final existing = widget.existing;
      final commands = ref.read(schedulingCommandsProvider(widget.application));
      final PlanStep step;
      if (existing == null) {
        step = PlanStep(
          id: _draftId,
          planId: widget.plan.id,
          title: name,
          notes: _normalizedNotes,
          isRequired: _required,
          priority: _priority,
          deadline: _deadline,
          createdAt: now,
          updatedAt: now,
        );
      } else {
        step = existing.edit(
          title: name,
          notes: _normalizedNotes,
          isRequired: _required,
          at: now,
          priority: _priority,
          deadline: _deadline,
          clearDeadline: _deadline == null,
        );
      }
      await commands.savePlanStepAndDependencies(
        step: step,
        prerequisiteStepIds: _selectedPrerequisites.toList(),
      );
      if (!mounted) return;
      _close(true);
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = switch (failure.code) {
          RepositoryFailureCode.persistenceDisabled =>
            'Planning is not available right now. Your draft is still here.',
          RepositoryFailureCode.storageNotReady ||
          RepositoryFailureCode.temporarilyUnavailable =>
            'Planning is temporarily unavailable. Try saving again.',
          RepositoryFailureCode.conflict => 'This task changed or is protected by its plan. Your draft is still here.',
          RepositoryFailureCode.notFound =>
            'The plan or task could not be found. Your draft is still here.',
          _ => 'The task could not be saved. Your draft is still here.',
        };
      });
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = 'The task could not be saved. Your draft is still here.',
        );
      }
    } finally {
      if (mounted && !_allowPop) setState(() => _saving = false);
    }
  }

  String? get _normalizedNotes {
    final value = _notes.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _requestClose() async {
    if (_saving || !mounted) return;
    if (_dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard task changes?'),
          content: const Text('Your unsaved task changes will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    _close(false);
  }

  void _close(bool saved) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(saved);
    });
  }
}

String _statusLabel(PlanStep task) => switch (task.status) {
  PlanStepStatus.pending => 'Not started',
  PlanStepStatus.inProgress => 'In progress',
  PlanStepStatus.completed => 'Completed',
  PlanStepStatus.skipped =>
    task.requiredSkipApproved ? 'Skipped · approved' : 'Skipped',
  PlanStepStatus.cancelled => 'Cancelled',
};

TogetherPillStyle _statusStyle(PlanStepStatus status) => switch (status) {
  PlanStepStatus.pending => TogetherPillStyle.neutral,
  PlanStepStatus.inProgress => TogetherPillStyle.connection,
  PlanStepStatus.completed => TogetherPillStyle.success,
  PlanStepStatus.skipped => TogetherPillStyle.warning,
  PlanStepStatus.cancelled => TogetherPillStyle.error,
};

IconData _statusIcon(PlanStepStatus status) => switch (status) {
  PlanStepStatus.pending => Icons.radio_button_unchecked_rounded,
  PlanStepStatus.inProgress => Icons.pending_outlined,
  PlanStepStatus.completed => Icons.check_circle_outline_rounded,
  PlanStepStatus.skipped => Icons.skip_next_rounded,
  PlanStepStatus.cancelled => Icons.cancel_outlined,
};

enum _PlanTaskFilter { all, open, completed, highPriority, ready, blocked }

extension on _PlanTaskFilter {
  String get label => switch (this) {
    _PlanTaskFilter.all => 'All',
    _PlanTaskFilter.open => 'Open',
    _PlanTaskFilter.completed => 'Completed',
    _PlanTaskFilter.highPriority => 'High priority',
    _PlanTaskFilter.ready => 'Ready',
    _PlanTaskFilter.blocked => 'Blocked',
  };
}

enum _PlanTaskSort { myOrder, deadlineFirst, priorityFirst }

String _priorityLabel(PlanStepPriority priority) => switch (priority) {
  PlanStepPriority.low => 'Low priority',
  PlanStepPriority.normal => 'Normal priority',
  PlanStepPriority.high => 'High priority',
};

TogetherPillStyle _priorityStyle(PlanStepPriority priority) =>
    switch (priority) {
      PlanStepPriority.high => TogetherPillStyle.warning,
      PlanStepPriority.normal => TogetherPillStyle.neutral,
      PlanStepPriority.low => TogetherPillStyle.neutral,
    };
