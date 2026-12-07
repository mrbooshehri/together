import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/care/care_page.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_preferences.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

Widget app({bool demo = false}) => MaterialApp(
  theme: TogetherTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => ProviderScope(child: child!),
  home: CarePage(
    onProfile: () {},
    bottomPadding: 160,
    clock: () => DateTime(2026, 12, 1),
    fixture: demo
        ? CareFixture.example(CareScenario.upcoming, DateTime(2026, 12, 1))
        : const CareFixture(scenario: CareScenario.disabled),
  ),
);

void main() {
  testWidgets('empty preferences add, edit and delete', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app());
    await tester.tap(find.text('Preferences').first);
    await tester.pumpAndSettle();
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
    await tester.tap(find.text('Preferences').first);
    await tester.pumpAndSettle();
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
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: ProviderScope(child: child!),
              ),
              home: CarePage(
                onProfile: () {},
                bottomPadding: 160,
                fixture: CareFixture.example(
                  CareScenario.upcoming,
                  DateTime(2026, 12, 1),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Preferences').first);
          await tester.pumpAndSettle();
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
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: ProviderScope(child: child!),
              ),
              home: CarePage(
                onProfile: () {},
                bottomPadding: 160,
                fixture: const CareFixture(scenario: CareScenario.disabled),
              ),
            ),
          );
          await tester.tap(find.text('Preferences').first);
          await tester.pumpAndSettle();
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
        await tester.pumpWidget(const TogetherApp());
        await tester.pumpAndSettle();
        await tester.tap(find.text('Care').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Preferences').first);
        await tester.pumpAndSettle();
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
        await tester.ensureVisible(find.text('Preferences').first);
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
