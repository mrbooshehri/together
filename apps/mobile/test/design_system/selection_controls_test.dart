import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:together/design_system/design_system.dart';

Widget _app({
  required Widget child,
  double width = 390,
  double textScale = 1,
  ThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: theme ?? TogetherTheme.light(),
  darkTheme: theme?.brightness == Brightness.dark ? theme : null,
  themeMode: theme?.brightness == Brightness.dark
      ? ThemeMode.dark
      : ThemeMode.light,
  home: Theme(
    data: theme ?? TogetherTheme.light(),
    child: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
);

void main() {
  testWidgets('segmented workspace tokens match light and dark contract', (
    tester,
  ) async {
    for (final (
          theme,
          expectedTrack,
          selectedSurface,
          selectedText,
          unselectedText,
        )
        in [
          (
            TogetherTheme.light(),
            TogetherColors.segmentTrackLight,
            TogetherColors.segmentSelectedLight,
            TogetherColors.segmentSelectedForegroundLight,
            TogetherColors.segmentUnselectedForegroundLight,
          ),
          (
            TogetherTheme.dark(),
            TogetherColors.segmentTrackDark,
            TogetherColors.segmentSelectedDark,
            TogetherColors.segmentSelectedForegroundDark,
            TogetherColors.segmentUnselectedForegroundDark,
          ),
        ]) {
      await tester.pumpWidget(
        _app(
          theme: theme,
          child: const TogetherSegmentedControl<String>(
            selected: 'plans',
            animateSelection: false,
            segments: [
              TogetherSegmentOption(
                value: 'plans',
                label: 'Plans',
                key: ValueKey('workspace-plans'),
                selectedKey: ValueKey('workspace-plans-selected'),
              ),
              TogetherSegmentOption(value: 'goals', label: 'Goals'),
            ],
            onSelected: _ignoreSelection,
          ),
        ),
      );
      final trackWidget = tester.widget<Container>(
        find.byKey(const ValueKey('together-segmented-track')),
      );
      expect((trackWidget.decoration! as BoxDecoration).color, expectedTrack);
      final selected = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('workspace-plans-selected')),
      );
      expect((selected.decoration! as BoxDecoration).color, selectedSurface);
      expect(
        tester
            .widget<AnimatedDefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Plans'),
                    matching: find.byType(AnimatedDefaultTextStyle),
                  )
                  .first,
            )
            .style
            .color,
        selectedText,
      );
      expect(
        tester
            .widget<AnimatedDefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Goals'),
                    matching: find.byType(AnimatedDefaultTextStyle),
                  )
                  .first,
            )
            .style
            .color,
        unselectedText,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('segmented control reports selection and invokes callback', (
    tester,
  ) async {
    String selected = 'month';
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherSegmentedControl<String>(
            semanticLabel: 'Reporting period',
            selected: selected,
            segments: const [
              TogetherSegmentOption(value: 'week', label: 'Week'),
              TogetherSegmentOption(
                value: 'month',
                label: 'Month',
                key: ValueKey('segment-month'),
              ),
              TogetherSegmentOption(value: 'year', label: 'Year'),
            ],
            onSelected: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );

    final semantics = tester.ensureSemantics();
    final selectedSegment = find.byKey(const ValueKey('segment-month'));
    expect(
      tester.getSemantics(selectedSegment).flagsCollection.isSelected ==
          Tristate.isTrue,
      isTrue,
    );
    expect(tester.getSize(selectedSegment).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Year')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('animated selection moves in horizontal and vertical layouts', (
    tester,
  ) async {
    for (final (width, scale) in [(600.0, 1.0), (272.0, 2.0)]) {
      var selected = 'week';
      await tester.pumpWidget(
        _app(
          width: width,
          textScale: scale,
          child: StatefulBuilder(
            builder: (context, setState) => TogetherSegmentedControl<String>(
              selected: selected,
              animateSelection: true,
              segments: const [
                TogetherSegmentOption(value: 'week', label: 'Week'),
                TogetherSegmentOption(value: 'month', label: 'Month'),
                TogetherSegmentOption(value: 'year', label: 'Year'),
              ],
              onSelected: (value) => setState(() => selected = value),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final selection = find.byKey(
        const ValueKey('together-segmented-selection'),
      );
      final initial = tester.getRect(selection);
      expect(
        tester
            .widget<AnimatedPositionedDirectional>(
              find.byKey(
                const ValueKey('together-segmented-selection-position'),
              ),
            )
            .duration,
        TogetherMotion.selection,
      );
      await tester.tap(find.text('Year'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final moving = tester.getRect(selection);
      expect(moving, isNot(initial));
      await tester.tap(find.text('Month'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(selection).center,
        tester.getCenter(find.text('Week')),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Care can disable selection motion when reduced motion is on', (
    tester,
  ) async {
    var selected = 'overview';
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: TogetherSegmentedControl<String>(
              selected: selected,
              animateSelection: true,
              segments: const [
                TogetherSegmentOption(value: 'overview', label: 'Overview'),
                TogetherSegmentOption(value: 'kit', label: 'Care kit'),
                TogetherSegmentOption(
                  value: 'preferences',
                  label: 'Preferences',
                ),
              ],
              onSelected: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Preferences'));
    await tester.pump();
    final selectedSurface = find.byKey(
      const ValueKey('together-segmented-selection'),
    );
    expect(
      tester
          .widget<AnimatedPositionedDirectional>(
            find.byKey(const ValueKey('together-segmented-selection-position')),
          )
          .duration,
      Duration.zero,
    );
    expect(
      tester.getRect(selectedSurface).center,
      tester.getCenter(find.text('Preferences')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented control adapts to scaled labels and available width', (
    tester,
  ) async {
    const segments = [
      TogetherSegmentOption(value: 'overview', label: 'Overview'),
      TogetherSegmentOption(value: 'kit', label: 'Care kit'),
      TogetherSegmentOption(value: 'preferences', label: 'Preferences'),
    ];
    for (final (width, scale, layout) in [
      (272.0, 1.0, 'vertical'),
      (272.0, 2.0, 'vertical'),
      (342.0, 1.0, 'vertical'),
      (320.0, 1.5, 'vertical'),
    ]) {
      await tester.pumpWidget(
        _app(
          width: width,
          textScale: scale,
          child: const TogetherSegmentedControl<String>(
            selected: 'overview',
            segments: segments,
            onSelected: _ignoreSelection,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey('together-segmented-$layout')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      _app(
        width: 272,
        child: const TogetherSegmentedControl<String>(
          selected: 'month',
          segments: [
            TogetherSegmentOption(value: 'week', label: 'Week'),
            TogetherSegmentOption(value: 'month', label: 'Month'),
            TogetherSegmentOption(value: 'year', label: 'Year'),
          ],
          onSelected: _ignoreSelection,
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('together-segmented-horizontal')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('horizontal segments share equal width and fill their row', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        width: 600,
        child: const TogetherSegmentedControl<String>(
          selected: 'overview',
          segments: [
            TogetherSegmentOption(
              value: 'overview',
              label: 'Overview',
              key: ValueKey('wide-overview'),
            ),
            TogetherSegmentOption(
              value: 'kit',
              label: 'Care kit',
              key: ValueKey('wide-kit'),
            ),
            TogetherSegmentOption(
              value: 'preferences',
              label: 'Preferences',
              key: ValueKey('wide-preferences'),
            ),
          ],
          onSelected: _ignoreSelection,
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('together-segmented-horizontal')),
      findsOneWidget,
    );
    final widths = [
      tester.getSize(find.byKey(const ValueKey('wide-overview'))).width,
      tester.getSize(find.byKey(const ValueKey('wide-kit'))).width,
      tester.getSize(find.byKey(const ValueKey('wide-preferences'))).width,
    ];
    expect(widths[0], closeTo(widths[1], 0.01));
    expect(widths[1], closeTo(widths[2], 0.01));
    expect(widths.reduce((sum, width) => sum + width), closeTo(596, 0.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented control uses a compact tinted track in both themes', (
    tester,
  ) async {
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      await tester.pumpWidget(
        _app(
          theme: theme,
          child: const TogetherSegmentedControl<String>(
            selected: 'month',
            animateSelection: false,
            segments: [
              TogetherSegmentOption(value: 'week', label: 'Week'),
              TogetherSegmentOption(
                value: 'month',
                label: 'Month',
                selectedKey: ValueKey('month-surface'),
              ),
              TogetherSegmentOption(value: 'year', label: 'Year'),
            ],
            onSelected: _ignoreSelection,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final horizontal = find.byKey(
        const ValueKey('together-segmented-horizontal'),
      );
      expect(tester.getSize(horizontal).height, 48);
      final trackFinder = find.byKey(
        const ValueKey('together-segmented-track'),
      );
      expect(tester.getSize(trackFinder).height, inInclusiveRange(48, 52));
      final selectedDecoration =
          tester
                  .widget<AnimatedContainer>(
                    find.byKey(const ValueKey('month-surface')),
                  )
                  .decoration!
              as BoxDecoration;
      expect(
        selectedDecoration.color,
        theme.brightness == Brightness.light
            ? TogetherColors.segmentSelectedLight
            : TogetherColors.segmentSelectedDark,
      );
      final track = tester.widget<Container>(trackFinder);
      expect(
        (track.decoration! as BoxDecoration).color,
        theme.brightness == Brightness.dark
            ? TogetherColors.segmentTrackDark
            : TogetherColors.segmentTrackLight,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('selection persists when adaptive layout changes', (
    tester,
  ) async {
    var selected = 'week';
    var width = 272.0;
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: width,
                child: TogetherSegmentedControl<String>(
                  selected: selected,
                  segments: const [
                    TogetherSegmentOption(value: 'week', label: 'Week'),
                    TogetherSegmentOption(value: 'month', label: 'Month'),
                    TogetherSegmentOption(value: 'year', label: 'Year'),
                  ],
                  onSelected: (value) => setState(() => selected = value),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => width = 100),
                child: const Text('Resize'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resize'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Year')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      find.byKey(const ValueKey('together-segmented-vertical')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented control adapts across supported widths and scales', (
    tester,
  ) async {
    const segments = [
      TogetherSegmentOption(value: 'overview', label: 'Overview'),
      TogetherSegmentOption(value: 'kit', label: 'Care kit'),
      TogetherSegmentOption(value: 'preferences', label: 'Preferences'),
    ];
    for (final screenWidth in [320.0, 375.0, 390.0, 430.0]) {
      for (final scale in [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          _app(
            width: screenWidth - 48,
            textScale: scale,
            direction: scale == 2 ? TextDirection.rtl : TextDirection.ltr,
            child: const TogetherSegmentedControl<String>(
              selected: 'overview',
              segments: segments,
              onSelected: _ignoreSelection,
            ),
          ),
        );
        final horizontal = find.byKey(
          const ValueKey('together-segmented-horizontal'),
        );
        final vertical = find.byKey(
          const ValueKey('together-segmented-vertical'),
        );
        expect(horizontal.evaluate().length + vertical.evaluate().length, 1);
        expect(find.text('Preferences'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('segmented control supports RTL and preserves selected value', (
    tester,
  ) async {
    var selected = 'likes';
    await tester.pumpWidget(
      _app(
        direction: TextDirection.rtl,
        textScale: 2,
        child: StatefulBuilder(
          builder: (context, setState) => TogetherSegmentedControl<String>(
            selected: selected,
            segments: const [
              TogetherSegmentOption(value: 'likes', label: 'Likes'),
              TogetherSegmentOption(value: 'dislikes', label: 'Dislikes'),
              TogetherSegmentOption(value: 'boundary', label: 'Boundary'),
            ],
            onSelected: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Likes')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    await tester.tap(find.text('Boundary'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Boundary')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter pill has accessible target and theme-aware surfaces', (
    tester,
  ) async {
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      var selected = false;
      await tester.pumpWidget(
        _app(
          theme: theme,
          child: StatefulBuilder(
            builder: (context, setState) => TogetherFilterPill(
              key: const ValueKey('test-filter-pill'),
              label: 'Care',
              selected: selected,
              indicatorColor: TogetherColors.sage,
              onPressed: () => setState(() => selected = !selected),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('test-filter-pill'))).height,
        greaterThanOrEqualTo(48),
      );
      final semantics = tester.ensureSemantics();
      expect(
        tester
                .getSemantics(find.byKey(const ValueKey('test-filter-pill')))
                .flagsCollection
                .isSelected ==
            Tristate.isTrue,
        selected,
      );
      semantics.dispose();
      await tester.tap(find.text('Care'));
      await tester.pumpAndSettle();
      expect(
        tester
                .getSemantics(find.byKey(const ValueKey('test-filter-pill')))
                .flagsCollection
                .isSelected ==
            Tristate.isTrue,
        isTrue,
      );
      expect(find.byIcon(Icons.check), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('filter pills remain reachable in horizontal scrolling', (
    tester,
  ) async {
    var selected = 'All';
    await tester.pumpWidget(
      _app(
        width: 272,
        textScale: 1.5,
        child: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            key: const ValueKey('filter-scroll'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final label in [
                  'All',
                  'Comfort',
                  'Practical help',
                  'Preparation',
                  'Quality time',
                  'Personal gestures',
                ]) ...[
                  if (label != 'All') const SizedBox(width: 8),
                  TogetherFilterPill(
                    key: ValueKey('filter-$label'),
                    label: label,
                    selected: selected == label,
                    maxWidth: 272,
                    onPressed: () => setState(() => selected = label),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    final last = find.byKey(const ValueKey('filter-Personal gestures'));
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('filter-scroll')),
        matching: find.byType(Scrollable),
      ),
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(last).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}

void _ignoreSelection<T>(T value) {}
