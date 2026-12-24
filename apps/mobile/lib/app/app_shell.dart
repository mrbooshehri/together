import "dart:async";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "application_state.dart";
import "../design_system/design_system.dart";
import "../l10n/app_localizations.dart";
import "app_destinations.dart";
import "shell_widgets.dart";
import "../features/today/today_page.dart";
import "../features/calendar_page.dart";
import "../domain/jalali_calendar.dart";
import "../features/care/care_page.dart";
import "../features/care/care_activities_page.dart";
import "../features/care/cycle_settings_page.dart";
import "../features/care/cycle_data_providers.dart";
import "../features/agenda/agenda_page.dart";
import "../features/agenda/agenda_data.dart";
import "../features/insights/insights_page.dart";
import "../features/insights/insights_reports_page.dart";
import "../features/insights/recorded_actions_page.dart";
import "../features/insights/personal_goals_page.dart";
import "../domain/recorded_actions.dart";
import "../features/ideas/saved_ideas_page.dart";
import "../features/messages/message_treasury_page.dart";
import "../features/scheduling/planning_overview_page.dart";
import "../features/scheduling/occasions_page.dart";
import "../features/scheduling/reminders_page.dart";
import "../features/scheduling/schedule_page.dart";
import "../features/space/your_space_page.dart";
import "../features/space/settings_pages.dart";
import "../features/space/data_management_page.dart";
import "../features/space/about_her_collection.dart";
import "../domain/value_types.dart";
import "../features/scheduling/scheduling_data_providers.dart";
import "../features/scheduling/reminder_notification_scheduler.dart";
import "../storage/database_providers.dart";

class TogetherAppShell extends ConsumerStatefulWidget {
  const TogetherAppShell({super.key});
  @override
  ConsumerState<TogetherAppShell> createState() => _TogetherAppShellState();
}

