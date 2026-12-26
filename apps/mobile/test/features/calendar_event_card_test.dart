import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/calendar_date_format.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/calendar/calendar_event_card.dart';

void main() {
  for (final (name, system, date, abbreviation) in [
    (
      'Gregorian long month',
      CalendarDateSystem.gregorian,
      DateTime(2026, 12, 26),
      'DEC',
    ),
    (
      'Jalali short month',
      CalendarDateSystem.jalali,
      DateTime(2026, 12, 26),
      'DEY',
    ),
  ]) {
    testWidgets('$name uses a one-line compact tile and full semantics', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: CalendarDateSystemScope(
            system: system,
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: CalendarEventCard(
                  title: 'Synthetic anniversary',
                  date: date,
                  time: 'All day',
                  category: 'Occasion',
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final month = tester.widget<Text>(find.text(abbreviation));
      expect(month.maxLines, 1);
      expect(month.softWrap, isFalse);
      expect(find.text(system.dayOf(date).toString()), findsOneWidget);
      final title = tester.widget<Text>(find.text('Synthetic anniversary'));
      expect(title.style?.fontFamily, TogetherTypography.primaryFontFamily);
      expect(title.style?.fontSize, 16);
      expect(title.style?.fontWeight, FontWeight.w600);
      expect(find.text('All day'), findsOneWidget);
      expect(
        tester
            .getSemantics(
              find.byKey(const ValueKey('calendar-event-card-semantics')),
            )
            .label,
        contains(formatDateInCalendar(date, system: system)),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
