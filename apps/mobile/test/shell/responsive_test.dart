import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/main.dart';

void main() {
  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('responsive shell $width at $scale', (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: Size(width, 800),
              textScaler: TextScaler.linear(scale),
              padding: const EdgeInsets.only(top: 24, bottom: 24),
            ),
            child: const TogetherApp(
              authenticationPlatform: TestAuthenticationPlatform(),
              onboardingStorage: CompletedTestOnboardingStorage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await enterTestApplication(tester);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'initial shell $width at $scale',
        );
        for (final label in [
          'Today',
          'Calendar',
          'Plans',
          'Care',
          'Insights',
        ]) {
          await tester.tap(find.text(label).last);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$label at $width and $scale',
          );
          final dock = find.byType(TogetherNavigationDock);
          final items = find.descendant(
            of: dock,
            matching: find.byType(InkWell),
          );
          expect(items, findsNWidgets(AppDestination.values.length));
          final widths = [
            for (var index = 0; index < AppDestination.values.length; index++)
              tester.getSize(items.at(index)).width,
          ];
          expect(widths.first, greaterThanOrEqualTo(48));
          expect(
            widths.every((width) => (width - widths.first).abs() < 0.01),
            isTrue,
            reason: 'each root destination keeps an equal touch target',
          );
        }
        expect(find.byTooltip('Quick actions'), findsNothing);
      });
    }
  }
  testWidgets('root navigation changes between five destinations by tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Plans').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('No plans yet.'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.text('Care').last));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.care,
    );
    expect(find.byTooltip('Quick actions'), findsNothing);
  });
  testWidgets('landscape layout', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
