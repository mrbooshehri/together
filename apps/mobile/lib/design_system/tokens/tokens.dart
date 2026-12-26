import 'package:flutter/material.dart';

abstract final class TogetherColors {
  static const canvas = Color(0xFFF3F3F0),
      surface = Color(0xFFFFFFFF),
      ink = Color(0xFF202320),
      muted = Color(0xFF747972),
      border = Color(0xFFDEDFD9),
      blue = Color(0xFFBCD3E9),
      sage = Color(0xFFC5DECB),
      cream = Color(0xFFEBE6D2),
      rose = Color(0xFFE7C9C6),
      lavender = Color(0xFFDDD6E9),
      mutedSage = Color(0xFFD5E1DD);
  static const insightsCommunication = Color(0xFFBCD3E9),
      insightsRomance = Color(0xFFE7C9C6),
      insightsQualityTime = Color(0xFFEBE6D2),
      insightsCare = Color(0xFFC5DECB),
      insightsSurprises = Color(0xFFDDD6E9),
      insightsOccasionPreparation = Color(0xFFD5E1DD);
  static const insightsChartBar = Color(0xFFA0BCCE),
      insightsChartSelected = Color(0xFF52758E),
      insightsCommunicationBar = Color(0xFF52758E),
      insightsRomanceBar = Color(0xFFA77975),
      insightsQualityTimeBar = Color(0xFFA79B70),
      insightsCareBar = Color(0xFF6C9874),
      insightsSurprisesBar = Color(0xFF9383AC),
      insightsOccasionPreparationBar = Color(0xFF77968A);
  static const darkCanvas = Color(0xFF202421),
      darkSurface = Color(0xFF303630),
      darkInk = Color(0xFFF4F4ED),
      darkMuted = Color(0xFFB3BCB3),
      darkBorder = Color(0xFF495149);
  static const lightInverseText = Color(0xFFFFFFFF),
      darkInverseText = Color(0xFF202320);
  static const calendarNavTrackLight = Color(0xFFE5EBE4),
      calendarNavArrowLight = Color(0xFFF5F5F1),
      calendarNavDividerLight = Color(0xFFB7C3B8),
      calendarNavIconLight = Color(0xFF333B34),
      calendarNavTrackDark = Color(0xFF303A34),
      calendarNavArrowDark = Color(0xFF202722),
      calendarNavDividerDark = Color(0xFF637067),
      calendarNavIconDark = Color(0xFFE4EAE4),
      navigationDockDark = Color(0xFF303A34),
      navigationDockOutlineDark = Color(0xFF495149),
      navigationDockInactiveDark = Color(0xFFE4EAE4),
      navigationDockLight = Color(0xFF202320),
      navigationDockSelected = Color(0xFFC5DECB),
      navigationDockSelectedForeground = Color(0xFF202320),
      navigationDockSelectionSurface = Color(0xFF405747),
      navigationDockSelectionForeground = Color(0xFFC5DECB),
      navigationDockSelectedLabel = Color(0xFFC5DECB),
      navigationDockInactive = Color(0xFFE4EAE4),
      navigationDockPressedLight = Color(0x1FE4EAE4),
      navigationDockPressedDark = Color(0x22C5DECB),
      navigationDockHoverLight = Color(0x14E4EAE4),
      navigationDockHoverDark = Color(0x18C5DECB),
      navigationDockFocusLight = Color(0x36527359),
      navigationDockFocusDark = Color(0x36B5CDB8),
      segmentTrackLight = Color(0xFFDFE8DD),
      segmentTrackDark = Color(0xFF303630),
      segmentSelectedLight = Color(0xFFFFFFFF),
      segmentSelectedDark = Color(0xFF526353),
      segmentSelectedForegroundLight = Color(0xFF202320),
      segmentSelectedForegroundDark = Color(0xFFF4F4ED),
      segmentUnselectedForegroundLight = Color(0xFF626860),
      segmentUnselectedForegroundDark = Color(0xFFB3BCB3),
      groupedIconLight = Color(0xFF527359),
      groupedIconDark = Color(0xFFB5CDB8),
      sectionActionLight = Color(0xFF527359),
      sectionActionDark = Color(0xFFB5CDB8),
      rowChevronLight = Color(0xFF626860),
      rowChevronDark = Color(0xFFB3BCB3),
      filterSelectedBackground = Color(0xFFC5DECB),
      filterSelectedForeground = Color(0xFF202320);
  static const todayReminderLight = cream,
      todayReminderDark = Color(0xFF403B2C),
      todayReminderDarkForeground = Color(0xFFF4F4ED);
  // Accessible text variant of the approved muted color on light surfaces.
  static const lightSecondaryText = Color(0xFF626860);
  // Active control outlines use existing approved secondary text colors to
  // meet non-text contrast without changing the decorative border tokens.
  static const lightControlOutline = lightSecondaryText,
      darkControlOutline = darkMuted;
  static const darkIconActionBackground = Color(0xFF3B463F);
  static const successBackground = Color(0xFFDDECE0),
      success = Color(0xFF365E40),
      warningBackground = Color(0xFFF3E8CC),
      warning = Color(0xFF795B24),
      errorBackground = Color(0xFFF5E0DD),
      error = Color(0xFF943C36),
      informationBackground = Color(0xFFDFEAF4),
      information = Color(0xFF365A78);
}

