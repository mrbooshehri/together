import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/plan_inspiration_link.dart';
import '../../domain/saved_idea.dart';
import '../../domain/personal_message.dart';
import '../../domain/planning_timeline.dart';
import '../../domain/planning_budget.dart';
import '../../domain/currency_catalog.dart';
import '../../domain/budget_money.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';
import 'simple_plan_editor_sheet.dart';
import 'special_plan_editor_page.dart';
import 'plan_task_management.dart';
import 'plan_milestones_page.dart';
import 'plan_timeline_page.dart';
import 'plan_budget_page.dart';
import '../ideas/saved_idea_providers.dart';
import '../messages/message_treasury_providers.dart';

final class PlanDetailsPage extends ConsumerStatefulWidget {
  const PlanDetailsPage({
    super.key,
    required this.application,
    required this.planId,
    required this.onProfile,
    this.idGenerator,
  });

  final ApplicationSessions application;
  final UuidV4 planId;
  final VoidCallback onProfile;
  final UuidV4Generator? idGenerator;

  @override
  ConsumerState<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

final class _PlanDetailsPageState extends ConsumerState<PlanDetailsPage> {
  bool _mutating = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(planningPlansProvider(widget.application));
    final steps = ref.watch(
      planningStepsProvider((widget.application, widget.planId)),
    );
    final dependencies = ref.watch(
      planningDependenciesProvider((widget.application, widget.planId)),
    );
    final occasions = ref.watch(planningOccasionsProvider(widget.application));
    return Scaffold(
      body: SafeArea(
        child: plans.when(
          loading: () =>
              const Center(child: TogetherLoadingState(label: 'Loading plan')),
          error: (_, _) => _messageState(
            context,
            'This plan is unavailable right now.',
            onBack: () => Navigator.of(context).pop(),
          ),
          data: (values) {
            final plan = values
                .where((item) => item.id == widget.planId)
                .firstOrNull;
            if (plan == null) {
              return _messageState(
                context,
                'This plan could not be found.',
                onBack: () => Navigator.of(context).pop(),
              );
            }
            final occasion = occasions.value
                ?.where((item) => item.id == plan.scheduleAnchor.occasionId)
                .firstOrNull;
            return _buildDetails(plan, steps, dependencies, occasion);
          },
        ),
      ),
    );
  }

