import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/scheduling/schedule_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'Schedule has one Occasions destination and retains date context',
    (tester) async {
      final selectedDate = DateTime(2026, 12, 25);
      DateTime? openedDate;
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SchedulePage(
            selectedDate: selectedDate,
            onBack: () {},
            onOccasions: (date) => openedDate = date,
            onReminders: () {},
            onAvailability: () {},
            onCalendarSources: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('schedule-occasions')), findsOneWidget);
      expect(find.text('Add an occasion'), findsNothing);
      expect(find.text('For Friday, December 25'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('schedule-occasions')));
      expect(openedDate, selectedDate);
      expect(find.text('Scheduled moments'), findsOneWidget);
      expect(find.text('Time management'), findsOneWidget);
      expect(find.byKey(const ValueKey('schedule-reminders')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('schedule-availability')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('schedule-calendar-sources')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
