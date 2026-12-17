import "package:flutter/material.dart";

import "../l10n/app_localizations.dart";

enum AppDestination {
  today("/today", Icons.home_outlined),
  calendar("/calendar", Icons.calendar_today_outlined),
  care("/care", Icons.favorite_border_rounded),
  insights("/insights", Icons.bar_chart_rounded);

  const AppDestination(this.path, this.icon);
  final String path;
  final IconData icon;
  String label(AppLocalizations s) => switch (this) {
    today => s.navToday,
    calendar => s.navCalendar,
    care => s.navCare,
    insights => s.navInsights,
  };
  String title(AppLocalizations s) => switch (this) {
    today => s.todayTitle,
    calendar => s.calendarTitle,
    care => s.careTitle,
    insights => s.insightsTitle,
  };
  String description(AppLocalizations s) => switch (this) {
    today => s.todayDescription,
    calendar => s.calendarDescription,
    care => s.careDescription,
    insights => s.insightsDescription,
  };
}

enum QuickAction {
  logGesture,
  createReminder,
  planMoment,
  saveIdea,
  writeMessage,
  rememberSomething,
  addOccasion,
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
