import 'package:flutter/material.dart';

import '../../domain/calendar_source.dart';

export 'calendar_event_details.dart';

import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';
import 'calendar_category.dart';

class CalendarModeControls extends StatelessWidget {
  const CalendarModeControls({
    super.key,
    required this.year,
    required this.yearView,
    required this.dateSystem,
    required this.onYearViewChanged,
    required this.onDateSystemChanged,
    required this.onOpenSettings,
  });

  final int year;
  final bool yearView;
  final CalendarDateSystem dateSystem;
  final ValueChanged<bool> onYearViewChanged;
  final ValueChanged<CalendarDateSystem> onDateSystemChanged;
  final VoidCallback onOpenSettings;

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
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$year', style: Theme.of(context).textTheme.labelMedium),
            Text(
              dateSystem == CalendarDateSystem.gregorian
                  ? 'Gregorian'
                  : 'Jalali',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        IconButton(
          key: const ValueKey('calendar-settings'),
          tooltip: 'Calendar settings',
          visualDensity: VisualDensity.compact,
          onPressed: onOpenSettings,
          icon: const Icon(Icons.tune_rounded),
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
    builder: (context, constraints) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in [
            'All',
            'Occasions',
            'Plans',
            'Care',
            'Reminders',
            'My calendars',
          ]) ...[
            if (filter != 'All') const SizedBox(width: 8),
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
                _ => null,
              },
              onPressed: () => onSelected(filter),
            ),
          ],
        ],
      ),
    ),
  );
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 8,
    children: [
      for (final category in CalendarCategory.values)
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '● ',
                style: TextStyle(color: category.color),
              ),
              TextSpan(text: category.label),
            ],
          ),
        ),
    ],
  );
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
