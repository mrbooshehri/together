import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/calendar_week.dart';
import 'package:together/domain/jalali_calendar.dart';

void main() {
  test('Monday-first weeks cross Gregorian month and year boundaries', () {
    final friday = DateTime(2026, 12, 25);
    expect(friday.weekday, DateTime.friday);
    expect(calendarWeekStart(friday), DateTime(2026, 12, 21));
    expect(calendarWeekdayOffset(DateTime(2026, 12, 22)), 1);
  });

  test('Jalali display dates keep their underlying local weekday column', () {
    final deyFourth = DateTime(2026, 12, 25);
    final weekStart = calendarWeekStart(deyFourth);
    final jalaliDay = JalaliDate.fromGregorian(deyFourth);
    final jalaliWeekStart = JalaliDate.fromGregorian(weekStart);

    expect((jalaliDay.year, jalaliDay.month, jalaliDay.day), (1405, 10, 4));
    expect(deyFourth.weekday, DateTime.friday);
    expect(calendarWeekdayOffset(weekStart), 0);
    expect(
      (jalaliWeekStart.year, jalaliWeekStart.month, jalaliWeekStart.day),
      (1405, 9, 30),
    );
  });
}
