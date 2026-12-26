import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../design_system/design_system.dart';
import '../app/demo_configuration.dart';
import '../app/application_state.dart';
import '../domain/calendar_source.dart';
import '../domain/calendar_date_format.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
import '../domain/jalali_calendar.dart';
import '../platform/android_calendar_bridge.dart';
import 'scheduling/scheduling_data_providers.dart';
import 'calendar/calendar_category.dart';
import 'calendar/calendar_components.dart';
import 'calendar/calendar_daily_sheet.dart';
import 'calendar/calendar_upcoming.dart';
import 'calendar/calendar_fixtures.dart';
import 'calendar/calendar_scheduled_records.dart';
import 'agenda/agenda_data.dart';
import 'calendar/calendar_month_view.dart';
import 'calendar/calendar_year_view.dart';
import '../app/shell_widgets.dart';
import '../l10n/app_localizations.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.onProfile,
    required this.bottomPadding,
    this.onAgenda,
    this.onSchedule,
    this.onGlobalDateSystemChanged,
    this.initialDateSystem,
    this.clock,
    this.demoSettings,
    this.sessions,
    this.calendarDateSystemStorage,
  });
  final VoidCallback onProfile;
  final void Function(DateTime, AgendaSession?)? onAgenda;
  final ValueChanged<DateTime>? onSchedule;
  final ValueChanged<CalendarDateSystem>? onGlobalDateSystemChanged;
  final CalendarDateSystem? initialDateSystem;
  final double bottomPadding;
  final DateTime Function()? clock;
  final DemoSettings? demoSettings;
  final ApplicationSessions? sessions;
  final CalendarDateSystemStorage? calendarDateSystemStorage;
  @override
  CalendarPageState createState() => CalendarPageState();
}

