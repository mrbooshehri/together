import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';

/// A focused index for the user's time and scheduling workflows.
final class SchedulePage extends StatelessWidget {
  const SchedulePage({
    super.key,
    required this.onBack,
    required this.onOccasions,
    required this.onReminders,
    required this.onAvailability,
    required this.onCalendarSources,
    this.selectedDate,
    this.dateSystem = CalendarDateSystem.gregorian,
    this.onAddOccasion,
  });

  final VoidCallback onBack;
  final VoidCallback onOccasions;
  final VoidCallback onReminders;
  final VoidCallback onAvailability;
  final VoidCallback onCalendarSources;
  final DateTime? selectedDate;
  final CalendarDateSystem dateSystem;
  final ValueChanged<DateTime>? onAddOccasion;

  String _dateLabel(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    if (dateSystem == CalendarDateSystem.gregorian) {
      return DateFormat.yMMMMEEEEd(locale).format(date);
    }
    final jalali = JalaliDate.fromGregorian(date);
    return '${DateFormat.EEEE(locale).format(date)}, '
        '${jalali.day} ${JalaliCalendar.monthNames[jalali.month - 1]}, '
        '${jalali.year}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: ListView(
        key: const PageStorageKey<String>('schedule-workspace'),
        padding: EdgeInsetsDirectional.fromSTEB(
          24,
          12,
          24,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          TogetherSecondaryPageHeader(onBack: onBack),
          const SizedBox(height: TogetherSpacing.x24),
          Text('Schedule', style: Theme.of(context).textTheme.headlineLarge),
          if (selectedDate != null && onAddOccasion != null) ...[
            const SizedBox(height: TogetherSpacing.x24),
            TogetherGroupedSection(
              title: 'For ${_dateLabel(context, selectedDate!)}',
              rows: [
                TogetherGroupedRow.destination(
                  key: const ValueKey('schedule-add-occasion'),
                  title: 'Add an occasion',
                  leading: const Icon(Icons.event_outlined),
                  onTap: () => onAddOccasion!(selectedDate!),
                ),
              ],
            ),
          ],
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'Scheduled moments',
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-occasions'),
                title: 'Occasions',
                leading: const Icon(Icons.celebration_outlined),
                onTap: onOccasions,
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-reminders'),
                title: 'Reminders',
                leading: const Icon(Icons.notifications_outlined),
                onTap: onReminders,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'Time management',
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-availability'),
                title: 'Availability',
                leading: const Icon(Icons.schedule_outlined),
                onTap: onAvailability,
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-calendar-sources'),
                title: 'Calendar sources',
                leading: const Icon(Icons.calendar_view_month_outlined),
                onTap: onCalendarSources,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
