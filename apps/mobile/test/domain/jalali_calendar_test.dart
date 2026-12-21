import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/jalali_calendar.dart';

void main() {
  group('JalaliCalendar', () {
    test('converts the supported Gregorian range and Nowruz boundaries', () {
      expect(
        JalaliDate.fromGregorian(DateTime(2020, 1, 1)),
        JalaliDate(1398, 10, 11),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2020, 3, 19)),
        JalaliDate(1398, 12, 29),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2020, 3, 20)),
        JalaliDate(1399, 1, 1),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2024, 3, 19)),
        JalaliDate(1402, 12, 29),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2024, 3, 20)),
        JalaliDate(1403, 1, 1),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2025, 3, 20)),
        JalaliDate(1403, 12, 30),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2025, 3, 21)),
        JalaliDate(1404, 1, 1),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2026, 3, 20)),
        JalaliDate(1404, 12, 29),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2026, 3, 21)),
        JalaliDate(1405, 1, 1),
      );
      expect(
        JalaliDate.fromGregorian(DateTime(2035, 12, 31)),
        JalaliDate(1414, 10, 10),
      );
    });

    test('validates common and leap Esfand days', () {
      expect(JalaliCalendar.isLeapYear(1399), isTrue);
      expect(JalaliCalendar.isLeapYear(1403), isTrue);
      expect(JalaliCalendar.isLeapYear(1404), isFalse);
      expect(JalaliCalendar.isLeapYear(1405), isFalse);
      expect(JalaliCalendar.monthLength(1403, 12), 30);
      expect(JalaliCalendar.monthLength(1404, 12), 29);
      expect(JalaliDate(1403, 12, 30).toGregorian(), DateTime(2025, 3, 20));
      expect(() => JalaliDate(1404, 12, 30), throwsArgumentError);
    });

    test(
      'round trips every supported Gregorian date without changing identity',
      () {
        for (
          var date = DateTime(2020);
          !date.isAfter(DateTime(2035, 12, 31));
        ) {
          final converted = JalaliDate.fromGregorian(date).toGregorian();
          expect(
            converted,
            DateTime(date.year, date.month, date.day),
            reason: 'failed at $date',
          );
          date = date.add(const Duration(days: 1));
        }
      },
    );

    test('matches every existing Solar Hijri 1405 holiday date pair', () {
      final asset = jsonDecode(
        File('assets/data/calendars/iran_holidays_1405.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      final holidays = asset['holidays'] as List<dynamic>;

      for (final holiday in holidays.cast<Map<String, dynamic>>()) {
        final canonical = DateTime.parse(holiday['gregorianDate'] as String);
        final solar = holiday['solarHijri'] as Map<String, dynamic>;
        expect(
          JalaliDate.fromGregorian(canonical),
          JalaliDate(
            solar['year'] as int,
            solar['month'] as int,
            solar['day'] as int,
          ),
          reason: 'holiday ${holiday['gregorianDate']}',
        );
      }
    });
  });
}
