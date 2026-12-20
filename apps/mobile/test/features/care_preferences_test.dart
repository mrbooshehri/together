import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/care/care_page.dart';
import 'package:together/features/care/care_preferences.dart';
import 'package:together/features/space/your_space_page.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

Widget app({bool demo = false, double scale = 1, bool dark = false}) {
  final sessions = ApplicationSessions.create(
    clock: () => DateTime(2026, 12, 1),
    demoSettings: DemoSettings(care: demo),
  );
  return ProviderScope(
    child: MaterialApp(
      theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => CarePage(
          sessions: sessions.care,
          onProfile: () {},
          bottomPadding: 160,
          clock: sessions.clock,
          onAboutHer: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => AboutHerPreferencesPage(
                sessions: sessions,
                onBack: () => Navigator.of(context).pop(),
                onProfile: () {},
                bottomPadding: 160,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> openPreferences(WidgetTester tester) async {
  final destination = find.byKey(const ValueKey('care-about-her-entry'));
  final scrollable = find
      .descendant(of: find.byType(CarePage), matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(destination, 180, scrollable: scrollable);
  await tester.ensureVisible(destination);
  await tester.pumpAndSettle();
  await tester.tap(destination);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty preferences add, edit and delete', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await openPreferences(tester);
    expect(find.text('Nothing saved yet.'), findsOneWidget);
    await tester.tap(find.text('Add first preference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save preference'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a preference title'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('preference-title')),
      'Favorite tea',
    );
    await tester.tap(find.text('Save preference'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite tea'), findsOneWidget);
    await tester.tap(find.text('Favorite tea'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Like'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Edit preference'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('preference-title')),
      'Favorite cocoa',
    );
    await tester.tap(find.text('Save preference'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite cocoa'), findsOneWidget);
    await tester.tap(find.text('Favorite cocoa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete preference'));
    await tester.pumpAndSettle();
    expect(find.text('Delete preference?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing saved yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('demo categories expose expired preferences', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app(demo: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await openPreferences(tester);
    expect(find.text('3 active preferences'), findsOneWidget);
    await tester.ensureVisible(find.text('Practical help'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practical help'));
    await tester.pumpAndSettle();
    expect(find.text('Dislike · Expired · Historical'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preference form preserves edits after repository failure', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CarePreferences(
              items: const [],
              now: DateTime(2026, 12, 1),
              onSave: (_, {required isNew}) async =>
                  throw const FormatException(),
              onDelete: (_) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add first preference'));
    await tester.pumpAndSettle();
    final title = find.byKey(const ValueKey('preference-title'));
    await tester.enterText(title, 'Synthetic preference draft');
    await tester.tap(find.text('Save preference'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(title).controller!.text,
      'Synthetic preference draft',
    );
    expect(
      find.text('Could not save this preference. Your edits are still here.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final dark in [false, true]) {
        testWidgets('preferences responsive $width $scale dark=$dark', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(app(demo: true, scale: scale, dark: dark));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Unlock Together'));
          await tester.pumpAndSettle();
          await openPreferences(tester);
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.text('Add preference').first);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add preference').first);
          await tester.pumpAndSettle();
          expect(find.text('Remember something.'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'preference footer remains visible with keyboard $scale dark=$dark',
        (tester) async {
          tester.view.physicalSize = const Size(390, 800);
          tester.view.devicePixelRatio = 1;
          tester.view.padding = const FakeViewPadding(bottom: 24);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpWidget(app(scale: scale, dark: dark));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Unlock Together'));
          await tester.pumpAndSettle();
          await openPreferences(tester);
          await tester.ensureVisible(find.text('Add first preference'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add first preference'));
          await tester.pumpAndSettle();
          final cancel = find.text('Cancel');
          final save = find.text('Save preference');
          final before = tester.getRect(save);
          expect(tester.getRect(cancel).bottom, lessThanOrEqualTo(776));
          expect(before.bottom, lessThanOrEqualTo(776));
          final scroll = find
              .ancestor(
                of: find.byKey(const ValueKey('preference-title')),
                matching: find.byType(SingleChildScrollView),
              )
              .first;
          await tester.drag(scroll, const Offset(0, -350));
          await tester.pumpAndSettle();
          expect(tester.getRect(save), before);
          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          await tester.pumpAndSettle();
          expect(tester.getRect(cancel).bottom, lessThanOrEqualTo(500));
          expect(tester.getRect(save).bottom, lessThanOrEqualTo(500));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  if (const bool.fromEnvironment('SHOW_CARE_DEMO')) {
    testWidgets(
      'preference session state survives Care tabs and permanent destinations',
      (tester) async {
        tester.view.physicalSize = const Size(390, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const TogetherApp(
            authenticationPlatform: const TestAuthenticationPlatform(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unlock Together'));
        await tester.pumpAndSettle();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Care').last);
        await tester.pumpAndSettle();
        await openPreferences(tester);
        await tester.tap(find.text('Food & drinks'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Add preference'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add preference'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('preference-title')),
          'Session example',
        );
        await tester.tap(find.text('Save preference'));
        await tester.pumpAndSettle();
        expect(find.text('Session example'), findsOneWidget);
        await tester.tap(find.text('Today').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Care').last);
        await tester.pumpAndSettle();
        expect(find.text('4 active preferences'), findsOneWidget);
        await tester.ensureVisible(find.byTooltip('Profile and settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Overview').first);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('4 active preferences'));
        await tester.pumpAndSettle();
        expect(find.text('4 active preferences'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
