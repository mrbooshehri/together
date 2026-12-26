import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/demo_configuration.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import '../../domain/value_types.dart';
import '../../l10n/app_localizations.dart';
import '../../security/application_lock.dart';
import '../agenda/agenda_data.dart';
import '../calendar/calendar_category.dart';
import '../calendar/calendar_scheduled_records.dart';
import '../care/care_activity_providers.dart';
import '../care/care_personal_data_providers.dart';
import '../care/cycle_data_providers.dart';
import '../insights/recorded_action_providers.dart';
import '../scheduling/scheduling_data_providers.dart';
import 'today_suggestions.dart';
import 'today_strings.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({
    super.key,
    required this.onProfile,
    required this.bottomPadding,
    required this.onCalendar,
    required this.onInsights,
    required this.onPlanning,
    this.onLogAction,
    this.onAgenda,
    this.clock,
    this.agendaSession,
    this.sessions,
    this.onSessionChanged,
    this.onHistory,
    this.demoSettings,
  });
  final VoidCallback onProfile, onCalendar, onInsights, onPlanning;
  final VoidCallback? onLogAction;
  final void Function(DateTime, AgendaSession?)? onAgenda;
  final double bottomPadding;
  final DateTime Function()? clock;
  final AgendaSession? agendaSession;
  final ApplicationSessions? sessions;
  final VoidCallback? onSessionChanged;
  final VoidCallback? onHistory;
  final DemoSettings? demoSettings;
  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage>
    with WidgetsBindingObserver {
  late DateTime now;
  Timer? _midnightTimer;
  bool get demo => (widget.demoSettings ?? DemoConfiguration.current).today;
  late AgendaSession _demoAgenda;
  bool completed = false;
  bool snoozed = false;
  bool? _onboardingCompleted;
  String? dismissedThoughtId;
  int count = 5;
  int alternative = 0;
  final suggestions = const [
    'A thoughtful moment can be as simple as asking what would help.',
    'Send her a thoughtful message.',
    'Make her favorite tea.',
    'Buy flowers.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    now = _localNow();
    _demoAgenda = _createDemoAgenda();
    _scheduleMidnightRefresh();
    _restoreOnboarding();
  }

  DateTime _localNow() => (widget.clock ?? DateTime.now)().toLocal();

  AgendaSession _createDemoAgenda() =>
      widget.agendaSession ??
      AgendaSession(items: demo ? demoAgenda(now) : const []);

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final current = _localNow();
    final nextLocalMidnight = DateTime(
      current.year,
      current.month,
      current.day + 1,
    );
    final untilMidnight = nextLocalMidnight.difference(current);
    _midnightTimer = Timer(
      untilMidnight + const Duration(milliseconds: 100),
      _refreshCurrentDay,
    );
  }

  void _refreshCurrentDay() {
    if (!mounted) return;
    final next = _localNow();
    if (!DateUtils.isSameDay(now, next)) {
      setState(() {
        now = next;
        if (widget.agendaSession == null && demo) {
          _demoAgenda = _createDemoAgenda();
        }
      });
    }
    _scheduleMidnightRefresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshCurrentDay();
  }

  @override
  void didUpdateWidget(covariant TodayPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _localNow();
    final dayChanged = !DateUtils.isSameDay(now, next);
    if (dayChanged) now = next;
    if (oldWidget.clock != widget.clock ||
        oldWidget.agendaSession != widget.agendaSession ||
        oldWidget.demoSettings != widget.demoSettings ||
        dayChanged) {
      _demoAgenda = _createDemoAgenda();
      _scheduleMidnightRefresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }

  Future<void> _restoreOnboarding() async {
    if (demo) {
      _onboardingCompleted = true;
      return;
    }
    bool completed;
    try {
      completed = await ref
          .read(onboardingSettingsStorageProvider)
          .readCompleted();
    } catch (_) {
      completed = false;
    }
    if (mounted) setState(() => _onboardingCompleted = completed);
  }

  Future<void> _finishOnboarding() async {
    setState(() => _onboardingCompleted = true);
    try {
      await ref.read(onboardingSettingsStorageProvider).writeCompleted(true);
    } catch (_) {
      // Onboarding remains dismissible if a non-sensitive preference cannot save.
    }
  }

  void complete() {
    if (completed) return;
    setState(() {
      completed = true;
      count++;
    });
    widget.onSessionChanged?.call();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Marked complete.')));
  }

  void undo() {
    if (!completed) return;
    setState(() {
      completed = false;
      count--;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final lock = ref.watch(applicationLockProvider);
    final sessions = widget.sessions;
    final scheduleState = sessions == null
        ? null
        : ref.watch(calendarScheduledRecordsProvider(sessions));
    final occasionState = sessions == null
        ? null
        : ref.watch(planningOccasionsProvider(sessions));
    final activityState = sessions == null
        ? null
        : ref.watch(careActivityDefinitionsProvider(sessions.care.activities));
    final preferenceState = sessions == null
        ? null
        : ref.watch(carePreferenceItemsProvider(sessions.care));
    final cycleState = sessions == null
        ? null
        : ref.watch(cycleFeatureStateProvider(sessions.care));
    final availabilityState = sessions == null
        ? null
        : ref.watch(availabilityConfigurationProvider(sessions));
    final thought = demo
        ? null
        : upcomingOccasionThought(
            occasions: occasionState?.asData?.value ?? const [],
            now: now,
          );
    final cycle = cycleState?.asData?.value.session;
    final availability = availabilityState?.asData?.value;
    final todayDate = LocalDate(now.year, now.month, now.day);
    final activityThought =
        demo ||
            thought != null ||
            availability == null ||
            userMarkedUnavailableAllDay(
              exceptions: availability.exceptions,
              date: todayDate,
            )
        ? null
        : savedActivityThought(
            activities: activityState?.asData?.value ?? const [],
            preferences: preferenceState?.asData?.value ?? const [],
            now: now,
            allowCycleContexts:
                cycle?.enabled == true &&
                cycle?.consent == true &&
                cycle?.hidden == false,
          );
    final occasionThoughtId = thought == null
        ? null
        : 'occasion:${thought.occasionId.value}';
    final activityThoughtId = activityThought == null
        ? null
        : 'activity:${activityThought.id.value}';
    final visibleThought = occasionThoughtId == dismissedThoughtId
        ? null
        : thought;
    final visibleActivityThought =
        visibleThought == null && activityThoughtId != dismissedThoughtId
        ? activityThought
        : null;
    final scheduledRecords = scheduleState?.asData?.value;
    final agenda = _agendaFor(scheduledRecords);
    final todayItems = agendaForDay(agenda.items, now);
    final actionState = sessions == null
        ? null
        : ref.watch(recordedActionHistoryProvider(sessions));
    final actionHistory = actionState?.asData?.value.history;
    final recentActions = actionHistory?.effectiveActions.toList() ?? [];
    recentActions.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final plansDescription = scheduleState?.hasError == true
        ? 'Plans are unavailable right now.'
        : scheduleState?.isLoading == true && scheduledRecords == null
        ? 'Loading your plans…'
        : (scheduledRecords?.plans.length ?? 0) == 0
        ? 'No plans yet. Make time for what matters.'
        : '${scheduledRecords!.plans.length} saved plans. Make time for what matters.';
    final todayScheduleSection = Column(
      key: const ValueKey('today-day-first-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          title: s.yourDay,
          trailing: 'View agenda',
          navigation: true,
          onTrailing: () => widget.onAgenda?.call(now, agenda),
        ),
        const SizedBox(height: 12),
        if (scheduleState?.hasError ?? false)
          TogetherErrorState(
            title: 'Today’s schedule is unavailable.',
            message: 'Your saved records have not been changed.',
            retryLabel: 'Open Calendar',
            onRetry: widget.onCalendar,
          )
        else if ((scheduleState?.isLoading ?? false) &&
            scheduledRecords == null)
          const TogetherCard(
            child: TogetherLoadingState(label: 'Loading today’s schedule'),
          )
        else if (todayItems.isEmpty)
          const TogetherEmptyState(
            icon: Icons.calendar_today_outlined,
            title: 'Nothing scheduled for today.',
            description: 'Your selected day has no scheduled Together records.',
          )
        else
          TogetherCard(
            key: const ValueKey('today-your-day'),
            child: Column(
              children: [
                for (var index = 0; index < todayItems.length; index++) ...[
                  if (index > 0) const Divider(),
                  _todayAgendaTile(todayItems[index], agenda),
                ],
              ],
            ),
          ),
      ],
    );
    final children = <Widget>[
      TogetherShellHeader(onProfile: widget.onProfile),
      if (!demo && _onboardingCompleted == false) ...[
        const SizedBox(height: 16),
        TogetherCard(
          key: const ValueKey('today-first-run-orientation'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A thoughtful start',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Thoughtful moments, on your terms. Content is session-only; use synthetic data until encrypted storage is ready.',
              ),
              const SizedBox(height: TogetherSpacing.x8),
              const Text(
                'Together can ask Android to authenticate when you open the app. Android verifies changes to this lock. It does not replace encrypted storage; background concealment and recent-app protection stay on either way.',
              ),
              SwitchListTile.adaptive(
                key: const ValueKey('onboarding-application-lock-toggle'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Application lock'),
                value: lock.lockEnabled,
                onChanged: lock.busy
                    ? null
                    : (value) => ref
                          .read(applicationLockProvider.notifier)
                          .setLockEnabled(value),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('today-first-run-start'),
                  onPressed: _finishOnboarding,
                  child: const Text('Start with Today'),
                ),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 24),
      _TodayHeading(date: now, onCalendar: widget.onCalendar),
      const SizedBox(height: 16),
      todayScheduleSection,
      const SizedBox(height: 32),
      _Header(
        key: const ValueKey('today-featured-section'),
        title: s.featuredGesture,
      ),
      const SizedBox(height: 12),
      _Featured(
        key: const ValueKey('today-featured-suggestion'),
        completed: completed,
        snoozed: snoozed,
        demo: demo,
        suggestion: suggestions[alternative],
        contextualThought: visibleThought != null
            ? '${visibleThought.title} is coming up ${_occasionTiming(visibleThought.daysUntil)}. If helpful, take a moment to consider whether you want to prepare.'
            : visibleActivityThought == null
            ? null
            : 'You saved “${visibleActivityThought.name}” for future planning. See whether it fits what you both want today.',
        contextualHeading: visibleThought != null
            ? 'An occasion is coming up.'
            : 'A saved activity may be relevant.',
        onDone: complete,
        onUndo: undo,
        onLater: _snooze,
        onDismissThought:
            visibleThought == null && visibleActivityThought == null
            ? null
            : () => setState(
                () => dismissedThoughtId = visibleThought != null
                    ? occasionThoughtId
                    : activityThoughtId,
              ),
        onAnother: demo
            ? () => setState(
                () => alternative = (alternative + 1) % suggestions.length,
              )
            : null,
        onWhy: demo && alternative == 0
            ? _why
            : visibleThought != null
            ? _whyContextualThought
            : visibleActivityThought == null
            ? null
            : _whySavedActivityThought,
      ),
    ];
    if (demo) {
      children.addAll([
        const SizedBox(height: 32),
        _Header(
          title: s.comingUp,
          trailing: s.viewCalendar,
          onTrailing: widget.onCalendar,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Info(
                gradient: TogetherGradient.moments,
                title: 'Special occasion',
                body: '12 days\nAnniversary\nStart preparing',
                onTap: widget.onCalendar,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: _Info(
                gradient: TogetherGradient.care,
                title: 'Care & comfort',
                body: 'Check supplies.\nCare kit\n2 items to review',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _YourPlansEntry(
          key: const ValueKey('today-plans-entry'),
          onTap: widget.onPlanning,
          description: plansDescription,
        ),
        const SizedBox(height: 32),
        _Header(
          title: s.littleThings,
          trailing: widget.onLogAction == null ? s.insights : 'Log an action',
          onTrailing: widget.onLogAction ?? widget.onInsights,
        ),
        const SizedBox(height: 12),
        TogetherGradientCard(
          gradient: TogetherGradient.connection,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('This week · Your activity'),
              Text(
                '$count gestures',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Text('Small moments, thoughtfully made.'),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: count / 8),
            ],
          ),
        ),
      ]);
    } else {
      children.addAll([
        const SizedBox(height: 32),
        _Header(
          key: const ValueKey('today-looking-ahead-section'),
          title: 'Looking ahead',
          trailing: 'View calendar',
          navigation: true,
          onTrailing: widget.onCalendar,
        ),
        const SizedBox(height: 12),
        _LookingAhead(
          state: scheduleState,
          records: scheduledRecords,
          onOpenCalendar: widget.onCalendar,
        ),
        const SizedBox(height: 32),
        _YourPlansEntry(
          key: const ValueKey('today-plans-entry'),
          onTap: widget.onPlanning,
          description: plansDescription,
        ),
        const SizedBox(height: 32),
        _Header(
          key: const ValueKey('today-recent-moments-section'),
          title: 'Little moments',
          trailing: widget.onLogAction == null ? 'Insights' : 'Log an action',
          onTrailing: widget.onLogAction ?? widget.onInsights,
        ),
        const SizedBox(height: 12),
        TogetherCard(
          onTap: widget.onHistory ?? widget.onInsights,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                actionState?.hasError == true
                    ? 'Recorded moments are unavailable right now.'
                    : actionState?.isLoading == true && actionHistory == null
                    ? 'Loading recorded moments…'
                    : actionHistory == null
                    ? 'Activity history is not available in this session.'
                    : actionHistory.effectiveActions.isEmpty
                    ? 'No moments recorded yet.'
                    : '${actionHistory.effectiveActions.length} recorded moments. See what you have done together.',
              ),
              if (recentActions.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final action in recentActions.take(3))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.favorite_border, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(action.snapshot.activityName)),
                        const SizedBox(width: 8),
                        Text(
                          context.formatCalendarDate(
                            DateTime(
                              action.originalLocalDate.year,
                              action.originalLocalDate.month,
                              action.originalLocalDate.day,
                            ),
                            locale: Localizations.localeOf(context).toString(),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ]);
    }
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const PageStorageKey('today'),
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            widget.bottomPadding,
          ),
          children: children,
        ),
      ),
    );
  }

  AgendaSession _agendaFor(CalendarScheduledRecords? records) {
    final explicitSession = widget.agendaSession;
    if (explicitSession != null) return explicitSession;
    if (records != null) {
      return AgendaSession(items: records.events.map(AgendaItem.new));
    }
    return _demoAgenda;
  }

  Future<void> _snooze() async {
    final result = await showTogetherModal<bool>(
      context,
      (_) => const _Snooze(),
    );
    if (result == true && mounted) setState(() => snoozed = true);
  }

  Widget _todayAgendaTile(AgendaItem item, AgendaSession agenda) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      item.event.category == CalendarCategory.plan
          ? Icons.favorite_border
          : item.event.category == CalendarCategory.care
          ? Icons.spa_outlined
          : Icons.calendar_today_outlined,
    ),
    title: Text(item.event.title),
    subtitle: Text(
      '${item.event.timeLabel(context)} · ${item.event.category.label}',
    ),
    trailing: item.actionable
        ? IconButton(
            tooltip: agenda.isCompleted(item.id)
                ? 'Mark ${item.event.title} incomplete'
                : 'Complete ${item.event.title}',
            onPressed: () {
              setState(() => agenda.toggle(item.id));
              widget.onSessionChanged?.call();
            },
            icon: Icon(
              agenda.isCompleted(item.id)
                  ? Icons.check_circle
                  : Icons.check_circle_outline,
            ),
          )
        : null,
  );

  void _why() => showTogetherModal<void>(
    context,
    (_) => const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'Example information: this fictional prompt is not based on personal preferences or confirmed availability.',
      ),
    ),
  );

  void _whyContextualThought() => showTogetherModal<void>(
    context,
    (_) => const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'This prompt is based only on an occasion you saved in Calendar. It does not assume you are available or create a plan, reminder, message, or recorded action.',
      ),
    ),
  );

  void _whySavedActivityThought() => showTogetherModal<void>(
    context,
    (_) => const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'This activity is from your library, is marked for future planning, and matches an active Like you saved for the same Care category and context. A matching Dislike excludes that category in the context; a Boundary excludes activities in its context. This does not assume availability or create a plan, reminder, message, or recorded action.',
      ),
    ),
  );
}

