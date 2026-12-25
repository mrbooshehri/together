import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../app/demo_configuration.dart';
import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import '../../l10n/app_localizations.dart';
import 'agenda_data.dart';
import '../calendar/calendar_event_details.dart';

class AgendaPage extends StatefulWidget {
  const AgendaPage({
    super.key,
    required this.initialDate,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
    this.clock,
    this.items,
    this.session,
    this.onSessionChanged,
  });
  final DateTime initialDate;
  final VoidCallback onBack, onProfile;
  final double bottomPadding;
  final DateTime Function()? clock;
  final List<AgendaItem>? items;
  final AgendaSession? session;
  final VoidCallback? onSessionChanged;
  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> with WidgetsBindingObserver {
  late final AgendaSession _session =
      widget.session ??
      AgendaSession(
        items:
            widget.items ??
            (DemoConfiguration.agenda
                ? demoAgenda((widget.clock ?? DateTime.now)())
                : const []),
      );
  List<AgendaItem> get items => _session.items;
  late DateTime selected = DateUtils.dateOnly(widget.initialDate);
  late DateTime _currentDay = _readToday();
  late bool _followsToday = DateUtils.isSameDay(selected, _currentDay);
  late DateTime stripStart = _initialStripStart();
  Timer? _midnightTimer;

  DateTime _readToday() =>
      DateUtils.dateOnly((widget.clock ?? DateTime.now)().toLocal());

  DateTime _initialStripStart() {
    final end = DateTime(
      _currentDay.year,
      _currentDay.month,
      _currentDay.day + 6,
    );
    return selected.isBefore(_currentDay) || selected.isAfter(end)
        ? selected
        : _currentDay;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final current = (widget.clock ?? DateTime.now)().toLocal();
    final midnight = DateTime(current.year, current.month, current.day + 1);
    _midnightTimer = Timer(
      midnight.difference(current) + const Duration(milliseconds: 100),
      _refreshCurrentDay,
    );
  }

  void _refreshCurrentDay() {
    if (!mounted) return;
    final next = _readToday();
    if (!DateUtils.isSameDay(_currentDay, next)) {
      final followedToday = _followsToday;
      setState(() {
        _currentDay = next;
        if (followedToday) {
          selected = next;
          stripStart = next;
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
  void didUpdateWidget(covariant AgendaPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clock != widget.clock) {
      final next = _readToday();
      final followedToday = _followsToday;
      _currentDay = next;
      if (followedToday) {
        selected = next;
        stripStart = next;
      }
      _scheduleMidnightRefresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final today = _currentDay;
    final dayItems = agendaForDay(items, selected);
    final actionable = dayItems.where((item) => item.actionable).length;
    final done = dayItems
        .where((item) => item.actionable && _session.isCompleted(item.id))
        .length;
    final muted = theme.extension<TogetherPalette>()!.secondaryText;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            math.max(
              widget.bottomPadding,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
          ),
          children: [
            TogetherSecondaryPageHeader(
              onBack: widget.onBack,
              onProfile: widget.onProfile,
            ),
            const SizedBox(height: 24),
            Text('Your day.', style: theme.textTheme.displayLarge),
            const SizedBox(height: 8),
            const Text('Make room for the little things.'),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat.EEEE(locale).format(selected),
                      style: theme.textTheme.headlineSmall,
                    ),
                    Text(
                      context.formatCalendarDate(
                        selected,
                        style: CalendarDateFormatStyle.long,
                        locale: locale,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
                if (!DateUtils.isSameDay(selected, today))
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => setState(() {
                        selected = today;
                        stripStart = selected;
                        _followsToday = true;
                      }),
                      borderRadius: BorderRadius.circular(TogetherRadius.pill),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          widthFactor: 1,
                          child: Container(
                            key: const ValueKey('agenda-today-pill'),
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 11),
                            decoration: BoxDecoration(
                              color: TogetherColors.sage,
                              borderRadius: BorderRadius.circular(
                                TogetherRadius.pill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: TogetherColors.ink,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppLocalizations.of(context)!.navToday,
                                  style: const TextStyle(
                                    color: TogetherColors.ink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final painter = TextPainter(
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                );
                var textWidth = 0.0;
                for (var i = 0; i < 7; i++) {
                  final date = DateTime(
                    stripStart.year,
                    stripStart.month,
                    stripStart.day + i,
                  );
                  painter.text = TextSpan(
                    text: DateFormat.E(locale).format(date),
                    style: theme.textTheme.bodyMedium,
                  );
                  painter.layout();
                  textWidth = math.max(textWidth, painter.width);
                }
                painter.dispose();
                final tileWidth = math.max(
                  (constraints.maxWidth - 24) / 7,
                  math.max(48.0, textWidth + 10),
                );
                return SingleChildScrollView(
                  key: const ValueKey('agenda-date-strip'),
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Builder(
                            builder: (context) {
                              final date = DateTime(
                                stripStart.year,
                                stripStart.month,
                                stripStart.day + i,
                              );
                              final active = DateUtils.isSameDay(
                                date,
                                selected,
                              );
                              final hasEvents = items.any(
                                (item) =>
                                    DateUtils.isSameDay(item.event.date, date),
                              );
                              final label = context.formatCalendarWeekdayDate(
                                date,
                                locale: locale,
                              );
                              return Padding(
                                padding: EdgeInsetsDirectional.only(
                                  end: i == 6 ? 0 : 4,
                                ),
                                child: Material(
                                  key: ValueKey(
                                    'agenda-date-${DateFormat('yyyy-MM-dd').format(date)}',
                                  ),
                                  color: active
                                      ? TogetherColors.ink
                                      : theme.colorScheme.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color:
                                          active &&
                                              theme.brightness ==
                                                  Brightness.dark
                                          ? theme.colorScheme.outline
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () => setState(() {
                                      selected = date;
                                      _followsToday = DateUtils.isSameDay(
                                        selected,
                                        _currentDay,
                                      );
                                    }),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Semantics(
                                      label: label,
                                      selected: active,
                                      button: true,
                                      excludeSemantics: true,
                                      child: SizedBox(
                                        width: tileWidth,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 8,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                DateFormat.E(locale)
                                                    .format(date),
                                                style: TextStyle(
                                                  color: active
                                                      ? TogetherColors.surface
                                                      : null,
                                                ),
                                              ),
                                              Text(
                                                '${context.calendarDateSystem.dayOf(date)}',
                                                style: TextStyle(
                                                  color: active
                                                      ? TogetherColors.surface
                                                      : null,
                                                ),
                                              ),
                                              SizedBox(
                                                height: 9,
                                                child: Center(
                                                  child: hasEvents
                                                      ? Container(
                                                          width: 6,
                                                          height: 6,
                                                          decoration: BoxDecoration(
                                                            color: active
                                                                ? TogetherColors
                                                                      .surface
                                                                : theme
                                                                      .colorScheme
                                                                      .primary,
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                        )
                                                      : null,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  '${dayItems.length} activities',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                if (actionable > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          '$done of $actionable completed',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TogetherCompletionProgress(
                        indicatorKey: const ValueKey(
                          'agenda-completion-progress',
                        ),
                        value: done / actionable,
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (dayItems.isEmpty)
              const TogetherEmptyState(
                icon: Icons.wb_sunny_outlined,
                title: 'A little breathing room.',
                description: 'Nothing scheduled for this day.',
              )
            else
              for (final group in AgendaGroup.values)
                if (dayItems.any((item) => agendaGroup(item) == group)) ...[
                  _AgendaSection(
                    group: group,
                    items: dayItems
                        .where((item) => agendaGroup(item) == group)
                        .toList(),
                    completedIds: _session,
                    onToggle: (item) {
                      setState(() => _session.toggle(item.id));
                      widget.onSessionChanged?.call();
                    },
                  ),
                  const SizedBox(height: 20),
                ],
          ],
        ),
      ),
    );
  }
}

class _AgendaSection extends StatelessWidget {
  const _AgendaSection({
    required this.group,
    required this.items,
    required this.completedIds,
    required this.onToggle,
  });
  final AgendaGroup group;
  final List<AgendaItem> items;
  final AgendaSession completedIds;
  final ValueChanged<AgendaItem> onToggle;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final (title, range, colors, icon) = switch (group) {
      AgendaGroup.allDay => (
        'All day',
        '',
        [const Color(0xFFE2E6E0), const Color(0xFFF1F2EE)],
        Icons.calendar_today_outlined,
      ),
      AgendaGroup.morning => (
        'Morning',
        use24 ? 'Before 12:00' : 'Before 12 PM',
        [const Color(0xFFC4DBC6), const Color(0xFFE5EBD9)],
        Icons.wb_twilight_outlined,
      ),
      AgendaGroup.afternoon => (
        'Afternoon',
        use24 ? '12:00 – 18:00' : '12 PM – 6 PM',
        [const Color(0xFFC3D9EF), const Color(0xFFE4EDF2)],
        Icons.wb_sunny_outlined,
      ),
      AgendaGroup.evening => (
        'Evening',
        use24 ? 'After 18:00' : 'After 6 PM',
        [const Color(0xFFE9DFC7), const Color(0xFFF5EFE4)],
        Icons.nights_stay_outlined,
      ),
      AgendaGroup.flexible => (
        'Flexible',
        'Any time',
        [const Color(0xFFE2E6E0), const Color(0xFFF1F2EE)],
        Icons.schedule_outlined,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: TogetherColors.ink,
                      ),
                    ),
                    if (range.isNotEmpty)
                      Text(
                        range,
                        style: const TextStyle(color: TogetherColors.ink),
                      ),
                  ],
                ),
              ),
              Icon(icon, color: TogetherColors.ink),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _AgendaCard(
              item: items[i],
              completed: completedIds.isCompleted(items[i].id),
              onToggle: () => onToggle(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _AgendaCard extends StatelessWidget {
  const _AgendaCard({
    required this.item,
    required this.completed,
    required this.onToggle,
  });
  final AgendaItem item;
  final bool completed;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final event = item.event;
    return Material(
      color: completed
          ? Color.alphaBlend(
              TogetherColors.sage.withValues(alpha: .25),
              Theme.of(context).colorScheme.surface,
            )
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showTogetherModal<void>(
          context,
          (_) => CalendarEventDetails(
            event: event,
            timeLabelOverride: item.flexible ? 'Flexible' : null,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      item.flexible
                          ? 'Flexible'
                          : event.time == null
                          ? AppLocalizations.of(context)!.calendarAllDay
                          : MaterialLocalizations.of(context).formatTimeOfDay(
                              event.time!,
                              alwaysUse24HourFormat:
                                  MediaQuery.alwaysUse24HourFormatOf(context),
                            ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .extension<TogetherPalette>()!
                            .secondaryText,
                      ),
                    ),
                  ),
                  if (item.actionable)
                    IconButton(
                      tooltip: completed
                          ? 'Mark ${event.title} incomplete'
                          : 'Complete ${event.title}',
                      onPressed: onToggle,
                      icon: Icon(
                        completed ? Icons.check_circle : Icons.circle_outlined,
                      ),
                    )
                  else
                    const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(Icons.chevron_right),
                    ),
                ],
              ),
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  decoration: completed ? TextDecoration.lineThrough : null,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: event.category.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      event.category.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .extension<TogetherPalette>()!
                            .secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
