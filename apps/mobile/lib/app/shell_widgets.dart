import "dart:math" as math;

import "package:flutter/material.dart";

import "../design_system/design_system.dart";
import "../l10n/app_localizations.dart";
import "app_destinations.dart";

export "../design_system/modal.dart"
    show showTogetherConfirmation, showTogetherDialog, showTogetherModal;

abstract final class ShellTokens {
  static const actionLight = Color(0xFFA8C9AF);
  static const actionDark = Color(0xFF82AD8D);
  static const dockHeight = 66.0;
  static const actionSize = 60.0;
}

class TogetherShellHeader extends StatelessWidget {
  const TogetherShellHeader({super.key, required this.onProfile});
  final VoidCallback onProfile;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text("together.", style: TogetherTypography.brand)),
      IconButton.filledTonal(
        onPressed: onProfile,
        tooltip: AppLocalizations.of(context)!.profileSettings,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        icon: const TogetherSymbolIcon(TogetherSymbol.userRound),
      ),
    ],
  );
}

/// Shared persistent title and peer-tab treatment for focused root workspaces.
/// The caller places this widget in a [PinnedHeaderSliver].
class TogetherStickyWorkspaceHeader extends StatelessWidget {
  const TogetherStickyWorkspaceHeader({
    super.key,
    required this.title,
    required this.tabs,
  });

  final String title;
  final Widget tabs;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: TogetherSpacing.x12),
          tabs,
        ],
      ),
    ),
  );
}

/// Shared header for secondary pages with back navigation.
///
/// The Together wordmark sits beside Back; the optional profile control stays
/// aligned to the opposite edge. Pages with privacy actions may supply a
/// trailing control group instead of the profile button.
class TogetherSecondaryPageHeader extends StatelessWidget {
  const TogetherSecondaryPageHeader({
    super.key,
    required this.onBack,
    this.onProfile,
    this.trailing,
  }) : assert(onProfile == null || trailing == null);

  final VoidCallback onBack;
  final VoidCallback? onProfile;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: AppLocalizations.of(context)!.back,
        onPressed: onBack,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        icon: const TogetherSymbolIcon(TogetherSymbol.arrowBack),
      ),
      Expanded(
        child: Text('together.', style: Theme.of(context).textTheme.titleLarge),
      ),
      if (trailing != null)
        trailing!
      else if (onProfile != null)
        IconButton.filledTonal(
          onPressed: onProfile,
          tooltip: AppLocalizations.of(context)!.profileSettings,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const TogetherSymbolIcon(TogetherSymbol.userRound),
        ),
    ],
  );
}

class TogetherNavigationDock extends StatelessWidget {
  const TogetherNavigationDock({
    super.key,
    required this.selected,
    required this.onSelect,
  });
  final AppDestination? selected;
  final ValueChanged<AppDestination> onSelect;

