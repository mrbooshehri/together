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
import "../features/care/care_page.dart";
import "../features/care/care_activities_page.dart";
import "../features/agenda/agenda_page.dart";
import "../features/agenda/agenda_data.dart";
import "../features/insights/insights_page.dart";
import "../features/insights/insights_reports_page.dart";
import "../features/insights/recorded_actions_page.dart";
import "../features/insights/personal_goals_page.dart";
import "../domain/recorded_actions.dart";
import "../domain/planning_models.dart";
import "../features/ideas/saved_ideas_page.dart";
import "../features/ideas/saved_idea_form_sheet.dart";
import "../features/messages/message_treasury_page.dart";
import "../features/messages/message_treasury_editor_sheet.dart";
import "../features/scheduling/planning_overview_page.dart";
import "../features/scheduling/occasions_page.dart";
import "../features/scheduling/reminders_page.dart";
import "../features/scheduling/special_plan_editor_page.dart";
import "../features/space/your_space_page.dart";
import "../features/space/data_management_page.dart";
import "../features/space/about_her_collection.dart";
import "../features/care/care_personal_data_providers.dart";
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
  final planningNavigator = GlobalKey<NavigatorState>();
  final spaceNavigator = GlobalKey<NavigatorState>();
  final planningOverviewKey = GlobalKey<PlanningOverviewPageState>();
  bool planningVisible = false;
  bool planningInitialized = false;
  bool spaceVisible = false;
  bool _checkingReminderReconciliation = false;
  bool spaceInitialized = false;
  bool spaceInitializationPending = false;
  final List<VoidCallback> _afterSpaceInitialization = [];
  bool spaceFromPlanning = false;
  bool spaceReturnDirectly = false;
  int spaceDirectDepth = 0;
  bool planningEditorVisible = false;
  late final _PlanningEditorObserver _planningEditorObserver;
  bool modalOpen = false;
  bool nested = false;
  late ApplicationSessions sessions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_reconcileRemindersAfterResume());
    _planningEditorObserver = _PlanningEditorObserver((visible) {
      if (mounted && planningEditorVisible != visible) {
        setState(() => planningEditorVisible = visible);
      }
    });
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
    if (selected == destination && !spaceVisible && !planningVisible) return;
    setState(() {
      spaceVisible = false;
      planningVisible = false;
      selected = destination;
      nested = navigators[selected]!.currentState?.canPop() ?? false;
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
        setState(() {
          spaceVisible = false;
          planningVisible = spaceFromPlanning;
        });
      }
      return;
    }
    if (planningVisible) {
      final planning = planningNavigator.currentState;
      if (planning?.canPop() ?? false) {
        planning!.pop();
      } else {
        setState(() {
          planningVisible = false;
          selected = AppDestination.today;
          nested = navigators[selected]!.currentState?.canPop() ?? false;
        });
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
      spaceFromPlanning = planningVisible;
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

  void openOccasions() => _pushContextPage(
    name: '/calendar/occasions',
    builder: (_) => OccasionsPage(application: sessions, onBack: back),
  );

  void openReminders() => _pushContextPage(
    name: '/calendar/reminders',
    builder: (_) => RemindersPage(application: sessions, onBack: back),
  );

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
        bottomPadding:
            MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
      ),
    );
  }

  void openAboutHerContextual() {
    if (spaceVisible) {
      openAboutHer();
      return;
    }
    spaceFromPlanning = planningVisible;
    spaceReturnDirectly = true;
    spaceDirectDepth = 0;
    setState(() => spaceVisible = true);
    _initializeSpaceAfterFrame(openAboutHer);
  }

  void openAvailability() => _pushSpace(
    '/space/availability',
    (_) => AvailabilityPage(application: sessions, onBack: back),
  );

  void openSettings() => _pushSpace(
    '/space/settings',
    (_) => SettingsPage(
      onBack: back,
      onUnavailable: openUnavailable,
      onDataManagement: openDataManagement,
    ),
  );

  void openDataManagement() => _pushSpace(
    '/space/settings/data-management',
    (_) => DataManagementPage(onBack: back),
  );

  void openPlanning() {
    final planning = planningNavigator.currentState;
    if (!planningInitialized && planning != null) {
      planning.pushReplacement<void, void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/planning'),
          builder: (_) => PlanningOverviewPage(
            key: planningOverviewKey,
            application: sessions,
            onBack: back,
            onProfile: showProfile,
            bottomPadding:
                MediaQuery.paddingOf(context).bottom +
                ShellTokens.dockHeight +
                48,
          ),
        ),
      );
      planningInitialized = true;
    }
    setState(() {
      spaceVisible = false;
      planningVisible = true;
    });
  }

  Future<void> openPlanTypeSelection({
    bool returnToOriginOnCancel = false,
  }) async {
    final originTab = selected;
    final originPlanning = planningVisible;
    final originSpace = spaceVisible;
    final plan = await showPlanCreationFlow(
      context,
      sessions,
      onSpecialPlanSelected: () async {
        openPlanning();
        await WidgetsBinding.instance.endOfFrame;
        return planningNavigator.currentState?.push<MomentPlan>(
              MaterialPageRoute<MomentPlan>(
                settings: const RouteSettings(name: '/planning/special/new'),
                builder: (_) => SpecialPlanEditorPage(
                  application: sessions,
                  onBack: back,
                  onProfile: showProfile,
                ),
              ),
            ) ??
            Future<MomentPlan?>.value();
      },
    );
    if (!mounted) return;
    if (plan == null) {
      if (returnToOriginOnCancel) {
        setState(() {
          selected = originTab;
          planningVisible = originPlanning;
          spaceVisible = originSpace;
        });
      }
      return;
    }
    openPlanning();
    await WidgetsBinding.instance.endOfFrame;
    planningOverviewKey.currentState?.revealCreatedPlan(plan);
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

  void openPlaceholder(String title) => _pushContextPage(
    name: '/placeholder/$title',
    builder: (_) =>
        PlaceholderPage(title: title, onProfile: showProfile, onBack: back),
  );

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
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AgendaPage(
          initialDate: date,
          session: session ?? sessions.agenda,
          onSessionChanged: sessionChanged,
          onBack: back,
          onProfile: showProfile,
          bottomPadding: bottom + (scaled ? 120 : ShellTokens.dockHeight) + 48,
        ),
      ),
    );
    setState(() => nested = true);
  }

  Future<void> showQuickActions() async {
    final closed = Completer<void>();
    final result = await sheet<QuickAction>(
      (context) => QuickActionsSheet(
        onSelected: (_) {
          if (!closed.isCompleted) closed.complete();
        },
      ),
    );
    if (!mounted || result == null) return;
    await closed.future;
    if (mounted) _handleQuickAction(result);
  }

  void _handleQuickAction(QuickAction result) {
    if (!mounted) return;
    final s = AppLocalizations.of(context)!;
    if (result == QuickAction.logGesture) {
      openActionCapture();
      return;
    }
    if (result == QuickAction.writeMessage) {
      unawaited(
        showTogetherModal<void>(
          context,
          (_) => MessageTreasuryEditorSheet(application: sessions),
          isDismissible: false,
          enableDrag: false,
        ),
      );
      return;
    }
    if (result == QuickAction.saveIdea) {
      unawaited(_openSaveIdea());
      return;
    }
    if (result == QuickAction.rememberSomething) {
      unawaited(_openRememberSomething());
      return;
    }
    if (result == QuickAction.addOccasion) {
      openOccasions();
      return;
    }
    if (result == QuickAction.createReminder) {
      openReminders();
      return;
    }
    if (result == QuickAction.planMoment) {
      unawaited(openPlanTypeSelection(returnToOriginOnCancel: true));
      return;
    }
    openPlaceholder(switch (result) {
      QuickAction.logGesture => s.logGesture,
      QuickAction.createReminder => s.createReminder,
      QuickAction.planMoment => s.planMoment,
      QuickAction.saveIdea => s.saveIdea,
      QuickAction.writeMessage => 'Write a message',
      QuickAction.rememberSomething => 'Remember something',
      QuickAction.addOccasion => 'Add an occasion',
    });
  }

  Future<void> _openSaveIdea() async {
    final saved = await sheet<bool>(
      (_) => SavedIdeaFormSheet(application: sessions),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(const SnackBar(content: Text('Idea saved')));
    }
  }

  Future<void> _openRememberSomething() async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => AboutHerPreferenceEditorSheet(
        category: AboutHerCategory.interests,
        now: sessions.clock(),
        onSave: (value) async {
          await ref
              .read(carePersonalDataCommandsProvider(sessions.care))
              .savePreference(value, isNew: true);
          ref.read(applicationSessionsProvider.notifier).refresh();
        },
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Detail saved in About her')),
      );
    }
  }

  void _pushContextPage({
    required String name,
    required WidgetBuilder builder,
  }) {
    if (spaceVisible) {
      _pushSpace(name, builder);
      return;
    }
    final navigator = planningVisible
        ? planningNavigator.currentState
        : navigators[selected]!.currentState;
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
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    _pushContextPage(
      name: '/actions/history',
      builder: (_) => RecordedActionsPage(
        application: sessions,
        onBack: back,
        onProfile: showProfile,
        onCapture: openActionCapture,
        onCorrect: (action) => openActionCapture(correction: action),
        bottomPadding:
            safe.bottom + (scaled ? 120 : ShellTokens.dockHeight) + 48,
      ),
    );
  }

  void openPersonalGoals() {
    final navigator = navigators[selected]!.currentState!;
    final safe = MediaQuery.paddingOf(context);
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    navigator.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/goals'),
        builder: (_) => PersonalGoalsPage(
          application: sessions,
          onBack: back,
          onProfile: showProfile,
          bottomPadding:
              safe.bottom + (scaled ? 120 : ShellTokens.dockHeight) + 48,
        ),
      ),
    );
    setState(() => nested = true);
  }

  void openInsightsReports() {
    final safe = MediaQuery.paddingOf(context);
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    _pushContextPage(
      name: '/insights/reports',
      builder: (_) => InsightsReportsPage(
        sessions: sessions,
        clock: sessions.clock,
        onBack: back,
        bottomPadding:
            safe.bottom + (scaled ? 120 : ShellTokens.dockHeight) + 48,
      ),
    );
  }

  void openSavedIdeas({bool returnToProfile = false}) {
    final safe = MediaQuery.paddingOf(context);
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    Widget builder(BuildContext _) => SavedIdeasPage(
      application: sessions,
      onBack: back,
      onProfile: showProfile,
      bottomPadding: safe.bottom + (scaled ? 120 : ShellTokens.dockHeight) + 48,
    );
    _pushContextPage(name: '/ideas/saved', builder: builder);
  }

  void openMessageTreasury({bool returnToProfile = false}) {
    final safe = MediaQuery.paddingOf(context);
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    Widget builder(BuildContext _) => MessageTreasuryPage(
      application: sessions,
      onBack: back,
      onProfile: showProfile,
      bottomPadding: safe.bottom + (scaled ? 120 : ShellTokens.dockHeight) + 48,
    );
    _pushContextPage(name: '/messages/treasury', builder: builder);
  }

  @override
  Widget build(BuildContext context) {
    final sessionSnapshot = ref.watch(applicationSessionsProvider);
    sessions = sessionSnapshot.sessions;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scaled = MediaQuery.textScalerOf(context).scale(10) > 14;
    final dockHeight = scaled ? 120.0 : ShellTokens.dockHeight;
    final safePadding = MediaQuery.paddingOf(context);
    final bottom = safePadding.bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: PopScope<Object?>(
        canPop:
            selected == AppDestination.today &&
            !nested &&
            !planningVisible &&
            !spaceVisible,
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
                        onGenerateRoute: (_) => MaterialPageRoute<void>(
                          settings: RouteSettings(name: destination.path),
                          builder: (_) => destination == AppDestination.today
                              ? TodayPage(
                                  onProfile: showProfile,
                                  bottomPadding: bottom + dockHeight + 48,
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
                                )
                              : destination == AppDestination.calendar
                              ? CalendarPage(
                                  onAgenda: openAgenda,
                                  onOpenOccasions: () => openOccasions(),
                                  onOpenReminders: () => openReminders(),
                                  onProfile: showProfile,
                                  bottomPadding: bottom + dockHeight + 48,
                                  clock: sessions.clock,
                                  demoSettings: sessions.demoSettings,
                                  sessions: sessions,
                                )
                              : destination == AppDestination.care
                              ? CarePage(
                                  onProfile: showProfile,
                                  onAboutHer: openAboutHerContextual,
                                  onOpenReminders: openReminders,
                                  bottomPadding: bottom + dockHeight + 48,
                                  clock: sessions.clock,
                                  sessions: sessions.care,
                                  onSessionChanged: sessionChanged,
                                )
                              : destination == AppDestination.insights
                              ? InsightsPage(
                                  onProfile: showProfile,
                                  bottomPadding: bottom + dockHeight + 48,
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
                                  bottomPadding: bottom + dockHeight + 48,
                                ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned.fill(
                child: Offstage(
                  key: const ValueKey('planning-navigator-layer'),
                  offstage: !planningVisible,
                  child: Navigator(
                    key: planningNavigator,
                    observers: [_planningEditorObserver],
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      settings: const RouteSettings(
                        name: '/planning-placeholder',
                      ),
                      builder: (_) => const SizedBox.shrink(),
                    ),
                  ),
                ),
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
              if (!keyboard && !planningEditorVisible)
                Positioned(
                  left: 16 + safePadding.left,
                  right: 16 + safePadding.right,
                  bottom: bottom + 12,
                  child: TogetherNavigationDock(
                    // Your Space is a retained secondary context, not one
                    // of the four permanent destinations. Keep the origin
                    // selected in shell state, but do not highlight it while
                    // the independent Space stack is foregrounded.
                    selected: spaceVisible ? null : selected,
                    onSelect: select,
                    onQuickActions: showQuickActions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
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

class SheetFrame extends StatelessWidget {
  const SheetFrame({
    super.key,
    required this.title,
    required this.description,
    required this.children,
    this.bottomPadding = 24,
  });
  final String title, description;
  final List<Widget> children;
  final double bottomPadding;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    child: SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(
        24,
        0,
        24,
        bottomPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)!.close,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(description),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}

class QuickActionsSheet extends StatelessWidget {
  const QuickActionsSheet({super.key, required this.onSelected});

  final ValueChanged<QuickAction> onSelected;

  Future<void> _select(BuildContext context, QuickAction action) async {
    final route = ModalRoute.of(context);
    Navigator.of(context).pop(action);
    await route?.completed;
    onSelected(action);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return SheetFrame(
      title: s.quickTitle,
      description: s.quickDescription,
      children: [
        TogetherActionRow(
          title: s.logGesture,
          description: s.logGestureDescription,
          icon: Icons.edit_outlined,
          onTap: () => _select(context, QuickAction.logGesture),
        ),
        TogetherActionRow(
          title: s.createReminder,
          description: s.createReminderDescription,
          icon: Icons.notifications_none_rounded,
          onTap: () => _select(context, QuickAction.createReminder),
        ),
        TogetherActionRow(
          title: s.planMoment,
          description: s.planMomentDescription,
          icon: Icons.event_outlined,
          onTap: () => _select(context, QuickAction.planMoment),
        ),
        TogetherActionRow(
          title: 'Write a message',
          description: 'Return to your own words.',
          icon: Icons.edit_note_rounded,
          onTap: () => _select(context, QuickAction.writeMessage),
        ),
        TogetherActionRow(
          title: s.saveIdea,
          description: s.saveIdeaDescription,
          icon: Icons.lightbulb_outline_rounded,
          onTap: () => _select(context, QuickAction.saveIdea),
        ),
        TogetherActionRow(
          title: 'Remember something',
          description: 'Save a detail to your About her collection.',
          icon: Icons.bookmark_add_outlined,
          onTap: () => _select(context, QuickAction.rememberSomething),
        ),
        TogetherActionRow(
          title: 'Add an occasion',
          description: 'Add an important date to your Together calendar.',
          icon: Icons.celebration_outlined,
          onTap: () => _select(context, QuickAction.addOccasion),
        ),
      ],
    );
  }
}

final class _PlanningEditorObserver extends NavigatorObserver {
  _PlanningEditorObserver(this.onEditorVisibilityChanged);

  final ValueChanged<bool> onEditorVisibilityChanged;

  bool _isEditor(Route<dynamic>? route) {
    final name = route?.settings.name;
    return name == '/planning/special/new' ||
        name == '/planning/special/edit' ||
        name == '/planning/simple/new' ||
        name == '/planning/simple/edit';
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onEditorVisibilityChanged(_isEditor(route));
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onEditorVisibilityChanged(_isEditor(previousRoute));
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    onEditorVisibilityChanged(_isEditor(newRoute));
  }
}

class ProfileSheet extends ConsumerWidget {
  const ProfileSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final mode = ref.watch(appearanceControllerProvider);
    return SheetFrame(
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
