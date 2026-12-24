import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get appName;

  /// No description provided for @initializationStatus.
  ///
  /// In en, this message translates to:
  /// **'Temporary initialization scaffold'**
  String get initializationStatus;

  /// No description provided for @showcaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Development only'**
  String get showcaseLabel;

  /// No description provided for @showcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get showcaseTitle;

  /// No description provided for @showcaseColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get showcaseColors;

  /// No description provided for @showcaseTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get showcaseTypography;

  /// No description provided for @showcaseComponents.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get showcaseComponents;

  /// No description provided for @showcaseSpacing.
  ///
  /// In en, this message translates to:
  /// **'Spacing'**
  String get showcaseSpacing;

  /// No description provided for @showcasePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get showcasePreview;

  /// No description provided for @showcaseLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch to light theme'**
  String get showcaseLightTheme;

  /// No description provided for @showcaseDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark theme'**
  String get showcaseDarkTheme;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get navPlans;

  /// No description provided for @navCare.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get navCare;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today.'**
  String get todayTitle;

  /// No description provided for @todayDescription.
  ///
  /// In en, this message translates to:
  /// **'Make the little things count.'**
  String get todayDescription;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar.'**
  String get calendarTitle;

  /// No description provided for @calendarDescription.
  ///
  /// In en, this message translates to:
  /// **'Make time for what matters.'**
  String get calendarDescription;

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans.'**
  String get plansTitle;

  /// No description provided for @plansDescription.
  ///
  /// In en, this message translates to:
  /// **'Make room for what matters.'**
  String get plansDescription;

  /// No description provided for @careTitle.
  ///
  /// In en, this message translates to:
  /// **'Care.'**
  String get careTitle;

  /// No description provided for @careDescription.
  ///
  /// In en, this message translates to:
  /// **'Thoughtfulness in the little details.'**
  String get careDescription;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights.'**
  String get insightsTitle;

  /// No description provided for @insightsDescription.
  ///
  /// In en, this message translates to:
  /// **'Notice the little things you do.'**
  String get insightsDescription;

  /// No description provided for @placeholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming later'**
  String get placeholderTitle;

  /// No description provided for @placeholderDescription.
  ///
  /// In en, this message translates to:
  /// **'This feature is awaiting design and implementation.'**
  String get placeholderDescription;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile and settings'**
  String get profileSettings;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @quickTitle.
  ///
  /// In en, this message translates to:
  /// **'A little something.'**
  String get quickTitle;

  /// No description provided for @quickDescription.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get quickDescription;

  /// No description provided for @logGesture.
  ///
  /// In en, this message translates to:
  /// **'Log an action'**
  String get logGesture;

  /// No description provided for @logGestureDescription.
  ///
  /// In en, this message translates to:
  /// **'Record something you already did.'**
  String get logGestureDescription;

  /// No description provided for @createReminder.
  ///
  /// In en, this message translates to:
  /// **'Create a reminder'**
  String get createReminder;

  /// No description provided for @createReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Save a reminder for later; notification delivery is not scheduled.'**
  String get createReminderDescription;

  /// No description provided for @planMoment.
  ///
  /// In en, this message translates to:
  /// **'Plan a moment'**
  String get planMoment;

  /// No description provided for @planMomentDescription.
  ///
  /// In en, this message translates to:
  /// **'Arrange something special.'**
  String get planMomentDescription;

  /// No description provided for @saveIdea.
  ///
  /// In en, this message translates to:
  /// **'Save an idea'**
  String get saveIdea;

  /// No description provided for @saveIdeaDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep a gift or activity idea.'**
  String get saveIdeaDescription;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your space.'**
  String get profileTitle;

  /// No description provided for @profileDescription.
  ///
  /// In en, this message translates to:
  /// **'Make Together yours.'**
  String get profileDescription;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @giftIdeas.
  ///
  /// In en, this message translates to:
  /// **'Gift ideas'**
  String get giftIdeas;

  /// No description provided for @activityLibrary.
  ///
  /// In en, this message translates to:
  /// **'Activity library'**
  String get activityLibrary;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHours;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Settings & privacy'**
  String get settingsPrivacy;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Number of events in a calendar month
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String calendarEventCount(int count);

  /// No description provided for @calendarAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get calendarAllDay;

  /// No description provided for @calendarDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get calendarDone;

  /// No description provided for @calendarNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events.'**
  String get calendarNoUpcoming;

  /// No description provided for @calendarViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all →'**
  String get calendarViewAll;

  /// No description provided for @calendarShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get calendarShowLess;

  /// No description provided for @calendarLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get calendarLocation;

  /// No description provided for @calendarReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get calendarReminder;

  /// No description provided for @calendarSource.
  ///
  /// In en, this message translates to:
  /// **'Calendar source'**
  String get calendarSource;

  /// No description provided for @calendarNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get calendarNotes;

  /// No description provided for @careActivitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Care activities.'**
  String get careActivitiesTitle;

  /// No description provided for @careActivitiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Small things that make a difference.'**
  String get careActivitiesDescription;

  /// No description provided for @generalActivityLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity library.'**
  String get generalActivityLibraryTitle;

  /// No description provided for @generalActivityLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Little ways to make her feel loved.'**
  String get generalActivityLibrarySubtitle;

  /// No description provided for @generalActivityLibrarySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your activity library.'**
  String get generalActivityLibrarySummaryTitle;

  /// No description provided for @generalActivityAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an activity.'**
  String get generalActivityAddTitle;

  /// No description provided for @generalActivityEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit activity.'**
  String get generalActivityEditTitle;

  /// No description provided for @generalActivityCategoryCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get generalActivityCategoryCommunication;

  /// No description provided for @generalActivityCategoryRomance.
  ///
  /// In en, this message translates to:
  /// **'Romance'**
  String get generalActivityCategoryRomance;

  /// No description provided for @generalActivityCategoryQualityTime.
  ///
  /// In en, this message translates to:
  /// **'Quality time'**
  String get generalActivityCategoryQualityTime;

  /// No description provided for @generalActivityCategoryCare.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get generalActivityCategoryCare;

  /// No description provided for @generalActivityCategorySurprises.
  ///
  /// In en, this message translates to:
  /// **'Surprises'**
  String get generalActivityCategorySurprises;

  /// No description provided for @generalActivityCategoryOccasionPreparation.
  ///
  /// In en, this message translates to:
  /// **'Occasion preparation'**
  String get generalActivityCategoryOccasionPreparation;

  /// No description provided for @generalActivityCareCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Care category (optional)'**
  String get generalActivityCareCategoryLabel;

  /// No description provided for @generalActivityCareCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a care type'**
  String get generalActivityCareCategoryHint;

  /// No description provided for @generalActivityCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a general activity category.'**
  String get generalActivityCategoryRequired;

  /// No description provided for @generalActivityUnclassified.
  ///
  /// In en, this message translates to:
  /// **'Unclassified'**
  String get generalActivityUnclassified;

  /// No description provided for @generalActivityPlanningDescription.
  ///
  /// In en, this message translates to:
  /// **'Include this activity in future planning suggestions.'**
  String get generalActivityPlanningDescription;

  /// No description provided for @generalActivityDeleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove {activityName} from your activity library. This can\'t be undone.'**
  String generalActivityDeleteDescription(String activityName);

  /// No description provided for @careLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your care library.'**
  String get careLibraryTitle;

  /// No description provided for @careLibraryHeadline.
  ///
  /// In en, this message translates to:
  /// **'Care in action.'**
  String get careLibraryHeadline;

  /// No description provided for @careLibraryDescription.
  ///
  /// In en, this message translates to:
  /// **'Make thoughtfulness a part of everyday life.'**
  String get careLibraryDescription;

  /// No description provided for @careLibrarySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved activities'**
  String get careLibrarySaved;

  /// No description provided for @careLibraryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available for planning'**
  String get careLibraryAvailable;

  /// No description provided for @careActivityOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Care activities'**
  String get careActivityOverviewTitle;

  /// No description provided for @careActivityOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your collection of thoughtful gestures.'**
  String get careActivityOverviewSubtitle;

  /// No description provided for @careActivityOverviewPopulatedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Care in action.'**
  String get careActivityOverviewPopulatedHeadline;

  /// No description provided for @careActivityOverviewPopulatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep thoughtful gestures ready for the right moment.'**
  String get careActivityOverviewPopulatedDescription;

  /// No description provided for @careActivityOverviewEmptyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Start with a little thing.'**
  String get careActivityOverviewEmptyHeadline;

  /// No description provided for @careActivityOverviewEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Save simple gestures that you know she appreciates.'**
  String get careActivityOverviewEmptyDescription;

  /// No description provided for @careActivityOverviewPausedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Care at your own pace.'**
  String get careActivityOverviewPausedHeadline;

  /// No description provided for @careActivityOverviewPausedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your saved activities are paused. Resume them whenever you want.'**
  String get careActivityOverviewPausedDescription;

  /// No description provided for @careActivityOverviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved activities'**
  String get careActivityOverviewSaved;

  /// No description provided for @careActivityOverviewAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available for planning'**
  String get careActivityOverviewAvailable;

  /// No description provided for @careActivityOverviewView.
  ///
  /// In en, this message translates to:
  /// **'View care activities'**
  String get careActivityOverviewView;

  /// No description provided for @careActivityOverviewBuild.
  ///
  /// In en, this message translates to:
  /// **'Build your care library'**
  String get careActivityOverviewBuild;

  /// No description provided for @careActivitiesSection.
  ///
  /// In en, this message translates to:
  /// **'The little things.'**
  String get careActivitiesSection;

  /// No description provided for @careActivitiesLink.
  ///
  /// In en, this message translates to:
  /// **'Care activities'**
  String get careActivitiesLink;

  /// No description provided for @careActivitiesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get careActivitiesAdd;

  /// No description provided for @careActivitiesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get careActivitiesAll;

  /// No description provided for @careActivityComfort.
  ///
  /// In en, this message translates to:
  /// **'Comfort'**
  String get careActivityComfort;

  /// No description provided for @careActivityPracticalHelp.
  ///
  /// In en, this message translates to:
  /// **'Practical help'**
  String get careActivityPracticalHelp;

  /// No description provided for @careActivityPreparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get careActivityPreparation;

  /// No description provided for @careActivityQualityTime.
  ///
  /// In en, this message translates to:
  /// **'Quality time'**
  String get careActivityQualityTime;

  /// No description provided for @careActivityPersonalGestures.
  ///
  /// In en, this message translates to:
  /// **'Personal gestures'**
  String get careActivityPersonalGestures;

  /// No description provided for @careActivitiesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet.'**
  String get careActivitiesEmptyTitle;

  /// No description provided for @careActivitiesEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Start with a simple gesture that you know she appreciates.'**
  String get careActivitiesEmptyDescription;

  /// No description provided for @careActivitiesAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first activity'**
  String get careActivitiesAddFirst;

  /// No description provided for @careActivitiesFilteredEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities in this category yet.'**
  String get careActivitiesFilteredEmpty;

  /// No description provided for @careActivitiesFilteredEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Try another category or view all activities.'**
  String get careActivitiesFilteredEmptyDescription;

  /// No description provided for @careActivitiesViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all activities'**
  String get careActivitiesViewAll;

  /// No description provided for @careActivityAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get careActivityAvailable;

  /// No description provided for @careActivityPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get careActivityPaused;

  /// No description provided for @careActivityContextAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get careActivityContextAnyTime;

  /// No description provided for @careActivityContextEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday care'**
  String get careActivityContextEveryday;

  /// No description provided for @careActivityContextPreparation.
  ///
  /// In en, this message translates to:
  /// **'Period preparation'**
  String get careActivityContextPreparation;

  /// No description provided for @careActivityContextRecordedPeriod.
  ///
  /// In en, this message translates to:
  /// **'During a recorded period'**
  String get careActivityContextRecordedPeriod;

  /// No description provided for @careActivityDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String careActivityDuration(int minutes);

  /// No description provided for @careActivityManagementLater.
  ///
  /// In en, this message translates to:
  /// **'Activity management is coming later.'**
  String get careActivityManagementLater;

  /// No description provided for @careActivityAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a care activity.'**
  String get careActivityAddTitle;

  /// No description provided for @careActivityAddSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a thoughtful gesture for another day.'**
  String get careActivityAddSubtitle;

  /// No description provided for @careActivityEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit care activity.'**
  String get careActivityEditTitle;

  /// No description provided for @careActivityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity name'**
  String get careActivityNameLabel;

  /// No description provided for @careActivityNameHint.
  ///
  /// In en, this message translates to:
  /// **'Give this activity a name'**
  String get careActivityNameHint;

  /// No description provided for @careActivityNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an activity name.'**
  String get careActivityNameRequired;

  /// No description provided for @careActivityCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'General category'**
  String get careActivityCategoryLabel;

  /// No description provided for @careActivityContextLabel.
  ///
  /// In en, this message translates to:
  /// **'Relevant situations'**
  String get careActivityContextLabel;

  /// No description provided for @careActivityContextDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose when this activity is relevant.'**
  String get careActivityContextDescription;

  /// No description provided for @careActivityDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration (optional)'**
  String get careActivityDurationLabel;

  /// No description provided for @careActivityDurationHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get careActivityDurationHint;

  /// No description provided for @careActivityDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole number of minutes.'**
  String get careActivityDurationInvalid;

  /// No description provided for @careActivityNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal notes (optional)'**
  String get careActivityNotesLabel;

  /// No description provided for @careActivityNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add a detail to remember'**
  String get careActivityNotesHint;

  /// No description provided for @careActivityPreparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Requires preparation'**
  String get careActivityPreparationTitle;

  /// No description provided for @careActivityPreparationDescription.
  ///
  /// In en, this message translates to:
  /// **'Include a note about what to prepare.'**
  String get careActivityPreparationDescription;

  /// No description provided for @careActivityPreparationNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Preparation notes'**
  String get careActivityPreparationNotesLabel;

  /// No description provided for @careActivityPreparationNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What should be ready?'**
  String get careActivityPreparationNotesHint;

  /// No description provided for @careActivityPlanningTitle.
  ///
  /// In en, this message translates to:
  /// **'Available for planning'**
  String get careActivityPlanningTitle;

  /// No description provided for @careActivityPlanningDescription.
  ///
  /// In en, this message translates to:
  /// **'Include this gesture in future care suggestions.'**
  String get careActivityPlanningDescription;

  /// No description provided for @careActivitySave.
  ///
  /// In en, this message translates to:
  /// **'Save activity'**
  String get careActivitySave;

  /// No description provided for @careActivityEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get careActivityEdit;

  /// No description provided for @careActivitySaveError.
  ///
  /// In en, this message translates to:
  /// **'This activity could not be saved. Try again.'**
  String get careActivitySaveError;

  /// No description provided for @careActivityDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get careActivityDiscardTitle;

  /// No description provided for @careActivityDiscardDescription.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get careActivityDiscardDescription;

  /// No description provided for @careActivityKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get careActivityKeepEditing;

  /// No description provided for @careActivityDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get careActivityDiscard;

  /// No description provided for @careActivityCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get careActivityCancel;

  /// No description provided for @careActivityDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate activity'**
  String get careActivityDuplicate;

  /// No description provided for @careActivityPause.
  ///
  /// In en, this message translates to:
  /// **'Pause activity'**
  String get careActivityPause;

  /// No description provided for @careActivityResume.
  ///
  /// In en, this message translates to:
  /// **'Resume activity'**
  String get careActivityResume;

  /// No description provided for @careActivityDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete activity'**
  String get careActivityDelete;

  /// No description provided for @careActivityDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this activity?'**
  String get careActivityDeleteTitle;

  /// No description provided for @careActivityDeleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove {activityName} from your care library. This can\'t be undone.'**
  String careActivityDeleteDescription(String activityName);

  /// No description provided for @careActivityNoPreparation.
  ///
  /// In en, this message translates to:
  /// **'No preparation needed'**
  String get careActivityNoPreparation;

  /// No description provided for @careActivityPreparationStatus.
  ///
  /// In en, this message translates to:
  /// **'Preparation status'**
  String get careActivityPreparationStatus;

  /// No description provided for @careActivityPersonalNotes.
  ///
  /// In en, this message translates to:
  /// **'Personal notes'**
  String get careActivityPersonalNotes;

  /// No description provided for @careActivityPreparationNotes.
  ///
  /// In en, this message translates to:
  /// **'Preparation notes'**
  String get careActivityPreparationNotes;

  /// No description provided for @careActivityAvailableStatus.
  ///
  /// In en, this message translates to:
  /// **'Available for planning'**
  String get careActivityAvailableStatus;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
