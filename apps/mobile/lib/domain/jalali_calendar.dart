/*
 * Calendar conversion is based on the Borkowski method as implemented by
 * jalaali-js, Copyright (c) 2020 Behrang Norouzinia. The implementation is
 * distributed under the MIT License:
 *
 * Permission is hereby granted, free of charge, to any person obtaining a
 * copy of this software and associated documentation files (the "Software"),
 * to deal in the Software without restriction, including without limitation
 * the rights to use, copy, modify, merge, publish, distribute, sublicense,
 * and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions: The
 * above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
 * IN THE SOFTWARE.
 */

/// A date in the Jalali (Solar Hijri) calendar.
///
/// [toGregorian] returns the canonical Gregorian local date used by Together.
final class JalaliDate {
  JalaliDate(this.year, this.month, this.day) {
    if (!JalaliCalendar.isValidDate(year, month, day)) {
      throw ArgumentError.value(
        '$year-$month-$day',
        'JalaliDate',
        'Invalid Jalali calendar date',
      );
    }
  }

  final int year;
  final int month;
  final int day;

  factory JalaliDate.fromGregorian(DateTime date) {
    final canonical = DateTime(date.year, date.month, date.day);
    var year = canonical.year - 621;
    var firstDay = JalaliCalendar.firstDayOfYear(year);
    if (canonical.isBefore(firstDay)) {
      year--;
      firstDay = JalaliCalendar.firstDayOfYear(year);
    }

    final dayOfYear =
        DateTime.utc(canonical.year, canonical.month, canonical.day)
            .difference(
              DateTime.utc(firstDay.year, firstDay.month, firstDay.day),
            )
            .inDays;
    if (dayOfYear < 0 ||
        dayOfYear >= (JalaliCalendar.isLeapYear(year) ? 366 : 365)) {
      throw RangeError('Gregorian date is outside the supported Jalali range.');
    }

    if (dayOfYear < 186) {
      return JalaliDate(year, dayOfYear ~/ 31 + 1, dayOfYear % 31 + 1);
    }
    final remaining = dayOfYear - 186;
    return JalaliDate(year, remaining ~/ 30 + 7, remaining % 30 + 1);
  }

  DateTime toGregorian() {
    final firstDay = JalaliCalendar.firstDayOfYear(year);
    final dayOffset = month <= 6
        ? (month - 1) * 31 + day - 1
        : 186 + (month - 7) * 30 + day - 1;
    return DateTime(firstDay.year, firstDay.month, firstDay.day + dayOffset);
  }

  @override
  bool operator ==(Object other) =>
      other is JalaliDate &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

/// Pure Gregorian/Jalali conversion and Jalali calendar rules.
abstract final class JalaliCalendar {
  static const monthNames = <String>[
    'Farvardin',
    'Ordibehesht',
    'Khordad',
    'Tir',
    'Mordad',
    'Shahrivar',
    'Mehr',
    'Aban',
    'Azar',
    'Dey',
    'Bahman',
    'Esfand',
  ];
  static const monthAbbreviations = <String>[
    'Farv.',
    'Ord.',
    'Khord.',
    'Tir',
    'Mord.',
    'Shahr.',
    'Mehr',
    'Aban',
    'Azar',
    'Dey',
    'Bahman',
    'Esfand',
  ];
  static const shortMonthNames = <String>[
    'FAR',
    'ORD',
    'KHO',
    'TIR',
    'MOR',
    'SHA',
    'MEH',
    'ABA',
    'AZA',
    'DEY',
    'BAH',
    'ESF',
  ];

  // Borkowski cycle boundaries. Together's UI is intentionally bounded to
  // Gregorian 2020–2035, well inside the method's documented accurate range.
  static const _breaks = <int>[
    -61,
    9,
    38,
    199,
    426,
    686,
    756,
    818,
    1111,
    1181,
    1210,
    1635,
    2060,
    2097,
    2192,
    2262,
    2324,
    2394,
    2456,
    3178,
  ];

