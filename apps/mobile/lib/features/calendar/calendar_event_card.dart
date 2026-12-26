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
  });

  final String title;
  final String time;
  final String category;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final fullDate = context.formatCalendarDate(date, locale: locale);
    final month = context.formatCalendarDate(
      date,
      locale: locale,
      style: CalendarDateFormatStyle.shortMonth,
    );
    final categoryColor = CalendarCategory.fromLabel(category).color;
    return Semantics(
      key: const ValueKey('calendar-event-card-semantics'),
      button: true,
      label: '$title, $category, $time, $fullDate',
      child: TogetherCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(TogetherRadius.medium),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      month.toUpperCase(),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.labelSmall,
                    ),
                    Text(
                      context.calendarDateSystem.dayOf(date).toString(),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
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
