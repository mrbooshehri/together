import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/insights_calculator.dart';
import '../../domain/insights_demo_fixtures.dart';
import '../../domain/insights_goals.dart';
import '../../domain/insights_models.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import '../../domain/recorded_action_insights_adapter.dart';
import 'recorded_action_providers.dart';
import 'personal_goal_providers.dart';
import '../../domain/recorded_actions.dart';

/// Insights Overview. A null action history means no history source is
/// available; an empty list means history is available and has zero actions.
class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({
    super.key,
    required this.onProfile,
    required this.bottomPadding,
    this.clock,
    this.actionHistory,
    this.reminderHistory,
    this.demoFixture,
    this.historyCoverage,
    this.goalSession,
    this.sessions,
    this.onOpenHistory,
    this.onOpenReports,
    this.onManageGoals,
  });

  final VoidCallback onProfile;
  final double bottomPadding;
  final DateTime Function()? clock;
  final List<InsightActionRecord>? actionHistory;
  final List<InsightReminderOutcomeRecord>? reminderHistory;
  final InsightsDemoFixture? demoFixture;
  final PersonalGoalSession? goalSession;
  final ApplicationSessions? sessions;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenReports;
  final VoidCallback? onManageGoals;

  /// Dates for which [actionHistory] is known to be complete. When omitted,
  /// only the selected report's elapsed dates are treated as covered.
  final InsightsDateRange? historyCoverage;

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  InsightsPeriodKind _kind = InsightsPeriodKind.month;
  late DateTime _anchor;
  late final InsightsDemoFixture? _debugFixture;
  late final PersonalGoalSession _goalSession;
  int _selectedChartBucketIndex = -1;
  DateTime? _selectedConsistencyDay;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();
  DateTime get _today => _dateOnly(_now);

  @override
  void initState() {
    super.initState();
    _anchor = _today;
    _debugFixture =
        widget.demoFixture ?? InsightsDemoFixtures.createIfEnabled(now: _today);
    _goalSession =
        widget.goalSession ??
        _debugFixture?.goalSession ??
        PersonalGoalSession();
  }

  InsightsReportingPeriod get _selectedPeriod =>
      InsightsReportingPeriod.forDate(
        _kind,
        _anchor,
        calendarSystem: CalendarDateSystemScope.of(context),
      );

  InsightsResolvedPeriod _resolve(DateTime now) => _selectedPeriod.resolve(now);

  void _selectPeriod(InsightsPeriodKind kind) {
    setState(() {
      _kind = kind;
      _anchor = _today;
      _selectedChartBucketIndex = -1;
      _selectedConsistencyDay = null;
    });
  }

  void _movePeriod(int direction) {
    final selected = _resolve(_now).calendarPeriod;
    final candidate = direction < 0
        ? selected.start.subtract(const Duration(days: 1))
        : selected.end.add(const Duration(days: 1));
    if (direction > 0) {
      final currentStart = InsightsReportingPeriod.forDate(
        _kind,
        _today,
        calendarSystem: _selectedPeriod.calendarSystem,
      ).resolve(_today).calendarPeriod.start;
      if (candidate.isAfter(currentStart)) return;
    }
    setState(() {
      _anchor = candidate;
      _selectedChartBucketIndex = -1;
      _selectedConsistencyDay = null;
    });
  }

  void _returnToCurrentPeriod() {
    setState(() {
      _anchor = _today;
      _selectedChartBucketIndex = -1;
      _selectedConsistencyDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = _now;
    final resolved = _resolve(now);
    final actionState = widget.sessions == null
        ? null
        : ref.watch(recordedActionHistoryProvider(widget.sessions!));
    final canonicalHistory = actionState?.asData?.value.history;
    final canonicalGoalActions = canonicalHistory?.effectiveActions;
    final List<InsightActionRecord>? canonicalActions = canonicalHistory
        ?.effectiveActions
        .map(insightRecordForAction)
        .toList(growable: false);
    final source =
        widget.actionHistory ?? _debugFixture?.actions ?? canonicalActions;
    final historyAvailable = source != null;
    final goalHistoryAvailable =
        historyAvailable &&
        (widget.demoFixture?.goalHistoryAvailable ??
            _debugFixture?.goalHistoryAvailable ??
            true);
    final actions = source ?? const <InsightActionRecord>[];
    final goalsState = widget.sessions == null
        ? null
        : ref.watch(personalGoalDefinitionsProvider(widget.sessions!));
    final goalSessionMode = widget.sessions == null
        ? true
        : ref.watch(personalGoalUsesSessionProvider(widget.sessions!));
    final goals =
        goalsState?.asData?.value ??
        (goalSessionMode ? _goalSession.goals : const <PersonalGoal>[]);
    final reminders =
        widget.reminderHistory ??
        _debugFixture?.reminders ??
        const <InsightReminderOutcomeRecord>[];
    final report = InsightsAnalyticsCalculator.calculate(
      actions: actions,
      reminders: reminders,
      period: _selectedPeriod,
      now: now,
    );
    final coverage =
        widget.historyCoverage ??
        (widget.actionHistory != null || canonicalActions != null
            ? report.period.current
            : _debugFixture?.historyCoverage ?? report.period.current);
    final consistency = historyAvailable
        ? InsightsAnalyticsCalculator.consistencyWindow(
            actions: actions,
            through: report.period.current.end,
            coverage: coverage,
          )
        : null;
    final currentStart = InsightsReportingPeriod.forDate(
      _kind,
      _today,
      calendarSystem: _selectedPeriod.calendarSystem,
    ).resolve(_today).calendarPeriod.start;
    final isCurrent = resolved.calendarPeriod.start == currentStart;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const ValueKey('insights-page-scroll'),
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            widget.bottomPadding,
          ),
          children: [
            TogetherShellHeader(onProfile: widget.onProfile),
            const SizedBox(height: TogetherSpacing.x32),
            Text('Insights.', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x24),
            _ReportingPeriodSelector(
              selected: _kind,
              onSelected: _selectPeriod,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            _PeriodHeading(
              range: resolved.calendarPeriod,
              periodKind: _kind,
              locale: Localizations.localeOf(context).toString(),
              previousLabel: 'Previous period',
              nextLabel: 'Next period',
              onPrevious: () => _movePeriod(-1),
              onNext: isCurrent ? null : () => _movePeriod(1),
              isCurrent: isCurrent,
              onCurrent: _returnToCurrentPeriod,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            _ThoughtfulnessSummary(
              historyAvailable: historyAvailable,
              report: report,
              periodKind: _kind,
              locale: Localizations.localeOf(context).toString(),
              selectedBucketIndex: _selectedChartBucketIndex,
              onSelectBucket: (index) =>
                  setState(() => _selectedChartBucketIndex = index),
            ),
            if (!historyAvailable) ...[
              const SizedBox(height: TogetherSpacing.x12),
              const TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Every little thing counts.'),
                    SizedBox(height: TogetherSpacing.x8),
                    Text(
                      'Your insights will grow as you record thoughtful moments.',
                    ),
                    SizedBox(height: TogetherSpacing.x8),
                    Text('Activity history not yet available.'),
                  ],
                ),
              ),
            ],
            const SizedBox(height: TogetherSpacing.x32),
            Text(
              'How you show up.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            _CategoryGrid(
              totals: historyAvailable ? report.categoryTotals : null,
              totalActions: historyAvailable ? report.totalActions : null,
            ),
            if (historyAvailable && report.unclassifiedActionCount > 0) ...[
              const SizedBox(height: TogetherSpacing.x12),
              _UnclassifiedSummary(count: report.unclassifiedActionCount),
            ],
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Your consistency.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            _ConsistencyCard(
              historyAvailable: historyAvailable,
              window: consistency,
              locale: Localizations.localeOf(context).toString(),
              selectedDate: _selectedConsistencyDay,
              onSelectDate: (date) =>
                  setState(() => _selectedConsistencyDay = date),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Small steps forward.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            _SecondaryMetrics(
              selfInitiated: historyAvailable ? report.selfInitiatedRate : null,
              reminderFollowThrough: historyAvailable
                  ? report.reminderFollowThroughRate
                  : null,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            Text(
              'Both spontaneous and reminder-supported gestures are meaningful.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .extension<TogetherPalette>()!
                    .secondaryText,
              ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'At your own pace.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            _PersonalGoalsSummary(
              goals: goals,
              actions: goalHistoryAvailable ? actions : null,
              canonicalActions: goalHistoryAvailable
                  ? canonicalGoalActions
                  : null,
              loading: goalsState?.isLoading == true && !goalSessionMode,
              unavailable: goalsState?.hasError == true,
              now: now,
              locale: Localizations.localeOf(context).toString(),
              onManageGoals: widget.onManageGoals,
            ),
            if (widget.onOpenHistory != null ||
                widget.onOpenReports != null) ...[
              const SizedBox(height: TogetherSpacing.x24),
              Text(
                'Explore your history',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: TogetherSpacing.x12),
              if (widget.onOpenHistory != null)
                TogetherActionRow(
                  title: 'Activity history',
                  description: 'Review the actions you have recorded.',
                  icon: Icons.history_rounded,
                  onTap: widget.onOpenHistory!,
                ),
              const SizedBox(height: TogetherSpacing.x8),
              if (widget.onOpenReports != null)
                TogetherActionRow(
                  title: 'Reports',
                  description: 'Review a factual summary of recorded moments.',
                  icon: Icons.assessment_outlined,
                  onTap: widget.onOpenReports!,
                ),
            ],
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'These insights reflect your recorded actions, not the strength of your relationship.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .extension<TogetherPalette>()!
                    .secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportingPeriodSelector extends StatelessWidget {
  const _ReportingPeriodSelector({
    required this.selected,
    required this.onSelected,
  });

  final InsightsPeriodKind selected;
  final ValueChanged<InsightsPeriodKind> onSelected;

  static const _periods = [
    InsightsPeriodKind.week,
    InsightsPeriodKind.month,
    InsightsPeriodKind.quarter,
    InsightsPeriodKind.year,
  ];

  @override
  Widget build(BuildContext context) =>
      TogetherSegmentedControl<InsightsPeriodKind>(
        key: const ValueKey('insights-period-segmented-control'),
        semanticLabel: 'Reporting period',
        selected: selected,
        segments: [
          for (final period in _periods)
            TogetherSegmentOption(
              value: period,
              label: switch (period) {
                InsightsPeriodKind.week => 'Week',
                InsightsPeriodKind.month => 'Month',
                InsightsPeriodKind.quarter => 'Quarter',
                InsightsPeriodKind.year => 'Year',
                InsightsPeriodKind.custom => 'Custom',
              },
              key: ValueKey('insights-period-${period.name}'),
            ),
        ],
        onSelected: onSelected,
      );
}

class _PeriodHeading extends StatelessWidget {
  const _PeriodHeading({
    required this.range,
    required this.periodKind,
    required this.locale,
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
    required this.isCurrent,
    required this.onCurrent,
  });

  final InsightsDateRange range;
  final InsightsPeriodKind periodKind;
  final String locale;
  final String previousLabel;
  final String nextLabel;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  final bool isCurrent;
  final VoidCallback onCurrent;

  @override
  Widget build(BuildContext context) {
    final system = CalendarDateSystemScope.of(context);
    final title = switch (periodKind) {
      InsightsPeriodKind.month => formatDateInCalendar(
        range.start,
        system: system,
        locale: locale,
        style: CalendarDateFormatStyle.monthYear,
      ),
      InsightsPeriodKind.year => 'Year ${system.yearOf(range.start)}',
      InsightsPeriodKind.quarter =>
        'Quarter ${((system.monthOf(range.start) - 1) ~/ 3) + 1}, ${system.yearOf(range.start)}',
      InsightsPeriodKind.week =>
        'Week of ${formatDateInCalendar(range.start, system: system, locale: locale, style: CalendarDateFormatStyle.medium)}',
      InsightsPeriodKind.custom => 'Selected period',
    };
    final navigator = TogetherPeriodNavigator(
      variant: TogetherPeriodSurface.year,
      previousLabel: previousLabel,
      nextLabel: nextLabel,
      onPrevious: onPrevious,
      onNext: onNext,
      showCurrentPeriodShortcut: !isCurrent,
      currentPeriodLabel: 'Go to current period',
      onCurrentPeriod: onCurrent,
    );
    return TogetherCard(
      key: const ValueKey('insights-reporting-period-heading-row'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            key: const ValueKey('insights-period-start'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (periodKind != InsightsPeriodKind.month) ...[
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              _formatRange(range, locale, system),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: TogetherSpacing.x8),
          Align(alignment: AlignmentDirectional.centerEnd, child: navigator),
        ],
      ),
    );
  }
}

class _ThoughtfulnessSummary extends StatelessWidget {
  const _ThoughtfulnessSummary({
    required this.historyAvailable,
    required this.report,
    required this.periodKind,
    required this.locale,
    required this.selectedBucketIndex,
    required this.onSelectBucket,
  });
  final bool historyAvailable;
  final InsightReport report;
  final InsightsPeriodKind periodKind;
  final String locale;
  final int selectedBucketIndex;
  final ValueChanged<int> onSelectBucket;

  @override
  Widget build(BuildContext context) => TogetherGradientCard(
    gradient: TogetherGradient.connection,
    padding: const EdgeInsets.all(TogetherSpacing.card),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your thoughtfulness',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: TogetherColors.ink),
              ),
            ),
            const Icon(Icons.favorite_border_rounded, size: 24),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x16),
        Text(
          historyAvailable ? '${report.totalActions}' : '—',
          style: Theme.of(context).textTheme.displayLarge
              ?.copyWith(fontSize: 42, color: TogetherColors.ink),
        ),
        const SizedBox(height: TogetherSpacing.x4),
        const Text('Thoughtful actions logged'),
        if (historyAvailable) ...[
          const SizedBox(height: TogetherSpacing.x12),
          Divider(color: TogetherColors.ink.withValues(alpha: .18), height: 1),
          const SizedBox(height: TogetherSpacing.x12),
          Text(_comparisonCopy(report)),
          const SizedBox(height: TogetherSpacing.x12),
          Divider(color: TogetherColors.ink.withValues(alpha: .18), height: 1),
          const SizedBox(height: TogetherSpacing.x12),
          _ActivityTrendChart(
            report: report,
            periodKind: periodKind,
            locale: locale,
            selectedBucketIndex: selectedBucketIndex,
            onSelectBucket: onSelectBucket,
          ),
        ],
      ],
    ),
  );

  String _comparisonCopy(InsightReport report) {
    final change = report.absoluteChange;
    if (change == 0) return 'No change compared with the previous period.';
    final amount = change.abs();
    return change > 0
        ? '$amount more than the previous period.'
        : '$amount fewer than the previous period.';
  }
}

