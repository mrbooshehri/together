import 'package:flutter/widgets.dart';

import '../domain/jalali_calendar.dart';
import '../domain/calendar_date_format.dart';

/// Makes the one application-wide display calendar available to feature
/// projections without transferring domain ownership to the shell.
final class CalendarDateSystemScope extends InheritedWidget {
  const CalendarDateSystemScope({
    super.key,
    required this.system,
    required super.child,
  });

  final CalendarDateSystem system;

  static CalendarDateSystem of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CalendarDateSystemScope>()
          ?.system ??
      CalendarDateSystem.gregorian;

  @override
  bool updateShouldNotify(CalendarDateSystemScope oldWidget) =>
      system != oldWidget.system;
}

extension CalendarDateFormattingContext on BuildContext {
  CalendarDateSystem get calendarDateSystem => CalendarDateSystemScope.of(this);

  String formatCalendarDate(
    DateTime date, {
    CalendarDateFormatStyle style = CalendarDateFormatStyle.medium,
    String? locale,
  }) => formatDateInCalendar(
    date,
    system: calendarDateSystem,
    style: style,
    locale: locale,
  );

  String formatCalendarWeekdayDate(DateTime date, {String? locale}) =>
      formatWeekdayDateInCalendar(
        date,
        system: calendarDateSystem,
        locale: locale,
      );
}
