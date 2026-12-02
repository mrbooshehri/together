import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

void main() {
  test('approved light and dark colors and typography', () {
    expect(
      TogetherTheme.light().scaffoldBackgroundColor,
      const Color(0xFFF3F3F0),
    );
    expect(
      TogetherTheme.dark().scaffoldBackgroundColor,
      const Color(0xFF202421),
    );
    expect(TogetherTheme.light().textTheme.displayLarge!.fontSize, 44);
    expect(TogetherGradients.connection.colors.first, const Color(0xFFC3D9EF));
  });
  test('text and gradient contrast meet AA for normal text', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + 0.05) / ((x < y ? x : y) + 0.05);
    }

    for (final background in [TogetherColors.canvas, TogetherColors.surface]) {
      expect(
        ratio(TogetherColors.lightSecondaryText, background),
        greaterThanOrEqualTo(4.5),
      );
    }
    for (final background in [
      TogetherColors.darkCanvas,
      TogetherColors.darkSurface,
    ]) {
      expect(
        ratio(TogetherColors.darkMuted, background),
        greaterThanOrEqualTo(4.5),
      );
    }
    for (final gradient in [
      TogetherGradients.connection,
      TogetherGradients.care,
      TogetherGradients.moments,
    ]) {
      for (final color in gradient.colors) {
        expect(ratio(TogetherColors.ink, color), greaterThanOrEqualTo(4.5));
      }
    }
  });
  test('theme extension interpolates and is available', () {
    final a = TogetherTheme.light().extension<TogetherPalette>()!;
    final b = TogetherTheme.dark().extension<TogetherPalette>()!;
    expect(a.lerp(b, 0).border, a.border);
    expect(a.lerp(b, 1).border, b.border);
    expect(a.copyWith(border: Colors.red).border, Colors.red);
  });
}
