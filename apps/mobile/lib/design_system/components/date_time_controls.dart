import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../tokens/tokens.dart';
import '../theme/together_theme.dart';
import 'components.dart'
    show
        TogetherButton,
        TogetherButtonVariant,
        TogetherSegmentOption,
        TogetherSegmentedControl;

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
        : MaterialLocalizations.of(context)
              .formatMediumDate(widget.selectedDate!);
    final effectiveText = dateText ?? widget.placeholder;
    final active = widget.enabled && !widget.readOnly;
    final surface = theme.colorScheme.surface;
    final outline = widget.error != null
        ? theme.colorScheme.error
        : _focused
        ? palette.controlOutline
        : palette.border;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: widget.label, required: widget.required),
        const SizedBox(height: TogetherSpacing.x8),
        Focus(
          onFocusChange: (value) => setState(() => _focused = value),
          child: Semantics(
            label: widget.semanticLabel ?? widget.label,
            value: effectiveText,
            hint: widget.error,
            button: true,
            readOnly: widget.readOnly,
            enabled:
                active &&
                (widget.onPressed != null || widget.onDateSelected != null),
            child: Material(
              color: surface,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: InkWell(
                onTap: active ? _open : null,
                canRequestFocus: active,
                borderRadius: BorderRadius.circular(TogetherRadius.small),
                child: InputDecorator(
                  isEmpty: dateText == null,
                  isFocused: _focused,
                  decoration: InputDecoration(
                    enabled: active,
                    errorText: null,
                    filled: true,
                    fillColor: surface,
                    contentPadding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      8,
                      8,
                      8,
                    ),
                    border: _dateBorder(outline),
                    enabledBorder: _dateBorder(outline),
                    focusedBorder: _dateBorder(palette.controlOutline, 1.5),
                    disabledBorder: _dateBorder(palette.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                        color: active
                            ? theme.colorScheme.onSurface
                            : palette.secondaryText,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          effectiveText,
                          softWrap: true,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: dateText == null
                                ? palette.secondaryText
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (widget.onClear != null && dateText != null && active)
                        IconButton(
                          tooltip: widget.clearLabel,
                          onPressed: widget.onClear,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: const Icon(Icons.close, size: 20),
                        )
                      else
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left
                              : Icons.chevron_right,
                          color: palette.secondaryText,
                        ),
                    ],
                  ),
                ),
              ),
            ),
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

OutlineInputBorder _dateBorder(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(TogetherRadius.small),
      borderSide: BorderSide(color: color, width: width),
    );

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
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  return showModalBottomSheet<DateTime>(
    context: rootContext,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(rootContext).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(TogetherRadius.sheet),
      ),
    ),
    builder: (context) => _TogetherDatePickerSheet(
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
  );
}

class _TogetherDatePickerSheet extends StatefulWidget {
  const _TogetherDatePickerSheet({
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
    _month = DateTime(_selected.year, _selected.month);
  }

  void _moveMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    final first = DateTime(widget.firstDate.year, widget.firstDate.month);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (next.isBefore(first) || next.isAfter(last)) return;
    setState(() => _month = next);
  }

  bool _canSelect(DateTime date) =>
      !date.isBefore(widget.firstDate) &&
      !date.isAfter(widget.lastDate) &&
      (widget.selectableDayPredicate?.call(date) ?? true);

  void _shortcut(DateTime date) {
    final day = _day(date);
    if (_canSelect(day)) setState(() => _selected = day);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * .94;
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
                        _month = DateTime(date.year, date.month);
                      }),
                    ),
                    if (widget.showShortcuts)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _shortcutChip(context, widget.todayLabel, _today()),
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

/// A compact, seven-column Gregorian month grid shared by date and range
/// sheets. Month navigation is independent from the provisional selection.
class _TogetherCalendarMonth extends StatelessWidget {
  const _TogetherCalendarMonth({
    required this.month,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.onMonthChanged,
    required this.onDateSelected,
    this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
    this.selectableDayPredicate,
    this.onHorizontalDragUpdate,
    this.onHorizontalDragEnd,
  });

