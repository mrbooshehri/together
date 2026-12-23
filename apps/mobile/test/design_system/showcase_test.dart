import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/main.dart';

void main() {
  testWidgets('showcase switches sections and theme', (tester) async {
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
        showShowcase: true,
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(find.text('Development only'), findsOneWidget);
    await tester.tap(find.text('Components'));
    await tester.pump();
    expect(find.text('Shared cards, buttons and iconography'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    await tester.ensureVisible(find.text('Primary'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Primary'));
    await tester.pump();
    expect(find.text('Interactions: 1'), findsOneWidget);
  });
  for (final scale in [1.5, 2.0]) {
    testWidgets('showcase sections fit a compact viewport at $scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: const TogetherApp(
            authenticationPlatform: TestAuthenticationPlatform(),
            onboardingStorage: CompletedTestOnboardingStorage(),
            showShowcase: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      for (final name in [
        'Typography',
        'Components',
        'Spacing',
        'Preview',
        'Colors',
      ]) {
        await tester.ensureVisible(find.text(name).first);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text(name).first);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: name);
      }
    });
  }
}
