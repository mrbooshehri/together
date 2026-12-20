import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/design_system/showcase/design_system_showcase.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

void main() {
  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final dark in [false, true]) {
      testWidgets('showcase width $width dark $dark', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          const TogetherApp(
            authenticationPlatform: const TestAuthenticationPlatform(),
            showShowcase: true,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unlock Together'));
        await tester.pumpAndSettle();
        await tester.pumpAndSettle();
        if (dark) {
          await tester.tap(find.byTooltip('Switch to dark theme'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
        Finder swatch(String text) => find
            .ancestor(of: find.text(text), matching: find.byType(SizedBox))
            .first;
        final left = tester.getRect(swatch('Canvas #F3F3F0'));
        final right = tester.getRect(swatch('Surface #FFFFFF'));
        expect(left.left, closeTo(24, .01));
        expect(right.right, closeTo(width - 24, .01));
        expect(left.width, closeTo(right.width, .01));
        expect(right.left - left.right, closeTo(12, .01));
        for (final section in [
          'Typography',
          'Components',
          'Spacing',
          'Preview',
        ]) {
          await tester.ensureVisible(find.text(section).first);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(find.text(section).first);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: section);
          if (section == 'Preview') {
            final card = find
                .ancestor(
                  of: find.text('Bring her favorite chocolate.'),
                  matching: find.byType(TogetherCard),
                )
                .first;
            expect(tester.getSize(card).width, closeTo(width - 48, .01));
            final gradient = find
                .ancestor(
                  of: find.text('Anniversary'),
                  matching: find.byType(TogetherGradientCard),
                )
                .first;
            await tester.ensureVisible(gradient);
            await tester.pump();
            expect(tester.getSize(gradient).width, closeTo(width - 48, .01));
          } else {
            final header = find.byType(TogetherSectionHeader).first;
            expect(tester.getSize(header).width, closeTo(width - 48, .01));
          }
        }
      });
    }
  }

  testWidgets(
    'foundation showcase fits approved widths, scales, directions, and themes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final width in [320.0, 375.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.5, 2.0]) {
          for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
            for (final dark in [false, true]) {
              await tester.binding.setSurfaceSize(Size(width, 900));
              await tester.pumpWidget(
                MaterialApp(
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
                  home: Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.linear(scale)),
                      child: Directionality(
                        textDirection: direction,
                        child: DesignSystemShowcase(
                          key: ValueKey('$width-$scale-$direction-dark=$dark'),
                          isDark: dark,
                          onThemeChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              await tester.tap(find.text('Unlock Together'));
              await tester.pumpAndSettle();
              await tester.pump();
              expect(tester.takeException(), isNull);

              for (final section in [
                'Colors',
                'Typography',
                'Spacing',
                'Preview',
              ]) {
                final tab = find.text(section).first;
                await tester.scrollUntilVisible(
                  tab,
                  80,
                  scrollable: find.byType(Scrollable).first,
                );
                await tester.tap(tab);
                await tester.pump();
                expect(
                  tester.takeException(),
                  isNull,
                  reason:
                      '$width dp, $scale×, $direction, dark=$dark, $section',
                );
                if (section == 'Typography') {
                  final rtlSample = find.text(
                    'نمونهٔ نوشتار راست‌به‌چپ — سلام، دوست عزیز',
                  );
                  expect(rtlSample, findsOneWidget);
                  expect(
                    Directionality.of(tester.element(rtlSample)),
                    TextDirection.rtl,
                  );
                }
              }
            }
          }
        }
      }
    },
  );
}
