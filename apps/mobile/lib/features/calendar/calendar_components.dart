import 'dart:math' as math;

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
    builder: (context, constraints) => SizedBox(
      width: constraints.maxWidth,
      child: TogetherSegmentedControl<bool>(
        key: const ValueKey('calendar-view-selector'),
        semanticLabel: 'Calendar view',
        selected: yearView,
        segments: const [
          TogetherSegmentOption(value: false, label: 'Month'),
          TogetherSegmentOption(value: true, label: 'Year'),
        ],
        onSelected: onYearViewChanged,
      ),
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
    builder: (context, constraints) {
      const filters = [
        'All',
        'Occasions',
        'Plans',
        'Care',
        'Reminders',
        'Calendar',
      ];
      const gap = TogetherSpacing.x8;
      final style = Theme.of(context).textTheme.labelMedium
          ?.copyWith(fontSize: 12);
      final painter = TextPainter(
        text: TextSpan(text: 'Occasions', style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      // Three columns are the normal arrangement. Move to two when a full
      // readable label plus category key cannot fit at the active text scale.
      final threeColumnWidth = (constraints.maxWidth - gap * 2) / 3;
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final measuredLabelRoom = scale <= 1.2
          ? 98.0
          : math.max(76.0, painter.width + 29);
      final columns = threeColumnWidth >= measuredLabelRoom ? 3 : 2;
      painter.dispose();
      final cellWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
      var rowHeight = 48.0;
      for (final label in filters) {
        final labelPainter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: cellWidth - 30);
        rowHeight = math.max(rowHeight, labelPainter.height + 16);
        labelPainter.dispose();
      }
      final rows = <Widget>[];
      for (var start = 0; start < filters.length; start += columns) {
        final rowFilters = filters.skip(start).take(columns).toList();
        rows.add(
          SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < rowFilters.length; index++) ...[
                  if (index > 0) const SizedBox(width: gap),
                  Expanded(
                    child: TogetherFilterPill(
                      key: ValueKey('calendar-filter-${rowFilters[index]}'),
                      visualKey: ValueKey(
                        'calendar-filter-surface-${rowFilters[index]}',
                      ),
                      indicatorKey: ValueKey(
                        'calendar-filter-dot-${rowFilters[index]}',
                      ),
                      labelKey: ValueKey(
                        'calendar-filter-label-${rowFilters[index]}',
                      ),
                      label: rowFilters[index],
                      selected: selected == rowFilters[index],
                      fullWidth: true,
                      visualHeight: 42,
                      labelFontSize: 12,
                      maxWidth:
                          (constraints.maxWidth - gap * (columns - 1)) /
                          columns,
                      selectedBackgroundColor: TogetherColors.sage,
                      selectedForegroundColor: TogetherColors.ink,
                      indicatorColor: switch (rowFilters[index]) {
                        'Occasions' => CalendarCategory.occasion.color,
                        'Plans' => CalendarCategory.plan.color,
                        'Care' => CalendarCategory.care.color,
                        'Reminders' => CalendarCategory.reminder.color,
                        'Calendar' => CalendarCategory.calendar.color,
                        _ => null,
                      },
                      onPressed: () => onSelected(rowFilters[index]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
        if (start + columns < filters.length) {
          rows.add(const SizedBox(height: gap));
        }
      }
      return Column(
        key: const ValueKey('calendar-category-filters'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      );
    },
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
    required this.periodTitle,
    required this.longestMonthTitle,
    required this.showToday,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.monthView,
    required this.yearContent,
    required this.bodyHeight,
  });

  final bool yearView;
  final String periodTitle;
  final String longestMonthTitle;
  final bool showToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final Widget monthView;
  final Widget yearContent;
  final double bodyHeight;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = TogetherMotion.shouldReduce(context);
    return TogetherCard(
      key: const ValueKey('calendar-unified-view-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final contentHeightLimit = viewportHeight * (textScale > 1.25 ? .86 : .72);
    final modalHeightLimit = math.min(
      viewportHeight * .9 - 32,
      contentHeightLimit,
    );
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: modalHeightLimit),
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
                    TogetherButton(
                      onPressed: isDiscoveringCalendars
                          ? null
                          : onDiscoverDeviceCalendars,
                      variant: TogetherButtonVariant.tertiary,
                      leadingSymbol: TogetherSymbol.refreshCw,
                      loading: isDiscoveringCalendars,
                      label: isDiscoveringCalendars
                          ? 'Checking device calendars…'
                          : 'Discover device calendars',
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
                          color: selected.contains(sources[i])
                              ? TogetherColors.filterSelectedBackground
                                    .withValues(
                                      alpha: theme.brightness == Brightness.dark
                                          ? .22
                                          : .5,
                                    )
                              : theme.colorScheme.surfaceContainerHighest,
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
                                      color: theme.colorScheme.surface,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      TogetherIconography.of(
                                        i == 0
                                            ? TogetherSymbol.handHeart
                                            : TogetherSymbol.calendarCog,
                                      ),
                                      size: TogetherIcons.button,
                                      color: theme
                                          .extension<TogetherPalette>()!
                                          .accent,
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
                  TogetherButton(
                    onPressed: () => Navigator.of(context).pop(),
                    label: 'Done',
                    fullWidth: true,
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
