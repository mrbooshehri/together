import 'package:flutter/material.dart';

import '../../domain/calendar_source.dart';

export 'calendar_event_details.dart';

import '../../design_system/design_system.dart';
import 'calendar_category.dart';

class CalendarModeControls extends StatelessWidget {
  const CalendarModeControls({
    super.key,
    required this.yearView,
    required this.onYearViewChanged,
  });

  final bool yearView;
  final ValueChanged<bool> onYearViewChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: TogetherSpacing.x8,
      children: [
        SizedBox(
          width: constraints.maxWidth < 380 ? constraints.maxWidth : 240,
          child: TogetherSegmentedControl<bool>(
            semanticLabel: 'Calendar view',
            selected: yearView,
            segments: const [
              TogetherSegmentOption(value: false, label: 'Month'),
              TogetherSegmentOption(value: true, label: 'Year'),
            ],
            onSelected: onYearViewChanged,
          ),
        ),
      ],
    ),
  );
}

class CalendarFilterChips extends StatelessWidget {
  const CalendarFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      key: const ValueKey('calendar-category-filters'),
      spacing: TogetherSpacing.x8,
      runSpacing: TogetherSpacing.x4,
      children: [
        for (final filter in [
          'All',
          'Occasions',
          'Plans',
          'Care',
          'Reminders',
          'Calendar',
        ])
          TogetherFilterPill(
            key: ValueKey('calendar-filter-$filter'),
            label: filter,
            selected: selected == filter,
            maxWidth: constraints.maxWidth,
            indicatorColor: switch (filter) {
              'Occasions' => CalendarCategory.occasion.color,
              'Plans' => CalendarCategory.plan.color,
              'Care' => CalendarCategory.care.color,
              'Reminders' => CalendarCategory.reminder.color,
              'Calendar' => CalendarCategory.calendar.color,
              _ => null,
            },
            onPressed: () => onSelected(filter),
          ),
      ],
    ),
  );
}