class CalendarPageState extends State<CalendarPage>
    with WidgetsBindingObserver {
  static final _minimumDate = DateTime(2020);
  static final _maximumDate = DateTime(2035, 12, 31);
  static final _maximumDateExclusive = DateTime(2036);

  late DateTime today;
  late DateTime displayed;
  late DateTime selected;
  late bool _followsToday;
  Timer? _midnightRefresh;
  late final CalendarDateSystemStorage _dateSystemStorage =
      widget.calendarDateSystemStorage ??
      SharedPreferencesCalendarDateSystemStorage();
  late CalendarDateSystem dateSystem;
  Future<void> _preferenceWrites = Future<void>.value();
  bool _preferenceChangeRequested = false;
  bool yearView = false;
  String filter = 'All';
  bool showAll = false;
  List<CalendarEvent> _externalCalendarEvents = const [];
  String? _externalCalendarQueryKey;
  bool _externalCalendarQueryFailed = false;
  bool get demo => (widget.demoSettings ?? DemoConfiguration.current).calendar;
  late final List<String> availableSources = demo
      ? const [
          'Together activities',
          'Personal calendar — Example',
          'Work calendar — Example',
        ]
      : const ['Together activities'];
  late final Set<String> sources = availableSources.toSet();

  @override
  void initState() {
    super.initState();
    dateSystem = widget.initialDateSystem ?? CalendarDateSystem.gregorian;
    today = _readToday();
    displayed = _periodStartForDate(dateSystem, today);
    selected = today;
    _followsToday = true;
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
    if (widget.onGlobalDateSystemChanged == null) {
      _restoreDateSystem();
    }
  }

  @override
  void didUpdateWidget(covariant CalendarPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextToday = _readToday();
    if (!DateUtils.isSameDay(today, nextToday)) {
      _advanceCurrentDay(nextToday);
    }
    _scheduleMidnightRefresh();
    final next = widget.initialDateSystem;
    if (widget.onGlobalDateSystemChanged != null &&
        next != null &&
        oldWidget.initialDateSystem != next &&
        next != dateSystem) {
      setState(() {
        dateSystem = next;
        displayed = _periodStartForDate(next, selected);
        _externalCalendarQueryKey = null;
      });
    }
  }

  Future<void> _restoreDateSystem() async {
    try {
      final stored = await _dateSystemStorage.readCalendarDateSystem();
      if (!mounted || _preferenceChangeRequested) return;
      final restored = switch (stored) {
        'jalali' => CalendarDateSystem.jalali,
        _ => CalendarDateSystem.gregorian,
      };
      if (restored == dateSystem) return;
      setState(() {
        dateSystem = restored;
        displayed = _periodStartForDate(restored, selected);
      });
    } catch (_) {
      // Gregorian remains the safe default if local preference storage fails.
    }
  }

  void _setDateSystem(CalendarDateSystem next) {
    if (dateSystem == next) return;
    _preferenceChangeRequested = true;
    setState(() {
      dateSystem = next;
      displayed = _periodStartForDate(next, selected);
      _externalCalendarQueryKey = null;
    });
    final globalChange = widget.onGlobalDateSystemChanged;
    if (globalChange != null) {
      globalChange(next);
      return;
    }
    final value = next.name;
    _preferenceWrites = _preferenceWrites.catchError((Object _) {}).then((
      _,
    ) async {
      if (dateSystem != next) return;
      try {
        await _dateSystemStorage.writeCalendarDateSystem(value);
      } catch (_) {
        // A non-sensitive display preference cannot block Calendar use.
      }
    });
  }

  DateTime _periodStartForDate(CalendarDateSystem system, DateTime date) {
    final year = system.yearOf(date);
    final month = system.monthOf(date);
    final start = system.firstDayOfMonth(year, month);
    return start.isBefore(_minimumDate) ? _minimumDate : start;
  }

  DateTime _monthEndFor(DateTime anchor, CalendarDateSystem system) {
    final year = system.yearOf(anchor);
    final month = system.monthOf(anchor);
    return month == 12
        ? system.firstDayOfYear(year + 1)
        : system.firstDayOfMonth(year, month + 1);
  }

  DateTime _yearStartFor(DateTime anchor, CalendarDateSystem system) =>
      system.firstDayOfYear(system.yearOf(anchor));

  DateTime _yearEndFor(DateTime anchor, CalendarDateSystem system) =>
      system.firstDayOfYear(system.yearOf(anchor) + 1);

  DateTime _boundedPeriodStart(DateTime start) =>
      start.isBefore(_minimumDate) ? _minimumDate : start;

  DateTime _boundedPeriodEnd(DateTime endExclusive) =>
      endExclusive.isAfter(_maximumDateExclusive)
      ? _maximumDateExclusive
      : endExclusive;

  bool _overlapsCalendarRange(DateTime start, DateTime endExclusive) =>
      !start.isAfter(_maximumDate) && endExclusive.isAfter(_minimumDate);

  void _moveMonth(int delta) {
    final currentYear = dateSystem.yearOf(displayed);
    final currentMonth = dateSystem.monthOf(displayed);
    final absoluteMonth = currentYear * 12 + currentMonth - 1 + delta;
    final nextYear = absoluteMonth ~/ 12;
    final nextMonth = absoluteMonth % 12 + 1;
    final start = dateSystem.firstDayOfMonth(nextYear, nextMonth);
    final endExclusive = nextMonth == 12
        ? dateSystem.firstDayOfYear(nextYear + 1)
        : dateSystem.firstDayOfMonth(nextYear, nextMonth + 1);
    if (!_overlapsCalendarRange(start, endExclusive)) return;
    setState(() {
      displayed = _boundedPeriodStart(start);
      _followsToday = false;
      _externalCalendarQueryKey = null;
    });
  }

  void _moveYear(int delta) {
    final nextYear = dateSystem.yearOf(displayed) + delta;
    final start = dateSystem.firstDayOfYear(nextYear);
    final endExclusive = dateSystem.firstDayOfYear(nextYear + 1);
    if (!_overlapsCalendarRange(start, endExclusive)) return;
    setState(() {
      displayed = _boundedPeriodStart(start);
      _followsToday = false;
      _externalCalendarQueryKey = null;
    });
  }

  void _selectMonthFromYear(DateTime canonicalDate) {
    final selectedInMonth =
        dateSystem.yearOf(selected) == dateSystem.yearOf(canonicalDate) &&
        dateSystem.monthOf(selected) == dateSystem.monthOf(canonicalDate);
    setState(() {
      yearView = false;
      displayed = _periodStartForDate(dateSystem, canonicalDate);
      if (!selectedInMonth) {
        selected = DateTime(
          canonicalDate.year,
          canonicalDate.month,
          canonicalDate.day,
        );
      }
      _followsToday = DateUtils.isSameDay(selected, today);
      _externalCalendarQueryKey = null;
    });
  }

  String _longestMonthTitle(BuildContext context, int year) {
    final style = Theme.of(context).textTheme.titleLarge;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var title = '';
    var titleWidth = -1.0;
    for (var month = 1; month <= 12; month++) {
      final candidate = formatDateInCalendar(
        dateSystem.firstDayOfMonth(year, month),
        system: dateSystem,
        locale: Localizations.localeOf(context).toString(),
        style: CalendarDateFormatStyle.monthYear,
      );
      final painter = TextPainter(
        text: TextSpan(text: candidate, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      if (painter.width > titleWidth) {
        titleWidth = painter.width;
        title = candidate;
      }
    }
    return title;
  }

  @override
  void dispose() {
    _midnightRefresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    _refreshCurrentDay(refreshExternalCalendars: true);
    _scheduleMidnightRefresh();
  }

  DateTime _readNow() => (widget.clock ?? DateTime.now)().toLocal();

  DateTime _readToday() => DateUtils.dateOnly(_readNow());

  void _advanceCurrentDay(DateTime nextToday) {
    today = DateUtils.dateOnly(nextToday);
    if (_followsToday) {
      selected = today;
      displayed = _periodStartForDate(dateSystem, today);
    }
    _externalCalendarQueryKey = null;
  }

  void _refreshCurrentDay({bool refreshExternalCalendars = false}) {
    final nextToday = _readToday();
    final changed = !DateUtils.isSameDay(today, nextToday);
    if (!changed && !refreshExternalCalendars) return;
    setState(() {
      if (changed) _advanceCurrentDay(nextToday);
      // Device calendar access may have changed in Android Settings while
      // Together was paused. Drop the transient projection before rechecking.
      if (refreshExternalCalendars) {
        _externalCalendarEvents = const [];
        _externalCalendarQueryKey = null;
      }
    });
  }

  void _scheduleMidnightRefresh() {
    _midnightRefresh?.cancel();
    final now = _readNow();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final delay = nextMidnight.difference(now);
    _midnightRefresh = Timer(delay.isNegative ? Duration.zero : delay, () {
      if (!mounted) return;
      _refreshCurrentDay();
      _scheduleMidnightRefresh();
    });
  }

  void month(int delta) => _moveMonth(delta);
  void _goToToday() {
    final now = _readToday();
    setState(() {
      today = now;
      selected = now;
      displayed = _periodStartForDate(dateSystem, selected);
      _followsToday = true;
      _externalCalendarQueryKey = null;
    });
    _scheduleMidnightRefresh();
  }

  void _showEvent(CalendarEvent event) {
    showTogetherModal<void>(context, (_) => CalendarEventDetails(event: event));
  }

  void openCalendarSources() => unawaited(_showCalendarSources());

  void setDateSystemFromSettings(CalendarDateSystem next) =>
      _setDateSystem(next);

  @override
  Widget build(BuildContext context) {
    final sessions = widget.sessions;
    if (sessions == null) return _buildWithSources(context, const []);
    return Consumer(
      builder: (context, ref, _) {
        final sourceState = ref.watch(
          calendarSourceConfigurationsProvider(sessions),
        );
        final scheduledState = ref.watch(
          calendarScheduledRecordsProvider(sessions),
        );
        return _buildWithSources(
          context,
          sourceState.asData?.value ?? const [],
          scheduledState: scheduledState,
          onRetryScheduled: () =>
              ref.invalidate(calendarScheduledRecordsProvider(sessions)),
        );
      },
    );
  }

  Widget _buildWithSources(
    BuildContext context,
    List<CalendarSourceConfiguration> configuredSources, {
    AsyncValue<CalendarScheduledRecords>? scheduledState,
    VoidCallback? onRetryScheduled,
  }) {
    final s = AppLocalizations.of(context)!;
    _scheduleExternalCalendarQuery(configuredSources, dateSystem);
    final enabledCalendarSources = {
      for (final source in configuredSources)
        if (source.enabled &&
            source.state == CalendarSourceState.available &&
            source.providerId == 'android-calendar-provider')
          source.displayName,
    };
    final visibleSources = {
      ...sources,
      for (final source in configuredSources)
        if (source.enabled && source.state == CalendarSourceState.available)
          source.displayName,
    };
    final sample = <CalendarEvent>[
      if (demo) ...CalendarDemoFixtures.events(today),
      ...?scheduledState?.asData?.value.events,
      ..._externalCalendarEvents.where(
        (event) => enabledCalendarSources.contains(event.source),
      ),
    ];
    final visible = filterCalendarEvents(
      sample.where((event) => visibleSources.contains(event.source)),
      filter,
    )..sort(compareCalendarEvents);
    final visiblePeriodStart = _boundedPeriodStart(
      yearView
          ? _yearStartFor(displayed, dateSystem)
          : _periodStartForDate(dateSystem, displayed),
    );
    final visiblePeriodEnd = _boundedPeriodEnd(
      yearView
          ? _yearEndFor(displayed, dateSystem)
          : _monthEndFor(displayed, dateSystem),
    );
    final upcoming = visible
        .where(
          (event) =>
              !DateUtils.dateOnly(event.date)
                  .isBefore(DateUtils.dateOnly(today)) &&
              !DateUtils.dateOnly(event.date).isBefore(visiblePeriodStart) &&
              DateUtils.dateOnly(event.date).isBefore(visiblePeriodEnd),
        )
        .toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const PageStorageKey('calendar'),
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            widget.bottomPadding,
          ),
          children: [
            TogetherShellHeader(onProfile: widget.onProfile),
            const SizedBox(height: 24),
            TogetherResponsiveActionHeader(
              title: s.calendarTitle,
              titleStyle: Theme.of(context).textTheme.displayLarge,
              actionLabel: 'Schedule',
              actionSymbol: TogetherSymbol.calendarRange,
              actionKey: const ValueKey('calendar-open-schedule'),
              onAction: widget.onSchedule == null
                  ? null
                  : () => widget.onSchedule!.call(selected),
            ),
            if (_externalCalendarQueryFailed) ...[
              const SizedBox(height: 12),
              const TogetherEmptyState(
                icon: Icons.calendar_month_outlined,
                title: 'Device calendar events are unavailable.',
                description: 'Check calendar access and source settings, then try again.',
              ),
            ],
            const SizedBox(height: 28),
            if (scheduledState?.hasError ?? false) ...[
              const SizedBox(height: 12),
              TogetherErrorState(
                title: 'Together records are unavailable.',
                message: 'Calendar could not load plans and occasions. Existing records were not changed.',
                retryLabel: 'Retry',
                onRetry: onRetryScheduled,
              ),
            ] else if (scheduledState?.isLoading ?? false) ...[
              const SizedBox(height: 12),
              const TogetherLoadingState(
                label: 'Loading Together calendar records',
              ),
            ],
            const SizedBox(height: 4),
            CalendarModeControls(
              yearView: yearView,
              onYearViewChanged: (value) => setState(() => yearView = value),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            LayoutBuilder(
              builder: (context, constraints) {
                final year = dateSystem.yearOf(displayed);
                final monthTitle = formatDateInCalendar(
                  displayed,
                  system: dateSystem,
                  locale: Localizations.localeOf(context).toString(),
                  style: CalendarDateFormatStyle.monthYear,
                );
                final longestMonthTitle = _longestMonthTitle(context, year);
                final bodyWidth =
                    (constraints.maxWidth - TogetherSpacing.card * 2)
                        .clamp(0.0, double.infinity)
                        .toDouble();
                final yearEvents = [
                  for (final event in visible)
                    (date: event.date, category: event.category),
                ];
                final yearBodyHeight = CalendarYearView.reservedBodyHeight(
                  context,
                  width: bodyWidth,
                  year: year,
                  dateSystem: dateSystem,
                  events: yearEvents,
                );
                final monthBodyHeight = CalendarMonthView.reservedBodyHeight(
                  context,
                  displayed: displayed,
                  dateSystem: dateSystem,
                );
                final bodyHeight = math.max(yearBodyHeight, monthBodyHeight);
                return CalendarUnifiedViewCard(
                  yearView: yearView,
                  periodTitle: yearView ? 'Year $year' : monthTitle,
                  longestMonthTitle: longestMonthTitle,
                  showToday:
                      !DateUtils.isSameDay(selected, today) ||
                      dateSystem.yearOf(displayed) !=
                          dateSystem.yearOf(today) ||
                      (!yearView &&
                          dateSystem.monthOf(displayed) !=
                              dateSystem.monthOf(today)),
                  onPrevious: () => yearView ? _moveYear(-1) : month(-1),
                  onNext: () => yearView ? _moveYear(1) : month(1),
                  onToday: _goToToday,
                  bodyHeight: bodyHeight,
                  monthView: CalendarMonthView(
                    key: ValueKey(
                      'calendar-month-layout-${bodyHeight.toStringAsFixed(1)}',
                    ),
                    displayed: displayed,
                    dateSystem: dateSystem,
                    selected: selected,
                    bodyHeight: bodyHeight,
                    events: yearEvents,
                    today: today,
                    onMove: month,
                    onPick: (d) async {
                      setState(() {
                        selected = DateTime(d.year, d.month, d.day);
                        displayed = _periodStartForDate(dateSystem, d);
                        _followsToday = DateUtils.isSameDay(selected, today);
                        _externalCalendarQueryKey = null;
                      });
                      if (widget.onAgenda != null) {
                        widget.onAgenda!(
                          d,
                          AgendaSession(items: visible.map(AgendaItem.new)),
                        );
                        return;
                      }
                      final dayEvents = visible
                          .where((event) => DateUtils.isSameDay(event.date, d))
                          .toList();
                      if (dayEvents.isEmpty) {
                        widget.onAgenda?.call(
                          d,
                          AgendaSession(items: visible.map(AgendaItem.new)),
                        );
                        return;
                      }
                      final event = await showTogetherModal<Object>(
                        context,
                        (sheetContext) => CalendarDailySheet(
                          date: d,
                          events: dayEvents,
                          onOpenAgenda: widget.onAgenda == null
                              ? null
                              : () => Navigator.of(sheetContext).pop(
                                  AgendaSession(
                                    items: visible.map(AgendaItem.new).toList(),
                                  ),
                                ),
                        ),
                      );
                      if (!mounted) return;
                      if (event is CalendarEvent) _showEvent(event);
                      if (event is AgendaSession) {
                        widget.onAgenda?.call(d, event);
                      }
                    },
                  ),
                  yearContent: CalendarYearView(
                    year: year,
                    dateSystem: dateSystem,
                    current: today,
                    bodyHeight: bodyHeight,
                    events: [
                      for (final event in visible)
                        (date: event.date, category: event.category),
                    ],
                    onPick: _selectMonthFromYear,
                  ),
                );
              },
            ),
            const SizedBox(height: TogetherSpacing.x12),
            CalendarFilterChips(
              selected: filter,
              onSelected: (value) => setState(() => filter = value),
            ),
            const SizedBox(height: TogetherSpacing.x16),
            CalendarUpcoming(
              events: upcoming,
              showAll: showAll,
              onToggle: () => setState(() => showAll = !showAll),
              onEvent: _showEvent,
            ),
            if (demo) const CalendarOccasionCard(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _showCalendarSources() =>
      showTogetherModal<void>(context, _buildSourcesSheet);

  void _scheduleExternalCalendarQuery(
    List<CalendarSourceConfiguration> configuredSources,
    CalendarDateSystem system,
  ) {
    final enabled = configuredSources
        .where(
          (source) =>
              source.enabled &&
              source.state == CalendarSourceState.available &&
              source.providerId == 'android-calendar-provider',
        )
        .toList(growable: false);
    if (enabled.isEmpty) {
      // Avoid scheduling a platform query when the user has no enabled
      // external source. Clear any prior projection in this build so a
      // disabled or revoked source cannot leave stale content on screen.
      _externalCalendarEvents = const [];
      _externalCalendarQueryFailed = false;
      _externalCalendarQueryKey = 'no-enabled-external-sources';
      return;
    }
    final from = yearView
        ? _boundedPeriodStart(_yearStartFor(displayed, system))
        : _periodStartForDate(system, displayed);
    final to = yearView
        ? _boundedPeriodEnd(_yearEndFor(displayed, system))
        : _boundedPeriodEnd(_monthEndFor(displayed, system));
    final key =
        '${from.year}-${from.month}-${from.day}|${to.year}-${to.month}-${to.day}|${enabled.map((s) => s.providerScopedIdentity).join(',')}';
    if (key == _externalCalendarQueryKey) return;
    _externalCalendarQueryKey = key;
    Future<void>(() async {
      try {
        final hasPermission =
            enabled.isNotEmpty &&
            await AndroidCalendarBridge.hasReadPermission();
        if (!mounted || key != _externalCalendarQueryKey) return;
        if (!hasPermission) {
          setState(() {
            _externalCalendarEvents = const [];
            _externalCalendarQueryFailed = enabled.isNotEmpty;
          });
          final sessions = widget.sessions;
          if (enabled.isNotEmpty && sessions != null) {
            final commands = ProviderScope.containerOf(
              context,
              listen: false,
            ).read(schedulingCommandsProvider(sessions));
            for (final source in enabled) {
              await commands.saveCalendarSource(source.revokePermission());
            }
          }
          return;
        }
        final response = await AndroidCalendarBridge.queryEvents(
          calendarIds: enabled
              .map((source) => source.providerCalendarId)
              .toList(),
          start: from,
          end: to,
        );
        if (!mounted || key != _externalCalendarQueryKey) return;
        final sourcesByCalendarId = {
          for (final source in enabled) source.providerCalendarId: source,
        };
        setState(() {
          _externalCalendarEvents = response.permissionGranted
              ? [
                  for (final event in response.events)
                    if (sourcesByCalendarId[event.calendarId]
                        case final source?)
                      _calendarEventFromDevice(event, source),
                ]
              : const [];
          _externalCalendarQueryFailed = !response.permissionGranted;
        });
      } catch (_) {
        if (!mounted || key != _externalCalendarQueryKey) return;
        setState(() {
          _externalCalendarEvents = const [];
          _externalCalendarQueryFailed = true;
        });
      }
    });
  }

  CalendarEvent _calendarEventFromDevice(
    DeviceCalendarEvent event,
    CalendarSourceConfiguration source,
  ) {
    final start = event.start;
    final sameDay =
        start.year == event.end.year &&
        start.month == event.end.month &&
        start.day == event.end.day;
    return CalendarEvent(
      id: 'android:${source.id.value}:${event.eventId}:${event.occurrenceKey}',
      title: event.title,
      date: DateTime(start.year, start.month, start.day),
      time: event.isAllDay
          ? null
          : TimeOfDay(hour: start.hour, minute: start.minute),
      endTime: event.isAllDay || !sameDay
          ? null
          : TimeOfDay(hour: event.end.hour, minute: event.end.minute),
      category: CalendarCategory.calendar,
      source: source.displayName,
    );
  }

  Widget _buildSourcesSheet(BuildContext context) {
    final sessions = widget.sessions;
    if (sessions == null) {
      return _sourcesSheetContents(context, const []);
    }
    return Consumer(
      builder: (context, ref, _) {
        final sourceState = ref.watch(
          calendarSourceConfigurationsProvider(sessions),
        );
        return _sourcesSheetContents(
          context,
          sourceState.asData?.value ?? const [],
        );
      },
    );
  }

  Widget _sourcesSheetContents(
    BuildContext context,
    List<CalendarSourceConfiguration> configuredSources,
  ) {
    var discovering = false;
    String? discoveryMessage;
    return StatefulBuilder(
      builder: (context, updateSheet) => CalendarSourcesSheet(
        sources: availableSources,
        isDemo: demo,
        selected: sources,
        configuredSources: configuredSources,
        isDiscoveringCalendars: discovering,
        discoveryMessage: discoveryMessage,
        onDiscoverDeviceCalendars: widget.sessions == null
            ? null
            : () async {
                updateSheet(() {
                  discovering = true;
                  discoveryMessage = null;
                });
                try {
                  final discovery =
                      await AndroidCalendarBridge.discoverCalendars();
                  if (!context.mounted) return;
                  if (!discovery.permissionGranted) {
                    final commands = ProviderScope.containerOf(
                      context,
                      listen: false,
                    ).read(schedulingCommandsProvider(widget.sessions!));
                    for (final source in configuredSources) {
                      if (source.providerId == 'android-calendar-provider' &&
                          source.enabled &&
                          source.state == CalendarSourceState.available) {
                        await commands.saveCalendarSource(
                          source.revokePermission(),
                        );
                      }
                    }
                    discoveryMessage = 'Calendar access was not granted. No calendars were added.';
                  } else {
                    final discoveredIdentities = <String>{};
                    var added = 0;
                    var returned = 0;
                    var missing = 0;
                    final commands = ProviderScope.containerOf(
                      context,
                      listen: false,
                    ).read(schedulingCommandsProvider(widget.sessions!));
                    for (final calendar in discovery.calendars) {
                      final accountScope = calendar.accountScope;
                      final identity =
                          'android-calendar-provider|$accountScope|${calendar.calendarId}';
                      discoveredIdentities.add(identity);
                      final matching = configuredSources.where(
                        (source) => source.providerScopedIdentity == identity,
                      );
                      final current = matching.isEmpty ? null : matching.first;
                      if (current == null) {
                        await commands.saveCalendarSource(
                          CalendarSourceConfiguration(
                            id: SecureUuidV4Generator().next(),
                            providerId: 'android-calendar-provider',
                            accountScope: accountScope,
                            providerCalendarId: calendar.calendarId,
                            displayName: calendar.displayName,
                            enabled: false,
                          ),
                        );
                        added++;
                      } else if (current.state ==
                          CalendarSourceState.available) {
                        if (current.displayName != calendar.displayName) {
                          await commands.saveCalendarSource(
                            current.rename(calendar.displayName),
                          );
                        }
                      } else {
                        await commands.saveCalendarSource(
                          current.rediscover(
                            displayName: calendar.displayName,
                            scopedIdentity: identity,
                          ),
                        );
                        returned++;
                      }
                    }
                    for (final source in configuredSources) {
                      if (source.providerId != 'android-calendar-provider' ||
                          discoveredIdentities.contains(
                            source.providerScopedIdentity,
                          ) ||
                          source.state != CalendarSourceState.available) {
                        continue;
                      }
                      await commands.saveCalendarSource(source.markMissing());
                      missing++;
                    }
                    discoveryMessage = discovery.calendars.isEmpty
                        ? 'No readable calendars were found on this device.'
                        : 'Found ${discovery.calendars.length} calendars. $added new, $returned need review, $missing unavailable.';
                  }
                } on PlatformException {
                  if (!context.mounted) return;
                  discoveryMessage =
                      'Device calendars could not be read. You can try again.';
                } catch (_) {
                  if (!context.mounted) return;
                  discoveryMessage = 'Device calendars could not be added. Review the list before trying again.';
                } finally {
                  if (context.mounted) {
                    updateSheet(() => discovering = false);
                    setState(() => _externalCalendarQueryKey = null);
                  }
                }
              },
        onConfiguredSourceChanged: widget.sessions == null
            ? null
            : (source, enabled) {
                _setConfiguredSource(source, enabled);
                updateSheet(() {});
              },
        onReviewConfiguredSource: widget.sessions == null
            ? null
            : (source) async {
                final enable = await showTogetherConfirmation(
                  context,
                  title: 'Review calendar source',
                  description:
                      '“${source.displayName}” is available again. Enable it in Together?',
                  safeLabel: 'Keep off',
                  confirmLabel: 'Enable',
                );
                if (!context.mounted || enable == null) return;
                try {
                  await ProviderScope.containerOf(context, listen: false)
                      .read(schedulingCommandsProvider(widget.sessions!))
                      .saveCalendarSource(
                        source.confirmRediscovered(enable: enable),
                      );
                } catch (_) {
                  if (context.mounted) {
                    setState(
                      () => discoveryMessage =
                          'Calendar source could not be updated.',
                    );
                  }
                }
                updateSheet(() {});
              },
        onChanged: (source, enabled) {
          setState(() {
            if (enabled) {
              sources.add(source);
            } else {
              sources.remove(source);
            }
          });
          updateSheet(() {});
        },
      ),
    );
  }

  void _setConfiguredSource(CalendarSourceConfiguration source, bool enabled) {
    final sessions = widget.sessions;
    if (sessions == null) return;
    unawaited(() async {
      try {
        await ProviderScope.containerOf(context, listen: false)
            .read(schedulingCommandsProvider(sessions))
            .setCalendarSourceEnabled(source.id, enabled);
      } on RepositoryFailure catch (failure) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Calendar source could not be updated: ${failure.code.name}',
            ),
          ),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Calendar source could not be updated.'),
          ),
        );
      }
    }());
  }
}

List<CalendarEvent> filterCalendarEvents(
  Iterable<CalendarEvent> events,
  String filter,
) {
  final category = switch (filter) {
    'Occasions' => CalendarCategory.occasion,
    'Plans' => CalendarCategory.plan,
    'Care' => CalendarCategory.care,
    'Reminders' => CalendarCategory.reminder,
    'Calendar' => CalendarCategory.calendar,
    _ => null,
  };
  return events
      .where((event) => category == null || event.category == category)
      .toList(growable: true);
}
