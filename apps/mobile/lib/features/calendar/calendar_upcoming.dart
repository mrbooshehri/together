import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'calendar_event_card.dart';
import 'calendar_fixtures.dart';

class CalendarUpcoming extends StatelessWidget {
  const CalendarUpcoming({
    super.key,
    required this.events,
    required this.showAll,
    required this.onToggle,
    required this.onEvent,
  });
  final List<CalendarEvent> events;
  final bool showAll;
  final VoidCallback onToggle;
  final ValueChanged<CalendarEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final shown = showAll ? events : events.take(3).toList();
    final strings = AppLocalizations.of(context)!;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final title = Text(
              'Coming up',
              style: Theme.of(context).textTheme.headlineSmall,
            );
            final action = TextButton(
              onPressed: onToggle,
              child: Text(
                showAll ? strings.calendarShowLess : strings.calendarViewAll,
              ),
            );
            if (constraints.maxWidth < 360 &&
                MediaQuery.textScalerOf(context).scale(16) > 22) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: action,
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: title),
                action,
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(strings.calendarNoUpcoming),
          )
        else
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            CalendarEventCard(
              title: shown[i].title,
              date: shown[i].date,
              time: shown[i].timeLabel(context),
              category: shown[i].category.label,
              onTap: () => onEvent(shown[i]),
            ),
          ],
        const SizedBox(height: 24),
      ],
    );
  }
}
