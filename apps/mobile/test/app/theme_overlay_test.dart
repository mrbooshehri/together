import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_kit.dart';
import 'package:together/features/care/care_preferences.dart';
import 'package:together/features/care/cycle_details_page.dart';
import 'package:together/features/calendar/together_period_navigator.dart';
import 'package:together/l10n/app_localizations.dart';

Widget _themedApp(ValueNotifier<ThemeMode> appearance, Widget home) =>
    ValueListenableBuilder<ThemeMode>(
      valueListenable: appearance,
      builder: (context, mode, _) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: TogetherTheme.light(),
        darkTheme: TogetherTheme.dark(),
        themeMode: mode,
        home: home,
      ),
    );

void main() {
  testWidgets('Care kit form follows light and dark theme changes in place', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _themedApp(
        appearance,
        Scaffold(
          body: CareKit(
            items: const [],
            now: DateTime(2026, 12, 2),
            onSave: (_, {required isNew}) async {},
            onDelete: (_) async {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    final nameField = find.byKey(const ValueKey('inventory-name'));
    await tester.enterText(nameField, 'Travel kit');

    Color sheetColor() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;

    expect(sheetColor(), TogetherColors.surface);
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(sheetColor(), TogetherColors.darkSurface);
    expect(
      tester.widget<TextFormField>(nameField).controller!.text,
      'Travel kit',
    );
    expect(
      tester
          .widget<InputDecorator>(
            find.descendant(
              of: nameField,
              matching: find.byType(InputDecorator),
            ),
          )
          .decoration
          .fillColor,
      TogetherColors.darkCanvas,
    );

    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(sheetColor(), TogetherColors.surface);
    expect(
      tester.widget<TextFormField>(nameField).controller!.text,
      'Travel kit',
    );
    expect(
      tester
          .widget<InputDecorator>(
            find.descendant(
              of: nameField,
              matching: find.byType(InputDecorator),
            ),
          )
          .decoration
          .fillColor,
      TogetherColors.canvas,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Care preference form follows theme changes in place', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _themedApp(
        appearance,
        Scaffold(
          body: CarePreferences(
            items: const [],
            now: DateTime(2026, 12, 2),
            onSave: (_, {required isNew}) async {},
            onDelete: (_) async {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Add first preference'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('preference-title')),
      'Favorite tea',
    );

    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, TogetherColors.darkSurface);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('preference-title')))
          .controller!
          .text,
      'Favorite tea',
    );
    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color,
      TogetherColors.surface,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cycle record form follows theme changes in place', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = CycleSession(enabled: true, consent: true);
    await tester.pumpWidget(
      _themedApp(
        appearance,
        CycleDetailsPage(
          session: session,
          clock: () => DateTime(2026, 12, 2),
          summary: (_) => const SizedBox(),
          onChange: () {},
        ),
      ),
    );
    final action = find.widgetWithText(FilledButton, 'Record period');
    await tester.scrollUntilVisible(
      action,
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(action);
    await tester.pumpAndSettle();
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color,
      TogetherColors.darkSurface,
    );
    expect(find.text('Record a period.'), findsOneWidget);
    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color,
      TogetherColors.surface,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('date picker follows theme changes and keeps pending selection', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    DateTime? result;
    await tester.pumpWidget(
      _themedApp(
        appearance,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 2),
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                  currentDate: DateTime(2026, 12, 2),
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
    Color selectedDayBackground(String day) =>
        (tester
                    .widget<AnimatedContainer>(
                      find
                          .ancestor(
                            of: find.text(day).last,
                            matching: find.byType(AnimatedContainer),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color!;
    expect(selectedDayBackground('2'), TogetherColors.sage);
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(selectedDayBackground('2'), TogetherColors.sage);
    expect(
      tester.widget<Text>(find.text('2').last).style?.color,
      TogetherColors.ink,
    );
    expect(tester.takeException(), isNull);
    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(selectedDayBackground('2'), TogetherColors.sage);
    await tester.tap(find.text('3').last);
    await tester.pumpAndSettle();
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    final pickerTheme = tester
        .widget<Theme>(
          find
              .ancestor(of: find.text('3').last, matching: find.byType(Theme))
              .first,
        )
        .data
        .datePickerTheme;
    expect(pickerTheme.backgroundColor, TogetherColors.darkSurface);
    expect(
      pickerTheme.dayBackgroundColor!.resolve({WidgetState.selected}),
      TogetherColors.sage,
    );
    expect(
      pickerTheme.dayForegroundColor!.resolve({WidgetState.selected}),
      TogetherColors.ink,
    );
    expect(
      pickerTheme.todayBackgroundColor!.resolve({WidgetState.selected}),
      TogetherColors.sage,
    );
    expect(
      pickerTheme.todayForegroundColor!.resolve({WidgetState.selected}),
      TogetherColors.ink,
    );
    expect(
      pickerTheme.dayForegroundColor!.resolve({WidgetState.disabled}),
      TogetherColors.darkMuted,
    );
    expect(find.text('3').last, findsOneWidget);
    expect(selectedDayBackground('3'), TogetherColors.sage);
    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    final lightPickerTheme = tester
        .widget<Theme>(
          find
              .ancestor(of: find.text('3').last, matching: find.byType(Theme))
              .first,
        )
        .data
        .datePickerTheme;
    expect(lightPickerTheme.backgroundColor, TogetherColors.surface);
    expect(
      lightPickerTheme.dayBackgroundColor!.resolve({WidgetState.selected}),
      TogetherColors.sage,
    );
    expect(
      lightPickerTheme.dayForegroundColor!.resolve({WidgetState.selected}),
      TogetherColors.ink,
    );
    expect(find.text('3').last, findsOneWidget);
    expect(selectedDayBackground('3'), TogetherColors.sage);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded dropdown follows both application theme changes', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    String? selected;
    await tester.pumpWidget(
      _themedApp(
        appearance,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: TogetherDropdownField<String>(
              label: 'Category',
              value: 'one',
              options: const [
                TogetherDropdownOption(value: 'one', label: 'First'),
                TogetherDropdownOption(value: 'two', label: 'Second'),
              ],
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);

    ThemeData menuTheme() => tester
        .widget<Theme>(
          find
              .ancestor(of: find.text('Second'), matching: find.byType(Theme))
              .first,
        )
        .data;

    expect(menuTheme().brightness, Brightness.light);
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(menuTheme().brightness, Brightness.dark);
    expect(find.text('Second'), findsOneWidget);
    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(menuTheme().brightness, Brightness.light);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(selected, 'two');
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirmation dialog follows a theme change while open', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    await tester.pumpWidget(
      _themedApp(
        appearance,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTogetherDialog<void>(
                context,
                builder: (_) => const AlertDialog(
                  title: Text('Confirm'),
                  content: Text('Example confirmation'),
                ),
              ),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    Color dialogSurface() => tester
        .widget<Material>(
          find
              .ancestor(
                of: find.text('Confirm'),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;

    expect(dialogSurface(), TogetherColors.surface);
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(dialogSurface(), TogetherColors.darkSurface);
    appearance.value = ThemeMode.light;
    await tester.pumpAndSettle();
    expect(dialogSurface(), TogetherColors.surface);
    expect(tester.takeException(), isNull);
  });

  testWidgets('period divider and quick action adapt to both themes', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    await tester.pumpWidget(
      _themedApp(
        appearance,
        Scaffold(
          body: Column(
            children: [
              const TogetherPeriodNavigator(
                variant: TogetherPeriodSurface.month,
                previousLabel: 'Previous month',
                nextLabel: 'Next month',
                onPrevious: _noop,
                onNext: _noop,
              ),
              TogetherNavigationDock(
                selected: AppDestination.today,
                onSelect: (_) {},
                onQuickActions: _noop,
              ),
            ],
          ),
        ),
      ),
    );
    final divider = find.byKey(const ValueKey('period-navigation-divider'));
    final monthParent = find.byKey(
      const ValueKey('calendar-month-navigation-pill'),
    );
    final monthArrowSurface = find.byKey(
      const ValueKey('calendar-month-navigation-arrow-capsule'),
    );
    final fab = find.byKey(const ValueKey('quick-actions-fab-surface'));
    final dock = find.byKey(const ValueKey('navigation-dock-surface'));
    BoxDecoration fabDecoration() =>
        tester.widget<Container>(fab).decoration! as BoxDecoration;
    expect(tester.getSize(divider).height, 20);
    expect(
      tester.widget<Container>(divider).color,
      TogetherColors.calendarNavDividerLight,
    );
    expect(
      (tester.widget<Container>(monthParent).decoration! as BoxDecoration)
          .color,
      TogetherColors.calendarNavTrackLight,
    );
    expect(
      (tester.widget<Container>(monthArrowSurface).decoration! as BoxDecoration)
          .color,
      TogetherColors.calendarNavArrowLight,
    );
    expect(fabDecoration().color, ShellTokens.actionLight);
    expect(
      tester
          .widget<Icon>(find.descendant(of: fab, matching: find.byType(Icon)))
          .color,
      TogetherColors.ink,
    );
    BoxDecoration dockDecoration() =>
        tester.widget<Container>(dock).decoration! as BoxDecoration;
    expect(dockDecoration().color, TogetherColors.ink);
    expect(dockDecoration().border, isNull);
    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(fabDecoration().color, ShellTokens.actionDark);
    expect(
      tester.widget<Container>(divider).color,
      TogetherColors.calendarNavDividerDark,
    );
    expect(
      (tester.widget<Container>(monthParent).decoration! as BoxDecoration)
          .color,
      TogetherColors.calendarNavTrackDark,
    );
    expect(
      (tester.widget<Container>(monthArrowSurface).decoration! as BoxDecoration)
          .color,
      TogetherColors.calendarNavArrowDark,
    );
    expect(dockDecoration().color, TogetherColors.navigationDockDark);
    expect(
      dockDecoration().border,
      Border.all(color: TogetherColors.navigationDockOutlineDark),
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: dock,
              matching: find.byIcon(AppDestination.calendar.icon),
            ),
          )
          .color,
      TogetherColors.navigationDockInactiveDark,
    );
    expect(
      tester
          .widget<Text>(
            find.descendant(of: dock, matching: find.text('Calendar')),
          )
          .style!
          .color,
      TogetherColors.navigationDockInactiveDark,
    );
    final selectedToday = find.descendant(
      of: dock,
      matching: find.byIcon(AppDestination.today.icon),
    );
    expect(tester.widget<Icon>(selectedToday).color, TogetherColors.ink);
    expect(tester.getSize(divider).height, 20);
    expect(tester.takeException(), isNull);
  });

  testWidgets('main Calendar selection uses sage treatment in both themes', (
    tester,
  ) async {
    final appearance = ValueNotifier(ThemeMode.light);
    addTearDown(appearance.dispose);
    final day = DateTime(2026, 12, 2);
    await tester.pumpWidget(
      _themedApp(
        appearance,
        CalendarPage(clock: () => day, onProfile: _noop, bottomPadding: 24),
      ),
    );
    final selectedCell = find.byKey(const ValueKey('CellContent-2026-12-2'));
    expect(selectedCell, findsOneWidget);
    final selectedNumber = find.descendant(
      of: selectedCell,
      matching: find.text('2'),
    );
    expect(
      tester.widget<Text>(selectedNumber).style!.color,
      TogetherColors.ink,
    );
    expect(
      tester
          .widgetList<Container>(
            find.descendant(of: selectedCell, matching: find.byType(Container)),
          )
          .any(
            (container) =>
                container.decoration is BoxDecoration &&
                (container.decoration! as BoxDecoration).color ==
                    TogetherColors.sage,
          ),
      isTrue,
    );

    appearance.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(selectedCell, findsOneWidget);
    expect(
      tester.widget<Text>(selectedNumber).style!.color,
      TogetherColors.ink,
    );
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
