import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';
import '../../domain/calendar_week.dart';
import 'calendar_category.dart';

class CalendarMonthView extends StatefulWidget {
  const CalendarMonthView({
    super.key,
    required this.displayed,
    required this.selected,
    required this.events,
    required this.today,
    required this.dateSystem,
    required this.bodyHeight,
    required this.onPick,
    required this.onMove,
  });

  final DateTime displayed;
  final DateTime selected;
  final List<CalendarYearEvent> events;
  final DateTime today;
  final CalendarDateSystem dateSystem;
  final ValueChanged<DateTime> onPick;
  final ValueChanged<int> onMove;
  final double bodyHeight;

  static double reservedBodyHeight(
    BuildContext context, {
    required DateTime displayed,
    required CalendarDateSystem dateSystem,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    final rowHeight = math.max(36.0, scaler.scale(18) * 1.4);
    final weekdayHeight = math.max(22.0, scaler.scale(12) * 2.4);
    final start = dateSystem.firstDayOfMonth(
      dateSystem.yearOf(displayed),
      dateSystem.monthOf(displayed),
    );
    final weekCount =
        (calendarWeekdayOffset(start) +
            dateSystem.daysInMonth(
              dateSystem.yearOf(displayed),
              dateSystem.monthOf(displayed),
            ) +
            6) ~/
        7;
    return rowHeight * weekCount + weekdayHeight + TogetherSpacing.x8;
  }

  @override
  State<CalendarMonthView> createState() => _CalendarMonthViewState();
}

class _CalendarMonthViewState extends State<CalendarMonthView> {
  // Keep the internal PageView's storage separate from the outer ListView.
  final _pageStorage = PageStorageBucket();

