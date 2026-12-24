// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Together';

  @override
  String get initializationStatus => 'Temporary initialization scaffold';

  @override
  String get showcaseLabel => 'Development only';

  @override
  String get showcaseTitle => 'Design system';

  @override
  String get showcaseColors => 'Colors';

  @override
  String get showcaseTypography => 'Typography';

  @override
  String get showcaseComponents => 'Components';

  @override
  String get showcaseSpacing => 'Spacing';

  @override
  String get showcasePreview => 'Preview';

  @override
  String get showcaseLightTheme => 'Switch to light theme';

  @override
  String get showcaseDarkTheme => 'Switch to dark theme';

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navPlans => 'Plans';

  @override
  String get navCare => 'Care';

  @override
  String get navInsights => 'Insights';

  @override
  String get todayTitle => 'Today.';

  @override
  String get todayDescription => 'Make the little things count.';

  @override
  String get calendarTitle => 'Calendar.';

  @override
  String get calendarDescription => 'Make time for what matters.';

  @override
  String get plansTitle => 'Plans.';

  @override
  String get plansDescription => 'Make room for what matters.';

  @override
  String get careTitle => 'Care.';

  @override
  String get careDescription => 'Thoughtfulness in the little details.';

  @override
  String get insightsTitle => 'Insights.';

  @override
  String get insightsDescription => 'Notice the little things you do.';

  @override
  String get placeholderTitle => 'Coming later';

  @override
  String get placeholderDescription =>
      'This feature is awaiting design and implementation.';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get profileSettings => 'Profile and settings';

  @override
  String get close => 'Close';

  @override
  String get quickTitle => 'A little something.';

  @override
  String get quickDescription => 'What would you like to do?';

  @override
  String get logGesture => 'Log an action';

  @override
  String get logGestureDescription => 'Record something you already did.';

  @override
  String get createReminder => 'Create a reminder';

  @override
  String get createReminderDescription =>
      'Save a reminder for later; notification delivery is not scheduled.';

  @override
  String get planMoment => 'Plan a moment';

  @override
  String get planMomentDescription => 'Arrange something special.';

  @override
  String get saveIdea => 'Save an idea';

  @override
  String get saveIdeaDescription => 'Keep a gift or activity idea.';

  @override
  String get profileTitle => 'Your space.';

  @override
  String get profileDescription => 'Make Together yours.';

  @override
  String get preferences => 'Preferences';

  @override
  String get giftIdeas => 'Gift ideas';

  @override
  String get activityLibrary => 'Activity library';

  @override
  String get history => 'History';

  @override
  String get workingHours => 'Working hours';

  @override
  String get settingsPrivacy => 'Settings & privacy';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get back => 'Back';

  @override
  String calendarEventCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get calendarAllDay => 'All day';

  @override
  String get calendarDone => 'Done';

  @override
  String get calendarNoUpcoming => 'No upcoming events.';

  @override
  String get calendarViewAll => 'View all →';

  @override
  String get calendarShowLess => 'Show less';

  @override
  String get calendarLocation => 'Location';

  @override
  String get calendarReminder => 'Reminder';

  @override
  String get calendarSource => 'Calendar source';

  @override
  String get calendarNotes => 'Notes';

  @override
  String get careActivitiesTitle => 'Care activities.';

  @override
  String get careActivitiesDescription =>
      'Small things that make a difference.';

  @override
  String get generalActivityLibraryTitle => 'Activity library.';

  @override
  String get generalActivityLibrarySubtitle =>
      'Little ways to make her feel loved.';

  @override
  String get generalActivityLibrarySummaryTitle => 'Your activity library.';

  @override
  String get generalActivityAddTitle => 'Add an activity.';

  @override
  String get generalActivityEditTitle => 'Edit activity.';

  @override
  String get generalActivityCategoryCommunication => 'Communication';

  @override
  String get generalActivityCategoryRomance => 'Romance';

  @override
  String get generalActivityCategoryQualityTime => 'Quality time';

  @override
  String get generalActivityCategoryCare => 'Care';

  @override
  String get generalActivityCategorySurprises => 'Surprises';

  @override
  String get generalActivityCategoryOccasionPreparation =>
      'Occasion preparation';

  @override
  String get generalActivityCareCategoryLabel => 'Care category (optional)';

  @override
  String get generalActivityCareCategoryHint => 'Choose a care type';

  @override
  String get generalActivityCategoryRequired =>
      'Choose a general activity category.';

  @override
  String get generalActivityUnclassified => 'Unclassified';

  @override
  String get generalActivityPlanningDescription =>
      'Include this activity in future planning suggestions.';

  @override
  String generalActivityDeleteDescription(String activityName) {
    return 'Remove $activityName from your activity library. This can\'t be undone.';
  }

  @override
  String get careLibraryTitle => 'Your care library.';

  @override
  String get careLibraryHeadline => 'Care in action.';

  @override
  String get careLibraryDescription =>
      'Make thoughtfulness a part of everyday life.';

  @override
  String get careLibrarySaved => 'Saved activities';

  @override
  String get careLibraryAvailable => 'Available for planning';

  @override
  String get careActivityOverviewTitle => 'Care activities';

  @override
  String get careActivityOverviewSubtitle =>
      'Your collection of thoughtful gestures.';

  @override
  String get careActivityOverviewPopulatedHeadline => 'Care in action.';

  @override
  String get careActivityOverviewPopulatedDescription =>
      'Keep thoughtful gestures ready for the right moment.';

  @override
  String get careActivityOverviewEmptyHeadline => 'Start with a little thing.';

  @override
  String get careActivityOverviewEmptyDescription =>
      'Save simple gestures that you know she appreciates.';

  @override
  String get careActivityOverviewPausedHeadline => 'Care at your own pace.';

  @override
  String get careActivityOverviewPausedDescription =>
      'Your saved activities are paused. Resume them whenever you want.';

  @override
  String get careActivityOverviewSaved => 'Saved activities';

  @override
  String get careActivityOverviewAvailable => 'Available for planning';

  @override
  String get careActivityOverviewView => 'View care activities';

  @override
  String get careActivityOverviewBuild => 'Build your care library';

  @override
  String get careActivitiesSection => 'The little things.';

  @override
  String get careActivitiesLink => 'Care activities';

  @override
  String get careActivitiesAdd => 'Add activity';

  @override
  String get careActivitiesAll => 'All';

  @override
  String get careActivityComfort => 'Comfort';

  @override
  String get careActivityPracticalHelp => 'Practical help';

  @override
  String get careActivityPreparation => 'Preparation';

  @override
  String get careActivityQualityTime => 'Quality time';

  @override
  String get careActivityPersonalGestures => 'Personal gestures';

  @override
  String get careActivitiesEmptyTitle => 'Nothing saved yet.';

  @override
  String get careActivitiesEmptyDescription =>
      'Start with a simple gesture that you know she appreciates.';

  @override
  String get careActivitiesAddFirst => 'Add your first activity';

  @override
  String get careActivitiesFilteredEmpty =>
      'No activities in this category yet.';

  @override
  String get careActivitiesFilteredEmptyDescription =>
      'Try another category or view all activities.';

  @override
  String get careActivitiesViewAll => 'View all activities';

  @override
  String get careActivityAvailable => 'Available';

  @override
  String get careActivityPaused => 'Paused';

  @override
  String get careActivityContextAnyTime => 'Any time';

  @override
  String get careActivityContextEveryday => 'Everyday care';

  @override
  String get careActivityContextPreparation => 'Period preparation';

  @override
  String get careActivityContextRecordedPeriod => 'During a recorded period';

  @override
  String careActivityDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get careActivityManagementLater =>
      'Activity management is coming later.';

  @override
  String get careActivityAddTitle => 'Add a care activity.';

  @override
  String get careActivityAddSubtitle =>
      'Save a thoughtful gesture for another day.';

  @override
  String get careActivityEditTitle => 'Edit care activity.';

  @override
  String get careActivityNameLabel => 'Activity name';

  @override
  String get careActivityNameHint => 'Give this activity a name';

  @override
  String get careActivityNameRequired => 'Enter an activity name.';

  @override
  String get careActivityCategoryLabel => 'General category';

  @override
  String get careActivityContextLabel => 'Relevant situations';

  @override
  String get careActivityContextDescription =>
      'Choose when this activity is relevant.';

  @override
  String get careActivityDurationLabel => 'Estimated duration (optional)';

  @override
  String get careActivityDurationHint => 'Minutes';

  @override
  String get careActivityDurationInvalid =>
      'Enter a positive whole number of minutes.';

  @override
  String get careActivityNotesLabel => 'Personal notes (optional)';

  @override
  String get careActivityNotesHint => 'Add a detail to remember';

  @override
  String get careActivityPreparationTitle => 'Requires preparation';

  @override
  String get careActivityPreparationDescription =>
      'Include a note about what to prepare.';

  @override
  String get careActivityPreparationNotesLabel => 'Preparation notes';

  @override
  String get careActivityPreparationNotesHint => 'What should be ready?';

  @override
  String get careActivityPlanningTitle => 'Available for planning';

  @override
  String get careActivityPlanningDescription =>
      'Include this gesture in future care suggestions.';

  @override
  String get careActivitySave => 'Save activity';

  @override
  String get careActivityEdit => 'Edit activity';

  @override
  String get careActivitySaveError =>
      'This activity could not be saved. Try again.';

  @override
  String get careActivityDiscardTitle => 'Discard changes?';

  @override
  String get careActivityDiscardDescription =>
      'Your unsaved changes will be lost.';

  @override
  String get careActivityKeepEditing => 'Keep editing';

  @override
  String get careActivityDiscard => 'Discard';

  @override
  String get careActivityCancel => 'Cancel';

  @override
  String get careActivityDuplicate => 'Duplicate activity';

  @override
  String get careActivityPause => 'Pause activity';

  @override
  String get careActivityResume => 'Resume activity';

  @override
  String get careActivityDelete => 'Delete activity';

  @override
  String get careActivityDeleteTitle => 'Delete this activity?';

  @override
  String careActivityDeleteDescription(String activityName) {
    return 'Remove $activityName from your care library. This can\'t be undone.';
  }

  @override
  String get careActivityNoPreparation => 'No preparation needed';

  @override
  String get careActivityPreparationStatus => 'Preparation status';

  @override
  String get careActivityPersonalNotes => 'Personal notes';

  @override
  String get careActivityPreparationNotes => 'Preparation notes';

  @override
  String get careActivityAvailableStatus => 'Available for planning';
}