class CalendarPeriodHeader extends StatelessWidget {
  const CalendarPeriodHeader({
    super.key,
    required this.title,
    required this.longestMonthTitle,
    required this.yearView,
    required this.showToday,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final String title;
  final String longestMonthTitle;
  final bool yearView;
  final bool showToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = Theme.of(context).textTheme.titleLarge;
      final painter = TextPainter(
        text: TextSpan(text: longestMonthTitle, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      const gap = TogetherSpacing.x12;
      const navigatorWidth = 144.0;
      final inline =
          painter.width + gap + navigatorWidth <= constraints.maxWidth;
      final stackedTitlePainter = TextPainter(
        text: TextSpan(text: longestMonthTitle, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final height = inline
          ? 48.0
          : stackedTitlePainter.height + TogetherSpacing.x8 + 48;
      final navigator = TogetherPeriodNavigator(
        variant: yearView
            ? TogetherPeriodSurface.year
            : TogetherPeriodSurface.month,
        previousLabel: yearView ? 'Previous year' : 'Previous month',
        nextLabel: yearView ? 'Next year' : 'Next month',
        onPrevious: onPrevious,
        onNext: onNext,
        showCurrentPeriodShortcut: showToday,
        currentPeriodLabel: 'Go to today',
        onCurrentPeriod: onToday,
        shortcutKeyPrefix: 'calendar',
      );
      return SizedBox(
        key: const ValueKey('calendar-shared-period-header'),
        height: height,
        child: inline
            ? Row(
                children: [
                  Expanded(child: Text(title, style: style, softWrap: false)),
                  const SizedBox(width: gap),
                  navigator,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: style),
                  const SizedBox(height: TogetherSpacing.x8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: navigator,
                  ),
                ],
              ),
      );
    },
  );
}

class CalendarUnifiedViewCard extends StatelessWidget {
  const CalendarUnifiedViewCard({
    super.key,
    required this.yearView,
    required this.onYearViewChanged,
    required this.periodTitle,
    required this.longestMonthTitle,
    required this.showToday,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.monthView,
    required this.yearContent,
    required this.yearBodyHeight,
  });

  final bool yearView;
  final ValueChanged<bool> onYearViewChanged;
  final String periodTitle;
  final String longestMonthTitle;
  final bool showToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final Widget monthView;
  final Widget yearContent;
  final double yearBodyHeight;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final monthRowHeight = (textScaler.scale(18) + 14)
        .clamp(44.0, double.infinity)
        .toDouble();
    final weekdayHeight = (textScaler.scale(12) * 2.4)
        .clamp(22.0, double.infinity)
        .toDouble();
    // Reserve six weeks for Month and four complete rows for Year so changing
    // the selected granularity never pushes filters or Coming up vertically.
    final monthBodyHeight = monthRowHeight * 6 + weekdayHeight + 16;
    final bodyHeight = monthBodyHeight > yearBodyHeight
        ? monthBodyHeight
        : yearBodyHeight;
    final reduceMotion = TogetherMotion.shouldReduce(context);
    return TogetherCard(
      key: const ValueKey('calendar-unified-view-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalendarModeControls(
            yearView: yearView,
            onYearViewChanged: onYearViewChanged,
          ),
          const SizedBox(height: TogetherSpacing.x16),
          CalendarPeriodHeader(
            title: periodTitle,
            longestMonthTitle: longestMonthTitle,
            yearView: yearView,
            showToday: showToday,
            onPrevious: onPrevious,
            onNext: onNext,
            onToday: onToday,
          ),
          const SizedBox(height: TogetherSpacing.x12),
          SizedBox(
            key: const ValueKey('calendar-reserved-body'),
            height: bodyHeight,
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: SizedBox.expand(
                key: ValueKey(
                  yearView ? 'calendar-year-body' : 'calendar-month-body',
                ),
                child: yearView ? yearContent : monthView,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarOccasionCard extends StatelessWidget {
  const CalendarOccasionCard({super.key});

  @override
  Widget build(BuildContext context) => TogetherGradientCard(
    gradient: TogetherGradient.moments,
    child: const Text(
      'Next special occasion\n\n12 days\nAnniversary\nA little preparation goes a long way.',
    ),
  );
}

class CalendarSourcesSheet extends StatelessWidget {
  const CalendarSourcesSheet({
    super.key,
    required this.selected,
    required this.onChanged,
    this.sources = const ['Together activities'],
    this.isDemo = false,
    this.configuredSources = const [],
    this.onConfiguredSourceChanged,
    this.onReviewConfiguredSource,
    this.onDiscoverDeviceCalendars,
    this.isDiscoveringCalendars = false,
    this.discoveryMessage,
  });
  final Set<String> selected;
  final void Function(String, bool) onChanged;
  final List<String> sources;
  final bool isDemo;
  final List<CalendarSourceConfiguration> configuredSources;
  final void Function(CalendarSourceConfiguration, bool)?
  onConfiguredSourceChanged;
  final Future<void> Function(CalendarSourceConfiguration)?
  onReviewConfiguredSource;
  final Future<void> Function()? onDiscoverDeviceCalendars;
  final bool isDiscoveringCalendars;
  final String? discoveryMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible =
        sources.where(selected.contains).length +
        configuredSources
            .where(
              (source) =>
                  source.enabled &&
                  source.state == CalendarSourceState.available,
            )
            .length;
    final total = sources.length + configuredSources.length;
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .9 - 32,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Calendar sources',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isDemo
                        ? 'Example sources are not connected device calendars.'
                        : 'Device calendars are read-only. Choose which calendars appear in Together.',
                  ),
                  if (!isDemo && onDiscoverDeviceCalendars != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: isDiscoveringCalendars
                          ? null
                          : onDiscoverDeviceCalendars,
                      icon: isDiscoveringCalendars
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded),
                      label: Text(
                        isDiscoveringCalendars
                            ? 'Checking device calendars…'
                            : 'Discover device calendars',
                      ),
                    ),
                    if (discoveryMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(discoveryMessage!),
                    ],
                  ],
                  const SizedBox(height: 16),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < sources.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        Material(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => onChanged(
                              sources[i],
                              !selected.contains(sources[i]),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color:
                                          theme.colorScheme.secondaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      i == 0
                                          ? Icons.favorite_border
                                          : Icons.calendar_today_outlined,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      sources[i],
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  Switch(
                                    value: selected.contains(sources[i]),
                                    onChanged: (value) =>
                                        onChanged(sources[i], value),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  for (final source in configuredSources) ...[
                    const SizedBox(height: 10),
                    _ConfiguredCalendarSourceRow(
                      source: source,
                      onChanged: onConfiguredSourceChanged,
                      onReview: onReviewConfiguredSource,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    '$visible of $total calendars visible',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfiguredCalendarSourceRow extends StatelessWidget {
  const _ConfiguredCalendarSourceRow({
    required this.source,
    required this.onChanged,
    required this.onReview,
  });

  final CalendarSourceConfiguration source;
  final void Function(CalendarSourceConfiguration, bool)? onChanged;
  final Future<void> Function(CalendarSourceConfiguration)? onReview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canToggle =
        source.state == CalendarSourceState.available && onChanged != null;
    final status = switch (source.state) {
      CalendarSourceState.available => null,
      CalendarSourceState.missing => 'Calendar is unavailable',
      CalendarSourceState.removed => 'Calendar was removed',
      CalendarSourceState.permissionRevoked => 'Calendar access was revoked',
      CalendarSourceState.rediscoveredNeedsReview => 'Review before enabling',
    };
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: canToggle ? () => onChanged!(source, !source.enabled) : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_today_outlined, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(source.displayName, style: theme.textTheme.titleSmall),
                    if (status != null)
                      Text(status, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Switch(
                key: ValueKey('calendar-source-${source.id.value}'),
                value: source.enabled && canToggle,
                onChanged: canToggle
                    ? (enabled) => onChanged!(source, enabled)
                    : null,
              ),
              if (source.state == CalendarSourceState.rediscoveredNeedsReview &&
                  onReview != null)
                IconButton(
                  tooltip: 'Review calendar source',
                  onPressed: () => onReview!(source),
                  icon: const Icon(Icons.fact_check_outlined),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
