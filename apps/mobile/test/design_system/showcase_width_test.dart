import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/main.dart';

void main() {
  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final dark in [false, true]) {
      testWidgets('showcase width $width dark $dark', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(const TogetherApp(showShowcase: true));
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
}
