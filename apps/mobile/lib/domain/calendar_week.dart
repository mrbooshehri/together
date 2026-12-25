/// Returns the local civil-date Monday that starts [date]'s Calendar week.
///
/// Calendar, Agenda and Cycle use this shared convention so weekday columns do
/// not drift when the displayed date system is Gregorian or Jalali.
DateTime calendarWeekStart(DateTime date) {
  final civil = DateTime(date.year, date.month, date.day);
  return DateTime(
    civil.year,
    civil.month,
    civil.day - (civil.weekday - DateTime.monday),
  );
}

/// Number of leading cells before [first] in a Monday-first calendar grid.
int calendarWeekdayOffset(DateTime first) =>
    (DateTime(first.year, first.month, first.day).weekday -
        DateTime.monday +
        7) %
    7;
