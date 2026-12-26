import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

void main() {
  testWidgets('navigation announces selected state and handles repeated taps', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Today').last),
      matchesSemantics(
        label: 'Today',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('Today').last);
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    expect(find.text('Today.'), findsOneWidget);
    handle.dispose();
  });
  testWidgets('dock supports RTL and large text', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TogetherNavigationDock(
                    selected: AppDestination.today,
                    onSelect: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in ['Today', 'Calendar', 'Plans', 'Care', 'Insights']) {
      expect(find.text(label), findsOneWidget);
      expect(tester.getSize(find.text(label)).height, greaterThanOrEqualTo(24));
    }
    expect(find.byTooltip('Quick actions'), findsNothing);
  });
  testWidgets(
    'Plans is a primary destination and Today keeps contextual logging',
    (tester) async {
      const actionTimeChannel = MethodChannel(
        'dev.together.together/action_time_v1',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(actionTimeChannel, (call) async {
            if (call.method == 'currentTimeZoneId') return 'Etc/UTC';
            return {
              'year': 2026,
              'month': 12,
              'day': 6,
              'hour': 12,
              'minute': 0,
            };
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(actionTimeChannel, null),
      );
      await tester.pumpWidget(
        const TogetherApp(
          authenticationPlatform: TestAuthenticationPlatform(),
          onboardingStorage: CompletedTestOnboardingStorage(),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plans').last);
      await tester.pumpAndSettle();
      expect(find.text('No plans yet.'), findsOneWidget);
      expect(find.text('No goals yet.'), findsNothing);
      await tester.tap(find.text('Today').last);
      await tester.pumpAndSettle();
      expect(find.text('Today.'), findsOneWidget);
      expect(find.byTooltip('Quick actions'), findsNothing);
    },
  );

  testWidgets('Profile History opens the effective action history', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    final activityHistory = find.text('Activity History');
    await tester.scrollUntilVisible(
      activityHistory,
      160,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('your-space')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final history = activityHistory;
    for (
      var attempt = 0;
      attempt < 8 && tester.getCenter(history).dy > 480;
      attempt++
    ) {
      await tester.drag(
        find.byKey(const PageStorageKey('your-space')),
        const Offset(0, -80),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(activityHistory);
    await tester.pumpAndSettle();

    expect(find.text('Action history'), findsOneWidget);
    expect(find.byType(TogetherSecondaryPageHeader), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.text('No actions recorded yet'), findsOneWidget);
    expect(
      find.text('This feature is awaiting design and implementation.'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
