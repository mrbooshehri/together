import 'package:flutter/material.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';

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
  });

  final VoidCallback onBack;
  final ValueChanged<DateTime?> onOccasions;
  final VoidCallback onReminders;
  final VoidCallback onAvailability;
  final VoidCallback onCalendarSources;
  final DateTime? selectedDate;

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
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'Scheduled moments',
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-occasions'),
                title: 'Occasions',
                leading: const TogetherSymbolIcon(TogetherSymbol.partyPopper),
                onTap: () => onOccasions(selectedDate),
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-reminders'),
                title: 'Reminders',
                leading: const TogetherSymbolIcon(TogetherSymbol.alarmClock),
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
                leading: const TogetherSymbolIcon(TogetherSymbol.clock4),
                onTap: onAvailability,
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('schedule-calendar-sources'),
                title: 'Calendar settings',
                leading: const TogetherSymbolIcon(TogetherSymbol.calendarCog),
                onTap: onCalendarSources,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
