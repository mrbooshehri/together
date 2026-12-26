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
  String? selectedMenuAction;
  late final TogetherSwipeConfiguration swipeConfiguration;
  late final TogetherSlidableController slidableController;
  late final TextEditingController _clearDemoController;
  late final TextEditingController _limitedDemoController;
  DateTime? _dateExample;
  TogetherDateRange _rangeExample = const TogetherDateRange();
  TimeOfDay? _timeExample;
  TogetherTimeInterval _intervalExample = const TogetherTimeInterval();
  String? _singleSelection = 'coffee';
  Set<String> _multiSelection = {'walk', 'music'};

  @override
  void initState() {
    super.initState();
    swipeConfiguration = TogetherSwipeConfiguration();
    slidableController = TogetherSlidableController(
      configuration: swipeConfiguration,
    );
    _clearDemoController = TextEditingController();
    _limitedDemoController = TextEditingController(text: 'A thoughtful note');
  }

  @override
  void dispose() {
    slidableController.dispose();
    swipeConfiguration.dispose();
    _clearDemoController.dispose();
    _limitedDemoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final sections = [
      strings.showcaseColors,
      strings.showcaseTypography,
      strings.showcaseComponents,
      strings.showcaseSpacing,
      strings.showcasePreview,
      'Date & time',
      'Selection',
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
              4 => _preview(context),
              5 => _dateAndTime(context),
              _ => _selection(context),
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
        title: 'Foundation colors',
        subtitle: 'Neutral surfaces and signature pastel colors',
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
              ('Primary text #202320', TogetherColors.ink),
              ('Secondary text #626860', TogetherColors.lightSecondaryText),
              ('Border #DEDFD9', TogetherColors.border),
              ('Inverse text #FFFFFF', TogetherColors.lightInverseText),
              ('Dark canvas #202421', TogetherColors.darkCanvas),
              ('Dark surface #303630', TogetherColors.darkSurface),
              ('Dark primary text #F4F4ED', TogetherColors.darkInk),
              ('Dark secondary text #B3BCB3', TogetherColors.darkMuted),
              ('Dark border #495149', TogetherColors.darkBorder),
              ('Dark inverse text #202320', TogetherColors.darkInverseText),
              ('Sage #C5DECB', TogetherColors.sage),
              ('Powder blue #BCD3E9', TogetherColors.blue),
              ('Cream #EBE6D2', TogetherColors.cream),
              ('Rose #E7C9C6', TogetherColors.rose),
              ('Lavender #DDD6E9', TogetherColors.lavender),
              ('Muted sage #D5E1DD', TogetherColors.mutedSage),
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
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Container(
            padding: const EdgeInsets.all(TogetherSpacing.x12),
            decoration: BoxDecoration(
              color: TogetherColors.ink,
              borderRadius: BorderRadius.circular(TogetherRadius.medium),
            ),
            child: const Text(
              'Light inverse text',
              style: TextStyle(color: TogetherColors.lightInverseText),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(TogetherSpacing.x12),
            decoration: BoxDecoration(
              color: TogetherColors.darkInk,
              borderRadius: BorderRadius.circular(TogetherRadius.medium),
            ),
            child: const Text(
              'Dark inverse text',
              style: TextStyle(color: TogetherColors.darkInverseText),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      const TogetherSectionHeader(
        title: 'Semantic color pairs',
        subtitle: 'State colors stay separate from decorative pastels',
      ),
      const SizedBox(height: 12),
      _semanticColorPair(
        label: 'Success',
        background: TogetherColors.successBackground,
        foreground: TogetherColors.success,
      ),
      const SizedBox(height: 8),
      _semanticColorPair(
        label: 'Warning',
        background: TogetherColors.warningBackground,
        foreground: TogetherColors.warning,
      ),
      const SizedBox(height: 8),
      _semanticColorPair(
        label: 'Error',
        background: TogetherColors.errorBackground,
        foreground: TogetherColors.error,
      ),
      const SizedBox(height: 8),
      _semanticColorPair(
        label: 'Information',
        background: TogetherColors.informationBackground,
        foreground: TogetherColors.information,
      ),
      const SizedBox(height: 8),
      Text(
        'Control outlines use the theme contrast token; decorative borders '
        'retain #DEDFD9 / #495149.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 24),
      for (final g in TogetherGradient.values) ...[
        TogetherGradientCard(
          gradient: g,
          child: Text(g.name, style: TogetherTypography.card),
        ),
        const SizedBox(height: 12),
      ],
    ],
  );

  Widget _semanticColorPair({
    required String label,
    required Color background,
    required Color foreground,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(TogetherSpacing.x12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(TogetherRadius.medium),
    ),
    child: Text(
      '$label · foreground ${_hexColor(foreground)} · background ${_hexColor(background)}',
      style: TogetherTypography.label.copyWith(color: foreground),
    ),
  );

  String _hexColor(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  Widget _typography(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(title: 'Typography'),
      const SizedBox(height: 16),
      for (final item in <(String, TextStyle)>[
        ('Brand', TogetherTypography.brand),
        ('Editorial display', TogetherTypography.display),
        ('Page title', TogetherTypography.page),
        ('Section heading', TogetherTypography.section),
        ('Card heading', TogetherTypography.card),
        ('Record title', TogetherTypography.record),
        ('Body', TogetherTypography.body),
        ('Supporting', TogetherTypography.supporting),
        ('Metadata', TogetherTypography.metadata),
        ('Normal action', TogetherTypography.label),
        ('Compact action', TogetherTypography.compactAction),
        ('Navigation', TogetherTypography.navigation),
        ('Caption', TogetherTypography.caption),
      ]) ...[
        Text(
          '${item.$1} · ${item.$2.fontSize?.round()} / '
          '${item.$2.fontWeight?.value}',
          style: item.$2,
        ),
        const SizedBox(height: 16),
      ],
      const Text('System text scaling remains enabled for all samples.'),
      const SizedBox(height: 8),
      MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.5)),
        child: const Text(
          'Representative text at 1.5×: A little thought can mean a lot.',
          style: TogetherTypography.body,
        ),
      ),
      const SizedBox(height: 8),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          'نمونهٔ نوشتار راست‌به‌چپ — سلام، دوست عزیز',
          textAlign: TextAlign.start,
          style: TogetherTypography.body,
        ),
      ),
    ],
  );
  Widget _components(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(
        title: 'Components',
        subtitle: 'Shared cards, buttons and iconography',
      ),
      const SizedBox(height: 16),
      const TogetherSectionHeader(title: 'Card variants'),
      const SizedBox(height: 12),
      const TogetherCard(
        variant: TogetherCardVariant.featured,
        child: Text(
          'Featured · signature sage',
          style: TogetherTypography.card,
        ),
      ),
      const SizedBox(height: 12),
      const TogetherCard(
        variant: TogetherCardVariant.standard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Standard · neutral surface', style: TogetherTypography.card),
            SizedBox(height: 12),
            TogetherCard(
              variant: TogetherCardVariant.inlineSupporting,
              child: Text('Inline supporting · restrained tone'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const TogetherCard(
        variant: TogetherCardVariant.compactRecord,
        child: Text('Compact record · concise content'),
      ),
      const SizedBox(height: 24),
      const TogetherSectionHeader(title: 'Buttons and icon actions'),
      const SizedBox(height: 12),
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
                  leadingSymbol: TogetherSymbol.heart,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Cancel',
                  variant: TogetherButtonVariant.secondary,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Contextual',
                  variant: TogetherButtonVariant.contextualPrimary,
                  contextualColor: TogetherColors.cream,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Emphasis',
                  variant: TogetherButtonVariant.emphasis,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Delete',
                  variant: TogetherButtonVariant.destructive,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Learn more',
                  variant: TogetherButtonVariant.tertiary,
                  onPressed: () => setState(() => taps++),
                ),
                TogetherButton(
                  label: 'Save',
                  leadingSymbol: TogetherSymbol.check,
                  onPressed: () => setState(() => taps++),
                ),
                const TogetherButton(label: 'Disabled'),
                const TogetherButton(label: 'Loading', loading: true),
                TogetherIconButton(
                  symbol: TogetherSymbol.plus,
                  label: 'Add example',
                  onPressed: () => setState(() => taps++),
                ),
                TogetherIconButton(
                  symbol: TogetherSymbol.trash,
                  label: 'Delete example',
                  destructive: true,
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
      const SizedBox(height: 24),
      const Text('Swipe actions · shared collection behavior'),
      const SizedBox(height: 8),
      TogetherSwipeDirectionSelector(configuration: swipeConfiguration),
      const SizedBox(height: 8),
      TogetherSlidableHint(controller: slidableController),
      const SizedBox(height: 8),
      TogetherSlidableCollection(
        controller: slidableController,
        child: Column(
          children: [
            for (final record in const [
              ('sample-message', 'A little note for later', 'Appreciation'),
              ('sample-idea', 'A quiet walk together', 'Simple idea'),
            ]) ...[
              TogetherSlidableCard(
                recordId: record.$1,
                controller: slidableController,
                radius: TogetherRadius.medium,
                actions: [
                  TogetherSlidableAction(
                    id: 'edit',
                    label: 'Edit',
                    symbol: TogetherSymbol.pencil,
                    backgroundColor: TogetherColors.informationBackground,
                    foregroundColor: TogetherColors.information,
                    onPressed: () => setState(() {
                      selectedMenuAction = 'Edit ${record.$2}';
                      taps++;
                    }),
                  ),
                  TogetherSlidableAction(
                    id: 'copy',
                    label: 'Copy',
                    symbol: TogetherSymbol.copy,
                    backgroundColor: TogetherColors.successBackground,
                    foregroundColor: TogetherColors.success,
                    onPressed: () => setState(() {
                      selectedMenuAction = 'Copy ${record.$2}';
                      taps++;
                    }),
                  ),
                  TogetherSlidableAction(
                    id: 'delete',
                    label: 'Delete',
                    symbol: TogetherSymbol.trash,
                    backgroundColor: TogetherColors.errorBackground,
                    foregroundColor: TogetherColors.error,
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete sample record?'),
                          content: Text(
                            'This only changes the showcase sample: ${record.$2}.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && mounted) {
                        setState(() {
                          selectedMenuAction = 'Delete ${record.$2}';
                          taps++;
                        });
                      }
                    },
                  ),
                ],
                child: TogetherCard(
                  variant: TogetherCardVariant.compactRecord,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.favorite_border,
                        size: TogetherIcons.standard,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(record.$2, style: TogetherTypography.card),
                            Text(record.$3, style: TogetherTypography.caption),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
      Text('Sample action selected: ${selectedMenuAction ?? 'none'} · $taps'),
      const SizedBox(height: 12),
      const Text('Anchored lightweight selector example'),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          TogetherOverflowMenu<String>(
            actions: const [
              TogetherMenuAction(
                value: 'all',
                label: 'All categories',
                symbol: TogetherSymbol.activity,
              ),
              TogetherMenuAction(
                value: 'saved',
                label: 'Saved',
                symbol: TogetherSymbol.check,
              ),
            ],
            onSelected: (value) => setState(() => selectedMenuAction = value),
          ),
          Text('Selected: ${selectedMenuAction ?? 'none'}'),
        ],
      ),
      const SizedBox(height: 16),
      const TogetherSectionHeader(
        title: 'Lucide symbols',
        subtitle: 'Semantic mapping and approved icon sizes',
      ),
      const SizedBox(height: 12),
      TogetherCard(
        variant: TogetherCardVariant.inlineSupporting,
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final item in <(TogetherSymbol, double, String)>[
              (TogetherSymbol.heart, TogetherIcons.inline, '16'),
              (TogetherSymbol.calendarHeart, TogetherIcons.button, '20'),
              (TogetherSymbol.gift, TogetherIcons.standard, '24'),
              (TogetherSymbol.message, TogetherIcons.feature, '32'),
              (TogetherSymbol.lightbulb, TogetherIcons.emptyState, '48'),
            ])
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TogetherSymbolIcon(item.$1, size: item.$2),
                  Text('${item.$3} dp'),
                ],
              ),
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
      TogetherTextField(
        controller: _clearDemoController,
        label: 'Clearable field',
        hint: 'Enter a value',
        semanticIcon: TogetherSymbol.search,
        clearable: true,
      ),
      const SizedBox(height: 12),
      TogetherTextField(
        controller: _limitedDemoController,
        label: 'Limited note',
        helper: 'Up to 40 characters.',
        maxLength: 40,
      ),
      const SizedBox(height: 12),
      const TogetherTextField(
        label: 'Multiline note',
        hint: 'Longer thoughts can grow and scroll',
        minLines: 1,
        maxLines: null,
        maxHeight: 160,
        prefixText: 'Note',
        suffixText: 'Optional',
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
      for (final size in [
        TogetherSpacing.x4,
        TogetherSpacing.x8,
        TogetherSpacing.x12,
        TogetherSpacing.x16,
        TogetherSpacing.x20,
        TogetherSpacing.x24,
        TogetherSpacing.x32,
        TogetherSpacing.x48,
      ])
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
          for (final radius in [
            TogetherRadius.small,
            TogetherRadius.medium,
            TogetherRadius.large,
            TogetherRadius.sheet,
            TogetherRadius.extraLarge,
          ])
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

  Widget _dateAndTime(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(
        title: 'Date and time controls',
        subtitle: 'Shared provisional pickers with synthetic values',
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherDateField(
        label: 'Optional date',
        value: null,
        selectedDate: _dateExample,
        placeholder: 'Choose a date',
        onPressed: null,
        onDateSelected: (date) => setState(() => _dateExample = date),
        onClear: () => setState(() => _dateExample = null),
        showShortcuts: true,
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherDateRangeField(
        label: 'Date range',
        value: _rangeExample,
        placeholder: 'Choose a start and end date',
        firstDate: DateTime(2020),
        lastDate: DateTime(2035, 12, 31),
        onChanged: (range) =>
            setState(() => _rangeExample = range ?? const TogetherDateRange()),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherTimeField(
        label: 'Time',
        value: _timeExample,
        placeholder: 'Choose a time',
        onChanged: (time) => setState(() => _timeExample = time),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherTimeIntervalField(
        label: 'Time interval',
        value: _intervalExample,
        allowOvernight: true,
        onChanged: (interval) => setState(
          () => _intervalExample = interval ?? const TogetherTimeInterval(),
        ),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      const TogetherDateField(
        label: 'Disabled date',
        value: null,
        placeholder: 'Not available',
        onPressed: null,
        enabled: false,
      ),
      const SizedBox(height: TogetherSpacing.x16),
      const TogetherTimeField(
        label: 'Validation example',
        value: null,
        placeholder: 'Choose a time',
        onChanged: null,
        error: 'Please choose a valid time.',
      ),
    ],
  );

  List<TogetherSelectionOption> get _selectionOptions => [
    TogetherSelectionOption(
      id: 'coffee',
      label: 'Coffee',
      icon: TogetherIconography.of(TogetherSymbol.heart),
      searchTerms: ['cafe', 'drink'],
    ),
    TogetherSelectionOption(
      id: 'walk',
      label: 'A walk',
      icon: TogetherIconography.of(TogetherSymbol.activity),
      description: 'A little time outdoors',
      searchTerms: ['outside', 'exercise'],
    ),
    TogetherSelectionOption(
      id: 'music',
      label: 'Music',
      icon: TogetherIconography.of(TogetherSymbol.message),
      searchTerms: ['concert', 'song'],
    ),
    TogetherSelectionOption(
      id: 'bookshop',
      label: 'Bookshop visit',
      icon: TogetherIconography.of(TogetherSymbol.lightbulb),
      description: 'Browse somewhere new',
      searchTerms: ['books', 'reading'],
    ),
    TogetherSelectionOption(
      id: 'unavailable',
      label: 'Unavailable option',
      description: 'Shown as unavailable in this demo',
      enabled: false,
    ),
  ];

  List<TogetherSelectionOption> get _largeSelectionOptions => [
    for (var index = 0; index < 36; index++)
      TogetherSelectionOption(
        id: 'sample-$index',
        label: 'Thoughtful idea ${index + 1}',
        description: index % 4 == 0 ? 'A small synthetic example' : null,
        searchTerms: ['idea-${index + 1}', 'sample'],
      ),
  ];

  Widget _selection(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TogetherSectionHeader(
        title: 'Selection controls',
        subtitle: 'Inline choices and provisional adaptive sheets',
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherAdaptiveSingleSelection(
        label: 'Short single selection',
        options: _selectionOptions.take(4).toList(),
        selectedId: _singleSelection,
        placeholder: 'Choose a moment',
        onChanged: (id) => setState(() => _singleSelection = id),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherInlineMultiSelection(
        options: _selectionOptions,
        selectedIds: _multiSelection,
        onChanged: (ids) => setState(() => _multiSelection = ids),
        maximumSelection: 3,
        error: _multiSelection.isEmpty ? 'Choose at least one example.' : null,
        semanticLabel: 'Inline multiple selection',
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherSingleSelectionField(
        label: 'Standard single-selection sheet',
        options: _selectionOptions,
        selectedId: _singleSelection,
        placeholder: 'Choose a moment',
        onChanged: (id) => setState(() => _singleSelection = id),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherSingleSelectionField(
        label: 'Searchable large selection',
        options: _largeSelectionOptions,
        selectedId: _singleSelection?.startsWith('sample-') == true
            ? _singleSelection
            : null,
        placeholder: 'Search or browse examples',
        searchEnabled: true,
        onChanged: (id) => setState(() => _singleSelection = id),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherMultiSelectionField(
        label: 'Multiple selection sheet',
        options: _selectionOptions,
        selectedIds: _multiSelection,
        placeholder: 'Choose examples',
        searchEnabled: true,
        maximumSelection: 3,
        onChanged: (ids) => setState(() => _multiSelection = ids),
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherSingleSelectionField(
        label: 'Disabled selection',
        options: _selectionOptions,
        selectedId: 'coffee',
        placeholder: 'Not available',
        enabled: false,
        onChanged: (_) {},
      ),
      const SizedBox(height: TogetherSpacing.x16),
      TogetherSingleSelectionField(
        label: 'Validation example',
        options: _selectionOptions,
        selectedId: null,
        placeholder: 'Choose a required option',
        required: true,
        error: 'Please choose an option.',
        onChanged: (_) {},
      ),
      const SizedBox(height: TogetherSpacing.x16),
      Wrap(
        spacing: TogetherSpacing.x8,
        runSpacing: TogetherSpacing.x8,
        children: [
          TogetherButton(
            label: 'Empty collection',
            variant: TogetherButtonVariant.secondary,
            onPressed: () => showTogetherSingleSelectionSheet(
              context: context,
              options: const [],
              selectedId: null,
              title: 'No examples',
            ),
          ),
          TogetherButton(
            label: 'Search / no results',
            variant: TogetherButtonVariant.secondary,
            onPressed: () => showTogetherSingleSelectionSheet(
              context: context,
              options: _largeSelectionOptions,
              selectedId: null,
              title: 'Find an example',
              searchEnabled: true,
            ),
          ),
        ],
      ),
    ],
  );
}
