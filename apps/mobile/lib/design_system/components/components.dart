import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens/tokens.dart';
import '../theme/together_theme.dart';

class TogetherCompletionProgress extends StatelessWidget {
  const TogetherCompletionProgress({
    super.key,
    required this.value,
    this.indicatorKey,
    this.backgroundColor,
  });
  final double value;
  final Key? indicatorKey;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 24,
    height: 24,
    child: CircularProgressIndicator(
      key: indicatorKey,
      value: value,
      strokeWidth: 3,
      color: TogetherColors.sage,
      backgroundColor:
          backgroundColor ??
          Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  );
}

enum TogetherGradient { connection, care, moments, budget }

enum TogetherCardVariant { featured, standard, compactRecord, inlineSupporting }

enum TogetherButtonVariant {
  primary,
  contextualPrimary,
  secondary,
  emphasis,
  destructive,
  tertiary,
  // Retained source-compatible aliases.
  outlined,
  text,
}

enum TogetherSymbol {
  activity,
  alarmClock,
  arrowBack,
  arrowLeft,
  arrowRight,
  bell,
  bellOff,
  calendar,
  calendarHeart,
  calendarDays,
  calendarRange,
  calendarCog,
  chartNoAxesColumn,
  check,
  chevronRight,
  clipboardList,
  close,
  copy,
  database,
  briefcaseMedical,
  bookHeart,
  clock4,
  gift,
  globe,
  heart,
  handHeart,
  house,
  history,
  info,
  lightbulb,
  library,
  lock,
  mail,
  mails,
  message,
  more,
  moon,
  notebookPen,
  palette,
  partyPopper,
  monitor,
  eye,
  eyeOff,
  pencil,
  plus,
  flag,
  refreshCw,
  search,
  settings,
  shieldCheck,
  sun,
  sunMoon,
  trash,
  userRound,
}

/// Semantic icon mapping for shared UI. Feature code can name an action
/// without depending on the Lucide package's generated API.
abstract final class TogetherIconography {
  static IconData of(TogetherSymbol symbol) => switch (symbol) {
    TogetherSymbol.activity => LucideIcons.activity,
    TogetherSymbol.alarmClock => LucideIcons.alarmClock,
    TogetherSymbol.arrowBack => LucideIcons.arrowLeftDir,
    TogetherSymbol.arrowLeft => LucideIcons.arrowLeft,
    TogetherSymbol.arrowRight => LucideIcons.arrowRight,
    TogetherSymbol.bell => LucideIcons.bell,
    TogetherSymbol.bellOff => LucideIcons.bellOff,
    TogetherSymbol.calendar => LucideIcons.calendar,
    TogetherSymbol.calendarHeart => LucideIcons.calendarHeart,
    TogetherSymbol.calendarDays => LucideIcons.calendarDays,
    TogetherSymbol.calendarRange => LucideIcons.calendarRange,
    TogetherSymbol.calendarCog => LucideIcons.calendarCog,
    TogetherSymbol.chartNoAxesColumn => LucideIcons.chartNoAxesColumn,
    TogetherSymbol.check => LucideIcons.check,
    TogetherSymbol.chevronRight => LucideIcons.chevronRightDir,
    TogetherSymbol.clipboardList => LucideIcons.clipboardList,
    TogetherSymbol.close => LucideIcons.x,
    TogetherSymbol.copy => LucideIcons.copy,
    TogetherSymbol.database => LucideIcons.database,
    TogetherSymbol.briefcaseMedical => LucideIcons.briefcaseMedical,
    TogetherSymbol.bookHeart => LucideIcons.bookHeart,
    TogetherSymbol.clock4 => LucideIcons.clock4,
    TogetherSymbol.gift => LucideIcons.gift,
    TogetherSymbol.globe => LucideIcons.globe,
    TogetherSymbol.heart => LucideIcons.heart,
    TogetherSymbol.handHeart => LucideIcons.handHeart,
    TogetherSymbol.house => LucideIcons.house,
    TogetherSymbol.history => LucideIcons.history,
    TogetherSymbol.info => LucideIcons.info,
    TogetherSymbol.lightbulb => LucideIcons.lightbulb,
    TogetherSymbol.library => LucideIcons.library,
    TogetherSymbol.lock => LucideIcons.lock,
    TogetherSymbol.mail => LucideIcons.mail,
    TogetherSymbol.mails => LucideIcons.mails,
    TogetherSymbol.message => LucideIcons.messageCircle,
    TogetherSymbol.more => LucideIcons.ellipsisVertical,
    TogetherSymbol.moon => LucideIcons.moon,
    TogetherSymbol.notebookPen => LucideIcons.notebookPen,
    TogetherSymbol.palette => LucideIcons.palette,
    TogetherSymbol.partyPopper => LucideIcons.partyPopper,
    TogetherSymbol.monitor => LucideIcons.monitor,
    TogetherSymbol.eye => LucideIcons.eye,
    TogetherSymbol.eyeOff => LucideIcons.eyeOff,
    TogetherSymbol.pencil => LucideIcons.pencil,
    TogetherSymbol.plus => LucideIcons.plus,
    TogetherSymbol.flag => LucideIcons.flag,
    TogetherSymbol.refreshCw => LucideIcons.refreshCw,
    TogetherSymbol.search => LucideIcons.search,
    TogetherSymbol.settings => LucideIcons.settings,
    TogetherSymbol.shieldCheck => LucideIcons.shieldCheck,
    TogetherSymbol.sun => LucideIcons.sun,
    TogetherSymbol.sunMoon => LucideIcons.sunMoon,
    TogetherSymbol.trash => LucideIcons.trash,
    TogetherSymbol.userRound => LucideIcons.userRound,
  };
}

/// Shared, restrained state feedback for rounded custom interactions.
abstract final class TogetherInteractionFeedback {
  static WidgetStateProperty<Color?> overlay(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return scheme.onSurface.withValues(alpha: 0.06);
      }
      if (states.contains(WidgetState.focused)) {
        return scheme.primary.withValues(alpha: 0.12);
      }
      if (states.contains(WidgetState.hovered)) {
        return scheme.onSurface.withValues(alpha: 0.04);
      }
      return null;
    });
  }
}

enum TogetherSwipeDirectionPreference { automatic, swipeLeft, swipeRight }

/// Share one configuration between collection controllers to keep the swipe
/// direction consistent throughout the application session.
class TogetherSwipeConfiguration extends ChangeNotifier {
  TogetherSwipeDirectionPreference _preference =
      TogetherSwipeDirectionPreference.automatic;

  TogetherSwipeDirectionPreference get preference => _preference;

  void setPreference(TogetherSwipeDirectionPreference value) {
    if (_preference == value) return;
    _preference = value;
    notifyListeners();
  }

  int swipeSign(TextDirection direction) => switch (_preference) {
    TogetherSwipeDirectionPreference.automatic =>
      direction == TextDirection.ltr ? -1 : 1,
    TogetherSwipeDirectionPreference.swipeLeft => -1,
    TogetherSwipeDirectionPreference.swipeRight => 1,
  };
}

/// Shared, collection-local one-open-card and hint state.
class TogetherSlidableController extends ChangeNotifier {
  TogetherSlidableController({TogetherSwipeConfiguration? configuration})
    : configuration = configuration ?? TogetherSwipeConfiguration(),
      _ownsConfiguration = configuration == null {
    this.configuration.addListener(_configurationChanged);
  }

  final TogetherSwipeConfiguration configuration;
  final bool _ownsConfiguration;
  String? _openRecordId;
  bool _hintDismissed = false;
  bool _isDisposed = false;

  TogetherSwipeDirectionPreference get preference => configuration.preference;
  String? get openRecordId => _openRecordId;
  bool get hintDismissed => _hintDismissed;

  int swipeSign(TextDirection direction) => configuration.swipeSign(direction);

  void setPreference(TogetherSwipeDirectionPreference value) =>
      configuration.setPreference(value);

  void _configurationChanged() {
    _openRecordId = null;
    notifyListeners();
  }

  void reveal(String recordId) {
    if (_openRecordId == recordId) return;
    _openRecordId = recordId;
    _hintDismissed = true;
    notifyListeners();
  }

  /// Clears a removed record during widget teardown without notifying sibling
  /// elements that may already be unmounting.
  void forget(String recordId) {
    if (_openRecordId == recordId) _openRecordId = null;
  }

  void close() {
    if (_isDisposed || _openRecordId == null) return;
    _openRecordId = null;
    notifyListeners();
  }