  final DateTime month, firstDate, lastDate;
  final DateTime? currentDate, selectedDate, rangeStart, rangeEnd;
  final SelectableDayPredicate? selectableDayPredicate;
  final ValueChanged<DateTime> onMonthChanged, onDateSelected;
  final GestureDragUpdateCallback? onHorizontalDragUpdate;
  final GestureDragEndCallback? onHorizontalDragEnd;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final direction = Directionality.of(context);
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstWeekday = firstOfMonth.weekday % 7;
    final leadingDays =
        (firstWeekday - localizations.firstDayOfWeekIndex + 7) % 7;
    final weekCount = ((leadingDays + daysInMonth + 6) ~/ 7);
    final weekdayNames = localizations.narrowWeekdays;
    final previous = DateTime(month.year, month.month - 1);
    final next = DateTime(month.year, month.month + 1);
    final firstMonth = DateTime(firstDate.year, firstDate.month);
    final lastMonth = DateTime(lastDate.year, lastDate.month);
    final previousIcon = direction == TextDirection.rtl
        ? Icons.chevron_right
        : Icons.chevron_left;
    final nextIcon = direction == TextDirection.rtl
        ? Icons.chevron_left
        : Icons.chevron_right;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: localizations.previousMonthTooltip,
                onPressed: previous.isBefore(firstMonth)
                    ? null
                    : () => onMonthChanged(previous),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(previousIcon),
              ),
              Expanded(
                child: Text(
                  localizations.formatMonthYear(month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: localizations.nextMonthTooltip,
                onPressed: next.isAfter(lastMonth)
                    ? null
                    : () => onMonthChanged(next),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(nextIcon),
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
                              weekdayNames[(localizations.firstDayOfWeekIndex +
                                      index) %
                                  7],
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                for (var week = 0; week < weekCount; week++)
                  Row(
                    children: [
                      for (var weekday = 0; weekday < 7; weekday++)
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: _dayCell(
                              context,
                              localizations,
                              day: week * 7 + weekday - leadingDays + 1,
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
    required int daysInMonth,
  }) {
    if (day < 1 || day > daysInMonth) return const SizedBox.expand();
    final date = DateTime(month.year, month.month, day);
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
    return Semantics(
      label: localizations.formatFullDate(date),
      button: true,
      selected: selected,
      enabled: isEnabled,
      child: Tooltip(
        message: localizations.formatFullDate(date),
        child: Material(
          color: inRange && !selected
              ? TogetherColors.blue.withValues(alpha: .42)
              : Colors.transparent,
          child: InkWell(
            onTap: isEnabled ? () => onDateSelected(date) : null,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? TogetherColors.sage : Colors.transparent,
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
        ? '${MaterialLocalizations.of(context).formatMediumDate(value.start!)} – ${MaterialLocalizations.of(context).formatMediumDate(value.end!)}'
        : placeholder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: label, required: false),
        const SizedBox(height: TogetherSpacing.x8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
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
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  alignment: AlignmentDirectional.centerStart,
                  side: BorderSide(
                    color: error == null
                        ? palette.controlOutline
                        : theme.colorScheme.error,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.date_range_outlined, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: value.isComplete
                              ? null
                              : palette.secondaryText,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            if (value.isComplete && enabled)
              IconButton(
                tooltip: 'Clear dates',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => onChanged?.call(null),
                icon: const Icon(Icons.close, size: 20),
              ),
          ],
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
  final root = Navigator.of(context, rootNavigator: true).context;
  return showModalBottomSheet<TogetherDateRange>(
    context: root,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(root).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(TogetherRadius.sheet),
      ),
    ),
    builder: (context) => _TogetherDateRangeSheet(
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
  );
}

class _TogetherDateRangeSheet extends StatefulWidget {
  const _TogetherDateRangeSheet({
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
    _month = DateTime(visible.year, visible.month);
  }

  void _moveMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    final first = DateTime(widget.firstDate.year, widget.firstDate.month);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (next.isBefore(first) || next.isAfter(last)) return;
    setState(() => _month = next);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final first = _day(widget.firstDate);
    final last = _day(widget.lastDate);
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
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      currentDate: widget.currentDate,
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
                          _month = DateTime(selected.year, selected.month);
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
                                    localizations.formatMediumDate(_start!),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Icon(Icons.arrow_forward, size: 18),
                                ),
                                Expanded(
                                  child: Text(
                                    localizations.formatMediumDate(_end!),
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
    final outline = widget.error != null
        ? theme.colorScheme.error
        : _focused
        ? palette.controlOutline
        : palette.border;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: widget.label, required: widget.required),
        const SizedBox(height: TogetherSpacing.x8),
        Focus(
          onFocusChange: (value) => setState(() => _focused = value),
          child: Semantics(
            label: widget.label,
            value: text,
            hint: widget.error,
            button: true,
            readOnly: widget.readOnly,
            enabled: active,
            child: Material(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: InkWell(
                onTap: active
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
                child: InputDecorator(
                  isEmpty: widget.value == null,
                  isFocused: _focused,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                    contentPadding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      8,
                      8,
                      8,
                    ),
                    border: _dateBorder(outline),
                    enabledBorder: _dateBorder(outline),
                    focusedBorder: _dateBorder(palette.controlOutline, 1.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: widget.value == null
                                ? palette.secondaryText
                                : null,
                          ),
                        ),
                      ),
                      if (active && widget.showClear && widget.value != null)
                        IconButton(
                          tooltip: widget.clearLabel,
                          onPressed: () => widget.onChanged?.call(null),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: const Icon(Icons.close, size: 20),
                        )
                      else
                        Icon(Icons.chevron_right, color: palette.secondaryText),
                    ],
                  ),
                ),
              ),
            ),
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
  final root = Navigator.of(context, rootNavigator: true).context;
  return showModalBottomSheet<TimeOfDay>(
    context: root,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(root).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(TogetherRadius.sheet),
      ),
    ),
    builder: (context) => _TogetherTimePickerSheet(
      initialTime: initialTime,
      title: title,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      exactEntryLabel: exactEntryLabel,
      wheelLabel: wheelLabel,
      formatPreference: formatPreference,
      initialPrecision: initialPrecision,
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
  late TimeOfDay _selected =
      widget.initialPrecision == TogetherTimePrecision.fiveMinutes
      ? TimeOfDay(
          hour: widget.initialTime.hour,
          minute: (widget.initialTime.minute ~/ 5) * 5,
        )
      : widget.initialTime;
  late TogetherTimePrecision _precision = widget.initialPrecision;
  late bool _pm;
  late final TextEditingController _exactController;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  late final FixedExtentScrollController _periodController;
  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();
    _pm = widget.initialTime.period == DayPeriod.pm;
    _exactController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controllersInitialized) return;
    _exactController.text = _formatExact(_selected);
    _hourController = FixedExtentScrollController(
      initialItem: _hourIndex(_selected),
    );
    _minuteController = FixedExtentScrollController(
      initialItem: _selected.minute ~/ 5,
    );
    _periodController = FixedExtentScrollController(initialItem: _pm ? 1 : 0);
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

  void _updateWheel({int? hourIndex, int? minuteIndex, int? periodIndex}) {
    setState(() {
      if (periodIndex != null) _pm = periodIndex == 1;
      final hour = hourIndex == null
          ? _selected.hour
          : _use24
          ? hourIndex
          : (hourIndex + 1) % 12;
      final minute = (minuteIndex ?? (_selected.minute ~/ 5)) * 5;
      final adjusted = !_use24 ? (hour % 12) + (_pm ? 12 : 0) : hour;
      _selected = TimeOfDay(hour: adjusted, minute: minute);
      _exactController.text = _formatExact(_selected);
    });
  }

  String _formatExact(TimeOfDay value) {
    final minute = value.minute.toString().padLeft(2, '0');
    if (_use24) return '${value.hour.toString().padLeft(2, '0')}:$minute';
    final hour = value.hourOfPeriod == 0 ? 12 : value.hourOfPeriod;
    return '$hour:$minute ${value.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  bool _readExact() {
    final match = _use24
        ? RegExp(r'^(\d{1,2}):(\d{2})$')
              .firstMatch(_exactController.text.trim())
        : RegExp(
            r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
            caseSensitive: false,
          ).firstMatch(_exactController.text.trim());
    if (match == null) return false;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (minute > 59) return false;
    if (_use24) {
      if (hour > 23) return false;
    } else {
      if (hour < 1 || hour > 12) return false;
      hour %= 12;
      if (match.group(3)!.toUpperCase() == 'PM') hour += 12;
    }
    setState(() => _selected = TimeOfDay(hour: hour, minute: minute));
    return true;
  }

  @override
  void dispose() {
    _exactController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final height = (media.size.height * .72 - keyboardInset).clamp(
      240.0,
      media.size.height,
    );
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height),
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
              SegmentedButton<TogetherTimePrecision>(
                segments: [
                  ButtonSegment(
                    value: TogetherTimePrecision.fiveMinutes,
                    label: Text(widget.wheelLabel),
                  ),
                  ButtonSegment(
                    value: TogetherTimePrecision.exact,
                    label: Text(widget.exactEntryLabel),
                  ),
                ],
                selected: {_precision},
                onSelectionChanged: (values) {
                  if (_precision == TogetherTimePrecision.exact &&
                      !_readExact()) {
                    return;
                  }
                  setState(() => _precision = values.first);
                },
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_precision == TogetherTimePrecision.fiveMinutes)
                        SizedBox(
                          height: 190,
                          child: Row(
                            children: [
                              Expanded(
                                child: _wheel(
                                  controller: _hourController,
                                  count: _use24 ? 24 : 12,
                                  label: 'Hour',
                                  text: (i) => _use24
                                      ? i.toString().padLeft(2, '0')
                                      : (i + 1).toString(),
                                  changed: (i) => _updateWheel(hourIndex: i),
                                ),
                              ),
                              Text(':', style: theme.textTheme.headlineMedium),
                              Expanded(
                                child: _wheel(
                                  controller: _minuteController,
                                  count: 12,
                                  label: 'Minute',
                                  text: (i) =>
                                      (i * 5).toString().padLeft(2, '0'),
                                  changed: (i) => _updateWheel(minuteIndex: i),
                                ),
                              ),
                              if (!_use24)
                                Expanded(
                                  child: _wheel(
                                    controller: _periodController,
                                    count: 2,
                                    label: 'Period',
                                    text: (i) => i == 0 ? 'AM' : 'PM',
                                    changed: (i) =>
                                        _updateWheel(periodIndex: i),
                                  ),
                                ),
                            ],
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: TextField(
                            controller: _exactController,
                            keyboardType: TextInputType.datetime,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText: _use24 ? 'HH:mm' : 'h:mm AM/PM',
                              hintText: _use24 ? '09:32' : '9:32 PM',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          formatTogetherTime(
                            context,
                            _selected,
                            widget.formatPreference,
                          ),
                          style: theme.textTheme.titleLarge,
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
                        onPressed:
                            _precision == TogetherTimePrecision.exact &&
                                !_isExactValid
                            ? null
                            : () {
                                if (_precision == TogetherTimePrecision.exact &&
                                    !_readExact()) {
                                  return;
                                }
                                Navigator.pop(context, _selected);
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _isExactValid {
    final match = _use24
        ? RegExp(r'^(\d{1,2}):(\d{2})$')
              .firstMatch(_exactController.text.trim())
        : RegExp(
            r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
            caseSensitive: false,
          ).firstMatch(_exactController.text.trim());
    if (match == null) return false;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    return (_use24 ? hour <= 23 : hour >= 1 && hour <= 12) && minute <= 59;
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required String label,
    required String Function(int) text,
    required ValueChanged<int> changed,
  }) => Semantics(
    label: label,
    child: CupertinoPicker(
      scrollController: controller,
      itemExtent: 44,
      selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(
        capEndEdge: false,
      ),
      onSelectedItemChanged: changed,
      children: [
        for (var index = 0; index < count; index++)
          Center(child: Text(text(index))),
      ],
    ),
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
  final root = Navigator.of(context, rootNavigator: true).context;
  return showModalBottomSheet<TogetherTimeInterval>(
    context: root,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(root).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(TogetherRadius.sheet),
      ),
    ),
    builder: (context) => _TogetherTimeIntervalSheet(
      initialValue: initialValue,
      allowOvernight: allowOvernight,
      title: title,
      startLabel: startLabel,
      endLabel: endLabel,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      formatPreference: formatPreference,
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
  late final TextEditingController _exactController;
  bool _exactInitialized = false;

  @override
  void initState() {
    super.initState();
    _start = widget.initialValue.start;
    _end = widget.initialValue.end;
    _overnight = widget.initialValue.crossesMidnight;
    if ((_start?.minute ?? 0) % 5 != 0 || (_end?.minute ?? 0) % 5 != 0) {
      // Keep previously selected exact minutes visible in the exact editor
      // instead of showing a rounded wheel beside an unrounded summary.
      _precision = TogetherTimePrecision.exact;
    }
    _exactController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_exactInitialized) return;
    _exactController.text = _formatInput(_activeValue ?? TimeOfDay.now());
    _exactInitialized = true;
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

  String _formatInput(TimeOfDay value) {
    if (_use24) {
      return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
    }
    final hour = value.hourOfPeriod == 0 ? 12 : value.hourOfPeriod;
    return '$hour:${value.minute.toString().padLeft(2, '0')} ${value.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  void _selectEndpoint(int endpoint) {
    setState(() {
      _activeEndpoint = endpoint;
      _exactController.text = _formatInput(
        (endpoint == 0 ? _start : _end) ?? TimeOfDay.now(),
      );
    });
  }

  void _selectTime(TimeOfDay value) {
    setState(() {
      if (_activeEndpoint == 0) {
        _start = value;
      } else {
        _end = value;
      }
      _exactController.text = _formatInput(value);
    });
  }

  void _parseExact(String input) {
    final source = input.trim();
    final match = _use24
        ? RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(source)
        : RegExp(
            r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
            caseSensitive: false,
          ).firstMatch(source);
    if (match == null) return;
    var hour = int.tryParse(match.group(1)!) ?? 99;
    final minute = int.tryParse(match.group(2)!) ?? 99;
    if (minute > 59) return;
    if (_use24) {
      if (hour > 23) return;
    } else {
      if (hour < 1 || hour > 12) return;
      hour %= 12;
      if (match.group(3)!.toUpperCase() == 'PM') hour += 12;
    }
    _selectTime(TimeOfDay(hour: hour, minute: minute));
  }

  @override
  void dispose() {
    _exactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTime = _activeValue ?? TimeOfDay.now();
    final roundedInitial = DateTime(
      2020,
      1,
      1,
      selectedTime.hour,
      (selectedTime.minute ~/ 5) * 5,
    );
    final precisionOptions = [
      const TogetherSegmentOption(
        value: TogetherTimePrecision.fiveMinutes,
        label: '5 min',
      ),
      const TogetherSegmentOption(
        value: TogetherTimePrecision.exact,
        label: 'Exact',
      ),
    ];
    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final height = (media.size.height * .72 - keyboardInset).clamp(
      240.0,
      media.size.height,
    );
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height),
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
                TogetherSegmentedControl<int>(
                  segments: [
                    TogetherSegmentOption(value: 0, label: widget.startLabel),
                    TogetherSegmentOption(value: 1, label: widget.endLabel),
                  ],
                  selected: _activeEndpoint,
                  onSelected: _selectEndpoint,
                ),
                const SizedBox(height: 8),
                TogetherSegmentedControl<TogetherTimePrecision>(
                  segments: precisionOptions,
                  selected: _precision,
                  onSelected: (value) => setState(() => _precision = value),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_precision == TogetherTimePrecision.fiveMinutes)
                          SizedBox(
                            height: 190,
                            child: CupertinoDatePicker(
                              key: ValueKey('interval-$_activeEndpoint'),
                              mode: CupertinoDatePickerMode.time,
                              initialDateTime: roundedInitial,
                              minuteInterval: 5,
                              use24hFormat: _use24,
                              onDateTimeChanged: (value) => _selectTime(
                                TimeOfDay(
                                  hour: value.hour,
                                  minute: value.minute,
                                ),
                              ),
                            ),
                          )
                        else
                          TextField(
                            controller: _exactController,
                            keyboardType: TextInputType.datetime,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText: _use24 ? 'HH:mm' : 'h:mm AM/PM',
                              hintText: _use24 ? '09:32' : '9:32 PM',
                            ),
                            onChanged: _parseExact,
                          ),
                        Text(
                          _activeValue == null
                              ? 'Not selected'
                              : formatTogetherTime(
                                  context,
                                  _activeValue!,
                                  widget.formatPreference,
                                ),
                          textAlign: TextAlign.center,
                        ),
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
                const SizedBox(height: 8),
                Row(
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
                        onPressed: _valid
                            ? () => Navigator.pop(
                                context,
                                TogetherTimeInterval(
                                  start: _start,
                                  end: _end,
                                  crossesMidnight: _overnight,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FieldLabel(label: label, required: false),
      const SizedBox(height: TogetherSpacing.x8),
      OutlinedButton(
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
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          alignment: AlignmentDirectional.centerStart,
          side: BorderSide(
            color: error == null
                ? Theme.of(context).extension<TogetherPalette>()!.controlOutline
                : Theme.of(context).colorScheme.error,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TogetherRadius.small),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${value.start == null ? '—' : formatTogetherTime(context, value.start!, formatPreference)} – ${value.end == null ? '—' : formatTogetherTime(context, value.end!, formatPreference)}',
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
    ],
  );
}
