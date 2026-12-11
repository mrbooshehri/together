import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import 'scheduling_data_providers.dart';

enum _PlanCollectionFilter { all, simple, special, drafts }

final class PlanningOverviewPage extends ConsumerStatefulWidget {
  const PlanningOverviewPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  @override
  ConsumerState<PlanningOverviewPage> createState() =>
      _PlanningOverviewPageState();
}

final class _PlanningOverviewPageState
    extends ConsumerState<PlanningOverviewPage> {
  _PlanCollectionFilter _filter = _PlanCollectionFilter.all;

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(planningPlansProvider(widget.application));
    final occasions = ref.watch(planningOccasionsProvider(widget.application));
    final occasionValues = occasions.value ?? const <Occasion>[];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey<String>('planning-overview'),
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 32),
          children: [
            TogetherSecondaryPageHeader(
              onBack: widget.onBack,
              onProfile: widget.onProfile,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Planning', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              'Make time for what matters.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            _PlanningIntroduction(onNewPlan: _openPlanTypeSelection),
            const SizedBox(height: TogetherSpacing.x32),
            plans.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: TogetherSpacing.x24),
                child: Center(
                  child: TogetherLoadingState(label: 'Loading plans'),
                ),
              ),
              error: (error, stackTrace) => _PlanningErrorState(
                onRetry: () =>
                    ref.invalidate(planningPlansProvider(widget.application)),
              ),
              data: (values) =>
                  _buildCollection(values, occasionValues, occasions.hasValue),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollection(
    List<MomentPlan> plans,
    List<Occasion> occasions,
    bool occasionsAvailable,
  ) {
    final filtered = plans.where(_matchesFilter).toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TogetherSectionHeader(
          title: 'Your plans',
          trailing: Semantics(
            label: '${plans.length} ${plans.length == 1 ? 'plan' : 'plans'}',
            child: TogetherPill(
              label: '${plans.length}',
              style: TogetherPillStyle.care,
            ),
          ),
        ),
        const SizedBox(height: TogetherSpacing.x12),
        _PlanFilters(
          selected: _filter,
          onSelected: (filter) => setState(() => _filter = filter),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        if (plans.isEmpty)
          TogetherEmptyState(
            icon: Icons.calendar_month_outlined,
            title: 'Every moment starts somewhere.',
            description: 'Plan something small for this week, or something special for months from now.',
            action: TogetherButton(
              label: 'Create your first plan',
              leading: Icons.add_rounded,
              onPressed: _openPlanTypeSelection,
            ),
          )
        else if (filtered.isEmpty)
          const TogetherEmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: 'No plans match this filter.',
            description: 'Choose another filter to see your plans.',
          )
        else
          for (var index = 0; index < filtered.length; index++) ...[
            if (index > 0) const SizedBox(height: TogetherSpacing.x12),
            _PlanCard(
              plan: filtered[index],
              occasion: _occasionFor(filtered[index], occasions),
              occasionsAvailable: occasionsAvailable,
              onTap: () => _showPlanDetails(
                filtered[index],
                _occasionFor(filtered[index], occasions),
                occasionsAvailable,
              ),
            ),
          ],
      ],
    );
  }

  Occasion? _occasionFor(MomentPlan plan, List<Occasion> occasions) {
    final id = plan.scheduleAnchor.occasionId;
    if (id == null) return null;
    return occasions.where((occasion) => occasion.id == id).firstOrNull;
  }

  bool _matchesFilter(MomentPlan plan) => switch (_filter) {
    _PlanCollectionFilter.all => true,
    _PlanCollectionFilter.simple => plan.planType == PlanType.simple,
    _PlanCollectionFilter.special => plan.planType == PlanType.special,
    _PlanCollectionFilter.drafts => plan.status == MomentPlanStatus.draft,
  };

  Future<void> _openPlanTypeSelection() =>
      showTogetherModal<void>(context, (_) => const PlanTypeSelectionSheet());

  Future<void> _showPlanDetails(
    MomentPlan plan,
    Occasion? occasion,
    bool occasionsAvailable,
  ) => showTogetherModal<void>(
    context,
    (_) => _ReadOnlyPlanDetails(
      plan: plan,
      dateLabel: _planDateLabel(plan, occasion, occasionsAvailable),
    ),
  );
}

final class _PlanningIntroduction extends StatelessWidget {
  const _PlanningIntroduction({required this.onNewPlan});

  final VoidCallback onNewPlan;

