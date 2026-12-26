import 'package:flutter/material.dart';

import '../tokens/tokens.dart';

@immutable
class TogetherPalette extends ThemeExtension<TogetherPalette> {
  const TogetherPalette({
    required this.secondaryText,
    required this.border,
    required this.controlOutline,
    required this.accent,
    required this.success,
    required this.successBackground,
    required this.warning,
    required this.warningBackground,
    required this.error,
    required this.errorBackground,
    required this.information,
    required this.informationBackground,
  });
  final Color secondaryText,
      border,
      controlOutline,
      accent,
      success,
      successBackground,
      warning,
      warningBackground,
      error,
      errorBackground,
      information,
      informationBackground;
  @override
  TogetherPalette copyWith({
    Color? secondaryText,
    Color? border,
    Color? controlOutline,
    Color? accent,
    Color? success,
    Color? successBackground,
    Color? warning,
    Color? warningBackground,
    Color? error,
    Color? errorBackground,
    Color? information,
    Color? informationBackground,
  }) => TogetherPalette(
    secondaryText: secondaryText ?? this.secondaryText,
    border: border ?? this.border,
    controlOutline: controlOutline ?? this.controlOutline,
    accent: accent ?? this.accent,
    success: success ?? this.success,
    successBackground: successBackground ?? this.successBackground,
    warning: warning ?? this.warning,
    warningBackground: warningBackground ?? this.warningBackground,
    error: error ?? this.error,
    errorBackground: errorBackground ?? this.errorBackground,
    information: information ?? this.information,
    informationBackground: informationBackground ?? this.informationBackground,
  );
  @override
  TogetherPalette lerp(covariant TogetherPalette? other, double t) =>
      other == null
      ? this
      : TogetherPalette(
          secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
          border: Color.lerp(border, other.border, t)!,
          controlOutline: Color.lerp(controlOutline, other.controlOutline, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          success: Color.lerp(success, other.success, t)!,
          successBackground: Color.lerp(
            successBackground,
            other.successBackground,
            t,
          )!,
          warning: Color.lerp(warning, other.warning, t)!,
          warningBackground: Color.lerp(
            warningBackground,
            other.warningBackground,
            t,
          )!,
          error: Color.lerp(error, other.error, t)!,
          errorBackground: Color.lerp(
            errorBackground,
            other.errorBackground,
            t,
          )!,
          information: Color.lerp(information, other.information, t)!,
          informationBackground: Color.lerp(
            informationBackground,
            other.informationBackground,
            t,
          )!,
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
    final controlOutline = dark
        ? TogetherColors.darkControlOutline
        : TogetherColors.lightControlOutline;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: TogetherColors.sage,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          surface: surface,
          onSurface: ink,
          onSurfaceVariant: secondary,
          primary: ink,
          onPrimary: dark
              ? TogetherColors.darkInverseText
              : TogetherColors.lightInverseText,
          outline: controlOutline,
          outlineVariant: border,
          error: dark ? const Color(0xFFFFB4AB) : TogetherColors.error,
        );
    final text =
        TextTheme(
              displayLarge: TogetherTypography.display,
              displayMedium: TogetherTypography.page,
              headlineLarge: TogetherTypography.page,
              headlineMedium: TogetherTypography.section,
              headlineSmall: TogetherTypography.section,
              titleLarge: TogetherTypography.card,
              titleMedium: TogetherTypography.record,
              titleSmall: TogetherTypography.record,
              bodyLarge: TogetherTypography.body,
              bodyMedium: TogetherTypography.body,
              bodySmall: TogetherTypography.supporting,
              labelLarge: TogetherTypography.label,
              labelMedium: TogetherTypography.compactAction,
              labelSmall: TogetherTypography.caption,
            )
            .apply(bodyColor: ink, displayColor: ink)
            .copyWith(
              bodySmall: TogetherTypography.caption.copyWith(color: secondary),
            );
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TogetherRadius.pill),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: TogetherTypography.primaryFontFamily,
      fontFamilyFallback: TogetherTypography.fontFamilyFallback,
      brightness: scheme.brightness,
      colorScheme: scheme,
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      primaryIconTheme: IconThemeData(color: scheme.onSurface),
      scaffoldBackgroundColor: canvas,
      textTheme: text,
      extensions: [
        TogetherPalette(
          secondaryText: secondary,
          border: border,
          controlOutline: controlOutline,
          accent: TogetherColors.blue,
          success: TogetherColors.success,
          successBackground: TogetherColors.successBackground,
          warning: TogetherColors.warning,
          warningBackground: TogetherColors.warningBackground,
          error: dark ? scheme.onErrorContainer : TogetherColors.error,
          errorBackground: dark
              ? scheme.errorContainer
              : TogetherColors.errorBackground,
          information: TogetherColors.information,
          informationBackground: TogetherColors.informationBackground,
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
          borderSide: BorderSide(color: controlOutline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          borderSide: BorderSide(color: controlOutline),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          borderSide: BorderSide(color: ink, width: 1.5),
        ),
      ),
      dividerTheme: DividerThemeData(color: border),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.sage;
          return null;
        }),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return secondary;
          if (states.contains(WidgetState.selected)) return TogetherColors.ink;
          return null;
        }),
        todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.sage;
          return null;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return secondary;
          if (states.contains(WidgetState.selected)) return TogetherColors.ink;
          return null;
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
