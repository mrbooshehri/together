import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import 'care_fixtures.dart';

const _recorded = Color(0xffbcd3e9);
const _estimated = Color(0xffe5ebd9);
const _estimatedBorder = Color(0xff83ad8b);
const _todayPill = Color(0xffc5decb);
const _preparation = Color(0xffebe6d2);
const _rangeRadius = 10.0;
const _legendMarkerRadius = 4.0;

bool _sameCivilDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

enum CycleDayStatus { ordinary, recorded, estimated, preparation }

class CycleDayRange {
  const CycleDayRange({
    required this.status,
    required this.start,
    required this.end,
    this.ongoing = false,
    this.continuation = false,
    this.durationKnown = true,
  });

  final CycleDayStatus status;
  final DateTime start;
  final DateTime end;
  final bool ongoing;
  final bool continuation;
  final bool durationKnown;
}

class CycleRangeEdges {
  const CycleRangeEdges({
    required this.status,
    required this.continuesLeft,
    required this.continuesRight,
  });

  final CycleDayStatus status;
  final bool continuesLeft;
  final bool continuesRight;
}

CycleDayRange? cycleDayRange(
  CycleSession session,
  DateTime day,
  DateTime today,
) {
  final normalizedToday = DateTime(today.year, today.month, today.day);
  final normalizedDay = DateTime(day.year, day.month, day.day);
  final records = session.calculations.records;

  for (final record in records) {
    final visibleEnd =
        record.end == null || record.end!.isAfter(normalizedToday)
        ? normalizedToday
        : DateTime(record.end!.year, record.end!.month, record.end!.day);
    final start = DateTime(
      record.start.year,
      record.start.month,
      record.start.day,
    );
    if (!normalizedDay.isBefore(start) && !normalizedDay.isAfter(visibleEnd)) {
      return CycleDayRange(
        status: CycleDayStatus.recorded,
        start: start,
        end: visibleEnd,
        ongoing: record.end == null,
      );
    }
  }

  if (!session.enabled || !session.consent || !session.estimatesEnabled) {
    return null;
  }

  final ongoing = records.where((record) => record.end == null).firstOrNull;
  final duration = session.calculations.averagePeriodDuration?.round();
  if (ongoing != null) {
    if (duration == null || duration <= 0) return null;
    final start = DateTime(
      ongoing.start.year,
      ongoing.start.month,
      ongoing.start.day,
    );
    final projectedEnd = DateTime(
      start.year,
      start.month,
      start.day + duration - 1,
    );
    final continuationStart = DateTime(
      normalizedToday.year,
      normalizedToday.month,
      normalizedToday.day + 1,
    );
    final dayRangeStart = continuationStart.isAfter(start)
        ? continuationStart
        : start;
    if (!normalizedDay.isBefore(dayRangeStart) &&
        !normalizedDay.isAfter(projectedEnd)) {
      return CycleDayRange(
        status: CycleDayStatus.estimated,
        start: dayRangeStart,
        end: projectedEnd,
        continuation: true,
      );
    }
    return null;
  }

  final calculations = session.calculations;
  final estimate = calculations.estimatedNextStart;
  if (estimate == null ||
      calculations.estimateNeedsConfirmation(normalizedToday)) {
    return null;
  }

  final estimatedStart = DateTime(estimate.year, estimate.month, estimate.day);
  final estimatedEnd = duration == null || duration <= 0
      ? estimatedStart
      : DateTime(
          estimatedStart.year,
          estimatedStart.month,
          estimatedStart.day + duration - 1,
        );
  if (!normalizedDay.isBefore(estimatedStart) &&
      !normalizedDay.isAfter(estimatedEnd)) {
    return CycleDayRange(
      status: CycleDayStatus.estimated,
      start: estimatedStart,
      end: estimatedEnd,
      durationKnown: duration != null && duration > 0,
    );
  }

  final preparationStart = DateTime(
    estimatedStart.year,
    estimatedStart.month,
    estimatedStart.day - session.preparationDays,
  );
  final preparationEnd = DateTime(
    estimatedStart.year,
    estimatedStart.month,
    estimatedStart.day - 1,
  );
  if (!normalizedDay.isBefore(preparationStart) &&
      !normalizedDay.isAfter(preparationEnd)) {
    return CycleDayRange(
      status: CycleDayStatus.preparation,
      start: preparationStart,
      end: preparationEnd,
    );
  }
  return null;
}

CycleDayStatus cycleDayStatus(
  CycleSession session,
  DateTime day,
  DateTime today,
) => cycleDayRange(session, day, today)?.status ?? CycleDayStatus.ordinary;