abstract final class TogetherGradients {
  static const connection = LinearGradient(
    begin: Alignment(-0.82, -0.57),
    end: Alignment(0.82, 0.57),
    colors: [Color(0xFFC3D9EF), Color(0xFFE4EDF2)],
  );
  static const care = LinearGradient(
    begin: Alignment(-0.82, -0.57),
    end: Alignment(0.82, 0.57),
    colors: [Color(0xFFC4DBC6), Color(0xFFE5EBD9)],
  );
  static const moments = LinearGradient(
    begin: Alignment(-0.82, -0.57),
    end: Alignment(0.82, 0.57),
    colors: [Color(0xFFE9DFC7), Color(0xFFF5EFE4)],
  );
  static const budget = LinearGradient(
    begin: Alignment(-0.82, -0.57),
    end: Alignment(0.82, 0.57),
    colors: [Color(0xFFDDD6E9), Color(0xFFF0ECF5)],
  );
}

abstract final class TogetherSpacing {
  static const x4 = 4.0,
      x8 = 8.0,
      x12 = 12.0,
      x16 = 16.0,
      x20 = 20.0,
      card = 20.0,
      x24 = 24.0,
      x32 = 32.0,
      x48 = 48.0;
}

abstract final class TogetherRadius {
  static const small = 12.0,
      medium = 18.0,
      large = 24.0,
      sheet = 28.0,
      extraLarge = 32.0,
      pill = 999.0;
}

abstract final class TogetherMotion {
  static const fast = Duration(milliseconds: 180),
      standard = Duration(milliseconds: 220),
      slow = Duration(milliseconds: 250),
      selection = Duration(milliseconds: 300);

  static bool shouldReduce(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .reduceMotion;
}

abstract final class TogetherIcons {
  static const inline = 16.0,
      button = 20.0,
      standard = 24.0,
      feature = 32.0,
      emptyState = 48.0,
      target = 48.0;
  // Compatibility aliases for existing components.
  static const small = inline, large = feature;
}

abstract final class TogetherShadows {
  static const subtle = [
    BoxShadow(color: Color(0x0B202320), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const floating = [
    BoxShadow(color: Color(0x1A202320), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

abstract final class TogetherTypography {
  static const primaryFontFamily = 'DMSans';
  static const arabicScriptFallbackFamily = 'Vazirmatn';
  static const fontFamilyFallback = <String>[arabicScriptFallbackFamily];

  static const brand = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
  );
  static const display = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 45 / 40,
    letterSpacing: -0.5,
  );
  static const page = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 39 / 32,
  );
  static const section = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 30 / 24,
  );
  static const card = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
  );
  static const record = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
  );
  static const body = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );
  static const supporting = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );
  static const metadata = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 18 / 13,
  );
  static const label = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
  );
  static const compactAction = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 18 / 13,
  );
  static const navigation = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
  static const caption = TextStyle(
    fontFamily: primaryFontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
}
