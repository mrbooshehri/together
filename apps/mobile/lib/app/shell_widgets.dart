import "package:flutter/material.dart";

import "../design_system/design_system.dart";
import "../l10n/app_localizations.dart";
import "app_destinations.dart";

export "../design_system/modal.dart"
    show showTogetherConfirmation, showTogetherDialog, showTogetherModal;

abstract final class ShellTokens {
  static const actionLight = Color(0xFFA8C9AF);
  static const actionDark = Color(0xFF82AD8D);
  static const dockHeight = 64.0;
  static const actionSize = 60.0;
}

class TogetherShellHeader extends StatelessWidget {
  const TogetherShellHeader({super.key, required this.onProfile});
  final VoidCallback onProfile;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text("together.", style: Theme.of(context).textTheme.titleLarge),
      ),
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
    final dockAndMargin = scale > 1 ? 160 + (scale - 1) * 48 : 96.0;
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
          const inset = TogetherSpacing.x8;
          const segmentInset = TogetherSpacing.x4;
          final innerWidth = constraints.maxWidth - inset * 2;
          final segmentWidth = innerWidth / destinations.length;
          final textStyle = theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w500,
          );
          var labelHeight = 0.0;
          for (final destination in destinations) {
            final painter = TextPainter(
              text: TextSpan(text: destination.label(s), style: textStyle),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              textAlign: TextAlign.center,
            )..layout(maxWidth: segmentWidth - segmentInset * 2);
            if (painter.height > labelHeight) labelHeight = painter.height;
          }
          const iconBox = 28.0;
          const rowVerticalInset = 4.0;
          const iconLabelGap = TogetherSpacing.x4;
          final rowHeight =
              rowVerticalInset * 2 + iconBox + iconLabelGap + labelHeight;
          final animationsDisabled = TogetherMotion.shouldReduce(context);
          final selectionDuration = animationsDisabled
              ? Duration.zero
              : TogetherMotion.selection;
          return Material(
            key: const ValueKey('navigation-dock-surface'),
            color: dockSurface,
            borderRadius: BorderRadius.circular(TogetherRadius.pill),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: inset),
              child: SizedBox(
                height: rowHeight,
                child: Stack(
                  children: [
                    if (selected != null)
                      AnimatedPositionedDirectional(
                        key: const ValueKey('navigation-dock-selection'),
                        start: segmentWidth * destinations.indexOf(selected!),
                        top: 2,
                        bottom: 2,
                        width: segmentWidth,
                        duration: selectionDuration,
                        curve: Curves.easeOutCubic,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: segmentInset,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color:
                                  TogetherColors.navigationDockSelectionSurface,
                              borderRadius: BorderRadius.circular(
                                TogetherRadius.large,
                              ),
                            ),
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
                                    borderRadius: BorderRadius.circular(
                                      TogetherRadius.large,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: segmentInset,
                                        vertical: rowVerticalInset,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: iconBox,
                                            height: iconBox,
                                            child: Center(
                                              child: AnimatedScale(
                                                scale: destination == selected
                                                    ? 1
                                                    : 22 / 27,
                                                duration: selectionDuration,
                                                curve: Curves.easeOutCubic,
                                                child: TweenAnimationBuilder<Color?>(
                                                  tween: ColorTween(
                                                    begin:
                                                        destination == selected
                                                        ? TogetherColors
                                                              .navigationDockSelectionForeground
                                                        : TogetherColors
                                                              .navigationDockInactive,
                                                    end: destination == selected
                                                        ? TogetherColors
                                                              .navigationDockSelectionForeground
                                                        : TogetherColors
                                                              .navigationDockInactive,
                                                  ),
                                                  duration: selectionDuration,
                                                  curve: Curves.easeOutCubic,
                                                  builder:
                                                      (
                                                        context,
                                                        color,
                                                        _,
                                                      ) => Icon(
                                                        TogetherIconography.of(
                                                          destination.symbol,
                                                        ),
                                                        size: 27,
                                                        color: color,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: iconLabelGap),
                                          AnimatedDefaultTextStyle(
                                            duration: selectionDuration,
                                            curve: Curves.easeOutCubic,
                                            style:
                                                textStyle?.copyWith(
                                                  color: destination == selected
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
