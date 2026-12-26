import 'dart:ui' show Tristate;
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/l10n/app_localizations.dart';

Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: TogetherTheme.light(),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
void main() {
  testWidgets('button invokes callback; disabled and loading do not', (
    tester,
  ) async {
    var count = 0;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            TogetherButton(label: 'Active', onPressed: () => count++),
            const TogetherButton(label: 'Disabled'),
            TogetherButton(
              label: 'Busy',
              loading: true,
              onPressed: () => count++,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Active'));
    await tester.pump();
    expect(count, 1);
    await tester.tap(find.text('Disabled'));
    await tester.tap(find.text('Busy'));
    expect(count, 1);
  });

  testWidgets('selected category filters use semantic sage in both themes', (
    tester,
  ) async {
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Center(
              child: TogetherFilterPill(
                label: 'Synthetic category',
                selected: true,
                visualKey: ValueKey('selected-filter'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final surface = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('selected-filter')),
      );
      expect(
        (surface.decoration as BoxDecoration).color,
        TogetherColors.filterSelectedBackground,
      );
      expect(
        tester.widget<Text>(find.text('Synthetic category')).style?.color,
        TogetherColors.filterSelectedForeground,
      );
    }
  });

  testWidgets('responsive action header uses inline and full-width layouts', (
    tester,
  ) async {
    var actions = 0;
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 552,
          child: TogetherResponsiveActionHeader(
            title: 'Calendar',
            actionLabel: 'Schedule',
            actionSymbol: TogetherSymbol.calendarRange,
            actionKey: const ValueKey('responsive-action'),
            onAction: () => actions++,
          ),
        ),
      ),
    );
    expect(
      (tester.getCenter(find.text('Calendar')).dy -
              tester
                  .getCenter(find.byKey(const ValueKey('responsive-action')))
                  .dy)
          .abs(),
      lessThan(24),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('responsive-action'))).width,
      lessThan(552),
    );
    await tester.tap(find.text('Schedule'));
    expect(actions, 1);

    tester.view.physicalSize = const Size(320, 800);
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 272,
          child: TogetherResponsiveActionHeader(
            title: 'A naturally long page heading',
            actionLabel: 'Create a synthetic record',
            actionSymbol: TogetherSymbol.plus,
            actionKey: const ValueKey('responsive-action-stacked'),
            onAction: () => actions++,
          ),
        ),
      ),
    );
    final stackedAction = tester.widget<TogetherButton>(
      find.byKey(const ValueKey('responsive-action-stacked')),
    );
    expect(stackedAction.fullWidth, isTrue);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('responsive-action-stacked')))
          .height,
      greaterThanOrEqualTo(48),
    );
    expect(find.text('A naturally long page heading'), findsOneWidget);
    expect(find.text('Create a synthetic record'), findsOneWidget);
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('responsive-action-stacked')))
          .dy,
      greaterThan(
        tester.getTopLeft(find.text('A naturally long page heading')).dy,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty-state primary action follows measured card geometry', (
    tester,
  ) async {
    final actionKey = const ValueKey('responsive-empty-action');
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pump(double width, double scale) async {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 900),
                textScaler: TextScaler.linear(scale),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TogetherEmptyState(
                  title: 'No activities yet',
                  description: 'Choose an activity to begin.',
                  action: TogetherResponsiveEmptyAction(
                    key: actionKey,
                    label: 'Add activity',
                    leadingSymbol: TogetherSymbol.plus,
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(393, 1);
    final card = find
        .ancestor(
          of: find.byKey(actionKey),
          matching: find.byType(TogetherCard),
        )
        .first;
    final button = find.byKey(actionKey);
    var cardRect = tester.getRect(card);
    var buttonRect = tester.getRect(button);
    expect(cardRect.left, 24);
    expect(cardRect.right, 369);
    expect(buttonRect.left, cardRect.left + TogetherSpacing.card);
    expect(buttonRect.height, greaterThanOrEqualTo(48));
    expect(
      buttonRect.width,
      lessThan(cardRect.width - 2 * TogetherSpacing.card),
    );

    await pump(320, 2);
    cardRect = tester.getRect(card);
    buttonRect = tester.getRect(button);
    expect(cardRect.left, 24);
    expect(cardRect.right, 296);
    expect(buttonRect.left, cardRect.left + TogetherSpacing.card);
    expect(
      buttonRect.width,
      closeTo(cardRect.width - 2 * TogetherSpacing.card, 0.5),
    );
    expect(buttonRect.height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty-state icon shares the title row', (tester) async {
    await tester.pumpWidget(
      app(
        const TogetherEmptyState(
          icon: Icons.lightbulb_outline,
          title: 'Nothing saved yet',
          description: 'Saved ideas will appear here.',
        ),
      ),
    );
    final title = find.text('Nothing saved yet');
    final icon = find.byIcon(Icons.lightbulb_outline);
    final titleRow = find.ancestor(of: title, matching: find.byType(Row)).first;
    expect(find.descendant(of: titleRow, matching: icon), findsOneWidget);
    expect(tester.getCenter(icon).dy, closeTo(tester.getCenter(title).dy, 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact Add button keeps a consistent labeled plus target', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      app(
        TogetherAddButton(
          label: 'Add activity',
          onPressed: () => pressed = true,
        ),
      ),
    );

    expect(find.text('Add activity'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    final target = find.descendant(
      of: find.byType(TogetherAddButton),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    await tester.tap(target);
    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('floating dock and actions at $width dp, scale $scale', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var selected = AppDestination.today;
        await tester.pumpWidget(
          MaterialApp(
            theme: TogetherTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Builder(
                  builder: (context) => Stack(
                    children: [
                      ListView(
                        key: const ValueKey('i5-dock-scroll'),
                        children: [
                          for (var index = 0; index < 12; index++)
                            SizedBox(
                              height: 72,
                              child: Center(
                                child: Text('Synthetic row $index'),
                              ),
                            ),
                          const SizedBox(
                            key: ValueKey('i5-dock-last-content'),
                            height: 72,
                            child: Center(
                              child: Text('Final synthetic content'),
                            ),
                          ),
                          SizedBox(
                            height: TogetherNavigationDock.scrollClearance(
                              context,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SafeArea(
                          top: false,
                          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                          child: TogetherNavigationDock(
                            selected: selected,
                            onSelect: (destination) => selected = destination,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 24,
                        right: 24,
                        child: TogetherResponsiveActionHeader(
                          title: 'Calendar',
                          actionLabel: 'Schedule',
                          actionSymbol: TogetherSymbol.calendarRange,
                          actionKey: const ValueKey('dock-test-action'),
                          onAction: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          TogetherNavigationDock.scrollClearance(
            tester.element(find.byKey(const ValueKey('i5-dock-scroll'))),
          ),
          greaterThanOrEqualTo(scale > 1 ? 208 : 96),
        );
        final targets = find.descendant(
          of: find.byType(TogetherNavigationDock),
          matching: find.byType(InkWell),
        );
        expect(targets, findsNWidgets(AppDestination.values.length));
        final widths = targets.evaluate().map((element) {
          return tester.getSize(find.byWidget(element.widget)).width;
        }).toList();
        for (final targetWidth in widths.skip(1)) {
          expect((targetWidth - widths.first).abs(), lessThan(1.0));
        }
        final actionFinder = find.byKey(const ValueKey('dock-test-action'));
        final actionWidget = tester.widget(actionFinder);
        final actionRect = tester.getRect(actionFinder);
        final headingRect = tester.getRect(find.text('Calendar').last);
        if (actionWidget is TogetherButton) {
          expect(actionRect.top, greaterThan(headingRect.top));
          expect(actionRect.width, closeTo(width - 48, 1));
          expect(actionRect.height, greaterThanOrEqualTo(48));
        } else {
          expect(actionWidget, isA<TogetherContextualAction>());
          expect((actionRect.top - headingRect.top).abs(), lessThan(24));
        }
        expect(tester.takeException(), isNull);

        final scroll = tester.state<ScrollableState>(
          find.descendant(
            of: find.byKey(const ValueKey('i5-dock-scroll')),
            matching: find.byType(Scrollable),
          ),
        );
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(
          tester
              .getRect(find.byKey(const ValueKey('i5-dock-last-content')))
              .bottom,
          lessThanOrEqualTo(
            tester
                .getRect(find.byKey(const ValueKey('navigation-dock-surface')))
                .top,
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('compact Add button renders in dark mode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: const Scaffold(
          body: TogetherAddButton(label: 'Add item', onPressed: _noop),
        ),
      ),
    );
    expect(find.text('Add item'), findsOneWidget);
    final target = find.descendant(
      of: find.byType(TogetherAddButton),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
  testWidgets('cards, icons, inputs and recoverable states render', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            const TogetherCard(child: Text('Standard')),
            const TogetherGradientCard(
              gradient: TogetherGradient.care,
              child: Text('Gradient'),
            ),
            TogetherIconButton(icon: Icons.add, label: 'Add', onPressed: () {}),
            const TogetherTextField(label: 'Name', error: 'Required'),
            const TogetherEmptyState(
              title: 'Empty',
              description: 'Nothing yet',
            ),
            TogetherErrorState(
              title: 'Error',
              message: 'Try again',
              onRetry: () => retries++,
            ),
            const TogetherDateTile(
              dayOfWeek: 'Mon',
              day: '12',
              month: 'Jun',
              fullDateLabel: 'Monday June 12',
            ),
          ],
        ),
      ),
    );
    expect(find.text('Standard'), findsOneWidget);
    expect(find.text('Gradient'), findsOneWidget);
    expect(find.byTooltip('Add'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Empty'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
    expect(find.bySemanticsLabel('Monday June 12'), findsOneWidget);
  });
  testWidgets('selectable pill reports selection', (tester) async {
    bool? selected;
    await tester.pumpWidget(
      app(
        TogetherPill(label: 'Choice', onSelected: (value) => selected = value),
      ),
    );
    await tester.tap(find.text('Choice'));
    expect(selected, true);
  });

  testWidgets('dropdown opens an anchored menu and updates its selection', (
    tester,
  ) async {
    String? selected = 'tea';
    var changed = 0;
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              TogetherDropdownField<String>(
                label: 'Preferred drink',
                value: selected,
                options: const [
                  TogetherDropdownOption(value: 'tea', label: 'Tea'),
                  TogetherDropdownOption(value: 'water', label: 'Water'),
                ],
                onChanged: (value) {
                  changed++;
                  setState(() => selected = value);
                },
              ),
              const Text('Form remains mounted'),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tea').first);
    await tester.pumpAndSettle();
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Form remains mounted'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('together-dropdown-tea')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    await tester.tap(find.text('Water').last);
    await tester.pumpAndSettle();

    expect(selected, 'water');
    expect(changed, 1);
    expect(find.text('Water'), findsOneWidget);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('featured card text theme keeps a dark foreground in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: Scaffold(
          body: TogetherCard(
            variant: TogetherCardVariant.featured,
            child: Builder(
              builder: (context) => Text(
                'Featured empty heading',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
        ),
      ),
    );

    final heading = tester.widget<Text>(find.text('Featured empty heading'));
    expect(heading.style?.color, TogetherColors.ink);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dropdown menu rows fill and align within the field width', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        TogetherDropdownField<String>(
          key: const ValueKey('dropdown-width-field'),
          label: 'Unit',
          value: 'items',
          options: const [
            TogetherDropdownOption(value: 'items', label: 'Items'),
            TogetherDropdownOption(value: 'boxes', label: 'Boxes'),
          ],
          onChanged: (_) {},
        ),
      ),
    );

    final fieldFinder = find.descendant(
      of: find.byKey(const ValueKey('dropdown-width-field')),
      matching: find.byType(InputDecorator),
    );
    final fieldRect = tester.getRect(fieldFinder);
    await tester.tap(find.text('Items').first);
    await tester.pumpAndSettle();

    final rowRect = tester.getRect(find.byType(MenuItemButton).first);
    expect(rowRect.left, closeTo(fieldRect.left + 8, 0.1));
    expect(rowRect.width, closeTo(fieldRect.width - 16, 0.1));
    expect(rowRect.top, greaterThanOrEqualTo(fieldRect.bottom + 4));
    final selectedRow = tester.widget<MenuItemButton>(
      find.byType(MenuItemButton).first,
    );
    expect(
      selectedRow.style!.backgroundColor!.resolve(const {}),
      TogetherColors.sage,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dropdown dismissal and disabled state do not change value', (
    tester,
  ) async {
    var changed = 0;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            TogetherDropdownField<String>(
              label: 'Category',
              value: 'care',
              options: const [
                TogetherDropdownOption(value: 'care', label: 'Care'),
                TogetherDropdownOption(value: 'time', label: 'Quality time'),
              ],
              onChanged: (_) => changed++,
            ),
            const TogetherDropdownField<String>(
              label: 'Disabled field',
              value: 'fixed',
              options: [TogetherDropdownOption(value: 'fixed', label: 'Fixed')],
              onChanged: null,
              enabled: false,
              required: true,
            ),
            const Text('Outside target'),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Care').first);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 550));
    await tester.pumpAndSettle();
    expect(changed, 0);
    expect(find.text('Quality time'), findsNothing);

    await tester.tap(find.text('Fixed'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNothing);
    expect(changed, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('system back closes an open dropdown before leaving its form', (
    tester,
  ) async {
    var changed = 0;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            TogetherDropdownField<String>(
              label: 'Category',
              value: 'care',
              options: const [
                TogetherDropdownOption(value: 'care', label: 'Care'),
                TogetherDropdownOption(value: 'time', label: 'Quality time'),
              ],
              onChanged: (_) => changed++,
            ),
            const Text('Form remains mounted'),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Care').first);
    await tester.pumpAndSettle();
    expect(find.text('Quality time'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Quality time'), findsNothing);
    expect(find.text('Form remains mounted'), findsOneWidget);
    expect(changed, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dropdown menu scrolls within keyboard-adjusted viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 720),
            viewInsets: EdgeInsets.only(bottom: 240),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: TogetherDropdownField<int>(
                label: 'A very long localized field label',
                value: 0,
                options: [
                  for (var i = 0; i < 20; i++)
                    TogetherDropdownOption(
                      value: i,
                      label: 'Option $i with a longer description',
                    ),
                ],
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Option 0 with a longer description'));
    await tester.pumpAndSettle();
    expect(find.text('Option 19 with a longer description'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dropdown adapts to narrow RTL and 2x dark presentation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: TogetherDropdownField<String>(
                  label: 'Preferred context',
                  value: 'time',
                  options: const [
                    TogetherDropdownOption(
                      value: 'time',
                      label: 'During a recorded period',
                    ),
                    TogetherDropdownOption(
                      value: 'everyday',
                      label: 'Everyday care',
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('During a recorded period'));
    await tester.pumpAndSettle();
    expect(find.text('Everyday care'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Everyday care')).style?.color,
      TogetherTheme.dark().colorScheme.onSurface,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('date picker confirms a provisional changed day in a sheet', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2024, 2, 28),
                  firstDate: DateTime(2024, 2, 27),
                  lastDate: DateTime(2024, 3, 2),
                  currentDate: DateTime(2024, 2, 28),
                  purposeLabel: 'Select a date',
                );
              },
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    expect(find.text('Select a date'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('together-calendar-swipe-area')),
      findsOneWidget,
    );
    expect(result, isNull);
    await tester.tap(find.text('29').last);
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();

    expect(result, DateTime(2024, 2, 29));
    expect(tester.takeException(), isNull);
  });

  testWidgets('date picker cancel and system back leave date uncommitted', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 2),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                );
              },
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('date shortcuts remain provisional and bounds are respected', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 2),
                  firstDate: DateTime(2026, 12, 2),
                  lastDate: DateTime(2026, 12, 10),
                  currentDate: DateTime(2026, 12, 2),
                  showShortcuts: true,
                );
              },
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, DateTime(2026, 12, 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('date month arrows and swipe preserve selection across a year', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 31),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2027, 2, 28),
                  currentDate: DateTime(2026, 12, 16),
                );
              },
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    expect(result, isNull);
    await tester.drag(
      find.byKey(const ValueKey('together-calendar-swipe-area')),
      const Offset(-160, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('February 2027'), findsOneWidget);
    expect(result, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('date picker stays readable in light and dark themes', (
    tester,
  ) async {
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 2),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                  currentDate: DateTime(2026, 12, 2),
                ),
                child: const Text('Open picker'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open picker'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('together-calendar-swipe-area')),
        findsOneWidget,
      );
      expect(find.text('Select'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  for (final width in [320.0, 375.0, 430.0]) {
    for (final scale in [1.5, 2.0]) {
      testWidgets('responsive header at $width and $scale', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          app(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 800),
                textScaler: TextScaler.linear(scale),
              ),
              child: const TogetherPageHeader(
                title: 'A thoughtful page',
                description: 'An accessible description',
                trailing: Icon(Icons.add),
              ),
            ),
            direction: TextDirection.rtl,
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('four card variants use approved geometry and surfaces', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Column(
          children: [
            const TogetherCard(
              key: ValueKey('featured-card'),
              variant: TogetherCardVariant.featured,
              child: Text('Featured'),
            ),
            const TogetherCard(
              key: ValueKey('standard-card'),
              variant: TogetherCardVariant.standard,
              child: Text('Standard'),
            ),
            const TogetherCard(
              key: ValueKey('compact-card'),
              variant: TogetherCardVariant.compactRecord,
              child: Text('Compact'),
            ),
            const TogetherCard(
              key: ValueKey('inline-card'),
              variant: TogetherCardVariant.inlineSupporting,
              child: Text('Inline'),
            ),
          ],
        ),
      ),
    );

    Container container(String key) => tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Container),
          )
          .first,
    );

    final featured = container('featured-card');
    final standard = container('standard-card');
    final compact = container('compact-card');
    final inline = container('inline-card');
    expect(
      (featured.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(24),
    );
    expect((featured.decoration! as BoxDecoration).boxShadow, isNull);
    expect(
      (standard.decoration! as BoxDecoration).boxShadow,
      TogetherShadows.subtle,
    );
    expect(
      (compact.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(18),
    );
    expect(
      (inline.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(12),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('button variants resolve approved light and dark colors', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  for (final variant in [
                    TogetherButtonVariant.primary,
                    TogetherButtonVariant.contextualPrimary,
                    TogetherButtonVariant.secondary,
                    TogetherButtonVariant.emphasis,
                    TogetherButtonVariant.destructive,
                    TogetherButtonVariant.tertiary,
                  ])
                    TogetherButton(
                      key: ValueKey(variant),
                      label: variant.name,
                      variant: variant,
                      onPressed: _noop,
                    ),
                ],
              ),
            ),
          ),
        ),
      );

      FilledButton filled(TogetherButtonVariant variant) =>
          tester.widget<FilledButton>(
            find.descendant(
              of: find.byKey(ValueKey(variant)),
              matching: find.byType(FilledButton),
            ),
          );
      Color background(TogetherButtonVariant variant) =>
          filled(variant).style!.backgroundColor!.resolve({})!;
      Color foreground(TogetherButtonVariant variant) =>
          filled(variant).style!.foregroundColor!.resolve({})!;

      expect(background(TogetherButtonVariant.primary), TogetherColors.sage);
      expect(foreground(TogetherButtonVariant.primary), TogetherColors.ink);
      expect(
        background(TogetherButtonVariant.contextualPrimary),
        TogetherColors.blue,
      );
      expect(background(TogetherButtonVariant.emphasis), TogetherColors.ink);
      expect(
        foreground(TogetherButtonVariant.emphasis),
        TogetherColors.lightInverseText,
      );
      expect(
        background(TogetherButtonVariant.destructive),
        TogetherColors.errorBackground,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('shared action colors meet text and outline contrast targets', (
    tester,
  ) async {
    final light = TogetherTheme.light();
    final dark = TogetherTheme.dark();
    for (final pastel in [
      TogetherColors.sage,
      TogetherColors.blue,
      TogetherColors.cream,
      TogetherColors.rose,
      TogetherColors.lavender,
      TogetherColors.mutedSage,
    ]) {
      expect(_contrast(TogetherColors.ink, pastel), greaterThanOrEqualTo(4.5));
    }
    expect(
      _contrast(TogetherColors.error, TogetherColors.errorBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(light.colorScheme.outline, light.colorScheme.surface),
      greaterThanOrEqualTo(3),
    );
    expect(
      _contrast(dark.colorScheme.outline, dark.colorScheme.surface),
      greaterThanOrEqualTo(3),
    );
    expect(
      _contrast(
        dark.colorScheme.onSurface,
        dark.colorScheme.surfaceContainerHighest,
      ),
      greaterThanOrEqualTo(4.5),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('semantic Lucide icon buttons have 48dp targets and tooltips', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const TogetherIconButton(
          symbol: TogetherSymbol.heart,
          label: 'Favorite',
          onPressed: _noop,
        ),
      ),
    );
    final target = find.byType(TogetherIconButton);
    expect(tester.getSize(target), const Size(48, 48));
    expect(find.byTooltip('Favorite'), findsOneWidget);
    expect(find.byType(TogetherSymbolIcon), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('neutral icon button foreground follows dark theme contrast', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: const Scaffold(
          body: TogetherIconButton(
            symbol: TogetherSymbol.more,
            label: 'More',
            onPressed: _noop,
          ),
        ),
      ),
    );
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.color, TogetherColors.darkInk);
    expect(tester.takeException(), isNull);
  });

  testWidgets('slidable card opens without executing actions and reverses', (
    tester,
  ) async {
    final controller = TogetherSlidableController();
    addTearDown(controller.dispose);
    var actionsRun = 0;
    await tester.pumpWidget(
      _slidableApp(controller, onAction: () => actionsRun++),
    );
    final card = find.byKey(const ValueKey('slidable-record-a'));
    await tester.drag(card, const Offset(-190, 0));
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, 'a');
    expect(actionsRun, 0);

    await tester.drag(
      find.byKey(const ValueKey('slidable-record-a')),
      const Offset(190, 0),
    );
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, isNull);
    expect(actionsRun, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('slidable foreground tracks partial finger movement', (
    tester,
  ) async {
    final controller = TogetherSlidableController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_slidableApp(controller));
    final card = find.byKey(const ValueKey('slidable-record-a'));
    final gesture = await tester.startGesture(tester.getCenter(card));
    await gesture.moveBy(const Offset(-40, 0));
    await tester.pump();
    final foreground = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('together-slidable-foreground-a')),
    );
    expect(foreground.transform!.storage[12], lessThan(0));
    expect(controller.openRecordId, isNull);
    await gesture.moveBy(const Offset(-140, 0));
    await tester.pump();
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, 'a');
    expect(tester.takeException(), isNull);
  });

  testWidgets('slidable rounded corners have no transparent action gaps', (
    tester,
  ) async {
    for (final (preference, delta) in [
      (TogetherSwipeDirectionPreference.swipeLeft, -12.0),
      (TogetherSwipeDirectionPreference.swipeRight, 12.0),
    ]) {
      final controller = TogetherSlidableController()
        ..setPreference(preference);
      addTearDown(controller.dispose);
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        _slidableApp(
          controller,
          captureKey: captureKey,
          direction: TextDirection.ltr,
        ),
      );
      Future<(ui.Image, ByteData)> capture() => tester
          .runAsync(() async {
            final boundary =
                captureKey.currentContext!.findRenderObject()
                    as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            return (image, bytes);
          })
          .then((result) => result!);

      final closed = await capture();
      final closedCenterTop = (2 * closed.$1.width + closed.$1.width ~/ 2) * 4;
      expect(
        [
          closed.$2.getUint8(closedCenterTop),
          closed.$2.getUint8(closedCenterTop + 1),
          closed.$2.getUint8(closedCenterTop + 2),
        ],
        [255, 255, 255],
        reason: 'action color must remain hidden while the card is closed',
      );
      closed.$1.dispose();
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('slidable-record-a'))),
      );
      await gesture.moveBy(Offset(delta, 0));
      await tester.pump();

      final partial = await capture();
      final image = partial.$1;
      final bytes = partial.$2;
      final width = image.width;
      final height = image.height;
      const radius = TogetherRadius.medium;
      for (var y = 1; y < radius + 5 && y < height; y++) {
        for (var x = 1; x < radius + 5 && x < width; x++) {
          for (final point in [
            (x, y),
            (width - 1 - x, y),
            (x, height - 1 - y),
            (width - 1 - x, height - 1 - y),
          ]) {
            final dx = math.max(radius - point.$1, point.$1 - (width - radius));
            final dy = math.max(
              radius - point.$2,
              point.$2 - (height - radius),
            );
            if (dx > 0 &&
                dy > 0 &&
                dx * dx + dy * dy > (radius - 1) * (radius - 1)) {
              continue;
            }
            final offset = (point.$2 * width + point.$1) * 4;
            final isCanvasGap =
                bytes.getUint8(offset) == 255 &&
                bytes.getUint8(offset + 1) == 0 &&
                bytes.getUint8(offset + 2) == 255;
            expect(
              isCanvasGap,
              isFalse,
              reason:
                  'transparent corner pixel at ${point.$1},${point.$2} '
                  'for $preference during partial swipe',
            );
          }
        }
      }
      image.dispose();
      await gesture.up();
      await tester.pump();
    }
  });

  testWidgets('reduced motion disables reveal settling animation', (
    tester,
  ) async {
    final controller = TogetherSlidableController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: TogetherSlidableCollection(
              controller: controller,
              child: _slidableRecord('a', controller, null),
            ),
          ),
        ),
      ),
    );
    final foreground = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('together-slidable-foreground-a')),
    );
    expect(foreground.duration, Duration.zero);
  });

  testWidgets('direction preference and automatic RTL change side only', (
    tester,
  ) async {
    for (final (preference, direction, delta) in [
      (TogetherSwipeDirectionPreference.automatic, TextDirection.ltr, -190.0),
      (TogetherSwipeDirectionPreference.automatic, TextDirection.rtl, 190.0),
      (TogetherSwipeDirectionPreference.swipeLeft, TextDirection.rtl, -190.0),
      (TogetherSwipeDirectionPreference.swipeRight, TextDirection.ltr, 190.0),
    ]) {
      final controller = TogetherSlidableController()
        ..setPreference(preference);
      await tester.pumpWidget(_slidableApp(controller, direction: direction));
      await tester.drag(
        find.byKey(const ValueKey('slidable-record-a')),
        Offset(delta, 0),
      );
      await tester.pump(const Duration(milliseconds: 220));
      expect(controller.openRecordId, 'a');
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('one card remains open and Back closes it before popping', (
    tester,
  ) async {
    final controller = TogetherSlidableController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_slidableApp(controller, twoCards: true));
    await tester.drag(
      find.byKey(const ValueKey('slidable-record-a')),
      const Offset(-190, 0),
    );
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, 'a');
    await tester.drag(
      find.byKey(const ValueKey('slidable-record-b')),
      const Offset(-190, 0),
    );
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, 'b');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.openRecordId, isNull);
    expect(find.text('Slidable showcase'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('vertical scroll closes reveal and custom actions stay named', (
    tester,
  ) async {
    final controller = TogetherSlidableController();
    addTearDown(controller.dispose);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: TogetherSlidableCollection(
            controller: controller,
            child: ListView(
              children: [
                for (var index = 0; index < 20; index++)
                  _slidableRecord('row-$index', controller, null),
              ],
            ),
          ),
        ),
      ),
    );
    final first = find.text('Slidable showcase').first;
    await tester.drag(first, const Offset(-190, 0));
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, 'row-0');
    final data = tester
        .getSemantics(find.byKey(const ValueKey('slidable-record-row-0')))
        .getSemanticsData();
    final actionLabels = (data.customSemanticsActionIds ?? const <int>[])
        .map(CustomSemanticsAction.getAction)
        .whereType<CustomSemanticsAction>()
        .map((action) => action.label);
    expect(actionLabels, containsAll(['Edit', 'Copy', 'Delete']));

    await tester.drag(
      find.text('Slidable showcase').first,
      const Offset(0, -180),
    );
    await tester.pump();
    expect(controller.openRecordId, isNull);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      greaterThan(0),
    );
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping outside closes a revealed record', (tester) async {
    final controller = TogetherSlidableController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              TogetherSlidableCollection(
                controller: controller,
                child: SizedBox(
                  width: double.infinity,
                  child: _slidableRecord('a', controller, null),
                ),
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    );
    await tester.drag(find.text('Slidable showcase'), const Offset(-190, 0));
    await tester.pump(const Duration(milliseconds: 220));
    expect(controller.openRecordId, 'a');
    await tester.tapAt(const Offset(16, 580));
    await tester.pump();
    expect(controller.openRecordId, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark icon action has distinct outline and accessible delete', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: const Scaffold(
          body: Column(
            children: [
              TogetherIconButton(
                symbol: TogetherSymbol.more,
                label: 'More',
                onPressed: _noop,
              ),
              TogetherButton(
                label: 'Delete',
                variant: TogetherButtonVariant.destructive,
                onPressed: _noop,
              ),
            ],
          ),
        ),
      ),
    );
    final circle = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(TogetherIconButton),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = circle.decoration! as BoxDecoration;
    expect(decoration.color, TogetherColors.darkIconActionBackground);
    expect(decoration.border, isNotNull);
    expect(
      _contrast(TogetherColors.darkControlOutline, TogetherColors.darkSurface),
      greaterThanOrEqualTo(3),
    );
    expect(
      _contrast(TogetherColors.error, TogetherColors.errorBackground),
      greaterThanOrEqualTo(4.5),
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('slidable card fits $width dp at ${scale}x', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 720));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final controller = TogetherSlidableController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _slidableApp(
            controller,
            width: width,
            scale: scale,
            direction: TextDirection.rtl,
          ),
        );
        await tester.drag(
          find.byKey(const ValueKey('slidable-record-a')),
          const Offset(190, 0),
        );
        await tester.pump(const Duration(milliseconds: 220));
        expect(controller.openRecordId, 'a');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('overflow menu separates destructive actions and selects', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      app(
        TogetherOverflowMenu<String>(
          actions: const [
            TogetherMenuAction(
              value: 'edit',
              label: 'Edit',
              symbol: TogetherSymbol.pencil,
            ),
            TogetherMenuAction(
              value: 'hidden',
              label: 'Hidden',
              visible: false,
            ),
            TogetherMenuAction(
              value: 'delete',
              label: 'Delete',
              symbol: TogetherSymbol.trash,
              destructive: true,
            ),
          ],
          onSelected: (value) => selected = value,
        ),
      ),
    );
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Hidden'), findsNothing);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.byType(PopupMenuDivider), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(selected, 'delete');
    expect(find.text('Delete'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark overflow destructive label uses accessible error color', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: Scaffold(
          body: TogetherOverflowMenu<String>(
            actions: const [
              TogetherMenuAction(
                value: 'delete',
                label: 'Delete',
                symbol: TogetherSymbol.trash,
                destructive: true,
              ),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('together-overflow-delete-0')),
              matching: find.text('Delete'),
            ),
          )
          .style!
          .color,
      TogetherTheme.dark().colorScheme.error,
    );
  });

  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'overflow menu fits width $width, scale $scale, $direction',
          (tester) async {
            await tester.binding.setSurfaceSize(Size(width, 700));
            addTearDown(() => tester.binding.setSurfaceSize(null));
            await tester.pumpWidget(
              MaterialApp(
                theme: TogetherTheme.dark(),
                home: Directionality(
                  textDirection: direction,
                  child: MediaQuery(
                    data: MediaQueryData(
                      size: Size(width, 700),
                      textScaler: TextScaler.linear(scale),
                    ),
                    child: Scaffold(
                      body: Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: TogetherOverflowMenu<String>(
                          actions: const [
                            TogetherMenuAction(
                              value: 'one',
                              label: 'A deliberately longer action label',
                              symbol: TogetherSymbol.pencil,
                            ),
                          ],
                          onSelected: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.tap(find.byTooltip('More options'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(
              find.text('A deliberately longer action label'),
              findsNothing,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}

Widget _slidableApp(
  TogetherSlidableController controller, {
  GlobalKey? captureKey,
  VoidCallback? onAction,
  TextDirection direction = TextDirection.ltr,
  double width = 375,
  double scale = 1,
  bool twoCards = false,
}) => MaterialApp(
  theme: TogetherTheme.light(),
  home: Directionality(
    textDirection: direction,
    child: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 720),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: TogetherSlidableCollection(
              controller: controller,
              child: SizedBox(
                width: width,
                child: captureKey == null
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _slidableRecord('a', controller, onAction),
                          if (twoCards)
                            _slidableRecord('b', controller, onAction),
                        ],
                      )
                    : RepaintBoundary(
                        key: captureKey,
                        child: ColoredBox(
                          color: const Color(0xFFFF00FF),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _slidableRecord('a', controller, onAction),
                              if (twoCards)
                                _slidableRecord('b', controller, onAction),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Widget _slidableRecord(
  String id,
  TogetherSlidableController controller,
  VoidCallback? onAction,
) => TogetherSlidableCard(
  key: ValueKey('slidable-record-$id'),
  recordId: id,
  controller: controller,
  radius: TogetherRadius.medium,
  actions: [
    TogetherSlidableAction(
      id: 'edit',
      label: 'Edit',
      symbol: TogetherSymbol.pencil,
      backgroundColor: TogetherColors.informationBackground,
      foregroundColor: TogetherColors.information,
      onPressed: onAction ?? _noop,
    ),
    TogetherSlidableAction(
      id: 'copy',
      label: 'Copy',
      symbol: TogetherSymbol.copy,
      backgroundColor: TogetherColors.successBackground,
      foregroundColor: TogetherColors.success,
      onPressed: onAction ?? _noop,
    ),
    TogetherSlidableAction(
      id: 'delete',
      label: 'Delete',
      symbol: TogetherSymbol.trash,
      backgroundColor: TogetherColors.errorBackground,
      foregroundColor: TogetherColors.error,
      onPressed: onAction ?? _noop,
    ),
  ],
  child: TogetherCard(
    variant: TogetherCardVariant.compactRecord,
    child: const Text('Slidable showcase'),
  ),
);

void _noop() {}

double _contrast(Color foreground, Color background) {
  final light = foreground.computeLuminance();
  final dark = background.computeLuminance();
  final brighter = light > dark ? light : dark;
  final darker = light > dark ? dark : light;
  return (brighter + 0.05) / (darker + 0.05);
}