final class _LookingAhead extends StatelessWidget {
  const _LookingAhead({
    required this.state,
    required this.records,
    required this.onOpenCalendar,
  });

  final AsyncValue<CalendarScheduledRecords>? state;
  final CalendarScheduledRecords? records;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    if (state?.hasError ?? false) {
      return TogetherErrorState(
        title: 'Upcoming records are unavailable.',
        message: 'Your saved records have not been changed.',
        retryLabel: 'Open Calendar',
        onRetry: onOpenCalendar,
      );
    }
    if ((state?.isLoading ?? false) && records == null) {
      return const TogetherCard(
        child: TogetherLoadingState(label: 'Loading upcoming records'),
      );
    }
    final events = records?.upcomingEvents.take(3).toList() ?? const [];
    if (events.isEmpty) {
      return const TogetherCard(
        child: Text(
          'No upcoming plans, preparation or occasions are available yet.',
        ),
      );
    }
    final locale = Localizations.localeOf(context).toString();
    return TogetherCard(
      padding: const EdgeInsetsDirectional.all(TogetherSpacing.x12),
      child: Column(
        children: [
          for (var index = 0; index < events.length; index++) ...[
            if (index > 0) const Divider(height: TogetherSpacing.x12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: onOpenCalendar,
              leading: Icon(
                events[index].category == CalendarCategory.occasion
                    ? Icons.celebration_outlined
                    : Icons.calendar_month_outlined,
              ),
              title: Text(events[index].title),
              subtitle: Text(
                '${context.formatCalendarWeekdayDate(events[index].date, locale: locale)}'
                '${events[index].time == null ? '' : ' · ${events[index].timeLabel(context)}'}',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _YourPlansEntry extends StatelessWidget {
  const _YourPlansEntry({
    super.key,
    required this.onTap,
    required this.description,
  });

  final VoidCallback onTap;
  final String description;

  @override
  Widget build(BuildContext context) => TogetherCard(
    key: const ValueKey('today-your-plans'),
    onTap: onTap,
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: TogetherSpacing.x16,
      vertical: TogetherSpacing.x12,
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: TogetherColors.cream.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark ? 0.3 : 1,
            ),
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
          ),
          child: Icon(
            Icons.calendar_month_outlined,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: TogetherSpacing.x12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your plans',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text(description, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: TogetherSpacing.x8),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

class _DateTile extends StatelessWidget {
  const _DateTile({super.key, required this.date, required this.onTap});
  final DateTime date;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => Semantics(
    button: true,
    label: c.formatCalendarDate(date, style: CalendarDateFormatStyle.long),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 64,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(c).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(DateFormat('EEE').format(date).toUpperCase()),
            Text(
              c.calendarDateSystem.dayOf(date).toString(),
              style: Theme.of(c).textTheme.titleLarge,
            ),
            Text(
              c
                  .formatCalendarDate(
                    date,
                    style: CalendarDateFormatStyle.shortMonth,
                  )
                  .toUpperCase(),
              key: const ValueKey('today-date-month-abbreviation'),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

class _TodayHeading extends StatelessWidget {
  const _TodayHeading({required this.date, required this.onCalendar});
  final DateTime date;
  final VoidCallback onCalendar;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stacked =
          MediaQuery.textScalerOf(context).scale(44) > 68 ||
          constraints.maxWidth < 280;
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.todayTitle,
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 8),
          Text(AppLocalizations.of(context)!.todayDescription),
        ],
      );
      return stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                copy,
                const SizedBox(height: 12),
                _DateTile(
                  key: const ValueKey('today-date-tile'),
                  date: date,
                  onTap: onCalendar,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: copy),
                const SizedBox(width: 12),
                _DateTile(
                  key: const ValueKey('today-date-tile'),
                  date: date,
                  onTap: onCalendar,
                ),
              ],
            );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailing,
    this.navigation = false,
  });
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;
  final bool navigation;
  @override
  Widget build(BuildContext c) => trailing == null
      ? TogetherSectionHeader(title: title)
      : navigation
      ? TogetherResponsiveSectionActionHeader(
          title: title,
          titleStyle: Theme.of(c).textTheme.headlineSmall,
          actionLabel: trailing!,
          actionKey: ValueKey('today-section-action-${trailing!}'),
          onAction: onTrailing,
        )
      : TogetherResponsiveActionHeader(
          title: title,
          titleStyle: Theme.of(c).textTheme.headlineSmall,
          actionLabel: trailing!.replaceFirst(RegExp(r'\s*→$'), ''),
          actionIcon: Directionality.of(c).name == 'rtl'
              ? Icons.arrow_back_rounded
              : Icons.arrow_forward_rounded,
          actionAtEnd: true,
          actionVariant: trailing!.contains('Log an action')
              ? TogetherButtonVariant.primary
              : TogetherButtonVariant.secondary,
          onAction: onTrailing,
        );
}

class _Featured extends StatelessWidget {
  const _Featured({
    super.key,
    required this.completed,
    required this.snoozed,
    required this.demo,
    required this.suggestion,
    required this.contextualThought,
    required this.contextualHeading,
    required this.onDone,
    required this.onUndo,
    required this.onLater,
    required this.onDismissThought,
    required this.onAnother,
    this.onWhy,
  });
  final bool completed, snoozed, demo;
  final String suggestion;
  final String? contextualThought;
  final String contextualHeading;
  final VoidCallback onDone, onUndo, onLater;
  final VoidCallback? onDismissThought;
  final VoidCallback? onWhy;
  final VoidCallback? onAnother;
  @override
  Widget build(BuildContext c) {
    final s = AppLocalizations.of(c)!;
    final contextual = contextualThought != null;
    final theme = Theme.of(c);
    final dark = theme.brightness == Brightness.dark;
    return TogetherCard(
      variant: contextual ? TogetherCardVariant.featured : null,
      featuredColor: dark
          ? TogetherColors.todayReminderDark
          : TogetherColors.todayReminderLight,
      contentColor: contextual
          ? dark
                ? TogetherColors.todayReminderDarkForeground
                : TogetherColors.ink
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (demo || completed)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TogetherPill(
                  label: completed ? s.completed : s.featuredGesture,
                ),
              ],
            ),
          if (contextual)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  TogetherIconography.of(TogetherSymbol.calendarHeart),
                  size: TogetherIcons.button,
                  color: dark
                      ? TogetherColors.todayReminderDarkForeground
                      : TogetherColors.groupedIconLight,
                ),
                const SizedBox(width: TogetherSpacing.x8),
                Expanded(
                  child: Text(
                    contextualHeading,
                    style: Theme.of(c).textTheme.headlineSmall,
                  ),
                ),
              ],
            )
          else
            Text(
              completed
                  ? s.completedGesture
                  : demo
                  ? s.featuredHeading
                  : 'Nothing urgent.',
              style: Theme.of(c).textTheme.headlineSmall,
            ),
          const SizedBox(height: 8),
          Text(
            snoozed
                ? s.snoozedDescription
                : demo
                ? suggestion
                : contextualThought ?? s.emptyTodayDescription,
          ),
          const SizedBox(height: 16),
          if (completed)
            TogetherButton(
              label: s.undo,
              onPressed: onUndo,
              variant: TogetherButtonVariant.secondary,
            )
          else if (snoozed)
            Text(s.remindedLater)
          else if (demo)
            Wrap(
              spacing: 8,
              children: [
                TogetherButton(label: s.done, onPressed: onDone),
                TogetherButton(
                  label: s.later,
                  onPressed: onLater,
                  variant: TogetherButtonVariant.secondary,
                ),
                TogetherButton(
                  label: s.another,
                  onPressed: onAnother,
                  variant: TogetherButtonVariant.text,
                ),
              ],
            ),
          if (onWhy != null ||
              (contextualThought != null && onDismissThought != null)) ...[
            const SizedBox(height: TogetherSpacing.x4),
            Wrap(
              spacing: TogetherSpacing.x8,
              runSpacing: TogetherSpacing.x4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (onWhy != null)
                  TextButton.icon(
                    onPressed: onWhy,
                    icon: Icon(
                      TogetherIconography.of(TogetherSymbol.info),
                      size: TogetherIcons.inline,
                    ),
                    label: Text(s.whySuggestion),
                  ),
                if (contextualThought != null && onDismissThought != null)
                  TextButton(
                    onPressed: onDismissThought,
                    child: const Text('Not now'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _occasionTiming(int daysUntil) => switch (daysUntil) {
  0 => 'today',
  1 => 'tomorrow',
  _ => 'in $daysUntil days',
};

class _Info extends StatelessWidget {
  const _Info({
    required this.gradient,
    required this.title,
    required this.body,
    this.onTap,
  });
  final TogetherGradient gradient;
  final String title, body;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext c) => TogetherGradientCard(
    gradient: gradient,
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title), const SizedBox(height: 8), Text(body)],
    ),
  );
}

class _Snooze extends StatelessWidget {
  const _Snooze();
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Remind me later.', style: Theme.of(c).textTheme.headlineSmall),
        const Text('Choose a better moment.'),
        for (final x in [
          '30 minutes from now',
          '2 hours from now',
          'This evening',
          'Tomorrow',
        ])
          ListTile(title: Text(x), onTap: () => Navigator.pop(c, true)),
      ],
    ),
  );
}
