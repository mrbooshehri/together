import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import '../tokens/tokens.dart';
import '../theme/together_theme.dart';
import '../modal.dart';
import 'components.dart'
    show
        TogetherButton,
        TogetherButtonVariant,
        TogetherInteractionFeedback,
        TogetherSegmentOption,
        TogetherSegmentedControl;
import 'period_navigator.dart';

/// A date-only range. Values are normalized to local calendar days by the
/// picker and remain null when an endpoint has not been selected.
@immutable
class TogetherDateRange {
  const TogetherDateRange({this.start, this.end});

  final DateTime? start;
  final DateTime? end;

  bool get isComplete => start != null && end != null;

  @override
  bool operator ==(Object other) =>
      other is TogetherDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

enum TogetherTimeFormatPreference { device, twelveHour, twentyFourHour }

enum TogetherTimePrecision { fiveMinutes, exact }

/// A start/end time interval. [crossesMidnight] is explicit and independent
/// from either endpoint being unset or set to midnight.
@immutable
class TogetherTimeInterval {
  const TogetherTimeInterval({
    this.start,
    this.end,
    this.crossesMidnight = false,
  });

  final TimeOfDay? start;
  final TimeOfDay? end;
  final bool crossesMidnight;
}

/// Shared outlined date field. The original string value and callback API are
/// retained for existing feature usages; [selectedDate] is available to new
/// controls that want the field itself to format the local date.
class TogetherDateField extends StatefulWidget {
  const TogetherDateField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    this.onPressed,
    this.error,
    this.enabled = true,
    this.required = false,
    this.onClear,
    this.clearLabel = 'Clear date',
    this.semanticLabel,
    this.readOnly = false,
    this.selectedDate,
    this.showShortcuts = false,
    this.firstDate,
    this.lastDate,
    this.onDateSelected,
  });

  final String label;
  final String? value;
  final DateTime? selectedDate;
  final String placeholder;
  final VoidCallback? onPressed;
  final ValueChanged<DateTime>? onDateSelected;
  final String? error;
  final bool enabled;
  final bool required;
  final bool readOnly;
  final VoidCallback? onClear;
  final String clearLabel;
  final String? semanticLabel;
  final bool showShortcuts;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<TogetherDateField> createState() => _TogetherDateFieldState();
}

class _TogetherDateFieldState extends State<TogetherDateField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final dateText = widget.selectedDate == null
        ? widget.value
        : context.formatCalendarDate(widget.selectedDate!);
    final effectiveText = dateText ?? widget.placeholder;
    final active = widget.enabled && !widget.readOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: widget.label, required: widget.required),
        const SizedBox(height: TogetherSpacing.x8),
        Focus(
          onFocusChange: (value) => setState(() => _focused = value),
          child: _DateTimeFieldControl(
            label: widget.label,
            semanticLabel: widget.semanticLabel,
            value: effectiveText,
            placeholder: widget.placeholder,
            isEmpty: dateText == null,
            leadingIcon: Icons.calendar_today_outlined,
            enabled: active,
            focused: _focused,
            onPressed: active ? _open : null,
            error: widget.error,
            palette: palette,
            clearLabel: widget.onClear == null ? null : widget.clearLabel,
            onClear: active && dateText != null ? widget.onClear : null,
          ),
        ),
        if (widget.error != null) ...[
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              widget.error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _open() async {
    if (widget.onDateSelected != null) {
      final today = _day(DateTime.now());
      final first = _day(widget.firstDate ?? DateTime(1));
      final last = _day(widget.lastDate ?? DateTime(9999, 12, 31));
      final candidate = _day(widget.selectedDate ?? today);
      final initial = candidate.isBefore(first)
          ? first
          : candidate.isAfter(last)
          ? last
          : candidate;
      final selected = await showTogetherDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: last,
        showShortcuts: widget.showShortcuts,
      );
      if (selected != null && mounted) widget.onDateSelected?.call(selected);
      return;
    }
    widget.onPressed?.call();
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.required});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: label,
      children: [
        if (required)
          TextSpan(
            text: ' *',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    ),
    style: Theme.of(context).textTheme.labelLarge,
  );
}

/// Shared geometry and trailing-action slot for outlined date/time fields.
/// The trailing slot remains 48 dp wide whether it contains Clear or a
/// directional affordance, so values do not shift when cleared.
class _DateTimeFieldControl extends StatelessWidget {
  const _DateTimeFieldControl({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.leadingIcon,
    required this.enabled,
    required this.focused,
    required this.onPressed,
    required this.error,
    required this.palette,
    this.semanticLabel,
    this.clearLabel,
    this.onClear,
    this.isEmpty,
  });

  final String label;
  final String value;
  final String placeholder;
  final IconData leadingIcon;
  final bool enabled;
  final bool focused;
  final VoidCallback? onPressed;
  final String? error;
  final TogetherPalette palette;
  final String? semanticLabel;
  final String? clearLabel;
  final VoidCallback? onClear;
  final bool? isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final empty = isEmpty ?? value == placeholder;
    final outline = error != null
        ? theme.colorScheme.error
        : focused
        ? palette.controlOutline
        : palette.border;
    final activeClear = enabled && onClear != null && clearLabel != null;
    return Semantics(
      label: semanticLabel ?? label,
      value: value,
      hint: error,
      button: onPressed != null,
      enabled: enabled,
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(TogetherRadius.small),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          canRequestFocus: enabled,
          borderRadius: BorderRadius.circular(TogetherRadius.small),
          child: Container(
            key: ValueKey('together-date-time-control-$label'),
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              border: Border.all(
                color: outline,
                width: focused && error == null ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  leadingIcon,
                  size: 20,
                  color: enabled
                      ? theme.colorScheme.onSurface
                      : palette.secondaryText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    softWrap: true,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: empty
                          ? palette.secondaryText
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: activeClear && !empty
                      ? IconButton(
                          tooltip: clearLabel,
                          onPressed: onClear,
                          constraints: const BoxConstraints.tightFor(
                            width: 48,
                            height: 48,
                          ),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close, size: 20),
                        )
                      : Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left
                              : Icons.chevron_right,
                          color: palette.secondaryText,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the approved provisional calendar in a root-level bottom sheet.
/// Existing call sites remain source-compatible; Cancel, drag dismissal and
/// Android Back all return null without changing their committed value.
Future<DateTime?> showTogetherDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  String purposeLabel = 'Select date',
  String cancelLabel = 'Cancel',
  String selectLabel = 'Select',
  String todayLabel = 'Today',
  String tomorrowLabel = 'Tomorrow',
  String nextWeekLabel = 'Next week',
  bool showShortcuts = false,
  SelectableDayPredicate? selectableDayPredicate,

  /// Retained for source compatibility. The approved calendar-sheet
  /// presentation has no alternate text-entry mode.
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
}) {
  assert(!firstDate.isAfter(lastDate));
  assert(!initialDate.isBefore(firstDate) && !initialDate.isAfter(lastDate));
  final textDirection = Directionality.of(context);
  final dateSystem = CalendarDateSystemScope.of(context);
  return showTogetherModal<DateTime>(
    context,
    (context) => Directionality(
      textDirection: textDirection,
      child: _TogetherDatePickerSheet(
        dateSystem: dateSystem,
        initialDate: _day(initialDate),
        firstDate: _day(firstDate),
        lastDate: _day(lastDate),
        currentDate: currentDate == null ? null : _day(currentDate),
        purposeLabel: purposeLabel,
        cancelLabel: cancelLabel,
        selectLabel: selectLabel,
        todayLabel: todayLabel,
        tomorrowLabel: tomorrowLabel,
        nextWeekLabel: nextWeekLabel,
        showShortcuts: showShortcuts,
        selectableDayPredicate: selectableDayPredicate,
      ),
    ),
  );
}

class _TogetherDatePickerSheet extends StatefulWidget {
  const _TogetherDatePickerSheet({
    required this.dateSystem,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.purposeLabel,
    required this.cancelLabel,
    required this.selectLabel,
    required this.todayLabel,
    required this.tomorrowLabel,
    required this.nextWeekLabel,
    required this.showShortcuts,
    this.currentDate,
    this.selectableDayPredicate,
  });
  final CalendarDateSystem dateSystem;
  final DateTime initialDate, firstDate, lastDate;
  final DateTime? currentDate;
  final String purposeLabel, cancelLabel, selectLabel;
  final String todayLabel, tomorrowLabel, nextWeekLabel;
  final bool showShortcuts;
  final SelectableDayPredicate? selectableDayPredicate;

