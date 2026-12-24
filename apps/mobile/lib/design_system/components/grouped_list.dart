import 'package:flutter/material.dart';

import '../theme/together_theme.dart';
import '../tokens/tokens.dart';
import 'components.dart'
    show
        TogetherButton,
        TogetherButtonVariant,
        TogetherCard,
        TogetherSectionHeader;

/// A compact collection of related rows. The parent owns the 12 dp gap
/// between this card and adjacent standalone cards.
class TogetherGroupedListCard extends StatelessWidget {
  const TogetherGroupedListCard({
    super.key,
    required this.children,
    this.showDividers = false,
  });

  final List<Widget> children;
  final bool showDividers;

  @override
  Widget build(BuildContext context) => TogetherCard(
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (showDividers && index > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 56),
              child: Divider(
                height: 1,
                thickness: 1,
                color: Theme.of(context)
                    .extension<TogetherPalette>()!
                    .border
                    .withValues(alpha: 0.62),
              ),
            ),
          children[index],
        ],
      ],
    ),
  );
}

/// A section heading and grouped card with the app-wide collection spacing.
class TogetherGroupedSection extends StatelessWidget {
  const TogetherGroupedSection({
    super.key,
    required this.title,
    required this.rows,
    this.subtitle,
    this.trailing,
    this.showDividers = false,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> rows;
  final bool showDividers;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TogetherSectionHeader(
        title: title,
        subtitle: subtitle,
        trailing: trailing,
      ),
      const SizedBox(height: TogetherSpacing.x12),
      TogetherGroupedListCard(showDividers: showDividers, children: rows),
    ],
  );
}

enum TogetherGroupedRowKind {
  destination,
  setting,
  control,
  status,
  destructive,
}

/// A responsive row for grouped navigation, settings, controls and status.
/// Rows size to their content so large text can wrap without clipping.
class TogetherGroupedRow extends StatelessWidget {
  const TogetherGroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.kind = TogetherGroupedRowKind.destination,
    this.leading,
    this.trailing,
    this.status,
    this.onTap,
    this.enabled = true,
    this.selected = false,
  });

  const TogetherGroupedRow.destination({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    required this.onTap,
    this.enabled = true,
    this.selected = false,
  }) : kind = TogetherGroupedRowKind.destination,
       status = null;

  const TogetherGroupedRow.setting({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.selected = false,
  }) : kind = TogetherGroupedRowKind.setting,
       status = null;

  const TogetherGroupedRow.control({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.trailing,
    this.enabled = true,
    this.selected = false,
  }) : kind = TogetherGroupedRowKind.control,
       status = null,
       onTap = null;

  const TogetherGroupedRow.status({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.status,
    this.enabled = true,
    this.selected = false,
  }) : kind = TogetherGroupedRowKind.status,
       trailing = null,
       onTap = null;

  const TogetherGroupedRow.destructive({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.onTap,
    this.enabled = true,
    this.selected = false,
  }) : kind = TogetherGroupedRowKind.destructive,
       trailing = null,
       status = null;

  final String title;
  final String? subtitle;
  final TogetherGroupedRowKind kind;
  final Widget? leading;
  final Widget? trailing;
  final String? status;
  final VoidCallback? onTap;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final destructive = kind == TogetherGroupedRowKind.destructive;
    final dark = theme.brightness == Brightness.dark;
    final color = destructive ? theme.colorScheme.error : null;
    final iconColor = destructive
        ? theme.colorScheme.error
        : (dark
              ? TogetherColors.groupedIconDark
              : TogetherColors.groupedIconLight);
    final chevronColor = dark
        ? TogetherColors.rowChevronDark
        : TogetherColors.rowChevronLight;
    final needsAction = switch (kind) {
      TogetherGroupedRowKind.destination ||
      TogetherGroupedRowKind.setting ||
      TogetherGroupedRowKind.destructive => true,
      TogetherGroupedRowKind.control || TogetherGroupedRowKind.status => false,
    };
    final enabled = this.enabled && (!needsAction || onTap != null);
    final effectiveTap = enabled ? onTap : null;
    final trailingWidget =
        trailing ??
        (kind == TogetherGroupedRowKind.destination
            ? Icon(Icons.chevron_right_rounded, color: chevronColor)
            : null);

    return Semantics(
      selected: selected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: effectiveTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: TogetherSpacing.x16,
                vertical: TogetherSpacing.x12,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    IconTheme(
                      data: IconThemeData(color: iconColor),
                      child: leading!,
                    ),
                    const SizedBox(width: TogetherSpacing.x12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: color,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: TogetherSpacing.x4),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  color ?? theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (status != null) ...[
                    const SizedBox(width: TogetherSpacing.x12),
                    Flexible(
                      child: Text(
                        status!,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                  ],
                  if (trailingWidget != null) ...[
                    const SizedBox(width: TogetherSpacing.x12),
                    trailingWidget,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared, keyboard-safe header/body container for short modal tasks.
class TogetherSheetFrame extends StatelessWidget {
  const TogetherSheetFrame({
    super.key,
    required this.title,
    required this.description,
    required this.children,
    this.bottomPadding = TogetherSpacing.x24,
  });

  final String title;
  final String description;
  final List<Widget> children;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    child: SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(
        TogetherSpacing.x24,
        0,
        TogetherSpacing.x24,
        bottomPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(description),
          const SizedBox(height: TogetherSpacing.x16),
          ...children,
        ],
      ),
    ),
  );
}

/// A responsive footer for focused editors. Two actions share equal widths at
/// ordinary sizes and stack when a narrow viewport or larger text needs room.
class TogetherEditorActionFooter extends StatelessWidget {
  const TogetherEditorActionFooter({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.saving = false,
    this.savingLabel,
    this.primaryKey,
    this.secondaryKey,
  }) : assert(secondaryLabel == null || onSecondary != null);

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool saving;
  final String? savingLabel;
  final Key? primaryKey;
  final Key? secondaryKey;

  @override
  Widget build(BuildContext context) {
    final secondary = secondaryLabel;
    final primary = TogetherButton(
      key: primaryKey,
      label: saving ? savingLabel ?? primaryLabel : primaryLabel,
      loading: saving,
      onPressed: saving ? null : onPrimary,
      fullWidth: secondary != null,
    );
    if (secondary == null) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: primary);
    }

    final cancel = TogetherButton(
      key: secondaryKey,
      label: secondary,
      variant: TogetherButtonVariant.secondary,
      onPressed: saving ? null : onSecondary,
      fullWidth: true,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cancel,
              const SizedBox(height: TogetherSpacing.x8),
              primary,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: cancel),
            const SizedBox(width: TogetherSpacing.x12),
            Expanded(child: primary),
          ],
        );
      },
    );
  }
}
