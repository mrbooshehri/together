import "package:flutter/material.dart";

import "../design_system/design_system.dart";
import "../l10n/app_localizations.dart";
import "app_destinations.dart";

export "../design_system/modal.dart" show showTogetherModal;

Future<T?> showTogetherDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showDialog<T>(
  context: Navigator.of(context, rootNavigator: true).context,
  useRootNavigator: true,
  barrierDismissible: barrierDismissible,
  builder: builder,
);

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
        icon: const Icon(Icons.person_outline_rounded),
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
        icon: const Icon(Icons.arrow_back_rounded),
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
          icon: const Icon(Icons.person_outline_rounded),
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
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : TogetherMotion.standard;
    Widget item(AppDestination d) => Expanded(
      child: Semantics(
        button: true,
        onTap: () => onSelect(d),
        selected: d == selected,
        label: d.label(s),
        child: ExcludeSemantics(
          child: InkWell(
            onTap: () => onSelect(d),
            borderRadius: BorderRadius.circular(TogetherRadius.large),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TogetherSpacing.x4,
                vertical: TogetherSpacing.x4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    decoration: BoxDecoration(
                      color: d == selected
                          ? TogetherColors.navigationDockSelected
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(TogetherRadius.large),
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 32,
                      child: Icon(
                        TogetherIconography.of(d.symbol),
                        size: 21,
                        color: d == selected
                            ? TogetherColors.navigationDockSelectedForeground
                            : TogetherColors.navigationDockInactive,
                      ),
                    ),
                  ),
                  const SizedBox(height: TogetherSpacing.x4),
                  Text(
                    d.label(s),
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: d == selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: TogetherColors.navigationDockInactive,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final destinations = AppDestination.values;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Primary navigation',
      child: Material(
        key: const ValueKey('navigation-dock-surface'),
        color: dockSurface,
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TogetherSpacing.x8,
            vertical: TogetherSpacing.x4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (final destination in destinations) item(destination),
            ],
          ),
        ),
      ),
    );
  }
}

class TogetherActionRow extends StatelessWidget {
  const TogetherActionRow({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.description,
  });
  final String title;
  final String? description;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsetsDirectional.symmetric(
      horizontal: 8,
      vertical: 2,
    ),
    leading: CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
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
