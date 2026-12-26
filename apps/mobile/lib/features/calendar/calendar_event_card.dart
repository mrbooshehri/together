import 'package:flutter/material.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import 'calendar_category.dart';

class CalendarEventCard extends StatelessWidget {
  const CalendarEventCard({
    super.key,
    required this.title,
    required this.date,
    required this.time,
    required this.category,
    required this.onTap,
    this.eventEndDate,
  });

  final String title;
  final String time;
  final String category;
  final DateTime date;
  final DateTime? eventEndDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final fullDate = context.formatCalendarDate(date, locale: locale);
    final completeDate = eventEndDate == null
        ? fullDate
        : '$fullDate – ${context.formatCalendarDate(eventEndDate!, locale: locale)}';
    final month = context.formatCalendarDate(
      date,
      locale: locale,
      style: CalendarDateFormatStyle.shortMonth,
    );
    final categoryColor = CalendarCategory.fromLabel(category).color;
    return Semantics(
      key: const ValueKey('calendar-event-card-semantics'),
      button: true,
      label: '$title, $category, $time, $completeDate',
      child: TogetherCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CalendarCompactDateTile(
                date: date,
                monthLabel: month,
                semanticsDate: fullDate,
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TogetherTypography.record),
                    const SizedBox(height: TogetherSpacing.x4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: TogetherSpacing.x4,
                      runSpacing: TogetherSpacing.x4,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: categoryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(category, style: theme.textTheme.bodySmall),
                        Text('·', style: theme.textTheme.bodySmall),
                        Text(time, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: TogetherSpacing.x8),
              Icon(
                Icons.chevron_right_rounded,
                size: TogetherIcons.button,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared active-calendar-aware date tile for compact record cards.
///
/// The visible month is formatted by the selected date system; the complete
/// date remains available to assistive technology even when the tile is small.
class CalendarCompactDateTile extends StatelessWidget {
  const CalendarCompactDateTile({
    super.key,
    required this.date,
    required this.monthLabel,
    required this.semanticsDate,
    this.backgroundColor,
    this.width = 56,
    this.height = 60,
  });

  final DateTime date;
  final String monthLabel;
  final String semanticsDate;
  final Color? backgroundColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsDate,
    excludeSemantics: true,
    child: Container(
      width: width,
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color:
            backgroundColor ??
            Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            monthLabel.toUpperCase(),
            maxLines: 1,
            softWrap: false,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          Text(
            context.calendarDateSystem.dayOf(date).toString(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    ),
  );
}
