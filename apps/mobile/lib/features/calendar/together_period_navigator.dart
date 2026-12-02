import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

enum TogetherPeriodSurface { month, year }

class TogetherPeriodNavigator extends StatelessWidget {
  const TogetherPeriodNavigator({
    super.key,
    required this.variant,
    required this.previousLabel,
    required this.nextLabel,
    this.onPrevious,
    this.onNext,
    this.showCurrentPeriodShortcut = false,
    this.currentPeriodLabel = 'Go to current period',
    this.onCurrentPeriod,
    this.shortcutKeyPrefix = 'insights',
  });
  final TogetherPeriodSurface variant;
  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool showCurrentPeriodShortcut;
  final String currentPeriodLabel;
  final VoidCallback? onCurrentPeriod;
  final String shortcutKeyPrefix;

  @override
  Widget build(BuildContext context) {
    if (showCurrentPeriodShortcut || onCurrentPeriod != null) {
      assert(onCurrentPeriod != null);
      return _currentPeriodNavigator(context);
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final month = variant == TogetherPeriodSurface.month;
    return SizedBox(
      width: month ? 112 : 96,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            key: ValueKey(
              variant == TogetherPeriodSurface.month
                  ? 'calendar-month-navigation-pill'
                  : 'calendar-year-navigation-pill',
            ),
            width: month ? 112 : 96,
            height: month ? 40 : 32,
            decoration: BoxDecoration(
              color: month
                  ? dark
                        ? TogetherColors.calendarNavTrackDark
                        : TogetherColors.calendarNavTrackLight
                  : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(TogetherRadius.pill),
            ),
          ),
          if (month)
            Container(
              key: const ValueKey('calendar-month-navigation-arrow-capsule'),
              width: 96,
              height: 32,
              decoration: BoxDecoration(
                color: dark
                    ? TogetherColors.calendarNavArrowDark
                    : TogetherColors.calendarNavArrowLight,
                borderRadius: BorderRadius.circular(TogetherRadius.pill),
              ),
            ),
          SizedBox(
            width: 96,
            child: Row(
              children: [
                _PeriodArrow(
                  label: previousLabel,
                  icon: rtl ? Icons.chevron_right : Icons.chevron_left,
                  color: dark
                      ? TogetherColors.calendarNavIconDark
                      : TogetherColors.calendarNavIconLight,
                  onTap: onPrevious,
                ),
                _PeriodArrow(
                  label: nextLabel,
                  icon: rtl ? Icons.chevron_left : Icons.chevron_right,
                  color: dark
                      ? TogetherColors.calendarNavIconDark
                      : TogetherColors.calendarNavIconLight,
                  onTap: onNext,
                ),
              ],
            ),
          ),
          IgnorePointer(
            child: Container(
              key: const ValueKey('period-navigation-divider'),
              width: 1,
              height: 20,
              color: dark
                  ? TogetherColors.calendarNavDividerDark
                  : TogetherColors.calendarNavDividerLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _currentPeriodNavigator(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final capsuleWidth = showCurrentPeriodShortcut ? 144.0 : 96.0;
    final arrowColor = dark
        ? TogetherColors.calendarNavIconDark
        : TogetherColors.calendarNavIconLight;
    final dividerColor = dark
        ? TogetherColors.calendarNavDividerDark
        : TogetherColors.calendarNavDividerLight;

    return SizedBox(
      key: ValueKey('$shortcutKeyPrefix-period-navigation-slot'),
      width: 144,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedPositioned(
            right: 0,
            top: 9,
            width: capsuleWidth,
            height: 30,
            duration: duration,
            curve: Curves.easeInOut,
            child: Container(
              key: ValueKey('$shortcutKeyPrefix-period-navigation-capsule'),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(TogetherRadius.pill),
              ),
            ),
          ),
          Positioned(
            right: 48,
            top: 0,
            width: 48,
            height: 48,
            child: _PeriodArrow(
              label: previousLabel,
              icon: Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_right
                  : Icons.chevron_left,
              color: arrowColor,
              onTap: onPrevious,
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            width: 48,
            height: 48,
            child: _PeriodArrow(
              label: nextLabel,
              icon: Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left
                  : Icons.chevron_right,
              color: arrowColor,
              onTap: onNext,
            ),
          ),
          Positioned(
            right: 96,
            top: 0,
            width: 48,
            height: 48,
            child: ExcludeSemantics(
              excluding: !showCurrentPeriodShortcut,
              child: ExcludeFocus(
                excluding: !showCurrentPeriodShortcut,
                child: IgnorePointer(
                  ignoring: !showCurrentPeriodShortcut,
                  child: AnimatedOpacity(
                    opacity: showCurrentPeriodShortcut ? 1 : 0,
                    duration: duration,
                    curve: Curves.easeInOut,
                    child: Semantics(
                      label: showCurrentPeriodShortcut
                          ? currentPeriodLabel
                          : null,
                      button: showCurrentPeriodShortcut,
                      onTap: showCurrentPeriodShortcut ? onCurrentPeriod : null,
                      child: ExcludeSemantics(
                        child: IconButton(
                          key: ValueKey(
                            '$shortcutKeyPrefix-current-period-button',
                          ),
                          tooltip: showCurrentPeriodShortcut
                              ? currentPeriodLabel
                              : null,
                          onPressed: showCurrentPeriodShortcut
                              ? onCurrentPeriod
                              : null,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 48,
                            height: 48,
                          ),
                          style: IconButton.styleFrom(
                            foregroundColor: arrowColor,
                            backgroundColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                TogetherRadius.pill,
                              ),
                            ),
                          ),
                          icon: const Icon(
                            Icons.event_available_outlined,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 96,
            top: 16,
            width: 1,
            height: 16,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: showCurrentPeriodShortcut ? 1 : 0,
                duration: duration,
                curve: Curves.easeInOut,
                child: Container(
                  key: ValueKey('$shortcutKeyPrefix-shortcut-divider'),
                  color: dividerColor,
                ),
              ),
            ),
          ),
          Positioned(
            right: 48,
            top: 16,
            width: 1,
            height: 16,
            child: IgnorePointer(
              child: Container(
                key: const ValueKey('period-navigation-divider'),
                color: dividerColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodArrow extends StatelessWidget {
  const _PeriodArrow({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? Theme.of(context).disabledColor : color,
          ),
        ),
      ),
    ),
  );
}
