import 'package:flutter/material.dart';

import '../design_system.dart';
import '../../l10n/app_localizations.dart';

/// Debug-only component gallery; all examples use synthetic content.
class DesignSystemShowcase extends StatefulWidget {
  const DesignSystemShowcase({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<DesignSystemShowcase> createState() => _DesignSystemShowcaseState();
}

class _DesignSystemShowcaseState extends State<DesignSystemShowcase> {
  int section = 0;
  bool selected = false;
  int taps = 0;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final sections = [
      strings.showcaseColors,
      strings.showcaseTypography,
      strings.showcaseComponents,
      strings.showcaseSpacing,
      strings.showcasePreview,
    ];
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 48),
          children: [
            Text(
              strings.showcaseLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.secondaryText,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  strings.showcaseTitle,
                  style: theme.textTheme.headlineLarge,
                ),
                TogetherIconButton(
                  icon: widget.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  label: widget.isDark
                      ? strings.showcaseLightTheme
                      : strings.showcaseDarkTheme,
                  onPressed: () => widget.onThemeChanged(!widget.isDark),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < sections.length; i++)
                  TogetherPill(
                    label: sections[i],
                    selected: section == i,
                    onSelected: (_) => setState(() => section = i),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            switch (section) {
              0 => _colors(context),
              1 => _typography(context),
              2 => _components(context),
              3 => _spacing(context),
              _ => _preview(context),
            },
          ],
        ),
      ),
    );
  }

  Widget _colors(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(
        title: 'Colors',
        subtitle: 'Core palette and signature gradients',
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: TogetherSpacing.x12,
          runSpacing: TogetherSpacing.x12,
          children: [
            for (final item in <(String, Color)>[
              ('Canvas #F3F3F0', TogetherColors.canvas),
              ('Surface #FFFFFF', TogetherColors.surface),
              ('Ink #202320', TogetherColors.ink),
              ('Muted #747972', TogetherColors.muted),
              ('Border #DEDFD9', TogetherColors.border),
              ('Blue #BCD3E9', TogetherColors.blue),
              ('Sage #C5DECB', TogetherColors.sage),
              ('Cream #EBE6D2', TogetherColors.cream),
              ('Dark canvas #202421', TogetherColors.darkCanvas),
              ('Dark surface #303630', TogetherColors.darkSurface),
              ('Dark text #F4F4ED', TogetherColors.darkInk),
              ('Dark muted #B3BCB3', TogetherColors.darkMuted),
              ('Dark border #495149', TogetherColors.darkBorder),
            ])
              SizedBox(
                width: (constraints.maxWidth - TogetherSpacing.x12) / 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: item.$2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    Text(item.$1),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      for (final g in TogetherGradient.values) ...[
        TogetherGradientCard(
          gradient: g,
          child: Text(g.name, style: TogetherTypography.card),
        ),
        const SizedBox(height: 12),
      ],
      const Wrap(
        spacing: 8,
        children: [
          TogetherPill(label: 'Success', style: TogetherPillStyle.success),
          TogetherPill(label: 'Warning', style: TogetherPillStyle.warning),
          TogetherPill(label: 'Error', style: TogetherPillStyle.error),
        ],
      ),
    ],
  );
  Widget _typography(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(title: 'Typography'),
      const SizedBox(height: 16),
      for (final item in <(String, TextStyle)>[
        ('Display · 44 / 700', TogetherTypography.display),
        ('Page title · 32 / 700', TogetherTypography.page),
        ('Section · 24 / 700', TogetherTypography.section),
        ('Card · 18 / 600', TogetherTypography.card),
        ('Body · 15 / 400', TogetherTypography.body),
        ('Caption · 12 / 400', TogetherTypography.caption),
      ]) ...[Text(item.$1, style: item.$2), const SizedBox(height: 16)],
    ],
  );
  Widget _components(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(
        title: 'Components',
        subtitle: 'Interactive examples',
      ),
      const SizedBox(height: 16),
      TogetherCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A standard card',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TogetherButton(
                  label: 'Primary',
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Secondary',
                  variant: TogetherButtonVariant.secondary,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Outlined',
                  variant: TogetherButtonVariant.outlined,
                  onPressed: () => setState(() => taps++),
                ),
                const TogetherButton(label: 'Disabled'),
                const TogetherButton(label: 'Loading', loading: true),
                TogetherIconButton(
                  icon: Icons.add_circle_outline,
                  label: 'Add example',
                  onPressed: () => setState(() => taps++),
                ),
                TogetherPill(
                  label: 'Select me',
                  selected: selected,
                  onSelected: (v) => setState(() => selected = v),
                ),
              ],
            ),
            Text('Interactions: $taps'),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const TogetherTextField(
        label: 'Example',
        hint: 'Enter a note',
        helper: 'Synthetic example',
      ),
      const SizedBox(height: 12),
      const TogetherTextField(
        label: 'Validation',
        error: 'Please enter a value',
      ),
      const SizedBox(height: 12),
      const TogetherEmptyState(
        title: 'Nothing here yet',
        description: 'Items you add will appear here.',
        icon: Icons.inbox_outlined,
      ),
      const SizedBox(height: 12),
      TogetherErrorState(
        title: 'Could not load',
        message: 'Please try again.',
        onRetry: () => setState(() => taps++),
      ),
      const SizedBox(height: 12),
      const TogetherLoadingState(label: 'Loading example'),
      const SizedBox(height: 12),
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: TogetherDateTile(
          dayOfWeek: 'MON',
          day: '12',
          month: 'JUN',
          fullDateLabel: 'Monday, June 12',
        ),
      ),
    ],
  );
  Widget _spacing(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(title: 'Spacing and shape'),
      const SizedBox(height: 16),
      for (final size in [4.0, 8.0, 12.0, 16.0, 20.0, 24.0, 32.0, 48.0])
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(width: 48, child: Text(size.toInt().toString())),
              Container(width: size, height: 12, color: TogetherColors.sage),
            ],
          ),
        ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final radius in [12.0, 18.0, 24.0, 32.0])
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: TogetherColors.blue,
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Text(
                radius.toInt().toString(),
                style: const TextStyle(color: TogetherColors.ink),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      const Text('Card padding 20 · Page margin 24 · Section spacing 32'),
      const SizedBox(height: 16),
      const TogetherCard(child: Text('No shadow')),
      const SizedBox(height: 12),
      const TogetherCard(elevated: true, child: Text('Subtle shadow')),
      const SizedBox(height: 12),
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(TogetherRadius.large),
          boxShadow: TogetherShadows.floating,
        ),
        padding: const EdgeInsets.all(TogetherSpacing.card),
        child: const Text('Floating shadow'),
      ),
    ],
  );
  Widget _preview(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherPageHeader(
        title: 'Today',
        description: 'Make the little things count.',
        trailing: TogetherDateTile(
          dayOfWeek: 'MON',
          day: '12',
          month: 'JUN',
          fullDateLabel: 'Monday, June 12',
        ),
      ),
      const SizedBox(height: 24),
      TogetherCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A little reminder',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Bring her favorite chocolate.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Text('A small surprise for the way home.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                TogetherButton(
                  label: 'Done',
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Later',
                  variant: TogetherButtonVariant.secondary,
                  onPressed: () => setState(() => taps++),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const TogetherGradientCard(
        gradient: TogetherGradient.moments,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Anniversary', style: TogetherTypography.card),
            Text('12 days'),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const TogetherGradientCard(
        gradient: TogetherGradient.care,
        child: Text('Check supplies', style: TogetherTypography.card),
      ),
      const SizedBox(height: 12),
      const TogetherGradientCard(
        gradient: TogetherGradient.connection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your little moments', style: TogetherTypography.card),
            Text('8 gestures'),
            Text('Recorded this week'),
          ],
        ),
      ),
    ],
  );
}