  void dismissHint() {
    if (_hintDismissed) return;
    _hintDismissed = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    configuration.removeListener(_configurationChanged);
    if (_ownsConfiguration) configuration.dispose();
    super.dispose();
  }
}

class TogetherSwipeDirectionSelector extends StatelessWidget {
  const TogetherSwipeDirectionSelector({
    super.key,
    required this.configuration,
  });

  final TogetherSwipeConfiguration configuration;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: configuration,
    builder: (context, _) =>
        TogetherSegmentedControl<TogetherSwipeDirectionPreference>(
          semanticLabel: 'Swipe action direction',
          selected: configuration.preference,
          onSelected: configuration.setPreference,
          segments: const [
            TogetherSegmentOption(
              value: TogetherSwipeDirectionPreference.automatic,
              label: 'Automatic',
            ),
            TogetherSegmentOption(
              value: TogetherSwipeDirectionPreference.swipeLeft,
              label: 'Swipe left',
            ),
            TogetherSegmentOption(
              value: TogetherSwipeDirectionPreference.swipeRight,
              label: 'Swipe right',
            ),
          ],
        ),
  );
}

@immutable
class TogetherSlidableAction {
  const TogetherSlidableAction({
    required this.id,
    required this.label,
    required this.symbol,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.available = true,
  });

  final String id;
  final String label;
  final TogetherSymbol symbol;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool available;
  final VoidCallback onPressed;
}

/// Directional hint shared by collections that later adopt slidable records.
class TogetherSlidableHint extends StatelessWidget {
  const TogetherSlidableHint({
    super.key,
    required this.controller,
    this.message = 'Swipe a card to reveal actions.',
  });

