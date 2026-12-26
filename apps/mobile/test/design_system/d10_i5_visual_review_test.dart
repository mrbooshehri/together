import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/l10n/app_localizations.dart';

import 'test_font_loader.dart';

void main() {
  setUpAll(loadTogetherTestFonts);
  testWidgets('synthetic I5 shared component review board', (tester) async {
    tester.view.physicalSize = const Size(430, 1160);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (name, theme) in [
      ('light', TogetherTheme.light()),
      ('dark', TogetherTheme.dark()),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme.brightness == Brightness.dark ? theme : null,
          themeMode: theme.brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SafeArea(
              bottom: false,
              child: RepaintBoundary(
                key: const ValueKey('d10-i5-visual-board'),
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor,
                  child: Stack(
                    children: [
                      ListView(
                        padding: const EdgeInsets.fromLTRB(
                          TogetherSpacing.x24,
                          TogetherSpacing.x24,
                          TogetherSpacing.x24,
                          240,
                        ),
                        children: [
                          Text(
                            'D10 I5 · $name',
                            style: theme.textTheme.headlineLarge,
                          ),
                          const SizedBox(height: TogetherSpacing.x16),
                          TogetherResponsiveActionHeader(
                            title: 'Calendar',
                            actionLabel: 'Schedule',
                            actionSymbol: TogetherSymbol.calendarRange,
                            onAction: () {},
                          ),
                          const SizedBox(height: TogetherSpacing.x16),
                          const TogetherSegmentedControl<String>(
                            semanticLabel: 'Planning workspace',
                            selected: 'plans',
                            segments: [
                              TogetherSegmentOption(
                                value: 'plans',
                                label: 'Plans',
                              ),
                              TogetherSegmentOption(
                                value: 'goals',
                                label: 'Goals',
                              ),
                            ],
                            onSelected: _ignore,
                          ),
                          const SizedBox(height: TogetherSpacing.x24),
                          TogetherGroupedSection(
                            title: 'General',
                            showDividers: false,
                            rows: [
                              TogetherGroupedRow.destination(
                                title: 'Appearance',
                                leading: const TogetherSymbolIcon(
                                  TogetherSymbol.palette,
                                ),
                                onTap: () {},
                              ),
                              TogetherGroupedRow.destination(
                                title: 'Calendar',
                                leading: const TogetherSymbolIcon(
                                  TogetherSymbol.calendarDays,
                                ),
                                onTap: () {},
                              ),
                            ],
                          ),
                          const SizedBox(height: TogetherSpacing.x24),
                          TogetherResponsiveActionHeader(
                            title: 'A naturally long title for a focused collection',
                            actionLabel: 'Create a synthetic record',
                            actionSymbol: TogetherSymbol.plus,
                            onAction: () {},
                          ),
                          const SizedBox(height: TogetherSpacing.x16),
                          TogetherEmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: 'Your care kit is empty.',
                            description: 'Add one item when it is useful.',
                            action: TogetherButton(
                              label: 'Add item',
                              leadingSymbol: TogetherSymbol.plus,
                              onPressed: () {},
                            ),
                          ),
                          const SizedBox(height: TogetherSpacing.x16),
                          const TogetherCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Synthetic item'),
                                SizedBox(height: TogetherSpacing.x8),
                                Text('Populated collection state'),
                              ],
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
                            selected: AppDestination.calendar,
                            onSelect: (_) {},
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
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('d10-i5-visual-board')),
        matchesGoldenFile('goldens/d10_i5_shared_components_$name.png'),
      );
    }
  });
}

void _ignore(String _) {}
