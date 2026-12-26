import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/value_types.dart';
import 'simple_plan_editor_sheet.dart';
import 'special_plan_editor_page.dart';
import 'plan_details_page.dart';
import 'scheduling_data_providers.dart';
import '../insights/personal_goals_page.dart';

enum _PlanTypeFilter { all, simple, special }

enum _PlanSortOption { upcomingFirst, undatedFirst, nameAZ }

final class PlanningOverviewPage extends ConsumerStatefulWidget {
  const PlanningOverviewPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    this.idGenerator,
    this.bottomPadding = 32,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final UuidV4Generator? idGenerator;
  final double bottomPadding;

  @override
  ConsumerState<PlanningOverviewPage> createState() =>
      PlanningOverviewPageState();
}

final class PlanningOverviewPageState
    extends ConsumerState<PlanningOverviewPage> {
  int _workspaceTab = 0;
  final ScrollController _workspaceScrollController = ScrollController();
  final Map<int, double> _workspaceScrollOffsets = {};
  final TextEditingController _searchController = TextEditingController();
  final Map<UuidV4, GlobalKey> _planCardKeys = {};
  _PlanTypeFilter _typeFilter = _PlanTypeFilter.all;
  Set<MomentPlanStatus> _statusFilters = {};
  _PlanSortOption _sortOption = _PlanSortOption.upcomingFirst;
  UuidV4? _pendingRevealPlanId;
  UuidV4? _scheduledRevealPlanId;

  @override
  void initState() {
    super.initState();
    _workspaceScrollController.addListener(_rememberWorkspaceScrollOffset);
  }

  void _rememberWorkspaceScrollOffset() {
    if (_workspaceScrollController.hasClients) {
      _workspaceScrollOffsets[_workspaceTab] =
          _workspaceScrollController.offset;
    }
  }

  void _selectWorkspaceTab(int index) {
    if (index == _workspaceTab) return;
    _rememberWorkspaceScrollOffset();
    final targetOffset = _workspaceScrollOffsets[index] ?? 0;
    setState(() => _workspaceTab = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_workspaceScrollController.hasClients) return;
      final position = _workspaceScrollController.position;
      final offset = targetOffset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      _workspaceScrollController.jumpTo(offset.toDouble());
    });
  }

  /// Opens the canonical goal-management workspace without creating a second
  /// Goals route under Insights.
  void openGoalsWorkspace() => _selectWorkspaceTab(1);

  @override
  void dispose() {
    _workspaceScrollController
      ..removeListener(_rememberWorkspaceScrollOffset)
      ..dispose();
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
    final workspaceContent = IndexedStack(
      index: _workspaceTab,
      children: [
        plans.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: TogetherSpacing.x24),
            child: Center(child: TogetherLoadingState(label: 'Loading plans')),
          ),
          error: (error, stackTrace) => _PlanningErrorState(
            onRetry: () =>
                ref.invalidate(planningPlansProvider(widget.application)),
          ),
          data: (values) =>
              _buildCollection(values, occasionValues, occasions.hasValue),
        ),
        PersonalGoalsPage(
          application: widget.application,
          onBack: widget.onBack,
          onProfile: widget.onProfile,
          bottomPadding: widget.bottomPadding,
          showHeader: false,
          embedded: true,
        ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          key: const PageStorageKey('planning-workspace'),
          controller: _workspaceScrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 0),
                child: TogetherShellHeader(onProfile: widget.onProfile),
              ),
            ),
            PinnedHeaderSliver(
              child: TogetherStickyWorkspaceHeader(
                title: 'Planning',
                tabs: TogetherSegmentedControl<int>(
                  key: const ValueKey('planning-workspace-selector'),
                  semanticLabel: 'Planning workspace',
                  selected: _workspaceTab,
                  segments: [
                    TogetherSegmentOption(
                      value: 0,
                      label: 'Plans',
                      key: ValueKey('planning-workspace-plans'),
                    ),
                    TogetherSegmentOption(
                      value: 1,
                      label: 'Goals',
                      key: ValueKey('planning-workspace-goals'),
                    ),
                  ],
                  onSelected: _selectWorkspaceTab,
                  animateSelection: true,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(
                24,
                16,
                24,
                widget.bottomPadding,
              ),
              sliver: SliverToBoxAdapter(child: workspaceContent),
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
        if (plans.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TogetherContextualAction(
              key: const ValueKey('planning-new-plan'),
              label: 'New plan',
              icon: TogetherIconography.of(TogetherSymbol.plus),
              onPressed: _openPlanTypeSelection,
            ),
          ),
        if (plans.isNotEmpty) ...[
          const SizedBox(height: TogetherSpacing.x8),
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
                  hasActiveFilters ||
                          _sortOption != _PlanSortOption.upcomingFirst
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
                  for (
                    var index = 0;
                    index < activeStatuses.length;
                    index++
                  ) ...[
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
          if (plans.isNotEmpty &&
              (query.isNotEmpty ||
                  hasActiveFilters ||
                  _sortOption != _PlanSortOption.upcomingFirst)) ...[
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
          ],
        ],
        if (plans.isEmpty)
          TogetherEmptyState(
            icon: TogetherIconography.of(TogetherSymbol.notebookPen),
            title: 'No plans yet.',
            description: 'Plan something small for this week, or something special for months from now.',
            action: TogetherResponsiveEmptyAction(
              key: const ValueKey('planning-create-first-plan'),
              label: 'New plan',
              leadingSymbol: TogetherSymbol.plus,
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
        onProfile: widget.onProfile,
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
  ) => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/planning/details'),
      builder: (_) => PlanDetailsPage(
        application: widget.application,
        planId: plan.id,
        onProfile: widget.onProfile,
      ),
    ),
  );
}

final class _PlanFilters extends StatelessWidget {
  const _PlanFilters({required this.selected, required this.onSelected});

  final _PlanTypeFilter selected;
  final ValueChanged<_PlanTypeFilter> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: TogetherSpacing.x8,
    runSpacing: TogetherSpacing.x8,
    children: [
      for (final filter in _PlanTypeFilter.values) ...[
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                child: Icon(_planCardIcon(plan), color: TogetherColors.ink),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: TogetherSpacing.x4),
                    if (plan.specialPlanCategory != null &&
                        plan.title.trim().toLowerCase() !=
                            _specialPlanCategoryLabel(plan.specialPlanCategory!)
                                .toLowerCase())
                      Text(
                        _specialPlanCategoryLabel(plan.specialPlanCategory!),
                        style: theme.textTheme.bodySmall,
                      )
                    else if (plan.planType == PlanType.simple &&
                        plan.title.trim().toLowerCase() != 'simple plan')
                      Text('Simple plan', style: theme.textTheme.bodySmall),
                    if (plan.planType == null)
                      Text(
                        'Plan type not recorded',
                        style: theme.textTheme.bodySmall,
                      ),
                    if (plan.description?.isNotEmpty == true) ...[
                      const SizedBox(height: TogetherSpacing.x4),
                      Text(plan.description!),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: TogetherSpacing.x8),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x12),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: TogetherSpacing.x8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: TogetherSpacing.x8,
            runSpacing: TogetherSpacing.x8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: TogetherSpacing.x4),
                  Flexible(
                    child: Text(
                      _planDateLabel(
                        context,
                        plan,
                        occasion,
                        occasionsAvailable,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              TogetherPill(
                label: _planStatusLabel(plan.status),
                style: _planStatusStyle(plan.status),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData _planCardIcon(MomentPlan plan) => switch (plan.specialPlanCategory) {
  SpecialPlanCategory.birthday => Icons.cake_outlined,
  SpecialPlanCategory.trip => Icons.luggage_outlined,
  SpecialPlanCategory.anniversary => Icons.favorite_outline_rounded,
  SpecialPlanCategory.celebration => Icons.celebration_outlined,
  SpecialPlanCategory.surprise => Icons.redeem_outlined,
  SpecialPlanCategory.other => Icons.auto_awesome_outlined,
  null =>
    plan.planType == PlanType.special
        ? Icons.celebration_outlined
        : Icons.favorite_outline_rounded,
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
  BuildContext context,
  MomentPlan plan,
  Occasion? occasion,
  bool occasionsAvailable,
) {
  final anchor = plan.scheduleAnchor;
  if (anchor.kind == PlanAnchorKind.standalone) {
    final date = anchor.date;
    if (date == null) return 'Date not decided';
    return context.formatCalendarDate(
      DateTime(date.year, date.month, date.day),
    );
  }
  if (occasion != null) {
    final date = occasion.date;
    return context.formatCalendarDate(
      DateTime(date.year, date.month, date.day),
    );
  }
  return occasionsAvailable ? 'Occasion date unavailable' : 'Loading occasion';
}

String _planStatusLabel(MomentPlanStatus status) => switch (status) {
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

TogetherPillStyle _planStatusStyle(MomentPlanStatus status) => switch (status) {
  MomentPlanStatus.draft ||
  MomentPlanStatus.proposed => TogetherPillStyle.neutral,
  MomentPlanStatus.awaitingApproval ||
  MomentPlanStatus.reviewRequired => TogetherPillStyle.warning,
  MomentPlanStatus.approved ||
  MomentPlanStatus.planned ||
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

/// Keeps the type chooser as a short selection sheet, then sends both plan
/// types to their focused creation pages.
Future<MomentPlan?> showPlanCreationFlow(
  BuildContext context,
  ApplicationSessions application, {
  UuidV4Generator? idGenerator,
  VoidCallback? onProfile,
  required Future<MomentPlan?> Function() onSpecialPlanSelected,
}) async {
  final type = await showTogetherModal<PlanType>(
    context,
    (_) => const PlanTypeSelectionSheet(),
  );
  if (!context.mounted || type == null) return null;
  if (type == PlanType.special) return onSpecialPlanSelected();
  return Navigator.of(context).push<MomentPlan>(
    MaterialPageRoute<MomentPlan>(
      settings: const RouteSettings(name: '/planning/simple/new'),
      builder: (_) => SimplePlanEditorSheet(
        application: application,
        idGenerator: idGenerator,
        pageMode: true,
        onProfile: onProfile,
      ),
    ),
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