  final TogetherSlidableController controller;
  final String message;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      if (controller.hintDismissed) return const SizedBox.shrink();
      final direction = Directionality.of(context);
      final sign = controller.swipeSign(direction);
      return Semantics(
        liveRegion: true,
        child: TogetherCard(
          variant: TogetherCardVariant.inlineSupporting,
          child: Row(
            children: [
              Icon(
                TogetherIconography.of(
                  sign < 0
                      ? TogetherSymbol.arrowLeft
                      : TogetherSymbol.arrowRight,
                ),
                size: TogetherIcons.inline,
              ),
              const SizedBox(width: TogetherSpacing.x8),
              Expanded(child: Text(message, style: TogetherTypography.body)),
              IconButton(
                tooltip: 'Dismiss swipe hint',
                onPressed: controller.dismissHint,
                icon: const Icon(Icons.close, size: TogetherIcons.inline),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Collection wrapper for single-open-card, vertical-scroll and Back behavior.
class TogetherSlidableCollection extends StatelessWidget {
  const TogetherSlidableCollection({
    super.key,
    required this.controller,
    required this.child,
  });

  final TogetherSlidableController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => PopScope<void>(
      canPop: controller.openRecordId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && controller.openRecordId != null) controller.close();
      },
      child: NotificationListener<ScrollStartNotification>(
        onNotification: (notification) {
          if (notification.metrics.axis == Axis.vertical) controller.close();
          return false;
        },
        child: TapRegion(onTapOutside: (_) => controller.close(), child: child),
      ),
    ),
  );
}

/// A full-width record card that translates over a continuous action surface.
/// Action descriptors remain available to details UIs through [actions].
class TogetherSlidableCard extends StatefulWidget {
  const TogetherSlidableCard({
    super.key,
    required this.recordId,
    required this.controller,
    required this.actions,
    required this.child,
    this.radius = TogetherRadius.large,
    this.available = true,
  });

  final String recordId;
  final TogetherSlidableController controller;
  final List<TogetherSlidableAction> actions;
  final Widget child;
  final double radius;
  final bool available;

  @override
  State<TogetherSlidableCard> createState() => _TogetherSlidableCardState();
}

class _TogetherSlidableCardState extends State<TogetherSlidableCard> {
  double _offset = 0;
  double _revealWidth = 0;
  double _dragDistance = 0;
  double _swipeSign = -1;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_controllerChanged);
  }

  @override
  void didUpdateWidget(covariant TogetherSlidableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_controllerChanged);
      widget.controller.addListener(_controllerChanged);
      _offset = 0;
      _dragging = false;
    }
    if (!widget.available ||
        oldWidget.recordId != widget.recordId ||
        !widget.actions.any((action) => action.available)) {
      widget.controller.close();
    }
  }

  @override
  void dispose() {
    widget.controller.forget(widget.recordId);
    widget.controller.removeListener(_controllerChanged);
    super.dispose();
  }

  void _controllerChanged() {
    final open = widget.controller.openRecordId == widget.recordId;
    if (!mounted) return;
    setState(() {
      if (!open) _offset = 0;
      _dragging = false;
    });
  }

  List<TogetherSlidableAction> _fitActions(BuildContext context, double width) {
    final available = widget.actions.where((action) => action.available);
    final maxWidth = width * .88;
    final scaler = MediaQuery.textScalerOf(context);
    final result = <TogetherSlidableAction>[];
    var used = 0.0;
    for (final action in available) {
      final painter = TextPainter(
        text: TextSpan(text: action.label, style: TogetherTypography.label),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 2,
      )..layout(maxWidth: maxWidth);
      final actionWidth = (painter.width + 40).clamp(72.0, maxWidth);
      if (used + actionWidth > maxWidth && result.isNotEmpty) break;
      if (used + actionWidth > maxWidth) break;
      result.add(action);
      used += actionWidth;
    }
    return result;
  }

  double _actionWidth(
    BuildContext context,
    TogetherSlidableAction action,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: action.label, style: TogetherTypography.label),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    return (painter.width + 40).clamp(72.0, maxWidth);
  }

  void _startDrag(DragStartDetails details) {
    if (widget.controller.openRecordId != null &&
        widget.controller.openRecordId != widget.recordId) {
      widget.controller.close();
    }
    _swipeSign = widget.controller
        .swipeSign(Directionality.of(context))
        .toDouble();
    _dragDistance = 0;
    setState(() => _dragging = true);
  }

  void _updateDrag(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    _dragDistance += delta;
    final sign = _swipeSign;
    final next = (_offset + delta)
        .clamp(sign < 0 ? -_revealWidth : 0, sign < 0 ? 0 : _revealWidth)
        .toDouble();
    setState(() => _offset = next);
  }

  void _endDrag(DragEndDetails details) {
    if (_revealWidth <= 0) {
      widget.controller.close();
      setState(() {
        _dragging = false;
        _offset = 0;
      });
      return;
    }
    final velocity = details.primaryVelocity ?? 0;
    final velocityOpens = velocity * _swipeSign > 600;
    final shouldOpen =
        _dragDistance * _swipeSign >= _revealWidth * .45 || velocityOpens;
    final currentOpen = _offset.abs() >= _revealWidth * .45;
    final open = shouldOpen || (currentOpen && _dragDistance == 0);
    setState(() {
      _dragging = false;
      _offset = open ? _swipeSign * _revealWidth : 0;
    });
    if (open) {
      widget.controller.reveal(widget.recordId);
    } else {
      widget.controller.close();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : MediaQuery.sizeOf(context).width;
      final actions = _fitActions(context, width);
      final maxReveal = width * .88;
      _revealWidth = actions.fold<double>(
        0,
        (total, action) => total + _actionWidth(context, action, maxReveal),
      );
      _swipeSign = widget.controller
          .swipeSign(Directionality.of(context))
          .toDouble();
      final showOnRight = _swipeSign < 0;
      final customActions = <CustomSemanticsAction, VoidCallback>{
        if (widget.available)
          for (final action in widget.actions.where(
            (action) => action.available,
          ))
            CustomSemanticsAction(label: action.label): () {
              widget.controller.close();
              action.onPressed();
            },
      };
      final disabledAnimations = MediaQuery.of(context).disableAnimations;
      final duration = disabledAnimations
          ? Duration.zero
          : const Duration(milliseconds: 200);
      final cornerBleedColor = actions.isEmpty
          ? Theme.of(context).colorScheme.surface
          : showOnRight
          ? actions.first.backgroundColor
          : actions.last.backgroundColor;
      return Semantics(
        customSemanticsActions: customActions,
        child: SizedBox(
          width: width,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Stack(
                children: [
                  // A translated card can expose a few pixels outside the
                  // action row at its opposite rounded corners. Continue the
                  // adjacent action surface underneath that transparent edge;
                  // the foreground fully covers it while the card is closed.
                  Positioned.fill(child: ColoredBox(color: cornerBleedColor)),
                  Positioned.fill(
                    child: Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        if (!showOnRight) ...[
                          ..._actionSegments(context, actions, maxReveal),
                          const Spacer(),
                        ] else ...[
                          const Spacer(),
                          ..._actionSegments(context, actions, maxReveal),
                        ],
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    key: ValueKey(
                      'together-slidable-foreground-${widget.recordId}',
                    ),
                    duration: _dragging ? Duration.zero : duration,
                    curve: Curves.easeOutCubic,
                    transform: Matrix4.translationValues(_offset, 0, 0),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: widget.available
                          ? _startDrag
                          : null,
                      onHorizontalDragUpdate: widget.available
                          ? _updateDrag
                          : null,
                      onHorizontalDragEnd: widget.available ? _endDrag : null,
                      child: TapRegion(
                        onTapUpInside: (_) => widget.controller.close(),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(widget.radius),
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  List<Widget> _actionSegments(
    BuildContext context,
    List<TogetherSlidableAction> actions,
    double maxReveal,
  ) => [
    for (final action in actions)
      SizedBox(
        width: _actionWidth(context, action, maxReveal),
        height: double.infinity,
        child: Semantics(
          button: true,
          label: action.label,
          child: Material(
            color: action.backgroundColor,
            child: InkWell(
              onTap: () {
                widget.controller.close();
                action.onPressed();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      TogetherIconography.of(action.symbol),
                      size: TogetherIcons.button,
                      color: action.foregroundColor,
                    ),
                    const SizedBox(height: TogetherSpacing.x4),
                    Text(
                      action.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TogetherTypography.label.copyWith(
                        color: action.foregroundColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
  ];
}

class TogetherSymbolIcon extends StatelessWidget {
  const TogetherSymbolIcon(
    this.symbol, {
    super.key,
    this.size = TogetherIcons.standard,
    this.color,
    this.semanticLabel,
  });

  final TogetherSymbol symbol;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(
    TogetherIconography.of(symbol),
    size: size,
    color: color,
    semanticLabel: semanticLabel,
  );
}

enum TogetherPillStyle {
  neutral,
  connection,
  care,
  moments,
  success,
  warning,
  error,
}

@immutable
class TogetherSegmentOption<T> {
  const TogetherSegmentOption({
    required this.value,
    required this.label,
    this.icon,
    this.key,
    this.selectedKey,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Key? key;
  final Key? selectedKey;
}

/// A theme-aware, accessible single-selection control.
///
/// Labels are measured at the active text scale. The control keeps a compact
/// horizontal row when equal-width segments have room for every label, and
/// uses a full-width vertical stack otherwise.
class TogetherSegmentedControl<T> extends StatelessWidget {
  const TogetherSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
    this.semanticLabel,
    this.enabled = true,
    this.animateSelection = true,
    this.trackColor,
    this.selectedColor,
    this.selectedForegroundColor,
  });

  final List<TogetherSegmentOption<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;
  final String? semanticLabel;
  final bool enabled;

  /// Moves a shared selection surface when the selected value changes.
  ///
  /// Defaults to the shared traveling selection motion. Set false only for a
  /// control whose established semantics are not a mutually exclusive state.
  final bool animateSelection;

  /// Optional colors for a context-specific approved variant. When omitted,
  /// the established shared selector colors remain unchanged.
  final Color? trackColor;
  final Color? selectedColor;
  final Color? selectedForegroundColor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final direction = Directionality.of(context);
      final scaler = MediaQuery.textScalerOf(context);
      final labelStyle = theme.textTheme.labelMedium?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      );
      var widestLabel = 0.0;
      for (final segment in segments) {
        final painter = TextPainter(
          text: TextSpan(text: segment.label, style: labelStyle),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final iconSpace = segment.icon == null ? 0.0 : TogetherIcons.inline + 6;
        final contentWidth = painter.width + iconSpace;
        if (contentWidth > widestLabel) widestLabel = contentWidth;
      }
      const segmentHorizontalPadding = 8.0;
      const trackInset = 2.0;
      final minimumHorizontalWidth =
          (widestLabel + segmentHorizontalPadding * 2) * segments.length +
          trackInset * 2;
      final horizontal =
          !constraints.hasBoundedWidth ||
          constraints.maxWidth >= minimumHorizontalWidth;
      final dark = theme.brightness == Brightness.dark;
      final outerColor =
          trackColor ??
          (dark
              ? TogetherColors.segmentTrackDark
              : TogetherColors.segmentTrackLight);
      final resolvedSelectedColor =
          selectedColor ??
          (!enabled
              ? theme.colorScheme.surfaceContainerLow
              : dark
              ? TogetherColors.segmentSelectedDark
              : TogetherColors.segmentSelectedLight);
      final resolvedSelectedForegroundColor =
          selectedForegroundColor ??
          (dark
              ? TogetherColors.segmentSelectedForegroundDark
              : TogetherColors.segmentSelectedForegroundLight);
      final unselectedForeground = dark
          ? TogetherColors.segmentUnselectedForegroundDark
          : TogetherColors.segmentUnselectedForegroundLight;
      final selectedIndex = segments.indexWhere(
        (segment) => segment.value == selected,
      );
      final reduceMotion = TogetherMotion.shouldReduce(context);
      final motionDuration = animateSelection && !reduceMotion
          ? TogetherMotion.selection
          : Duration.zero;

      Widget selectionSurface() => Container(
        key:
            segments[selectedIndex].selectedKey ??
            const ValueKey('together-segmented-selection'),
        decoration: BoxDecoration(
          color: resolvedSelectedColor,
          borderRadius: BorderRadius.circular(TogetherRadius.pill),
        ),
      );

      Widget buildSegment(
        TogetherSegmentOption<T> segment, {
        required double height,
        required bool vertical,
      }) {
        final isSelected = segment.value == selected;
        return Semantics(
          key: segment.key,
          label: segment.label,
          button: true,
          selected: isSelected,
          enabled: enabled,
          inMutuallyExclusiveGroup: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? () => onSelected(segment.value) : null,
              borderRadius: BorderRadius.circular(TogetherRadius.pill),
              overlayColor: TogetherInteractionFeedback.overlay(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: 48, minHeight: height),
                child: SizedBox(
                  height: height,
                  width: double.infinity,
                  child: AnimatedContainer(
                    key: !animateSelection && isSelected
                        ? segment.selectedKey
                        : null,
                    duration: TogetherMotion.fast,
                    decoration: BoxDecoration(
                      color: animateSelection
                          ? Colors.transparent
                          : isSelected
                          ? resolvedSelectedColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(TogetherRadius.pill),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: segmentHorizontalPadding,
                    ),
                    alignment: Alignment.center,
                    child: AnimatedDefaultTextStyle(
                      duration: motionDuration,
                      curve: Curves.easeOutCubic,
                      style:
                          labelStyle?.copyWith(
                            color: !enabled
                                ? theme
                                      .extension<TogetherPalette>()!
                                      .secondaryText
                                : isSelected
                                ? resolvedSelectedForegroundColor
                                : unselectedForeground,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ) ??
                          const TextStyle(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (segment.icon != null) ...[
                            TweenAnimationBuilder<Color?>(
                              tween: ColorTween(
                                end: isSelected
                                    ? resolvedSelectedForegroundColor
                                    : unselectedForeground,
                              ),
                              duration: motionDuration,
                              curve: Curves.easeOutCubic,
                              builder: (context, color, _) => Icon(
                                segment.icon,
                                size: TogetherIcons.inline,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              segment.label,
                              textAlign: TextAlign.center,
                              softWrap: vertical,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Widget animatedSelection({
        required double width,
        required double height,
        required bool vertical,
      }) {
        if (!animateSelection || selectedIndex < 0 || segments.isEmpty) {
          return const SizedBox.shrink();
        }
        final rowHeight = vertical ? height / segments.length : height;
        final segmentWidth = vertical ? width : width / segments.length;
        return AnimatedPositionedDirectional(
          key: const ValueKey('together-segmented-selection-position'),
          start: vertical ? 0 : segmentWidth * selectedIndex,
          top: vertical ? rowHeight * selectedIndex : 0,
          width: segmentWidth,
          height: rowHeight,
          duration: motionDuration,
          curve: Curves.easeOutCubic,
          child: selectionSurface(),
        );
      }

      Widget buildTrackChild() {
        if (horizontal) {
          return SizedBox(
            height: 48,
            child: LayoutBuilder(
              builder: (context, innerConstraints) => Stack(
                fit: StackFit.expand,
                children: [
                  animatedSelection(
                    width: innerConstraints.maxWidth,
                    height: 48,
                    vertical: false,
                  ),
                  Row(
                    key: const ValueKey('together-segmented-horizontal'),
                    children: [
                      for (final segment in segments)
                        Expanded(
                          child: buildSegment(
                            segment,
                            height: 48,
                            vertical: false,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        final contentWidth =
            (constraints.maxWidth -
                    trackInset * 2 -
                    segmentHorizontalPadding * 2)
                .clamp(1.0, double.infinity);
        var rowHeight = 48.0;
        for (final segment in segments) {
          final painter = TextPainter(
            text: TextSpan(text: segment.label, style: labelStyle),
            textDirection: direction,
            textScaler: scaler,
          )..layout(maxWidth: contentWidth);
          if (painter.height > rowHeight) rowHeight = painter.height;
        }
        return LayoutBuilder(
          builder: (context, innerConstraints) {
            final stackHeight = rowHeight * segments.length;
            return SizedBox(
              height: stackHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  animatedSelection(
                    width: innerConstraints.maxWidth,
                    height: stackHeight,
                    vertical: true,
                  ),
                  Column(
                    key: const ValueKey('together-segmented-vertical'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final segment in segments)
                        buildSegment(
                          segment,
                          height: rowHeight,
                          vertical: true,
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      }

      return Semantics(
        label: semanticLabel,
        child: Container(
          key: const ValueKey('together-segmented-track'),
          width: double.infinity,
          decoration: BoxDecoration(
            color: outerColor,
            borderRadius: BorderRadius.circular(TogetherRadius.pill),
          ),
          padding: const EdgeInsets.all(trackInset),
          child: buildTrackChild(),
        ),
      );
    },
  );
}

/// A compact individual filter control with an accessible 48 dp hit target.
class TogetherFilterPill extends StatelessWidget {
  const TogetherFilterPill({
    super.key,
    required this.label,
    required this.selected,
    this.onPressed,
    this.indicatorColor,
    this.leadingIcon,
    this.visualKey,
    this.indicatorKey,
    this.labelKey,
    this.maxWidth,
    this.compact = false,
    this.fullWidth = false,
    this.visualHeight,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.labelFontSize,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final Color? indicatorColor;
  final IconData? leadingIcon;
  final Key? visualKey;
  final Key? indicatorKey;
  final Key? labelKey;
  final double? maxWidth;
  final bool compact;
  final bool fullWidth;
  final double? visualHeight;
  final Color? selectedBackgroundColor;
  final Color? selectedForegroundColor;
  final double? labelFontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = selected
        ? (selectedForegroundColor ?? TogetherColors.filterSelectedForeground)
        : theme.colorScheme.onSurface;
    final background = selected
        ? (selectedBackgroundColor ?? TogetherColors.filterSelectedBackground)
        : theme.colorScheme.surface;

    Widget pillContent() => AnimatedContainer(
      key: visualKey,
      width: fullWidth ? maxWidth : null,
      duration: TogetherMotion.shouldReduce(context)
          ? Duration.zero
          : TogetherMotion.fast,
      constraints: BoxConstraints(
        minHeight: visualHeight ?? (fullWidth ? 48 : 32),
      ),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: fullWidth
            ? 8
            : compact
            ? 6
            : 14,
        vertical: visualHeight == null ? 7 : 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth == null
              ? double.infinity
              : (maxWidth! -
                        (fullWidth
                            ? 16
                            : compact
                            ? 12
                            : 28))
                    .clamp(0.0, double.infinity)
                    .toDouble(),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final leadingExtent = leadingIcon != null
                ? 22.0
                : indicatorColor != null
                ? 13.0
                : 0.0;
            final labelWidth = (constraints.maxWidth - leadingExtent)
                .clamp(0.0, double.infinity)
                .toDouble();
            final labelStyle = theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontSize: labelFontSize ?? 13,
              fontWeight: FontWeight.w500,
            );
            final labelPainter = TextPainter(
              text: TextSpan(text: label, style: labelStyle),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              textAlign: TextAlign.center,
            )..layout(maxWidth: labelWidth);
            final labelWidget = Text(
              label,
              key: labelKey,
              softWrap: true,
              textAlign: TextAlign.center,
              style: labelStyle,
            );
            final row = Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leadingIcon != null)
                  Icon(leadingIcon, size: 16, color: foreground)
                else if (indicatorColor != null) ...[
                  Container(
                    key: indicatorKey,
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                SizedBox(
                  width: labelPainter.maxIntrinsicWidth
                      .clamp(0.0, labelWidth)
                      .toDouble(),
                  child: labelWidget,
                ),
              ],
            );
            labelPainter.dispose();
            return Align(
              alignment: Alignment.center,
              widthFactor: 1,
              heightFactor: 1,
              child: row,
            );
          },
        ),
      ),
    );

    return Semantics(
      label: label,
      button: true,
      selected: selected,
      enabled: onPressed != null,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(TogetherRadius.pill),
          overlayColor: TogetherInteractionFeedback.overlay(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: fullWidth
                ? SizedBox(
                    width: double.infinity,
                    child: Center(child: pillContent()),
                  )
                : Align(
                    alignment: Alignment.center,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: pillContent(),
                  ),
          ),
        ),
      ),
    );
  }
}

class TogetherCard extends StatelessWidget {
  const TogetherCard({
    super.key,
    required this.child,
    this.variant,
    this.padding,
    this.featuredColor = TogetherColors.sage,
    this.contentColor,
    this.prominent = false,
    this.onTap,
    this.elevated = false,
    this.semanticLabel,
  });
  final Widget child;
  final TogetherCardVariant? variant;
  final EdgeInsetsGeometry? padding;
  final Color featuredColor;
  final Color? contentColor;
  @Deprecated('Use variant: TogetherCardVariant.featured')
  final bool prominent, elevated;
  final VoidCallback? onTap;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveVariant =
        variant ??
        (prominent
            ? TogetherCardVariant.featured
            : TogetherCardVariant.standard);
    final radiusValue = switch (effectiveVariant) {
      TogetherCardVariant.featured ||
      TogetherCardVariant.standard => TogetherRadius.large,
      TogetherCardVariant.compactRecord => TogetherRadius.medium,
      TogetherCardVariant.inlineSupporting => TogetherRadius.small,
    };
    final defaultPadding = switch (effectiveVariant) {
      TogetherCardVariant.featured || TogetherCardVariant.standard =>
        const EdgeInsets.all(TogetherSpacing.card),
      TogetherCardVariant.compactRecord => const EdgeInsets.all(
        TogetherSpacing.x16,
      ),
      TogetherCardVariant.inlineSupporting => const EdgeInsets.all(
        TogetherSpacing.x12,
      ),
    };
    final fill = switch (effectiveVariant) {
      TogetherCardVariant.featured => featuredColor,
      TogetherCardVariant.standard ||
      TogetherCardVariant.compactRecord => theme.colorScheme.surface,
      TogetherCardVariant.inlineSupporting =>
        theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerHighest
            : TogetherColors.canvas,
    };
    final foreground =
        contentColor ??
        (effectiveVariant == TogetherCardVariant.featured
            ? TogetherColors.ink
            : null);
    final radius = BorderRadius.circular(radiusValue);
    final wantsShadow =
        (effectiveVariant == TogetherCardVariant.standard || elevated) &&
        theme.brightness != Brightness.dark;
    return Semantics(
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: wantsShadow ? TogetherShadows.subtle : null,
        ),
        child: Material(
          color: fill,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            overlayColor: TogetherInteractionFeedback.overlay(context),
            child: Padding(
              padding: padding ?? defaultPadding,
              child: foreground != null
                  ? Theme(
                      // Explicit textTheme styles inside a featured card
                      // must keep the approved dark foreground in both
                      // appearances, just like inherited body text.
                      data: theme.copyWith(
                        textTheme: theme.textTheme.apply(
                          bodyColor: foreground,
                          displayColor: foreground,
                        ),
                      ),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: foreground),
                        child: IconTheme(
                          data: IconThemeData(color: foreground),
                          child: child,
                        ),
                      ),
                    )
                  : child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Contrast-safe progress indicator shared by Goals and preparation summaries.
/// Domain code owns the value and accessible description.
class TogetherProgressIndicator extends StatelessWidget {
  const TogetherProgressIndicator({
    super.key,
    required this.value,
    required this.semanticLabel,
    required this.semanticValue,
    this.minHeight = 8,
  });

  final double? value;
  final String semanticLabel;
  final String semanticValue;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    return Semantics(
      label: semanticLabel,
      value: semanticValue,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
        child: LinearProgressIndicator(
          value: value,
          minHeight: minHeight,
          color: palette.success,
          backgroundColor: theme.brightness == Brightness.dark
              ? theme.colorScheme.surfaceContainerHighest
              : palette.successBackground,
        ),
      ),
    );
  }
}

class TogetherGradientCard extends StatelessWidget {
  const TogetherGradientCard({
    super.key,
    required this.child,
    required this.gradient,
    this.padding = const EdgeInsets.all(TogetherSpacing.card),
    this.onTap,
    this.semanticLabel,
  });
  final Widget child;
  final TogetherGradient gradient;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final g = switch (gradient) {
      TogetherGradient.connection => TogetherGradients.connection,
      TogetherGradient.care => TogetherGradients.care,
      TogetherGradient.moments => TogetherGradients.moments,
      TogetherGradient.budget => TogetherGradients.budget,
    };
    final radius = BorderRadius.circular(TogetherRadius.large);
    return Semantics(
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(gradient: g, borderRadius: radius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: TogetherColors.ink),
                child: IconTheme(
                  data: const IconThemeData(color: TogetherColors.ink),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TogetherButton extends StatelessWidget {
  const TogetherButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = TogetherButtonVariant.primary,
    this.leading,
    this.trailing,
    this.leadingSymbol,
    this.trailingSymbol,
    this.contextualColor = TogetherColors.blue,
    this.loading = false,
    this.fullWidth = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final TogetherButtonVariant variant;
  final IconData? leading, trailing;
  final TogetherSymbol? leadingSymbol, trailingSymbol;
  final Color contextualColor;
  final bool loading, fullWidth;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final enabled = loading ? null : onPressed;
    Icon? iconFor(IconData? data, TogetherSymbol? symbol) =>
        data == null && symbol == null
        ? null
        : Icon(
            symbol == null ? data : TogetherIconography.of(symbol),
            size: TogetherIcons.button,
          );
    final child = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: TogetherSpacing.x8,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: MediaQuery.disableAnimationsOf(context)
                ? const TogetherSymbolIcon(
                    TogetherSymbol.more,
                    size: TogetherIcons.button,
                  )
                : const CircularProgressIndicator(strokeWidth: 2),
          )
        else
          ?iconFor(leading, leadingSymbol),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TogetherTypography.label,
        ),
        ?iconFor(trailing, trailingSymbol),
      ],
    );
    const shape = StadiumBorder();
    final baseStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      ),
      shape: const WidgetStatePropertyAll(shape),
      textStyle: const WidgetStatePropertyAll(TogetherTypography.label),
      iconSize: const WidgetStatePropertyAll(TogetherIcons.button),
      overlayColor: TogetherInteractionFeedback.overlay(context),
    );
    ButtonStyle filled(Color background, Color foreground) =>
        FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: theme.disabledColor.withValues(alpha: 0.12),
          disabledForegroundColor: theme.disabledColor,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          shape: shape,
          textStyle: TogetherTypography.label,
        ).copyWith(overlayColor: TogetherInteractionFeedback.overlay(context));
    final outline = OutlinedButton.styleFrom(
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: theme.colorScheme.onSurface,
      side: BorderSide(color: palette.controlOutline),
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      shape: shape,
      textStyle: TogetherTypography.label,
    ).copyWith(overlayColor: TogetherInteractionFeedback.overlay(context));
    Widget button = switch (variant) {
      TogetherButtonVariant.primary => FilledButton(
        style: filled(TogetherColors.sage, TogetherColors.ink),
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.contextualPrimary => FilledButton(
        style: filled(contextualColor, TogetherColors.ink),
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.secondary || TogetherButtonVariant.outlined =>
        OutlinedButton(style: outline, onPressed: enabled, child: child),
      TogetherButtonVariant.emphasis => FilledButton(
        style: filled(TogetherColors.ink, TogetherColors.lightInverseText),
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.destructive => FilledButton(
        style: filled(palette.errorBackground, palette.error),
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.tertiary ||
      TogetherButtonVariant.text => TextButton(
        style: baseStyle.copyWith(
          foregroundColor: WidgetStatePropertyAll(theme.colorScheme.onSurface),
        ),
        onPressed: enabled,
        child: child,
      ),
    };
    if (fullWidth) button = SizedBox(width: double.infinity, child: button);
    return Semantics(
      label: label,
      button: true,
      enabled: enabled != null,
      child: button,
    );
  }
}

class TogetherIconButton extends StatelessWidget {
  const TogetherIconButton({
    super.key,
    this.icon,
    this.symbol,
    required this.label,
    this.onPressed,
    this.selected = false,
    this.primary = false,
    this.destructive = false,
    this.backgroundColor,
  });
  final IconData? icon;
  final TogetherSymbol? symbol;
  final String label;
  final VoidCallback? onPressed;
  final bool selected, primary, destructive;
  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) {
    assert(icon != null || symbol != null, 'Provide icon or semantic symbol.');
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final background =
        backgroundColor ??
        (destructive
            ? palette.errorBackground
            : primary
            ? TogetherColors.sage
            : theme.brightness == Brightness.dark
            ? TogetherColors.darkIconActionBackground
            : theme.colorScheme.surfaceContainerHighest);
    final neutralDefault = backgroundColor == null && !primary && !destructive;
    final foreground = destructive
        ? palette.error
        : neutralDefault
        ? theme.colorScheme.onSurface
        : TogetherColors.ink;
    final visibleBackground = onPressed == null
        ? theme.colorScheme.surfaceContainerLow
        : background;
    return Semantics(
      label: label,
      button: true,
      enabled: onPressed != null,
      selected: selected,
      child: SizedBox(
        width: 48,
        height: 48,
        child: IconButton(
          onPressed: onPressed,
          tooltip: label,
          isSelected: selected,
          style:
              IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
              ).copyWith(
                overlayColor: TogetherInteractionFeedback.overlay(context),
              ),
          icon: AnimatedContainer(
            duration: TogetherMotion.fast,
            width: selected ? 44 : 42,
            height: selected ? 44 : 42,
            decoration: BoxDecoration(
              color: visibleBackground,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: theme.colorScheme.onSurface, width: 1.5)
                  : neutralDefault && theme.brightness == Brightness.dark
                  ? Border.all(
                      color: TogetherColors.darkControlOutline,
                      width: 1,
                    )
                  : null,
            ),
            child: Center(
              child: Icon(
                symbol == null ? icon : TogetherIconography.of(symbol!),
                size: TogetherIcons.standard,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
class TogetherMenuAction<T> {
  const TogetherMenuAction({
    required this.value,
    required this.label,
    this.icon,
    this.symbol,
    this.enabled = true,
    this.visible = true,
    this.destructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final TogetherSymbol? symbol;
  final bool enabled, visible, destructive;
}

/// Anchored, context-configurable overflow actions. Callers own action
/// authorization, lifecycle rules, and any required confirmation.
class TogetherOverflowMenu<T> extends StatelessWidget {
  const TogetherOverflowMenu({
    super.key,
    required this.actions,
    required this.onSelected,
    this.label = 'More options',
  });

  final List<TogetherMenuAction<T>> actions;
  final ValueChanged<T> onSelected;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final visible = actions.where((action) => action.visible).toList();
    final firstDestructive = visible.indexWhere((action) => action.destructive);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return PopupMenuButton<T>(
      tooltip: label,
      useRootNavigator: true,
      position: PopupMenuPosition.under,
      padding: EdgeInsets.zero,
      iconSize: TogetherIcons.standard,
      icon: Icon(TogetherIconography.of(TogetherSymbol.more)),
      iconColor: theme.colorScheme.onSurfaceVariant,
      constraints: BoxConstraints(
        minWidth: 200,
        maxWidth: (MediaQuery.sizeOf(context).width - 24).clamp(200, 320),
        maxHeight:
            (MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).vertical -
                    24)
                .clamp(120, 640),
      ),
      elevation: 1,
      surfaceTintColor: Colors.transparent,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
        side: BorderSide(color: palette.controlOutline),
      ),
      menuPadding: const EdgeInsets.all(8),
      style: IconButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurfaceVariant,
        backgroundColor: Colors.transparent,
        shape: const CircleBorder(),
        minimumSize: const Size(48, 48),
        fixedSize: const Size(48, 48),
        padding: EdgeInsets.zero,
      ).copyWith(overlayColor: TogetherInteractionFeedback.overlay(context)),
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (var index = 0; index < visible.length; index++) ...[
          if (index == firstDestructive && firstDestructive >= 0)
            const PopupMenuDivider(height: 8),
          PopupMenuItem<T>(
            key: ValueKey('together-overflow-${visible[index].value}-$index'),
            value: visible[index].value,
            enabled: visible[index].enabled,
            height: 48 * textScale,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (visible[index].icon != null ||
                    visible[index].symbol != null) ...[
                  Icon(
                    visible[index].symbol == null
                        ? visible[index].icon
                        : TogetherIconography.of(visible[index].symbol!),
                    size: TogetherIcons.inline,
                    color: visible[index].destructive
                        ? (theme.brightness == Brightness.dark
                              ? theme.colorScheme.error
                              : palette.error)
                        : null,
                  ),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    visible[index].label,
                    style: TogetherTypography.label.copyWith(
                      color: visible[index].destructive
                          ? (theme.brightness == Brightness.dark
                                ? theme.colorScheme.error
                                : palette.error)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact, object-labeled action for section headers and grouped collections.
/// Empty-state and page-level primary actions should continue using
/// [TogetherButton] so they retain their stronger visual emphasis.
class TogetherAddButton extends StatelessWidget {
  const TogetherAddButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TogetherContextualAction(
      label: label,
      icon: Icons.add_rounded,
      onPressed: onPressed,
    );
  }
}

/// Sage-filled contextual action with a compact visual pill and an accessible
/// 48 dp minimum hit target. Full-width placement is reserved for reflow.
class TogetherContextualAction extends StatelessWidget {
  const TogetherContextualAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.fullWidth = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onPressed != null;
    final foreground = enabled
        ? TogetherColors.ink
        : theme.colorScheme.onSurfaceVariant;
    final surface = enabled
        ? TogetherColors.sage
        : theme.colorScheme.surfaceContainerHighest;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final touchHeight = (48 + (scale > 1 ? (scale - 1) * 28 : 0))
        .clamp(48, double.infinity)
        .toDouble();
    return Semantics(
      label: label,
      button: true,
      enabled: enabled,
      child: ExcludeSemantics(
        child: SizedBox(
          width: fullWidth ? double.infinity : null,
          height: touchHeight,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(TogetherRadius.pill),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(TogetherRadius.pill),
              overlayColor: TogetherInteractionFeedback.overlay(context),
              child: Center(
                child: Container(
                  width: fullWidth ? double.infinity : null,
                  constraints: BoxConstraints(
                    minHeight: fullWidth ? 48 : 32,
                    maxWidth: fullWidth ? double.infinity : 240,
                  ),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(TogetherRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: fullWidth
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: TogetherIcons.inline, color: foreground),
                      const SizedBox(width: TogetherSpacing.x4),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                    ],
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

class TogetherPill extends StatelessWidget {
  const TogetherPill({
    super.key,
    required this.label,
    this.style = TogetherPillStyle.neutral,
    this.selected = false,
    this.onSelected,
    this.icon,
  });
  final String label;
  final TogetherPillStyle style;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final onSelection = onSelected;
    final palette = Theme.of(context).extension<TogetherPalette>()!;
    final color = switch (style) {
      TogetherPillStyle.connection => TogetherColors.blue,
      TogetherPillStyle.care => TogetherColors.sage,
      TogetherPillStyle.moments => TogetherColors.cream,
      TogetherPillStyle.success => palette.successBackground,
      TogetherPillStyle.warning => palette.warningBackground,
      TogetherPillStyle.error => palette.errorBackground,
      TogetherPillStyle.neutral => Theme.of(context).colorScheme.surface,
    };
    final fg = switch (style) {
      TogetherPillStyle.success => palette.success,
      TogetherPillStyle.warning => palette.warning,
      TogetherPillStyle.error => palette.error,
      TogetherPillStyle.neutral => Theme.of(context).colorScheme.onSurface,
      _ => TogetherColors.ink,
    };
    final content = Text(label, style: TextStyle(color: fg));
    if (onSelection == null) {
      return Chip(
        avatar: icon == null ? null : Icon(icon, size: 16, color: fg),
        label: content,
        backgroundColor: color,
        shape: const StadiumBorder(),
        side: BorderSide.none,
      );
    }
    return TogetherFilterPill(
      label: label,
      selected: selected,
      onPressed: () => onSelection(!selected),
      indicatorColor: style == TogetherPillStyle.neutral ? null : color,
      leadingIcon: icon,
    );
  }
}

class TogetherSectionHeader extends StatelessWidget {
  const TogetherSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });
  final String title;
  final String? subtitle;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          ?trailing,
        ],
      ),
      if (subtitle != null)
        Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

/// A title with one action using only the approved inline or full-width
/// responsive arrangements. The title and action retain their natural size.
class TogetherResponsiveActionHeader extends StatelessWidget {
  const TogetherResponsiveActionHeader({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.actionSymbol,
    this.actionIcon,
    this.actionAtEnd = false,
    this.actionVariant = TogetherButtonVariant.primary,
    this.titleStyle,
    this.actionKey,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final TogetherSymbol? actionSymbol;
  final IconData? actionIcon;
  final bool actionAtEnd;
  final TogetherButtonVariant actionVariant;
  final TextStyle? titleStyle;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = titleStyle ?? Theme.of(context).textTheme.headlineSmall!;
      final titlePainter = TextPainter(
        text: TextSpan(text: title, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final actionPainter = TextPainter(
        text: TextSpan(text: actionLabel, style: TogetherTypography.label),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final iconWidth = actionSymbol == null && actionIcon == null
          ? TogetherIcons.inline + TogetherSpacing.x4
          : TogetherIcons.button + TogetherSpacing.x4;
      final actionWidth = actionPainter.width + iconWidth + 24;
      final fitsInline =
          constraints.maxWidth.isFinite &&
          titlePainter.width + TogetherSpacing.x12 + actionWidth <=
              constraints.maxWidth;
      titlePainter.dispose();
      actionPainter.dispose();

      final heading = Semantics(header: true, child: Text(title, style: style));
      final action = switch (actionVariant) {
        TogetherButtonVariant.primary || TogetherButtonVariant.contextualPrimary
            when fitsInline =>
          TogetherContextualAction(
            key: actionKey,
            label: actionLabel,
            icon: actionSymbol == null
                ? actionIcon ?? Icons.add_rounded
                : TogetherIconography.of(actionSymbol!),
            onPressed: onAction,
          ),
        TogetherButtonVariant.primary ||
        TogetherButtonVariant.contextualPrimary => TogetherButton(
          key: actionKey,
          label: actionLabel,
          onPressed: onAction,
          variant: TogetherButtonVariant.primary,
          leadingSymbol: actionSymbol,
          leading: actionSymbol == null
              ? actionIcon ?? Icons.add_rounded
              : null,
          fullWidth: true,
        ),
        _ => TogetherButton(
          key: actionKey,
          label: actionLabel,
          onPressed: onAction,
          variant: actionVariant,
          leadingSymbol: actionAtEnd ? null : actionSymbol,
          leading: actionAtEnd ? null : actionIcon,
          trailingSymbol: actionAtEnd ? actionSymbol : null,
          trailing: actionAtEnd ? actionIcon : null,
          fullWidth: !fitsInline,
        ),
      };
      if (fitsInline) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: heading),
            const SizedBox(width: TogetherSpacing.x12),
            action,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          const SizedBox(height: TogetherSpacing.x8),
          action,
        ],
      );
    },
  );
}

class TogetherPageHeader extends StatelessWidget {
  const TogetherPageHeader({
    super.key,
    required this.title,
    this.description,
    this.trailing,
  });
  final String title;
  final String? description;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          ?trailing,
        ],
      ),
      if (description != null)
        Text(description!, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

class TogetherDateTile extends StatelessWidget {
  const TogetherDateTile({
    super.key,
    required this.dayOfWeek,
    required this.day,
    required this.month,
    required this.fullDateLabel,
    this.onTap,
    this.selected = false,
  });
  final String dayOfWeek, day, month, fullDateLabel;
  final VoidCallback? onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) => Semantics(
    label: fullDateLabel,
    onTap: onTap,
    selected: selected,
    button: onTap != null,
    excludeSemantics: true,
    child: TogetherCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(dayOfWeek),
          Text(day, style: Theme.of(context).textTheme.titleLarge),
          Text(month),
        ],
      ),
    ),
  );
}

class TogetherTextField extends StatefulWidget {
  const TogetherTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.clearable = false,
    this.clearLabel = 'Clear text',
    this.onClear,
    this.maxLength,
    this.showCounter = true,
    this.minLines,
    this.maxHeight,
    this.prefixText,
    this.suffixText,
    this.semanticIcon,
    this.trailingActionIcon,
    this.onTrailingAction,
    this.trailingActionLabel,
    this.obscureText = false,
    this.showObscureTextToggle = false,
    this.maxLengthEnforcement = MaxLengthEnforcement.enforced,
    this.inputFormatters,
    this.autofocus = false,
  }) : assert(maxLength == null || maxLength > 0),
       assert(maxHeight == null || maxHeight > 0),
       assert(minLines == null || minLines > 0),
       assert(
         (trailingActionIcon == null) == (onTrailingAction == null),
         'Provide both trailingActionIcon and onTrailingAction.',
       ),
       assert(
         trailingActionIcon == null || trailingActionLabel != null,
         'A trailing action requires an accessible label.',
       ),
       assert(
         !showObscureTextToggle || obscureText,
         'The visibility toggle is only valid for an obscured field.',
       );

  /// Optional externally owned controller. When omitted, this field owns a
  /// controller for the lifetime of its State so clear and counter updates
  /// work without moving form data into application state.
  final TextEditingController? controller;
  final String? label, hint, helper, error;
  final Widget? leading, trailing;
  final bool enabled;
  final int? maxLines;
  final TextInputType? keyboardType;

  /// Optional externally owned focus node. The field creates and disposes a
  /// local node when this is null.
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final bool clearable;
  final String clearLabel;
  final VoidCallback? onClear;
  final int? maxLength;
  final bool showCounter;
  final int? minLines;
  final double? maxHeight;
  final String? prefixText, suffixText;
  final TogetherSymbol? semanticIcon;
  final Widget? trailingActionIcon;
  final VoidCallback? onTrailingAction;
  final String? trailingActionLabel;
  final bool obscureText;
  final bool showObscureTextToggle;
  final MaxLengthEnforcement? maxLengthEnforcement;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;

  @override
  State<TogetherTextField> createState() => _TogetherTextFieldState();
}

class _TogetherTextFieldState extends State<TogetherTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;
  bool _obscureTextVisible = false;

  @override
  void initState() {
    super.initState();
    _attachController(widget.controller);
    _attachFocusNode(widget.focusNode);
  }

  @override
  void didUpdateWidget(covariant TogetherTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController();
      _attachController(widget.controller);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      _detachFocusNode();
      _attachFocusNode(widget.focusNode);
    }
    if (!oldWidget.obscureText && widget.obscureText) {
      _obscureTextVisible = false;
    }
  }

  void _attachController(TextEditingController? controller) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController();
    _controller.addListener(_handleControllerChanged);
  }

  void _detachController() {
    _controller.removeListener(_handleControllerChanged);
    if (_ownsController) _controller.dispose();
  }

  void _attachFocusNode(FocusNode? focusNode) {
    _ownsFocusNode = focusNode == null;
    _focusNode = focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChanged);
  }

  void _detachFocusNode() {
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  void _handleFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _detachController();
    _detachFocusNode();
    super.dispose();
  }

  void _clear() {
    if (!widget.enabled || widget.readOnly || _controller.text.isEmpty) return;
    final preserveFocus = _focusNode.hasFocus;
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    if (preserveFocus) _focusNode.requestFocus();
  }

  void _handleChanged(String value) {
    widget.onChanged?.call(value);
  }

  Widget? _counterBuilder(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    int? maxLength,
  }) {
    if (maxLength == null || !widget.showCounter) return null;
    final palette = Theme.of(context).extension<TogetherPalette>()!;
    final label = '$currentLength of $maxLength characters';
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Text(
          '$currentLength / $maxLength',
          style: TogetherTypography.caption.copyWith(
            color: currentLength > maxLength
                ? Theme.of(context).colorScheme.error
                : palette.secondaryText,
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffix(BuildContext context) {
    final canMutate = widget.enabled && !widget.readOnly;
    final showClear =
        widget.clearable && canMutate && _controller.text.isNotEmpty;
    final hasPasswordToggle = widget.showObscureTextToggle;
    final hasAction =
        widget.trailingActionIcon != null && widget.onTrailingAction != null;
    final slots = [
      if (widget.trailing != null) widget.trailing!,
      if (hasAction)
        IconButton(
          tooltip: widget.trailingActionLabel,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: canMutate ? widget.onTrailingAction : null,
          icon: widget.trailingActionIcon!,
        ),
      if (hasPasswordToggle)
        IconButton(
          tooltip: _obscureTextVisible ? 'Hide password' : 'Show password',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: canMutate
              ? () => setState(() => _obscureTextVisible = !_obscureTextVisible)
              : null,
          icon: TogetherSymbolIcon(
            _obscureTextVisible ? TogetherSymbol.eyeOff : TogetherSymbol.eye,
            size: TogetherIcons.button,
          ),
        ),
      if (showClear)
        Focus(
          canRequestFocus: false,
          descendantsAreFocusable: false,
          child: IconButton(
            tooltip: widget.clearLabel,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _clear,
            icon: const TogetherSymbolIcon(
              TogetherSymbol.close,
              size: TogetherIcons.button,
            ),
          ),
        ),
    ];
    if (slots.isEmpty) return null;
    if (slots.length == 1) return slots.single;
    return Row(mainAxisSize: MainAxisSize.min, children: slots);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final hasError = widget.error?.isNotEmpty ?? false;
    final radius = BorderRadius.circular(TogetherRadius.medium);
    final normalBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: palette.controlOutline),
    );
    final disabledBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: palette.border),
    );
    final focusBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: palette.controlOutline, width: 1.5),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: palette.error, width: 1.2),
    );
    final suffix = _buildSuffix(context);
    final maxLines = widget.maxLines;
    final minLines = widget.minLines ?? (maxLines == 1 ? null : 1);
    final field = TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: maxLines,
      minLines: minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      maxLength: widget.maxLength,
      maxLengthEnforcement: widget.maxLengthEnforcement,
      buildCounter: _counterBuilder,
      obscureText: widget.obscureText && !_obscureTextVisible,
      onChanged: _handleChanged,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: hasError ? null : widget.helper,
        errorText: hasError ? widget.error : null,
        prefix: widget.prefixText == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: TogetherSpacing.x8,
                ),
                child: Text(
                  widget.prefixText!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ),
        suffix: widget.suffixText == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: TogetherSpacing.x8,
                ),
                child: Text(
                  widget.suffixText!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ),
        prefixIcon:
            widget.leading ??
            (widget.semanticIcon == null
                ? null
                : TogetherSymbolIcon(
                    widget.semanticIcon!,
                    size: TogetherIcons.button,
                  )),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 48,
        ),
        border: normalBorder,
        enabledBorder: hasError ? errorBorder : normalBorder,
        focusedBorder: hasError ? errorBorder : focusBorder,
        disabledBorder: disabledBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),
    );
    if (widget.maxHeight == null || maxLines == 1) return field;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight!),
      child: field,
    );
  }
}

/// A compact, plainly labeled secondary navigation action.
class TogetherSectionAction extends StatelessWidget {
  const TogetherSectionAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.brightness == Brightness.dark
        ? TogetherColors.sectionActionDark
        : TogetherColors.sectionActionLight;
    final direction = Directionality.of(context);
    return Semantics(
      label: label,
      button: true,
      enabled: onPressed != null,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 48,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      softWrap: true,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: onPressed == null
                            ? theme.disabledColor
                            : foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: TogetherSpacing.x4),
                  Icon(
                    direction == TextDirection.rtl
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded,
                    size: TogetherIcons.inline,
                    color: onPressed == null ? theme.disabledColor : foreground,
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

/// A compact in-place disclosure action with explicit expanded semantics.
class TogetherDisclosureAction extends StatelessWidget {
  const TogetherDisclosureAction({
    super.key,
    required this.label,
    required this.expanded,
    required this.onPressed,
  });

  final String label;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.brightness == Brightness.dark
        ? TogetherColors.sectionActionDark
        : TogetherColors.sectionActionLight;
    final reduce = TogetherMotion.shouldReduce(context);
    return Semantics(
      button: true,
      expanded: expanded,
      label: label,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 48,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: TogetherSpacing.x4),
                  AnimatedRotation(
                    turns: expanded ? .5 : 0,
                    duration: reduce ? Duration.zero : TogetherMotion.standard,
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: TogetherIcons.inline,
                      color: foreground,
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

/// Keeps section navigation beside its heading when the measured content fits.
/// At compact widths it moves the readable action onto its own line.
class TogetherResponsiveSectionActionHeader extends StatelessWidget {
  const TogetherResponsiveSectionActionHeader({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.titleStyle,
    this.actionKey,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final TextStyle? titleStyle;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = titleStyle ?? Theme.of(context).textTheme.headlineSmall!;
      final titlePainter = TextPainter(
        text: TextSpan(text: title, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final actionStyle = Theme.of(context).textTheme.labelLarge!;
      final actionPainter = TextPainter(
        text: TextSpan(text: actionLabel, style: actionStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fitsInline =
          constraints.maxWidth.isFinite &&
          titlePainter.width + actionPainter.width + 44 <= constraints.maxWidth;
      titlePainter.dispose();
      actionPainter.dispose();
      final heading = Semantics(header: true, child: Text(title, style: style));
      final action = TogetherSectionAction(
        key: actionKey,
        label: actionLabel,
        onPressed: onAction,
      );
      if (fitsInline) {
        return Row(
          children: [
            Expanded(child: heading),
            action,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          Align(alignment: AlignmentDirectional.centerEnd, child: action),
        ],
      );
    },
  );
}

@immutable
class TogetherDropdownOption<T> {
  const TogetherDropdownOption({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  final T value;
  final String label;
  final bool enabled;
}

/// A theme-aware anchored dropdown for Together forms.
///
/// MenuAnchor supplies focus traversal, keyboard activation, outside-tap and
/// system-back dismissal. Selection is only reported after an option is
/// activated; merely opening or dismissing the menu does not mutate the form.
class TogetherDropdownField<T> extends StatelessWidget {
  const TogetherDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.error,
    this.enabled = true,
    this.required = false,
    this.semanticLabel,
    this.focusNode,
  });

  final String label;
  final T? value;
  final List<TogetherDropdownOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final String? error;
  final bool enabled;
  final bool required;
  final String? semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final palette = theme.extension<TogetherPalette>()!;
      final media = MediaQuery.of(context);
      final surface = theme.colorScheme.surface;
      final fieldSurface = theme.brightness == Brightness.dark
          ? TogetherColors.darkCanvas
          : TogetherColors.canvas;
      final selected = options.where((option) => option.value == value);
      final selectedOption = selected.isEmpty ? null : selected.first;
      final effectiveLabel = semanticLabel ?? label;
      final width = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : media.size.width - media.padding.horizontal;
      final menuHeight =
          (media.size.height -
                  media.padding.vertical -
                  media.viewInsets.bottom -
                  32)
              .clamp(80.0, 480.0)
              .toDouble();
      final borderColor = error == null
          ? palette.controlOutline
          : theme.colorScheme.error;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              children: [
                if (required)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
            ),
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: TogetherSpacing.x8),
          MenuAnchor(
            childFocusNode: focusNode,
            consumeOutsideTap: false,
            crossAxisUnconstrained: false,
            reservedPadding: EdgeInsets.zero,
            style: MenuStyle(
              alignment: AlignmentDirectional.bottomStart,
              backgroundColor: WidgetStatePropertyAll(surface),
              surfaceTintColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              minimumSize: WidgetStatePropertyAll(Size(width, 0)),
              maximumSize: WidgetStatePropertyAll(Size(width, menuHeight)),
              padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
              elevation: const WidgetStatePropertyAll(1),
              side: WidgetStatePropertyAll(
                BorderSide(color: palette.controlOutline),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TogetherRadius.medium),
                ),
              ),
            ),
            alignmentOffset: const Offset(0, 4),
            menuChildren: [
              SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final option in options)
                      SizedBox(
                        width: double.infinity,
                        child: Semantics(
                          key: ValueKey('together-dropdown-${option.value}'),
                          container: true,
                          selected: option.value == value,
                          inMutuallyExclusiveGroup: true,
                          child: MenuItemButton(
                            onPressed:
                                enabled && option.enabled && onChanged != null
                                ? () => onChanged!(option.value)
                                : null,
                            style: ButtonStyle(
                              fixedSize: WidgetStatePropertyAll(
                                Size.fromWidth(width),
                              ),
                              minimumSize: const WidgetStatePropertyAll(
                                Size(48, 48),
                              ),
                              padding: const WidgetStatePropertyAll(
                                EdgeInsetsDirectional.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              backgroundColor: WidgetStatePropertyAll(
                                option.value == value
                                    ? TogetherColors.sage
                                    : Colors.transparent,
                              ),
                              foregroundColor: WidgetStatePropertyAll(
                                option.value == value
                                    ? TogetherColors.ink
                                    : theme.colorScheme.onSurface,
                              ),
                              shape: WidgetStatePropertyAll(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    TogetherRadius.small,
                                  ),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    option.label,
                                    softWrap: true,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: option.value == value
                                          ? TogetherColors.ink
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (option.value == value) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check,
                                    size: 18,
                                    color: TogetherColors.ink,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            builder: (context, controller, _) => PopScope<Object?>(
              canPop: !controller.isOpen,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && controller.isOpen) controller.close();
              },
              child: Semantics(
                label: effectiveLabel,
                value: selectedOption?.label ?? hint,
                hint: error,
                button: true,
                enabled: enabled && onChanged != null,
                expanded: controller.isOpen,
                child: Material(
                  color: fieldSurface,
                  borderRadius: BorderRadius.circular(TogetherRadius.small),
                  child: InkWell(
                    focusNode: focusNode,
                    onTap: enabled && onChanged != null
                        ? () => controller.isOpen
                              ? controller.close()
                              : controller.open()
                        : null,
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    child: InputDecorator(
                      isEmpty: selectedOption == null,
                      decoration: InputDecoration(
                        enabled: enabled && onChanged != null,
                        errorText: error,
                        filled: true,
                        fillColor: fieldSurface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.small,
                          ),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.small,
                          ),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.small,
                          ),
                          borderSide: BorderSide(color: palette.border),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.small,
                          ),
                          borderSide: BorderSide(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedOption?.label ?? hint ?? '',
                              softWrap: true,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: selectedOption == null
                                    ? palette.secondaryText
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            controller.isOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: palette.secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class TogetherEmptyState extends StatelessWidget {
  const TogetherEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.action,
  });
  final String title, description;
  final IconData? icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => TogetherCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon == null)
          Text(title, style: Theme.of(context).textTheme.titleLarge)
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Theme.of(context).extension<TogetherPalette>()!.accent,
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
        const SizedBox(height: 8),
        Text(description),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
}

/// A normal-sized primary action for an empty-state card. It remains
/// content-width when it fits and fills the card's content width only when the
/// measured label and icon cannot fit at the current text scale.
class TogetherResponsiveEmptyAction extends StatelessWidget {
  const TogetherResponsiveEmptyAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.leadingSymbol,
    this.trailing,
    this.trailingSymbol,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leading;
  final TogetherSymbol? leadingSymbol;
  final IconData? trailing;
  final TogetherSymbol? trailingSymbol;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final text = TextPainter(
        text: TextSpan(text: label, style: TogetherTypography.label),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final iconCount = [
        leading != null || leadingSymbol != null,
        trailing != null || trailingSymbol != null,
      ].where((hasIcon) => hasIcon).length;
      final intrinsicWidth =
          text.width +
          (TogetherSpacing.x8 + TogetherIcons.button) * iconCount +
          44;
      final needsFullWidth =
          constraints.maxWidth.isFinite &&
          intrinsicWidth > constraints.maxWidth;
      text.dispose();

      return TogetherButton(
        label: label,
        onPressed: onPressed,
        leading: leading,
        leadingSymbol: leadingSymbol,
        trailing: trailing,
        trailingSymbol: trailingSymbol,
        fullWidth: needsFullWidth,
      );
    },
  );
}

/// Scrollable content for a modal editor or detail sheet. The modal route
/// reacts to Android's IME insets; this viewport keeps long form content and
/// its actions reachable within the resulting height.
class TogetherModalScrollContent extends StatelessWidget {
  const TogetherModalScrollContent({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : TogetherMotion.fast;
    return AnimatedPadding(
      duration: duration,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: constraints.maxHeight),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

class TogetherLoadingState extends StatelessWidget {
  const TogetherLoadingState({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MediaQuery.disableAnimationsOf(context)
            ? const Icon(Icons.more_horiz)
            : const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
        const SizedBox(width: 8),
        Flexible(child: Text(label)),
      ],
    ),
  );
}

class TogetherErrorState extends StatelessWidget {
  const TogetherErrorState({
    super.key,
    required this.title,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });
  final String title, message;
  final String? retryLabel;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => TogetherEmptyState(
    title: title,
    description: message,
    icon: Icons.error_outline,
    action: onRetry == null
        ? null
        : TogetherButton(label: retryLabel ?? 'Retry', onPressed: onRetry),
  );
}