  Widget _buildDetails(
    MomentPlan plan,
    AsyncValue<List<PlanStep>> steps,
    AsyncValue<List<PlanStepDependency>> dependencies,
    Occasion? occasion,
  ) {
    final theme = Theme.of(context);
    final isSpecial = plan.planType == PlanType.special;
    final isSimple = plan.planType == PlanType.simple;
    if (isSpecial) {
      return _buildSpecialWorkspace(plan, steps, dependencies, occasion);
    }
    return ListView(
      key: const PageStorageKey<String>('planning-plan-details'),
      padding: EdgeInsetsDirectional.fromSTEB(
        24,
        12,
        24,
        MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
      ),
      children: [
        TogetherSecondaryPageHeader(
          onBack: () => Navigator.of(context).pop(),
          trailing: PopupMenuButton<String>(
            key: const ValueKey('plan-details-overflow'),
            tooltip: 'Plan options',
            onSelected: (value) {
              if (value == 'edit') {
                unawaited(_edit(plan, steps.value ?? const []));
              }
              if (value == 'delete') {
                unawaited(_delete(plan));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit plan')),
              const PopupMenuItem(value: 'delete', child: Text('Delete plan')),
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x24),
        if (isSpecial || isSimple)
          TogetherGradientCard(
            gradient: isSpecial
                ? TogetherGradient.moments
                : TogetherGradient.connection,
            child: _introductoryLabel(isSpecial),
          )
        else
          TogetherCard(child: _introductoryLabel(null)),
        const SizedBox(height: TogetherSpacing.x24),
        Wrap(
          spacing: TogetherSpacing.x8,
          runSpacing: TogetherSpacing.x8,
          children: [
            TogetherPill(
              label: _planTypeLabel(plan.planType),
              style: isSpecial
                  ? TogetherPillStyle.moments
                  : isSimple
                  ? TogetherPillStyle.connection
                  : TogetherPillStyle.neutral,
            ),
            TogetherPill(
              label: _statusLabel(plan.status),
              style: _statusStyle(plan.status),
            ),
            if (plan.specialPlanCategory != null)
              TogetherPill(
                label: _categoryLabel(plan.specialPlanCategory!),
                style: TogetherPillStyle.moments,
              ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x12),
        Text(plan.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: TogetherSpacing.x24),
        TogetherCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoLine(
                Icons.calendar_today_outlined,
                _scheduleLabel(plan, occasion),
              ),
              if (plan.description != null) ...[
                const SizedBox(height: TogetherSpacing.x16),
                Text('About this plan', style: theme.textTheme.titleSmall),
                const SizedBox(height: TogetherSpacing.x4),
                Text(plan.description!, style: theme.textTheme.bodyLarge),
              ],
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x24),
        PlanTaskManagementSection(
          application: widget.application,
          plan: plan,
          steps: steps,
          idGenerator: widget.idGenerator ?? SecureUuidV4Generator(),
          heading: 'Preparation checklist',
          onProfile: widget.onProfile,
        ),
        const SizedBox(height: TogetherSpacing.x24),
        Text('Plan status', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        _lifecycleControls(plan, steps.value ?? const []),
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
    );
  }

  Widget _buildSpecialWorkspace(
    MomentPlan plan,
    AsyncValue<List<PlanStep>> steps,
    AsyncValue<List<PlanStepDependency>> dependencies,
    Occasion? occasion,
  ) {
    final theme = Theme.of(context);
    return ListView(
      key: const PageStorageKey<String>('special-plan-workspace'),
      padding: EdgeInsetsDirectional.fromSTEB(
        24,
        12,
        24,
        MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
      ),
      children: [
        TogetherSecondaryPageHeader(
          onBack: () => Navigator.of(context).pop(),
          trailing: PopupMenuButton<String>(
            key: const ValueKey('plan-details-overflow'),
            tooltip: 'Plan options',
            onSelected: (value) {
              if (value == 'edit') {
                unawaited(_edit(plan, steps.value ?? const []));
              }
              if (value == 'delete') unawaited(_delete(plan));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit plan')),
              const PopupMenuItem(value: 'delete', child: Text('Delete plan')),
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x24),
        TogetherGradientCard(
          gradient: TogetherGradient.moments,
          child: _introductoryLabel(true),
        ),
        const SizedBox(height: TogetherSpacing.x24),
        Wrap(
          spacing: TogetherSpacing.x8,
          runSpacing: TogetherSpacing.x8,
          children: [
            const TogetherPill(
              label: 'Special plan',
              style: TogetherPillStyle.moments,
            ),
            TogetherPill(
              label: _statusLabel(plan.status),
              style: _statusStyle(plan.status),
            ),
            if (plan.specialPlanCategory != null)
              TogetherPill(
                label: _categoryLabel(plan.specialPlanCategory!),
                style: TogetherPillStyle.moments,
              ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x12),
        Text(plan.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: TogetherSpacing.x8),
        _infoLine(
          Icons.calendar_today_outlined,
          _scheduleLabel(plan, occasion),
        ),
        const SizedBox(height: TogetherSpacing.x24),
        _specialOverview(plan, steps, dependencies, occasion),
        const SizedBox(height: TogetherSpacing.x24),
        Text(
          'Preparation tasks',
          key: const ValueKey('special-plan-preparation-heading'),
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: TogetherSpacing.x8),
        _specialTasks(plan, steps),
        const SizedBox(height: TogetherSpacing.x24),
        Text('Plan status', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        _lifecycleControls(plan, steps.value ?? const []),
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
    );
  }

  Widget _specialOverview(
    MomentPlan plan,
    AsyncValue<List<PlanStep>> steps,
    AsyncValue<List<PlanStepDependency>> dependencies,
    Occasion? occasion,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (plan.description != null) ...[
          Text('The intention', style: theme.textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x8),
          TogetherCard(child: Text(plan.description!)),
          const SizedBox(height: TogetherSpacing.x24),
        ],
        Text('Preparation', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        steps.when(
          loading: () => const TogetherCard(
            child: TogetherLoadingState(label: 'Loading preparation tasks'),
          ),
          error: (_, _) => const TogetherEmptyState(
            icon: Icons.checklist_outlined,
            title: 'Preparation tasks are unavailable.',
            description: 'You can still view the rest of this plan.',
          ),
          data: (items) => dependencies.when(
            data: (edges) => _specialPreparationSummary(plan, items, edges),
            loading: () => const TogetherCard(
              child: TogetherLoadingState(label: 'Loading task readiness'),
            ),
            error: (_, _) => const TogetherEmptyState(
              icon: Icons.link_off_rounded,
              title: 'Task readiness is unavailable.',
              description: 'You can still review the plan tasks.',
            ),
          ),
        ),
        const SizedBox(height: TogetherSpacing.x24),
        Text('Milestones', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        ref
            .watch(
              planningMilestonesProvider((widget.application, widget.planId)),
            )
            .when(
              loading: () => const TogetherCard(
                child: TogetherLoadingState(label: 'Loading milestones'),
              ),
              error: (_, _) => const TogetherEmptyState(
                icon: Icons.flag_outlined,
                title: 'Milestones are unavailable.',
                description: 'You can still review the plan preparation.',
              ),
              data: (items) => _specialMilestoneSummary(plan, items),
            ),
        const SizedBox(height: TogetherSpacing.x12),
        Text('Timeline', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        _timelineSummary(plan, occasion?.date),
        const SizedBox(height: TogetherSpacing.x24),
        Text('Budget', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        _budgetSummary(plan),
        const SizedBox(height: TogetherSpacing.x24),
        Text('Inspiration', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        _inspirationSection(plan),
      ],
    );
  }

  Widget _inspirationSection(MomentPlan plan) {
    final links = ref.watch(
      planningInspirationLinksProvider((widget.application, plan.id)),
    );
    final ideas = ref.watch(savedIdeasProvider(widget.application));
    final messages = ref.watch(messagesProvider(widget.application));
    return links.when(
      loading: () => const TogetherCard(
        child: TogetherLoadingState(label: 'Loading inspiration'),
      ),
      error: (_, _) => const TogetherEmptyState(
        icon: Icons.lightbulb_outline_rounded,
        title: 'Inspiration is unavailable.',
        description: 'You can still review the rest of this plan.',
      ),
      data: (items) {
        final availableIdeas = ideas.value ?? const <SavedIdea>[];
        final availableMessages = messages.value ?? const <PersonalMessage>[];
        final linked = items
            .map((item) => '${item.source.code}:${item.sourceId.value}')
            .toSet();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (items.isEmpty)
              TogetherCard(
                child: const Text(
                  'Link a Saved Idea or a message you wrote to keep inspiration close to this plan.',
                ),
              )
            else
              ...items.map((link) {
                final idea = link.source == PlanInspirationSource.savedIdea
                    ? availableIdeas
                          .where((value) => value.id == link.sourceId)
                          .firstOrNull
                    : null;
                final message = link.source == PlanInspirationSource.message
                    ? availableMessages
                          .where((value) => value.id == link.sourceId)
                          .firstOrNull
                    : null;
                final title =
                    idea?.title ?? message?.title ?? 'Source unavailable';
                return TogetherCard(
                  child: Row(
                    children: [
                      Icon(
                        link.source == PlanInspirationSource.savedIdea
                            ? Icons.lightbulb_outline_rounded
                            : Icons.mode_comment_outlined,
                      ),
                      const SizedBox(width: TogetherSpacing.x12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title),
                            Text(
                              link.source == PlanInspirationSource.savedIdea
                                  ? 'Saved Idea'
                                  : 'Message Treasury',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove link',
                        onPressed: () =>
                            unawaited(_removeInspiration(plan, link)),
                        icon: const Icon(Icons.link_off_rounded),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: TogetherSpacing.x8),
            OutlinedButton.icon(
              onPressed: () => _chooseInspiration(
                plan,
                availableIdeas,
                availableMessages,
                linked,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Link inspiration'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _chooseInspiration(
    MomentPlan plan,
    List<SavedIdea> ideas,
    List<PersonalMessage> messages,
    Set<String> linked,
  ) async {
    final choices = <(PlanInspirationSource, UuidV4, String)>[
      for (final idea in ideas)
        if (!linked.contains('saved_idea:${idea.id.value}'))
          (PlanInspirationSource.savedIdea, idea.id, idea.title),
      for (final message in messages)
        if (!linked.contains('message:${message.id.value}'))
          (
            PlanInspirationSource.message,
            message.id,
            message.title ?? message.body,
          ),
    ];
    final choice =
        await showTogetherModal<(PlanInspirationSource, UuidV4, String)>(
          context,
          (_) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Choose inspiration',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (choices.isEmpty)
                  const Text(
                    'There are no unlinked Saved Ideas or messages yet.',
                  ),
                ...choices.map(
                  (item) => ListTile(
                    title: Text(
                      item.$3,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      item.$1 == PlanInspirationSource.savedIdea
                          ? 'Saved Idea'
                          : 'Message Treasury',
                    ),
                    onTap: () =>
                        Navigator.of(context, rootNavigator: true).pop(item),
                  ),
                ),
              ],
            ),
          ),
        );
    if (choice == null || !mounted) return;
    final generator = widget.idGenerator ?? SecureUuidV4Generator();
    final link = PlanInspirationLink(
      id: generator.next(),
      planId: plan.id,
      source: choice.$1,
      sourceId: choice.$2,
      linkedAt: UtcInstant.fromDateTime(widget.application.clock()),
    );
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .addPlanInspirationLink(link);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Inspiration could not be linked. Try again.');
      }
    }
  }

  Future<void> _removeInspiration(
    MomentPlan plan,
    PlanInspirationLink link,
  ) async {
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .deletePlanInspirationLink(planId: plan.id, linkId: link.id);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'This inspiration link could not be removed.');
      }
    }
  }

  Widget _budgetSummary(MomentPlan plan) {
    final theme = Theme.of(context);
    final budget = ref.watch(
      planningBudgetProvider((widget.application, widget.planId)),
    );
    final expenses = ref.watch(
      planningExpensesProvider((widget.application, widget.planId)),
    );
    if (budget.isLoading || expenses.isLoading) {
      return const TogetherCard(
        child: TogetherLoadingState(label: 'Loading budget'),
      );
    }
    if (budget.hasError || expenses.hasError) {
      return const TogetherEmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'The budget is unavailable.',
        description: 'You can still review the rest of this plan.',
      );
    }
    final configuration = budget.requireValue;
    final items = expenses.requireValue;
    final metadata = configuration == null
        ? null
        : CurrencyCatalog.find(configuration.currencyCode)!;
    final summary = configuration == null
        ? null
        : PlanBudgetSummary.calculate(configuration, items);
    final actual = summary == null
        ? 'Set a currency to track this plan’s spending.'
        : '${formatMinorUnits(summary.actualSpendingMinorUnits, metadata!, Localizations.localeOf(context).toString())} recorded';
    final limit = configuration?.spendingLimitMinorUnits;
    return TogetherGradientCard(
      key: const ValueKey('special-plan-budget-summary'),
      gradient: TogetherGradient.budget,
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PlanBudgetPage(
            application: widget.application,
            plan: plan,
            onProfile: widget.onProfile,
            idGenerator: widget.idGenerator ?? SecureUuidV4Generator(),
          ),
        ),
      ),
      child: Row(
        children: [
          Text(metadata?.symbol ?? '¤', style: theme.textTheme.headlineSmall),
          const SizedBox(width: TogetherSpacing.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Budget', style: theme.textTheme.labelMedium),
                const SizedBox(height: TogetherSpacing.x4),
                Text(actual, style: theme.textTheme.titleMedium),
                if (limit != null && summary != null) ...[
                  const SizedBox(height: TogetherSpacing.x4),
                  Text(
                    'of ${formatMinorUnits(limit, metadata!, Localizations.localeOf(context).toString())} limit',
                  ),
                ],
              ],
            ),
          ),
          if (limit != null && summary != null) ...[
            TogetherCompletionProgress(
              value: limit == 0
                  ? (summary.actualSpendingMinorUnits > 0 ? 1 : 0)
                  : (summary.actualSpendingMinorUnits / limit).clamp(0, 1),
              backgroundColor: TogetherColors.ink.withValues(alpha: .14),
            ),
            const SizedBox(width: TogetherSpacing.x8),
          ],
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Widget _timelineSummary(MomentPlan plan, LocalDate? occasionTargetDate) {
    final tasks = ref.watch(
      planningStepsProvider((widget.application, widget.planId)),
    );
    final dependencies = ref.watch(
      planningDependenciesProvider((widget.application, widget.planId)),
    );
    final milestones = ref.watch(
      planningMilestonesProvider((widget.application, widget.planId)),
    );
    if (tasks.isLoading || dependencies.isLoading || milestones.isLoading) {
      return const TogetherCard(
        child: TogetherLoadingState(label: 'Loading plan timeline'),
      );
    }
    if (tasks.hasError || dependencies.hasError || milestones.hasError) {
      return const TogetherEmptyState(
        icon: Icons.timeline_rounded,
        title: 'The timeline is unavailable.',
        description: 'You can still review the plan and its milestones.',
      );
    }
    final projection = PlanTimelineProjection.calculate(
      plan: plan,
      tasks: tasks.requireValue,
      dependencies: dependencies.requireValue,
      milestones: milestones.requireValue,
      today: _today,
      occasionTargetDate: occasionTargetDate,
    );
    final next = projection.nextUpcoming;
    final dateText = next == null
        ? 'No upcoming dated steps yet.'
        : '${DateFormat.MMMd().format(DateTime(next.date!.year, next.date!.month, next.date!.day))} · ${next.title}';
    return TogetherGradientCard(
      key: const ValueKey('special-plan-timeline-summary'),
      gradient: TogetherGradient.connection,
      onTap: () => unawaited(_openTimeline(plan)),
      child: Row(
        children: [
          const Icon(Icons.date_range_rounded, color: TogetherColors.ink),
          const SizedBox(width: TogetherSpacing.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Timeline',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: TogetherColors.ink),
                ),
                const SizedBox(height: TogetherSpacing.x4),
                Text(
                  'See what’s ahead',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: TogetherColors.ink),
                ),
                const SizedBox(height: TogetherSpacing.x4),
                Text(next == null ? 'No upcoming dated entry yet.' : dateText),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Future<void> _openTimeline(MomentPlan plan) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PlanTimelinePage(
            application: widget.application,
            plan: plan,
            onProfile: widget.onProfile,
          ),
        ),
      );

  Widget _specialMilestoneSummary(
    MomentPlan plan,
    List<PlanMilestone> milestones,
  ) {
    final reached = milestones
        .where((item) => item.status == PlanMilestoneStatus.reached)
        .length;
    return TogetherGradientCard(
      key: const ValueKey('special-plan-milestones-summary'),
      gradient: TogetherGradient.moments,
      onTap: () => unawaited(_openMilestones(plan)),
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
                Text(
                  milestones.isEmpty
                      ? 'Mark meaningful moments along the way.'
                      : '$reached of ${milestones.length} reached',
                ),
              ],
            ),
          ),
          if (milestones.isNotEmpty) ...[
            TogetherCompletionProgress(
              value: reached / milestones.length,
              indicatorKey: const ValueKey('milestone-overview-progress'),
              backgroundColor: TogetherColors.ink.withValues(alpha: 0.14),
            ),
            const SizedBox(width: TogetherSpacing.x8),
          ],
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Future<void> _openMilestones(
    MomentPlan plan, {
    UuidV4? initialMilestoneId,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PlanMilestonesPage(
          application: widget.application,
          plan: plan,
          idGenerator: widget.idGenerator ?? SecureUuidV4Generator(),
          onProfile: widget.onProfile,
          initialMilestoneId: initialMilestoneId,
        ),
      ),
    );
  }

  Widget _specialPreparationSummary(
    MomentPlan plan,
    List<PlanStep> items,
    List<PlanStepDependency> dependencies,
  ) {
    final progress = PlanPreparationProgress.calculate(
      planId: widget.planId,
      tasks: items,
      dependencies: dependencies,
      today: _today,
    );
    return Semantics(
      key: const ValueKey('special-plan-preparation-summary'),
      button: true,
      label:
          'Open Tasks. ${progress.ready} ready, ${progress.blocked} blocked, ${progress.completed} completed.',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            settings: const RouteSettings(
              name: '/planning/preparation-progress',
            ),
            builder: (_) => Scaffold(
              body: SafeArea(
                child: Consumer(
                  builder: (context, progressRef, _) => ListView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      24,
                      12,
                      24,
                      MediaQuery.paddingOf(context).bottom +
                          ShellTokens.dockHeight +
                          48,
                    ),
                    children: [
                      TogetherSecondaryPageHeader(
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: TogetherSpacing.x24),
                      Text(
                        'Preparation progress',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: TogetherSpacing.x24),
                      _specialProgress(
                        plan,
                        progressRef.watch(
                          planningStepsProvider((
                            widget.application,
                            widget.planId,
                          )),
                        ),
                        progressRef.watch(
                          planningDependenciesProvider((
                            widget.application,
                            widget.planId,
                          )),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        child: TogetherGradientCard(
          gradient: TogetherGradient.care,
          child: Row(
            children: [
              const Icon(Icons.checklist_rounded),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items.isEmpty
                          ? 'No preparation tasks yet'
                          : 'A little preparation at a time',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: TogetherSpacing.x4),
                    Text(
                      '${progress.completed} of ${progress.total} completed · ${progress.ready} ready · ${progress.blocked} blocked',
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
  }

  Widget _specialTasks(MomentPlan plan, AsyncValue<List<PlanStep>> steps) =>
      PlanTaskManagementSection(
        application: widget.application,
        plan: plan,
        steps: steps,
        idGenerator: widget.idGenerator ?? SecureUuidV4Generator(),
        heading: 'Preparation tasks',
        onProfile: widget.onProfile,
      );

  Widget _specialProgress(
    MomentPlan plan,
    AsyncValue<List<PlanStep>> steps,
    AsyncValue<List<PlanStepDependency>> dependencies,
  ) => steps.when(
    loading: () => const Center(
      child: TogetherLoadingState(label: 'Loading preparation progress'),
    ),
    error: (_, _) => const TogetherEmptyState(
      icon: Icons.insights_outlined,
      title: 'Preparation progress is unavailable.',
      description: 'Try again when Planning is available.',
    ),
    data: (items) => dependencies.when(
      loading: () =>
          const TogetherLoadingState(label: 'Loading task readiness'),
      error: (_, _) => const TogetherEmptyState(
        icon: Icons.link_off_rounded,
        title: 'Task readiness is unavailable.',
        description: 'Try again when Planning is available.',
      ),
      data: (edges) {
        final progress = PlanPreparationProgress.calculate(
          planId: widget.planId,
          tasks: items,
          dependencies: edges,
          today: _today,
        );
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TogetherGradientCard(
              gradient: TogetherGradient.care,
              child: Column(
                children: [
                  Text(
                    'Preparation progress',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: TogetherSpacing.x24),
                  SizedBox.square(
                    dimension: 112,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress.completionFraction ?? 0,
                          strokeWidth: 9,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          color: TogetherColors.sage,
                          semanticsLabel: 'Completed preparation tasks',
                        ),
                        Text(
                          progress.total == 0 ? '—' : '${progress.completed}',
                          style: theme.textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TogetherSpacing.x12),
                  Text(
                    progress.total == 0
                        ? 'No tasks to measure yet'
                        : '${progress.completed} of ${progress.total} tasks completed · ${(progress.completionFraction! * 100).round()}%',
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: TogetherSpacing.x24),
                  if (progress.total > 0) ...[
                    _progressCount('Total tasks', progress.total),
                    _progressCount('Remaining', progress.remaining),
                  ],
                  _progressCount(
                    'Required tasks completed',
                    progress.requiredTotal == 0
                        ? null
                        : progress.requiredCompleted,
                    suffix: progress.requiredTotal == 0
                        ? 'No required tasks'
                        : 'of ${progress.requiredTotal}',
                  ),
                ],
              ),
            ),
            if (progress.total > 0) ...[
              const SizedBox(height: TogetherSpacing.x12),
              TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Task breakdown', style: theme.textTheme.titleMedium),
                    const SizedBox(height: TogetherSpacing.x12),
                    _statusBreakdownBar(progress),
                    const SizedBox(height: TogetherSpacing.x12),
                    _progressCount('Completed', progress.completed),
                    _progressCount('Pending', progress.pending),
                    _progressCount('In progress', progress.inProgress),
                    _progressCount('Skipped', progress.skipped),
                    _progressCount('Cancelled', progress.cancelled),
                  ],
                ),
              ),
            ],
            const SizedBox(height: TogetherSpacing.x12),
            TogetherCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Needs your attention',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  _progressCount('Past deadline', progress.pastDeadline),
                  _progressCount('Blocked', progress.blocked),
                ],
              ),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What you can do next',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  if (progress.nextTasks.isNotEmpty)
                    ...progress.nextTasks.map(
                      (task) => _nextTaskButton(task, plan, items, edges),
                    ),
                  if (progress.nextTasks.isEmpty)
                    Text(_nextTaskEmptyMessage(progress)),
                ],
              ),
            ),
            if (progress.skipped > 0 || progress.cancelled > 0) ...[
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                'Skipped and cancelled tasks are separate from completed tasks.',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: TogetherSpacing.x12),
            Text(
              'Progress describes preparation only; it does not change this plan’s status.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      },
    ),
  );

  LocalDate get _today {
    final local = widget.application.clock().toLocal();
    return LocalDate(local.year, local.month, local.day);
  }

  String _nextTaskEmptyMessage(PlanPreparationProgress progress) {
    if (progress.total == 0) {
      return 'Add preparation tasks when there is something to prepare.';
    }
    if (progress.remaining == 0) {
      return 'All preparation tasks are resolved.';
    }
    if (progress.blocked > 0) {
      return 'Some remaining tasks are waiting for prerequisites.';
    }
    if (progress.inProgress > 0) {
      return 'No new task is ready to begin. Some tasks are already in progress.';
    }
    return 'There are no ready tasks right now.';
  }

  Future<void> _showProgressTaskDetails(
    PlanStep task,
    MomentPlan plan,
    List<PlanStep> allSteps,
    List<PlanStepDependency> dependencies,
  ) async {
    final intent = await showTogetherModal<PlanTaskDetailsIntent>(
      context,
      (_) => PlanTaskDetailsSheet(
        application: widget.application,
        showMilestones: plan.planType == PlanType.special,
        canManageMilestones: false,
        task: task,
        allSteps: allSteps,
        dependencies: dependencies,
        readiness: PlanDependencyGraph(
          widget.planId,
          dependencies,
          steps: allSteps,
        ).readinessFor(task.id)!,
        canEdit: false,
        canStart: false,
        canComplete: false,
        canReopen: false,
      ),
    );
    if (!mounted || intent?.action != PlanTaskDetailsAction.openMilestone) {
      return;
    }
    final milestoneId = intent?.milestoneId;
    if (milestoneId != null) {
      await _openMilestones(plan, initialMilestoneId: milestoneId);
    }
  }

  Widget _nextTaskButton(
    PlanStep task,
    MomentPlan plan,
    List<PlanStep> allSteps,
    List<PlanStepDependency> dependencies,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: TogetherSpacing.x8),
    child: Semantics(
      button: true,
      child: InkWell(
        key: ValueKey('progress-next-task-${task.id.value}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            _showProgressTaskDetails(task, plan, allSteps, dependencies),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: TogetherSpacing.x12),
          child: Row(
            children: [
              const Icon(
                Icons.radio_button_unchecked_rounded,
                color: TogetherColors.sage,
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (task.deadline != null)
                Text(
                  DateFormat.MMMd().format(
                    DateTime(
                      task.deadline!.year,
                      task.deadline!.month,
                      task.deadline!.day,
                    ),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _statusBreakdownBar(PlanPreparationProgress progress) {
    final segments = <(String, int, Color)>[
      ('Completed', progress.completed, TogetherColors.sage),
      ('Pending', progress.pending, TogetherColors.blue),
      ('In progress', progress.inProgress, TogetherColors.cream),
      (
        'Skipped',
        progress.skipped,
        Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      (
        'Cancelled',
        progress.cancelled,
        Theme.of(context).colorScheme.outlineVariant,
      ),
    ].where((segment) => segment.$2 > 0).toList();
    return Semantics(
      label: 'Task status breakdown',
      value: segments
          .map((segment) => '${segment.$1}: ${segment.$2}')
          .join(', '),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 12,
          child: Row(
            children: [
              for (final segment in segments)
                Expanded(
                  flex: segment.$2,
                  child: ColoredBox(color: segment.$3),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _progressCount(String label, int? count, {String? suffix}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: TogetherSpacing.x4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          count == null
              ? suffix!
              : suffix == null
              ? '$count'
              : '$count $suffix',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    ),
  );

  Widget _introductoryLabel(bool? isSpecial) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          isSpecial == true
              ? Icons.celebration_outlined
              : isSpecial == false
              ? Icons.favorite_outline_rounded
              : Icons.event_note_outlined,
          size: 28,
          color: TogetherColors.ink,
        ),
        const SizedBox(width: TogetherSpacing.x12),
        Expanded(
          child: Text(
            isSpecial == true
                ? 'A moment to remember'
                : isSpecial == false
                ? 'A little moment together'
                : 'Plan details',
            style: theme.textTheme.titleMedium?.copyWith(
              color: TogetherColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _lifecycleControls(MomentPlan plan, List<PlanStep> steps) {
    final actions = <Widget>[];
    switch (plan.status) {
      case MomentPlanStatus.draft:
        actions.add(
          _actionButton(
            'Mark as planned',
            () => _transition(plan, steps, 'planned'),
          ),
        );
      case MomentPlanStatus.proposed:
      case MomentPlanStatus.awaitingApproval:
      case MomentPlanStatus.reviewRequired:
        actions.add(
          _actionButton(
            'Approve plan',
            () => _transition(plan, steps, 'approve'),
          ),
        );
      case MomentPlanStatus.planned:
      case MomentPlanStatus.approved:
        actions.add(
          _actionButton('Start plan', () => _transition(plan, steps, 'active')),
        );
      case MomentPlanStatus.active:
        actions.add(
          _actionButton(
            'Mark complete',
            () => _transition(plan, steps, 'complete'),
          ),
        );
      case MomentPlanStatus.completed:
      case MomentPlanStatus.cancelled:
        actions.add(
          _actionButton(
            'Reopen as planned',
            () => _transition(plan, steps, 'reopen'),
          ),
        );
    }
    if (plan.status != MomentPlanStatus.completed &&
        plan.status != MomentPlanStatus.cancelled) {
      actions.add(
        _actionButton(
          'Cancel plan',
          () => _transition(plan, steps, 'cancel'),
          outlined: true,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: actions,
    );
  }

  Widget _actionButton(
    String label,
    VoidCallback onPressed, {
    bool outlined = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: TogetherSpacing.x8),
    child: TogetherButton(
      label: label,
      variant: outlined
          ? TogetherButtonVariant.outlined
          : TogetherButtonVariant.primary,
      loading: _mutating,
      onPressed: _mutating ? null : onPressed,
      fullWidth: true,
    ),
  );

  Future<void> _transition(
    MomentPlan plan,
    List<PlanStep> steps,
    String action,
  ) async {
    if (action == 'complete' || action == 'cancel' || action == 'reopen') {
      final confirmed = await showTogetherDialog<bool>(
        context,
        builder: (dialogContext) => AlertDialog(
          title: Text(switch (action) {
            'complete' => 'Complete this plan?',
            'cancel' => 'Cancel this plan?',
            _ => 'Reopen this plan?',
          }),
          content: Text(switch (action) {
            'complete' => 'Mark the plan complete only if it has happened.',
            'cancel' => 'The plan will remain in your collection as cancelled.',
            _ => 'The plan will return to Planned. Previous tasks will stay as they are.',
          }),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep plan'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(switch (action) {
                'complete' => 'Complete plan',
                'cancel' => 'Cancel plan',
                _ => 'Reopen plan',
              }),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() {
      _mutating = true;
      _error = null;
    });
    final now = UtcInstant.fromDateTime(widget.application.clock());
    try {
      final next = switch (action) {
        'planned' => plan.plan(at: now),
        'approve' => plan.approve(at: now),
        'active' => plan.activate(at: now),
        'complete' => plan.complete(
          at: now,
          stepGraph: PlanDependencyGraph(
            plan.id,
            await ref
                .read(schedulingCommandsProvider(widget.application))
                .dependenciesForPlan(plan.id),
            steps: steps,
          ),
        ),
        'cancel' => plan.cancel(at: now),
        'reopen' => plan.reopen(at: now),
        _ => plan,
      };
      final commands = ref.read(schedulingCommandsProvider(widget.application));
      final dependencies = await commands.dependenciesForPlan(plan.id);
      await commands.savePlanAggregate(
        plan: next,
        steps: steps,
        dependencies: dependencies,
      );
    } on RepositoryFailure catch (failure) {
      if (mounted) setState(() => _error = _failureMessage(failure));
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'This plan could not be updated. Try again.');
      }
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  Future<void> _edit(MomentPlan plan, List<PlanStep> steps) async {
    if (plan.planType == null) {
      setState(
        () => _error =
            'This plan type is unclassified, so it cannot be edited safely.',
      );
      return;
    }
    if (plan.status == MomentPlanStatus.completed ||
        plan.status == MomentPlanStatus.cancelled) {
      if (mounted) {
        setState(() => _error = 'Reopen this plan before editing it.');
      }
      return;
    }
    setState(() {
      _error = null;
    });
    try {
      final commands = ref.read(schedulingCommandsProvider(widget.application));
      final dependencies = await commands.dependenciesForPlan(plan.id);
      if (!mounted) return;
      if (plan.planType == PlanType.special) {
        await Navigator.of(context).push<MomentPlan>(
          MaterialPageRoute<MomentPlan>(
            settings: const RouteSettings(name: '/planning/special/edit'),
            builder: (_) => SpecialPlanEditorPage(
              application: widget.application,
              onBack: () => Navigator.of(context).pop(),
              onProfile: widget.onProfile,
              idGenerator: widget.idGenerator,
              initialPlan: plan,
              initialSteps: steps,
              initialDependencies: dependencies,
            ),
          ),
        );
      } else {
        await showTogetherModal<MomentPlan>(
          context,
          (_) => SimplePlanEditorSheet(
            application: widget.application,
            idGenerator: widget.idGenerator,
            initialPlan: plan,
            initialSteps: steps,
            initialDependencies: dependencies,
          ),
          isDismissible: false,
          enableDrag: false,
        );
      }
    } catch (failure) {
      if (mounted) {
        setState(() => _error = 'This plan could not be opened for editing.');
      }
    }
  }

  Future<void> _delete(MomentPlan plan) async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this plan?'),
        content: const Text(
          'The plan and its preparation records will be deleted. Recorded actions will remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep plan'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete plan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _mutating = true;
      _error = null;
    });
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .deletePlanAggregate(plan.id);
      if (mounted) Navigator.of(context).pop();
    } on RepositoryFailure catch (failure) {
      if (mounted) setState(() => _error = _failureMessage(failure));
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = 'This plan could not be deleted. It is still available.',
        );
      }
    } finally {
      if (mounted && Navigator.of(context).canPop()) {
        setState(() => _mutating = false);
      }
    }
  }

  Widget _infoLine(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20),
      const SizedBox(width: TogetherSpacing.x8),
      Expanded(child: Text(text)),
    ],
  );

  String _scheduleLabel(MomentPlan plan, Occasion? occasion) {
    final anchor = plan.scheduleAnchor;
    if (anchor.kind == PlanAnchorKind.occasion) {
      return occasion == null
          ? 'Linked occasion is unavailable'
          : '${occasion.title} · ${_formatDate(occasion.date)}${occasion.time == null ? '' : ' · ${occasion.time}'}';
    }
    if (anchor.date == null) return 'Date not decided';
    return '${_formatDate(anchor.date!)}${anchor.time == null ? '' : ' · ${anchor.time}'}';
  }

  String _formatDate(LocalDate date) =>
      DateFormat.yMMMMd().format(DateTime(date.year, date.month, date.day));

  Widget _messageState(
    BuildContext context,
    String message, {
    required VoidCallback onBack,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          TogetherButton(label: 'Back to Planning', onPressed: onBack),
        ],
      ),
    ),
  );

  String _failureMessage(RepositoryFailure failure) => switch (failure.code) {
    RepositoryFailureCode.persistenceDisabled =>
      'Planning is not available right now.',
    RepositoryFailureCode.storageNotReady ||
    RepositoryFailureCode.temporarilyUnavailable =>
      'Planning is temporarily unavailable. Try again.',
    RepositoryFailureCode.notFound => 'This plan could not be found.',
    RepositoryFailureCode.conflict ||
    RepositoryFailureCode.constraintViolation =>
      'This plan has changed or cannot make that transition.',
    _ => 'This plan could not be updated. Try again.',
  };
}

String _planTypeLabel(PlanType? type) => switch (type) {
  PlanType.simple => 'Simple plan',
  PlanType.special => 'Special plan',
  null => 'Plan type not classified',
};

String _categoryLabel(SpecialPlanCategory category) => switch (category) {
  SpecialPlanCategory.celebration => 'Celebration',
  SpecialPlanCategory.anniversary => 'Anniversary',
  SpecialPlanCategory.birthday => 'Birthday',
  SpecialPlanCategory.trip => 'Trip',
  SpecialPlanCategory.surprise => 'Surprise',
  SpecialPlanCategory.other => 'Other',
};

String _statusLabel(MomentPlanStatus status) => switch (status) {
  MomentPlanStatus.draft => 'Draft',
  MomentPlanStatus.planned => 'Planned',
  MomentPlanStatus.proposed => 'Proposed',
  MomentPlanStatus.awaitingApproval => 'Awaiting approval',
  MomentPlanStatus.approved => 'Approved',
  MomentPlanStatus.active => 'In progress',
  MomentPlanStatus.reviewRequired => 'Review required',
  MomentPlanStatus.completed => 'Completed',
  MomentPlanStatus.cancelled => 'Cancelled',
};

TogetherPillStyle _statusStyle(MomentPlanStatus status) => switch (status) {
  MomentPlanStatus.draft ||
  MomentPlanStatus.proposed => TogetherPillStyle.neutral,
  MomentPlanStatus.awaitingApproval ||
  MomentPlanStatus.reviewRequired => TogetherPillStyle.warning,
  MomentPlanStatus.planned ||
  MomentPlanStatus.approved ||
  MomentPlanStatus.active => TogetherPillStyle.connection,
  MomentPlanStatus.completed => TogetherPillStyle.success,
  MomentPlanStatus.cancelled => TogetherPillStyle.error,
};
