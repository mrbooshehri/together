import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';

/// Shared task collection and command boundary for Simple and Special Plans.
final class PlanTaskManagementSection extends ConsumerStatefulWidget {
  const PlanTaskManagementSection({
    super.key,
    required this.application,
    required this.plan,
    required this.steps,
    required this.idGenerator,
    required this.heading,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final AsyncValue<List<PlanStep>> steps;
  final UuidV4Generator idGenerator;
  final String heading;

  @override
  ConsumerState<PlanTaskManagementSection> createState() =>
      _PlanTaskManagementSectionState();
}

class _PlanTaskManagementSectionState
    extends ConsumerState<PlanTaskManagementSection>
    with AutomaticKeepAliveClientMixin<PlanTaskManagementSection> {
  bool _busy = false;
  String? _error;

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
              : Column(
                  children: [
                    for (final item in items) ...[
                      _taskCard(item),
                      const SizedBox(height: TogetherSpacing.x12),
                    ],
                  ],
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

  Widget _taskCard(PlanStep task) => TogetherCard(
    padding: EdgeInsets.zero,
    child: InkWell(
      key: ValueKey('plan-task-card-${task.id.value}'),
      borderRadius: BorderRadius.circular(TogetherRadius.large),
      onTap: _busy ? null : () => unawaited(_showDetails(task)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Row(
          children: [
            if ((task.status == PlanStepStatus.completed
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
                    ],
                  ),
                ],
              ),
            ),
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

  Future<void> _showDetails(PlanStep task) async {
    final action = await showTogetherModal<_PlanTaskAction>(
      context,
      (_) => PlanTaskDetailsSheet(
        task: task,
        canEdit: _canEditTask(task),
        canComplete: _canCompleteTask,
        canReopen: _canReopenTask,
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _PlanTaskAction.edit:
        await _editTask(existing: task);
      case _PlanTaskAction.complete:
        await _complete(task);
      case _PlanTaskAction.reopen:
        await _reopen(task);
      case _PlanTaskAction.delete:
        await _delete(task);
    }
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

enum _PlanTaskAction { edit, complete, reopen, delete }

final class PlanTaskDetailsSheet extends StatelessWidget {
  const PlanTaskDetailsSheet({
    super.key,
    required this.task,
    required this.canEdit,
    required this.canComplete,
    required this.canReopen,
  });

  final PlanStep task;
  final bool canEdit;
  final bool canComplete;
  final bool canReopen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = task.createdAt == null
        ? null
        : DateFormat.yMMMd().format(task.createdAt!.toDateTime().toLocal());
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
                ],
              ),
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
                  onPressed: () => Navigator.pop(context, _PlanTaskAction.edit),
                ),
              if ((task.status == PlanStepStatus.completed
                      ? canReopen
                      : canComplete) &&
                  (task.status == PlanStepStatus.pending ||
                      task.status == PlanStepStatus.inProgress ||
                      task.status == PlanStepStatus.completed)) ...[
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
                    task.status == PlanStepStatus.completed
                        ? _PlanTaskAction.reopen
                        : _PlanTaskAction.complete,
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
                  onPressed: () =>
                      Navigator.pop(context, _PlanTaskAction.delete),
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
  bool _required = true;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  String? _titleError;
  String? _error;

  @override
  void initState() {
    super.initState();
    final task = widget.existing;
    if (task != null) {
      _title.text = task.title;
      _notes.text = task.notes ?? '';
      _required = task.isRequired;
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
                        if (_error case final error?) ...[
                          const SizedBox(height: TogetherSpacing.x12),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              error,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                      child: Row(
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
                              onPressed: _saving ? null : _save,
                            ),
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
      if (existing == null) {
        await commands.createPlanStep(
          PlanStep(
            id: widget.idGenerator.next(),
            planId: widget.plan.id,
            title: name,
            notes: _normalizedNotes,
            isRequired: _required,
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        await commands.updatePlanStep(
          existing.edit(
            title: name,
            notes: _normalizedNotes,
            isRequired: _required,
            at: now,
          ),
        );
      }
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
