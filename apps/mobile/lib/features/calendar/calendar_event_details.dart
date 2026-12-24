import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import '../../l10n/app_localizations.dart';
import 'calendar_fixtures.dart';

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
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final muted = theme.extension<TogetherPalette>()!.secondaryText;
    final time = timeLabelOverride ?? event.timeLabel(context);
    final end = event.isAllDay || event.endTime == null
        ? null
        : MaterialLocalizations.of(context).formatTimeOfDay(event.endTime!);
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
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: event.category.color.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(
                          TogetherRadius.pill,
                        ),
                      ),
                      child: Row(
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
                          const SizedBox(width: 8),
                          Text(event.category.label),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      tooltip: s.close,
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
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(event.title, style: theme.textTheme.headlineLarge),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: event.category.color.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Semantics(
                            label:
                                '${context.formatCalendarWeekdayDate(event.date, locale: locale)}, ${end == null ? time : '$time – $end'}',
                            excludeSemantics: true,
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        context
                                            .formatCalendarDate(
                                              event.date,
                                              style: CalendarDateFormatStyle
                                                  .monthYear,
                                              locale: locale,
                                            )
                                            .split(' ')
                                            .first
                                            .toUpperCase(),
                                        style: theme.textTheme.labelSmall,
                                      ),
                                      Text(
                                        '${context.calendarDateSystem.dayOf(event.date)}',
                                        style: theme.textTheme.titleLarge,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${DateFormat.EEEE(locale).format(event.date)} · ${context.calendarDateSystem.yearOf(event.date)}',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time_outlined,
                                            size: 16,
                                            color: muted,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              end == null
                                                  ? time
                                                  : '$time – $end',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (event.location != null &&
                            event.location!.isNotEmpty)
                          _InfoRow(
                            icon: Icons.location_on_outlined,
                            label: s.calendarLocation,
                            value: event.location!,
                            muted: muted,
                          ),
                        if (event.reminder != null &&
                            event.reminder!.isNotEmpty)
                          _InfoRow(
                            icon: Icons.notifications_outlined,
                            label: s.calendarReminder,
                            value: event.reminder!,
                            muted: muted,
                          ),
                        _InfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: s.calendarSource,
                          value: event.source,
                          muted: muted,
                        ),
                        if (event.notes != null && event.notes!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            s.calendarNotes,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(event.notes!),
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
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.muted,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color muted;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: muted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: muted),
              ),
              Text(value),
            ],
          ),
        ),
      ],
    ),
  );
}