CycleRangeEdges? cycleRangeEdges(
  CycleSession session,
  DateTime day,
  DateTime today,
) {
  final range = cycleDayRange(session, day, today);
  if (range == null) return null;
  final previous = day.weekday == DateTime.monday
      ? null
      : DateTime(day.year, day.month, day.day - 1);
  final next = day.weekday == DateTime.sunday
      ? null
      : DateTime(day.year, day.month, day.day + 1);
  return CycleRangeEdges(
    status: range.status,
    continuesLeft:
        previous != null &&
        cycleDayStatus(session, previous, today) == range.status,
    continuesRight:
        next != null && cycleDayStatus(session, next, today) == range.status,
  );
}

String _statusLabel(CycleDayStatus status) => switch (status) {
  CycleDayStatus.recorded => 'Recorded period',
  CycleDayStatus.estimated => 'Estimated period',
  CycleDayStatus.preparation => 'Preparation window',
  CycleDayStatus.ordinary => 'No cycle information',
};
Color? _statusColor(CycleDayStatus status) => switch (status) {
  CycleDayStatus.recorded => _recorded,
  CycleDayStatus.estimated => _estimated,
  CycleDayStatus.preparation => _preparation,
  CycleDayStatus.ordinary => null,
};

class _DashedRangePainter extends CustomPainter {
  const _DashedRangePainter({
    required this.continuesLeft,
    required this.continuesRight,
    this.radius = _rangeRadius,
  });

  final bool continuesLeft;
  final bool continuesRight;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _estimatedBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rounded = Radius.circular(math.min(radius, size.height / 2));
    final square = Radius.zero;
    final bounds = Offset.zero & size;
    final roundedRect = RRect.fromRectAndCorners(
      bounds,
      topLeft: continuesLeft ? square : rounded,
      bottomLeft: continuesLeft ? square : rounded,
      topRight: continuesRight ? square : rounded,
      bottomRight: continuesRight ? square : rounded,
    );
    _drawDashed(canvas, Path()..addRRect(roundedRect), paint);
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 4.0;
      const gap = 3.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRangePainter oldDelegate) =>
      oldDelegate.continuesLeft != continuesLeft ||
      oldDelegate.continuesRight != continuesRight ||
      oldDelegate.radius != radius;
}

String cycleDayDescription(
  CycleSession session,
  DateTime day,
  DateTime today,
  String locale, {
  CalendarDateSystem system = CalendarDateSystem.gregorian,
}) {
  final range = cycleDayRange(session, day, today);
  if (range == null) return _statusLabel(CycleDayStatus.ordinary);
  String monthDay(DateTime date) =>
      formatDateInCalendar(date, system: system, locale: locale);
  String full(DateTime date) =>
      formatDateInCalendar(date, system: system, locale: locale);
  final sameMonth =
      system.yearOf(range.start) == system.yearOf(range.end) &&
      system.monthOf(range.start) == system.monthOf(range.end);
  final span = range.start == range.end
      ? full(range.start)
      : sameMonth
      ? '${formatDateInCalendar(range.start, system: system, locale: locale, style: CalendarDateFormatStyle.monthYear).split(' ').first} ${system.dayOf(range.start)}–${system.dayOf(range.end)}'
      : '${full(range.start)} – ${full(range.end)}';

  return switch (range.status) {
    CycleDayStatus.recorded when range.ongoing =>
      'Ongoing period · Started ${monthDay(range.start)}',
    CycleDayStatus.recorded => 'Recorded period · $span',
    CycleDayStatus.estimated when range.continuation =>
      'Estimated continuation · $span',
    CycleDayStatus.estimated when !range.durationKnown =>
      'Estimated start · ${full(range.start)}',
    CycleDayStatus.estimated => 'Estimated period · $span',
    CycleDayStatus.preparation => 'Preparation window · $span',
    CycleDayStatus.ordinary => _statusLabel(CycleDayStatus.ordinary),
  };
}

class CycleCalendar extends StatefulWidget {
  const CycleCalendar({super.key, required this.session, this.clock});
  final CycleSession session;
  final DateTime Function()? clock;
  @override
  State<CycleCalendar> createState() => _CycleCalendarState();
}

