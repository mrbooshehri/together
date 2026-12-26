import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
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
        TogetherResponsiveSectionActionHeader(
          title: 'Coming up',
          actionLabel: showAll ? strings.calendarShowLess : 'All events',
          onAction: onToggle,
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
              eventEndDate: shown[i].endDate,
              time: shown[i].timeRangeLabel(context),
              category: shown[i].category.label,
              onTap: () => onEvent(shown[i]),
            ),
          ],
        const SizedBox(height: 24),
      ],
    );
  }
}