class _TrendSlot {
  const _TrendSlot({required this.range, required this.elapsedBucket});

  final InsightsDateRange range;
  final InsightsChartBucket? elapsedBucket;
  bool get isUpcoming => elapsedBucket == null;
}

List<_TrendSlot> _trendSlots(InsightReport report, InsightsPeriodKind kind) {
  final full = report.period.calendarPeriod;
  final ranges = <InsightsDateRange>[];
  if (kind == InsightsPeriodKind.week || kind == InsightsPeriodKind.custom) {
    for (
      var day = full.start;
      !day.isAfter(full.end);
      day = day.add(const Duration(days: 1))
    ) {
      ranges.add(InsightsDateRange(day, day));
    }
  } else if (kind == InsightsPeriodKind.month) {
    var start = full.start;
    while (!start.isAfter(full.end)) {
      var end = start.add(Duration(days: 7 - start.weekday));
      if (end.isAfter(full.end)) end = full.end;
      ranges.add(InsightsDateRange(start, end));
      start = end.add(const Duration(days: 1));
    }
  } else {
    var month = DateTime(full.start.year, full.start.month);
    while (!month.isAfter(full.end)) {
      final end = DateTime(month.year, month.month + 1, 0);
      ranges.add(
        InsightsDateRange(month, end.isAfter(full.end) ? full.end : end),
      );
      month = DateTime(month.year, month.month + 1);
    }
  }
  return ranges
      .map((range) {
        InsightsChartBucket? elapsedBucket;
        for (final bucket in report.chartBuckets) {
          if (bucket.range.start == range.start) {
            elapsedBucket = bucket;
            break;
          }
        }
        return _TrendSlot(range: range, elapsedBucket: elapsedBucket);
      })
      .toList(growable: false);
}

