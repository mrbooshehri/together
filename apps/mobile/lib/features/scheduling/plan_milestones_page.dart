import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';
import 'plan_task_management.dart';

enum _MilestoneFilter { all, upcoming, reached }

enum _MilestoneAction { edit, manageTasks, openTask, reached, reopen, delete }

final class _MilestoneDetailsIntent {
  const _MilestoneDetailsIntent(this.action, {this.stepId});

  final _MilestoneAction action;
  final UuidV4? stepId;
}

/// Milestones are a child page in Planning and remain independent of tasks.
final class PlanMilestonesPage extends ConsumerStatefulWidget {
  const PlanMilestonesPage({
    super.key,
    required this.application,
    required this.plan,
    required this.idGenerator,
    required this.onProfile,
    this.initialMilestoneId,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final UuidV4Generator idGenerator;
  final VoidCallback onProfile;
  final UuidV4? initialMilestoneId;

  @override
  ConsumerState<PlanMilestonesPage> createState() => _PlanMilestonesPageState();
}

class _PlanMilestonesPageState extends ConsumerState<PlanMilestonesPage> {
  _MilestoneFilter _filter = _MilestoneFilter.all;
  bool _busy = false;
  String? _error;
  bool _initialMilestoneHandled = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      planningMilestonesProvider((widget.application, widget.plan.id)),
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey<String>('special-plan-milestones'),
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            TogetherSecondaryPageHeader(
              onBack: () => Navigator.of(context).pop(),
              onProfile: widget.onProfile,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Milestones',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              'Celebrate the steps along the way.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            Text(
              widget.plan.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            state.when(
              loading: () => const TogetherCard(
                child: TogetherLoadingState(label: 'Loading milestones'),
              ),
              error: (_, _) => TogetherEmptyState(
                icon: Icons.flag_outlined,
                title: 'Milestones are unavailable right now.',
                description: 'Try again when Planning is available.',
              ),
              data: (items) {
                _openInitialMilestone(items);
                return _collection(items);
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: TogetherSpacing.x12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openInitialMilestone(List<PlanMilestone> milestones) {
    final id = widget.initialMilestoneId;
    if (_initialMilestoneHandled || id == null) return;
    final milestone = milestones.where((item) => item.id == id).firstOrNull;
    if (milestone == null) return;
    _initialMilestoneHandled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_showDetails(milestone));
    });
  }

  Widget _collection(List<PlanMilestone> values) {
    final sorted = [...values]..sort(_compareMilestone);
    final reached = sorted
        .where((item) => item.status == PlanMilestoneStatus.reached)
        .length;
    final visible = sorted
        .where(
          (item) => switch (_filter) {
            _MilestoneFilter.all => true,
            _MilestoneFilter.upcoming =>
              item.status == PlanMilestoneStatus.upcoming,
            _MilestoneFilter.reached =>
              item.status == PlanMilestoneStatus.reached,
          },
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summaryCard(reached, sorted.length),
        const SizedBox(height: TogetherSpacing.x16),
        Row(
          children: [
            Expanded(
              child: Text(
                'Your milestones',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TogetherButton(
              key: const ValueKey('add-milestone'),
              label: 'Add milestone',
              leading: Icons.add_rounded,
              variant: TogetherButtonVariant.secondary,
              onPressed: _busy ? null : () => _editMilestone(),
            ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x8),
        Wrap(
          spacing: TogetherSpacing.x8,
          children: [
            for (final item in _MilestoneFilter.values)
              ChoiceChip(
                label: Text(switch (item) {
                  _MilestoneFilter.all => 'All',
                  _MilestoneFilter.upcoming => 'Upcoming',
                  _MilestoneFilter.reached => 'Reached',
                }),
                selected: _filter == item,
                onSelected: (_) => setState(() => _filter = item),
              ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x12),
        if (sorted.isEmpty)
          TogetherEmptyState(
            icon: Icons.flag_outlined,
            title: 'No milestones yet.',
            description: 'Mark meaningful moments along the way.',
            action: TogetherResponsiveEmptyAction(
              label: 'Add milestone',
              leadingSymbol: TogetherSymbol.plus,
              onPressed: _busy ? null : () => _editMilestone(),
            ),
          )
        else if (visible.isEmpty)
          TogetherEmptyState(
            icon: _filter == _MilestoneFilter.reached
                ? Icons.flag_outlined
                : Icons.event_available_outlined,
            title: _filter == _MilestoneFilter.reached
                ? 'No milestones reached yet.'
                : 'No upcoming milestones.',
            description: 'Choose another filter to see all milestones.',
          )
        else
          for (final item in visible) ...[
            _milestoneCard(item),
            const SizedBox(height: TogetherSpacing.x12),
          ],
      ],
    );
  }

  Widget _summaryCard(int reached, int total) => TogetherGradientCard(
    gradient: TogetherGradient.moments,
    child: Row(
      children: [
        const Icon(Icons.flag_rounded),
        const SizedBox(width: TogetherSpacing.x12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Milestones',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: TogetherColors.ink),
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text('$reached of $total reached'),
              if (total == 0) ...[
                const SizedBox(height: TogetherSpacing.x4),
                const Text('A meaningful moment can be a milestone.'),
              ],
            ],
          ),
        ),
        if (total > 0) ...[
          SizedBox.square(
            dimension: 42,
            child: CircularProgressIndicator(
              key: const ValueKey('milestone-page-progress'),
              value: reached / total,
              strokeWidth: 4,
              backgroundColor: TogetherColors.ink.withValues(alpha: 0.14),
              color: TogetherColors.sage,
              semanticsLabel: 'Milestone progress',
            ),
          ),
          const SizedBox(width: TogetherSpacing.x8),
        ],
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );

  Widget _milestoneCard(PlanMilestone milestone) => TogetherCard(
    onTap: _busy ? null : () => _showDetails(milestone),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: milestone.status == PlanMilestoneStatus.reached
                ? TogetherColors.sage.withValues(alpha: .22)
                : TogetherColors.cream,
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
          ),
          child: Icon(
            milestone.status == PlanMilestoneStatus.reached
                ? Icons.flag_rounded
                : Icons.outlined_flag_rounded,
          ),
        ),
        const SizedBox(width: TogetherSpacing.x12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                milestone.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                milestone.targetDate == null
                    ? 'Date not decided'
                    : context.formatCalendarDate(
                        _asDateTime(milestone.targetDate!),
                      ),
              ),
            ],
          ),
        ),
        TogetherPill(
          label: milestone.status == PlanMilestoneStatus.reached
              ? 'Reached'
              : 'Upcoming',
          style: milestone.status == PlanMilestoneStatus.reached
              ? TogetherPillStyle.success
              : TogetherPillStyle.moments,
        ),
        const SizedBox(width: TogetherSpacing.x4),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );

  Future<void> _editMilestone({PlanMilestone? existing}) async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => PlanMilestoneEditorSheet(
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

  Future<void> _showDetails(PlanMilestone milestone) async {
    final intent = await showTogetherModal<_MilestoneDetailsIntent>(
      context,
      (_) => PlanMilestoneDetailsSheet(
        milestone: milestone,
        application: widget.application,
      ),
    );
    if (!mounted || intent == null) return;
    switch (intent.action) {
      case _MilestoneAction.edit:
        await _editMilestone(existing: milestone);
      case _MilestoneAction.manageTasks:
        await _manageTasks(milestone);
      case _MilestoneAction.openTask:
        if (intent.stepId != null) await _openTaskDetails(intent.stepId!);
      case _MilestoneAction.reached:
        final linkedIds =
            (await ref.read(
                  planningMilestoneTaskAssociationsProvider((
                    widget.application,
                    widget.plan.id,
                  )).future,
                ))
                .where((link) => link.milestoneId == milestone.id)
                .map((link) => link.stepId)
                .toSet();
        final linkedTasks = await ref.read(
          planningStepsProvider((widget.application, widget.plan.id)).future,
        );
        final unfinished = linkedTasks.any(
          (task) =>
              linkedIds.contains(task.id) &&
              (task.status == PlanStepStatus.pending ||
                  task.status == PlanStepStatus.inProgress),
        );
        if (unfinished) {
          if (!mounted) return;
          final confirmed = await showTogetherDialog<bool>(
            context,
            builder: (context) => AlertDialog(
              title: const Text('Some preparation is unfinished'),
              content: const Text(
                'You can still mark this milestone as reached. The linked tasks will remain unchanged.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Keep upcoming'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Mark as reached'),
                ),
              ],
            ),
          );
          if (confirmed != true || !mounted) return;
        }
        await _mutate(
          () => ref
              .read(schedulingCommandsProvider(widget.application))
              .reachPlanMilestone(
                planId: widget.plan.id,
                milestoneId: milestone.id,
                eventId: widget.idGenerator.next(),
                at: UtcInstant.fromDateTime(widget.application.clock()),
              ),
        );
      case _MilestoneAction.reopen:
        await _mutate(
          () => ref
              .read(schedulingCommandsProvider(widget.application))
              .reopenPlanMilestone(
                planId: widget.plan.id,
                milestoneId: milestone.id,
                eventId: widget.idGenerator.next(),
                at: UtcInstant.fromDateTime(widget.application.clock()),
              ),
        );
      case _MilestoneAction.delete:
        final confirmed = await showTogetherDialog<bool>(
          context,
          builder: (context) => AlertDialog(
            title: const Text('Delete milestone?'),
            content: const Text(
              'This removes the milestone and its achievement history.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep milestone'),
              ),
              FilledButton(
                key: const ValueKey('confirm-delete-milestone'),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete milestone'),
              ),
            ],
          ),
        );
        if (confirmed == true && mounted) {
          await _mutate(
            () => ref
                .read(schedulingCommandsProvider(widget.application))
                .deletePlanMilestone(
                  planId: widget.plan.id,
                  milestoneId: milestone.id,
                ),
          );
        }
    }
  }

  Future<void> _manageTasks(PlanMilestone milestone) async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => _MilestoneTaskLinksSheet(
        application: widget.application,
        plan: widget.plan,
        milestone: milestone,
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (saved == true && mounted) setState(() => _error = null);
  }

  Future<void> _openTaskDetails(UuidV4 stepId) async {
    final steps = await ref.read(
      planningStepsProvider((widget.application, widget.plan.id)).future,
    );
    final task = steps.where((item) => item.id == stepId).firstOrNull;
    if (!mounted || task == null) return;
    final dependencies = await ref.read(
      planningDependenciesProvider((widget.application, widget.plan.id)).future,
    );
    if (!mounted) return;
    final graph = PlanDependencyGraph(
      widget.plan.id,
      dependencies,
      steps: steps,
    );
    await showTogetherModal<PlanTaskDetailsIntent>(
      context,
      (_) => PlanTaskDetailsSheet(
        application: widget.application,
        showMilestones: false,
        task: task,
        allSteps: steps,
        dependencies: dependencies,
        readiness: graph.readinessFor(task.id)!,
        canEdit: false,
        canStart: false,
        canComplete: false,
        canReopen: false,
      ),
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
      if (mounted) {
        setState(
          () => _error = switch (failure.code) {
            RepositoryFailureCode.notFound =>
              'This milestone is no longer available.',
            RepositoryFailureCode.conflict =>
              'The plan cannot be changed in its current state.',
            _ => 'The milestone could not be updated. Try again.',
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'The milestone could not be updated. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

final class PlanMilestoneEditorSheet extends ConsumerStatefulWidget {
  const PlanMilestoneEditorSheet({
    super.key,
    required this.application,
    required this.plan,
    required this.idGenerator,
    this.existing,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final UuidV4Generator idGenerator;
  final PlanMilestone? existing;

  @override
  ConsumerState<PlanMilestoneEditorSheet> createState() =>
      _PlanMilestoneEditorSheetState();
}

class _PlanMilestoneEditorSheetState
    extends ConsumerState<PlanMilestoneEditorSheet> {
  final _name = TextEditingController();
  final _notes = TextEditingController();
  late final UuidV4 _id;
  LocalDate? _date;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  String? _nameError;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _id = existing?.id ?? widget.idGenerator.next();
    if (existing != null) {
      _name.text = existing.name;
      _notes.text = existing.notes ?? '';
      _date = existing.targetDate;
    }
    _name.addListener(_changed);
    _notes.addListener(_changed);
  }

  @override
  void dispose() {
    _name.removeListener(_changed);
    _notes.removeListener(_changed);
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {
      _dirty = true;
      _error = null;
      if (_name.text.trim().isNotEmpty) _nameError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final targetDate = widget.plan.scheduleAnchor.date;
    final laterThanPlan =
        _date != null && targetDate != null && _date!.compareTo(targetDate) > 0;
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
                      key: const ValueKey('milestone-editor-content'),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                      children: [
                        Text(
                          widget.existing == null
                              ? 'Add milestone'
                              : 'Edit milestone',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: TogetherSpacing.x4),
                        const Text('Give a meaningful step a name.'),
                        const SizedBox(height: TogetherSpacing.x24),
                        TogetherTextField(
                          key: const ValueKey('milestone-name'),
                          controller: _name,
                          label: 'Milestone name',
                          hint: 'For example, choose a date together',
                          error: _nameError,
                          enabled: !_saving,
                        ),
                        const SizedBox(height: TogetherSpacing.x16),
                        TogetherDateField(
                          key: const ValueKey('milestone-target-date'),
                          label: 'Target date (optional)',
                          value: _date == null
                              ? null
                              : context.formatCalendarDate(_asDateTime(_date!)),
                          placeholder: 'Date not decided',
                          onPressed: _saving ? null : _selectDate,
                          onClear: _date == null || _saving
                              ? null
                              : () => setState(() {
                                  _date = null;
                                  _dirty = true;
                                }),
                          clearLabel: 'Clear target date',
                        ),
                        if (laterThanPlan) ...[
                          const SizedBox(height: TogetherSpacing.x8),
                          const Text(
                            'This target is after the plan date. You can still save it.',
                          ),
                        ],
                        const SizedBox(height: TogetherSpacing.x16),
                        TogetherTextField(
                          key: const ValueKey('milestone-notes'),
                          controller: _notes,
                          label: 'Notes (optional)',
                          hint: 'Details you want to remember',
                          maxLines: 4,
                          enabled: !_saving,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: TogetherSpacing.x12),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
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
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        24,
                        12,
                        24,
                        16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TogetherButton(
                              label: 'Cancel',
                              variant: TogetherButtonVariant.secondary,
                              onPressed: _saving ? null : _requestClose,
                              fullWidth: true,
                            ),
                          ),
                          const SizedBox(width: TogetherSpacing.x12),
                          Expanded(
                            child: TogetherButton(
                              label: 'Save milestone',
                              onPressed: _saving ? null : _save,
                              loading: _saving,
                              fullWidth: true,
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

  Future<void> _selectDate() async {
    final current = _date;
    final now = widget.application.clock();
    final initial = current == null
        ? DateTime(now.year, now.month, now.day)
        : _asDateTime(current);
    final selected = await showTogetherDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
      currentDate: DateTime(now.year, now.month, now.day),
      purposeLabel: 'Select milestone target date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _date = LocalDate(selected.year, selected.month, selected.day);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Enter a milestone name.');
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
      _error = null;
    });
    final existing = widget.existing;
    final now = UtcInstant.fromDateTime(widget.application.clock());
    final at = existing == null || now.compareTo(existing.updatedAt) > 0
        ? now
        : UtcInstant.fromMicrosecondsSinceEpoch(
            existing.updatedAt.microsecondsSinceEpoch + 1,
          );
    final milestone = existing == null
        ? PlanMilestone(
            id: _id,
            planId: widget.plan.id,
            name: name,
            targetDate: _date,
            notes: _notes.text,
            status: PlanMilestoneStatus.upcoming,
            createdAt: at,
            updatedAt: at,
          )
        : existing.edit(
            name: name,
            targetDate: _date,
            notes: _notes.text,
            at: at,
          );
    try {
      final commands = ref.read(schedulingCommandsProvider(widget.application));
      if (existing == null) {
        await commands.createPlanMilestone(milestone);
      } else {
        await commands.updatePlanMilestone(milestone);
      }
      if (!mounted) return;
      _allowPop = true;
      Navigator.of(context).pop(true);
    } on RepositoryFailure catch (failure) {
      if (mounted) {
        setState(
          () => _error = failure.code == RepositoryFailureCode.conflict
              ? 'This plan cannot be changed in its current state.'
              : 'The milestone could not be saved. Your draft is still here.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'The milestone could not be saved. Your draft is still here.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _requestClose() async {
    if (_saving) return;
    if (_dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Discard milestone changes?'),
          content: const Text('Your unsaved milestone details will be lost.'),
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
    if (mounted) Navigator.of(context).pop(false);
  }
}

final class PlanMilestoneDetailsSheet extends ConsumerWidget {
  const PlanMilestoneDetailsSheet({
    super.key,
    required this.milestone,
    required this.application,
  });

  final PlanMilestone milestone;
  final ApplicationSessions application;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = ref.watch(
      planningMilestoneEventsProvider((application, milestone.id)),
    );
    final latestReached = events.asData?.value
        .where((event) => event.type == PlanMilestoneEventType.reached)
        .lastOrNull;
    final links = ref.watch(
      planningMilestoneTaskAssociationsProvider((
        application,
        milestone.planId,
      )),
    );
    final steps = ref.watch(
      planningStepsProvider((application, milestone.planId)),
    );
    final linkedIds = links.asData?.value
        .where((link) => link.milestoneId == milestone.id)
        .map((link) => link.stepId)
        .toSet();
    final linkedTasks = linkedIds == null || !steps.hasValue
        ? const <PlanStep>[]
        : steps.requireValue
              .where((task) => linkedIds.contains(task.id))
              .toList();
    final completedLinked = linkedTasks
        .where((task) => task.status == PlanStepStatus.completed)
        .length;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close milestone details',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              TogetherPill(
                label: milestone.status == PlanMilestoneStatus.reached
                    ? 'Reached'
                    : 'Upcoming',
                style: milestone.status == PlanMilestoneStatus.reached
                    ? TogetherPillStyle.success
                    : TogetherPillStyle.moments,
              ),
              const SizedBox(height: TogetherSpacing.x12),
              Text(milestone.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: TogetherSpacing.x12),
              TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      milestone.targetDate == null
                          ? 'Date not decided'
                          : 'Target ${context.formatCalendarDate(_asDateTime(milestone.targetDate!))}',
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    Text(
                      'Added ${context.formatCalendarDate(milestone.createdAt.toDateTime())}',
                    ),
                    if (milestone.notes != null) ...[
                      const SizedBox(height: TogetherSpacing.x12),
                      Text(milestone.notes!),
                    ],
                    if (latestReached != null) ...[
                      const SizedBox(height: TogetherSpacing.x12),
                      Text(
                        milestone.status == PlanMilestoneStatus.reached
                            ? 'Last reached ${context.formatCalendarDate(latestReached.occurredAt.toDateTime())} · ${DateFormat.jm().format(latestReached.occurredAt.toDateTime())}'
                            : 'Previously reached ${context.formatCalendarDate(latestReached.occurredAt.toDateTime())} · ${DateFormat.jm().format(latestReached.occurredAt.toDateTime())}',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: TogetherSpacing.x16),
              Text('Linked tasks', style: theme.textTheme.titleMedium),
              const SizedBox(height: TogetherSpacing.x8),
              if (linkedIds == null || steps.isLoading)
                const TogetherCard(child: Text('Loading linked tasks'))
              else if (linkedIds.isEmpty)
                const TogetherCard(
                  child: Text('No preparation tasks linked yet.'),
                )
              else
                TogetherCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$completedLinked of ${linkedTasks.length} preparation tasks completed',
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          if (linkedTasks.isNotEmpty)
                            SizedBox.square(
                              dimension: 36,
                              child: CircularProgressIndicator(
                                value: completedLinked / linkedTasks.length,
                                strokeWidth: 3,
                                semanticsLabel: 'Linked task progress',
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: TogetherSpacing.x8),
                      for (final task in linkedTasks) ...[
                        const SizedBox(height: TogetherSpacing.x4),
                        TogetherCard(
                          onTap: () => Navigator.of(context).pop(
                            _MilestoneDetailsIntent(
                              _MilestoneAction.openTask,
                              stepId: task.id,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${task.title} · ${_taskStatusLabel(task.status)}',
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: TogetherSpacing.x8),
              TogetherButton(
                label: 'Manage linked tasks',
                variant: TogetherButtonVariant.secondary,
                leading: Icons.link_rounded,
                onPressed: () => Navigator.of(context).pop(
                  const _MilestoneDetailsIntent(_MilestoneAction.manageTasks),
                ),
                fullWidth: true,
              ),
              const SizedBox(height: TogetherSpacing.x16),
              TogetherButton(
                label: milestone.status == PlanMilestoneStatus.reached
                    ? 'Reopen milestone'
                    : 'Mark as reached',
                leading: milestone.status == PlanMilestoneStatus.reached
                    ? Icons.refresh_rounded
                    : Icons.flag_rounded,
                onPressed: () => Navigator.of(context).pop(
                  _MilestoneDetailsIntent(
                    milestone.status == PlanMilestoneStatus.reached
                        ? _MilestoneAction.reopen
                        : _MilestoneAction.reached,
                  ),
                ),
                fullWidth: true,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              TogetherButton(
                label: 'Edit milestone',
                variant: TogetherButtonVariant.secondary,
                leading: Icons.edit_outlined,
                onPressed: () => Navigator.of(context)
                    .pop(const _MilestoneDetailsIntent(_MilestoneAction.edit)),
                fullWidth: true,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              TogetherButton(
                label: 'Delete milestone',
                variant: TogetherButtonVariant.text,
                leading: Icons.delete_outline_rounded,
                onPressed: () => Navigator.of(
                  context,
                ).pop(const _MilestoneDetailsIntent(_MilestoneAction.delete)),
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _MilestoneTaskLinksSheet extends ConsumerStatefulWidget {
  const _MilestoneTaskLinksSheet({
    required this.application,
    required this.plan,
    required this.milestone,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final PlanMilestone milestone;

  @override
  ConsumerState<_MilestoneTaskLinksSheet> createState() =>
      _MilestoneTaskLinksSheetState();
}

class _MilestoneTaskLinksSheetState
    extends ConsumerState<_MilestoneTaskLinksSheet> {
  final Set<UuidV4> _selected = {};
  Set<UuidV4> _original = {};
  bool _initialized = false;
  bool _saving = false;
  bool _allowPop = false;

  bool get _dirty =>
      _selected.length != _original.length || !_selected.containsAll(_original);

  @override
  Widget build(BuildContext context) {
    final steps = ref.watch(
      planningStepsProvider((widget.application, widget.plan.id)),
    );
    final links = ref.watch(
      planningMilestoneTaskAssociationsProvider((
        widget.application,
        widget.plan.id,
      )),
    );
    if (!_initialized && links.hasValue) {
      _selected
        ..clear()
        ..addAll(
          links.requireValue
              .where((link) => link.milestoneId == widget.milestone.id)
              .map((link) => link.stepId),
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
                  'Link preparation tasks',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: TogetherSpacing.x12),
                if (!steps.hasValue)
                  const TogetherLoadingState(label: 'Loading tasks')
                else if (steps.requireValue.isEmpty)
                  const Text('Add preparation tasks to this plan first.')
                else
                  for (final task in steps.requireValue)
                    CheckboxListTile(
                      value: _selected.contains(task.id),
                      title: Text(task.title),
                      subtitle: Text(_taskStatusLabel(task.status)),
                      onChanged: _saving
                          ? null
                          : (value) => setState(() {
                              if (value == true) {
                                _selected.add(task.id);
                              } else {
                                _selected.remove(task.id);
                              }
                            }),
                    ),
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
                        onPressed: _saving ? null : _save,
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
    setState(() => _saving = true);
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .replaceMilestoneTasks(
            planId: widget.plan.id,
            milestoneId: widget.milestone.id,
            stepIds: _selected.toList(),
          );
      if (mounted) {
        _allowPop = true;
        Navigator.pop(context, true);
      }
    } on RepositoryFailure catch (failure) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_linkFailureMessage(failure.code))),
        );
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
          content: const Text('Your unsaved task links will be lost.'),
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

String _taskStatusLabel(PlanStepStatus status) => switch (status) {
  PlanStepStatus.pending => 'Pending',
  PlanStepStatus.inProgress => 'In progress',
  PlanStepStatus.completed => 'Completed',
  PlanStepStatus.skipped => 'Skipped',
  PlanStepStatus.cancelled => 'Cancelled',
};

String _linkFailureMessage(RepositoryFailureCode code) => switch (code) {
  RepositoryFailureCode.notFound =>
    'A task or milestone is no longer available.',
  RepositoryFailureCode.conflict || RepositoryFailureCode.constraintViolation =>
    'These links cannot be changed in the current plan state.',
  _ => 'The linked tasks could not be updated.',
};

int _compareMilestone(PlanMilestone a, PlanMilestone b) {
  final date = a.targetDate == null
      ? (b.targetDate == null ? 0 : 1)
      : (b.targetDate == null ? -1 : a.targetDate!.compareTo(b.targetDate!));
  if (date != 0) return date;
  final name = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return name != 0 ? name : a.id.value.compareTo(b.id.value);
}

DateTime _asDateTime(LocalDate date) =>
    DateTime(date.year, date.month, date.day);