  @override
  Widget build(BuildContext context) => TogetherGradientCard(
    gradient: TogetherGradient.care,
    padding: const EdgeInsets.all(TogetherSpacing.card),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _CalendarHeartIcon(size: 24),
            const SizedBox(width: TogetherSpacing.x8),
            Flexible(
              child: Text(
                'Look ahead',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: TogetherColors.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x16),
        Text(
          'Something to look forward to.',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: TogetherColors.ink),
        ),
        const SizedBox(height: TogetherSpacing.x8),
        Text(
          'From little moments to unforgettable occasions.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: TogetherColors.ink),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        TogetherButton(
          label: 'New plan',
          leading: Icons.add_rounded,
          onPressed: onNewPlan,
        ),
      ],
    ),
  );
}

final class _CalendarHeartIcon extends StatelessWidget {
  const _CalendarHeartIcon({this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Calendar with a heart',
    child: SizedBox.square(
      dimension: size + 4,
      child: Stack(
        children: [
          Icon(Icons.calendar_month_outlined, size: size),
          Positioned(
            right: 0,
            bottom: 0,
            child: Icon(Icons.favorite, size: size * 0.48),
          ),
        ],
      ),
    ),
  );
}

final class _PlanFilters extends StatelessWidget {
  const _PlanFilters({required this.selected, required this.onSelected});

  final _PlanCollectionFilter selected;
  final ValueChanged<_PlanCollectionFilter> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final filter in _PlanCollectionFilter.values) ...[
          if (filter != _PlanCollectionFilter.all)
            const SizedBox(width: TogetherSpacing.x8),
          TogetherFilterPill(
            key: ValueKey('planning-filter-${filter.name}'),
            label: switch (filter) {
              _PlanCollectionFilter.all => 'All',
              _PlanCollectionFilter.simple => 'Simple',
              _PlanCollectionFilter.special => 'Special',
              _PlanCollectionFilter.drafts => 'Drafts',
            },
            selected: selected == filter,
            onPressed: () => onSelected(filter),
          ),
        ],
      ],
    ),
  );
}

final class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.occasion,
    required this.occasionsAvailable,
    required this.onTap,
  });

  final MomentPlan plan;
  final Occasion? occasion;
  final bool occasionsAvailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = plan.planType == PlanType.special
        ? TogetherColors.cream
        : TogetherColors.blue;
    return TogetherCard(
      onTap: onTap,
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: typeColor.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.35 : 1,
              ),
              borderRadius: BorderRadius.circular(TogetherRadius.medium),
            ),
            child: Icon(
              plan.planType == PlanType.special
                  ? Icons.celebration_outlined
                  : Icons.favorite_outline_rounded,
              color: TogetherColors.ink,
            ),
          ),
          const SizedBox(width: TogetherSpacing.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: TogetherSpacing.x4),
                Text(_planTypeLabel(plan.planType)),
                if (plan.description != null) ...[
                  const SizedBox(height: TogetherSpacing.x4),
                  Text(plan.description!),
                ],
                const SizedBox(height: TogetherSpacing.x8),
                Wrap(
                  spacing: TogetherSpacing.x8,
                  runSpacing: TogetherSpacing.x8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _planDateLabel(plan, occasion, occasionsAvailable),
                      style: theme.textTheme.bodySmall,
                    ),
                    TogetherPill(
                      label: _planStatusLabel(plan.status),
                      style: _planStatusStyle(plan.status),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: TogetherSpacing.x8),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

String _planTypeLabel(PlanType? type) => switch (type) {
  PlanType.simple => 'Simple plan',
  PlanType.special => 'Special plan',
  null => 'Plan type not recorded',
};

String _planDateLabel(
  MomentPlan plan,
  Occasion? occasion,
  bool occasionsAvailable,
) {
  final anchor = plan.scheduleAnchor;
  if (anchor.kind == PlanAnchorKind.standalone) {
    final date = anchor.date;
    if (date == null) return 'Date not decided';
    return DateFormat.yMMMd().format(DateTime(date.year, date.month, date.day));
  }
  if (occasion != null) {
    final date = occasion.date;
    return DateFormat.yMMMd().format(DateTime(date.year, date.month, date.day));
  }
  return occasionsAvailable ? 'Occasion date unavailable' : 'Loading occasion';
}

String _planStatusLabel(MomentPlanStatus status) => switch (status) {
  MomentPlanStatus.draft => 'Draft',
  MomentPlanStatus.proposed => 'Proposed',
  MomentPlanStatus.awaitingApproval => 'Awaiting approval',
  MomentPlanStatus.approved => 'Approved',
  MomentPlanStatus.active => 'In progress',
  MomentPlanStatus.reviewRequired => 'Review required',
  MomentPlanStatus.completed => 'Completed',
  MomentPlanStatus.cancelled => 'Cancelled',
};