class _CycleCalendarState extends State<CycleCalendar> {
  late DateTime selected = (widget.clock ?? DateTime.now)();
  late DateTime focused = selected;
  void move(int delta, CalendarDateSystem system) {
    final year = system.yearOf(focused);
    final month = system.monthOf(focused) + delta;
    final targetYear = month < 1
        ? year - 1
        : month > 12
        ? year + 1
        : year;
    final targetMonth = month < 1
        ? 12
        : month > 12
        ? 1
        : month;
    setState(() {
      focused = system.firstDayOfMonth(targetYear, targetMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = (widget.clock ?? DateTime.now)();
    final locale = Localizations.localeOf(context).toString();
    final dateSystem = context.calendarDateSystem;
    final description = cycleDayDescription(
      widget.session,
      selected,
      today,
      locale,
      system: dateSystem,
    );
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final selectionSize = math.max(32.0, textScale + 10);
    Widget cell(DateTime day, {bool outside = false}) {
      final range = cycleRangeEdges(widget.session, day, today);
      final color = range == null ? null : _statusColor(range.status);
      final isSelected = _sameCivilDay(day, selected);
      final corners = BorderRadius.only(
        topLeft: range == null || !range.continuesLeft
            ? const Radius.circular(_rangeRadius)
            : Radius.zero,
        bottomLeft: range == null || !range.continuesLeft
            ? const Radius.circular(_rangeRadius)
            : Radius.zero,
        topRight: range == null || !range.continuesRight
            ? const Radius.circular(_rangeRadius)
            : Radius.zero,
        bottomRight: range == null || !range.continuesRight
            ? const Radius.circular(_rangeRadius)
            : Radius.zero,
      );
      final dayNumber = dateSystem.dayOf(day);
      return SizedBox.expand(
        key: ValueKey('cycle-day-${day.year}-${day.month}-${day.day}'),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (range != null)
              Positioned.fill(
                top: 5,
                bottom: 5,
                child: DecoratedBox(
                  key: ValueKey(
                    'cycle-range-background-${day.year}-${day.month}-${day.day}',
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: corners,
                  ),
                ),
              ),
            if (range?.status == CycleDayStatus.estimated)
              Positioned.fill(
                top: 5,
                bottom: 5,
                child: CustomPaint(
                  key: ValueKey(
                    'cycle-range-outline-${day.year}-${day.month}-${day.day}',
                  ),
                  painter: _DashedRangePainter(
                    continuesLeft: range!.continuesLeft,
                    continuesRight: range.continuesRight,
                  ),
                ),
              ),
            Center(
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  color: color != null
                      ? TogetherColors.ink
                      : outside
                      ? theme.disabledColor
                      : null,
                ),
              ),
            ),
            if (isSelected)
              Center(
                child: Container(
                  key: ValueKey(
                    'cycle-selected-outline-${day.year}-${day.month}-${day.day}',
                  ),
                  width: selectionSize,
                  height: selectionSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.colorScheme.onSurface,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    Widget monthGrid() {
      final year = dateSystem.yearOf(focused);
      final month = dateSystem.monthOf(focused);
      final first = dateSystem.firstDayOfMonth(year, month);
      final count = dateSystem.daysInMonth(year, month);
      const firstWeekday = DateTime.monday;
      final leading = (first.weekday - firstWeekday + 7) % 7;
      final rows = (leading + count + 6) ~/ 7;
      final scale = MediaQuery.textScalerOf(context);
      final rowHeight = math.max(44.0, scale.scale(18) + 14);
      final weekdayHeight = math.max(22.0, scale.scale(12) + 4);
      return Column(
        children: [
          Row(
            children: [
              for (var index = 0; index < 7; index++)
                Expanded(
                  child: SizedBox(
                    height: weekdayHeight,
                    child: Center(
                      child: Text(
                        DateFormat.E(locale)
                            .format(first.add(Duration(days: index)))
                            .toUpperCase(),
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: SizedBox(
                      height: rowHeight,
                      child: Builder(
                        builder: (context) {
                          final index = row * 7 + column - leading;
                          final date = first.add(Duration(days: index));
                          final outside = index < 0 || index >= count;
                          return Semantics(
                            button: true,
                            selected: _sameCivilDay(date, selected),
                            label: context.formatCalendarWeekdayDate(
                              date,
                              locale: locale,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => setState(() {
                                  selected = date;
                                  focused = date;
                                }),
                                child: cell(date, outside: outside),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 400 ||
                  MediaQuery.textScalerOf(context).scale(12) > 15;
              final title = context.formatCalendarDate(
                focused,
                style: compact
                    ? CalendarDateFormatStyle.compactMonthYear
                    : CalendarDateFormatStyle.monthYear,
                locale: locale,
              );
              final controls = Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => setState(() {
                        focused = today;
                        selected = today;
                      }),
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Container(
                            key: const ValueKey('cycle-today-pill'),
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 11),
                            decoration: BoxDecoration(
                              color: _todayPill,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: TogetherColors.ink,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Today',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: TogetherColors.ink,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  TogetherPeriodNavigator(
                    variant: TogetherPeriodSurface.month,
                    previousLabel: 'Previous month',
                    nextLabel: 'Next month',
                    onPrevious: () => move(-1, dateSystem),
                    onNext: () => move(1, dateSystem),
                  ),
                ],
              );

              if (constraints.maxWidth < 250 ||
                  (textScale > 1.25 && constraints.maxWidth < 360) ||
                  textScale > 1.5) {
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    controls,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                  const SizedBox(width: 8),
                  controls,
                ],
              );
            },
          ),
          monthGrid(),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final item in [
                CycleDayStatus.recorded,
                CycleDayStatus.estimated,
                CycleDayStatus.preparation,
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      key: ValueKey(
                        'cycle-legend-marker-${switch (item) {
                          CycleDayStatus.recorded => 'recorded',
                          CycleDayStatus.estimated => 'estimated',
                          CycleDayStatus.preparation => 'preparation',
                          CycleDayStatus.ordinary => 'ordinary',
                        }}',
                      ),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: _statusColor(item),
                        borderRadius: BorderRadius.circular(
                          _legendMarkerRadius,
                        ),
                      ),
                      child: item == CycleDayStatus.estimated
                          ? CustomPaint(
                              painter: const _DashedRangePainter(
                                continuesLeft: false,
                                continuesRight: false,
                                radius: _legendMarkerRadius,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        _statusLabel(item),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const Divider(height: 32),
          Text(
            context.formatCalendarDate(
              selected,
              style: CalendarDateFormatStyle.long,
              locale: locale,
            ),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(description),
        ],
      ),
    );
  }
}

class CycleInformation extends StatelessWidget {
  const CycleInformation({
    super.key,
    required this.session,
    required this.onHistory,
  });
  final CycleSession session;
  final VoidCallback onHistory;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = session.calculations;
    final cycle = c.averageCycleLength;
    final period = c.averagePeriodDuration;
    String number(double? v) =>
        v == null ? '—' : v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);
    final used = c.records.where((r) => r.end != null).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cycle information.', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _cycleMetric('Average cycle', number(cycle), theme),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _cycleMetric(
                      'Average period',
                      number(period),
                      theme,
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  used == 0
                      ? 'Not enough recorded information yet.'
                      : 'Based on $used completed ${used == 1 ? 'record' : 'records'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('View cycle history'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: onHistory,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _cycleMetric(String label, String value, ThemeData theme) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.extension<TogetherPalette>()!.secondaryText,
      ),
    ),
    const SizedBox(height: 8),
    Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 5,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (value != '—') Text('days', style: theme.textTheme.bodySmall),
      ],
    ),
  ],
);

class CycleHistory extends StatelessWidget {
  const CycleHistory({
    super.key,
    required this.session,
    this.onEdit,
    this.onOpen,
  });
  final CycleSession session;
  final ValueChanged<CycleRecord>? onEdit;
  final ValueChanged<CycleRecord>? onOpen;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = session.calculations.records;
    final completed = records
        .where((r) => r.end != null)
        .toList()
        .reversed
        .toList();
    final ongoing = records.where((r) => r.end == null).toList();
    Widget card(CycleRecord record) {
      final index = records.indexOf(record);
      final cycle = index > 0
          ? calendarDaysBetween(records[index - 1].start, record.start)
          : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen == null ? null : () => onOpen!(record),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _recorded,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today_outlined,
                          color: TogetherColors.ink,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.formatCalendarDate(record.start),
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              record.end == null
                                  ? 'Ongoing'
                                  : 'Ended ${context.formatCalendarDate(record.end!)}',
                            ),
                          ],
                        ),
                      ),
                      if (onEdit != null)
                        IconButton(
                          tooltip: 'Edit period record',
                          onPressed: () => onEdit!(record),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                    ],
                  ),
                  const Divider(height: 28),
                  Wrap(
                    spacing: 20,
                    runSpacing: 6,
                    children: [
                      Text(
                        record.durationDays == null
                            ? 'Ongoing period'
                            : 'Period duration · ${record.durationDays} days',
                      ),
                      if (cycle != null) Text('Cycle length · $cycle days'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xffc3d9ef), Color(0xffe4edf2)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cycle history',
                style: TextStyle(color: TogetherColors.ink),
              ),
              const SizedBox(height: 10),
              Text(
                '${completed.length} completed ${completed.length == 1 ? 'period' : 'periods'}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: TogetherColors.ink,
                ),
              ),
            ],
          ),
        ),
        if (ongoing.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Ongoing period.', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ...ongoing.map(card),
        ],
        const SizedBox(height: 24),
        Text('Past periods.', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (completed.isEmpty)
          const TogetherEmptyState(
            title: 'No past periods yet.',
            description: 'Completed recorded periods will appear here.',
            icon: Icons.history,
          )
        else
          ...completed.map(card),
      ],
    );
  }
}
