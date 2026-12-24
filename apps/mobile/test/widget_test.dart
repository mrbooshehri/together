import 'support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/main.dart';

void main() {
  testWidgets('shows the Today placeholder', (tester) async {
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
        showShowcase: false,
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nothing urgent.'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Today.'), findsOneWidget);
    if (const bool.fromEnvironment('SHOW_TODAY_DEMO')) {
      expect(
        find.text(
          'A thoughtful moment can be as simple as asking what would help.',
        ),
        findsOneWidget,
      );
      expect(find.text('Enjoy the moment.'), findsNothing);
    } else {
      expect(find.text('Nothing urgent.'), findsOneWidget);
      expect(
        find.text(
          'A thoughtful moment can be as simple as asking what would help.',
        ),
        findsNothing,
      );
    }
  });

  testWidgets('normal Today mode contains no unsupported preference claims', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
        showShowcase: false,
        demoSettings: DemoSettings(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nothing urgent.'),
      240,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Bring her favorite chocolate.'), findsNothing);
    expect(find.textContaining('favorite chocolate'), findsNothing);
    expect(find.text('Nothing urgent.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fictional Today suggestions use non-assumptive wording', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
        showShowcase: false,
        demoSettings: DemoSettings(today: true),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    final suggestion = find.text(
      'A thoughtful moment can be as simple as asking what would help.',
    );
    await tester.scrollUntilVisible(
      suggestion,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(suggestion, findsOneWidget);
    expect(find.text('Bring her favorite chocolate.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
