import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../design_system/design_system.dart';
import '../app/demo_configuration.dart';
import '../app/application_state.dart';
import '../domain/calendar_source.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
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
    this.onOpenOccasions,
    this.onOpenReminders,
    this.clock,
    this.demoSettings,
    this.sessions,
  });
  final VoidCallback onProfile;
  final void Function(DateTime, AgendaSession?)? onAgenda;
  final VoidCallback? onOpenOccasions;
  final VoidCallback? onOpenReminders;
  final double bottomPadding;
  final DateTime Function()? clock;
  final DemoSettings? demoSettings;
  final ApplicationSessions? sessions;
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage>
    with WidgetsBindingObserver {
  late final DateTime today = (widget.clock ?? DateTime.now)();
  late DateTime displayed = DateTime(today.year, today.month);
  late DateTime selected = DateTime(today.year, today.month, today.day);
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
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    setState(() {
      // Device calendar access may have changed in Android Settings while
      // Together was paused. Drop the transient projection before rechecking.
      _externalCalendarEvents = const [];
      _externalCalendarQueryKey = null;
    });
  }

  void month(int delta) => setState(() {
    final next = DateTime(displayed.year, displayed.month + delta);
    if (next.year < 2020 || next.year > 2035) return;
    displayed = next;
    selected = DateTime(displayed.year, displayed.month, 1);
    _externalCalendarQueryKey = null;
  });
  void _goToToday() {
    final now = (widget.clock ?? DateTime.now)();
    setState(() {
      displayed = DateTime(now.year, now.month);
      selected = DateUtils.dateOnly(now);
      _externalCalendarQueryKey = null;
    });
  }

  void _showEvent(CalendarEvent event) {
    showTogetherModal<void>(context, (_) => CalendarEventDetails(event: event));
  }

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
    _scheduleExternalCalendarQuery(configuredSources);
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
    final visible =
        sample
            .where(
              (event) =>
                  visibleSources.contains(event.source) &&
                  switch (filter) {
                    'Occasions' => event.category == CalendarCategory.occasion,
                    'Plans' => event.category == CalendarCategory.plan,
                    'Care' => event.category == CalendarCategory.care,
                    'Reminders' => event.category == CalendarCategory.reminder,
                    'My calendars' => event.source != 'Together activities',
                    _ => true,
                  },
            )
            .toList()
          ..sort(compareCalendarEvents);
    final upcoming = visible
        .where(
          (event) =>
              !DateUtils.dateOnly(event.date)
                  .isBefore(DateUtils.dateOnly(today)) &&
              (yearView ||
                  (event.date.year == displayed.year &&
                      event.date.month == displayed.month)),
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
            Text(
              s.calendarTitle,
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: 8),
            Text(s.calendarDescription),
            if (_externalCalendarQueryFailed) ...[
              const SizedBox(height: 12),
              const TogetherEmptyState(
                icon: Icons.calendar_month_outlined,
                title: 'Device calendar events are unavailable.',
                description: 'Check calendar access and source settings, then try again.',
              ),
            ],
            const SizedBox(height: 28),
            CalendarModeControls(
              year: displayed.year,
              yearView: yearView,
              onYearViewChanged: (value) => setState(() => yearView = value),
            ),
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.celebration_outlined),
                  label: const Text('Occasions'),
                  onPressed: widget.onOpenOccasions,
                ),
                ActionChip(
                  avatar: const Icon(Icons.notifications_none_rounded),
                  label: const Text('Reminders'),
                  onPressed: widget.onOpenReminders,
                ),
              ],
            ),
            const SizedBox(height: 16),
            yearView
                ? Column(
                    children: [
                      CalendarYearView(
                        year: displayed.year,
                        current: today,
                        selected: selected,
                        events: [
                          for (final e in visible)
                            (date: e.date, category: e.category),
                        ],
                        onYearChange: (delta) => setState(() {
                          final next = displayed.year + delta;
                          if (next >= 2020 && next <= 2035) {
                            displayed = DateTime(next, displayed.month);
                          }
                        }),
                        onPick: (d) {
                          setState(() {
                            yearView = false;
                            displayed = DateTime(d.year, d.month);
                            selected = d;
                          });
                          widget.onAgenda?.call(
                            d,
                            AgendaSession(items: visible.map(AgendaItem.new)),
                          );
                        },
                        onToday: _goToToday,
                      ),
                      const SizedBox(height: 16),
                      const CalendarLegend(),
                      const SizedBox(height: 24),
                      CalendarUpcoming(
                        events: upcoming,
                        showAll: showAll,
                        onToggle: () => setState(() => showAll = !showAll),
                        onEvent: _showEvent,
                      ),
                    ],
                  )
                : TogetherCard(
                    child: CalendarMonthView(
                      displayed: displayed,
                      selected: selected,
                      events: [
                        for (final e in visible)
                          (date: e.date, category: e.category),
                      ],
                      today: today,
                      onPick: (d) async {
                        setState(() {
                          selected = d;
                          displayed = DateTime(d.year, d.month);
                        });
                        if (widget.onAgenda != null) {
                          widget.onAgenda!(
                            d,
                            AgendaSession(items: visible.map(AgendaItem.new)),
                          );
                          return;
                        }
                        final dayEvents = visible
                            .where(
                              (event) => DateUtils.isSameDay(event.date, d),
                            )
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
                                      items: visible
                                          .map(AgendaItem.new)
                                          .toList(),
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
                      onMove: month,
                      onToday: _goToToday,
                    ),
                  ),
            if (!yearView) ...[
              const SizedBox(height: 12),
              CalendarFilterChips(
                selected: filter,
                onSelected: (value) => setState(() => filter = value),
              ),
              const SizedBox(height: 16),
              const CalendarLegend(),
              const SizedBox(height: 24),
              CalendarUpcoming(
                events: upcoming,
                showAll: showAll,
                onToggle: () => setState(() => showAll = !showAll),
                onEvent: _showEvent,
              ),
            ],
            if (demo) const CalendarOccasionCard(),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () =>
                  showTogetherModal<void>(context, _buildSourcesSheet),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Calendar sources'),
            ),
          ],
        ),
      ),
    );
  }

  void _scheduleExternalCalendarQuery(
    List<CalendarSourceConfiguration> configuredSources,
  ) {
    final enabled = configuredSources
        .where(
          (source) =>
              source.enabled &&
              source.state == CalendarSourceState.available &&
              source.providerId == 'android-calendar-provider',
        )
        .toList(growable: false);
    final from = DateTime(displayed.year, displayed.month);
    final to = DateTime(displayed.year, displayed.month + 1);
    final key =
        '${displayed.year}-${displayed.month}|${enabled.map((s) => s.providerScopedIdentity).join(',')}';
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
                final enable = await showTogetherModal<bool>(
                  context,
                  (modalContext) => AlertDialog(
                    title: const Text('Review calendar source'),
                    content: Text(
                      '“${source.displayName}” is available again. Enable it in Together?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(modalContext).pop(false),
                        child: const Text('Keep off'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(modalContext).pop(true),
                        child: const Text('Enable'),
                      ),
                    ],
                  ),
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
