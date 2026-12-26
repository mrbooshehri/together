import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

void main() {
  for (final (name, theme) in [
    ('light', TogetherTheme.light()),
    ('dark', TogetherTheme.dark()),
  ]) {
    testWidgets('$name rounded interactions clip subtle state feedback', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                TogetherFilterPill(
                  key: const ValueKey('feedback-filter'),
                  label: 'Calendar',
                  selected: false,
                  onPressed: () {},
                ),
                TogetherCard(onTap: () {}, child: const Text('Card')),
                const TogetherContextualAction(
                  label: 'Schedule',
                  icon: Icons.calendar_month,
                  onPressed: _noop,
                ),
              ],
            ),
          ),
        ),
      );

      final filterInk = tester.widget<InkWell>(
        find.descendant(
          of: find.byKey(const ValueKey('feedback-filter')),
          matching: find.byType(InkWell),
        ),
      );
      final filterMaterial = tester.widget<Material>(
        find.descendant(
          of: find.byKey(const ValueKey('feedback-filter')),
          matching: find.byType(Material),
        ),
      );
      expect(filterInk.containedInkWell, isTrue);
      expect(filterMaterial.clipBehavior, Clip.antiAlias);
      expect(
        filterInk.overlayColor!.resolve({WidgetState.pressed}),
        theme.colorScheme.onSurface.withValues(alpha: .06),
      );
      expect(
        filterInk.overlayColor!.resolve({WidgetState.focused}),
        theme.colorScheme.primary.withValues(alpha: .12),
      );

      final cardInk = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(TogetherCard),
          matching: find.byType(InkWell),
        ),
      );
      final cardMaterial = tester.widget<Material>(
        find.descendant(
          of: find.byType(TogetherCard),
          matching: find.byType(Material),
        ),
      );
      expect(cardInk.containedInkWell, isTrue);
      expect(cardMaterial.clipBehavior, Clip.antiAlias);

      final actionInk = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(TogetherContextualAction),
          matching: find.byType(InkWell),
        ),
      );
      final actionMaterial = tester.widget<Material>(
        find.descendant(
          of: find.byType(TogetherContextualAction),
          matching: find.byType(Material),
        ),
      );
      expect(actionInk.containedInkWell, isTrue);
      expect(actionMaterial.clipBehavior, Clip.antiAlias);
      expect(tester.takeException(), isNull);
    });
  }
}

void _noop() {}
