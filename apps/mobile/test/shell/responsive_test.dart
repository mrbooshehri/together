import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
            child: const TogetherApp(),
          ),
        );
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
  testWidgets('modal and nested route close before returning through tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Quick actions'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Make time for what matters.'), findsOneWidget);
    await tester.tap(find.byTooltip('Quick actions'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Log a gesture'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Log a gesture'), findsOneWidget);
    await tester.tap(find.text('Care').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Log a gesture'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Make time for what matters.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.text('Thoughtfulness starts with the little things.'),
      findsOneWidget,
    );
  });
  testWidgets('landscape layout', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const TogetherApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
