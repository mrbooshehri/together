import 'package:flutter/material.dart';

export 'calendar_event_details.dart';

import '../../design_system/design_system.dart';
import 'calendar_category.dart';

class CalendarModeControls extends StatelessWidget {
  const CalendarModeControls({
    super.key,
    required this.year,
    required this.yearView,
    required this.onYearViewChanged,
  });

  final int year;
  final bool yearView;
  final ValueChanged<bool> onYearViewChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    children: [
      SizedBox(
        width: 90,
        child: Text(
          year.toString(),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      TogetherSegmentedControl<bool>(
        semanticLabel: 'Calendar view',
        selected: yearView,
        segments: const [
          TogetherSegmentOption(value: false, label: 'Month'),
          TogetherSegmentOption(value: true, label: 'Year'),
        ],
        onSelected: onYearViewChanged,
      ),
    ],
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
  });
  final Set<String> selected;
  final void Function(String, bool) onChanged;
  final List<String> sources;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = sources.where(selected.contains).length;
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
                        : 'Device calendar integration is not yet available.',
                  ),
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
                  const SizedBox(height: 16),
                  Text(
                    '$visible of ${sources.length} calendars visible',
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
