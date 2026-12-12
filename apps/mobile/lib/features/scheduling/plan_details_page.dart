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
import 'simple_plan_editor_sheet.dart';
import 'special_plan_editor_page.dart';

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
            return _buildDetails(plan, steps, occasion);
          },
        ),
      ),
    );
  }

  Widget _buildDetails(
    MomentPlan plan,
    AsyncValue<List<PlanStep>> steps,
    Occasion? occasion,
  ) {
    final theme = Theme.of(context);
    final isSpecial = plan.planType == PlanType.special;
    final isSimple = plan.planType == PlanType.simple;
    return ListView(
      key: const PageStorageKey<String>('planning-plan-details'),
      padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 32),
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
        Text('Preparation checklist', style: theme.textTheme.titleLarge),
        const SizedBox(height: TogetherSpacing.x8),
        steps.when(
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
                      'This plan can still be completed when you are ready.',
                )
              : TogetherCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var index = 0; index < items.length; index++) ...[
                        if (index > 0) const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            items[index].status == PlanStepStatus.completed
                                ? Icons.check_circle_outline_rounded
                                : Icons.radio_button_unchecked_rounded,
                          ),
                          title: Text(items[index].title),
                          subtitle: items[index].isRequired
                              ? const Text('Required')
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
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