class _TogetherAppShellState extends ConsumerState<TogetherAppShell>
    with WidgetsBindingObserver {
  AppDestination selected = AppDestination.today;
  final navigators = {
    for (final d in AppDestination.values) d: GlobalKey<NavigatorState>(),
  };
  late final Map<AppDestination, NavigatorObserver> _destinationObservers = {
    for (final destination in AppDestination.values)
      destination: _DestinationStackObserver(
        () => _syncActiveRootDepth(destination),
      ),
  };
  final spaceNavigator = GlobalKey<NavigatorState>();
  final calendarPageKey = GlobalKey<CalendarPageState>();
  final planningOverviewKey = GlobalKey<PlanningOverviewPageState>();
  bool spaceVisible = false;
  bool _checkingReminderReconciliation = false;
  bool spaceInitialized = false;
  bool spaceInitializationPending = false;
  final List<VoidCallback> _afterSpaceInitialization = [];
  bool spaceReturnDirectly = false;
  int spaceDirectDepth = 0;
  bool modalOpen = false;
  bool nested = false;
  late ApplicationSessions sessions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_reconcileRemindersAfterResume());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_reconcileRemindersAfterResume());
    }
  }

  Future<void> _reconcileRemindersAfterResume() async {
    if (_checkingReminderReconciliation || !mounted) return;
    _checkingReminderReconciliation = true;
    try {
      final scheduler = ref.read(reminderNotificationSchedulerProvider);
      final lifecycleRequested = await scheduler
          .consumeLifecycleReconciliationRequest();
      if (!mounted) return;
      if (!lifecycleRequested && !ref.read(databasePersistenceGateProvider)) {
        return;
      }
      final application = ref.read(applicationSessionsProvider).sessions;
      final now = application.clock();
      final start = LocalDate(now.year, now.month, now.day);
      final key = (application, start, 30);
      ref.invalidate(reminderOccurrenceReconciliationProvider(key));
      await ref.read(reminderOccurrenceReconciliationProvider(key).future);
    } catch (_) {
      debugPrint('Reminder lifecycle reconciliation was unavailable.');
    } finally {
      _checkingReminderReconciliation = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void sessionChanged() =>
      ref.read(applicationSessionsProvider.notifier).refresh();

  void select(AppDestination destination) {
    if (selected == destination && !spaceVisible) return;
    setState(() {
      spaceVisible = false;
      selected = destination;
      nested = navigators[selected]!.currentState?.canPop() ?? false;
    });
  }

  void _syncActiveRootDepth(AppDestination changedDestination) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || changedDestination != selected) return;
      final next = navigators[selected]?.currentState?.canPop() ?? false;
      if (nested != next) setState(() => nested = next);
    });
  }

  Future<void> back() async {
    if (spaceVisible) {
      final space = spaceNavigator.currentState;
      if (spaceReturnDirectly && spaceDirectDepth <= 1) {
        if (space?.canPop() ?? false) space!.pop();
        setState(() {
          spaceVisible = false;
          spaceReturnDirectly = false;
          spaceDirectDepth = 0;
        });
        return;
      }
      if (space?.canPop() ?? false) {
        space!.pop();
        if (spaceReturnDirectly) spaceDirectDepth--;
      } else {
        setState(() => spaceVisible = false);
      }
      return;
    }
    final navigator = navigators[selected]!.currentState!;
    if (navigator.canPop()) {
      navigator.pop();
      setState(() => nested = navigator.canPop());
    } else if (selected != AppDestination.today) {
      setState(() {
        selected = AppDestination.today;
        nested = navigators[selected]!.currentState?.canPop() ?? false;
      });
    }
  }

  Future<void> showProfile() async => openYourSpace();

  void openYourSpace() {
    if (!spaceVisible) {
      setState(() => spaceVisible = true);
      _initializeSpaceAfterFrame();
    }
  }

  void _initializeSpaceAfterFrame([VoidCallback? afterRoot]) {
    if (spaceInitialized) {
      afterRoot?.call();
      return;
    }
    if (afterRoot != null) _afterSpaceInitialization.add(afterRoot);
    if (spaceInitializationPending) return;
    spaceInitializationPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      spaceInitializationPending = false;
      _pushSpaceRoot();
      for (final callback in List<VoidCallback>.of(_afterSpaceInitialization)) {
        callback();
      }
      _afterSpaceInitialization.clear();
    });
  }

  void _pushSpaceRoot() {
    spaceNavigator.currentState?.pushReplacement<void, void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/space'),
        builder: (_) => YourSpacePage(
          onBack: back,
          onAboutHer: openAboutHer,
          onMessages: openMessageTreasury,
          onIdeas: openSavedIdeas,
          onActivityLibrary: openActivityLibrary,
          onAvailability: openAvailability,
          onActivityHistory: openActionHistory,
          onSettings: openSettings,
        ),
      ),
    );
    spaceInitialized = true;
  }

  void _pushSpace(String name, WidgetBuilder builder) {
    if (!spaceInitialized) return;
    if (spaceReturnDirectly) spaceDirectDepth++;
    spaceNavigator.currentState?.push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: name),
        builder: builder,
      ),
    );
  }

  void openUnavailable(String title) => _pushContextPage(
    name: '/unavailable/${title.toLowerCase().replaceAll(' ', '-')}',
    builder: (_) => UnavailableDestinationPage(
      title: title,
      onBack: back,
      statusTitle: switch (title) {
        'Notifications' => 'Delivery is disabled.',
        'Calendar' => 'Calendar access remains optional and read-only.',
        'Data management' => 'Personal data storage is not enabled.',
        'About Together' => 'About Together.',
        _ => null,
      },
      description: switch (title) {
        'Notifications' => 'Reminder delivery is not scheduled. Together does not send notifications while encrypted persistence and delivery safeguards remain unverified.',
        'Calendar' => 'Calendar access is optional and read-only. Manage discovered sources from Calendar when device permission and a readable calendar are available.',
        'Data management' => 'Personal records are session-only and are cleared when the app process ends. Export, backup and restore are unavailable while secure persistence remains disabled. Cycle history has separate controls in Care settings.',
        'About Together' => 'Together is an offline-first personal app that helps you be a more thoughtful partner. It is AI-free, does not monitor your partner, and leaves messages and other real-world actions to you.',
        _ => null,
      },
      actionLabel: title == 'Calendar' ? 'Open Calendar' : null,
      onAction: title == 'Calendar'
          ? () => select(AppDestination.calendar)
          : null,
    ),
  );

  void openOccasions([DateTime? initialDate]) => _pushContextPage(
    name: '/calendar/occasions',
    builder: (_) => OccasionsPage(
      application: sessions,
      onBack: back,
      initialDate: initialDate,
    ),
  );

  void openSchedule(DateTime selectedDate, CalendarDateSystem dateSystem) =>
      _pushContextPage(
        name: '/calendar/schedule',
        builder: (_) => SchedulePage(
          selectedDate: selectedDate,
          dateSystem: dateSystem,
          onBack: back,
          onAddOccasion: (date) => openOccasions(date),
          onOccasions: () => openOccasions(),
          onReminders: openReminders,
          onAvailability: openAvailability,
          onCalendarSources: () => openCalendarSettings(),
        ),
      );

  void openReminders() => _pushContextPage(
    name: '/calendar/reminders',
    builder: (_) => RemindersPage(
      application: sessions,
      onBack: back,
      onOpenMessage: openMessageReminderOwner,
    ),
  );

  void openMessageReminderOwner(UuidV4 messageId) {
    final safe = MediaQuery.paddingOf(context);
    _pushContextPage(
      name: '/messages/treasury/reminder-owner',
      builder: (_) => MessageTreasuryPage(
        application: sessions,
        onBack: back,
        onProfile: showProfile,
        bottomPadding: safe.bottom + 24,
        initialMessageId: messageId,
      ),
    );
  }

  void openAboutHer() => _pushSpace(
    '/space/about-her',
    (_) => AboutHerPage(
      sessions: sessions,
      onBack: back,
      onOpenCategory: openAboutHerCategory,
    ),
  );

  void openAboutHerCategory(AboutHerCategory category) {
    _pushSpace(
      '/space/about-her/${category.code}',
      (_) => AboutHerCollectionPage(
        sessions: sessions,
        category: category,
        onBack: back,
        onProfile: showProfile,
        bottomPadding: MediaQuery.paddingOf(context).bottom + 24,
      ),
    );
  }

  void openAboutHerContextual() {
    if (spaceVisible) {
      openAboutHer();
      return;
    }
    spaceReturnDirectly = true;
    spaceDirectDepth = 0;
    setState(() => spaceVisible = true);
    _initializeSpaceAfterFrame(openAboutHer);
  }

  void openAvailability() => _pushContextPage(
    name: '/availability',
    builder: (_) => AvailabilityPage(
      application: sessions,
      onBack: back,
      onOpenPublicHolidays: openPublicHolidays,
    ),
  );

  void openPublicHolidays() => _pushContextPage(
    name: '/availability/public-holidays',
    builder: (_) => PublicHolidaysPage(onBack: back),
  );

  void openSettings() => _pushSpace(
    '/space/settings',
    (_) => SettingsPage(
      onBack: back,
      onAppearance: openAppearanceSettings,
      onCycleSettings: openCycleSettings,
      onPrivacySecurity: openPrivacySecuritySettings,
      onNotifications: openNotificationSettings,
      onCalendar: openCalendarSettings,
      onDataManagement: openDataManagement,
      onAboutTogether: openAboutTogether,
    ),
  );

  void openAppearanceSettings() => _pushSpace(
    '/space/settings/appearance',
    (_) => AppearanceSettingsPage(onBack: back),
  );

  void openPrivacySecuritySettings() => _pushSpace(
    '/space/settings/privacy-security',
    (_) => PrivacySecuritySettingsPage(onBack: back),
  );

  void openNotificationSettings() => _pushSpace(
    '/space/settings/notifications',
    (_) => NotificationsSettingsPage(onBack: back),
  );

  void openCalendarSettings() {
    final calendar = calendarPageKey.currentState;
    _pushContextPage(
      name: '/settings/calendar',
      builder: (_) => CalendarSettingsPage(
        onBack: back,
        dateSystem: ref.read(calendarDateSystemProvider),
        onDateSystemChanged: (system) {
          ref.read(calendarDateSystemProvider.notifier).setSystem(system);
          calendar?.setDateSystemFromSettings(system);
        },
        onCalendarSources: () => calendar?.openCalendarSources(),
      ),
    );
  }

  void openAboutTogether() => _pushSpace(
    '/space/settings/about-together',
    (_) => AboutTogetherSettingsPage(onBack: back),
  );

  void openCycleSettings() => _pushSpace(
    '/space/settings/cycle',
    (_) => CycleSettingsPage(
      session: sessions.care.cycle,
      commands: ref.read(cycleDataCommandsProvider(sessions.care)),
      onChange: sessionChanged,
    ),
  );

  void openDataManagement() => _pushSpace(
    '/space/settings/data-management',
    (_) => DataManagementPage(onBack: back),
  );

  void openPlanning() {
    select(AppDestination.plans);
  }

  Future<T?> sheet<T>(WidgetBuilder builder) async {
    if (modalOpen) return null;
    modalOpen = true;
    try {
      return await showTogetherModal<T>(context, builder);
    } finally {
      modalOpen = false;
    }
  }

  void openActivityLibrary() {
    _pushContextPage(
      name: "/activities/library",
      builder: (_) => CareActivitiesPage(
        session: sessions.care.activities,
        personalDataSession: sessions.care,
        presentation: ActivityLibraryPresentation.general,
        onProfile: showProfile,
        onBack: back,
      ),
    );
  }

  void openAgenda(DateTime date, AgendaSession? session) {
    final navigator = navigators[selected]!.currentState!;
    final bottom = MediaQuery.paddingOf(context).bottom;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AgendaPage(
          initialDate: date,
          session: session ?? sessions.agenda,
          onSessionChanged: sessionChanged,
          onBack: back,
          onProfile: showProfile,
          bottomPadding: bottom + 24,
        ),
      ),
    );
    setState(() => nested = true);
  }

  void _pushContextPage({
    required String name,
    required WidgetBuilder builder,
  }) {
    if (spaceVisible) {
      _pushSpace(name, builder);
      return;
    }
    final navigator = navigators[selected]!.currentState;
    navigator?.push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: name),
        builder: builder,
      ),
    );
    if (mounted) setState(() => nested = true);
  }

  void openActionCapture({RecordedAction? correction}) {
    unawaited(
      showTogetherModal<void>(
        context,
        (_) => RecordedActionCaptureSheet(
          application: sessions,
          correction: correction,
        ),
        isDismissible: false,
        enableDrag: false,
      ),
    );
  }

  void openActionHistory() {
    final safe = MediaQuery.paddingOf(context);
    _pushContextPage(
      name: '/actions/history',
      builder: (_) => RecordedActionsPage(
        application: sessions,
        onBack: back,
        onProfile: showProfile,
        onCapture: openActionCapture,
        onCorrect: (action) => openActionCapture(correction: action),
        bottomPadding: safe.bottom + 24,
      ),
    );
  }

  void openPersonalGoals() {
    final navigator = navigators[selected]!.currentState!;
    final safe = MediaQuery.paddingOf(context);
    navigator.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/goals'),
        builder: (_) => PersonalGoalsPage(
          application: sessions,
          onBack: back,
          onProfile: showProfile,
          bottomPadding: safe.bottom + 24,
        ),
      ),
    );
    setState(() => nested = true);
  }

  void openInsightsReports() {
    final safe = MediaQuery.paddingOf(context);
    _pushContextPage(
      name: '/insights/reports',
      builder: (_) => InsightsReportsPage(
        sessions: sessions,
        clock: sessions.clock,
        onBack: back,
        bottomPadding: safe.bottom + 24,
      ),
    );
  }

  void openSavedIdeas({bool returnToProfile = false}) {
    final safe = MediaQuery.paddingOf(context);
    Widget builder(BuildContext _) => SavedIdeasPage(
      application: sessions,
      onBack: back,
      onProfile: showProfile,
      bottomPadding: safe.bottom + 24,
    );
    _pushContextPage(name: '/ideas/saved', builder: builder);
  }

  void openMessageTreasury({bool returnToProfile = false}) {
    final safe = MediaQuery.paddingOf(context);
    Widget builder(BuildContext _) => MessageTreasuryPage(
      application: sessions,
      onBack: back,
      onProfile: showProfile,
      bottomPadding: safe.bottom + 24,
    );
    _pushContextPage(name: '/messages/treasury', builder: builder);
  }

  @override
  Widget build(BuildContext context) {
    final sessionSnapshot = ref.watch(applicationSessionsProvider);
    final dateSystem = ref.watch(calendarDateSystemProvider);
    sessions = sessionSnapshot.sessions;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final activeRootHasChildren =
        navigators[selected]?.currentState?.canPop() ?? nested;
    final showRootNavigation =
        !keyboard && !spaceVisible && !nested && !activeRootHasChildren;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: PopScope<Object?>(
        canPop: selected == AppDestination.today && !nested && !spaceVisible,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back();
        },
        child: Scaffold(
          body: Stack(
            children: [
              IndexedStack(
                index: selected.index,
                children: [
                  for (final destination in AppDestination.values)
                    TickerMode(
                      enabled: selected == destination,
                      child: Navigator(
                        key: navigators[destination],
                        observers: [_destinationObservers[destination]!],
                        onGenerateRoute: (_) => MaterialPageRoute<void>(
                          settings: RouteSettings(name: destination.path),
                          builder: (_) => destination == AppDestination.today
                              ? TodayPage(
                                  onProfile: showProfile,
                                  bottomPadding:
                                      TogetherNavigationDock.scrollClearance(
                                        context,
                                      ),
                                  onAgenda: openAgenda,
                                  agendaSession: sessions.demoSettings.agenda
                                      ? sessions.agenda
                                      : null,
                                  sessions: sessions,
                                  onSessionChanged: sessionChanged,
                                  onHistory: openActionHistory,
                                  demoSettings: sessions.demoSettings,
                                  clock: sessions.clock,
                                  onCalendar: () =>
                                      select(AppDestination.calendar),
                                  onInsights: () =>
                                      select(AppDestination.insights),
                                  onPlanning: openPlanning,
                                  onLogAction: openActionCapture,
                                )
                              : destination == AppDestination.calendar
                              ? CalendarPage(
                                  key: calendarPageKey,
                                  onAgenda: openAgenda,
                                  onSchedule: openSchedule,
                                  initialDateSystem: dateSystem,
                                  onGlobalDateSystemChanged: (system) => ref
                                      .read(calendarDateSystemProvider.notifier)
                                      .setSystem(system),
                                  onProfile: showProfile,
                                  bottomPadding:
                                      TogetherNavigationDock.scrollClearance(
                                        context,
                                      ),
                                  clock: sessions.clock,
                                  demoSettings: sessions.demoSettings,
                                  sessions: sessions,
                                )
                              : destination == AppDestination.care
                              ? CarePage(
                                  onProfile: showProfile,
                                  onAboutHer: openAboutHerContextual,
                                  onOpenReminders: openReminders,
                                  bottomPadding:
                                      TogetherNavigationDock.scrollClearance(
                                        context,
                                      ),
                                  clock: sessions.clock,
                                  sessions: sessions.care,
                                  onSessionChanged: sessionChanged,
                                )
                              : destination == AppDestination.plans
                              ? PlanningOverviewPage(
                                  key: planningOverviewKey,
                                  application: sessions,
                                  onBack: back,
                                  onProfile: showProfile,
                                  bottomPadding:
                                      TogetherNavigationDock.scrollClearance(
                                        context,
                                      ),
                                )
                              : destination == AppDestination.insights
                              ? InsightsPage(
                                  onProfile: showProfile,
                                  bottomPadding:
                                      TogetherNavigationDock.scrollClearance(
                                        context,
                                      ),
                                  clock: sessions.clock,
                                  demoFixture: sessions.insightsDemo,
                                  goalSession: sessions.goals,
                                  sessions: sessions,
                                  onManageGoals: openPersonalGoals,
                                  onOpenHistory: openActionHistory,
                                  onOpenReports: openInsightsReports,
                                )
                              : DestinationPage(
                                  destination: destination,
                                  onProfile: showProfile,
                                  bottomPadding: 24,
                                ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned.fill(
                key: const ValueKey('space-navigator-layer'),
                child: Offstage(
                  offstage: !spaceVisible,
                  child: Navigator(
                    key: spaceNavigator,
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      settings: const RouteSettings(name: '/space-placeholder'),
                      builder: (_) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
              if (showRootNavigation)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: TogetherNavigationDock(
                      selected: selected,
                      onSelect: select,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _DestinationStackObserver extends NavigatorObserver {
  _DestinationStackObserver(this.onChange);

  final VoidCallback onChange;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChange();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChange();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    onChange();
  }
}

class DestinationPage extends StatelessWidget {
  const DestinationPage({
    super.key,
    required this.destination,
    required this.onProfile,
    required this.bottomPadding,
  });

  final AppDestination destination;
  final VoidCallback onProfile;
  final double bottomPadding;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: PageStorageKey(destination.path),
          padding: EdgeInsetsDirectional.fromSTEB(24, 12, 24, bottomPadding),
          children: [
            TogetherShellHeader(onProfile: onProfile),
            const SizedBox(height: 32),
            Text(
              destination.title(s),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              destination.description(s),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            TogetherCard(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.placeholderTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(s.placeholderDescription),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.onProfile,
    required this.onBack,
  });
  final String title;
  final VoidCallback onProfile, onBack;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom +
                (MediaQuery.textScalerOf(context).scale(10) > 14 ? 168 : 112),
          ),
          children: [
            TogetherShellHeader(onProfile: onProfile),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
                label: Text(s.back),
              ),
            ),
            Text(title, style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 32),
            TogetherCard(
              child: SizedBox(
                width: double.infinity,
                child: Text(s.placeholderDescription),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileSheet extends ConsumerWidget {
  const ProfileSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final mode = ref.watch(appearanceControllerProvider);
    return TogetherSheetFrame(
      title: s.profileTitle,
      description: s.profileDescription,
      bottomPadding: 16,
      children: [
        TogetherActionRow(
          title: s.preferences,
          icon: Icons.tune_rounded,
          onTap: () => Navigator.pop(context, ProfileDestination.preferences),
        ),
        const Padding(
          padding: EdgeInsetsDirectional.only(top: 16, bottom: 4),
          child: Text('Your Library'),
        ),
        TogetherActionRow(
          title: 'Message Treasury',
          icon: Icons.mail_outline_rounded,
          onTap: () =>
              Navigator.pop(context, ProfileDestination.messageTreasury),
        ),
        TogetherActionRow(
          title: s.giftIdeas,
          icon: Icons.card_giftcard_rounded,
          onTap: () => Navigator.pop(context, ProfileDestination.giftIdeas),
        ),
        TogetherActionRow(
          title: s.activityLibrary,
          icon: Icons.auto_stories_outlined,
          onTap: () =>
              Navigator.pop(context, ProfileDestination.activityLibrary),
        ),
        TogetherActionRow(
          title: s.history,
          icon: Icons.history_rounded,
          onTap: () => Navigator.pop(context, ProfileDestination.history),
        ),
        TogetherActionRow(
          title: s.workingHours,
          icon: Icons.schedule_rounded,
          onTap: () => Navigator.pop(context, ProfileDestination.workingHours),
        ),
        TogetherActionRow(
          title: s.settingsPrivacy,
          icon: Icons.shield_outlined,
          onTap: () =>
              Navigator.pop(context, ProfileDestination.settingsPrivacy),
        ),
        const SizedBox(height: 24),
        Text(s.appearance, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TogetherSegmentedControl<ThemeMode>(
          semanticLabel: s.appearance,
          selected: mode,
          segments: [
            TogetherSegmentOption(
              value: ThemeMode.system,
              label: s.appearanceSystem,
            ),
            TogetherSegmentOption(
              value: ThemeMode.light,
              label: s.appearanceLight,
            ),
            TogetherSegmentOption(
              value: ThemeMode.dark,
              label: s.appearanceDark,
            ),
          ],
          onSelected: (value) =>
              ref.read(appearanceControllerProvider.notifier).setMode(value),
        ),
      ],
    );
  }
}
