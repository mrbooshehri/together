import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/design_system/modal.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_event_details.dart';
import 'package:together/features/calendar/calendar_fixtures.dart';
import 'package:together/features/scheduling/reminders_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

import 'test_font_loader.dart';

void main() {
  setUpAll(loadTogetherTestFonts);

  testWidgets('Calendar detail sheet has timed and all-day feature fixtures', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final events = [
      (
        name: 'timed',
        system: CalendarDateSystem.gregorian,
        event: CalendarEvent(
          title: 'Synthetic dinner across dates',
          date: DateTime(2026, 12, 31),
          endDate: DateTime(2027, 1, 1),
          time: const TimeOfDay(hour: 19, minute: 0),
          endTime: const TimeOfDay(hour: 0, minute: 0),
          location: 'A synthetic place',
          reminder: 'The day before',
          notes: 'Fabricated detail content for layout review.',
          category: CalendarCategory.plan,
          source: 'Together plans',
        ),
      ),
      (
        name: 'all_day_jalali',
        system: CalendarDateSystem.jalali,
        event: CalendarEvent(
          title: 'Synthetic all-day occasion',
          date: DateTime(2026, 12, 25),
          category: CalendarCategory.occasion,
          source: 'Together occasions',
        ),
      ),
    ];

    for (final (appearance, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      for (final fixture in events) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => CalendarDateSystemScope(
              system: fixture.system,
              child: RepaintBoundary(
                key: const ValueKey('i5-calendar-details-gallery'),
                child: child!,
              ),
            ),
            home: const Scaffold(body: SizedBox.expand()),
          ),
        );
        final scaffoldContext = tester.element(find.byType(Scaffold));
        unawaited(
          showTogetherModal<void>(
            scaffoldContext,
            (_) => CalendarEventDetails(event: fixture.event),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const ValueKey('i5-calendar-details-gallery')),
          matchesGoldenFile(
            'goldens/i5_calendar_details_${fixture.name}_$appearance.png',
          ),
        );
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('Reminder definition and grouped occurrence fixture', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final now = DateTime(2026, 12, 26, 10);
    final app = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    final definitions = [
      (
        id: '12345678-1234-4234-8234-000000000071',
        title: 'Weekly synthetic reminder',
        rule: ReminderRecurrenceRule.weekly(
          anchorDate: LocalDate(2026, 12, 26),
        ),
      ),
      (
        id: '12345678-1234-4234-8234-000000000072',
        title: 'Prepare a thoughtful note',
        rule: ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 27)),
      ),
      (
        id: '12345678-1234-4234-8234-000000000073',
        title: 'Plan a quiet evening',
        rule: ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 28)),
      ),
      (
        id: '12345678-1234-4234-8234-000000000074',
        title: 'Choose a small surprise',
        rule: ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 29)),
      ),
    ];
    for (final definition in definitions) {
      await app.scheduling.saveReminder(
        ReminderDefinition(
          id: UuidV4.parse(definition.id),
          title: definition.title,
          trigger: HabitReminderTrigger(
            minimumIntervalDays: definition.rule.interval,
            maximumIntervalDays: definition.rule.interval,
          ),
          recurrence: definition.rule,
          createdAt: UtcInstant.fromDateTime(now),
          modifiedAt: UtcInstant.fromDateTime(now),
        ),
      );
    }
    app.scheduling.reconcileOccurrenceWindow(
      startInclusive: LocalDate(2026, 12, 26),
      endInclusive: LocalDate(2027, 1, 24),
      cycleConsentGranted: false,
    );

    for (final (appearance, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepaintBoundary(
              key: const ValueKey('i5-reminder-gallery'),
              child: RemindersPage(
                key: ValueKey('i5-reminders-page-$appearance'),
                application: app,
                onBack: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Your reminders'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('i5-reminder-gallery')),
        matchesGoldenFile('goldens/i5_reminders_definitions_$appearance.png'),
      );

      await tester.scrollUntilVisible(
        find.text('Coming up'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('i5-reminder-gallery')),
        matchesGoldenFile('goldens/i5_reminders_upcoming_$appearance.png'),
      );
      final more = find.text('4 more occurrences');
      await tester.ensureVisible(more);
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('i5-reminder-gallery')),
        matchesGoldenFile('goldens/i5_reminders_expanded_$appearance.png'),
      );
    }
  });
}