class _ActivityTrendChart extends StatefulWidget {
  const _ActivityTrendChart({
    required this.report,
    required this.periodKind,
    required this.locale,
    required this.selectedBucketIndex,
    required this.onSelectBucket,
  });

  final InsightReport report;
  final InsightsPeriodKind periodKind;
  final String locale;
  final int selectedBucketIndex;
  final ValueChanged<int> onSelectBucket;

  @override
  State<_ActivityTrendChart> createState() => _ActivityTrendChartState();
}

class _ActivityTrendChartState extends State<_ActivityTrendChart> {
  final ScrollController _scrollController = ScrollController();
  int? _lastRequestedIndex;
  double? _lastRequestedWidth;
  String? _lastRequestedPeriod;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slots = _trendSlots(widget.report, widget.periodKind);
    final elapsedIndices = [
      for (var i = 0; i < slots.length; i++)
        if (!slots[i].isUpcoming) i,
    ];
    final selectedIndex =
        widget.selectedBucketIndex >= 0 &&
            widget.selectedBucketIndex < slots.length &&
            !slots[widget.selectedBucketIndex].isUpcoming
        ? widget.selectedBucketIndex
        : elapsedIndices.isEmpty
        ? 0
        : elapsedIndices.last;
    final selectedBucket = slots.isEmpty
        ? null
        : slots[selectedIndex].elapsedBucket;
    final hasUpcoming = slots.any((slot) => slot.isUpcoming);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activity over time',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: TogetherColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (widget.report.totalActions == 0) ...[
          const SizedBox(height: TogetherSpacing.x8),
          Container(
            key: const ValueKey('insights-chart-empty'),
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.centerLeft,
            child: Text(
              'No recorded actions in this period.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: TogetherColors.ink.withValues(alpha: .72)),
            ),
          ),
        ],
        if (selectedBucket != null) ...[
          const SizedBox(height: TogetherSpacing.x4),
          Text(
            _selectedBucketLabel(selectedBucket),
            key: const ValueKey('insights-chart-selected-bucket'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: TogetherColors.ink.withValues(alpha: .78),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const SizedBox(height: TogetherSpacing.x8),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final labelHeight = scale >= 1.5 ? 46.0 : 20.0;
            final height = scale >= 1.5 ? 174.0 : 138.0;
            final chartWidth = _bucketWidth(widget.periodKind);
            final maxCount = widget.report.chartBuckets.fold<int>(
              0,
              (max, bucket) =>
                  max > bucket.actionCount ? max : bucket.actionCount,
            );
            final periodKey =
                '${widget.periodKind.name}-${widget.report.period.calendarPeriod.start}';
            final selectionChanged =
                _lastRequestedIndex != selectedIndex ||
                _lastRequestedWidth != constraints.maxWidth ||
                _lastRequestedPeriod != periodKey;
            _lastRequestedIndex = selectedIndex;
            _lastRequestedWidth = constraints.maxWidth;
            _lastRequestedPeriod = periodKey;
            if (selectionChanged &&
                slots.length * chartWidth > constraints.maxWidth) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted || !_scrollController.hasClients) return;
                final desiredOffset =
                    ((selectedIndex + .5) * chartWidth -
                            constraints.maxWidth / 2)
                        .clamp(0.0, _scrollController.position.maxScrollExtent)
                        .toDouble();
                _scrollController.jumpTo(desiredOffset);
              });
            }
            final content = Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < slots.length; index++)
                  _TrendBar(
                    key: ValueKey(
                      slots[index].isUpcoming
                          ? 'insights-chart-upcoming-$index'
                          : 'insights-chart-bucket-$index',
                    ),
                    slot: slots[index],
                    index: index,
                    selected: index == selectedIndex,
                    maxCount: maxCount,
                    width: chartWidth,
                    height: height,
                    labelHeight: labelHeight,
                    locale: widget.locale,
                    periodKind: widget.periodKind,
                    onTap: slots[index].isUpcoming
                        ? null
                        : () => widget.onSelectBucket(index),
                  ),
              ],
            );
            if (slots.length * chartWidth <= constraints.maxWidth) {
              return SizedBox(height: height, child: content);
            }
            return SingleChildScrollView(
              key: const ValueKey('insights-chart-horizontal-scroll'),
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: SizedBox(height: height, child: content),
            );
          },
        ),
        if (hasUpcoming) ...[
          const SizedBox(height: TogetherSpacing.x8),
          Row(
            children: [
              Container(
                width: 18,
                height: 2,
                decoration: BoxDecoration(
                  color: TogetherColors.muted.withValues(alpha: .6),
                  borderRadius: BorderRadius.circular(TogetherRadius.pill),
                ),
              ),
              const SizedBox(width: TogetherSpacing.x8),
              Expanded(
                child: Text(
                  'Upcoming dates',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: TogetherColors.ink.withValues(alpha: .7),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  double _bucketWidth(InsightsPeriodKind kind) => switch (kind) {
    InsightsPeriodKind.week => 48,
    InsightsPeriodKind.month => 64,
    InsightsPeriodKind.quarter || InsightsPeriodKind.year => 48,
    InsightsPeriodKind.custom => 56,
  };

  String _selectedBucketLabel(InsightsChartBucket bucket) {
    final system = CalendarDateSystemScope.of(context);
    final date = bucket.range.dayCount == 1
        ? formatDateInCalendar(
            bucket.range.start,
            system: system,
            locale: widget.locale,
            style: CalendarDateFormatStyle.long,
          )
        : _formatRange(bucket.range, widget.locale, system);
    final count = bucket.actionCount;
    return '$date · $count ${count == 1 ? 'action' : 'actions'}';
  }
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({
    super.key,
    required this.slot,
    required this.index,
    required this.selected,
    required this.maxCount,
    required this.width,
    required this.height,
    required this.labelHeight,
    required this.locale,
    required this.periodKind,
    required this.onTap,
  });

  final _TrendSlot slot;
  final int index;
  final bool selected;
  final int maxCount;
  final double width;
  final double height;
  final double labelHeight;
  final String locale;
  final InsightsPeriodKind periodKind;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bucket = slot.elapsedBucket;
    final availableBarHeight = height - labelHeight - TogetherSpacing.x8;
    final count = bucket?.actionCount;
    final normalizedHeight = count == null || maxCount == 0
        ? 0.0
        : availableBarHeight * count / maxCount;
    final system = CalendarDateSystemScope.of(context);
    final dateRange = _axisLabel(slot.range, locale, periodKind, system);
    if (slot.isUpcoming) {
      final start = context.formatCalendarDate(
        slot.range.start,
        style: CalendarDateFormatStyle.long,
        locale: locale,
      );
      final end = context.formatCalendarDate(
        slot.range.end,
        style: CalendarDateFormatStyle.long,
        locale: locale,
      );
      return Semantics(
        label: '$start to $end, upcoming dates, no activity count yet',
        child: ExcludeSemantics(
          child: SizedBox(
            width: width,
            height: height,
            child: Column(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 18,
                      height: 2,
                      decoration: BoxDecoration(
                        color: TogetherColors.muted.withValues(alpha: .55),
                        borderRadius: BorderRadius.circular(
                          TogetherRadius.pill,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: TogetherSpacing.x8),
                SizedBox(
                  height: labelHeight,
                  child: Center(
                    child: Text(
                      dateRange,
                      key: ValueKey('insights-chart-axis-label-$index'),
                      softWrap: true,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: TogetherColors.ink.withValues(alpha: .7),
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final start = context.formatCalendarDate(
      bucket!.range.start,
      style: CalendarDateFormatStyle.long,
      locale: locale,
    );
    final end = context.formatCalendarDate(
      bucket.range.end,
      style: CalendarDateFormatStyle.long,
      locale: locale,
    );
    final accessibleRange = bucket.range.dayCount == 1
        ? start
        : '$start to $end';
    return Semantics(
      button: true,
      selected: selected,
      label: '$accessibleRange, $count ${count == 1 ? 'action' : 'actions'}',
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: height,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: TogetherMotion.fast,
                          curve: Curves.easeOut,
                          width: 22,
                          height: normalizedHeight,
                          decoration: BoxDecoration(
                            color: selected
                                ? TogetherColors.insightsChartSelected
                                : TogetherColors.insightsChartBar,
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    SizedBox(
                      height: labelHeight,
                      child: Center(
                        child: Text(
                          dateRange,
                          key: ValueKey('insights-chart-axis-label-$index'),
                          softWrap: true,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: TogetherColors.ink.withValues(alpha: .7),
                                fontSize: 10,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _axisLabel(
  InsightsDateRange range,
  String locale,
  InsightsPeriodKind periodKind,
  CalendarDateSystem system,
) {
  if (periodKind == InsightsPeriodKind.quarter ||
      periodKind == InsightsPeriodKind.year) {
    if (system == CalendarDateSystem.gregorian) {
      return intl.DateFormat.MMM(locale).format(range.start);
    }
    return JalaliCalendar.monthAbbreviations[system.monthOf(range.start) - 1];
  }
  if (range.dayCount == 1) {
    return intl.DateFormat.E(locale).format(range.start);
  }
  if (system.monthOf(range.start) == system.monthOf(range.end) &&
      system.yearOf(range.start) == system.yearOf(range.end)) {
    return '${system.dayOf(range.start)}–${system.dayOf(range.end)}';
  }
  return '${formatDateInCalendar(range.start, system: system, locale: locale)}–${formatDateInCalendar(range.end, system: system, locale: locale)}';
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.totals, required this.totalActions});
  final Map<InsightsCategory, int>? totals;
  final int? totalActions;

  static const _presentations = <InsightsCategory, _CategoryPresentation>{
    InsightsCategory.communication: _CategoryPresentation(
      category: InsightsCategory.communication,
      label: 'Communication',
      icon: Icons.chat_bubble_outline_rounded,
      color: TogetherColors.insightsCommunication,
      indicatorColor: TogetherColors.insightsCommunicationBar,
    ),
    InsightsCategory.romance: _CategoryPresentation(
      category: InsightsCategory.romance,
      label: 'Romance',
      icon: Icons.favorite_border_rounded,
      color: TogetherColors.insightsRomance,
      indicatorColor: TogetherColors.insightsRomanceBar,
    ),
    InsightsCategory.qualityTime: _CategoryPresentation(
      category: InsightsCategory.qualityTime,
      label: 'Quality time',
      icon: Icons.people_outline_rounded,
      color: TogetherColors.insightsQualityTime,
      indicatorColor: TogetherColors.insightsQualityTimeBar,
    ),
    InsightsCategory.care: _CategoryPresentation(
      category: InsightsCategory.care,
      label: 'Care',
      icon: Icons.volunteer_activism_outlined,
      color: TogetherColors.insightsCare,
      indicatorColor: TogetherColors.insightsCareBar,
    ),
    InsightsCategory.surprises: _CategoryPresentation(
      category: InsightsCategory.surprises,
      label: 'Surprises',
      icon: Icons.card_giftcard_outlined,
      color: TogetherColors.insightsSurprises,
      indicatorColor: TogetherColors.insightsSurprisesBar,
    ),
    InsightsCategory.occasionPreparation: _CategoryPresentation(
      category: InsightsCategory.occasionPreparation,
      label: 'Occasion preparation',
      icon: Icons.event_note_rounded,
      color: TogetherColors.insightsOccasionPreparation,
      indicatorColor: TogetherColors.insightsOccasionPreparationBar,
    ),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = constraints.maxWidth < 320 || scale >= 1.5 ? 1 : 2;
      const gap = TogetherSpacing.x12;
      final cards = [
        for (final category in InsightsCategory.values)
          _CategoryMetricCard(
            key: ValueKey('insights-category-${category.name}'),
            presentation: _presentations[category]!,
            total: totals?[category],
            totalActions: totalActions,
          ),
      ];
      if (columns == 1) {
        return Column(
          children: [
            for (var index = 0; index < cards.length; index++) ...[
              cards[index],
              if (index != cards.length - 1) const SizedBox(height: gap),
            ],
          ],
        );
      }
      return Column(
        children: [
          for (var index = 0; index < cards.length; index += 2) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[index]),
                  const SizedBox(width: gap),
                  Expanded(child: cards[index + 1]),
                ],
              ),
            ),
            if (index + 2 < cards.length) const SizedBox(height: gap),
          ],
        ],
      );
    },
  );
}

class _CategoryPresentation {
  const _CategoryPresentation({
    required this.category,
    required this.label,
    required this.icon,
    required this.color,
    required this.indicatorColor,
  });
  final InsightsCategory category;
  final String label;
  final IconData icon;
  final Color color;
  final Color indicatorColor;
}

class _CategoryMetricCard extends StatelessWidget {
  const _CategoryMetricCard({
    super.key,
    required this.presentation,
    required this.total,
    required this.totalActions,
  });
  final _CategoryPresentation presentation;
  final int? total;
  final int? totalActions;

  @override
  Widget build(BuildContext context) {
    final share = totalActions == null || totalActions == 0
        ? null
        : (total ?? 0) / totalActions!;
    final percentage = share == null ? null : (share * 100).round();
    final count = total?.toString() ?? '—';
    final actionWord = total == 1 ? 'action' : 'actions';
    return Container(
      key: ValueKey('insights-category-${presentation.category.name}-card'),
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      decoration: BoxDecoration(
        color: presentation.color,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Icon(presentation.icon, size: 20, color: TogetherColors.ink),
                  const SizedBox(width: TogetherSpacing.x8),
                  Flexible(
                    child: Text(
                      count,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: TogetherColors.ink),
                    ),
                  ),
                  if (total != null) ...[
                    const SizedBox(width: TogetherSpacing.x4),
                    Text(
                      actionWord,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: TogetherColors.ink.withValues(alpha: .76),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                presentation.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: TogetherColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (share != null && percentage != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: '$percentage% of recorded actions',
                  child: ClipRRect(
                    key: ValueKey(
                      'insights-category-${presentation.category.name}-share',
                    ),
                    borderRadius: BorderRadius.circular(TogetherRadius.pill),
                    child: Stack(
                      children: [
                        Container(
                          key: ValueKey(
                            'insights-category-${presentation.category.name}-share-track',
                          ),
                          height: 5,
                          width: double.infinity,
                          color: presentation.indicatorColor.withValues(
                            alpha: .16,
                          ),
                        ),
                        FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: share,
                          child: Container(
                            key: ValueKey(
                              'insights-category-${presentation.category.name}-share-bar',
                            ),
                            height: 5,
                            decoration: BoxDecoration(
                              color: presentation.indicatorColor,
                              borderRadius: BorderRadius.circular(
                                TogetherRadius.pill,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: TogetherSpacing.x8),
                Text(
                  '$percentage% of recorded actions',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: TogetherColors.ink.withValues(alpha: .76),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({
    required this.historyAvailable,
    required this.window,
    required this.locale,
    required this.selectedDate,
    required this.onSelectDate,
  });

  final bool historyAvailable;
  final InsightsConsistencyWindow? window;
  final String locale;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    return Container(
      key: const ValueKey('insights-consistency-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(TogetherSpacing.card),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(TogetherRadius.large),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Little moments, often.',
                      style: theme.textTheme.titleLarge,
                    ),
                    if (window != null) ...[
                      const SizedBox(height: TogetherSpacing.x4),
                      Text(
                        _formatRange(
                          window!.range,
                          locale,
                          context.calendarDateSystem,
                        ),
                        key: const ValueKey('insights-consistency-range'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF3A4A3C)
                      : TogetherColors.sage,
                  borderRadius: BorderRadius.circular(TogetherRadius.small),
                ),
                child: Icon(
                  Icons.calendar_month_outlined,
                  color: theme.brightness == Brightness.dark
                      ? TogetherColors.darkInk
                      : TogetherColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x16),
          if (!historyAvailable)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your moments will appear here.'),
                SizedBox(height: TogetherSpacing.x4),
                Text('Activity history is not available yet.'),
              ],
            )
          else ...[
            Text(
              window!.coveredDayCount == window!.days.length
                  ? '${window!.activeDayCount} of ${window!.days.length} days'
                  : '${window!.activeDayCount} active days · ${window!.coveredDayCount} days covered',
              key: const ValueKey('insights-consistency-coverage'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              'Days with recorded activity',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.secondaryText,
              ),
            ),
            const SizedBox(height: TogetherSpacing.x16),
            _ConsistencyHeatmap(
              window: window!,
              locale: locale,
              selectedDate: selectedDate ?? window!.range.end,
              onSelectDate: onSelectDate,
            ),
          ],
        ],
      ),
    );
  }
}

class _ConsistencyHeatmap extends StatefulWidget {
  const _ConsistencyHeatmap({
    required this.window,
    required this.locale,
    required this.selectedDate,
    required this.onSelectDate,
  });

  final InsightsConsistencyWindow window;
  final String locale;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  @override
  State<_ConsistencyHeatmap> createState() => _ConsistencyHeatmapState();
}

class _ConsistencyHeatmapState extends State<_ConsistencyHeatmap> {
  static const _gap = 2.0;
  final ScrollController _scrollController = ScrollController();
  double? _lastViewportWidth;
  DateTime? _lastSelected;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final minimumCell = MediaQuery.textScalerOf(context).scale(1) >= 1.5
          ? 48.0
          : 44.0;
      final gridWidth = constraints.maxWidth < minimumCell * 7 + _gap * 6
          ? minimumCell * 7 + _gap * 6
          : constraints.maxWidth;
      final cellWidth = (gridWidth - _gap * 6) / 7;
      final firstWeek = widget.window.days.take(7).toList(growable: false);
      final rows = [
        for (var row = 0; row < 4; row++)
          widget.window.days.skip(row * 7).take(7).toList(growable: false),
      ];
      final selectedDate = widget.selectedDate;
      final selectedIndex = widget.window.days.indexWhere(
        (day) => day.date == selectedDate,
      );
      final selectedColumn = selectedIndex < 0 ? 6 : selectedIndex % 7;
      final selectedLeft = selectedColumn * (cellWidth + _gap);
      final selectedRight = selectedLeft + cellWidth;
      if (_lastViewportWidth != constraints.maxWidth ||
          _lastSelected != selectedDate) {
        _lastViewportWidth = constraints.maxWidth;
        _lastSelected = selectedDate;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scrollController.hasClients) return;
          final position = _scrollController.position;
          var target = position.pixels;
          if (selectedLeft < position.pixels) {
            target = selectedLeft;
          } else if (selectedRight > position.pixels + constraints.maxWidth) {
            target = selectedRight - constraints.maxWidth;
          }
          _scrollController.jumpTo(
            target.clamp(0, position.maxScrollExtent).toDouble(),
          );
        });
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Scrollbar(
            controller: _scrollController,
            thumbVisibility: gridWidth > constraints.maxWidth,
            thickness: 2,
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: gridWidth,
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final day in firstWeek) ...[
                          SizedBox(
                            width: cellWidth,
                            height: 24,
                            child: Center(
                              child: Text(
                                intl.DateFormat(
                                  'EEE',
                                  widget.locale,
                                ).format(day.date),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .extension<TogetherPalette>()!
                                          .secondaryText,
                                    ),
                              ),
                            ),
                          ),
                          if (day != firstWeek.last)
                            const SizedBox(width: _gap),
                        ],
                      ],
                    ),
                    const SizedBox(height: TogetherSpacing.x4),
                    for (var row = 0; row < rows.length; row++) ...[
                      Row(
                        children: [
                          for (
                            var column = 0;
                            column < rows[row].length;
                            column++
                          ) ...[
                            _ConsistencyDayCell(
                              day: rows[row][column],
                              width: cellWidth,
                              selected:
                                  rows[row][column].date == widget.selectedDate,
                              locale: widget.locale,
                              onTap: () =>
                                  widget.onSelectDate(rows[row][column].date),
                            ),
                            if (column < rows[row].length - 1)
                              const SizedBox(width: _gap),
                          ],
                        ],
                      ),
                      if (row < rows.length - 1)
                        const SizedBox(height: TogetherSpacing.x4),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          const _HeatmapLegend(),
          const SizedBox(height: TogetherSpacing.x16),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: TogetherSpacing.x12),
          _selectedSummary(context),
        ],
      );
    },
  );

  Widget _selectedSummary(BuildContext context) {
    final selected = widget.window.days.firstWhere(
      (day) => day.date == widget.selectedDate,
    );
    final date = context.formatCalendarWeekdayDate(
      selected.date,
      locale: widget.locale,
    );
    final count = selected.actionCount;
    final summary = count == null
        ? 'Activity history coverage unavailable.'
        : '$date · $count ${count == 1 ? 'action' : 'actions'}';
    return Text(
      summary,
      key: const ValueKey('insights-consistency-selected-day'),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).extension<TogetherPalette>()!.secondaryText,
      ),
    );
  }
}

class _ConsistencyDayCell extends StatelessWidget {
  const _ConsistencyDayCell({
    required this.day,
    required this.width,
    required this.selected,
    required this.locale,
    required this.onTap,
  });

  final InsightsConsistencyDay day;
  final double width;
  final bool selected;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = day.actionCount;
    final isDark = theme.brightness == Brightness.dark;
    final fill = switch (count) {
      null => theme.colorScheme.surfaceContainerHighest,
      0 => isDark ? const Color(0xFF353B35) : const Color(0xFFEBEDE8),
      1 => isDark ? const Color(0xFF39473A) : const Color(0xFFDCE8D8),
      2 => isDark ? const Color(0xFF4F7255) : const Color(0xFFA8C9AC),
      _ => isDark ? const Color(0xFF52775A) : const Color(0xFF6C9874),
    };
    final textColor = count != null && count >= 3
        ? Colors.white
        : theme.colorScheme.onSurface;
    final date = context.formatCalendarDate(day.date, locale: locale);
    final selectedCopy = selected ? ', selected' : '';
    final label = count == null
        ? '$date, activity history coverage unavailable$selectedCopy'
        : '$date, $count ${count == 1 ? 'action' : 'actions'}$selectedCopy';
    return SizedBox(
      width: width,
      height: 48,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: ExcludeSemantics(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey(
                'insights-consistency-day-${day.date.year.toString().padLeft(4, '0')}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}',
              ),
              onTap: onTap,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: Ink(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(TogetherRadius.small),
                  border: Border.all(
                    color: selected
                        ? theme.colorScheme.onSurface
                        : count == null
                        ? theme.colorScheme.outlineVariant
                        : Colors.transparent,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    context.calendarDateSystem.dayOf(day.date).toString(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: textColor,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeatmapLegend extends StatelessWidget {
  const _HeatmapLegend();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).extension<TogetherPalette>()!.secondaryText,
    );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: TogetherSpacing.x8,
      runSpacing: TogetherSpacing.x4,
      children: [
        Text('None logged', style: style),
        for (final color in const [
          Color(0xFFEBEDE8),
          Color(0xFFDCE8D8),
          Color(0xFFA8C9AC),
          Color(0xFF6C9874),
        ])
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        Text('More', style: style),
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Text('Not covered', style: style),
      ],
    );
  }
}

class _SecondaryMetrics extends StatelessWidget {
  const _SecondaryMetrics({
    required this.selfInitiated,
    required this.reminderFollowThrough,
  });

  final InsightsRateMetric? selfInitiated;
  final InsightsRateMetric? reminderFollowThrough;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final singleColumn =
          constraints.maxWidth < 320 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.5;
      final metrics = [
        _SecondaryMetricData(
          keyName: 'self-initiated',
          title: 'Self-initiated',
          icon: Icons.auto_awesome_outlined,
          surface: TogetherColors.sage,
          foreground: TogetherColors.insightsChartSelected,
          metric: selfInitiated,
          denominatorLabel: 'actions with known origin',
          singularDenominatorLabel: 'action with known origin',
        ),
        _SecondaryMetricData(
          keyName: 'reminder-follow-through',
          title: 'Reminder follow-through',
          icon: Icons.notifications_none_rounded,
          surface: TogetherColors.cream,
          foreground: const Color(0xFF95865D),
          metric: reminderFollowThrough,
          denominatorLabel: 'eligible reminders with known outcomes',
          singularDenominatorLabel: 'eligible reminder with known outcome',
        ),
      ];
      final cards = [
        for (final data in metrics) _SecondaryMetricCard(data: data),
      ];
      if (singleColumn) {
        return Column(
          children: [
            cards.first,
            const SizedBox(height: TogetherSpacing.x12),
            cards.last,
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: cards.first),
            const SizedBox(width: TogetherSpacing.x12),
            Expanded(child: cards.last),
          ],
        ),
      );
    },
  );
}

class _SecondaryMetricData {
  const _SecondaryMetricData({
    required this.keyName,
    required this.title,
    required this.icon,
    required this.surface,
    required this.foreground,
    required this.metric,
    required this.denominatorLabel,
    required this.singularDenominatorLabel,
  });

  final String keyName;
  final String title;
  final IconData icon;
  final Color surface;
  final Color foreground;
  final InsightsRateMetric? metric;
  final String denominatorLabel;
  final String singularDenominatorLabel;
}

class _SecondaryMetricCard extends StatelessWidget {
  const _SecondaryMetricCard({required this.data});
  final _SecondaryMetricData data;

  @override
  Widget build(BuildContext context) {
    final metric = data.metric;
    final ratio = metric?.value;
    final percent = ratio == null ? null : (ratio * 100).round();
    final denominatorUnit = metric?.denominator == 1
        ? data.singularDenominatorLabel
        : data.denominatorLabel;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? Color.lerp(data.surface, TogetherColors.darkSurface, .72)!
        : data.surface;
    return Container(
      key: ValueKey('insights-${data.keyName}-metric'),
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                data.icon,
                color: isDark ? TogetherColors.darkInk : TogetherColors.ink,
                size: 22,
              ),
              const SizedBox(height: TogetherSpacing.x12),
              Text(
                percent == null ? '—' : '$percent%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: isDark ? TogetherColors.darkInk : TogetherColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                data.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isDark ? TogetherColors.darkInk : TogetherColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (metric != null && ratio != null) ...[
                const SizedBox(height: TogetherSpacing.x4),
                Text(
                  '${metric.numerator} of ${metric.denominator} $denominatorUnit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? TogetherColors.darkMuted
                        : TogetherColors.lightSecondaryText,
                  ),
                ),
              ],
            ],
          ),
          if (ratio == null)
            Padding(
              padding: const EdgeInsets.only(top: TogetherSpacing.x16),
              child: Text(
                'Not enough information yet.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? TogetherColors.darkMuted
                      : TogetherColors.lightSecondaryText,
                ),
              ),
            )
          else ...[
            const SizedBox(height: TogetherSpacing.x16),
            Semantics(
              label: '$percent% of eligible records',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(TogetherRadius.pill),
                child: Stack(
                  children: [
                    Container(
                      key: ValueKey('insights-${data.keyName}-track'),
                      width: double.infinity,
                      height: 5,
                      color: data.foreground.withValues(alpha: .18),
                    ),
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: ratio,
                      child: Container(
                        key: ValueKey('insights-${data.keyName}-bar'),
                        height: 5,
                        decoration: BoxDecoration(
                          color: data.foreground,
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.pill,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PersonalGoalsSummary extends StatelessWidget {
  const _PersonalGoalsSummary({
    required this.goals,
    required this.actions,
    required this.canonicalActions,
    required this.loading,
    required this.unavailable,
    required this.now,
    required this.locale,
    this.onManageGoals,
  });

  final List<PersonalGoal> goals;
  final List<InsightActionRecord>? actions;
  final List<RecordedAction>? canonicalActions;
  final bool loading;
  final bool unavailable;
  final DateTime now;
  final String locale;
  final VoidCallback? onManageGoals;

  @override
  Widget build(BuildContext context) {
    final active = goals
        .where(
          (goal) =>
              goal.status == PersonalGoalStatus.active &&
              goal.completionMetadata == null,
        )
        .take(3)
        .toList(growable: false);
    final paused = goals
        .where(
          (goal) =>
              goal.status == PersonalGoalStatus.paused &&
              goal.completionMetadata == null,
        )
        .toList(growable: false);
    final onlyPaused = active.isEmpty && paused.isNotEmpty;
    final visibleGoals = onlyPaused ? paused.take(3).toList() : active;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? TogetherColors.darkMuted
        : TogetherColors.lightSecondaryText;

    return TogetherCard(
      key: const ValueKey('insights-goals-card'),
      padding: const EdgeInsets.all(TogetherSpacing.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3B5140) : TogetherColors.sage,
                  borderRadius: BorderRadius.circular(TogetherRadius.medium),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.track_changes_outlined,
                  color: isDark ? TogetherColors.darkInk : TogetherColors.ink,
                  size: 24,
                ),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal goals',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: TogetherSpacing.x4),
                    Text(
                      'Make time for what matters.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x16),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: TogetherSpacing.x16),
          if (unavailable)
            Text(
              'Goals are unavailable right now.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: secondary),
            )
          else if (loading)
            const SizedBox(
              key: ValueKey('insights-goals-loading'),
              height: 24,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (goals.isEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start small.',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: TogetherSpacing.x4),
                Text(
                  'Choose a thoughtful habit you would like to make more room for.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: secondary),
                ),
              ],
            )
          else if (goals.every((goal) => goal.completionMetadata != null))
            Text(
              'Your goals are complete. You can review them in Manage goals.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: secondary),
            )
          else ...[
            if (onlyPaused) ...[
              Text(
                'Your goals are paused.',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                'Paused goals are not included in active progress.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: secondary),
              ),
              const SizedBox(height: TogetherSpacing.x12),
            ],
            for (var index = 0; index < visibleGoals.length; index++) ...[
              if (index > 0) const SizedBox(height: TogetherSpacing.x12),
              _PersonalGoalRow(
                goal: visibleGoals[index],
                actions: actions,
                canonicalActions: canonicalActions,
                now: now,
                locale: locale,
              ),
            ],
            if (!onlyPaused && paused.isNotEmpty) ...[
              const SizedBox(height: TogetherSpacing.x12),
              Text(
                '${paused.length} ${paused.length == 1 ? 'paused goal' : 'paused goals'} not included in active progress.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: secondary),
              ),
            ],
          ],
          if (onManageGoals != null) ...[
            const SizedBox(height: TogetherSpacing.x12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const ValueKey('insights-manage-goals'),
                onPressed: onManageGoals,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Manage goals'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PersonalGoalRow extends StatelessWidget {
  const _PersonalGoalRow({
    required this.goal,
    required this.actions,
    required this.canonicalActions,
    required this.now,
    required this.locale,
  });

  final PersonalGoal goal;
  final List<InsightActionRecord>? actions;
  final List<RecordedAction>? canonicalActions;
  final DateTime now;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final progress = canonicalActions != null
        ? InsightsGoalCalculator.calculateEffectiveRecorded(
            goal: goal,
            actions: canonicalActions,
            now: now,
          )
        : InsightsGoalCalculator.calculate(
            goal: goal,
            actions: actions,
            now: now,
          );
    final count = progress.actionCount;
    final paused = goal.status == PersonalGoalStatus.paused;
    final frequency = goal.frequency == InsightsGoalFrequency.weekly
        ? 'This week'
        : 'This month';
    final countLabel = count == null
        ? '— of ${goal.targetCount}'
        : '$count of ${goal.targetCount} ${goal.targetCount == 1 ? 'action' : 'actions'}';
    final contextLabel = '$frequency · ${_goalCategoryLabel(goal.category)}';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? TogetherColors.darkMuted
        : TogetherColors.lightSecondaryText;
    final targetReached = !paused && progress.targetReached;

    return Semantics(
      key: ValueKey('insights-goal-${goal.id}'),
      container: true,
      label: paused
          ? '${goal.title}, paused'
          : '$goal.title, $countLabel, $contextLabel${targetReached ? ', target reached' : ''}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: TogetherSpacing.x8),
                Text(
                  paused ? 'Paused' : frequency,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: paused
                        ? secondary
                        : (isDark
                              ? TogetherColors.darkMuted
                              : TogetherColors.success),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (goal.description != null) ...[
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                goal.description!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: secondary),
              ),
            ],
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              paused ? 'Not counted in active progress' : contextLabel,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: secondary),
            ),
            if (!paused) ...[
              const SizedBox(height: TogetherSpacing.x8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      countLabel,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (targetReached)
                    Text(
                      'Target reached',
                      key: ValueKey('insights-goal-reached-${goal.id}'),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? TogetherColors.darkMuted
                            : TogetherColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              if (progress.ratio case final ratio?) ...[
                const SizedBox(height: TogetherSpacing.x8),
                Semantics(
                  label: 'Goal progress',
                  value: '$count of ${goal.targetCount}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(TogetherRadius.pill),
                    child: Stack(
                      children: [
                        Container(
                          key: ValueKey('insights-goal-track-${goal.id}'),
                          height: 5,
                          width: double.infinity,
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                        ),
                        FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: ratio,
                          child: Container(
                            key: ValueKey('insights-goal-progress-${goal.id}'),
                            height: 5,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF83AD8B)
                                  : TogetherColors.success,
                              borderRadius: BorderRadius.circular(
                                TogetherRadius.pill,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

String _goalCategoryLabel(InsightsCategory? category) => switch (category) {
  null => 'Any category',
  InsightsCategory.communication => 'Communication',
  InsightsCategory.romance => 'Romance',
  InsightsCategory.qualityTime => 'Quality time',
  InsightsCategory.care => 'Care',
  InsightsCategory.surprises => 'Surprises',
  InsightsCategory.occasionPreparation => 'Occasion preparation',
};

class _UnclassifiedSummary extends StatelessWidget {
  const _UnclassifiedSummary({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => TogetherCard(
    child: Row(
      children: [
        const Icon(Icons.more_horiz_rounded),
        const SizedBox(width: TogetherSpacing.x12),
        Expanded(
          child: Text(
            '$count ${count == 1 ? 'action' : 'actions'} not yet categorized',
          ),
        ),
      ],
    ),
  );
}

String _formatRange(
  InsightsDateRange range,
  String locale,
  CalendarDateSystem system,
) {
  final start = range.start;
  final end = range.end;
  if (system == CalendarDateSystem.gregorian) {
    final day = intl.DateFormat.d(locale);
    final year = intl.DateFormat.y(locale);
    final monthDay = intl.DateFormat.MMMd(locale);
    final endYear = year.format(end);
    if (start.year == end.year && start.month == end.month) {
      return '${monthDay.format(start)} – ${day.format(end)}, $endYear';
    }
    if (start.year == end.year) {
      return '${monthDay.format(start)} – ${monthDay.format(end)}, $endYear';
    }
    final fullMonthDay = intl.DateFormat.yMMMd(locale);
    return '${fullMonthDay.format(start)} – ${fullMonthDay.format(end)}';
  }
  if (system.yearOf(start) == system.yearOf(end) &&
      system.monthOf(start) == system.monthOf(end)) {
    final month = formatDateInCalendar(
      start,
      system: system,
      locale: locale,
      style: CalendarDateFormatStyle.monthYear,
    ).split(' ').first;
    return '${system.dayOf(start)}–${system.dayOf(end)} $month ${system.yearOf(end)}';
  }
  if (system.yearOf(start) == system.yearOf(end)) {
    return '${formatDateInCalendar(start, system: system, locale: locale)} – ${formatDateInCalendar(end, system: system, locale: locale)}';
  }
  return '${formatDateInCalendar(start, system: system, locale: locale)} – ${formatDateInCalendar(end, system: system, locale: locale)}';
}

DateTime _dateOnly(DateTime value) {
  final local = value.isUtc ? value.toLocal() : value;
  return DateTime(local.year, local.month, local.day);
}
