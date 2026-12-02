import 'package:flutter/material.dart';

import '../tokens/tokens.dart';

@immutable
class TogetherPalette extends ThemeExtension<TogetherPalette> {
  const TogetherPalette({
    required this.secondaryText,
    required this.border,
    required this.accent,
    required this.success,
    required this.warning,
    required this.error,
    required this.information,
  });
  final Color secondaryText,
      border,
      accent,
      success,
      warning,
      error,
      information;
  @override
  TogetherPalette copyWith({
    Color? secondaryText,
    Color? border,
    Color? accent,
    Color? success,
    Color? warning,
    Color? error,
    Color? information,
  }) => TogetherPalette(
    secondaryText: secondaryText ?? this.secondaryText,
    border: border ?? this.border,
    accent: accent ?? this.accent,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    information: information ?? this.information,
  );
  @override
  TogetherPalette lerp(covariant TogetherPalette? other, double t) =>
      other == null
      ? this
      : TogetherPalette(
          secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
          border: Color.lerp(border, other.border, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          error: Color.lerp(error, other.error, t)!,
          information: Color.lerp(information, other.information, t)!,
        );
}

abstract final class TogetherTheme {
  static ThemeData light() => _build(false);
  static ThemeData dark() => _build(true);
  static ThemeData _build(bool dark) {
    final canvas = dark ? TogetherColors.darkCanvas : TogetherColors.canvas;
    final surface = dark ? TogetherColors.darkSurface : TogetherColors.surface;
    final ink = dark ? TogetherColors.darkInk : TogetherColors.ink;
    final secondary = dark
        ? TogetherColors.darkMuted
        : TogetherColors.lightSecondaryText;
    final border = dark ? TogetherColors.darkBorder : TogetherColors.border;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: TogetherColors.sage,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          surface: surface,
          onSurface: ink,
          primary: ink,
          onPrimary: dark ? TogetherColors.ink : TogetherColors.surface,
          outline: border,
          error: dark ? const Color(0xFFFFB4AB) : TogetherColors.error,
        );
    final text = TextTheme(
      displayLarge: TogetherTypography.display,
      headlineLarge: TogetherTypography.page,
      headlineSmall: TogetherTypography.section,
      titleLarge: TogetherTypography.card,
      bodyMedium: TogetherTypography.body,
      bodySmall: TogetherTypography.caption,
    ).apply(bodyColor: ink, displayColor: ink);
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TogetherRadius.pill),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: text,
      extensions: [
        TogetherPalette(
          secondaryText: secondary,
          border: border,
          accent: TogetherColors.blue,
          success: TogetherColors.success,
          warning: TogetherColors.warning,
          error: TogetherColors.error,
          information: TogetherColors.information,
        ),
      ],
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TogetherRadius.large),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: pill,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: pill,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: pill,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: pill,
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          borderSide: BorderSide(color: border),
        ),
      ),
      dividerTheme: DividerThemeData(color: border),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
