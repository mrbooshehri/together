import 'package:flutter/material.dart';

abstract final class TogetherColors {
  static const canvas = Color(0xFFF3F3F0),
      surface = Color(0xFFFFFFFF),
      ink = Color(0xFF202320),
      muted = Color(0xFF747972),
      border = Color(0xFFDEDFD9),
      blue = Color(0xFFBCD3E9),
      sage = Color(0xFFC5DECB),
      cream = Color(0xFFEBE6D2);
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
      navigationDockInactiveDark = Color(0xFFE4EAE4);
  // Accessible text variant of the approved muted color on light surfaces.
  static const lightSecondaryText = Color(0xFF626860);
  static const success = Color(0xFF315B3B),
      warning = Color(0xFF70510D),
      error = Color(0xFF8C3434),
      information = Color(0xFF315A78);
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
      card = 20.0,
      x24 = 24.0,
      x32 = 32.0,
      x48 = 48.0;
}

abstract final class TogetherRadius {
  static const small = 12.0,
      medium = 18.0,
      large = 24.0,
      extraLarge = 32.0,
      pill = 999.0;
}

abstract final class TogetherMotion {
  static const fast = Duration(milliseconds: 180),
      standard = Duration(milliseconds: 220),
      slow = Duration(milliseconds: 250);
}

abstract final class TogetherIcons {
  static const small = 16.0, standard = 24.0, large = 32.0, target = 48.0;
}

abstract final class TogetherShadows {
  static const subtle = [
    BoxShadow(color: Color(0x0A202320), blurRadius: 12, offset: Offset(0, 3)),
  ];
  static const floating = [
    BoxShadow(color: Color(0x1A202320), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

abstract final class TogetherTypography {
  static const display = TextStyle(
    fontSize: 44,
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -2.5,
  );
  static const page = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -1.5,
  );
  static const section = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.8,
  );
  static const card = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.3,
  );
  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
}