TogetherPillStyle _planStatusStyle(MomentPlanStatus status) => switch (status) {
  MomentPlanStatus.draft ||
  MomentPlanStatus.proposed => TogetherPillStyle.neutral,
  MomentPlanStatus.awaitingApproval ||
  MomentPlanStatus.reviewRequired => TogetherPillStyle.warning,
  MomentPlanStatus.approved ||
  MomentPlanStatus.active => TogetherPillStyle.connection,
  MomentPlanStatus.completed => TogetherPillStyle.success,
  MomentPlanStatus.cancelled => TogetherPillStyle.error,
};

final class _PlanningErrorState extends StatelessWidget {
  const _PlanningErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => TogetherEmptyState(
    icon: Icons.cloud_off_outlined,
    title: 'Your plans are unavailable.',
    description: 'Try again to load your plans.',
    action: TogetherButton(label: 'Try again', onPressed: onRetry),
  );
}

final class PlanTypeSelectionSheet extends StatefulWidget {
  const PlanTypeSelectionSheet({super.key});

  @override
  State<PlanTypeSelectionSheet> createState() => _PlanTypeSelectionSheetState();
}

final class _PlanTypeSelectionSheetState extends State<PlanTypeSelectionSheet> {
  PlanType? _selected;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'What would you like to plan?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: TogetherSpacing.x8),
          Text(
            'Choose the kind of moment you have in mind.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: TogetherSpacing.x24),
          _PlanTypeChoice(
            type: PlanType.simple,
            title: 'Simple plan',
            description:
                'A date, a thoughtful gesture or a little time together.',
            color: TogetherColors.blue,
            icon: Icons.favorite_outline_rounded,
            selected: _selected == PlanType.simple,
            onTap: () => setState(() => _selected = PlanType.simple),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          _PlanTypeChoice(
            type: PlanType.special,
            title: 'Special plan',
            description: 'A celebration, anniversary, trip or something that needs more organization.',
            color: TogetherColors.cream,
            icon: Icons.celebration_outlined,
            selected: _selected == PlanType.special,
            onTap: () => setState(() => _selected = PlanType.special),
          ),
          if (_selected != null) ...[
            const SizedBox(height: TogetherSpacing.x16),
            Semantics(
              liveRegion: true,
              child: TogetherCard(
                padding: const EdgeInsets.all(TogetherSpacing.x16),
                child: const Text(
                  'Plan creation is not available yet. Choosing a type does not create a plan.',
                ),
              ),
            ),
          ],
          const SizedBox(height: TogetherSpacing.x16),
          TogetherButton(
            label: 'Close',
            variant: TogetherButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}

final class _PlanTypeChoice extends StatelessWidget {
  const _PlanTypeChoice({
    required this.type,
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final PlanType type;
  final String title;
  final String description;
  final Color color;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '$title. $description',
    child: Material(
      color: color.withValues(
        alpha: Theme.of(context).brightness == Brightness.dark ? 0.3 : 1,
      ),
      borderRadius: BorderRadius.circular(TogetherRadius.large),
      child: InkWell(
        key: ValueKey('plan-type-${type.code}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(TogetherRadius.large),
        child: Padding(
          padding: const EdgeInsets.all(TogetherSpacing.x16),
          child: Row(
            children: [
              Icon(icon, size: 24, color: TogetherColors.ink),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: TogetherSpacing.x4),
                    Text(description),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: TogetherSpacing.x8),
                const Icon(Icons.check_circle_rounded),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

final class _ReadOnlyPlanDetails extends StatelessWidget {
  const _ReadOnlyPlanDetails({required this.plan, required this.dateLabel});

  final MomentPlan plan;
  final String dateLabel;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TogetherPill(
            label: _planTypeLabel(plan.planType),
            style: plan.planType == PlanType.special
                ? TogetherPillStyle.moments
                : TogetherPillStyle.connection,
          ),
          const SizedBox(height: TogetherSpacing.x16),
          Text(plan.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherPill(
            label: _planStatusLabel(plan.status),
            style: _planStatusStyle(plan.status),
          ),
          const SizedBox(height: TogetherSpacing.x16),
          TogetherCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateLabel),
                if (plan.description != null) ...[
                  const SizedBox(height: TogetherSpacing.x12),
                  Text(plan.description!),
                ],
              ],
            ),
          ),
          const SizedBox(height: TogetherSpacing.x16),
          TogetherButton(
            label: 'Close',
            variant: TogetherButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}
