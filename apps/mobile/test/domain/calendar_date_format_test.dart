import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/calendar_date_format.dart';
import 'package:together/domain/jalali_calendar.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en_GB'));

  test('week range labels are concise across Gregorian year boundaries', () {
    expect(
      formatCalendarWeekRange(
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 3),
        system: CalendarDateSystem.gregorian,
        locale: 'en_US',
      ),
      'Dec 28 – Jan 3\n2026–2027',
    );
    expect(
      formatCalendarWeekRange(
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 27),
        system: CalendarDateSystem.gregorian,
        locale: 'en_US',
      ),
      'Dec 21–27, 2026',
    );
  });

  test('Jalali week range uses active-calendar month and year names', () {
    expect(
      formatCalendarWeekRange(
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 27),
        system: CalendarDateSystem.jalali,
        locale: 'en_US',
      ),
      '30 Azar – 6 Dey\n1405',
    );
  });

  test('Gregorian date order follows the locale pattern', () {
    expect(
      formatCalendarWeekRange(
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 27),
        system: CalendarDateSystem.gregorian,
        locale: 'en_GB',
      ),
      '21–27 Dec, 2026',
    );
  });
}
