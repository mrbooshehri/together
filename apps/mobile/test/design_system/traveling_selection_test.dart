import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/l10n/app_localizations.dart';

Widget _app({
  required Widget child,
  double width = 390,
  double textScale = 1,
  ThemeData? theme,
}) => MaterialApp(
  theme: theme ?? TogetherTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      size: Size(width, 900),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);

void main() {
  test('Together semantic icons map to the approved Lucide glyphs', () {
    expect(TogetherIconography.of(TogetherSymbol.house), LucideIcons.house);
    expect(
      TogetherIconography.of(TogetherSymbol.calendarDays),
      LucideIcons.calendarDays,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.notebookPen),
      LucideIcons.notebookPen,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.handHeart),
      LucideIcons.handHeart,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.chartNoAxesColumn),
      LucideIcons.chartNoAxesColumn,
    );
    expect(TogetherIconography.of(TogetherSymbol.flag), LucideIcons.flag);
    expect(
      TogetherIconography.of(TogetherSymbol.briefcaseMedical),
      LucideIcons.briefcaseMedical,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.refreshCw),
      LucideIcons.refreshCw,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.calendarRange),
      LucideIcons.calendarRange,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.partyPopper),
      LucideIcons.partyPopper,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.alarmClock),
      LucideIcons.alarmClock,
    );
    expect(TogetherIconography.of(TogetherSymbol.clock4), LucideIcons.clock4);
    expect(
      TogetherIconography.of(TogetherSymbol.calendarCog),
      LucideIcons.calendarCog,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.userRound),
      LucideIcons.userRound,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.bookHeart),
      LucideIcons.bookHeart,
    );
    expect(TogetherIconography.of(TogetherSymbol.mails), LucideIcons.mails);
    expect(
      TogetherIconography.of(TogetherSymbol.lightbulb),
      LucideIcons.lightbulb,
    );
    expect(TogetherIconography.of(TogetherSymbol.library), LucideIcons.library);
    expect(TogetherIconography.of(TogetherSymbol.history), LucideIcons.history);
    expect(
      TogetherIconography.of(TogetherSymbol.settings),
      LucideIcons.settings,
    );
    expect(TogetherIconography.of(TogetherSymbol.sunMoon), LucideIcons.sunMoon);
    expect(
      TogetherIconography.of(TogetherSymbol.shieldCheck),
      LucideIcons.shieldCheck,
    );
    expect(
      TogetherIconography.of(TogetherSymbol.database),
      LucideIcons.database,
    );
    expect(TogetherIconography.of(TogetherSymbol.info), LucideIcons.info);
  });

  testWidgets('dock press feedback is stadium-clipped and cancel-safe', (
    tester,
  ) async {
    var selected = AppDestination.today;
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherNavigationDock(
            selected: selected,
            onSelect: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final calendarTarget = find.byKey(
      const ValueKey('navigation-destination-calendar'),
    );
    final ink = tester
        .widgetList<InkWell>(
          find.descendant(of: calendarTarget, matching: find.byType(InkWell)),
        )
        .single;
    expect(ink.customBorder, isA<StadiumBorder>());
    expect(
      ink.overlayColor!.resolve({WidgetState.pressed}),
      TogetherColors.navigationDockPressedLight,
    );

    final gesture = await tester.startGesture(tester.getCenter(calendarTarget));
    await tester.pump(const Duration(milliseconds: 80));
    expect(selected, AppDestination.today);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(selected, AppDestination.today);

    await tester.tap(calendarTarget);
    await tester.pump(const Duration(milliseconds: 140));
    expect(selected, AppDestination.calendar);
    final indicator = tester.getRect(
      find.byKey(const ValueKey('navigation-dock-selection')),
    );
    expect(indicator.left, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dock selection travels over one stable whole-item surface', (
    tester,
  ) async {
    var selected = AppDestination.today;
    await tester.pumpWidget(
      _app(
        width: 600,
        child: StatefulBuilder(
          builder: (context, setState) => TogetherNavigationDock(
            selected: selected,
            onSelect: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final indicator = find.byKey(const ValueKey('navigation-dock-selection'));
    final initialRect = tester.getRect(indicator);
    final dockRect = tester.getRect(
      find.byKey(const ValueKey('navigation-dock-surface')),
    );
    final initialPosition = tester.widget<AnimatedPositionedDirectional>(
      indicator,
    );
    expect(initialPosition.duration, TogetherMotion.selection);
    expect(
      initialRect.center.dx,
      closeTo(tester.getCenter(find.text('Today')).dx, 0.5),
    );
    final selectedSurface = tester.widget<DecoratedBox>(
      find.descendant(of: indicator, matching: find.byType(DecoratedBox)),
    );
    expect(
      (selectedSurface.decoration as BoxDecoration).color,
      TogetherColors.navigationDockSelectionSurface,
    );
    expect(
      (selectedSurface.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(math.min(dockRect.width / 5, dockRect.height) / 2),
    );
    final todayIcon = tester.getRect(find.byIcon(LucideIcons.house));
    final todayLabel = tester.getRect(find.text('Today'));
    final surfaceRect = tester.getRect(
      find.descendant(of: indicator, matching: find.byType(DecoratedBox)),
    );
    expect(dockRect.height, inInclusiveRange(64, 68));
    expect(surfaceRect.left, dockRect.left);
    expect(surfaceRect.right, closeTo(dockRect.left + dockRect.width / 5, 0.5));
    expect(surfaceRect.top, dockRect.top);
    expect(surfaceRect.bottom, dockRect.bottom);
    expect(surfaceRect.top, lessThan(todayIcon.top));
    expect(surfaceRect.bottom, greaterThan(todayLabel.bottom));
    expect(
      tester
          .widget<DecoratedBox>(
            find.descendant(of: indicator, matching: find.byType(DecoratedBox)),
          )
          .decoration,
      isA<BoxDecoration>(),
    );
    final surface = tester.widget<Material>(
      find.byKey(const ValueKey('navigation-dock-surface')),
    );
    expect(surface.color, TogetherColors.navigationDockLight);
    final selectedLabel = find
        .ancestor(
          of: find.text('Today'),
          matching: find.byType(AnimatedDefaultTextStyle),
        )
        .first;
    expect(
      tester.widget<AnimatedDefaultTextStyle>(selectedLabel).style.color,
      TogetherColors.navigationDockSelectionForeground,
    );
    final destinationRects = {
      for (final destination in AppDestination.values)
        destination: tester.getRect(
          find.byKey(ValueKey('navigation-destination-${destination.name}')),
        ),
    };

    await tester.tap(find.text('Insights'));
    expect(selected, AppDestination.insights);
    await tester.pump();
    expect(
      tester.widget<AnimatedPositionedDirectional>(indicator).start,
      greaterThan(initialRect.left),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final outgoingIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('navigation-destination-today')),
        matching: find.byIcon(LucideIcons.house),
      ),
    );
    expect(
      outgoingIcon.color,
      isNot(TogetherColors.navigationDockSelectionForeground),
    );
    expect(outgoingIcon.color, isNot(TogetherColors.navigationDockInactive));
    final movingRect = tester.getRect(indicator);
    expect(movingRect.left, greaterThan(initialRect.left));
    expect(
      movingRect.left,
      lessThan(tester.getRect(find.text('Insights')).left),
    );
    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('navigation-destination-insights')),
        matching: find.byIcon(LucideIcons.chartNoAxesColumn),
      ),
    );
    expect(icon.size, 24);
    final semantics = tester.ensureSemantics();
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('navigation-destination-insights')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    semantics.dispose();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const ValueKey('navigation-destination-insights')),
              matching: find.byIcon(LucideIcons.chartNoAxesColumn),
            ),
          )
          .color,
      TogetherColors.navigationDockSelectionForeground,
    );
    final endSurface = tester.widget<DecoratedBox>(
      find.descendant(of: indicator, matching: find.byType(DecoratedBox)),
    );
    expect(
      (endSurface.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(math.min(dockRect.width / 5, dockRect.height) / 2),
    );
    expect(
      tester.getRect(indicator).center.dx,
      closeTo(tester.getCenter(find.text('Insights')).dx, 0.5),
    );
    for (final destination in AppDestination.values) {
      expect(
        tester.getRect(
          find.byKey(ValueKey('navigation-destination-${destination.name}')),
        ),
        destinationRects[destination],
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented selection retargets from its interrupted position', (
    tester,
  ) async {
    var selected = 'week';
    await tester.pumpWidget(
      _app(
        width: 600,
        child: StatefulBuilder(
          builder: (context, setState) => TogetherSegmentedControl<String>(
            selected: selected,
            semanticLabel: 'Period',
            segments: const [
              TogetherSegmentOption(
                value: 'week',
                label: 'Week',
                icon: LucideIcons.calendarDays,
              ),
              TogetherSegmentOption(
                value: 'month',
                label: 'Month',
                icon: LucideIcons.calendarRange,
              ),
              TogetherSegmentOption(value: 'quarter', label: 'Quarter'),
              TogetherSegmentOption(value: 'year', label: 'Year'),
            ],
            onSelected: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final indicator = find.byKey(
      const ValueKey('together-segmented-selection'),
    );
    final position = find.byKey(
      const ValueKey('together-segmented-selection-position'),
    );
    expect(
      tester.widget<AnimatedPositionedDirectional>(position).duration,
      TogetherMotion.selection,
    );
    final initial = tester.getRect(indicator);
    final yearTap = await tester.startGesture(
      tester.getCenter(find.text('Year')),
    );
    await yearTap.up();
    expect(selected, 'year');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<AnimatedPositionedDirectional>(position).start,
      greaterThan(0),
    );
    final interrupted = tester.getRect(indicator);
    expect(interrupted.left, greaterThan(initial.left));
    final monthTap = await tester.startGesture(
      tester.getCenter(find.text('Month')),
    );
    await monthTap.up();
    expect(selected, 'month');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final retargeted = tester.getRect(indicator);
    final transitioningIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('together-segmented-horizontal')),
        matching: find.byIcon(LucideIcons.calendarRange),
      ),
    );
    expect(
      transitioningIcon.color,
      isNot(TogetherColors.segmentSelectedForegroundLight),
    );
    expect(
      transitioningIcon.color,
      isNot(TogetherColors.segmentUnselectedForegroundLight),
    );
    expect(retargeted.left, lessThan(interrupted.left));
    final track = tester.getRect(
      find.byKey(const ValueKey('together-segmented-horizontal')),
    );
    expect(retargeted.left, greaterThan(track.left + track.width / 4));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(indicator).center.dx,
      closeTo(track.left + track.width * 1.5 / 4, 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('platform reduced motion disables shared selection travel', (
    tester,
  ) async {
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    var selected = 'week';
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherSegmentedControl<String>(
            selected: selected,
            segments: const [
              TogetherSegmentOption(value: 'week', label: 'Week'),
              TogetherSegmentOption(value: 'month', label: 'Month'),
            ],
            onSelected: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Month'));
    await tester.pump();
    expect(
      tester
          .widget<AnimatedPositionedDirectional>(
            find.byKey(const ValueKey('together-segmented-selection-position')),
          )
          .duration,
      Duration.zero,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dock stays one row at supported widths and 2x text', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      await tester.pumpWidget(
        _app(
          width: width.toDouble(),
          textScale: 2,
          child: TogetherNavigationDock(
            selected: AppDestination.today,
            onSelect: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final items = find.descendant(
        of: find.byType(TogetherNavigationDock),
        matching: find.byType(InkWell),
      );
      expect(items, findsNWidgets(AppDestination.values.length));
      final widths = items.evaluate().map((element) {
        return tester.getSize(find.byWidget(element.widget)).width;
      });
      expect(widths.toSet().length, 1);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'dock selection covers an equal stadium segment at every destination',
    (tester) async {
      for (final width in [320.0, 360, 393, 430, 600]) {
        final labelBaselines = <double>[];
        for (final destination in AppDestination.values) {
          await tester.pumpWidget(
            _app(
              width: width.toDouble(),
              textScale: 1,
              child: TogetherNavigationDock(
                selected: destination,
                onSelect: (_) {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          final dock = tester.getRect(
            find.byKey(const ValueKey('navigation-dock-surface')),
          );
          expect(dock.height, inInclusiveRange(66, 72), reason: '$width dp');
          final selected = tester.getRect(
            find.descendant(
              of: find.byKey(const ValueKey('navigation-dock-selection')),
              matching: find.byType(DecoratedBox),
            ),
          );
          final segmentWidth = dock.width / 5;
          expect(selected.height, dock.height, reason: '$width dp');
          expect(
            selected.left,
            closeTo(dock.left + segmentWidth * destination.index, 0.5),
            reason: '$width dp / ${destination.name}',
          );
          expect(selected.width, closeTo(segmentWidth, 0.5));
          final shape = tester.widget<DecoratedBox>(
            find.descendant(
              of: find.byKey(const ValueKey('navigation-dock-selection')),
              matching: find.byType(DecoratedBox),
            ),
          );
          expect(
            (shape.decoration as BoxDecoration).borderRadius,
            BorderRadius.circular(math.min(segmentWidth, dock.height) / 2),
          );
          final slot = find.byKey(
            ValueKey('navigation-destination-${destination.name}'),
          );
          final iconSlot = tester.getRect(
            find.byKey(ValueKey('navigation-icon-slot-${destination.name}')),
          );
          final labelSlot = tester.getRect(
            find.byKey(ValueKey('navigation-label-slot-${destination.name}')),
          );
          final icon = tester.getRect(
            find.descendant(of: slot, matching: find.byType(Icon)),
          );
          final label = tester.getRect(
            find.text(
              destination.label(AppLocalizations.of(tester.element(slot))!),
            ),
          );
          expect(icon.center.dx, closeTo(label.center.dx, 0.5));
          labelBaselines.add(label.bottom);
          expect(iconSlot.width, 24);
          expect(iconSlot.height, 24);
          expect(labelSlot.width, closeTo(segmentWidth - 8, 0.5));
          expect(
            (math.min(icon.top, label.top) +
                    math.max(icon.bottom, label.bottom)) /
                2,
            closeTo(dock.center.dy, 2),
            reason: '$width dp / ${destination.name}',
          );
          expect(tester.takeException(), isNull, reason: '$width dp');
        }
        for (final baseline in labelBaselines.skip(1)) {
          expect(
            baseline,
            closeTo(labelBaselines.first, 0.5),
            reason: '$width dp label baseline consistency',
          );
        }
      }
    },
  );
}
