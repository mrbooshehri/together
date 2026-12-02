import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../design_system/design_system.dart';
import 'calendar_category.dart';
import 'together_period_navigator.dart';

class CalendarMonthView extends StatefulWidget {
  const CalendarMonthView({
    super.key,
    required this.displayed,
    required this.selected,
    required this.events,
    required this.today,
    required this.onPick,
    required this.onMove,
    required this.onToday,
  });

  final DateTime displayed;
  final DateTime selected;
  final List<CalendarYearEvent> events;
  final DateTime today;
  final ValueChanged<DateTime> onPick;
  final ValueChanged<int> onMove;
  final VoidCallback onToday;

  @override
  State<CalendarMonthView> createState() => _CalendarMonthViewState();
}

class _CalendarMonthViewState extends State<CalendarMonthView> {
  // Keep the internal PageView's storage separate from the outer ListView.
  final _pageStorage = PageStorageBucket();

  @override
  Widget build(BuildContext context) {
    final displayed = widget.displayed;
    final selected = widget.selected;
    final onPick = widget.onPick;
    final onMove = widget.onMove;
    return Column(
      children: [
        _MonthHeader(
          displayed: displayed,
          showToday:
              !DateUtils.isSameDay(selected, widget.today) ||
              displayed.year != widget.today.year ||
              displayed.month != widget.today.month,
          onToday: widget.onToday,
          onMove: onMove,
        ),
        const SizedBox(height: 8),
        PageStorage(
          bucket: _pageStorage,
          child: TableCalendar<void>(
            focusedDay: displayed,
            firstDay: DateTime(2020),
            lastDay: DateTime(2035, 12, 31),
            currentDay: widget.today,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const {CalendarFormat.month: 'Month'},
            startingDayOfWeek: StartingDayOfWeek.monday,
            sixWeekMonthsEnforced: false,
            headerVisible: false,
            rowHeight: math.max(
              44,
              MediaQuery.textScalerOf(context).scale(18) + 14,
            ),
            daysOfWeekHeight: 22,
            selectedDayPredicate: (day) => DateUtils.isSameDay(day, selected),
            onDaySelected: (day, _) => onPick(day),
            onPageChanged: (day) {
              if (day.month != displayed.month || day.year != displayed.year) {
                onMove(
                  day.month -
                      displayed.month +
                      (day.year - displayed.year) * 12,
                );
              }
            },
            eventLoader: (day) =>
                widget.events.any(
                  (event) => DateUtils.isSameDay(day, event.date),
                )
                ? const [Object()]
                : const [],
            calendarBuilders: CalendarBuilders<void>(
              selectedBuilder: (context, day, focused) =>
                  _dayCell(context, day, selected: true),
              todayBuilder: (context, day, focused) =>
                  _dayCell(context, day, today: true),
              defaultBuilder: (context, day, focused) => _dayCell(context, day),
              outsideBuilder: (context, day, focused) =>
                  _dayCell(context, day, outside: true),
              markerBuilder: (context, day, _) {
                final categories = CalendarCategory.values.where(
                  (category) => widget.events.any(
                    (event) =>
                        DateUtils.isSameDay(day, event.date) &&
                        event.category == category,
                  ),
                );
                if (categories.isEmpty) return const SizedBox.shrink();
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final category in categories)
                        Container(
                          key: ValueKey(
                            'calendar-marker-${day.year}-${day.month}-${day.day}-${category.name}',
                          ),
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: category.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            calendarStyle: CalendarStyle(
              outsideTextStyle: TextStyle(
                color: Theme.of(context)
                    .extension<TogetherPalette>()!
                    .secondaryText,
              ),
              defaultTextStyle: const TextStyle(fontSize: 14),
              todayDecoration: const BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.rectangle,
              ),
              selectedDecoration: const BoxDecoration(
                color: TogetherColors.sage,
                borderRadius: BorderRadius.all(Radius.circular(11)),
              ),
              markerDecoration: const BoxDecoration(
                color: TogetherColors.information,
                shape: BoxShape.circle,
              ),
              markerSize: 4,
              markersMaxCount: 2,
              markersAnchor: 0.9,
              cellMargin: const EdgeInsets.all(2),
            ),
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(fontSize: 12),
              weekendStyle: TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dayCell(
    BuildContext context,
    DateTime day, {
    bool selected = false,
    bool today = false,
    bool outside = false,
  }) {
    final muted = Theme.of(context).extension<TogetherPalette>()!.secondaryText;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min(
            constraints.maxWidth,
            math.min(
              constraints.maxHeight,
              math.max(32.0, MediaQuery.textScalerOf(context).scale(14) + 8),
            ),
          );
          return Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? TogetherColors.sage : null,
                borderRadius: BorderRadius.circular(11),
                border: today && !selected
                    ? Border.all(color: TogetherColors.sage)
                    : null,
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected
                      ? TogetherColors.ink
                      : outside
                      ? muted
                      : null,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.displayed,
    required this.showToday,
    required this.onToday,
    required this.onMove,
  });
  final DateTime displayed;
  final bool showToday;
  final VoidCallback onToday;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            DateFormat.MMMM().format(displayed),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TogetherPeriodNavigator(
            variant: TogetherPeriodSurface.month,
            previousLabel: 'Previous month',
            nextLabel: 'Next month',
            onPrevious: () => onMove(-1),
            onNext: () => onMove(1),
            showCurrentPeriodShortcut: showToday,
            currentPeriodLabel: 'Go to today',
            onCurrentPeriod: onToday,
            shortcutKeyPrefix: 'calendar',
          ),
        ],
      ),
    );
  }
}
