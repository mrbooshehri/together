import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';
import 'calendar_category.dart';

class CalendarYearView extends StatelessWidget {
  const CalendarYearView({
    super.key,
    required this.year,
    this.dateSystem = CalendarDateSystem.gregorian,
    required this.current,
    required this.events,
    required this.onPick,
    this.bodyHeight,
  });

  final int year;
  final CalendarDateSystem dateSystem;
  final DateTime current;
  final List<CalendarYearEvent> events;
  final ValueChanged<DateTime> onPick;
  final double? bodyHeight;

  static const _columnGap = TogetherSpacing.x8;
  static const _tilePadding = TogetherSpacing.x4;

  static double tileHeightFor(
    BuildContext context, {
    required double width,
    required int year,
    required CalendarDateSystem dateSystem,
    List<CalendarYearEvent> events = const [],
  }) {
    final cellWidth = (width - _columnGap * 2) / 3;
    final labelWidth = math.max(0.0, cellWidth - _tilePadding * 2);
    final style = Theme.of(context).textTheme.labelLarge;
    var requiredTileHeight = 60.0;
    for (var month = 1; month <= 12; month++) {
      final date = dateSystem.firstDayOfMonth(year, month);
      final name = _monthName(
        date,
        dateSystem,
        Localizations.localeOf(context).toString(),
      );
      final painter = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: labelWidth);
      // Month labels stay centered without a phantom marker band. Raise the
      // shared body only when this actual month content needs more room.
      final hasIndicators = events.any(
        (event) =>
            dateSystem.yearOf(event.date) == year &&
            dateSystem.monthOf(event.date) == month,
      );
      final indicatorHeight = hasIndicators ? TogetherSpacing.x8 + 7 : 0.0;
      requiredTileHeight = math.max(
        requiredTileHeight,
        painter.height + indicatorHeight + _tilePadding * 2,
      );
      painter.dispose();
    }
    return requiredTileHeight;
  }

  static double reservedBodyHeight(
    BuildContext context, {
    required double width,
    required int year,
    required CalendarDateSystem dateSystem,
    List<CalendarYearEvent> events = const [],
  }) =>
      tileHeightFor(
            context,
            width: width,
            year: year,
            dateSystem: dateSystem,
            events: events,
          ) *
          4 +
      TogetherSpacing.x8 * 3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final tileHeight = tileHeightFor(
        context,
        width: constraints.maxWidth,
        year: year,
        dateSystem: dateSystem,
        events: events,
      );
      final resolvedBodyHeight =
          bodyHeight ??
          reservedBodyHeight(
            context,
            width: constraints.maxWidth,
            year: year,
            dateSystem: dateSystem,
            events: events,
          );
      final rowHeight = (resolvedBodyHeight - TogetherSpacing.x8 * 3) / 4;
      return Column(
        key: const ValueKey('calendar-year-grid'),
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var row = 0; row < 4; row++)
            SizedBox(
              height: rowHeight + (row == 3 ? 0 : TogetherSpacing.x8),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: row == 3 ? 0 : TogetherSpacing.x8,
                ),
                child: Row(
                  children: [
                    for (var column = 0; column < 3; column++) ...[
                      if (column > 0) const SizedBox(width: _columnGap),
                      Expanded(
                        child: CalendarYearMonthTile(
                          year: year,
                          month: row * 3 + column + 1,
                          dateSystem: dateSystem,
                          current: current,
                          events: events,
                          minHeight: tileHeight,
                          onTap: onPick,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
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
    required this.minHeight,
    required this.onTap,
  });

  final int year;
  final int month;
  final CalendarDateSystem dateSystem;
  final DateTime current;
  final List<CalendarYearEvent> events;
  final double minHeight;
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
    final categories = CalendarCategory.values
        .where((category) => monthEvents.any((e) => e.category == category))
        .toList(growable: false);
    final monthName = _monthName(
      canonicalStart,
      dateSystem,
      Localizations.localeOf(context).toString(),
    );
    final palette = Theme.of(context).extension<TogetherPalette>()!;
    final muted = palette.secondaryText;
    final label = [
      '$monthName $year',
      if (active) 'Current month',
      if (!available) 'Unavailable',
      if (categories.isNotEmpty)
        'Events: ${categories.map((category) => category.label).join(', ')}',
    ].join('. ');

    return Semantics(
      key: ValueKey('calendar-year-month-$year-$month'),
      button: available,
      selected: active,
      label: label,
      child: Material(
        color: active
            ? TogetherColors.sage
            : Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: available ? () => onTap(selectableDate) : null,
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          overlayColor: TogetherInteractionFeedback.overlay(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.all(CalendarYearView._tilePadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    monthName,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: !available
                          ? muted
                          : active
                          ? TogetherColors.ink
                          : null,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: TogetherSpacing.x8),
                    SizedBox(
                      height: 7,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final category in categories) ...[
                            if (categories.indexOf(category) > 0)
                              const SizedBox(width: 4),
                            Container(
                              key: ValueKey(
                                'calendar-year-marker-$year-$month-${category.name}',
                              ),
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: category.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _monthName(DateTime date, CalendarDateSystem system, String locale) =>
    system == CalendarDateSystem.gregorian
    ? DateFormat.MMMM(locale).format(date)
    : JalaliCalendar.monthNames[JalaliDate.fromGregorian(date).month - 1];
