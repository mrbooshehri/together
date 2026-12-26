import 'package:intl/intl.dart';

import 'jalali_calendar.dart';

enum CalendarDateFormatStyle {
  short,
  medium,
  long,
  compactMonthYear,
  monthYear,
  shortMonth,
}

/// Formats a civil date in the selected calendar while preserving locale
/// ordering for Gregorian dates and Together's supported Jalali month names.
String formatDateInCalendar(
  DateTime date, {
  required CalendarDateSystem system,
  String? locale,
  CalendarDateFormatStyle style = CalendarDateFormatStyle.medium,
}) {
  if (system == CalendarDateSystem.gregorian) {
    final formatter = switch (style) {
      CalendarDateFormatStyle.short => DateFormat.yMd(locale),
      CalendarDateFormatStyle.medium => DateFormat.yMMMd(locale),
      CalendarDateFormatStyle.long => DateFormat.yMMMMd(locale),
      CalendarDateFormatStyle.compactMonthYear => DateFormat.yMMM(locale),
      CalendarDateFormatStyle.monthYear => DateFormat.yMMMM(locale),
      CalendarDateFormatStyle.shortMonth => DateFormat.MMM(locale),
    };
    return formatter.format(date);
  }

  final value = JalaliDate.fromGregorian(date);
  final month = JalaliCalendar.monthNames[value.month - 1];
  return switch (style) {
    CalendarDateFormatStyle.short =>
      '${value.year}/${value.month.toString().padLeft(2, '0')}/${value.day.toString().padLeft(2, '0')}',
    CalendarDateFormatStyle.medium => '${value.day} $month ${value.year}',
    CalendarDateFormatStyle.long => '${value.day} $month ${value.year}',
    CalendarDateFormatStyle.compactMonthYear =>
      '${JalaliCalendar.monthAbbreviations[value.month - 1]} ${value.year}',
    CalendarDateFormatStyle.monthYear => '$month ${value.year}',
    CalendarDateFormatStyle.shortMonth =>
      JalaliCalendar.shortMonthNames[value.month - 1],
  };
}

String formatCalendarDateTime(
  DateTime instant, {
  required CalendarDateSystem system,
  String? locale,
}) =>
    '${formatDateInCalendar(instant, system: system, locale: locale)} · ${DateFormat.jm(locale).format(instant)}';

/// A compact two-line label for a calendar week. The visible label keeps a
/// long range from forcing the period navigator onto a separate row; callers
/// should expose both complete dates in semantics.
String formatCalendarWeekRange(
  DateTime start,
  DateTime end, {
  required CalendarDateSystem system,
  String? locale,
}) {
  if (system == CalendarDateSystem.jalali) {
    final first = JalaliDate.fromGregorian(start);
    final last = JalaliDate.fromGregorian(end);
    final firstMonth = JalaliCalendar.monthNames[first.month - 1];
    final lastMonth = JalaliCalendar.monthNames[last.month - 1];
    final range = first.year == last.year && first.month == last.month
        ? '${first.day}–${last.day} $firstMonth'
        : '${first.day} $firstMonth – ${last.day} $lastMonth';
    return first.year == last.year
        ? '$range\n${first.year}'
        : '$range\n${first.year}–${last.year}';
  }

  final monthPattern = DateFormat.MMMd(locale).pattern ?? 'MMM d';
  final month = DateFormat.MMM(locale).format(start);
  final firstDay = DateFormat.d(locale).format(start);
  final lastDay = DateFormat.d(locale).format(end);
  final first = DateFormat.MMMd(locale).format(start);
  final last = DateFormat.MMMd(locale).format(end);
  final year = DateFormat.y(locale);
  if (start.year == end.year && start.month == end.month) {
    final monthBeforeDay =
        monthPattern.indexOf('M') < monthPattern.indexOf('d');
    final range = monthBeforeDay
        ? '$month $firstDay–$lastDay'
        : '$firstDay–$lastDay $month';
    return '$range, ${year.format(start)}';
  }
  final range = '$first – $last';
  return start.year == end.year
      ? '$range\n${year.format(start)}'
      : '$range\n${year.format(start)}–${year.format(end)}';
}

String formatWeekdayDateInCalendar(
  DateTime date, {
  required CalendarDateSystem system,
  String? locale,
}) =>
    '${DateFormat.EEEE(locale).format(date)}, ${formatDateInCalendar(date, system: system, locale: locale, style: CalendarDateFormatStyle.long)}';
