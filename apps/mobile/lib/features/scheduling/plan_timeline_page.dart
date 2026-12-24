import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../domain/calendar_date_format.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/planning_timeline.dart';
import '../../domain/value_types.dart';
import 'plan_milestones_page.dart';
import 'plan_task_management.dart';
import 'scheduling_data_providers.dart';

enum _TimelineFilter { all, tasks, milestones, planDate }

final class PlanTimelinePage extends ConsumerStatefulWidget {
  const PlanTimelinePage({
    super.key,
    required this.application,
    required this.plan,
    required this.onProfile,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final VoidCallback onProfile;

  @override
  ConsumerState<PlanTimelinePage> createState() => _PlanTimelinePageState();
}

final class _PlanTimelinePageState extends ConsumerState<PlanTimelinePage> {
  _TimelineFilter _filter = _TimelineFilter.all;
  bool _undatedExpanded = true;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(
      planningStepsProvider((widget.application, widget.plan.id)),
    );
    final dependencies = ref.watch(
      planningDependenciesProvider((widget.application, widget.plan.id)),
    );
    final milestones = ref.watch(
      planningMilestonesProvider((widget.application, widget.plan.id)),
    );
    final occasions = ref.watch(planningOccasionsProvider(widget.application));
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey<String>('special-plan-timeline'),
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
            Text('Timeline', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              'Every little step brings you closer.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            Text(
              widget.plan.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            if (tasks.isLoading ||
                dependencies.isLoading ||
                milestones.isLoading ||
                occasions.isLoading)
              const TogetherCard(
                child: TogetherLoadingState(label: 'Loading plan timeline'),
              )
            else if (tasks.hasError ||
                dependencies.hasError ||
                milestones.hasError ||
                occasions.hasError)
              const TogetherEmptyState(
                icon: Icons.timeline_rounded,
                title: 'The timeline is unavailable right now.',
                description: 'Try again when Planning is available.',
              )
            else
              _content(
                PlanTimelineProjection.calculate(
                  plan: widget.plan,
                  tasks: tasks.requireValue,
                  dependencies: dependencies.requireValue,
                  milestones: milestones.requireValue,
                  today: _today,
                  occasionTargetDate:
                      widget.plan.scheduleAnchor.kind == PlanAnchorKind.occasion
                      ? occasions.requireValue
                            .where(
                              (item) =>
                                  item.id ==
                                  widget.plan.scheduleAnchor.occasionId,
                            )
                            .firstOrNull
                            ?.date
                      : null,
                ),
                tasks.requireValue,
                dependencies.requireValue,
              ),
          ],
        ),
      ),
    );
  }

  LocalDate get _today {
    final local = widget.application.clock().toLocal();
    return LocalDate(local.year, local.month, local.day);
  }

  Widget _content(
    PlanTimelineProjection projection,
    List<PlanStep> tasks,
    List<PlanStepDependency> dependencies,
  ) {
    final all = [...projection.dated, ...projection.undated];
    final filtered = all.where(_matches).toList();
    final dated = projection.dated.where(_matches).toList();
    final undated = projection.undated.where(_matches).toList();
    final today = projection.today;
    final monthGroups = <String, List<PlanTimelineEntry>>{};
    for (final entry in dated) {
      final date = entry.date!;
      final month = context.formatCalendarDate(
        DateTime(date.year, date.month),
        style: CalendarDateFormatStyle.monthYear,
      );
      monthGroups.putIfAbsent(month, () => []).add(entry);
    }
    final datedWidgets = <Widget>[];
    var todayMarkerShown = false;
    for (final group in monthGroups.entries) {
      datedWidgets.add(
        Padding(
          padding: const EdgeInsets.only(
            top: TogetherSpacing.x16,
            bottom: TogetherSpacing.x8,
          ),
          child: Text(group.key, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
      for (final entry in group.value) {
        final showToday =
            !todayMarkerShown && entry.date!.compareTo(today) >= 0;
        if (showToday) todayMarkerShown = true;
        datedWidgets.add(
          _entryCard(entry, tasks, dependencies, showTodayMarker: showToday),
        );
      }
    }
    if (dated.isNotEmpty && !todayMarkerShown) {
      datedWidgets.add(
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 8,
              top: 4,
              bottom: 4,
            ),
            child: Text(
              'Today · all dated entries are earlier',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: TogetherColors.sage),
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TogetherGradientCard(
          key: const ValueKey('timeline-summary-card'),
          gradient: TogetherGradient.connection,
          onTap: projection.planTargetDate == null ? null : _openPlanDate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: TogetherColors.ink,
                  ),
                  const SizedBox(width: TogetherSpacing.x8),
                  Text(
                    'Plan target',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: TogetherColors.ink),
                  ),
                ],
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                projection.planTargetDate == null
                    ? 'Date not decided'
                    : context.formatCalendarDate(
                        _date(projection.planTargetDate!),
                        style: CalendarDateFormatStyle.long,
                      ),
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                '${projection.dated.length} dated · ${projection.undated.length} without a date',
              ),
              if (projection.planTargetDate != null)
                const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Icon(Icons.chevron_right_rounded),
                ),
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in _TimelineFilter.values) ...[
                if (filter != _TimelineFilter.values.first)
                  const SizedBox(width: TogetherSpacing.x8),
                ChoiceChip(
                  key: ValueKey('timeline-filter-${filter.name}'),
                  label: Text(switch (filter) {
                    _TimelineFilter.all => 'All',
                    _TimelineFilter.tasks => 'Tasks',
                    _TimelineFilter.milestones => 'Milestones',
                    _TimelineFilter.planDate => 'Plan date',
                  }),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x8),
        Text(
          '${filtered.length} of ${all.length} timeline entries',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: TogetherSpacing.x12),
        if (all.isEmpty)
          const TogetherEmptyState(
            icon: Icons.timeline_rounded,
            title: 'Your timeline is ready when you are.',
            description:
                'Add tasks, milestones or a plan date to see what lies ahead.',
          )
        else if (filtered.isEmpty)
          const TogetherEmptyState(
            icon: Icons.filter_list_off_rounded,
            title: 'No entries match this filter.',
            description: 'Choose another timeline filter to see more.',
          )
        else ...[
          ...datedWidgets,
        ],
        if (projection.undated.isNotEmpty) ...[
          const SizedBox(height: TogetherSpacing.x16),
          TogetherCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton(
                  key: const ValueKey('timeline-undated-toggle'),
                  onPressed: () =>
                      setState(() => _undatedExpanded = !_undatedExpanded),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Without a date')),
                      Text('${undated.length}'),
                      Icon(
                        _undatedExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                      ),
                    ],
                  ),
                ),
                if (projection.dated.isEmpty && undated.isNotEmpty)
                  const Padding(
                    padding: EdgeInsetsDirectional.only(start: 12, bottom: 8),
                    child: Text(
                      'This plan currently has only undated entries.',
                    ),
                  ),
                if (_undatedExpanded)
                  if (undated.isEmpty)
                    const Text('No undated entries match this filter.')
                  else
                    for (final entry in undated)
                      _entryCard(entry, tasks, dependencies, compact: true),
              ],
            ),
          ),
        ] else if (all.isNotEmpty && projection.dated.isEmpty)
          const TogetherCard(
            child: Text('This plan has no dated entries yet.'),
          ),
      ],
    );
  }

  bool _matches(PlanTimelineEntry entry) => switch (_filter) {
    _TimelineFilter.all => true,
    _TimelineFilter.tasks => entry.kind == PlanTimelineEntryKind.task,
    _TimelineFilter.milestones => entry.kind == PlanTimelineEntryKind.milestone,
    _TimelineFilter.planDate => entry.kind == PlanTimelineEntryKind.planDate,
  };

  Widget _entryCard(
    PlanTimelineEntry entry,
    List<PlanStep> tasks,
    List<PlanStepDependency> dependencies, {
    bool compact = false,
    bool showTodayMarker = false,
  }) {
    final color = switch (entry.kind) {
      PlanTimelineEntryKind.task => TogetherColors.blue,
      PlanTimelineEntryKind.milestone => TogetherColors.cream,
      PlanTimelineEntryKind.planDate => TogetherColors.sage,
    };
    final icon = switch (entry.kind) {
      PlanTimelineEntryKind.task => Icons.checklist_rounded,
      PlanTimelineEntryKind.milestone => Icons.flag_rounded,
      PlanTimelineEntryKind.planDate => Icons.favorite_rounded,
    };
    final date = entry.date;
    return Column(
      children: [
        if (showTodayMarker)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, bottom: 4),
              child: Text(
                'Today',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: TogetherColors.sage),
              ),
            ),
          ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 20,
                child: Column(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: 2,
                        color: color.withValues(alpha: .5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: TogetherSpacing.x8),
              Expanded(
                child: TogetherCard(
                  key: ValueKey(
                    'timeline-entry-${entry.kind.name}-${entry.id.value}',
                  ),
                  onTap: () => _openEntry(entry, tasks, dependencies),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: .28),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            if (date != null)
                              Text(
                                '${date.day}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            if (date != null)
                              Text(
                                DateFormat.E().format(_date(date)),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            if (date == null) Icon(icon, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(width: TogetherSpacing.x12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: TogetherSpacing.x4),
                            Wrap(
                              spacing: TogetherSpacing.x8,
                              runSpacing: 4,
                              children: [
                                Text(switch (entry.kind) {
                                  PlanTimelineEntryKind.task => _taskStatus(
                                    entry.task!.status,
                                  ),
                                  PlanTimelineEntryKind.milestone =>
                                    entry.milestone!.status ==
                                            PlanMilestoneStatus.reached
                                        ? 'Reached'
                                        : 'Upcoming',
                                  PlanTimelineEntryKind.planDate => _planStatus(
                                    entry.status,
                                  ),
                                }),
                                if (entry.readiness ==
                                    PlanStepReadiness.blocked)
                                  const Text('Blocked'),
                                if (entry.readiness == PlanStepReadiness.ready)
                                  const Text('Ready'),
                                if (entry.overdue)
                                  Text(
                                    'Overdue',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                                  ),
                                if (compact) const Text('No date'),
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
            ],
          ),
        ),
        if (date != null) const SizedBox(height: TogetherSpacing.x8),
      ],
    );
  }

  Future<void> _openEntry(
    PlanTimelineEntry entry,
    List<PlanStep> tasks,
    List<PlanStepDependency> dependencies,
  ) async {
    switch (entry.kind) {
      case PlanTimelineEntryKind.planDate:
        Navigator.of(context).pop();
      case PlanTimelineEntryKind.milestone:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => PlanMilestonesPage(
              application: widget.application,
              plan: widget.plan,
              idGenerator: SecureUuidV4Generator(),
              onProfile: () {},
              initialMilestoneId: entry.id,
            ),
          ),
        );
      case PlanTimelineEntryKind.task:
        final readiness = PlanDependencyGraph(
          widget.plan.id,
          dependencies,
          steps: tasks,
        ).readinessFor(entry.id)!;
        await showTogetherModal<void>(
          context,
          (_) => PlanTaskDetailsSheet(
            application: widget.application,
            showMilestones: true,
            canManageMilestones: false,
            task: entry.task!,
            allSteps: tasks,
            dependencies: dependencies,
            readiness: readiness,
            canEdit: false,
            canStart: false,
            canComplete: false,
            canReopen: false,
          ),
        );
    }
  }

  void _openPlanDate() => Navigator.of(context).pop();

  DateTime _date(LocalDate date) => DateTime(date.year, date.month, date.day);

  String _taskStatus(PlanStepStatus status) => switch (status) {
    PlanStepStatus.pending => 'Pending',
    PlanStepStatus.inProgress => 'In progress',
    PlanStepStatus.completed => 'Completed',
    PlanStepStatus.skipped => 'Skipped',
    PlanStepStatus.cancelled => 'Cancelled',
  };

  String _planStatus(String status) => switch (status) {
    'draft' => 'Draft',
    'planned' => 'Planned',
    'proposed' => 'Proposed',
    'awaitingApproval' => 'Awaiting approval',
    'approved' => 'Approved',
    'active' => 'In progress',
    'reviewRequired' => 'Review required',
    'completed' => 'Completed',
    'cancelled' => 'Cancelled',
    _ => status,
  };
}
