import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/insights_goals.dart';
import '../../domain/insights_models.dart';
import '../../domain/recorded_actions.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'personal_goal_providers.dart';
import 'recorded_action_providers.dart';

/// Goals management stays on the application session while the production
/// persistence gate is closed. Progress comes only from effective actions.
class PersonalGoalsPage extends ConsumerStatefulWidget {
  const PersonalGoalsPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
    this.showHeader = true,
    this.embedded = false,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;
  final bool showHeader;
  final bool embedded;

  @override
  ConsumerState<PersonalGoalsPage> createState() => _PersonalGoalsPageState();
}

class _PersonalGoalsPageState extends ConsumerState<PersonalGoalsPage> {
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(
      personalGoalDefinitionsProvider(widget.application),
    );
    final history = ref.watch(
      recordedActionHistoryProvider(widget.application),
    );
    final now = ref.watch(appClockProvider)();
    final definitions = goals.asData?.value;
    final actionHistory = history.asData?.value.history;

    final children = <Widget>[
      if (widget.showHeader) ...[
        TogetherSecondaryPageHeader(
          onBack: widget.onBack,
          onProfile: widget.onProfile,
        ),
        const SizedBox(height: TogetherSpacing.x24),
        Text('Goals', style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: TogetherSpacing.x8),
        Text(
          'Make room for the habits that matter to you.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: TogetherSpacing.x24),
      ],
      if (definitions == null && goals.isLoading)
        const TogetherLoadingState(label: 'Loading goals')
      else if (goals.hasError)
        TogetherErrorState(
          title: 'Goals are unavailable',
          message: 'Your goals could not be loaded. Your existing session remains unchanged.',
          retryLabel: 'Try again',
          onRetry: () => ref.invalidate(
            personalGoalDefinitionsProvider(widget.application),
          ),
        )
      else if (definitions != null)
        _buildGoalList(
          context,
          definitions,
          actionHistory,
          history.hasError,
          now,
        ),
    ];
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const ValueKey('personal-goals-scroll'),
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            widget.bottomPadding,
          ),
          children: children,
        ),
      ),
    );
  }

  Widget _buildGoalList(
    BuildContext context,
    List<PersonalGoal> goals,
    RecordedActionHistory? history,
    bool historyFailed,
    DateTime now,
  ) {
    final active = goals
        .where(
          (goal) =>
              goal.completionMetadata == null &&
              goal.status == PersonalGoalStatus.active,
        )
        .toList(growable: false);
    final paused = goals
        .where(
          (goal) =>
              goal.completionMetadata == null &&
              goal.status == PersonalGoalStatus.paused,
        )
        .toList(growable: false);
    final completed = goals
        .where((goal) => goal.completionMetadata != null)
        .toList(growable: false);
    final visible = _showCompleted ? completed : [...active, ...paused];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (goals.isNotEmpty) ...[
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TogetherContextualAction(
              key: const ValueKey('goals-create'),
              label: 'Create goal',
              icon: TogetherIconography.of(TogetherSymbol.plus),
              onPressed: () => _openForm(context),
            ),
          ),
          const SizedBox(height: TogetherSpacing.x8),
          Wrap(
            spacing: TogetherSpacing.x8,
            runSpacing: TogetherSpacing.x8,
            children: [
              TogetherFilterPill(
                key: const ValueKey('goals-filter-active'),
                label: 'Active',
                selected: !_showCompleted,
                onPressed: () => setState(() => _showCompleted = false),
              ),
              TogetherFilterPill(
                key: const ValueKey('goals-filter-completed'),
                label: 'Completed',
                selected: _showCompleted,
                onPressed: () => setState(() => _showCompleted = true),
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x16),
        ],
        if (!_showCompleted && paused.isNotEmpty) ...[
          Text('Paused goals', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: TogetherSpacing.x8),
        ],
        if (visible.isEmpty)
          TogetherEmptyState(
            key: ValueKey(
              _showCompleted ? 'goals-empty-completed' : 'goals-empty-active',
            ),
            icon: _showCompleted
                ? Icons.check_circle_outline_rounded
                : TogetherIconography.of(TogetherSymbol.flag),
            title: _showCompleted ? 'No completed goals' : 'No goals yet.',
            description: _showCompleted
                ? 'Goals you complete will be kept here.'
                : 'Choose a thoughtful habit you would like to make more room for.',
            action: goals.isEmpty && !_showCompleted
                ? TogetherResponsiveEmptyAction(
                    key: const ValueKey('goals-create'),
                    label: 'Create a goal',
                    leadingSymbol: TogetherSymbol.plus,
                    onPressed: () => _openForm(context),
                  )
                : null,
          )
        else ...[
          for (var index = 0; index < visible.length; index++) ...[
            if (index > 0) const SizedBox(height: TogetherSpacing.x12),
            _GoalCard(
              goal: visible[index],
              history: history,
              historyFailed: historyFailed,
              now: now,
              onTap: () => _openDetails(context, visible[index]),
            ),
          ],
        ],
      ],
    );
  }

  void _openDetails(BuildContext context, PersonalGoal goal) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/goals/details'),
        builder: (_) => PersonalGoalDetailsPage(
          application: widget.application,
          goalId: goal.id,
          onBack: widget.onBack,
          onProfile: widget.onProfile,
          bottomPadding: widget.bottomPadding,
          onEdit: (current) => _openForm(context, existing: current),
        ),
      ),
    );
  }

  void _openForm(BuildContext context, {PersonalGoal? existing}) {
    unawaited(
      showTogetherModal<void>(
        context,
        (_) => _PersonalGoalFormSheet(
          application: widget.application,
          existing: existing,
        ),
        isDismissible: false,
        enableDrag: false,
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.history,
    required this.historyFailed,
    required this.now,
    required this.onTap,
  });

  final PersonalGoal goal;
  final RecordedActionHistory? history;
  final bool historyFailed;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = InsightsGoalCalculator.calculateRecorded(
      goal: goal,
      history: history,
      now: now,
    );
    final count = progress.actionCount;
    final isComplete = goal.completionMetadata != null;
    final isPaused = goal.status == PersonalGoalStatus.paused;
    final period = goal.frequency == InsightsGoalFrequency.weekly
        ? 'This week'
        : 'This month';

    return TogetherCard(
      key: ValueKey('goal-card-${goal.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  goal.title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: TogetherSpacing.x8),
              Icon(
                Icons.chevron_right_rounded,
                semanticLabel: 'View goal details',
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          if (goal.description != null) ...[
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              goal.description!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: TogetherSpacing.x8),
          const SizedBox(height: TogetherSpacing.x4),
          Text(
            '${_categoryLabel(goal.category)} · $period${isPaused
                ? ' · Paused'
                : isComplete
                ? ' · Completed'
                : ''}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (!isComplete) ...[
            const SizedBox(height: TogetherSpacing.x16),
            if (isPaused)
              Text(
                'Progress is paused.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else if (historyFailed || count == null)
              Text(
                historyFailed
                    ? 'Progress is unavailable.'
                    : '— of ${goal.targetCount} actions',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              TogetherProgressIndicator(
                semanticLabel: 'Goal progress',
                semanticValue: '$count of ${goal.targetCount} actions',
                value: progress.ratio,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$count of ${goal.targetCount} ${goal.targetCount == 1 ? 'action' : 'actions'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Text('${((progress.ratio ?? 0) * 100).round()}%'),
                ],
              ),
            ],
          ] else if (goal.completionMetadata != null) ...[
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              'Completed ${_dateLabel(context, goal.completionMetadata!.completedAt.toDateTime())}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PersonalGoalDetailsPage extends ConsumerWidget {
  const PersonalGoalDetailsPage({
    super.key,
    required this.application,
    required this.goalId,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
    required this.onEdit,
  });

  final ApplicationSessions application;
  final UuidV4 goalId;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;
  final ValueChanged<PersonalGoal> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personalGoalDefinitionsProvider(application));
    final history = ref.watch(recordedActionHistoryProvider(application));
    final goal = state.asData?.value
        .where((value) => value.id == goalId)
        .firstOrNull;
    final now = ref.watch(appClockProvider)();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            bottomPadding,
          ),
          children: [
            TogetherSecondaryPageHeader(
              onBack: onBack,
              trailing: goal == null
                  ? null
                  : TogetherOverflowMenu<String>(
                      key: const ValueKey('goal-secondary-actions'),
                      label: 'More actions for this goal',
                      onSelected: (value) {
                        if (value == 'pause') {
                          _togglePaused(context, ref, goal);
                        }
                        if (value == 'delete') {
                          _confirmDelete(context, ref, goal);
                        }
                      },
                      actions: [
                        if (goal.completionMetadata == null)
                          TogetherMenuAction(
                            value: 'pause',
                            label: goal.status == PersonalGoalStatus.paused
                                ? 'Resume goal'
                                : 'Pause goal',
                            icon: goal.status == PersonalGoalStatus.paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                          ),
                        const TogetherMenuAction(
                          value: 'delete',
                          label: 'Delete goal',
                          symbol: TogetherSymbol.trash,
                          destructive: true,
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            if (state.isLoading && goal == null)
              const TogetherLoadingState(label: 'Loading goal')
            else if (goal == null)
              const TogetherErrorState(
                title: 'Goal not found',
                message: 'This goal may have been deleted.',
              )
            else ...[
              Text(goal.title, style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                '${_categoryLabel(goal.category)} · ${goal.completionMetadata != null
                    ? 'Completed'
                    : goal.status == PersonalGoalStatus.paused
                    ? 'Paused'
                    : 'Active'}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: TogetherSpacing.x16),
              _detailsCard(
                context,
                goal,
                history.asData?.value.history,
                history.hasError && !history.hasValue,
                history.isLoading && !history.hasValue,
                now,
              ),
              const SizedBox(height: TogetherSpacing.x16),
              TogetherButton(
                key: ValueKey(
                  goal.completionMetadata == null
                      ? 'goal-mark-complete'
                      : 'goal-reopen',
                ),
                label: goal.completionMetadata == null
                    ? 'Mark complete'
                    : 'Reopen goal',
                leading: goal.completionMetadata == null
                    ? Icons.check_circle_outline_rounded
                    : Icons.refresh_rounded,
                variant: TogetherButtonVariant.primary,
                onPressed: () => _setCompletion(context, ref, goal),
              ),
              TogetherButton(
                key: const ValueKey('goal-edit'),
                label: 'Edit goal',
                leading: Icons.edit_outlined,
                variant: TogetherButtonVariant.text,
                onPressed: () => onEdit(goal),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailsCard(
    BuildContext context,
    PersonalGoal goal,
    RecordedActionHistory? history,
    bool historyFailed,
    bool historyLoading,
    DateTime now,
  ) {
    final progress = InsightsGoalCalculator.calculateRecorded(
      goal: goal,
      history: history,
      now: now,
    );
    final actionCount = progress.actionCount;
    final recentActions = _recentActionsForGoal(goal, history);
    final theme = Theme.of(context);
    final frequency = goal.frequency == InsightsGoalFrequency.weekly
        ? 'week'
        : 'month';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TogetherCard(
          key: const ValueKey('goal-details-progress'),
          variant: TogetherCardVariant.featured,
          featuredColor: theme.extension<TogetherPalette>()!.successBackground,
          contentColor: theme.colorScheme.onSurface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                goal.frequency == InsightsGoalFrequency.weekly
                    ? 'This week'
                    : 'This month',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: TogetherSpacing.x12),
              if (goal.status == PersonalGoalStatus.paused)
                const Text('Progress is paused.')
              else if (historyLoading)
                const Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: TogetherSpacing.x12),
                    Text('Loading recorded actions…'),
                  ],
                )
              else if (historyFailed || actionCount == null)
                const Text('Progress cannot currently be measured.')
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        '$actionCount of ${goal.targetCount}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      '${((progress.ratio ?? 0) * 100).round()}%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Text('Actions recorded', style: theme.textTheme.bodySmall),
                const SizedBox(height: TogetherSpacing.x12),
                TogetherProgressIndicator(
                  semanticLabel: 'Goal progress',
                  semanticValue:
                      '$actionCount of ${goal.targetCount} recorded actions',
                  value: progress.ratio,
                ),
                if (history?.actions.isEmpty ?? false) ...[
                  const SizedBox(height: TogetherSpacing.x8),
                  Text(
                    'No recorded actions yet.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.extension<TogetherPalette>()!.secondaryText,
                    ),
                  ),
                ],
              ],
              if (historyFailed) ...[
                const SizedBox(height: TogetherSpacing.x8),
                Text(
                  'Recorded action history is unavailable right now.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x12),
        if (history != null && recentActions.isNotEmpty) ...[
          const SizedBox(height: TogetherSpacing.x24),
          const TogetherSectionHeader(title: 'Recent recorded actions'),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            key: const ValueKey('goal-details-recent-actions'),
            child: Column(
              children: [
                for (var index = 0; index < recentActions.length; index++) ...[
                  if (index > 0) const Divider(height: TogetherSpacing.x16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 20),
                      const SizedBox(width: TogetherSpacing.x12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(recentActions[index].snapshot.activityName),
                            const SizedBox(height: TogetherSpacing.x4),
                            Text(
                              _dateLabel(
                                context,
                                DateTime(
                                  recentActions[index].originalLocalDate.year,
                                  recentActions[index].originalLocalDate.month,
                                  recentActions[index].originalLocalDate.day,
                                ),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme
                                    .extension<TogetherPalette>()!
                                    .secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: TogetherSpacing.x12),
        TogetherCard(
          key: const ValueKey('goal-details-config'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Goal details', style: theme.textTheme.titleMedium),
              const SizedBox(height: TogetherSpacing.x12),
              Text('Reporting period', style: theme.textTheme.labelLarge),
              Text(
                goal.frequency == InsightsGoalFrequency.weekly
                    ? 'Weekly'
                    : 'Monthly',
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Text('Target', style: theme.textTheme.labelLarge),
              Text(
                '${goal.targetCount} ${goal.targetCount == 1 ? 'action' : 'actions'} per $frequency',
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Text('Category', style: theme.textTheme.labelLarge),
              Text(_categoryLabel(goal.category)),
              if (goal.description != null) ...[
                const SizedBox(height: TogetherSpacing.x12),
                Text('Description', style: theme.textTheme.labelLarge),
                const SizedBox(height: TogetherSpacing.x4),
                Text(goal.description!),
              ],
              const SizedBox(height: TogetherSpacing.x12),
              Text(
                'Created ${_dateLabel(context, goal.createdAt.toDateTime())}',
              ),
              if (goal.completionMetadata != null) ...[
                const SizedBox(height: TogetherSpacing.x8),
                Text(
                  'Completed ${_dateLabel(context, goal.completionMetadata!.completedAt.toDateTime())}',
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _setCompletion(
    BuildContext context,
    WidgetRef ref,
    PersonalGoal goal,
  ) async {
    final next = PersonalGoal(
      id: goal.id,
      title: goal.title,
      description: goal.description,
      category: goal.category,
      targetCount: goal.targetCount,
      frequency: goal.frequency,
      createdAt: goal.createdAt,
      status: goal.status,
      completionMetadata: goal.completionMetadata == null
          ? PersonalGoalCompletionMetadata(
              completedAt: UtcInstant.fromDateTime(
                ref.read(appClockProvider)(),
              ),
            )
          : null,
    );
    await _save(context, ref, next);
  }

  Future<void> _togglePaused(
    BuildContext context,
    WidgetRef ref,
    PersonalGoal goal,
  ) async {
    final next = PersonalGoal(
      id: goal.id,
      title: goal.title,
      description: goal.description,
      category: goal.category,
      targetCount: goal.targetCount,
      frequency: goal.frequency,
      createdAt: goal.createdAt,
      status: goal.status == PersonalGoalStatus.paused
          ? PersonalGoalStatus.active
          : PersonalGoalStatus.paused,
      completionMetadata: goal.completionMetadata,
    );
    await _save(context, ref, next);
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    PersonalGoal next,
  ) async {
    try {
      await ref
          .read(personalGoalCommandsProvider(application))
          .save(next, isNew: false);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Goal updated')));
      }
    } on RepositoryFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_goalFailureMessage(failure, 'updated'))),
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Goal could not be updated. Try again.'),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PersonalGoal goal,
  ) async {
    final confirmed = await showTogetherConfirmation(
      context,
      title: 'Delete this goal?',
      description: '“${goal.title}” will be removed from your goals.',
      safeLabel: 'Keep goal',
      confirmLabel: 'Delete goal',
      destructive: true,
      confirmActionKey: const ValueKey('goal-confirm-delete'),
    );
    if (confirmed != true) return;
    try {
      await ref.read(personalGoalCommandsProvider(application)).delete(goal.id);
      if (context.mounted) onBack();
    } on RepositoryFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_goalFailureMessage(failure, 'deleted'))),
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Goal could not be deleted. Try again.'),
          ),
        );
      }
    }
  }
}

class _PersonalGoalFormSheet extends ConsumerStatefulWidget {
  const _PersonalGoalFormSheet({required this.application, this.existing});

  final ApplicationSessions application;
  final PersonalGoal? existing;

  @override
  ConsumerState<_PersonalGoalFormSheet> createState() =>
      _PersonalGoalFormSheetState();
}

class _PersonalGoalFormSheetState
    extends ConsumerState<_PersonalGoalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late final TextEditingController _target = TextEditingController(
    text: '${widget.existing?.targetCount ?? 2}',
  );
  late InsightsGoalFrequency _frequency =
      widget.existing?.frequency ?? InsightsGoalFrequency.weekly;
  late _GoalCategoryChoice _category = _choiceFor(widget.existing?.category);
  String? _error;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(_markDirty);
    _description.addListener(_markDirty);
    _target.addListener(_markDirty);
  }

  void _markDirty() => _dirty = true;

  void _adjustTarget(int delta) {
    final current = int.tryParse(_target.text.trim());
    if (current == null) return;
    final next = current + delta;
    if (next < 1) return;
    _target.text = '$next';
    _markDirty();
    setState(() {});
  }

  @override
  void dispose() {
    _title.removeListener(_markDirty);
    _description.removeListener(_markDirty);
    _target.removeListener(_markDirty);
    _title.dispose();
    _description.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_requestClose());
    },
    child: LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final inputSurface = theme.brightness == Brightness.dark
            ? TogetherColors.darkCanvas
            : TogetherColors.canvas;
        InputDecoration decoration(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: inputSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: TogetherSpacing.x16,
            vertical: TogetherSpacing.x12,
          ),
        );
        Widget field(String label, Widget input) => Padding(
          padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: theme.textTheme.labelLarge),
              const SizedBox(height: TogetherSpacing.x4),
              input,
            ],
          ),
        );

        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (constraints.maxHeight - keyboardInset).clamp(
                0,
                double.infinity,
              ),
            ),
            child: SafeArea(
              top: false,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        key: const ValueKey('goal-form-scroll'),
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          TogetherSpacing.x24,
                          0,
                          TogetherSpacing.x24,
                          0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              widget.existing == null
                                  ? 'Create a goal'
                                  : 'Edit goal',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: TogetherSpacing.x8),
                            Text(
                              'Progress is based on actions you choose to record.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: TogetherSpacing.x24),
                            field(
                              'Goal name',
                              TextFormField(
                                key: const ValueKey('goal-title-field'),
                                controller: _title,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.next,
                                decoration: decoration(
                                  'For example, make time for a walk',
                                ),
                                validator: (value) =>
                                    value?.trim().isNotEmpty == true
                                    ? null
                                    : 'Enter a goal name.',
                              ),
                            ),
                            field(
                              'Description (optional)',
                              TextFormField(
                                key: const ValueKey('goal-description-field'),
                                controller: _description,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                minLines: 3,
                                maxLines: 5,
                                decoration: decoration('Description'),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: TogetherSpacing.x16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Reporting period',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: TogetherSpacing.x8),
                                  TogetherSegmentedControl<
                                    InsightsGoalFrequency
                                  >(
                                    semanticLabel: 'Goal reporting period',
                                    selected: _frequency,
                                    onSelected: (value) => setState(() {
                                      _frequency = value;
                                      _markDirty();
                                    }),
                                    segments: const [
                                      TogetherSegmentOption(
                                        value: InsightsGoalFrequency.weekly,
                                        label: 'Weekly',
                                      ),
                                      TogetherSegmentOption(
                                        value: InsightsGoalFrequency.monthly,
                                        label: 'Monthly',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            field(
                              _frequency == InsightsGoalFrequency.weekly
                                  ? 'Target actions per week'
                                  : 'Target actions per month',
                              Container(
                                padding: const EdgeInsets.all(
                                  TogetherSpacing.x8,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(
                                    TogetherRadius.medium,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    IconButton.filledTonal(
                                      key: const ValueKey(
                                        'goal-target-decrement',
                                      ),
                                      tooltip: 'Decrease target',
                                      onPressed:
                                          (int.tryParse(_target.text) ?? 1) > 1
                                          ? () => _adjustTarget(-1)
                                          : null,
                                      icon: const Icon(Icons.remove_rounded),
                                    ),
                                    const SizedBox(width: TogetherSpacing.x8),
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextFormField(
                                            key: const ValueKey(
                                              'goal-target-field',
                                            ),
                                            controller: _target,
                                            textAlign: TextAlign.center,
                                            keyboardType: TextInputType.number,
                                            textInputAction:
                                                TextInputAction.done,
                                            onChanged: (_) => setState(() {}),
                                            style: theme.textTheme.headlineSmall
                                                ?.copyWith(
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                    vertical: 4,
                                                  ),
                                            ),
                                            validator: (value) {
                                              final target = int.tryParse(
                                                value?.trim() ?? '',
                                              );
                                              return target != null &&
                                                      target > 0
                                                  ? null
                                                  : 'Enter a number greater than zero.';
                                            },
                                          ),
                                          Text(
                                            (int.tryParse(_target.text) ?? 0) ==
                                                    1
                                                ? 'action'
                                                : 'actions',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: TogetherSpacing.x8),
                                    IconButton.filled(
                                      key: const ValueKey(
                                        'goal-target-increment',
                                      ),
                                      tooltip: 'Increase target',
                                      style: IconButton.styleFrom(
                                        backgroundColor: TogetherColors.sage,
                                        foregroundColor: TogetherColors.ink,
                                      ),
                                      onPressed: () => _adjustTarget(1),
                                      icon: const Icon(Icons.add_rounded),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: TogetherSpacing.x16,
                              ),
                              child: TogetherDropdownField<_GoalCategoryChoice>(
                                key: const ValueKey('goal-category-field'),
                                label: 'Category',
                                value: _category,
                                hint: 'Any category',
                                options: [
                                  for (final choice
                                      in _GoalCategoryChoice.values)
                                    TogetherDropdownOption(
                                      value: choice,
                                      label: choice.label,
                                    ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _category = value);
                                    _markDirty();
                                  }
                                },
                              ),
                            ),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: TogetherSpacing.x16,
                                ),
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _error!,
                                    key: const ValueKey('goal-save-error'),
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      key: const ValueKey('goal-form-footer'),
                      padding: const EdgeInsets.fromLTRB(
                        TogetherSpacing.x24,
                        TogetherSpacing.x16,
                        TogetherSpacing.x24,
                        TogetherSpacing.x16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TogetherButton(
                              key: const ValueKey('goal-cancel'),
                              label: 'Cancel',
                              variant: TogetherButtonVariant.secondary,
                              onPressed: _saving ? null : _requestClose,
                            ),
                          ),
                          const SizedBox(width: TogetherSpacing.x12),
                          Expanded(
                            child: TogetherButton(
                              key: const ValueKey('goal-save'),
                              label: _saving ? 'Saving…' : 'Save goal',
                              onPressed: _saving ? null : _save,
                              fullWidth: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Future<void> _requestClose() async {
    if (_saving) return;
    if (_dirty) {
      final discard = await showTogetherConfirmation(
        context,
        title: 'Discard changes?',
        description: 'Unsaved changes will be lost.',
        safeLabel: 'Keep editing',
        confirmLabel: 'Discard',
        destructive: true,
        barrierDismissible: false,
        safeActionKey: const ValueKey('goal-keep-editing'),
        confirmActionKey: const ValueKey('goal-discard'),
      );
      if (discard != true) return;
    }
    if (mounted) _closeSheet();
  }

  void _closeSheet() {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.existing;
      final id =
          existing?.id ?? ref.read(personalGoalIdGeneratorProvider).next();
      final goal = PersonalGoal(
        id: id,
        title: _title.text,
        description: _description.text,
        category: _category.category,
        targetCount: int.parse(_target.text.trim()),
        frequency: _frequency,
        createdAt:
            existing?.createdAt ??
            UtcInstant.fromDateTime(ref.read(appClockProvider)()),
        status: existing?.status ?? PersonalGoalStatus.active,
        completionMetadata: existing?.completionMetadata,
      );
      await ref
          .read(personalGoalCommandsProvider(widget.application))
          .save(goal, isNew: existing == null);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      setState(() {
        _saving = false;
        _allowPop = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pop();
        messenger?.showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Goal saved' : 'Changes saved'),
          ),
        );
      });
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = switch (failure.code) {
          RepositoryFailureCode.conflict => 'A goal with this identifier already exists. Your draft is still here.',
          RepositoryFailureCode.notFound =>
            'This goal is no longer available. Your draft is still here.',
          _ => 'Your goal could not be saved. Your draft is still here; try again.',
        };
        _saving = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = 'Your goal could not be saved. Your draft is still here; try again.';
        _saving = false;
      });
    }
  }
}

enum _GoalCategoryChoice {
  any(null, 'Any category'),
  communication(InsightsCategory.communication, 'Communication'),
  romance(InsightsCategory.romance, 'Romance'),
  qualityTime(InsightsCategory.qualityTime, 'Quality time'),
  care(InsightsCategory.care, 'Care'),
  surprises(InsightsCategory.surprises, 'Surprises'),
  occasionPreparation(
    InsightsCategory.occasionPreparation,
    'Occasion preparation',
  );

  const _GoalCategoryChoice(this.category, this.label);
  final InsightsCategory? category;
  final String label;
}

_GoalCategoryChoice _choiceFor(InsightsCategory? category) =>
    _GoalCategoryChoice.values.firstWhere(
      (choice) => choice.category == category,
      orElse: () => _GoalCategoryChoice.any,
    );

String _categoryLabel(InsightsCategory? category) => _choiceFor(category).label;

List<RecordedAction> _recentActionsForGoal(
  PersonalGoal goal,
  RecordedActionHistory? history,
) {
  final actions = [...?history?.effectiveActions]
    ..removeWhere(
      (action) =>
          action.occurredAt.compareTo(goal.createdAt) < 0 ||
          (goal.category != null &&
              insightsCategoryFor(action.categoryCode) != goal.category),
    )
    ..sort((left, right) {
      final byDate = right.occurredAt.compareTo(left.occurredAt);
      return byDate != 0 ? byDate : right.id.value.compareTo(left.id.value);
    });
  return List.unmodifiable(actions.take(3));
}

String _goalFailureMessage(RepositoryFailure failure, String action) =>
    failure.code == RepositoryFailureCode.notFound
    ? 'This goal is no longer available and could not be $action.'
    : 'Goal could not be $action. Your other changes are unchanged; try again.';

String _dateLabel(BuildContext context, DateTime date) =>
    context.formatCalendarDate(date.toLocal());

final personalGoalIdGeneratorProvider = Provider<UuidV4Generator>(
  (ref) => SecureUuidV4Generator(),
);
