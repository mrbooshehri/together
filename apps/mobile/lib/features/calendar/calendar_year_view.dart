import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';
import '../../l10n/app_localizations.dart';
import 'calendar_category.dart';
import 'together_period_navigator.dart';

class CalendarYearView extends StatelessWidget {
  const CalendarYearView({
    super.key,
    required this.year,
    this.dateSystem = CalendarDateSystem.gregorian,
    required this.current,
    required this.selected,
    required this.events,
    required this.onPick,
    required this.onYearChange,
    required this.onToday,
  });

  final int year;
  final CalendarDateSystem dateSystem;
  final DateTime current;
  final DateTime selected;
  final List<CalendarYearEvent> events;
  final ValueChanged<DateTime> onPick;
  final ValueChanged<int> onYearChange;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(16);
      final columns = textScale >= 28
          ? 2
          : textScale >= 21 || constraints.maxWidth < 240
          ? 3
          : constraints.maxWidth >= 340
          ? 4
          : 3;
      final rows = (12 / columns).ceil();
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '12 months',
                  style: TextStyle(
                    color: Theme.of(context)
                        .extension<TogetherPalette>()!
                        .secondaryText,
                  ),
                ),
              ),
              TogetherPeriodNavigator(
                variant: TogetherPeriodSurface.year,
                previousLabel: 'Previous year',
                nextLabel: 'Next year',
                onPrevious: () => onYearChange(-1),
                onNext: () => onYearChange(1),
                showCurrentPeriodShortcut:
                    year != current.year ||
                    !DateUtils.isSameDay(selected, current),
                currentPeriodLabel: 'Go to today',
                onCurrentPeriod: onToday,
                shortcutKeyPrefix: 'calendar',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              for (var row = 0; row < rows; row++)
                Padding(
                  padding: EdgeInsets.only(bottom: row == rows - 1 ? 0 : 10),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var column = 0; column < columns; column++)
                          if (row * columns + column < 12)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: column == columns - 1 ? 0 : 10,
                                ),
                                child: CalendarYearMonthTile(
                                  year: year,
                                  month: row * columns + column + 1,
                                  dateSystem: dateSystem,
                                  current: current,
                                  events: events,
                                  onTap: onPick,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class CalendarYearMonthTile extends StatelessWidget {
  const CalendarYearMonthTile({
    super.key,
    required this.year,
    required this.month,
    required this.dateSystem,
    required this.current,
    required this.events,
    required this.onTap,
  });
  final int year;
  final int month;
  final CalendarDateSystem dateSystem;
  final DateTime current;
  final List<CalendarYearEvent> events;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final active =
        dateSystem.yearOf(current) == year &&
        dateSystem.monthOf(current) == month;
    final monthEvents = events
        .where(
          (event) =>
              !DateUtils.dateOnly(event.date).isBefore(DateTime(2020)) &&
              !DateUtils.dateOnly(event.date).isAfter(DateTime(2035, 12, 31)) &&
              dateSystem.yearOf(event.date) == year &&
              dateSystem.monthOf(event.date) == month,
        )
        .toList();
    final canonicalStart = dateSystem.firstDayOfMonth(year, month);
    final canonicalEnd = month == 12
        ? dateSystem.firstDayOfYear(year + 1)
        : dateSystem.firstDayOfMonth(year, month + 1);
    final minimumDate = DateTime(2020);
    final maximumDate = DateTime(2035, 12, 31);
    final available =
        !canonicalStart.isAfter(maximumDate) &&
        canonicalEnd.isAfter(minimumDate);
    final selectableDate = canonicalStart.isBefore(minimumDate)
        ? minimumDate
        : canonicalStart;
    final categories = CalendarCategory.values.where(
      (category) => monthEvents.any((event) => event.category == category),
    );
    final muted = active
        ? TogetherColors.ink.withValues(alpha: .7)
        : Theme.of(context).extension<TogetherPalette>()!.secondaryText;
    final fullMonthName = dateSystem == CalendarDateSystem.gregorian
        ? DateFormat.MMMM().format(DateTime(year, month))
        : JalaliCalendar.monthNames[month - 1];
    final compactMonthName = dateSystem == CalendarDateSystem.gregorian
        ? DateFormat.MMM().format(DateTime(year, month))
        : JalaliCalendar.monthAbbreviations[month - 1];
    return Semantics(
      key: ValueKey('calendar-year-month-$year-$month'),
      button: available,
      label:
          '$fullMonthName $year${active ? '. Current month' : ''}${available ? '' : '. Unavailable'}',
      child: Material(
        color: active
            ? TogetherColors.sage
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: available ? () => onTap(selectableDate) : null,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        compactMonthName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: !available
                              ? muted
                              : active
                              ? TogetherColors.ink
                              : null,
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context)!
                            .calendarEventCount(monthEvents.length),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (categories.isEmpty)
                    Text(
                      '—',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: muted),
                    )
                  else
                    Wrap(
                      spacing: 4,
                      children: [
                        for (final category in categories)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: category.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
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