  /// Scroll extent after root content so its final item can clear the overlay.
  static double scrollClearance(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final dockAndMargin = scale > 1 ? 160 + (scale - 1) * 48 : 100.0;
    return MediaQuery.paddingOf(context).bottom + dockAndMargin;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final dockSurface = dark
        ? TogetherColors.navigationDockDark
        : TogetherColors.navigationDockLight;
    final destinations = AppDestination.values;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Primary navigation',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / destinations.length;
          final textStyle = theme.textTheme.labelSmall?.copyWith(
            fontSize: 11,
            height: 1.1,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          );
          var labelHeight = 0.0;
          for (final destination in destinations) {
            final painter = TextPainter(
              text: TextSpan(text: destination.label(s), style: textStyle),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              textAlign: TextAlign.center,
            )..layout(maxWidth: segmentWidth - 8);
            if (painter.height > labelHeight) labelHeight = painter.height;
            painter.dispose();
          }
          const iconBox = 24.0;
          const iconLabelGap = 6.0;
          final rowHeight = (iconBox + iconLabelGap + labelHeight + 16)
              .clamp(ShellTokens.dockHeight, double.infinity)
              .toDouble();
          final indicatorRadius = math.min(segmentWidth, rowHeight) / 2;
          final animationsDisabled = TogetherMotion.shouldReduce(context);
          final selectionDuration = animationsDisabled
              ? Duration.zero
              : TogetherMotion.selection;
          return Material(
            key: const ValueKey('navigation-dock-surface'),
            color: dockSurface,
            borderRadius: BorderRadius.circular(TogetherRadius.pill),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: rowHeight,
              child: Stack(
                children: [
                  if (selected != null)
                    AnimatedPositionedDirectional(
                      key: const ValueKey('navigation-dock-selection'),
                      start: segmentWidth * destinations.indexOf(selected!),
                      top: 0,
                      bottom: 0,
                      width: segmentWidth,
                      duration: selectionDuration,
                      curve: Curves.easeOutCubic,
                      child: AnimatedContainer(
                        duration: selectionDuration,
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: TogetherColors.navigationDockSelectionSurface,
                          borderRadius: BorderRadius.circular(indicatorRadius),
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      for (final destination in destinations)
                        Expanded(
                          child: Semantics(
                            key: ValueKey(
                              'navigation-destination-${destination.name}',
                            ),
                            button: true,
                            onTap: () => onSelect(destination),
                            selected: destination == selected,
                            label: destination.label(s),
                            child: ExcludeSemantics(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => onSelect(destination),
                                  customBorder: const StadiumBorder(),
                                  overlayColor: WidgetStateProperty.resolveWith(
                                    (states) {
                                      if (states.contains(
                                            WidgetState.pressed,
                                          ) &&
                                          destination != selected) {
                                        return dark
                                            ? TogetherColors
                                                  .navigationDockPressedDark
                                            : TogetherColors
                                                  .navigationDockPressedLight;
                                      }
                                      if (states.contains(
                                        WidgetState.focused,
                                      )) {
                                        return dark
                                            ? TogetherColors
                                                  .navigationDockFocusDark
                                            : TogetherColors
                                                  .navigationDockFocusLight;
                                      }
                                      if (states.contains(
                                            WidgetState.hovered,
                                          ) &&
                                          destination != selected) {
                                        return dark
                                            ? TogetherColors
                                                  .navigationDockHoverDark
                                            : TogetherColors
                                                  .navigationDockHoverLight;
                                      }
                                      return null;
                                    },
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          key: ValueKey(
                                            'navigation-icon-slot-${destination.name}',
                                          ),
                                          width: iconBox,
                                          height: iconBox,
                                          child: Center(
                                            child: AnimatedScale(
                                              scale: destination == selected
                                                  ? 1
                                                  : 22 / 24,
                                              duration: selectionDuration,
                                              curve: Curves.easeOutCubic,
                                              child: TweenAnimationBuilder<Color?>(
                                                tween: ColorTween(
                                                  end: destination == selected
                                                      ? TogetherColors
                                                            .navigationDockSelectionForeground
                                                      : TogetherColors
                                                            .navigationDockInactive,
                                                ),
                                                duration: selectionDuration,
                                                curve: Curves.easeOutCubic,
                                                builder: (context, color, _) =>
                                                    Icon(
                                                      TogetherIconography.of(
                                                        destination.symbol,
                                                      ),
                                                      size: 24,
                                                      color: color,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: iconLabelGap),
                                        SizedBox(
                                          key: ValueKey(
                                            'navigation-label-slot-${destination.name}',
                                          ),
                                          width: segmentWidth - 8,
                                          height: labelHeight,
                                          child: Align(
                                            alignment: Alignment.bottomCenter,
                                            child: AnimatedDefaultTextStyle(
                                              duration: selectionDuration,
                                              curve: Curves.easeOutCubic,
                                              style:
                                                  textStyle?.copyWith(
                                                    color:
                                                        destination == selected
                                                        ? TogetherColors
                                                              .navigationDockSelectedLabel
                                                        : TogetherColors
                                                              .navigationDockInactive,
                                                    fontWeight:
                                                        destination == selected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ) ??
                                                  const TextStyle(),
                                              child: Text(
                                                destination.label(s),
                                                textAlign: TextAlign.center,
                                                softWrap: true,
                                              ),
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
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class TogetherActionRow extends StatelessWidget {
  const TogetherActionRow({
    super.key,
    required this.title,
    required this.symbol,
    required this.onTap,
    this.description,
  });
  final String title;
  final String? description;
  final TogetherSymbol symbol;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsetsDirectional.symmetric(
      horizontal: 8,
      vertical: 2,
    ),
    leading: CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: TogetherSymbolIcon(
        symbol,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
    title: Text(title),
    subtitle: description == null ? null : Text(description!),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TogetherRadius.medium),
    ),
  );
}
