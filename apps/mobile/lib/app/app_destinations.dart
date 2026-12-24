import "package:flutter/material.dart";

import "../design_system/components/components.dart";
import "../l10n/app_localizations.dart";

enum AppDestination {
  today("/today", Icons.home_outlined),
  calendar("/calendar", Icons.calendar_today_outlined),
  plans("/plans", Icons.event_note_outlined),
  care("/care", Icons.favorite_border_rounded),
  insights("/insights", Icons.bar_chart_rounded);

  const AppDestination(this.path, this.icon);
  final String path;
  final IconData icon;
  TogetherSymbol get symbol => switch (this) {
    today => TogetherSymbol.house,
    calendar => TogetherSymbol.calendarDays,
    plans => TogetherSymbol.clipboardList,
    care => TogetherSymbol.heart,
    insights => TogetherSymbol.chartNoAxesColumn,
  };
  String label(AppLocalizations s) => switch (this) {
    today => s.navToday,
    calendar => s.navCalendar,
    plans => s.navPlans,
    care => s.navCare,
    insights => s.navInsights,
  };
  String title(AppLocalizations s) => switch (this) {
    today => s.todayTitle,
    calendar => s.calendarTitle,
    plans => s.plansTitle,
    care => s.careTitle,
    insights => s.insightsTitle,
  };
  String description(AppLocalizations s) => switch (this) {
    today => s.todayDescription,
    calendar => s.calendarDescription,
    plans => s.plansDescription,
    care => s.careDescription,
    insights => s.insightsDescription,
  };
}

enum ProfileDestination {
  preferences,
  giftIdeas,
  messageTreasury,
  activityLibrary,
  history,
  workingHours,
  settingsPrivacy,
}