  static bool isLeapYear(int year) => _leapOffset(year) == 0;

  static int monthLength(int year, int month) {
    _validateYear(year);
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12.');
    }
    if (month <= 6) return 31;
    if (month <= 11) return 30;
    return isLeapYear(year) ? 30 : 29;
  }

  static bool isValidDate(int year, int month, int day) {
    if (year < _breaks.first ||
        year >= _breaks.last ||
        month < 1 ||
        month > 12) {
      return false;
    }
    return day >= 1 && day <= monthLength(year, month);
  }

  static DateTime firstDayOfYear(int year) {
    final marchDay = _jalaliYearStart(year);
    return DateTime(year + 621, 3, marchDay);
  }

  static int _leapOffset(int year) {
    _validateYear(year);
    var previousBreak = _breaks.first;
    var jump = 0;
    for (final nextBreak in _breaks.skip(1)) {
      jump = nextBreak - previousBreak;
      if (year < nextBreak) break;
      previousBreak = nextBreak;
    }

    var offset = year - previousBreak;
    if (jump - offset < 6) {
      offset = offset - jump + ((jump + 4) ~/ 33) * 33;
    }
    var leap = (((offset + 1) % 33) - 1) % 4;
    if (leap == -1) leap = 4;
    return leap;
  }

  static int _jalaliYearStart(int year) {
    _validateYear(year);
    final gregorianYear = year + 621;
    var leapJalali = -14;
    var previousBreak = _breaks.first;
    var jump = 0;

    for (final nextBreak in _breaks.skip(1)) {
      jump = nextBreak - previousBreak;
      if (year < nextBreak) break;
      leapJalali += (jump ~/ 33) * 8 + (jump % 33) ~/ 4;
      previousBreak = nextBreak;
    }

    final offset = year - previousBreak;
    leapJalali += (offset ~/ 33) * 8 + ((offset % 33) + 3) ~/ 4;
    if (jump % 33 == 4 && jump - offset == 4) leapJalali++;

    final leapGregorian =
        gregorianYear ~/ 4 - (((gregorianYear ~/ 100) + 1) * 3) ~/ 4 - 150;
    return 20 + leapJalali - leapGregorian;
  }

  static void _validateYear(int year) {
    if (year < _breaks.first || year >= _breaks.last) {
      throw RangeError.range(year, _breaks.first, _breaks.last - 1, 'year');
    }
  }
}

enum CalendarDateSystem { gregorian, jalali }

extension CalendarDateSystemValues on CalendarDateSystem {
  int yearOf(DateTime date) => switch (this) {
    CalendarDateSystem.gregorian => date.year,
    CalendarDateSystem.jalali => JalaliDate.fromGregorian(date).year,
  };

  int monthOf(DateTime date) => switch (this) {
    CalendarDateSystem.gregorian => date.month,
    CalendarDateSystem.jalali => JalaliDate.fromGregorian(date).month,
  };

  int dayOf(DateTime date) => switch (this) {
    CalendarDateSystem.gregorian => date.day,
    CalendarDateSystem.jalali => JalaliDate.fromGregorian(date).day,
  };

  int daysInMonth(int year, int month) => switch (this) {
    CalendarDateSystem.gregorian => DateTime(year, month + 1, 0).day,
    CalendarDateSystem.jalali => JalaliCalendar.monthLength(year, month),
  };

  DateTime firstDayOfMonth(int year, int month) => switch (this) {
    CalendarDateSystem.gregorian => DateTime(year, month),
    CalendarDateSystem.jalali => JalaliDate(year, month, 1).toGregorian(),
  };

  DateTime firstDayOfYear(int year) => switch (this) {
    CalendarDateSystem.gregorian => DateTime(year),
    CalendarDateSystem.jalali => JalaliCalendar.firstDayOfYear(year),
  };
}
