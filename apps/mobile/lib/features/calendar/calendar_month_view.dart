import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';
import 'calendar_category.dart';

class CalendarMonthView extends StatefulWidget {
  const CalendarMonthView({
    super.key,
    required this.displayed,
    required this.selected,
    required this.events,
    required this.today,
    required this.dateSystem,
    required this.onPick,
    required this.onMove,
    required this.onToday,
  });

  final DateTime displayed;
  final DateTime selected;
  final List<CalendarYearEvent> events;
  final DateTime today;
  final CalendarDateSystem dateSystem;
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
          dateSystem: widget.dateSystem,
          showToday:
              !DateUtils.isSameDay(selected, widget.today) ||
              widget.dateSystem.yearOf(displayed) !=
                  widget.dateSystem.yearOf(widget.today) ||
              widget.dateSystem.monthOf(displayed) !=
                  widget.dateSystem.monthOf(widget.today),
          onToday: widget.onToday,
          onMove: onMove,
        ),
        const SizedBox(height: 8),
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
              rowHeight: math.max(
                44,
                MediaQuery.textScalerOf(context).scale(18) + 14,
              ),
              daysOfWeekHeight: 22,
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
          )
        else
          _JalaliMonthGrid(
            displayed: displayed,
            selected: selected,
            today: widget.today,
            events: widget.events,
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
    required this.dateSystem,
    required this.showToday,
    required this.onToday,
    required this.onMove,
  });
  final DateTime displayed;
  final CalendarDateSystem dateSystem;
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
            dateSystem == CalendarDateSystem.gregorian
                ? DateFormat('MMMM yyyy').format(displayed)
                : '${JalaliCalendar.monthNames[JalaliDate.fromGregorian(displayed).month - 1]} ${JalaliDate.fromGregorian(displayed).year}',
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

class _JalaliMonthGrid extends StatelessWidget {
  const _JalaliMonthGrid({
    required this.displayed,
    required this.selected,
    required this.today,
    required this.events,
    required this.onPick,
  });

  final DateTime displayed;
  final DateTime selected;
  final DateTime today;
  final List<CalendarYearEvent> events;
  final ValueChanged<DateTime> onPick;

  static final _minimumDate = DateTime(2020);
  static final _maximumDate = DateTime(2035, 12, 31);

  @override
  Widget build(BuildContext context) {
    final period = JalaliDate.fromGregorian(displayed);
    final first = JalaliDate(period.year, period.month, 1).toGregorian();
    final length = JalaliCalendar.monthLength(period.year, period.month);
    final dayOffset = first.weekday - DateTime.monday;
    final gridStart = DateTime(first.year, first.month, first.day - dayOffset);
    final cellCount = ((dayOffset + length + 6) ~/ 7) * 7;
    final weekdayLabels = [
      for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
        DateFormat.E().format(DateTime(2026, 1, 5 + weekday - DateTime.monday)),
    ];

    return Column(
      children: [
        Row(
          children: [
            for (final label in weekdayLabels)
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          key: const ValueKey('calendar-jalali-month-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: math.max(
              44,
              MediaQuery.textScalerOf(context).scale(18) + 14,
            ),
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? TogetherColors.sage : null,
                        borderRadius: BorderRadius.circular(11),
                        border: isToday && !isSelected
                            ? Border.all(color: TogetherColors.sage)
                            : null,
                      ),
                      child: Text(
                        '${jalali.day}',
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
                    SizedBox(
                      height: 5,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final category in categories)
                            Container(
                              key: ValueKey(
                                'calendar-marker-${canonical.year}-${canonical.month}-${canonical.day}-${category.name}',
                              ),
                              width: 4,
                              height: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: category.color,
                                shape: BoxShape.circle,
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
        ),
      ],
    );
  }
}
