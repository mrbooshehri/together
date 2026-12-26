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

String formatWeekdayDateInCalendar(
  DateTime date, {
  required CalendarDateSystem system,
  String? locale,
}) =>
    '${DateFormat.EEEE(locale).format(date)}, ${formatDateInCalendar(date, system: system, locale: locale, style: CalendarDateFormatStyle.long)}';
