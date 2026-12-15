import 'package:flutter/material.dart';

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

enum TogetherButtonVariant { primary, secondary, outlined, text }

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
    this.key,
    this.selectedKey,
  });

  final T value;
  final String label;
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
    this.animateSelection = false,
  });

  final List<TogetherSegmentOption<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;
  final String? semanticLabel;
  final bool enabled;

  /// Moves a shared selection surface when the selected value changes.
  ///
  /// Defaults to false so existing selectors retain their current behavior.
  final bool animateSelection;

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
        if (painter.width > widestLabel) widestLabel = painter.width;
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
      final outerColor = Color.alphaBlend(
        TogetherColors.sage.withValues(alpha: dark ? 0.12 : 0.32),
        dark ? TogetherColors.darkCanvas : TogetherColors.canvas,
      );
      final selectedColor = !enabled
          ? theme.colorScheme.surfaceContainerLow
          : dark
          ? TogetherColors.darkBorder
          : TogetherColors.surface;
      final selectedIndex = segments.indexWhere(
        (segment) => segment.value == selected,
      );
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      final motionDuration = animateSelection && !reduceMotion
          ? const Duration(milliseconds: 200)
          : Duration.zero;

      Widget selectionSurface() => Container(
        key: const ValueKey('together-segmented-selection'),
        decoration: BoxDecoration(
          color: selectedColor,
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
                          ? selectedColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(TogetherRadius.pill),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: segmentHorizontalPadding,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      segment.label,
                      textAlign: TextAlign.center,
                      softWrap: vertical,
                      style: labelStyle?.copyWith(
                        color: !enabled
                            ? theme.extension<TogetherPalette>()!.secondaryText
                            : isSelected
                            ? theme.colorScheme.onSurface
                            : theme.extension<TogetherPalette>()!.secondaryText,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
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
          curve: Curves.easeInOut,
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
    this.maxWidth,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final Color? indicatorColor;
  final IconData? leadingIcon;
  final Key? visualKey;
  final double? maxWidth;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final foreground = selected
        ? (dark ? TogetherColors.darkCanvas : TogetherColors.surface)
        : theme.colorScheme.onSurface;
    final background = selected
        ? (dark ? TogetherColors.darkInk : TogetherColors.ink)
        : theme.colorScheme.surface;

    Widget pillContent() => AnimatedContainer(
      key: visualKey,
      duration: TogetherMotion.fast,
      constraints: const BoxConstraints(minHeight: 32),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: compact ? 6 : 14,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth == null
              ? double.infinity
              : (maxWidth! - (compact ? 12 : 28))
                    .clamp(0.0, double.infinity)
                    .toDouble(),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final labelWidget = Text(
              label,
              softWrap: true,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            );
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leadingIcon != null)
                  Icon(leadingIcon, size: 16, color: foreground)
                else if (indicatorColor != null) ...[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                if (constraints.hasBoundedWidth)
                  Flexible(child: labelWidget)
                else
                  labelWidget,
              ],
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
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(TogetherRadius.pill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: compact
                ? Align(
                    alignment: Alignment.center,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: pillContent(),
                  )
                : Center(child: pillContent()),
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
    this.padding = const EdgeInsets.all(TogetherSpacing.card),
    this.prominent = false,
    this.onTap,
    this.elevated = false,
    this.semanticLabel,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool prominent, elevated;
  final VoidCallback? onTap;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      prominent ? TogetherRadius.extraLarge : TogetherRadius.large,
    );
    return Semantics(
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: elevated ? TogetherShadows.subtle : null,
        ),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(padding: padding, child: child),
          ),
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
    this.loading = false,
    this.fullWidth = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final TogetherButtonVariant variant;
  final IconData? leading, trailing;
  final bool loading, fullWidth;
  @override
  Widget build(BuildContext context) {
    final enabled = loading ? null : onPressed;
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
                ? const Icon(Icons.more_horiz, size: 18)
                : const CircularProgressIndicator(strokeWidth: 2),
          )
        else if (leading != null)
          Icon(leading, size: 18),
        Text(label, textAlign: TextAlign.center),
        if (trailing != null) Icon(trailing, size: 18),
      ],
    );
    Widget button = switch (variant) {
      TogetherButtonVariant.primary => FilledButton(
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.secondary => FilledButton.tonal(
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context)
              .extension<TogetherPalette>()!
              .border,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
        ),
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.outlined => OutlinedButton(
        onPressed: enabled,
        child: child,
      ),
      TogetherButtonVariant.text => TextButton(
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
    required this.icon,
    required this.label,
    this.onPressed,
    this.selected = false,
    this.primary = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected, primary;
  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    onPressed: onPressed,
    tooltip: label,
    isSelected: selected,
    style: IconButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: primary ? Theme.of(context).colorScheme.primary : null,
      foregroundColor: primary ? Theme.of(context).colorScheme.onPrimary : null,
    ),
    icon: Icon(icon),
  );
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
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final background = dark
        ? Color.alphaBlend(
            TogetherColors.sage.withValues(alpha: 0.24),
            theme.colorScheme.surfaceContainerHighest,
          )
        : TogetherColors.sage;
    final foreground = dark ? theme.colorScheme.onSurface : TogetherColors.ink;

    final disabled = onPressed == null;
    return Semantics(
      label: label,
      button: true,
      enabled: !disabled,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth.clamp(0, 240).toDouble()
                : 240.0;
            final scaledFontSize = MediaQuery.textScalerOf(context)
                .scale(theme.textTheme.labelMedium?.fontSize ?? 12);
            final touchHeight = (scaledFontSize * 2 * 1.35 + 16)
                .clamp(48, double.infinity)
                .toDouble();
            return UnconstrainedBox(
              alignment: AlignmentDirectional.centerStart,
              constrainedAxis: Axis.vertical,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: SizedBox(
                  height: touchHeight,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onPressed,
                      borderRadius: BorderRadius.circular(TogetherRadius.pill),
                      child: Center(
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 32),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: disabled
                                ? theme.colorScheme.surfaceContainerHighest
                                : background,
                            borderRadius: BorderRadius.circular(
                              TogetherRadius.pill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: disabled
                                    ? theme.colorScheme.onSurfaceVariant
                                    : foreground,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  label,
                                  softWrap: true,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: disabled
                                        ? theme.colorScheme.onSurfaceVariant
                                        : foreground,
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
          },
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

class TogetherTextField extends StatelessWidget {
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
  });
  final TextEditingController? controller;
  final String? label, hint, helper, error;
  final Widget? leading, trailing;
  final bool enabled;
  final int? maxLines;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    maxLines: maxLines,
    keyboardType: keyboardType,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: error,
      prefixIcon: leading,
      suffixIcon: trailing,
    ),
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

/// A Together form date selector with a localized value and accessible label.
class TogetherDateField extends StatelessWidget {
  const TogetherDateField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onPressed,
    this.error,
    this.enabled = true,
    this.required = false,
    this.onClear,
    this.clearLabel = 'Clear date',
    this.semanticLabel,
  });

  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback? onPressed;
  final String? error;
  final bool enabled;
  final bool required;
  final VoidCallback? onClear;
  final String clearLabel;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final surface = theme.brightness == Brightness.dark
        ? TogetherColors.darkCanvas
        : TogetherColors.canvas;
    final effectiveLabel = semanticLabel ?? label;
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
        Semantics(
          label: effectiveLabel,
          value: value ?? placeholder,
          hint: error,
          button: true,
          enabled: enabled && onPressed != null,
          child: Material(
            color: surface,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: InputDecorator(
                isEmpty: value == null,
                decoration: InputDecoration(
                  enabled: enabled,
                  errorText: error,
                  filled: true,
                  fillColor: surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.controlOutline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.controlOutline),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        value ?? placeholder,
                        softWrap: true,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: value == null
                              ? palette.secondaryText
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (onClear != null && value != null)
                      IconButton(
                        tooltip: clearLabel,
                        onPressed: onClear,
                        icon: const Icon(Icons.close, size: 18),
                      )
                    else
                      Icon(Icons.chevron_right, color: palette.secondaryText),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens the platform calendar picker with Together's editorial styling.
///
/// Calendar behavior, year selection, date input, localization, bounds and
/// cancellation remain provided by Flutter's accessible Material picker.
Future<DateTime?> showTogetherDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  String purposeLabel = 'Select date',
  String cancelLabel = 'Cancel',
  String selectLabel = 'Select',
  SelectableDayPredicate? selectableDayPredicate,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
}) {
  return showDatePicker(
    // Read the active app theme from the root navigator when the picker route
    // builds. A descendant context would make showDatePicker capture a stale
    // inherited Theme if appearance changes while the picker is open.
    context: Navigator.of(context, rootNavigator: true).context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    currentDate: currentDate,
    initialEntryMode: initialEntryMode,
    selectableDayPredicate: selectableDayPredicate,
    helpText: purposeLabel,
    cancelText: cancelLabel,
    confirmText: selectLabel,
    useRootNavigator: true,
    builder: (context, child) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final palette = theme.extension<TogetherPalette>()!;
      final radius = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TogetherRadius.extraLarge),
      );
      final pickerTheme = DatePickerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: radius,
        elevation: 3,
        shadowColor: palette.border.withValues(alpha: 0.24),
        headerBackgroundColor: scheme.surface,
        headerForegroundColor: scheme.onSurface,
        headerHelpStyle: theme.textTheme.labelMedium?.copyWith(
          color: palette.secondaryText,
        ),
        headerHeadlineStyle: theme.textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
        ),
        dayShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.sage;
          return null;
        }),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.ink;
          if (states.contains(WidgetState.disabled)) {
            return palette.secondaryText;
          }
          return scheme.onSurface;
        }),
        dayOverlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected) ||
              states.contains(WidgetState.disabled)) {
            return Colors.transparent;
          }
          if (states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return TogetherColors.sage.withValues(alpha: 0.18);
          }
          return null;
        }),
        todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.sage;
          return Colors.transparent;
        }),
        todayBorder: BorderSide(color: TogetherColors.sage, width: 1.5),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.ink;
          if (states.contains(WidgetState.disabled)) {
            return palette.secondaryText;
          }
          return scheme.onSurface;
        }),
        yearShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.sage;
          return null;
        }),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return TogetherColors.ink;
          return scheme.onSurface;
        }),
        dividerColor: palette.border,
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const StadiumBorder(),
        ),
        confirmButtonStyle: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStatePropertyAll(scheme.onPrimary),
          minimumSize: const WidgetStatePropertyAll(Size(72, 48)),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.fromSTEB(20, 8, 32, 8),
          ),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          backgroundBuilder: (context, states, child) {
            final backgroundColor = states.contains(WidgetState.disabled)
                ? scheme.surfaceContainerHighest
                : scheme.primary;
            return Stack(
              fit: StackFit.passthrough,
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 8,
                  end: 12,
                  bottom: 8,
                  child: DecoratedBox(
                    key: const ValueKey('date-picker-select-pill'),
                    decoration: ShapeDecoration(
                      color: backgroundColor,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                child ?? const SizedBox.shrink(),
              ],
            );
          },
        ),
      );
      return Theme(
        data: theme.copyWith(datePickerTheme: pickerTheme),
        child: child!,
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
        if (icon != null) Icon(icon),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(description),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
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
