import "../design_system/components/components.dart";
import "../l10n/app_localizations.dart";

enum AppDestination {
  today("/today"),
  calendar("/calendar"),
  plans("/plans"),
  care("/care"),
  insights("/insights");

  const AppDestination(this.path);
  final String path;
  TogetherSymbol get symbol => switch (this) {
    today => TogetherSymbol.house,
    calendar => TogetherSymbol.calendarDays,
    plans => TogetherSymbol.notebookPen,
    care => TogetherSymbol.handHeart,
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
