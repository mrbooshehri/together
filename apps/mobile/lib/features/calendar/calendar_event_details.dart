import 'package:flutter/material.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../l10n/app_localizations.dart';
import 'calendar_fixtures.dart';

/// Short read-only detail sheet for one Calendar event occurrence.
class CalendarEventDetails extends StatelessWidget {
  const CalendarEventDetails({
    super.key,
    required this.event,
    this.timeLabelOverride,
  });

  final CalendarEvent event;
  final String? timeLabelOverride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final muted = theme.extension<TogetherPalette>()!.secondaryText;
    final startDate = context.formatCalendarDate(
      event.date,
      style: CalendarDateFormatStyle.long,
      locale: locale,
    );
    final endDate = event.endDate == null
        ? null
        : context.formatCalendarDate(
            event.endDate!,
            style: CalendarDateFormatStyle.long,
            locale: locale,
          );
    final fullDate = endDate == null ? startDate : '$startDate – $endDate';
    final start = timeLabelOverride ?? event.timeLabel(context);
    final end = event.isAllDay || event.endTime == null
        ? null
        : MaterialLocalizations.of(context).formatTimeOfDay(event.endTime!);
    final time = end == null ? start : '$start – $end';

    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .8,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(width: TogetherSpacing.x8),
                    IconButton.filledTonal(
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      style: IconButton.styleFrom(
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: TogetherSpacing.x8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: event.category.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: TogetherSpacing.x8),
                    Flexible(
                      child: Text(
                        event.category.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TogetherSpacing.x16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(TogetherSpacing.x16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              TogetherRadius.medium,
                            ),
                          ),
                          child: Semantics(
                            label: '$fullDate, $time',
                            excludeSemantics: true,
                            child: Column(
                              children: [
                                _InfoRow(
                                  icon: TogetherIconography.of(
                                    TogetherSymbol.calendarDays,
                                  ),
                                  value: fullDate,
                                ),
                                const SizedBox(height: TogetherSpacing.x12),
                                _InfoRow(
                                  icon: Icons.access_time_outlined,
                                  value: time,
                                ),
                                if (event.location case final location?
                                    when location.isNotEmpty) ...[
                                  const SizedBox(height: TogetherSpacing.x12),
                                  _InfoRow(
                                    icon: Icons.location_on_outlined,
                                    value: location,
                                  ),
                                ],
                                if (event.reminder case final reminder?
                                    when reminder.isNotEmpty) ...[
                                  const SizedBox(height: TogetherSpacing.x12),
                                  _InfoRow(
                                    icon: TogetherIconography.of(
                                      TogetherSymbol.alarmClock,
                                    ),
                                    value: reminder,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: TogetherSpacing.x16),
                        _InfoRow(
                          icon: TogetherIconography.of(TogetherSymbol.calendar),
                          value: event.source,
                          color: muted,
                        ),
                        if (event.notes case final notes?
                            when notes.isNotEmpty) ...[
                          const SizedBox(height: TogetherSpacing.x16),
                          Text(
                            AppLocalizations.of(context)!.calendarNotes,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: TogetherSpacing.x4),
                          Text(notes),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.value, this.color});

  final IconData icon;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        icon,
        size: TogetherIcons.button,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: TogetherSpacing.x12),
      Expanded(child: Text(value)),
    ],
  );
}
