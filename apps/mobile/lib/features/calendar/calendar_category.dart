import 'package:flutter/material.dart';

enum CalendarCategory {
  occasion('Occasion', Color(0xFFC6A36B)),
  plan('Plan', Color(0xFF83AACB)),
  care('Care', Color(0xFF83AD8B)),
  reminder('Reminder', Color(0xFFC6A3A6)),
  calendar('Calendar', Color(0xFFA5A9A3));

  const CalendarCategory(this.label, this.color);
  final String label;
  final Color color;

  static CalendarCategory fromLabel(String label) =>
      values.firstWhere((category) => category.label == label);
}

typedef CalendarYearEvent = ({DateTime date, CalendarCategory category});
