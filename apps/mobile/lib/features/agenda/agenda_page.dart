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
import '../../domain/calendar_week.dart';
import 'agenda_data.dart';
import '../calendar/calendar_event_details.dart';
import '../calendar/calendar_category.dart';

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
  Timer? _midnightTimer;

  DateTime _readToday() =>
      DateUtils.dateOnly((widget.clock ?? DateTime.now)().toLocal());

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

  void _moveWeek(int delta) {
    final next = DateTime(
      selected.year,
      selected.month,
      selected.day + delta * 7,
    );
    setState(() {
      selected = next;
      _followsToday = DateUtils.isSameDay(selected, _currentDay);
    });
  }

  void _goToToday() {
    setState(() {
      selected = _currentDay;
      _followsToday = true;
    });
  }

  String _weekLabel(
    DateTime weekStart,
    CalendarDateSystem system,
    String locale,
  ) {
    final weekEnd = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 6,
    );
    return formatCalendarWeekRange(
      weekStart,
      weekEnd,
      system: system,
      locale: locale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final today = _currentDay;
    final weekStart = calendarWeekStart(selected);
    final showToday =
        !DateUtils.isSameDay(selected, today) ||
        !DateUtils.isSameDay(weekStart, calendarWeekStart(today));
    final dateSystem = context.calendarDateSystem;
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
            TogetherCard(
              key: const ValueKey('agenda-week-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final label = _weekLabel(weekStart, dateSystem, locale);
                      final minimumRangeWidth = MediaQuery.textScalerOf(context)
                          .scale(112);
                      final fullRange =
                          '${formatDateInCalendar(weekStart, system: dateSystem, locale: locale, style: CalendarDateFormatStyle.long)} – '
                          '${formatDateInCalendar(DateTime(weekStart.year, weekStart.month, weekStart.day + 6), system: dateSystem, locale: locale, style: CalendarDateFormatStyle.long)}';
                      final navigator = TogetherPeriodNavigator(
                        variant: TogetherPeriodSurface.week,
                        previousLabel: 'Previous week',
                        nextLabel: 'Next week',
                        showCurrentPeriodShortcut: showToday,
                        currentPeriodLabel: 'Go to today',
                        shortcutKeyPrefix: 'agenda',
                        onPrevious: () => _moveWeek(-1),
                        onNext: () => _moveWeek(1),
                        onCurrentPeriod: _goToToday,
                      );
                      if (constraints.maxWidth >=
                          144 + TogetherSpacing.x8 + minimumRangeWidth) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Semantics(
                                key: const ValueKey(
                                  'agenda-week-range-semantics',
                                ),
                                label: fullRange,
                                child: ExcludeSemantics(
                                  child: Text(
                                    key: const ValueKey(
                                      'agenda-week-range-label',
                                    ),
                                    label,
                                    maxLines: 2,
                                    softWrap: true,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: TogetherSpacing.x8),
                            navigator,
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            key: const ValueKey('agenda-week-range-semantics'),
                            label: fullRange,
                            child: ExcludeSemantics(
                              child: Text(
                                key: const ValueKey('agenda-week-range-label'),
                                label,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ),
                          const SizedBox(height: TogetherSpacing.x8),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: navigator,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = TogetherSpacing.x4;
                      final cellWidth = (constraints.maxWidth - gap * 6) / 7;
                      final scale = MediaQuery.textScalerOf(context);
                      final cellHeight = math.max(
                        60.0,
                        scale.scale(18) + scale.scale(14) + 20,
                      );
                      final narrowWeekdays =
                          cellWidth < 42 || scale.scale(14) / 14 > 1.4;
                      return AnimatedSwitcher(
                        key: const ValueKey('agenda-date-strip'),
                        duration: TogetherMotion.shouldReduce(context)
                            ? Duration.zero
                            : TogetherMotion.fast,
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: Row(
                          key: ValueKey(
                            'agenda-week-${weekStart.toIso8601String()}',
                          ),
                          children: [
                            for (var index = 0; index < 7; index++) ...[
                              if (index > 0) const SizedBox(width: gap),
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final date = DateTime(
                                      weekStart.year,
                                      weekStart.month,
                                      weekStart.day + index,
                                    );
                                    final active = DateUtils.isSameDay(
                                      date,
                                      selected,
                                    );
                                    final currentDay = DateUtils.isSameDay(
                                      date,
                                      today,
                                    );
                                    final categories = CalendarCategory.values
                                        .where(
                                          (category) => items.any(
                                            (item) =>
                                                DateUtils.isSameDay(
                                                  item.event.date,
                                                  date,
                                                ) &&
                                                item.event.category == category,
                                          ),
                                        )
                                        .toList(growable: false);
                                    final label = context
                                        .formatCalendarWeekdayDate(
                                          date,
                                          locale: locale,
                                        );
                                    return Semantics(
                                      key: ValueKey(
                                        'agenda-date-${DateFormat('yyyy-MM-dd').format(date)}',
                                      ),
                                      label: label,
                                      selected: active,
                                      button: true,
                                      child: Material(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        clipBehavior: Clip.antiAlias,
                                        child: InkWell(
                                          onTap: () => setState(() {
                                            selected = date;
                                            _followsToday = DateUtils.isSameDay(
                                              selected,
                                              _currentDay,
                                            );
                                          }),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          overlayColor:
                                              TogetherInteractionFeedback.overlay(
                                                context,
                                              ),
                                          child: AnimatedContainer(
                                            duration:
                                                TogetherMotion.shouldReduce(
                                                  context,
                                                )
                                                ? Duration.zero
                                                : TogetherMotion.fast,
                                            key: ValueKey(
                                              'agenda-date-cell-${DateFormat('yyyy-MM-dd').format(date)}',
                                            ),
                                            height: cellHeight,
                                            decoration: BoxDecoration(
                                              color: active
                                                  ? TogetherColors.sage
                                                  : theme.colorScheme.surface,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: currentDay && !active
                                                  ? Border.all(
                                                      color:
                                                          TogetherColors.sage,
                                                      width: 1.5,
                                                    )
                                                  : null,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 2,
                                              vertical: 4,
                                            ),
                                            child: Stack(
                                              clipBehavior: Clip.hardEdge,
                                              children: [
                                                Positioned(
                                                  top: 0,
                                                  left: 0,
                                                  right: 0,
                                                  child: Center(
                                                    child: Text(
                                                      narrowWeekdays
                                                          ? DateFormat.EEEEE(
                                                              locale,
                                                            ).format(date)
                                                          : DateFormat.E(locale)
                                                                .format(date),
                                                      maxLines: 1,
                                                      style: theme
                                                          .textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                            color: active
                                                                ? TogetherColors
                                                                      .ink
                                                                : null,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                Positioned.fill(
                                                  top: 18,
                                                  bottom: 10,
                                                  child: Center(
                                                    child: Text(
                                                      '${dateSystem.dayOf(date)}',
                                                      style: theme
                                                          .textTheme
                                                          .titleSmall
                                                          ?.copyWith(
                                                            color: active
                                                                ? TogetherColors
                                                                      .ink
                                                                : null,
                                                            fontWeight: active
                                                                ? FontWeight
                                                                      .w700
                                                                : null,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  left: 0,
                                                  right: 0,
                                                  bottom: 0,
                                                  height: 8,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      for (final category
                                                          in categories)
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 1,
                                                              ),
                                                          child: Container(
                                                            key: ValueKey(
                                                              'agenda-marker-${DateFormat('yyyy-MM-dd').format(date)}-${category.name}',
                                                            ),
                                                            width: 4,
                                                            height: 4,
                                                            decoration:
                                                                BoxDecoration(
                                                                  color: category
                                                                      .color,
                                                                  shape: BoxShape
                                                                      .circle,
                                                                ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  dayItems.length == 1
                      ? '1 scheduled event'
                      : '${dayItems.length} scheduled events',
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
    if (group == AgendaGroup.allDay) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('All day', style: theme.textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x12),
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(height: TogetherSpacing.x8),
            _AgendaCard(
              item: items[index],
              completed: completedIds.isCompleted(items[index].id),
              showTime: false,
              onToggle: () => onToggle(items[index]),
            ),
          ],
        ],
      );
    }
    final (title, range, colors, icon) = switch (group) {
      AgendaGroup.allDay => throw StateError('All day was handled above.'),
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
              showTime: true,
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
    required this.showTime,
    required this.onToggle,
  });
  final AgendaItem item;
  final bool completed;
  final bool showTime;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final icon = TogetherIconography.of(switch (event.category) {
      CalendarCategory.occasion => TogetherSymbol.partyPopper,
      CalendarCategory.plan => TogetherSymbol.clipboardList,
      CalendarCategory.care => TogetherSymbol.handHeart,
      CalendarCategory.reminder => TogetherSymbol.alarmClock,
      CalendarCategory.calendar => TogetherSymbol.calendarDays,
    });
    return Material(
      color: completed
          ? Color.alphaBlend(
              TogetherColors.sage.withValues(alpha: .25),
              Theme.of(context).colorScheme.surface,
            )
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        overlayColor: TogetherInteractionFeedback.overlay(context),
        onTap: () => showTogetherModal<void>(
          context,
          (_) => CalendarEventDetails(
            event: event,
            timeLabelOverride: item.flexible ? 'Flexible' : null,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: event.category.color.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(TogetherRadius.medium),
                ),
                child: Icon(
                  icon,
                  color: event.category.color,
                  size: TogetherIcons.inline,
                ),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showTime)
                      Text(
                        item.flexible
                            ? 'Flexible'
                            : MaterialLocalizations.of(context).formatTimeOfDay(
                                event.time!,
                                alwaysUse24HourFormat:
                                    MediaQuery.alwaysUse24HourFormatOf(context),
                              ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    Text(
                      event.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: TogetherSpacing.x4),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: event.category.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: TogetherSpacing.x4),
                        Flexible(
                          child: Text(
                            event.category.label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
                ),
              SizedBox(
                width: 32,
                child: Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
