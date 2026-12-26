import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

double contrastRatio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return ((first > second ? first : second) + 0.05) /
      ((first < second ? first : second) + 0.05);
}

void main() {
  test('foundation colors and typography resolve to approved values', () {
    final light = TogetherTheme.light();
    final dark = TogetherTheme.dark();
    expect(light.scaffoldBackgroundColor, const Color(0xFFF3F3F0));
    expect(dark.scaffoldBackgroundColor, const Color(0xFF202421));
    expect(light.colorScheme.surface, const Color(0xFFFFFFFF));
    expect(dark.colorScheme.surface, const Color(0xFF303630));
    expect(light.colorScheme.onSurface, const Color(0xFF202320));
    expect(dark.colorScheme.onSurface, const Color(0xFFF4F4ED));
    expect(light.colorScheme.onPrimary, const Color(0xFFFFFFFF));
    expect(dark.colorScheme.onPrimary, const Color(0xFF202320));
    expect(TogetherColors.rose, const Color(0xFFE7C9C6));
    expect(TogetherColors.lavender, const Color(0xFFDDD6E9));
    expect(TogetherColors.mutedSage, const Color(0xFFD5E1DD));
    expect(TogetherSpacing.x20, 20);
    expect(TogetherRadius.sheet, 28);

    final typography = light.textTheme;
    expect(typography.displayLarge!.fontSize, 40);
    expect(typography.displayLarge!.height! * 40, closeTo(45, .001));
    expect(typography.displayLarge!.fontWeight, FontWeight.w700);
    expect(typography.headlineLarge!.fontSize, 32);
    expect(typography.headlineLarge!.height! * 32, closeTo(39, .001));
    expect(typography.headlineLarge!.fontWeight, FontWeight.w700);
    expect(typography.headlineSmall!.fontSize, 24);
    expect(typography.headlineSmall!.height! * 24, closeTo(30, .001));
    expect(typography.headlineSmall!.fontWeight, FontWeight.w600);
    expect(typography.titleLarge!.fontSize, 18);
    expect(typography.titleLarge!.height! * 18, closeTo(24, .001));
    expect(typography.titleLarge!.fontWeight, FontWeight.w600);
    expect(typography.bodyMedium!.fontSize, 16);
    expect(typography.bodyMedium!.height! * 16, closeTo(24, .001));
    expect(typography.bodyMedium!.fontWeight, FontWeight.w400);
    expect(typography.labelLarge!.fontSize, 14);
    expect(typography.labelLarge!.height! * 14, closeTo(20, .001));
    expect(typography.labelLarge!.fontWeight, FontWeight.w600);
    expect(typography.bodySmall!.fontSize, 12);
    expect(typography.bodySmall!.height! * 12, closeTo(16, .001));
    expect(typography.bodySmall!.fontWeight, FontWeight.w500);
    expect(TogetherGradients.connection.colors.first, const Color(0xFFC3D9EF));
    expect(TogetherGradients.connection.colors.last, const Color(0xFFE4EDF2));
    expect(TogetherGradients.care.colors.first, const Color(0xFFC4DBC6));
    expect(TogetherGradients.care.colors.last, const Color(0xFFE5EBD9));
    expect(TogetherGradients.moments.colors.first, const Color(0xFFE9DFC7));
    expect(TogetherGradients.moments.colors.last, const Color(0xFFF5EFE4));
  });
  test('foundation, semantic, and gradient text meet contrast targets', () {
    final light = TogetherTheme.light();
    final dark = TogetherTheme.dark();
    for (final background in [
      light.scaffoldBackgroundColor,
      light.colorScheme.surface,
    ]) {
      expect(
        contrastRatio(light.colorScheme.onSurface, background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(
          light.extension<TogetherPalette>()!.secondaryText,
          background,
        ),
        greaterThanOrEqualTo(4.5),
      );
    }
    for (final background in [
      dark.scaffoldBackgroundColor,
      dark.colorScheme.surface,
    ]) {
      expect(
        contrastRatio(dark.colorScheme.onSurface, background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(
          dark.extension<TogetherPalette>()!.secondaryText,
          background,
        ),
        greaterThanOrEqualTo(4.5),
      );
    }

    for (final theme in [light, dark]) {
      final palette = theme.extension<TogetherPalette>()!;
      for (final pair in [
        (palette.success, palette.successBackground),
        (palette.warning, palette.warningBackground),
        (palette.error, palette.errorBackground),
        (palette.information, palette.informationBackground),
      ]) {
        expect(contrastRatio(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
      }
    }

    for (final gradient in [
      TogetherGradients.connection,
      TogetherGradients.care,
      TogetherGradients.moments,
    ]) {
      for (final color in gradient.colors) {
        expect(
          contrastRatio(TogetherColors.ink, color),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });

  test(
    'active controls use a high-contrast outline and decorative borders stay',
    () {
      final light = TogetherTheme.light();
      final dark = TogetherTheme.dark();
      final lightOutline = light.extension<TogetherPalette>()!.controlOutline;
      final darkOutline = dark.extension<TogetherPalette>()!.controlOutline;

      for (final surface in [TogetherColors.canvas, TogetherColors.surface]) {
        expect(contrastRatio(lightOutline, surface), greaterThanOrEqualTo(3));
      }
      for (final surface in [
        TogetherColors.darkCanvas,
        TogetherColors.darkSurface,
      ]) {
        expect(contrastRatio(darkOutline, surface), greaterThanOrEqualTo(3));
      }
      expect(
        light.inputDecorationTheme.enabledBorder!.borderSide.color,
        lightOutline,
      );
      expect(
        dark.inputDecorationTheme.enabledBorder!.borderSide.color,
        darkOutline,
      );
      expect(light.extension<TogetherPalette>()!.border, TogetherColors.border);
      expect(
        dark.extension<TogetherPalette>()!.border,
        TogetherColors.darkBorder,
      );
    },
  );

  test('theme extension interpolates and is available', () {
    final a = TogetherTheme.light().extension<TogetherPalette>()!;
    final b = TogetherTheme.dark().extension<TogetherPalette>()!;
    expect(a.lerp(b, 0).border, a.border);
    expect(a.lerp(b, 1).border, b.border);
    expect(a.copyWith(border: Colors.red).border, Colors.red);
    expect(
      a.copyWith(successBackground: Colors.green).successBackground,
      Colors.green,
    );
  });
}
