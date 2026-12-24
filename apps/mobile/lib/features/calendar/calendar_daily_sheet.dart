import 'package:flutter/material.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../l10n/app_localizations.dart';
import 'calendar_fixtures.dart';

class CalendarDailySheet extends StatelessWidget {
  const CalendarDailySheet({
    super.key,
    required this.date,
    required this.events,
    this.onOpenAgenda,
  });
  final DateTime date;
  final List<CalendarEvent> events;
  final VoidCallback? onOpenAgenda;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final ordered = [...events]..sort(compareCalendarEvents);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .8,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          24,
          0,
          24,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                        context.formatCalendarWeekdayDate(
                          date,
                          locale: Localizations.localeOf(context).toString(),
                        ),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(s.calendarEventCount(ordered.length)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (onOpenAgenda != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: onOpenAgenda,
                  child: const Text('Open agenda'),
                ),
              ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var i = 0; i < ordered.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 72,
                            child: Text(ordered[i].timeLabel(context)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Material(
                              color: ordered[i].category.color.withValues(
                                alpha: .16,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    Navigator.of(context).pop(ordered[i]),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ordered[i].title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      Text(ordered[i].category.label),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
