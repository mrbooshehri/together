import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/scheduling/occasions_page.dart';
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

      await tester.ensureVisible(find.byTooltip('Occasion options'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Occasion options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete occasion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete occasion').last);
      await tester.pumpAndSettle();
      expect(find.text('Synthetic anniversary'), findsNothing);
    },
  );
}
