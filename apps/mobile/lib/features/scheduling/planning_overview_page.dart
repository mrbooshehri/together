import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/value_types.dart';
import 'simple_plan_editor_sheet.dart';
import 'special_plan_editor_page.dart';
import 'scheduling_data_providers.dart';

enum _PlanTypeFilter { all, simple, special }

enum _PlanSortOption { upcomingFirst, undatedFirst, nameAZ }

final class PlanningOverviewPage extends ConsumerStatefulWidget {
  const PlanningOverviewPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    this.idGenerator,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final UuidV4Generator? idGenerator;

  @override
  ConsumerState<PlanningOverviewPage> createState() =>
      PlanningOverviewPageState();
}

final class PlanningOverviewPageState
    extends ConsumerState<PlanningOverviewPage> {
  final TextEditingController _searchController = TextEditingController();
  final Map<UuidV4, GlobalKey> _planCardKeys = {};
  _PlanTypeFilter _typeFilter = _PlanTypeFilter.all;
  Set<MomentPlanStatus> _statusFilters = {};
  _PlanSortOption _sortOption = _PlanSortOption.upcomingFirst;
  UuidV4? _pendingRevealPlanId;
  UuidV4? _scheduledRevealPlanId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(planningPlansProvider(widget.application), (previous, next) {
      final planId = _pendingRevealPlanId;
      final plans = next.asData?.value;
      if (planId != null && plans?.any((plan) => plan.id == planId) == true) {
        _schedulePlanReveal(planId);
      }
    });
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
    final now = widget.application.clock();
    final today = LocalDate(now.year, now.month, now.day);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = plans.where((plan) {
      final matchesType = switch (_typeFilter) {
        _PlanTypeFilter.all => true,
        _PlanTypeFilter.simple => plan.planType == PlanType.simple,
        _PlanTypeFilter.special => plan.planType == PlanType.special,
      };
      final matchesStatus =
          _statusFilters.isEmpty || _statusFilters.contains(plan.status);
      final matchesQuery =
          query.isEmpty ||
          plan.title.toLowerCase().contains(query) ||
          (plan.description?.toLowerCase().contains(query) ?? false);
      return matchesType && matchesStatus && matchesQuery;
    }).toList();
    filtered.sort((a, b) => _comparePlans(a, b, occasions, today));
    final activeStatuses = MomentPlanStatus.values
        .where(_statusFilters.contains)
        .toList(growable: false);
    final hasActiveFilters =
        _typeFilter != _PlanTypeFilter.all || _statusFilters.isNotEmpty;
    final pendingId = _pendingRevealPlanId;
    if (pendingId != null && filtered.any((plan) => plan.id == pendingId)) {
      _planCardKeys.putIfAbsent(pendingId, GlobalKey.new);
      _schedulePlanReveal(pendingId);
    }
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
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('planning-search'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search plans',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          key: const ValueKey('planning-clear-search'),
                          tooltip: 'Clear search',
                          onPressed: () => setState(_searchController.clear),
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            const SizedBox(width: TogetherSpacing.x8),
            IconButton.filledTonal(
              key: const ValueKey('planning-filter-sort'),
              tooltip: 'Filter and sort plans',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _openFilters(),
              icon: Icon(
                hasActiveFilters || _sortOption != _PlanSortOption.upcomingFirst
                    ? Icons.filter_alt_rounded
                    : Icons.tune_rounded,
              ),
            ),
          ],
        ),
        if (_statusFilters.isNotEmpty) ...[
          const SizedBox(height: TogetherSpacing.x8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var index = 0; index < activeStatuses.length; index++) ...[
                  if (index > 0) const SizedBox(width: TogetherSpacing.x8),
                  InputChip(
                    key: ValueKey(
                      'planning-active-status-${activeStatuses[index].name}',
                    ),
                    label: Text(_planStatusLabel(activeStatuses[index])),
                    deleteIcon: const Icon(Icons.close_rounded),
                    onDeleted: () => setState(() {
                      _statusFilters = {..._statusFilters}
                        ..remove(activeStatuses[index]);
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
        _PlanFilters(
          selected: _typeFilter,
          onSelected: (filter) => setState(() => _typeFilter = filter),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        Semantics(
          key: const ValueKey('planning-match-count'),
          liveRegion: true,
          label: 'Showing ${filtered.length} of ${plans.length} plans',
          child: Text(
            'Showing ${filtered.length} of ${plans.length} plans',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: TogetherSpacing.x12),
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
              key: _planCardKeys.putIfAbsent(filtered[index].id, GlobalKey.new),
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

  Future<void> _openFilters() async {
    final result = await showTogetherModal<_PlanningFilterSheetResult>(
      context,
      (_) => _PlanningFilterSheet(
        initialStatuses: _statusFilters,
        initialSort: _sortOption,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _statusFilters = result.statuses;
      _sortOption = result.sortOption;
      if (result.clearFilters || result.resetAll) {
        _typeFilter = _PlanTypeFilter.all;
        _searchController.clear();
      }
    });
  }

  int _comparePlans(
    MomentPlan left,
    MomentPlan right,
    List<Occasion> occasions,
    LocalDate today,
  ) {
    final leftDate = _resolvedDate(left, occasions);
    final rightDate = _resolvedDate(right, occasions);
    var dateOrder = 0;
    switch (_sortOption) {
      case _PlanSortOption.upcomingFirst:
        dateOrder = _compareUpcomingFirst(leftDate, rightDate, today);
        break;
      case _PlanSortOption.undatedFirst:
        if (leftDate == null || rightDate == null) {
          dateOrder = leftDate == null ? (rightDate == null ? 0 : -1) : 1;
        } else {
          dateOrder = leftDate.compareTo(rightDate);
        }
        break;
      case _PlanSortOption.nameAZ:
        break;
    }
    if (dateOrder != 0) return dateOrder;
    final nameOrder = left.title.toLowerCase().compareTo(
      right.title.toLowerCase(),
    );
    return nameOrder != 0 ? nameOrder : left.id.value.compareTo(right.id.value);
  }

  int _compareUpcomingFirst(
    LocalDate? left,
    LocalDate? right,
    LocalDate today,
  ) {
    if (left == null || right == null) {
      return left == null ? (right == null ? 0 : 1) : -1;
    }
    final leftUpcoming = left.compareTo(today) >= 0;
    final rightUpcoming = right.compareTo(today) >= 0;
    if (leftUpcoming != rightUpcoming) return leftUpcoming ? -1 : 1;
    final order = left.compareTo(right);
    return leftUpcoming ? order : -order;
  }

  LocalDate? _resolvedDate(MomentPlan plan, List<Occasion> occasions) {
    final anchor = plan.scheduleAnchor;
    if (anchor.kind == PlanAnchorKind.standalone) return anchor.date;
    return _occasionFor(plan, occasions)?.date;
  }

  Future<void> _openPlanTypeSelection() =>
      showPlanCreationFlow(
        context,
        widget.application,
        idGenerator: widget.idGenerator,
        onSpecialPlanSelected: () => Navigator.of(context).push<MomentPlan>(
          MaterialPageRoute<MomentPlan>(
            settings: const RouteSettings(name: '/planning/special/new'),
            builder: (_) => SpecialPlanEditorPage(
              application: widget.application,
              idGenerator: widget.idGenerator,
              onBack: widget.onBack,
              onProfile: widget.onProfile,
            ),
          ),
        ),
      ).then((plan) {
        if (plan != null) revealCreatedPlan(plan);
      });

  /// Makes a newly created plan visible without changing the shared plan owner.
  void revealCreatedPlan(MomentPlan plan) {
    if (!mounted) return;
    setState(() {
      _typeFilter = _PlanTypeFilter.all;
      _statusFilters = {};
      _searchController.clear();
      _sortOption = _PlanSortOption.upcomingFirst;
      _pendingRevealPlanId = plan.id;
    });
    _schedulePlanReveal(plan.id);
  }

  void _schedulePlanReveal(UuidV4 planId) {
    if (_scheduledRevealPlanId == planId) return;
    _scheduledRevealPlanId = planId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pendingRevealPlanId != planId) {
        _scheduledRevealPlanId = null;
        return;
      }
      final cardContext = _planCardKeys[planId]?.currentContext;
      if (cardContext == null) {
        _scheduledRevealPlanId = null;
        return;
      }
      unawaited(
        Scrollable.ensureVisible(
          cardContext,
          duration: const Duration(milliseconds: 250),
          alignment: 0.12,
        ).whenComplete(() {
          if (mounted && _pendingRevealPlanId == planId) {
            setState(() => _pendingRevealPlanId = null);
          }
          _scheduledRevealPlanId = null;
        }),
      );
    });
  }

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

  final _PlanTypeFilter selected;
  final ValueChanged<_PlanTypeFilter> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final filter in _PlanTypeFilter.values) ...[
          if (filter != _PlanTypeFilter.all)
            const SizedBox(width: TogetherSpacing.x8),
          TogetherFilterPill(
            key: ValueKey('planning-filter-${filter.name}'),
            label: switch (filter) {
              _PlanTypeFilter.all => 'All',
              _PlanTypeFilter.simple => 'Simple',
              _PlanTypeFilter.special => 'Special',
            },
            selected: selected == filter,
            onPressed: () => onSelected(filter),
          ),
        ],
      ],
    ),
  );
}

