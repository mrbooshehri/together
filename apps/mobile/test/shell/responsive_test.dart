import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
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
        expect(
          MediaQuery.textScalerOf(
            tester.element(find.byTooltip('Quick actions')),
          ).scale(10),
          10 * scale,
        );
        for (final label in ['Today', 'Calendar', 'Care', 'Insights']) {
          await tester.tap(find.text(label).last);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$label at $width and $scale',
          );
        }
        expect(
          tester.getRect(find.byTooltip('Quick actions')).right,
          lessThanOrEqualTo(width - 16),
        );
      });
    }
  }
  testWidgets('root action modal covers dock before tabs can change', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localTimeZoneIdProvider.overrideWith(
            (_) async => TimeZoneId.parse('Asia/Tehran'),
          ),
        ],
        child: const TogetherApp(
          authenticationPlatform: TestAuthenticationPlatform(),
          onboardingStorage: CompletedTestOnboardingStorage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onSelect(AppDestination.calendar);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onQuickActions();
    await tester.pump(const Duration(milliseconds: 500));
    final logAction = find.text('Log an action');
    await tester.scrollUntilVisible(
      logAction,
      120,
      scrollable: find
          .ancestor(of: logAction, matching: find.byType(Scrollable))
          .first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Log an action'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('Log an action'), findsNothing);
    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onQuickActions();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(logAction);
    await tester.tap(logAction);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('Log an action'), findsOneWidget);
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.calendar,
    );
    await tester.tapAt(tester.getCenter(find.byType(TogetherNavigationDock)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.calendar,
    );
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Log an action'), findsNothing);
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.calendar,
    );
    tester
        .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
        .onSelect(AppDestination.care);
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.care,
    );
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
