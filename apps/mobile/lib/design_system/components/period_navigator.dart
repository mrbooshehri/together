import 'package:flutter/material.dart';

import '../tokens/tokens.dart';

enum TogetherPeriodSurface { month, year, week }

/// A compact trailing previous/current/next control recessed into its parent.
/// The capsule always uses the application canvas token so it reads as a cutout
/// inside event cards in both light and dark appearance.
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
  Widget build(BuildContext context) =>
      showCurrentPeriodShortcut || onCurrentPeriod != null
      ? _withCurrentShortcut(context)
      : _arrowsOnly(context);

  Widget _arrowsOnly(BuildContext context) {
    assert(!showCurrentPeriodShortcut || onCurrentPeriod != null);
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      width: 96,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            key: ValueKey(switch (variant) {
              TogetherPeriodSurface.month => 'calendar-month-navigation-pill',
              TogetherPeriodSurface.year => 'calendar-year-navigation-pill',
              TogetherPeriodSurface.week => 'agenda-week-navigation-pill',
            }),
            width: 96,
            height: 32,
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(TogetherRadius.pill),
            ),
          ),
          Row(
            children: [
              _PeriodArrow(
                label: previousLabel,
                icon: rtl ? Icons.chevron_right : Icons.chevron_left,
                color: theme.colorScheme.onSurfaceVariant,
                onTap: onPrevious,
              ),
              _PeriodArrow(
                label: nextLabel,
                icon: rtl ? Icons.chevron_left : Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
                onTap: onNext,
              ),
            ],
          ),
          IgnorePointer(
            child: Container(
              key: const ValueKey('period-navigation-divider'),
              width: 1,
              height: 18,
              color: theme.colorScheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _withCurrentShortcut(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final capsuleWidth = showCurrentPeriodShortcut ? 144.0 : 96.0;
    final arrowColor = theme.colorScheme.onSurfaceVariant;
    return SizedBox(
      key: ValueKey('$shortcutKeyPrefix-period-navigation-slot'),
      width: 144,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedPositioned(
            right: 0,
            top: 8,
            width: capsuleWidth,
            height: 32,
            duration: TogetherMotion.shouldReduce(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: Container(
              key: ValueKey('$shortcutKeyPrefix-period-navigation-capsule'),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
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
              icon: rtl ? Icons.chevron_right : Icons.chevron_left,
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
              icon: rtl ? Icons.chevron_left : Icons.chevron_right,
              color: arrowColor,
              onTap: onNext,
            ),
          ),
          Positioned(
            right: 96,
            top: 0,
            width: 48,
            height: 48,
            child: IgnorePointer(
              ignoring: !showCurrentPeriodShortcut,
              child: ExcludeFocus(
                excluding: !showCurrentPeriodShortcut,
                child: ExcludeSemantics(
                  excluding: !showCurrentPeriodShortcut,
                  child: AnimatedOpacity(
                    opacity: showCurrentPeriodShortcut ? 1 : 0,
                    duration: TogetherMotion.shouldReduce(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: Semantics(
                      container: true,
                      label: showCurrentPeriodShortcut
                          ? currentPeriodLabel
                          : null,
                      button: true,
                      enabled:
                          showCurrentPeriodShortcut && onCurrentPeriod != null,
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
                          size: 18,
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
                duration: TogetherMotion.shouldReduce(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey('$shortcutKeyPrefix-shortcut-divider'),
                  color: theme.colorScheme.outlineVariant,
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
                color: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _PeriodArrow extends StatelessWidget {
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