final class _PlanningFilterSheetResult {
  const _PlanningFilterSheetResult({
    required this.statuses,
    required this.sortOption,
    this.clearFilters = false,
    this.resetAll = false,
  });

  final Set<MomentPlanStatus> statuses;
  final _PlanSortOption sortOption;
  final bool clearFilters;
  final bool resetAll;
}

final class _PlanningFilterSheet extends StatefulWidget {
  const _PlanningFilterSheet({
    required this.initialStatuses,
    required this.initialSort,
  });

  final Set<MomentPlanStatus> initialStatuses;
  final _PlanSortOption initialSort;

  @override
  State<_PlanningFilterSheet> createState() => _PlanningFilterSheetState();
}

final class _PlanningFilterSheetState extends State<_PlanningFilterSheet> {
  late final Set<MomentPlanStatus> _statuses = {...widget.initialStatuses};
  late _PlanSortOption _sortOption = widget.initialSort;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Filter and sort plans',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final status in MomentPlanStatus.values)
                      CheckboxListTile(
                        key: ValueKey('planning-status-option-${status.name}'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(_planStatusLabel(status)),
                        value: _statuses.contains(status),
                        onChanged: (selected) => setState(() {
                          if (selected ?? false) {
                            _statuses.add(status);
                          } else {
                            _statuses.remove(status);
                          }
                        }),
                      ),
                    const SizedBox(height: TogetherSpacing.x16),
                    Text(
                      'Sort by',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    RadioGroup<_PlanSortOption>(
                      groupValue: _sortOption,
                      onChanged: (value) {
                        if (value != null) setState(() => _sortOption = value);
                      },
                      child: Column(
                        children: [
                          for (final option in _PlanSortOption.values)
                            RadioListTile<_PlanSortOption>(
                              key: ValueKey('planning-sort-${option.name}'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: Text(_sortLabel(option)),
                              value: option,
                              selected: option == _sortOption,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TogetherSpacing.x8),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    key: const ValueKey('planning-reset'),
                    onPressed: () => Navigator.of(context).pop(
                      const _PlanningFilterSheetResult(
                        statuses: {},
                        sortOption: _PlanSortOption.upcomingFirst,
                        resetAll: true,
                      ),
                    ),
                    child: const Text('Reset'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    key: const ValueKey('planning-clear-filters'),
                    onPressed: () => Navigator.of(context).pop(
                      _PlanningFilterSheetResult(
                        statuses: const {},
                        sortOption: _sortOption,
                        clearFilters: true,
                      ),
                    ),
                    child: const Text('Clear filters'),
                  ),
                ),
              ],
            ),
            TogetherButton(
              key: const ValueKey('planning-apply-filters'),
              label: 'Apply filters',
              onPressed: () => Navigator.of(context).pop(
                _PlanningFilterSheetResult(
                  statuses: Set.unmodifiable(_statuses),
                  sortOption: _sortOption,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _sortLabel(_PlanSortOption option) => switch (option) {
  _PlanSortOption.upcomingFirst => 'Upcoming first',
  _PlanSortOption.undatedFirst => 'Undated first',
  _PlanSortOption.nameAZ => 'Name A–Z',
};

final class _PlanCard extends StatelessWidget {
  const _PlanCard({
    super.key,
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
                if (plan.specialPlanCategory != null) ...[
                  const SizedBox(height: TogetherSpacing.x4),
                  Text(_specialPlanCategoryLabel(plan.specialPlanCategory!)),
                ],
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

String _specialPlanCategoryLabel(SpecialPlanCategory category) =>
    switch (category) {
      SpecialPlanCategory.celebration => 'Celebration',
      SpecialPlanCategory.anniversary => 'Anniversary',
      SpecialPlanCategory.birthday => 'Birthday',
      SpecialPlanCategory.trip => 'Trip',
      SpecialPlanCategory.surprise => 'Surprise',
      SpecialPlanCategory.other => 'Other',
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

/// Runs the shared type-selection and editor sheets sequentially on the root
/// overlay. Special Plan editing remains outside this milestone.
Future<MomentPlan?> showPlanCreationFlow(
  BuildContext context,
  ApplicationSessions application, {
  UuidV4Generator? idGenerator,
  required Future<MomentPlan?> Function() onSpecialPlanSelected,
}) async {
  final type = await showTogetherModal<PlanType>(
    context,
    (_) => const PlanTypeSelectionSheet(),
  );
  if (!context.mounted || type == null) return null;
  if (type == PlanType.special) return onSpecialPlanSelected();
  return showTogetherModal<MomentPlan>(
    context,
    (_) => SimplePlanEditorSheet(
      application: application,
      idGenerator: idGenerator,
    ),
    isDismissible: false,
    enableDrag: false,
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
          const SizedBox(height: TogetherSpacing.x16),
          if (_selected == PlanType.simple)
            TogetherButton(
              key: const ValueKey('continue-simple-plan'),
              label: 'Continue with Simple Plan',
              onPressed: () => Navigator.of(context).pop(PlanType.simple),
            )
          else if (_selected == PlanType.special)
            TogetherButton(
              key: const ValueKey('continue-special-plan'),
              label: 'Continue with Special Plan',
              onPressed: () => Navigator.of(context).pop(PlanType.special),
            )
          else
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
          if (plan.specialPlanCategory != null) ...[
            const SizedBox(height: TogetherSpacing.x8),
            TogetherPill(
              label: _specialPlanCategoryLabel(plan.specialPlanCategory!),
              style: TogetherPillStyle.moments,
            ),
          ],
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
