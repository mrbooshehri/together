import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/scheduling/occasions_page.dart';
import 'package:together/features/calendar/calendar_event_card.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets(
    'occasion create and confirmed deletion update canonical session',
    (tester) async {
      final app = ApplicationSessions.create(
        clock: () => DateTime.utc(2026, 12, 17),
        demoSettings: const DemoSettings(),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OccasionsPage(application: app, onBack: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('occasion-add-first')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save occasion'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an occasion name to continue.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Synthetic anniversary');
      tester.view.physicalSize = const Size(393, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save occasion'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Save occasion')).bottom, lessThan(480));
      await tester.tap(find.text('Save occasion'));
      await tester.pumpAndSettle();
      expect(find.text('Synthetic anniversary'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('occasion-add')));
      await tester.pumpAndSettle();
      expect(find.text('Add an occasion'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add an occasion'), findsNothing);

      await tester.ensureVisible(
        find.byTooltip('More actions for this occasion'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More actions for this occasion'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('together-overflow-delete-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete occasion'));
      await tester.pumpAndSettle();
      expect(find.text('Synthetic anniversary'), findsNothing);
    },
  );

  for (final (name, system, monthLabel) in [
    ('Gregorian', CalendarDateSystem.gregorian, 'DEC'),
    ('Jalali', CalendarDateSystem.jalali, 'DEY'),
  ]) {
    testWidgets('$name occasion record uses the shared short date tile', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = ApplicationSessions.create(
        clock: () => DateTime(2026, 12, 26),
        demoSettings: const DemoSettings(),
      );
      await app.scheduling.saveOccasion(
        Occasion(
          id: UuidV4.parse('12345678-1234-4234-8234-000000000081'),
          title: 'Synthetic anniversary',
          date: LocalDate(2026, 12, 26),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CalendarDateSystemScope(
              system: system,
              child: OccasionsPage(application: app, onBack: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tile = find.byType(CalendarCompactDateTile);
      expect(tile, findsOneWidget);
      expect(tester.getSize(tile), const Size(54, 60));
      expect(find.text(monthLabel), findsOneWidget);
      expect(
        find.text(system.dayOf(DateTime(2026, 12, 26)).toString()),
        findsOneWidget,
      );
      expect(
        find.text(system.yearOf(DateTime(2026, 12, 26)).toString()),
        findsOneWidget,
      );
      expect(find.byTooltip('More actions for this occasion'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
