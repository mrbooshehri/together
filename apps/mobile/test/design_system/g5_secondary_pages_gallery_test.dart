import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/agenda/agenda_page.dart';
import 'package:together/features/scheduling/reminders_page.dart';
import 'package:together/features/space/settings_pages.dart';
import 'package:together/features/space/your_space_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

import 'test_font_loader.dart';

void main() {
  setUpAll(loadTogetherTestFonts);
  testWidgets('G5 actual weekly Agenda rendering, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: const ValueKey('g5-agenda-gallery'),
            child: CalendarDateSystemScope(
              system: CalendarDateSystem.gregorian,
              child: AgendaPage(
                initialDate: DateTime(2026, 12, 30),
                clock: () => DateTime(2026, 12, 25),
                items: const [],
                onBack: () {},
                onProfile: () {},
                bottomPadding: 100,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('g5-agenda-gallery')),
        matchesGoldenFile('goldens/g5_agenda_$name.png'),
      );
    }
  });

  testWidgets('G5 actual Public holidays accordion, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: const ValueKey('g5-holidays-gallery'),
            child: CalendarDateSystemScope(
              system: CalendarDateSystem.jalali,
              child: PublicHolidaysPage(
                onBack: _ignore,
                clock: () => DateTime(2026, 3, 20, 12),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final firstMonth = find.byKey(const ValueKey('holiday-month-1405-1'));
      await tester.ensureVisible(firstMonth);
      await tester.tap(firstMonth);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('g5-holidays-gallery')),
        matchesGoldenFile('goldens/g5_holidays_expanded_$name.png'),
      );
    }
  });

  testWidgets('G5 actual Reminders and Calendar settings, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 26),
      demoSettings: const DemoSettings(),
    );

    for (final (name, theme) in [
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
              key: const ValueKey('g5-reminders-gallery'),
              child: RemindersPage(application: app, onBack: _ignore),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('g5-reminders-gallery')),
        matchesGoldenFile('goldens/g5_reminders_$name.png'),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: const ValueKey('g5-calendar-settings-gallery'),
            child: CalendarSettingsPage(
              onBack: _ignore,
              dateSystem: CalendarDateSystem.jalali,
              onDateSystemChanged: (_) {},
              onCalendarSources: _ignore,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('g5-calendar-settings-gallery')),
        matchesGoldenFile('goldens/g5_calendar_settings_$name.png'),
      );
    }
  });
}

void _ignore() {}