  @override
  State<_TogetherDatePickerSheet> createState() =>
      _TogetherDatePickerSheetState();
}

class _TogetherDatePickerSheetState extends State<_TogetherDatePickerSheet> {
  late DateTime _selected;
  late DateTime _month;
  double _dragX = 0;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _month = _monthStart(_selected);
  }

  void _moveMonth(int delta) {
    final year = widget.dateSystem.yearOf(_month);
    final month = widget.dateSystem.monthOf(_month) + delta;
    final nextYear = month < 1
        ? year - 1
        : month > 12
        ? year + 1
        : year;
    final nextMonth = month < 1
        ? 12
        : month > 12
        ? 1
        : month;
    final next = widget.dateSystem.firstDayOfMonth(nextYear, nextMonth);
    final first = _monthStart(widget.firstDate);
    final last = _monthStart(widget.lastDate);
    if (next.isBefore(first) || next.isAfter(last)) return;
    setState(() => _month = next);
  }

  DateTime _monthStart(DateTime date) => widget.dateSystem.firstDayOfMonth(
    widget.dateSystem.yearOf(date),
    widget.dateSystem.monthOf(date),
  );

  bool _canSelect(DateTime date) =>
      !date.isBefore(widget.firstDate) &&
      !date.isAfter(widget.lastDate) &&
      (widget.selectableDayPredicate?.call(date) ?? true);

  void _shortcut(DateTime date) {
    final day = _day(date);
    if (_canSelect(day)) setState(() => _selected = day);
  }

