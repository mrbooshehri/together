import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../app/demo_configuration.dart';
import 'calendar/calendar_category.dart';
import 'calendar/calendar_components.dart';
import 'calendar/calendar_daily_sheet.dart';
import 'calendar/calendar_upcoming.dart';
import 'calendar/calendar_fixtures.dart';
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
    this.clock,
    this.demoSettings,
  });
  final VoidCallback onProfile;
  final void Function(DateTime, AgendaSession)? onAgenda;
  final double bottomPadding;
  final DateTime Function()? clock;
  final DemoSettings? demoSettings;
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late final DateTime today = (widget.clock ?? DateTime.now)();
  late DateTime displayed = DateTime(today.year, today.month);
  late DateTime selected = DateTime(today.year, today.month, today.day);
  bool yearView = false;
  String filter = 'All';
  bool showAll = false;
  bool get demo => (widget.demoSettings ?? DemoConfiguration.current).calendar;
  late final List<String> availableSources = demo
      ? const [
          'Together activities',
          'Personal calendar — Example',
          'Work calendar — Example',
        ]
      : const ['Together activities'];
  late final Set<String> sources = availableSources.toSet();
  void month(int delta) => setState(() {
    final next = DateTime(displayed.year, displayed.month + delta);
    if (next.year < 2020 || next.year > 2035) return;
    displayed = next;
    selected = DateTime(displayed.year, displayed.month, 1);
  });
  void _goToToday() {
    final now = (widget.clock ?? DateTime.now)();
    setState(() {
      displayed = DateTime(now.year, now.month);
      selected = DateUtils.dateOnly(now);
    });
  }

  void _showEvent(CalendarEvent event) {
    showTogetherModal<void>(context, (_) => CalendarEventDetails(event: event));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final sample = demo
        ? CalendarDemoFixtures.events(today)
        : <CalendarEvent>[];
    final visible =
        sample
            .where(
              (event) =>
                  sources.contains(event.source) &&
                  switch (filter) {
                    'Occasions' => event.category == CalendarCategory.occasion,
                    'Plans' => event.category == CalendarCategory.plan,
                    'Care' => event.category == CalendarCategory.care,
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
            const SizedBox(height: 28),
            CalendarModeControls(
              year: displayed.year,
              yearView: yearView,
              onYearViewChanged: (value) => setState(() => yearView = value),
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
                        onPick: (d) => setState(() {
                          yearView = false;
                          displayed = DateTime(d.year, d.month);
                          selected = d;
                        }),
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
                        final dayEvents = visible
                            .where(
                              (event) => DateUtils.isSameDay(event.date, d),
                            )
                            .toList();
                        if (dayEvents.isEmpty) return;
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
              onPressed: () => showTogetherModal<void>(
                context,
                (_) => StatefulBuilder(
                  builder: (context, updateSheet) => CalendarSourcesSheet(
                    sources: availableSources,
                    isDemo: demo,
                    selected: sources,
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
                ),
              ),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Calendar sources'),
            ),
          ],
        ),
      ),
    );
  }
}