  double _rowHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final minimum = math.max(36.0, scaler.scale(18) * 1.4);
    final start = widget.dateSystem.firstDayOfMonth(
      widget.dateSystem.yearOf(widget.displayed),
      widget.dateSystem.monthOf(widget.displayed),
    );
    final weeks =
        (calendarWeekdayOffset(start) +
            widget.dateSystem.daysInMonth(
              widget.dateSystem.yearOf(widget.displayed),
              widget.dateSystem.monthOf(widget.displayed),
            ) +
            6) ~/
        7;
    final weekdayHeight = math.max(22.0, scaler.scale(12) * 2.4);
    return math.max(
      minimum,
      (widget.bodyHeight - weekdayHeight - TogetherSpacing.x8) / weeks,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayed = widget.displayed;
    final selected = widget.selected;
    final onPick = widget.onPick;
    final onMove = widget.onMove;
    final rowHeight = _rowHeight(context);
    return Column(
      children: [
        if (widget.dateSystem == CalendarDateSystem.gregorian)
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
              rowHeight: rowHeight,
              daysOfWeekHeight: math.max(
                22,
                MediaQuery.textScalerOf(context).scale(12) * 2.4,
              ),
              selectedDayPredicate: (day) => DateUtils.isSameDay(day, selected),
              onDaySelected: (day, _) => onPick(day),
              onPageChanged: (day) {
                if (day.month != displayed.month ||
                    day.year != displayed.year) {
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
                defaultBuilder: (context, day, focused) =>
                    _dayCell(context, day),
                outsideBuilder: (context, day, focused) =>
                    _dayCell(context, day, outside: true),
                markerBuilder: (context, day, _) => const SizedBox.shrink(),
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
          )
        else
          _JalaliMonthGrid(
            displayed: displayed,
            selected: selected,
            today: widget.today,
            events: widget.events,
            rowHeight: rowHeight,
            onPick: onPick,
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
    final categories = CalendarCategory.values
        .where(
          (category) => widget.events.any(
            (event) =>
                DateUtils.isSameDay(day, event.date) &&
                event.category == category,
          ),
        )
        .toList(growable: false);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Container(
            key: ValueKey(
              'calendar-day-cell-${day.year}-${day.month}-${day.day}',
            ),
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            decoration: BoxDecoration(
              color: selected ? TogetherColors.sage : null,
              borderRadius: BorderRadius.circular(11),
              border: today && !selected
                  ? Border.all(color: TogetherColors.sage)
                  : null,
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  bottom: 8,
                  child: Center(
                    child: Text(
                      '${day.day}',
                      maxLines: 1,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: selected ? FontWeight.w600 : null,
                        color: selected
                            ? TogetherColors.ink
                            : outside
                            ? muted
                            : null,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 1,
                  right: 1,
                  bottom: 1,
                  height: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final category in categories)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Container(
                            key: ValueKey(
                              'calendar-marker-${day.year}-${day.month}-${day.day}-${category.name}',
                            ),
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: category.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _JalaliMonthGrid extends StatelessWidget {
  const _JalaliMonthGrid({
    required this.displayed,
    required this.selected,
    required this.today,
    required this.events,
    required this.rowHeight,
    required this.onPick,
  });

  final DateTime displayed;
  final DateTime selected;
  final DateTime today;
  final List<CalendarYearEvent> events;
  final double rowHeight;
  final ValueChanged<DateTime> onPick;

  static final _minimumDate = DateTime(2020);
  static final _maximumDate = DateTime(2035, 12, 31);

  @override
  Widget build(BuildContext context) {
    final period = JalaliDate.fromGregorian(displayed);
    final first = JalaliDate(period.year, period.month, 1).toGregorian();
    final length = JalaliCalendar.monthLength(period.year, period.month);
    final dayOffset = calendarWeekdayOffset(first);
    final gridStart = DateTime(first.year, first.month, first.day - dayOffset);
    final cellCount = ((dayOffset + length + 6) ~/ 7) * 7;
    final narrowWeekdays =
        MediaQuery.textScalerOf(context).scale(14) / 14 > 1.4 ||
        MediaQuery.sizeOf(context).width < 400;
    final weekdayLabels = [
      for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
        (narrowWeekdays ? DateFormat.EEEEE : DateFormat.E)(
          Localizations.localeOf(context).toString(),
        ).format(DateTime(2026, 1, 5 + weekday - DateTime.monday)),
    ];

    return Column(
      children: [
        SizedBox(
          height: math.max(
            22,
            MediaQuery.textScalerOf(context).scale(12) * 2.4,
          ),
          child: Row(
            children: [
              for (final label in weekdayLabels)
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          key: const ValueKey('calendar-jalali-month-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: rowHeight,
          ),
          itemCount: cellCount,
          itemBuilder: (context, index) {
            final canonical = DateTime(
              gridStart.year,
              gridStart.month,
              gridStart.day + index,
            );
            final jalali = JalaliDate.fromGregorian(canonical);
            final inPeriod =
                jalali.year == period.year && jalali.month == period.month;
            final inRange =
                !canonical.isBefore(_minimumDate) &&
                !canonical.isAfter(_maximumDate);
            final isSelected = DateUtils.isSameDay(canonical, selected);
            final isToday = DateUtils.isSameDay(canonical, today);
            final categories = CalendarCategory.values.where(
              (category) =>
                  inRange &&
                  events.any(
                    (event) =>
                        DateUtils.isSameDay(event.date, canonical) &&
                        event.category == category,
                  ),
            );
            final muted = Theme.of(context)
                .extension<TogetherPalette>()!
                .secondaryText;
            return Semantics(
              button: inRange,
              selected: isSelected,
              label:
                  '${JalaliCalendar.monthNames[jalali.month - 1]} ${jalali.day}, ${jalali.year}',
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(11),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey(
                    'calendar-jalali-day-${jalali.year}-${jalali.month}-${jalali.day}',
                  ),
                  onTap: inRange
                      ? () => onPick(
                          DateTime(
                            canonical.year,
                            canonical.month,
                            canonical.day,
                          ),
                        )
                      : null,
                  borderRadius: BorderRadius.circular(11),
                  overlayColor: TogetherInteractionFeedback.overlay(context),
                  child: SizedBox.expand(
                    key: ValueKey(
                      'calendar-jalali-cell-${jalali.year}-${jalali.month}-${jalali.day}',
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isSelected)
                          Positioned.fill(
                            top: 2,
                            bottom: 2,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: TogetherColors.sage,
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        if (isToday && !isSelected)
                          Positioned.fill(
                            top: 2,
                            bottom: 2,
                            child: Container(
                              key: ValueKey(
                                'calendar-jalali-today-${jalali.year}-${jalali.month}-${jalali.day}',
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: TogetherColors.sage),
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          bottom: 8,
                          child: Center(
                            child: Text(
                              '${jalali.day}',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: !inPeriod || !inRange
                                    ? muted
                                    : isSelected
                                    ? TogetherColors.ink
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 1,
                          right: 1,
                          bottom: 1,
                          height: 6,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final category in categories)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  child: Container(
                                    key: ValueKey(
                                      'calendar-marker-${canonical.year}-${canonical.month}-${canonical.day}-${category.name}',
                                    ),
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: category.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
