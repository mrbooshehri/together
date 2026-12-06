import "package:flutter/material.dart";

import "../design_system/design_system.dart";
import "../l10n/app_localizations.dart";
import "app_destinations.dart";

/// Presents an application-level sheet above the shell and its floating dock.
Future<T?> showTogetherModal<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool isDismissible = true,
  bool enableDrag = true,
}) => showModalBottomSheet<T>(
  // Start from the root Navigator itself. Flutter captures inherited
  // themes from the supplied context when a modal route is pushed; using
  // a descendant context freezes local theme overrides at open time.
  context: Navigator.of(context, rootNavigator: true).context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
  builder: builder,
);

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
    required this.onQuickActions,
  });
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelect;
  final VoidCallback onQuickActions;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final inactiveColor = dark
        ? TogetherColors.navigationDockInactiveDark
        : TogetherColors.darkInk;
    final expanded = MediaQuery.textScalerOf(context).scale(10) > 14;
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
            borderRadius: BorderRadius.circular(TogetherRadius.pill),
            child: AnimatedContainer(
              duration: duration,
              decoration: BoxDecoration(
                color: d == selected
                    ? TogetherColors.darkInk
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(TogetherRadius.pill),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    d.icon,
                    size: 22,
                    color: d == selected ? TogetherColors.ink : inactiveColor,
                  ),
                  Text(
                    d.label(s),
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      color: d == selected ? TogetherColors.ink : inactiveColor,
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            key: const ValueKey('navigation-dock-surface'),
            height: expanded ? 120 : ShellTokens.dockHeight,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: dark
                  ? TogetherColors.navigationDockDark
                  : TogetherColors.ink,
              border: dark
                  ? Border.all(color: TogetherColors.navigationDockOutlineDark)
                  : null,
              borderRadius: BorderRadius.circular(TogetherRadius.extraLarge),
              boxShadow: TogetherShadows.floating,
            ),
            child: expanded
                ? Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: destinations.take(2).map(item).toList(),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: destinations.skip(2).map(item).toList(),
                        ),
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: destinations.map(item).toList(),
                  ),
          ),
        ),
        const SizedBox(width: TogetherSpacing.x8),
        Container(
          key: const ValueKey('quick-actions-fab-surface'),
          width: ShellTokens.actionSize,
          height: ShellTokens.actionSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).brightness == Brightness.dark
                ? ShellTokens.actionDark
                : ShellTokens.actionLight,
            boxShadow: TogetherShadows.floating,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: s.quickActions,
              onPressed: onQuickActions,
              icon: const Icon(
                Icons.add_rounded,
                color: TogetherColors.ink,
                size: 28,
              ),
            ),
          ),
        ),
      ],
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