  void _goToToday() {
    final today = _today();
    if (!_canSelect(today)) return;
    setState(() {
      _selected = today;
      _month = _monthStart(today);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * .94;
    final today = _today();
    final todayIsSelected = _sameDay(_selected, today);
    final todayIsDisplayed =
        widget.dateSystem.yearOf(_month) == widget.dateSystem.yearOf(today) &&
        widget.dateSystem.monthOf(_month) == widget.dateSystem.monthOf(today);
    final showToday = !todayIsSelected || !todayIsDisplayed;
    final canGoToToday = _canSelect(today);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  widget.purposeLabel,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TogetherCalendarMonth(
                      month: _month,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      currentDate: widget.currentDate,
                      showTodayShortcut: showToday,
                      todayLabel: canGoToToday
                          ? widget.todayLabel
                          : 'Today is outside the permitted date range',
                      onToday: canGoToToday ? _goToToday : null,
                      dateSystem: widget.dateSystem,
                      selectedDate: _selected,
                      selectableDayPredicate: widget.selectableDayPredicate,
                      onMonthChanged: (month) => setState(() => _month = month),
                      onHorizontalDragUpdate: (details) =>
                          _dragX += details.delta.dx,
                      onHorizontalDragEnd: (details) {
                        final signed =
                            Directionality.of(context) == TextDirection.rtl
                            ? -_dragX
                            : _dragX;
                        if (signed.abs() > 48 ||
                            (details.primaryVelocity ?? 0).abs() > 350) {
                          _moveMonth(signed < 0 ? 1 : -1);
                        }
                        _dragX = 0;
                      },
                      onDateSelected: (date) => setState(() {
                        _selected = date;
                        _month = _monthStart(date);
                      }),
                    ),
                    if (widget.showShortcuts)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _shortcutChip(
                              context,
                              widget.tomorrowLabel,
                              _today().add(const Duration(days: 1)),
                            ),
                            _shortcutChip(
                              context,
                              widget.nextWeekLabel,
                              _today().add(const Duration(days: 7)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TogetherButton(
                      label: widget.cancelLabel,
                      variant: TogetherButtonVariant.tertiary,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TogetherButton(
                      label: widget.selectLabel,
                      onPressed: () => Navigator.pop(context, _selected),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shortcutChip(BuildContext context, String label, DateTime date) {
    return ActionChip(
      label: Text(label),
      onPressed: _canSelect(_day(date)) ? () => _shortcut(date) : null,
      side: BorderSide(
        color: Theme.of(context).extension<TogetherPalette>()!.border,
      ),
    );
  }

  DateTime _today() => _day(widget.currentDate ?? DateTime.now());
}

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

/// A compact, seven-column calendar month grid shared by date and range
/// sheets. Month navigation is independent from the provisional selection.
class _TogetherCalendarMonth extends StatelessWidget {
  const _TogetherCalendarMonth({
    required this.month,
    this.dateSystem = CalendarDateSystem.gregorian,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.onMonthChanged,
    required this.onDateSelected,
    this.showTodayShortcut = false,
    this.todayLabel = 'Today',
    this.onToday,
    this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
    this.selectableDayPredicate,
    this.onHorizontalDragUpdate,
    this.onHorizontalDragEnd,
  });

  final DateTime month, firstDate, lastDate;
  final CalendarDateSystem dateSystem;
  final DateTime? currentDate, selectedDate, rangeStart, rangeEnd;
  final bool showTodayShortcut;
  final String todayLabel;
  final VoidCallback? onToday;
  final SelectableDayPredicate? selectableDayPredicate;
  final ValueChanged<DateTime> onMonthChanged, onDateSelected;
  final GestureDragUpdateCallback? onHorizontalDragUpdate;
  final GestureDragEndCallback? onHorizontalDragEnd;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final year = dateSystem.yearOf(month);
    final monthNumber = dateSystem.monthOf(month);
    final firstOfMonth = dateSystem.firstDayOfMonth(year, monthNumber);
    final daysInMonth = dateSystem.daysInMonth(year, monthNumber);
    // Together calendars share a Monday-first week across Calendar, Agenda,
    // Cycle, and every date-selection sheet, independent of locale defaults.
    const firstDayOfWeekIndex = DateTime.monday % 7;
    final firstWeekday = firstOfMonth.weekday % 7;
    final leadingDays = (firstWeekday - firstDayOfWeekIndex + 7) % 7;
    final weekCount = ((leadingDays + daysInMonth + 6) ~/ 7);
    final weekdayNames = localizations.narrowWeekdays;
    final previous = monthNumber == 1
        ? dateSystem.firstDayOfMonth(year - 1, 12)
        : dateSystem.firstDayOfMonth(year, monthNumber - 1);
    final next = monthNumber == 12
        ? dateSystem.firstDayOfMonth(year + 1, 1)
        : dateSystem.firstDayOfMonth(year, monthNumber + 1);
    final firstMonth = dateSystem.firstDayOfMonth(
      dateSystem.yearOf(firstDate),
      dateSystem.monthOf(firstDate),
    );
    final lastMonth = dateSystem.firstDayOfMonth(
      dateSystem.yearOf(lastDate),
      dateSystem.monthOf(lastDate),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  formatDateInCalendar(
                    month,
                    system: dateSystem,
                    locale: Localizations.localeOf(context).toString(),
                    style: CalendarDateFormatStyle.monthYear,
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TogetherPeriodNavigator(
                variant: TogetherPeriodSurface.month,
                previousLabel: localizations.previousMonthTooltip,
                nextLabel: localizations.nextMonthTooltip,
                showCurrentPeriodShortcut: showTodayShortcut,
                currentPeriodLabel: todayLabel,
                onCurrentPeriod: showTodayShortcut ? onToday : null,
                shortcutKeyPrefix: 'date-picker',
                onPrevious: previous.isBefore(firstMonth)
                    ? null
                    : () => onMonthChanged(previous),
                onNext: next.isAfter(lastMonth)
                    ? null
                    : () => onMonthChanged(next),
              ),
            ],
          ),
        ),
        GestureDetector(
          key: const ValueKey('together-calendar-swipe-area'),
          onHorizontalDragUpdate: onHorizontalDragUpdate,
          onHorizontalDragEnd: onHorizontalDragEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    for (var index = 0; index < 7; index++)
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: Center(
                            child: Text(
                              weekdayNames[(firstDayOfWeekIndex + index) % 7],
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                for (var week = 0; week < weekCount; week++)
                  Row(
                    key: ValueKey('together-calendar-week-$week'),
                    children: [
                      for (var weekday = 0; weekday < 7; weekday++)
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: _dayCell(
                              context,
                              localizations,
                              day: week * 7 + weekday - leadingDays + 1,
                              firstOfMonth: firstOfMonth,
                              daysInMonth: daysInMonth,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dayCell(
    BuildContext context,
    MaterialLocalizations localizations, {
    required int day,
    required DateTime firstOfMonth,
    required int daysInMonth,
  }) {
    if (day < 1 || day > daysInMonth) return const SizedBox.expand();
    final date = firstOfMonth.add(Duration(days: day - 1));
    final isEnabled =
        !date.isBefore(firstDate) &&
        !date.isAfter(lastDate) &&
        (selectableDayPredicate?.call(date) ?? true);
    final isSelected = selectedDate != null && _sameDay(date, selectedDate!);
    final isStart = rangeStart != null && _sameDay(date, rangeStart!);
    final isEnd = rangeEnd != null && _sameDay(date, rangeEnd!);
    final inRange =
        rangeStart != null &&
        rangeEnd != null &&
        !date.isBefore(rangeStart!) &&
        !date.isAfter(rangeEnd!);
    final isToday = currentDate != null && _sameDay(date, currentDate!);
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final selected = isSelected || isStart || isEnd;
    final showBand = inRange && !(isStart && isEnd);
    final rangeKey = ValueKey(
      'together-range-band-${date.year}-${date.month}-${date.day}',
    );
    return Semantics(
      label: formatDateInCalendar(
        date,
        system: dateSystem,
        locale: Localizations.localeOf(context).toString(),
        style: CalendarDateFormatStyle.long,
      ),
      button: true,
      selected: selected,
      enabled: isEnabled,
      child: Tooltip(
        message: formatDateInCalendar(
          date,
          system: dateSystem,
          locale: Localizations.localeOf(context).toString(),
          style: CalendarDateFormatStyle.long,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(TogetherRadius.small),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isEnabled ? () => onDateSelected(date) : null,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            overlayColor: TogetherInteractionFeedback.overlay(context),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                alignment: Alignment.center,
                children: [
                  if (showBand)
                    PositionedDirectional(
                      start: isStart ? null : 0,
                      end: isEnd ? null : 0,
                      top: 10,
                      bottom: 10,
                      child: SizedBox(
                        key: rangeKey,
                        width: isStart || isEnd
                            ? constraints.maxWidth / 2
                            : null,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(color: Color(0x66BCD3E9)),
                        ),
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? TogetherColors.sage
                          : Colors.transparent,
                      border: isToday && !selected
                          ? Border.all(color: TogetherColors.sage, width: 1.5)
                          : null,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      localizations.formatDecimal(day),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: !isEnabled
                            ? palette.secondaryText.withValues(alpha: .55)
                            : selected
                            ? TogetherColors.ink
                            : theme.colorScheme.onSurface,
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

/// Shared range field; the selected range is only committed after Apply.
class TogetherDateRangeField extends StatelessWidget {
  const TogetherDateRangeField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.enabled = true,
    this.error,
    this.currentDate,
  });

  final String label;
  final TogetherDateRange value;
  final String placeholder;
  final ValueChanged<TogetherDateRange?>? onChanged;
  final DateTime firstDate, lastDate;
  final DateTime? currentDate;
  final bool enabled;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final text = value.isComplete
        ? '${context.formatCalendarDate(value.start!)} – ${context.formatCalendarDate(value.end!)}'
        : placeholder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: label, required: false),
        const SizedBox(height: TogetherSpacing.x8),
        _DateTimeFieldControl(
          label: label,
          value: text,
          placeholder: placeholder,
          isEmpty: !value.isComplete,
          leadingIcon: Icons.date_range_outlined,
          enabled: enabled,
          focused: false,
          onPressed: enabled && onChanged != null
              ? () async {
                  final result = await showTogetherDateRangePicker(
                    context: context,
                    initialRange: value,
                    firstDate: firstDate,
                    lastDate: lastDate,
                    currentDate: currentDate,
                  );
                  if (result != null) onChanged?.call(result);
                }
              : null,
          error: error,
          palette: palette,
          clearLabel: 'Clear dates',
          onClear: enabled && value.isComplete
              ? () => onChanged?.call(null)
              : null,
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Provisional, confirm-to-apply shared date-range picker.
Future<TogetherDateRange?> showTogetherDateRangePicker({
  required BuildContext context,
  required TogetherDateRange initialRange,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  String title = 'Select dates',
  String startLabel = 'Start',
  String endLabel = 'End',
  String cancelLabel = 'Cancel',
  String confirmLabel = 'Apply',
}) {
  assert(!firstDate.isAfter(lastDate));
  final textDirection = Directionality.of(context);
  final dateSystem = CalendarDateSystemScope.of(context);
  return showTogetherModal<TogetherDateRange>(
    context,
    (context) => Directionality(
      textDirection: textDirection,
      child: _TogetherDateRangeSheet(
        dateSystem: dateSystem,
        initialRange: initialRange,
        firstDate: _day(firstDate),
        lastDate: _day(lastDate),
        currentDate: currentDate == null ? null : _day(currentDate),
        title: title,
        startLabel: startLabel,
        endLabel: endLabel,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
      ),
    ),
  );
}

class _TogetherDateRangeSheet extends StatefulWidget {
  const _TogetherDateRangeSheet({
    required this.dateSystem,
    required this.initialRange,
    required this.firstDate,
    required this.lastDate,
    required this.title,
    required this.startLabel,
    required this.endLabel,
    required this.cancelLabel,
    required this.confirmLabel,
    this.currentDate,
  });
  final CalendarDateSystem dateSystem;
  final TogetherDateRange initialRange;
  final DateTime firstDate, lastDate;
  final DateTime? currentDate;
  final String title, startLabel, endLabel, cancelLabel, confirmLabel;

  @override
  State<_TogetherDateRangeSheet> createState() =>
      _TogetherDateRangeSheetState();
}

class _TogetherDateRangeSheetState extends State<_TogetherDateRangeSheet> {
  DateTime? _start;
  DateTime? _end;
  bool _choosingEnd = false;
  late DateTime _month;
  double _dragX = 0;

  @override
  void initState() {
    super.initState();
    _start = widget.initialRange.start;
    _end = widget.initialRange.end;
    final visible = _start ?? widget.currentDate ?? DateTime.now();
    _month = _monthStart(visible);
  }

  void _moveMonth(int delta) {
    final year = widget.dateSystem.yearOf(_month);
    final month = widget.dateSystem.monthOf(_month) + delta;
    final nextYear = month < 1
        ? year - 1
        : month > 12
        ? year + 1
        : year;
    final nextMonth = month < 1
        ? 12
        : month > 12
        ? 1
        : month;
    final next = widget.dateSystem.firstDayOfMonth(nextYear, nextMonth);
    final first = _monthStart(widget.firstDate);
    final last = _monthStart(widget.lastDate);
    if (next.isBefore(first) || next.isAfter(last)) return;
    setState(() => _month = next);
  }

  DateTime _monthStart(DateTime date) => widget.dateSystem.firstDayOfMonth(
    widget.dateSystem.yearOf(date),
    widget.dateSystem.monthOf(date),
  );

  void _goToToday() {
    final today = _day(widget.currentDate ?? DateTime.now());
    if (today.isBefore(widget.firstDate) || today.isAfter(widget.lastDate)) {
      return;
    }
    setState(() {
      if (_choosingEnd && _start != null && !today.isBefore(_start!)) {
        _end = today;
      } else {
        _start = today;
        if (_end != null && _end!.isBefore(today)) _end = null;
        _choosingEnd = true;
      }
      _month = _monthStart(today);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final first = _day(widget.firstDate);
    final last = _day(widget.lastDate);
    final today = _day(widget.currentDate ?? DateTime.now());
    final draftDate = _choosingEnd ? _end : _start;
    final todayIsDisplayed =
        widget.dateSystem.yearOf(_month) == widget.dateSystem.yearOf(today) &&
        widget.dateSystem.monthOf(_month) == widget.dateSystem.monthOf(today);
    final showToday =
        draftDate == null || !_sameDay(draftDate, today) || !todayIsDisplayed;
    final todayIsSelectable =
        !today.isBefore(first) &&
        !today.isAfter(last) &&
        (!_choosingEnd || _start == null || !today.isBefore(_start!));
    final validRange =
        _start != null &&
        _end != null &&
        !_start!.isBefore(first) &&
        !_start!.isAfter(last) &&
        !_end!.isBefore(_start!) &&
        !_end!.isAfter(last);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .94,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(widget.title, style: theme.textTheme.titleLarge),
              ),
            ),
            TogetherSegmentedControl<String>(
              segments: [
                TogetherSegmentOption(
                  value: widget.startLabel,
                  label: widget.startLabel,
                ),
                TogetherSegmentOption(
                  value: widget.endLabel,
                  label: widget.endLabel,
                ),
              ],
              selected: _choosingEnd ? widget.endLabel : widget.startLabel,
              onSelected: (value) =>
                  setState(() => _choosingEnd = value == widget.endLabel),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TogetherCalendarMonth(
                      month: _month,
                      dateSystem: widget.dateSystem,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      currentDate: widget.currentDate,
                      showTodayShortcut: showToday,
                      todayLabel: todayIsSelectable
                          ? 'Today'
                          : 'Today is outside the permitted date range',
                      onToday: todayIsSelectable ? _goToToday : null,
                      selectableDayPredicate: (date) =>
                          !_choosingEnd ||
                          _start == null ||
                          !_day(date).isBefore(_start!),
                      rangeStart: _start,
                      rangeEnd: _end,
                      onMonthChanged: (month) => setState(() => _month = month),
                      onHorizontalDragUpdate: (details) =>
                          _dragX += details.delta.dx,
                      onHorizontalDragEnd: (details) {
                        final signed =
                            Directionality.of(context) == TextDirection.rtl
                            ? -_dragX
                            : _dragX;
                        if (signed.abs() > 48 ||
                            (details.primaryVelocity ?? 0).abs() > 350) {
                          _moveMonth(signed < 0 ? 1 : -1);
                        }
                        _dragX = 0;
                      },
                      onDateSelected: (date) => setState(() {
                        final selected = _day(date);
                        if (!_choosingEnd || _start == null) {
                          _start = selected;
                          if (_end != null && _end!.isBefore(selected)) {
                            _end = null;
                          }
                          _choosingEnd = true;
                          _month = _monthStart(selected);
                        } else {
                          _end = selected;
                        }
                      }),
                    ),
                    if (validRange)
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          20,
                          0,
                          20,
                          12,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: TogetherColors.blue.withValues(alpha: .3),
                            borderRadius: BorderRadius.circular(
                              TogetherRadius.small,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(TogetherSpacing.x12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    formatDateInCalendar(
                                      _start!,
                                      system: widget.dateSystem,
                                      locale: Localizations.localeOf(context)
                                          .toString(),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Icon(Icons.arrow_forward, size: 18),
                                ),
                                Expanded(
                                  child: Text(
                                    formatDateInCalendar(
                                      _end!,
                                      system: widget.dateSystem,
                                      locale: Localizations.localeOf(context)
                                          .toString(),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TogetherButton(
                      label: widget.cancelLabel,
                      variant: TogetherButtonVariant.tertiary,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TogetherButton(
                      label: widget.confirmLabel,
                      onPressed: validRange
                          ? () => Navigator.pop(
                              context,
                              TogetherDateRange(start: _start, end: _end),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared outlined time field. A null value is distinct from midnight.
class TogetherTimeField extends StatefulWidget {
  const TogetherTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onChanged,
    this.error,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.formatPreference = TogetherTimeFormatPreference.device,
    this.showClear = true,
    this.clearLabel = 'Clear time',
    this.initialPrecision = TogetherTimePrecision.fiveMinutes,
  });

  final String label;
  final TimeOfDay? value;
  final String placeholder;
  final ValueChanged<TimeOfDay?>? onChanged;
  final String? error;
  final bool enabled, readOnly, required, showClear;
  final String clearLabel;
  final TogetherTimeFormatPreference formatPreference;
  final TogetherTimePrecision initialPrecision;

  @override
  State<TogetherTimeField> createState() => _TogetherTimeFieldState();
}

class _TogetherTimeFieldState extends State<TogetherTimeField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final active =
        widget.enabled && !widget.readOnly && widget.onChanged != null;
    final text = widget.value == null
        ? widget.placeholder
        : formatTogetherTime(context, widget.value!, widget.formatPreference);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: widget.label, required: widget.required),
        const SizedBox(height: TogetherSpacing.x8),
        Focus(
          onFocusChange: (value) => setState(() => _focused = value),
          child: _DateTimeFieldControl(
            label: widget.label,
            value: text,
            placeholder: widget.placeholder,
            isEmpty: widget.value == null,
            leadingIcon: Icons.access_time,
            enabled: active,
            focused: _focused,
            onPressed: active
                ? () async {
                    final result = await showTogetherTimePicker(
                      context: context,
                      initialTime: widget.value ?? TimeOfDay.now(),
                      formatPreference: widget.formatPreference,
                      initialPrecision: widget.initialPrecision,
                    );
                    if (result != null && mounted) {
                      widget.onChanged?.call(result);
                    }
                  }
                : null,
            error: widget.error,
            palette: palette,
            clearLabel: widget.showClear ? widget.clearLabel : null,
            onClear: active && widget.showClear && widget.value != null
                ? () => widget.onChanged?.call(null)
                : null,
          ),
        ),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String formatTogetherTime(
  BuildContext context,
  TimeOfDay time,
  TogetherTimeFormatPreference preference,
) {
  final use24Hour = switch (preference) {
    TogetherTimeFormatPreference.device => MediaQuery.alwaysUse24HourFormatOf(
      context,
    ),
    TogetherTimeFormatPreference.twelveHour => false,
    TogetherTimeFormatPreference.twentyFourHour => true,
  };
  return MaterialLocalizations.of(context)
      .formatTimeOfDay(time, alwaysUse24HourFormat: use24Hour);
}

Future<TimeOfDay?> showTogetherTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String title = 'Select time',
  String cancelLabel = 'Cancel',
  String confirmLabel = 'Select',
  String exactEntryLabel = 'Enter exact time',
  String wheelLabel = 'Choose in five-minute steps',
  TogetherTimeFormatPreference formatPreference =
      TogetherTimeFormatPreference.device,
  TogetherTimePrecision initialPrecision = TogetherTimePrecision.fiveMinutes,
}) {
  final textDirection = Directionality.of(context);
  return showTogetherModal<TimeOfDay>(
    context,
    (context) => Directionality(
      textDirection: textDirection,
      child: _TogetherTimePickerSheet(
        initialTime: initialTime,
        title: title,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        exactEntryLabel: exactEntryLabel,
        wheelLabel: wheelLabel,
        formatPreference: formatPreference,
        initialPrecision: initialPrecision,
      ),
    ),
  );
}

class _TogetherTimePickerSheet extends StatefulWidget {
  const _TogetherTimePickerSheet({
    required this.initialTime,
    required this.title,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.exactEntryLabel,
    required this.wheelLabel,
    required this.formatPreference,
    required this.initialPrecision,
  });
  final TimeOfDay initialTime;
  final String title, cancelLabel, confirmLabel, exactEntryLabel, wheelLabel;
  final TogetherTimeFormatPreference formatPreference;
  final TogetherTimePrecision initialPrecision;

  @override
  State<_TogetherTimePickerSheet> createState() =>
      _TogetherTimePickerSheetState();
}

class _TogetherTimePickerSheetState extends State<_TogetherTimePickerSheet> {
  late TimeOfDay _selected = widget.initialTime;
  late TogetherTimePrecision _precision =
      widget.initialPrecision == TogetherTimePrecision.fiveMinutes &&
          widget.initialTime.minute % 5 != 0
      ? TogetherTimePrecision.exact
      : widget.initialPrecision;
  late DayPeriod _period = widget.initialTime.period;
  late final TextEditingController _hourInput;
  late final TextEditingController _minuteInput;
  late FixedExtentScrollController _hourWheel;
  late FixedExtentScrollController _minuteWheel;
  late FixedExtentScrollController _periodWheel;
  bool _controllersInitialized = false;
  String? _precisionError;

  @override
  void initState() {
    super.initState();
    _hourInput = TextEditingController();
    _minuteInput = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controllersInitialized) return;
    _syncInputs(_selected);
    _hourWheel = FixedExtentScrollController(
      initialItem: _hourIndex(_selected),
    );
    _minuteWheel = FixedExtentScrollController(
      initialItem: _selected.minute ~/ 5,
    );
    _periodWheel = FixedExtentScrollController(
      initialItem: _period == DayPeriod.pm ? 1 : 0,
    );
    _controllersInitialized = true;
  }

  bool get _use24 => switch (widget.formatPreference) {
    TogetherTimeFormatPreference.device => MediaQuery.alwaysUse24HourFormatOf(
      context,
    ),
    TogetherTimeFormatPreference.twelveHour => false,
    TogetherTimeFormatPreference.twentyFourHour => true,
  };

  int _hourIndex(TimeOfDay time) => _use24
      ? time.hour
      : (time.hourOfPeriod == 0 ? 11 : time.hourOfPeriod - 1);

  void _syncInputs(TimeOfDay time) {
    _hourInput.text =
        (_use24 ? time.hour : (time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod))
            .toString()
            .padLeft(2, '0');
    _minuteInput.text = time.minute.toString().padLeft(2, '0');
    _period = time.period;
  }

  void _setWheelTime(TimeOfDay time) {
    setState(() {
      _selected = time;
      _syncInputs(time);
      _precisionError = null;
    });
  }

  void _resetWheelControllers(TimeOfDay time) {
    if (!_controllersInitialized) return;
    assert(!_hourWheel.hasClients && !_minuteWheel.hasClients);
    _hourWheel.dispose();
    _minuteWheel.dispose();
    _periodWheel.dispose();
    _hourWheel = FixedExtentScrollController(initialItem: _hourIndex(time));
    _minuteWheel = FixedExtentScrollController(initialItem: time.minute ~/ 5);
    _periodWheel = FixedExtentScrollController(
      initialItem: time.period == DayPeriod.pm ? 1 : 0,
    );
  }

  void _updateWheel({int? hourIndex, int? minuteIndex, int? periodIndex}) {
    final old = _selected;
    final centeredHourIndex =
        hourIndex ??
        (_hourWheel.hasClients ? _hourWheel.selectedItem : _hourIndex(old));
    final visibleMinuteIndex = _minuteWheel.hasClients
        ? _minuteWheel.selectedItem
        : old.minute ~/ 5;
    final period = periodIndex == null
        ? _period
        : periodIndex == 1
        ? DayPeriod.pm
        : DayPeriod.am;
    final hour24 = _hourFromWheelIndex(centeredHourIndex, period);
    final minute = (minuteIndex ?? visibleMinuteIndex) * 5;
    _period = period;
    _setWheelTime(TimeOfDay(hour: hour24, minute: minute));
  }

  int _hourFromWheelIndex(int index, DayPeriod period) {
    if (_use24) return index;
    // The 12-hour wheel is zero-based (index 0 shows 1, index 11 shows 12).
    // Convert its centered item to display-hour form before AM/PM conversion.
    final displayHour = index + 1;
    return (displayHour % 12) + (period == DayPeriod.pm ? 12 : 0);
  }

  TimeOfDay _settledWheelTime() {
    final hourIndex = _hourWheel.hasClients
        ? _hourWheel.selectedItem
        : _hourIndex(_selected);
    final minuteIndex = _minuteWheel.hasClients
        ? _minuteWheel.selectedItem
        : _selected.minute ~/ 5;
    final period = !_use24 && _periodWheel.hasClients
        ? (_periodWheel.selectedItem == 1 ? DayPeriod.pm : DayPeriod.am)
        : _selected.period;
    return TimeOfDay(
      hour: _hourFromWheelIndex(hourIndex, period),
      minute: minuteIndex * 5,
    );
  }

  void _onExactChanged() {
    final hour = int.tryParse(_hourInput.text);
    final minute = int.tryParse(_minuteInput.text);
    final maxHour = _use24 ? 23 : 12;
    if (hour == null ||
        minute == null ||
        hour < (_use24 ? 0 : 1) ||
        hour > maxHour ||
        minute < 0 ||
        minute > 59) {
      setState(() => _precisionError = 'Enter a valid hour and minute.');
      return;
    }
    final hour24 = _use24
        ? hour
        : (hour % 12) + (_period == DayPeriod.pm ? 12 : 0);
    setState(() {
      _selected = TimeOfDay(hour: hour24, minute: minute);
      _precisionError = null;
    });
  }

  void _choosePeriod(DayPeriod period) {
    _period = period;
    if (_precision == TogetherTimePrecision.exact) {
      final hour = int.tryParse(_hourInput.text);
      final minute = int.tryParse(_minuteInput.text);
      if (hour == null ||
          minute == null ||
          hour < 1 ||
          hour > 12 ||
          minute > 59) {
        setState(() => _precisionError = 'Enter a valid hour and minute.');
        return;
      }
      setState(() {
        _selected = TimeOfDay(
          hour: (hour % 12) + (period == DayPeriod.pm ? 12 : 0),
          minute: minute,
        );
        _precisionError = null;
      });
      return;
    }
    setState(() {
      _selected = TimeOfDay(
        hour: (_selected.hour % 12) + (period == DayPeriod.pm ? 12 : 0),
        minute: _selected.minute,
      );
    });
  }

  void _changePrecision(TogetherTimePrecision value) {
    if (value == _precision) return;
    if (_precision == TogetherTimePrecision.exact &&
        value == TogetherTimePrecision.fiveMinutes &&
        _precisionError != null) {
      return;
    }
    if (value == TogetherTimePrecision.fiveMinutes &&
        _selected.minute % 5 != 0) {
      setState(
        () => _precisionError = 'This minute is not on a 5-minute step. Keep Exact or change the minute first.',
      );
      return;
    }
    if (value == TogetherTimePrecision.fiveMinutes) {
      // The wheel subtree was removed while Exact was visible. Recreate its
      // controllers from the authoritative draft so each newly attached wheel
      // starts at the same centered item without a post-layout correction.
      _resetWheelControllers(_selected);
    }
    setState(() {
      if (value == TogetherTimePrecision.exact) _syncInputs(_selected);
      _precision = value;
      _precisionError = null;
    });
  }

  @override
  void dispose() {
    _hourInput.dispose();
    _minuteInput.dispose();
    if (_controllersInitialized) {
      _hourWheel.dispose();
      _minuteWheel.dispose();
      _periodWheel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final minutesValid = _precision == TogetherTimePrecision.exact
        ? _precisionError == null && int.tryParse(_minuteInput.text) != null
        : true;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: _pickerMaxHeight(media)),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                _timePrecisionControl(_precision, _changePrecision),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_precision == TogetherTimePrecision.fiveMinutes)
                          _TogetherTimeWheel(
                            key: const ValueKey('shared-time-wheel'),
                            value: _selected,
                            use24Hour: _use24,
                            hourController: _hourWheel,
                            minuteController: _minuteWheel,
                            periodController: _periodWheel,
                            onChanged: _updateWheel,
                          )
                        else ...[
                          _ExactTimeFields(
                            key: const ValueKey('exact-time-fields'),
                            hourController: _hourInput,
                            minuteController: _minuteInput,
                            use24Hour: _use24,
                            period: _period,
                            onPeriodChanged: _choosePeriod,
                            onChanged: _onExactChanged,
                          ),
                          if (_precisionError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _precisionError!,
                                key: const ValueKey('time-precision-error'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _pickerFooter(
                  context,
                  cancelLabel: widget.cancelLabel,
                  confirmLabel: widget.confirmLabel,
                  onCancel: () => Navigator.pop(context),
                  onConfirm: () => Navigator.pop(
                    context,
                    _precision == TogetherTimePrecision.fiveMinutes
                        ? _settledWheelTime()
                        : _selected,
                  ),
                  canConfirm: minutesValid,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _timePrecisionControl(
  TogetherTimePrecision selected,
  ValueChanged<TogetherTimePrecision> onSelected,
) => TogetherSegmentedControl<TogetherTimePrecision>(
  semanticLabel: 'Time precision',
  segments: const [
    TogetherSegmentOption(
      value: TogetherTimePrecision.fiveMinutes,
      label: '5 min',
    ),
    TogetherSegmentOption(value: TogetherTimePrecision.exact, label: 'Exact'),
  ],
  selected: selected,
  onSelected: onSelected,
  animateSelection: true,
  trackColor: const Color(0x33C5DECB),
  selectedColor: TogetherColors.sage,
  selectedForegroundColor: TogetherColors.ink,
);

double _pickerMaxHeight(MediaQueryData media) =>
    (media.size.height - media.viewInsets.bottom - 24).clamp(
      200.0,
      media.size.height,
    );

Widget _pickerFooter(
  BuildContext context, {
  required String cancelLabel,
  required String confirmLabel,
  required VoidCallback onCancel,
  required VoidCallback onConfirm,
  bool canConfirm = true,
}) => Padding(
  padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 0),
  child: Row(
    children: [
      Expanded(
        child: TogetherButton(
          label: cancelLabel,
          variant: TogetherButtonVariant.tertiary,
          onPressed: onCancel,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: TogetherButton(
          label: confirmLabel,
          onPressed: canConfirm ? onConfirm : null,
        ),
      ),
    ],
  ),
);

class _TogetherTimeWheel extends StatelessWidget {
  const _TogetherTimeWheel({
    super.key,
    required this.value,
    required this.use24Hour,
    required this.hourController,
    required this.minuteController,
    required this.periodController,
    required this.onChanged,
  });

  final TimeOfDay value;
  final bool use24Hour;
  final FixedExtentScrollController hourController;
  final FixedExtentScrollController minuteController;
  final FixedExtentScrollController periodController;
  final void Function({int? hourIndex, int? minuteIndex, int? periodIndex})
  onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hourSelected = _wheelIndex(value.hour, use24Hour);
    final minuteSelected = value.minute ~/ 5;
    final periodSelected = value.period == DayPeriod.pm ? 1 : 0;
    Widget picker({
      required String label,
      required String keyPrefix,
      required FixedExtentScrollController controller,
      required int count,
      required int selectedIndex,
      required String Function(int) text,
      required ValueChanged<int> onSelected,
    }) => Semantics(
      label: label,
      child: CupertinoPicker(
        key: ValueKey('together-time-wheel-$keyPrefix-column'),
        scrollController: controller,
        itemExtent: 44,
        backgroundColor: Colors.transparent,
        selectionOverlay: const SizedBox.shrink(),
        onSelectedItemChanged: onSelected,
        children: [
          for (var index = 0; index < count; index++)
            Center(
              child: AnimatedDefaultTextStyle(
                key: ValueKey('together-time-wheel-$keyPrefix-item-$index'),
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
                style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: index == selectedIndex ? 26 : 20,
                  fontWeight: index == selectedIndex
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: theme.colorScheme.onSurface.withValues(
                    alpha: index == selectedIndex ? 1 : 0.72,
                  ),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                child: Text(text(index)),
              ),
            ),
        ],
      ),
    );
    final direction = Directionality.of(context);
    return SizedBox(
      key: const ValueKey('together-time-wheel'),
      height: 220,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              key: const ValueKey('together-time-wheel-selection-band'),
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: TogetherColors.sage.withValues(alpha: .28),
                borderRadius: BorderRadius.circular(TogetherRadius.medium),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              textDirection: direction,
              children: [
                Expanded(
                  child: picker(
                    label: 'Hour',
                    keyPrefix: 'hour',
                    controller: hourController,
                    count: use24Hour ? 24 : 12,
                    selectedIndex: hourSelected,
                    text: (i) => use24Hour
                        ? i.toString().padLeft(2, '0')
                        : (i + 1).toString(),
                    onSelected: (i) => onChanged(hourIndex: i),
                  ),
                ),
                Text(':', style: theme.textTheme.titleLarge),
                Expanded(
                  child: picker(
                    label: 'Minute',
                    keyPrefix: 'minute',
                    controller: minuteController,
                    count: 12,
                    selectedIndex: minuteSelected,
                    text: (i) => (i * 5).toString().padLeft(2, '0'),
                    onSelected: (i) => onChanged(minuteIndex: i),
                  ),
                ),
                if (!use24Hour)
                  Expanded(
                    child: picker(
                      label: 'AM/PM',
                      keyPrefix: 'period',
                      controller: periodController,
                      count: 2,
                      selectedIndex: periodSelected,
                      text: (i) => i == 0 ? 'AM' : 'PM',
                      onSelected: (i) => onChanged(periodIndex: i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

int _wheelIndex(int hour, bool use24Hour) =>
    use24Hour ? hour : (hour % 12 == 0 ? 11 : (hour % 12) - 1);

class _ExactTimeFields extends StatelessWidget {
  const _ExactTimeFields({
    super.key,
    required this.hourController,
    required this.minuteController,
    required this.use24Hour,
    required this.period,
    required this.onPeriodChanged,
    required this.onChanged,
  });

  final TextEditingController hourController;
  final TextEditingController minuteController;
  final bool use24Hour;
  final DayPeriod period;
  final ValueChanged<DayPeriod> onPeriodChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact =
          constraints.maxWidth < 350 ||
          MediaQuery.textScalerOf(context).scale(14) >= 19;
      final theme = Theme.of(context);
      Widget field(TextEditingController controller, String key) => SizedBox(
        height: 76,
        child: TextField(
          key: ValueKey(key),
          controller: controller,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: controller == hourController
                ? (use24Hour ? '09' : '09')
                : '00',
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerLow,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(TogetherRadius.medium),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(TogetherRadius.medium),
              borderSide: BorderSide(color: TogetherColors.sage, width: 2),
            ),
          ),
        ),
      );
      final hourField = Expanded(
        child: field(hourController, 'exact-time-hour'),
      );
      final minuteField = Expanded(
        child: field(minuteController, 'exact-time-minute'),
      );
      final numericFields = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          hourField,
          SizedBox(
            width: 28,
            child: Center(
              child: Text(':', style: theme.textTheme.headlineMedium),
            ),
          ),
          minuteField,
        ],
      );
      final periodControl = TogetherSegmentedControl<DayPeriod>(
        semanticLabel: 'AM or PM',
        segments: const [
          TogetherSegmentOption(value: DayPeriod.am, label: 'AM'),
          TogetherSegmentOption(value: DayPeriod.pm, label: 'PM'),
        ],
        selected: period,
        onSelected: onPeriodChanged,
        trackColor: const Color(0x33C5DECB),
        selectedColor: TogetherColors.sage,
        selectedForegroundColor: TogetherColors.ink,
      );
      Widget periodOption(DayPeriod value, String label) {
        final selected = period == value;
        return Semantics(
          button: true,
          selected: selected,
          inMutuallyExclusiveGroup: true,
          label: label,
          child: Material(
            color: selected
                ? TogetherColors.sage
                : theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onPeriodChanged(value),
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              overlayColor: TogetherInteractionFeedback.overlay(context),
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? TogetherColors.ink
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      final verticalPeriod = Column(
        children: [
          periodOption(DayPeriod.am, 'AM'),
          const SizedBox(height: 4),
          periodOption(DayPeriod.pm, 'PM'),
        ],
      );
      final labelStyle = theme.textTheme.labelLarge;
      if (use24Hour) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Hour', style: labelStyle)),
                const SizedBox(width: 28),
                Expanded(child: Text('Minute', style: labelStyle)),
              ],
            ),
            const SizedBox(height: 6),
            numericFields,
          ],
        );
      }
      if (compact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Hour', style: labelStyle)),
                const SizedBox(width: 28),
                Expanded(child: Text('Minute', style: labelStyle)),
              ],
            ),
            const SizedBox(height: 6),
            numericFields,
            const SizedBox(height: 8),
            periodControl,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Hour', style: labelStyle)),
              const SizedBox(width: 28),
              Expanded(child: Text('Minute', style: labelStyle)),
              const SizedBox(width: 12),
              const SizedBox(width: 96, child: Text('AM / PM')),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: numericFields),
              const SizedBox(width: 12),
              SizedBox(width: 56, child: verticalPeriod),
            ],
          ),
        ],
      );
    },
  );
}

/// A unified provisional interval editor. [allowOvernight] is explicit; when
/// false, an end preceding start cannot be confirmed.
Future<TogetherTimeInterval?> showTogetherTimeIntervalPicker({
  required BuildContext context,
  required TogetherTimeInterval initialValue,
  bool allowOvernight = false,
  String title = 'Select time interval',
  String startLabel = 'Start time',
  String endLabel = 'End time',
  String cancelLabel = 'Cancel',
  String confirmLabel = 'Apply',
  TogetherTimeFormatPreference formatPreference =
      TogetherTimeFormatPreference.device,
}) {
  final textDirection = Directionality.of(context);
  return showTogetherModal<TogetherTimeInterval>(
    context,
    (context) => Directionality(
      textDirection: textDirection,
      child: _TogetherTimeIntervalSheet(
        initialValue: initialValue,
        allowOvernight: allowOvernight,
        title: title,
        startLabel: startLabel,
        endLabel: endLabel,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        formatPreference: formatPreference,
      ),
    ),
  );
}

class _TogetherTimeIntervalSheet extends StatefulWidget {
  const _TogetherTimeIntervalSheet({
    required this.initialValue,
    required this.allowOvernight,
    required this.title,
    required this.startLabel,
    required this.endLabel,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.formatPreference,
  });
  final TogetherTimeInterval initialValue;
  final bool allowOvernight;
  final String title, startLabel, endLabel, cancelLabel, confirmLabel;
  final TogetherTimeFormatPreference formatPreference;
  @override
  State<_TogetherTimeIntervalSheet> createState() =>
      _TogetherTimeIntervalSheetState();
}

class _TogetherTimeIntervalSheetState
    extends State<_TogetherTimeIntervalSheet> {
  TimeOfDay? _start;
  TimeOfDay? _end;
  late bool _overnight;
  int _activeEndpoint = 0;
  TogetherTimePrecision _precision = TogetherTimePrecision.fiveMinutes;
  late final TextEditingController _hourInput;
  late final TextEditingController _minuteInput;
  late final FixedExtentScrollController _hourWheel;
  late final FixedExtentScrollController _minuteWheel;
  late final FixedExtentScrollController _periodWheel;
  bool _controllersInitialized = false;
  late DayPeriod _period;
  String? _inputError;
  String? _precisionError;

  @override
  void initState() {
    super.initState();
    _start = widget.initialValue.start;
    _end = widget.initialValue.end;
    _overnight = widget.initialValue.crossesMidnight;
    if ((_start != null && _start!.minute % 5 != 0) ||
        (_end != null && _end!.minute % 5 != 0)) {
      _precision = TogetherTimePrecision.exact;
    }
    _period = (_activeValue ?? TimeOfDay.now()).period;
    _hourInput = TextEditingController();
    _minuteInput = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controllersInitialized) return;
    _syncInputs(_activeValue ?? TimeOfDay.now());
    final active = _activeValue ?? TimeOfDay.now();
    _hourWheel = FixedExtentScrollController(initialItem: _hourIndex(active));
    _minuteWheel = FixedExtentScrollController(initialItem: active.minute ~/ 5);
    _periodWheel = FixedExtentScrollController(
      initialItem: active.period == DayPeriod.pm ? 1 : 0,
    );
    _controllersInitialized = true;
  }

  TimeOfDay? get _activeValue => _activeEndpoint == 0 ? _start : _end;

  bool get _use24 => switch (widget.formatPreference) {
    TogetherTimeFormatPreference.device => MediaQuery.alwaysUse24HourFormatOf(
      context,
    ),
    TogetherTimeFormatPreference.twelveHour => false,
    TogetherTimeFormatPreference.twentyFourHour => true,
  };

  int _minuteOfDay(TimeOfDay value) => value.hour * 60 + value.minute;

  bool get _valid =>
      _start != null &&
      _end != null &&
      (_overnight || _minuteOfDay(_end!) >= _minuteOfDay(_start!));

  int _hourIndex(TimeOfDay time) => _use24
      ? time.hour
      : (time.hourOfPeriod == 0 ? 11 : time.hourOfPeriod - 1);

  TimeOfDay get _wheelValue => _activeValue ?? TimeOfDay.now();

  void _syncInputs(TimeOfDay value) {
    _hourInput.text =
        (_use24
                ? value.hour
                : (value.hourOfPeriod == 0 ? 12 : value.hourOfPeriod))
            .toString();
    _minuteInput.text = value.minute.toString().padLeft(2, '0');
    _period = value.period;
  }

  TimeOfDay? _parsedInput() {
    final hour = int.tryParse(_hourInput.text);
    final minute = int.tryParse(_minuteInput.text);
    if (hour == null || minute == null) return null;
    if (minute > 59 || hour > (_use24 ? 23 : 12) || (!_use24 && hour < 1)) {
      return null;
    }
    return TimeOfDay(
      hour: _use24 ? hour : (hour % 12) + (_period == DayPeriod.pm ? 12 : 0),
      minute: minute,
    );
  }

  void _selectEndpoint(int endpoint) {
    if (endpoint == _activeEndpoint) return;
    setState(() {
      _activeEndpoint = endpoint;
      _period = (_activeValue ?? TimeOfDay.now()).period;
      _syncInputs(_activeValue ?? TimeOfDay.now());
      _inputError = null;
      _precisionError = null;
    });
    if (!_controllersInitialized) return;
    final value = _wheelValue;
    _hourWheel.jumpToItem(_hourIndex(value));
    _minuteWheel.jumpToItem(value.minute ~/ 5);
    _periodWheel.jumpToItem(value.period == DayPeriod.pm ? 1 : 0);
  }

  void _setActiveTime(TimeOfDay value, {bool syncInputs = true}) {
    setState(() {
      if (_activeEndpoint == 0) {
        _start = value;
      } else {
        _end = value;
      }
      _period = value.period;
      if (syncInputs) _syncInputs(value);
      _inputError = null;
      _precisionError = null;
    });
  }

  void _updateWheel({int? hourIndex, int? minuteIndex, int? periodIndex}) {
    final current = _wheelValue;
    final displayHour =
        hourIndex ??
        (_use24
            ? current.hour
            : (current.hourOfPeriod == 0 ? 11 : current.hourOfPeriod - 1));
    final period = periodIndex == null
        ? _period
        : periodIndex == 1
        ? DayPeriod.pm
        : DayPeriod.am;
    final hour = _use24
        ? displayHour
        : (displayHour % 12) + (period == DayPeriod.pm ? 12 : 0);
    final minute = (minuteIndex ?? current.minute ~/ 5) * 5;
    _setActiveTime(TimeOfDay(hour: hour, minute: minute));
  }

  void _exactChanged() {
    final value = _parsedInput();
    if (value == null) {
      setState(() => _inputError = 'Enter a valid hour and minute.');
      return;
    }
    _setActiveTime(value, syncInputs: false);
  }

  void _changePrecision(TogetherTimePrecision value) {
    if (value == _precision) return;
    if (_inputError != null) return;
    if (value == TogetherTimePrecision.fiveMinutes &&
        _activeValue != null &&
        _activeValue!.minute % 5 != 0) {
      setState(
        () => _precisionError = 'This minute is not on a 5-minute step. Keep Exact or change the minute first.',
      );
      return;
    }
    setState(() {
      if (value == TogetherTimePrecision.exact) {
        _syncInputs(_activeValue ?? TimeOfDay.now());
      }
      _precision = value;
      _precisionError = null;
    });
  }

  void _changePeriod(DayPeriod period) {
    if (_precision == TogetherTimePrecision.exact) {
      _period = period;
      final value = _parsedInput();
      if (value == null) {
        setState(() => _inputError = 'Enter a valid hour and minute.');
      } else {
        _setActiveTime(value);
      }
      return;
    }
    final current = _activeValue ?? TimeOfDay.now();
    _setActiveTime(
      TimeOfDay(
        hour: (current.hour % 12) + (period == DayPeriod.pm ? 12 : 0),
        minute: current.minute,
      ),
    );
  }

  @override
  void dispose() {
    _hourInput.dispose();
    _minuteInput.dispose();
    if (_controllersInitialized) {
      _hourWheel.dispose();
      _minuteWheel.dispose();
      _periodWheel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final missingEndpoint = _start == null
        ? 0
        : _end == null
        ? 1
        : null;
    final canApply =
        _valid &&
        (_precision != TogetherTimePrecision.exact ||
            (_inputError == null && _precisionError == null));
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: _pickerMaxHeight(media)),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TimeEndpointTile(
                        label: widget.startLabel,
                        value: _start,
                        selected: _activeEndpoint == 0,
                        formatPreference: widget.formatPreference,
                        onTap: () => _selectEndpoint(0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimeEndpointTile(
                        label: widget.endLabel,
                        value: _end,
                        selected: _activeEndpoint == 1,
                        formatPreference: widget.formatPreference,
                        onTap: () => _selectEndpoint(1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (missingEndpoint != null)
                  Text(
                    'Choose a ${missingEndpoint == 0 ? 'start' : 'end'} time to complete the interval.',
                    key: const ValueKey('active-interval-endpoint-summary'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: 8),
                _timePrecisionControl(_precision, _changePrecision),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_precision == TogetherTimePrecision.fiveMinutes)
                          _TogetherTimeWheel(
                            key: const ValueKey('shared-time-wheel'),
                            value: _wheelValue,
                            use24Hour: _use24,
                            hourController: _hourWheel,
                            minuteController: _minuteWheel,
                            periodController: _periodWheel,
                            onChanged: _updateWheel,
                          )
                        else ...[
                          _ExactTimeFields(
                            key: ValueKey(
                              'exact-interval-fields-$_activeEndpoint',
                            ),
                            hourController: _hourInput,
                            minuteController: _minuteInput,
                            use24Hour: _use24,
                            period: _period,
                            onPeriodChanged: _changePeriod,
                            onChanged: _exactChanged,
                          ),
                          if (_inputError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _inputError!,
                                key: const ValueKey('interval-input-error'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                              ),
                            ),
                          if (_precisionError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _precisionError!,
                                key: const ValueKey('interval-precision-error'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (widget.allowOvernight)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('This interval crosses midnight'),
                    value: _overnight,
                    onChanged: (value) =>
                        setState(() => _overnight = value ?? false),
                  ),
                const SizedBox(height: 12),
                _pickerFooter(
                  context,
                  cancelLabel: widget.cancelLabel,
                  confirmLabel: widget.confirmLabel,
                  onCancel: () => Navigator.pop(context),
                  onConfirm: () => Navigator.pop(
                    context,
                    TogetherTimeInterval(
                      start: _start,
                      end: _end,
                      crossesMidnight: _overnight,
                    ),
                  ),
                  canConfirm: canApply,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeEndpointTile extends StatelessWidget {
  const _TimeEndpointTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.formatPreference,
    required this.onTap,
  });

  final String label;
  final TimeOfDay? value;
  final bool selected;
  final TogetherTimeFormatPreference formatPreference;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    return Semantics(
      label: label,
      value: value == null
          ? 'Not selected'
          : formatTogetherTime(context, value!, formatPreference),
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey(
            'interval-endpoint-${label.toLowerCase().replaceAll(' ', '-')}',
          ),
          onTap: onTap,
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected
                  ? TogetherColors.sage.withValues(alpha: .28)
                  : theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(TogetherRadius.medium),
              border: Border.all(
                color: selected ? palette.controlOutline : palette.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  value == null
                      ? 'Choose time'
                      : formatTogetherTime(context, value!, formatPreference),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared outlined start/end interval field. Unset endpoints remain null.
class TogetherTimeIntervalField extends StatelessWidget {
  const TogetherTimeIntervalField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.allowOvernight = false,
    this.enabled = true,
    this.error,
    this.formatPreference = TogetherTimeFormatPreference.device,
  });
  final String label;
  final TogetherTimeInterval value;
  final ValueChanged<TogetherTimeInterval?>? onChanged;
  final bool allowOvernight, enabled;
  final String? error;
  final TogetherTimeFormatPreference formatPreference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final text =
        '${value.start == null ? '—' : formatTogetherTime(context, value.start!, formatPreference)} – ${value.end == null ? '—' : formatTogetherTime(context, value.end!, formatPreference)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: label, required: false),
        const SizedBox(height: TogetherSpacing.x8),
        _DateTimeFieldControl(
          label: label,
          value: text,
          placeholder: text,
          isEmpty: value.start == null && value.end == null,
          leadingIcon: Icons.access_time,
          enabled: enabled,
          focused: false,
          onPressed: enabled && onChanged != null
              ? () async {
                  final result = await showTogetherTimeIntervalPicker(
                    context: context,
                    initialValue: value,
                    allowOvernight: allowOvernight,
                    formatPreference: formatPreference,
                  );
                  if (result != null) onChanged?.call(result);
                }
              : null,
          error: error,
          palette: palette,
        ),
        if (error != null) ...[
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
