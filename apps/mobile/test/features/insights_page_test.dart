import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/app/calendar_date_system_scope.dart';
import 'package:together/domain/insights_demo_fixtures.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/jalali_calendar.dart';
import 'package:together/features/insights/insights_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

void main() {
  final now = DateTime(2026, 12, 1, 15);

  testWidgets('defaults to Month and changes reporting granularity', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    expect(find.byKey(const ValueKey('insights-period-month')), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    final periodCard = find.byKey(
      const ValueKey('insights-reporting-period-heading-row'),
    );
    expect(
      find.descendant(
        of: periodCard,
        matching: find.byKey(
          const ValueKey('insights-period-segmented-control'),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: periodCard,
        matching: find.byKey(
          const ValueKey('insights-period-navigation-capsule'),
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('insights-period-week')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('insights-period-week')), findsOneWidget);
    expect(find.text('Nov 30 – Dec 6'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('Week of Nov 30, 2026'), findsNothing);
    expect(find.text('Nov 30 – Dec 6, 2026'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('consistency calendar follows the selected month navigator', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: [
            InsightActionRecord(
              id: 'consistency-navigation-action',
              occurredAt: now,
              category: InsightsCategory.care,
            ),
          ],
          reminderHistory: const [],
          historyCoverage: InsightsDateRange(
            DateTime(2026, 11, 1),
            DateTime(2026, 12, 1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    final pageScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('insights-page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-card')),
      350,
      scrollable: pageScrollable,
    );
    final range = find.byKey(const ValueKey('insights-consistency-range'));
    expect(range, findsOneWidget);
    final initialRange = tester.widget<Text>(range).data;
    tester.state<ScrollableState>(pageScrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous period'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-card')),
      350,
      scrollable: pageScrollable,
    );
    final previousRange = tester.widget<Text>(range).data;
    expect(previousRange, isNot(initialRange));
    tester.state<ScrollableState>(pageScrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next period'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-card')),
      350,
      scrollable: pageScrollable,
    );
    expect(tester.widget<Text>(range).data, initialRange);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cross-year week label uses abbreviated localized months', (
    tester,
  ) async {
    final newYear = DateTime(2027, 1, 1, 12);
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => newYear,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.tap(find.byKey(const ValueKey('insights-period-week')));
    await tester.pumpAndSettle();
    expect(find.text('Dec 28, 2026 – Jan 3, 2027'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jalali week label uses selected-calendar dates and year', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        CalendarDateSystemScope(
          system: CalendarDateSystem.jalali,
          child: InsightsPage(
            onProfile: _noop,
            bottomPadding: 140,
            clock: () => DateTime(2026, 12, 25, 12),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.tap(find.byKey(const ValueKey('insights-period-week')));
    await tester.pumpAndSettle();
    expect(find.text('30 Azar – 6 Dey'), findsOneWidget);
    expect(find.text('1405'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('previous, next, future disable and current-period reset work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    final currentButton = find.byKey(
      const ValueKey('insights-current-period-button'),
    );
    final headingRow = find.byKey(
      const ValueKey('insights-reporting-period-heading-row'),
    );
    final capsule = find.byKey(
      const ValueKey('insights-period-navigation-capsule'),
    );
    final previous = find.descendant(
      of: find.byTooltip('Previous period'),
      matching: find.byType(InkWell),
    );
    final next = find.descendant(
      of: find.byTooltip('Next period'),
      matching: find.byType(InkWell),
    );
    final semantics = tester.ensureSemantics();
    expect(find.text('Current period'), findsNothing);
    expect(currentButton, findsOneWidget);
    expect(tester.getSize(capsule).width, 96);
    expect(tester.getSize(capsule).height, 32);
    expect(find.byTooltip('Go to current period'), findsNothing);
    expect(tester.getSize(currentButton), const Size(48, 48));
    expect(tester.getSize(previous), const Size(48, 48));
    expect(tester.getSize(next), const Size(48, 48));
    expect(
      find.ancestor(
        of: currentButton,
        matching: find.byWidgetPredicate(
          (widget) => widget is ExcludeSemantics && widget.excluding,
        ),
      ),
      findsWidgets,
    );
    expect(
      find.ancestor(
        of: currentButton,
        matching: find.byWidgetPredicate(
          (widget) => widget is ExcludeFocus && widget.excluding,
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: currentButton,
        matching: find.byWidgetPredicate(
          (widget) => widget is IgnorePointer && widget.ignoring,
        ),
      ),
      findsOneWidget,
    );
    final currentSize = tester.getSize(headingRow);
    expect(tester.widget<InkWell>(next).onTap, isNull);

    await tester.tap(find.byTooltip('Previous period'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Current period'), findsNothing);
    expect(currentButton, findsOneWidget);
    expect(tester.getSize(capsule).width, 144);
    expect(find.bySemanticsLabel('Go to current period'), findsOneWidget);
    expect(
      find.ancestor(
        of: currentButton,
        matching: find.byWidgetPredicate(
          (widget) => widget is ExcludeFocus && widget.excluding,
        ),
      ),
      findsNothing,
    );
    expect(tester.getSize(headingRow), currentSize);
    expect(tester.widget<IconButton>(currentButton).onPressed, isNotNull);

    await tester.tap(find.byTooltip('Next period'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Current period'), findsNothing);
    expect(currentButton, findsOneWidget);
    expect(tester.getSize(capsule).width, 96);
    expect(find.byTooltip('Go to current period'), findsNothing);
    expect(tester.getSize(headingRow), currentSize);
    expect(tester.widget<IconButton>(currentButton).onPressed, isNull);
    await tester.tap(find.byTooltip('Previous period'));
    await tester.pumpAndSettle();
    await tester.tap(currentButton);
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.getSize(headingRow), currentSize);
    await tester.tap(find.byKey(const ValueKey('insights-period-quarter')));
    await tester.pumpAndSettle();
    expect(find.text('Quarter 4, 2026'), findsOneWidget);
    expect(currentButton, findsOneWidget);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('current shortcut expands and collapses with stable arrows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    final capsule = find.byKey(
      const ValueKey('insights-period-navigation-capsule'),
    );
    final heading = find.byKey(
      const ValueKey('insights-reporting-period-heading-row'),
    );
    final previous = find.descendant(
      of: find.byTooltip('Previous period'),
      matching: find.byType(InkWell),
    );
    final next = find.descendant(
      of: find.byTooltip('Next period'),
      matching: find.byType(InkWell),
    );
    final shortcut = find.byKey(
      const ValueKey('insights-current-period-button'),
    );
    final shortcutDivider = find.byKey(
      const ValueKey('insights-shortcut-divider'),
    );
    final initialPrevious = tester.getCenter(previous).dx;
    final initialNext = tester.getCenter(next).dx;
    final initialHeadingHeight = tester.getSize(heading).height;
    expect(tester.getSize(capsule).width, 96);
    expect(tester.getSize(capsule).height, 32);
    expect(tester.getSize(previous), const Size(48, 48));
    expect(tester.getSize(next), const Size(48, 48));
    expect(tester.getRect(previous).overlaps(tester.getRect(next)), isFalse);
    expect(_opacityFor(tester, shortcut), 0);
    expect(_opacityFor(tester, shortcutDivider), 0);

    await tester.tap(previous);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 80));
    final intermediateWidth = tester.getSize(capsule).width;
    expect(intermediateWidth, greaterThan(96));
    expect(intermediateWidth, lessThan(144));
    expect(tester.getCenter(previous).dx, initialPrevious);
    expect(tester.getCenter(next).dx, initialNext);
    expect(tester.getSize(heading).height, initialHeadingHeight);
    expect(_opacityFor(tester, shortcut), greaterThan(0));
    expect(_opacityFor(tester, shortcut), lessThan(1));
    expect(_opacityFor(tester, shortcutDivider), greaterThan(0));
    expect(_opacityFor(tester, shortcutDivider), lessThan(1));
    await tester.pumpAndSettle();
    expect(tester.getSize(capsule).width, 144);
    expect(tester.getSize(capsule).height, 32);
    expect(
      tester.getRect(shortcut).overlaps(tester.getRect(previous)),
      isFalse,
    );
    expect(tester.getRect(previous).overlaps(tester.getRect(next)), isFalse);
    expect(_opacityFor(tester, shortcut), 1);
    expect(_opacityFor(tester, shortcutDivider), 1);

    await tester.tap(shortcut);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pumpAndSettle();
    expect(tester.getSize(capsule).width, 96);
    expect(_opacityFor(tester, shortcut), 0);
    expect(_opacityFor(tester, shortcutDivider), 0);
    expect(tester.getCenter(previous).dx, initialPrevious);
    expect(tester.getCenter(next).dx, initialNext);
    expect(tester.getSize(heading).height, initialHeadingHeight);
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid navigation and reduced motion settle in the right state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    final capsule = find.byKey(
      const ValueKey('insights-period-navigation-capsule'),
    );
    await tester.tap(find.byTooltip('Previous period'));
    await tester.pump();
    expect(tester.getSize(capsule).width, 144);
    await tester.tap(find.byTooltip('Next period'));
    await tester.pump();
    expect(tester.getSize(capsule).width, 96);

    await tester.tap(find.byTooltip('Previous period'));
    await tester.pump();
    expect(tester.getSize(capsule).width, 144);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid in-flight navigation reverses without moving arrows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    final capsule = find.byKey(
      const ValueKey('insights-period-navigation-capsule'),
    );
    final previous = find.descendant(
      of: find.byTooltip('Previous period'),
      matching: find.byType(InkWell),
    );
    final next = find.descendant(
      of: find.byTooltip('Next period'),
      matching: find.byType(InkWell),
    );
    final previousX = tester.getCenter(previous).dx;
    final nextX = tester.getCenter(next).dx;

    await tester.tap(previous);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 48));
    expect(tester.getSize(capsule).width, greaterThan(96));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.getSize(capsule).width, 96);

    await tester.tap(previous);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 48));
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('October 2026'), findsOneWidget);
    expect(tester.getSize(capsule).width, 144);
    expect(tester.getCenter(previous).dx, previousX);
    expect(tester.getCenter(next).dx, nextX);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme shortcut returns to the current reporting period', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    final shortcut = find.byKey(
      const ValueKey('insights-current-period-button'),
    );
    await tester.tap(find.byTooltip('Previous period'));
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('insights-period-navigation-capsule')),
          )
          .width,
      144,
    );
    expect(find.byTooltip('Go to current period'), findsOneWidget);
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('insights-period-navigation-capsule')),
          )
          .width,
      96,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('period title shares a row when measured space allows', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      for (final scale in [1.0, 1.5, 2.0]) {
        for (final brightness in Brightness.values) {
          tester.view.physicalSize = Size(width, 1000);
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('insights-responsive-$width-$scale-$brightness'),
              theme: TogetherTheme.light(),
              darkTheme: TogetherTheme.dark(),
              themeMode: brightness == Brightness.dark
                  ? ThemeMode.dark
                  : ThemeMode.light,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 1000),
                  textScaler: TextScaler.linear(scale),
                ),
                child: InsightsPage(
                  onProfile: _noop,
                  bottomPadding: 140,
                  clock: () => now,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await enterTestApplication(tester);
          final inline = find.byKey(
            const ValueKey('insights-period-heading-inline'),
          );
          final stacked = find.byKey(
            const ValueKey('insights-period-heading-stacked'),
          );
          expect(inline.evaluate().length + stacked.evaluate().length, 1);
          expect(
            find.byKey(const ValueKey('insights-current-period-button')),
            findsOneWidget,
          );
          final button = tester.widget<IconButton>(
            find.byKey(const ValueKey('insights-current-period-button')),
          );
          expect(
            Theme.of(
              tester.element(
                find.byKey(const ValueKey('insights-current-period-button')),
              ),
            ).brightness,
            brightness,
          );
          expect(tester.getSize(find.byWidget(button)), const Size(48, 48));
          final periodTitle = tester.getRect(
            find.byKey(const ValueKey('insights-period-start')),
          );
          final periodLabel = tester.getRect(
            find.byKey(const ValueKey('insights-period-label')),
          );
          final navigationSlot = tester.getRect(
            find.byKey(const ValueKey('insights-period-layout-slot')),
          );
          if (inline.evaluate().isNotEmpty) {
            expect(periodTitle.right, lessThanOrEqualTo(navigationSlot.left));
            expect(periodLabel.center.dy, navigationSlot.center.dy);
          } else {
            expect(
              periodLabel.bottom + TogetherSpacing.x8,
              lessThanOrEqualTo(navigationSlot.top),
            );
          }
          expect(
            tester
                .getSize(
                  find.byKey(
                    const ValueKey('insights-period-navigation-capsule'),
                  ),
                )
                .width,
            96,
          );
          expect(tester.takeException(), isNull);
        }
      }
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Quarter and Year controls select current calendar periods', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.tap(find.byKey(const ValueKey('insights-period-quarter')));
    await tester.pumpAndSettle();
    expect(find.text('Quarter 4, 2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('insights-period-year')));
    await tester.pumpAndSettle();
    expect(find.text('Year 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('summary and category metrics use supplied analytics records', (
    tester,
  ) async {
    final fixture = InsightsDemoFixtures.create(now: now);
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          demoFixture: fixture,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    expect(find.text('Your thoughtfulness'), findsOneWidget);
    expect(find.text('${fixture.report(now: now).totalActions}'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-category-communication')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Communication'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chart selection shows bucket details and resets by period', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final chartNow = DateTime(2026, 12, 18, 12);
    final actions = [
      InsightActionRecord(
        id: 'early',
        occurredAt: DateTime(2026, 12, 2),
        category: InsightsCategory.care,
      ),
      InsightActionRecord(
        id: 'late-a',
        occurredAt: DateTime(2026, 12, 17),
        category: InsightsCategory.care,
      ),
      InsightActionRecord(
        id: 'late-b',
        occurredAt: DateTime(2026, 12, 18),
        category: InsightsCategory.care,
      ),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => chartNow,
          actionHistory: actions,
          reminderHistory: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);

    expect(find.text('Dec 14 – 18, 2026 · 2 actions'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('insights-chart-bucket-0')));
    await tester.pumpAndSettle();
    expect(find.text('Dec 1 – 6, 2026 · 1 action'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous period'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('insights-current-period-button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dec 14 – 18, 2026 · 2 actions'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('insights-period-quarter')));
    await tester.pumpAndSettle();
    expect(find.text('Dec 1 – 18, 2026 · 3 actions'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('year chart scrolls the latest selected month into view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fixture = InsightsDemoFixtures.create(now: now);
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 160,
          clock: () => now,
          demoFixture: fixture,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.tap(find.byKey(const ValueKey('insights-period-year')));
    await tester.pumpAndSettle();

    final viewport = tester.getRect(
      find.byKey(const ValueKey('insights-chart-horizontal-scroll')),
    );
    final latestBucket = tester.getRect(
      find.byKey(const ValueKey('insights-chart-bucket-11')),
    );
    expect(latestBucket.left, greaterThanOrEqualTo(viewport.left));
    expect(latestBucket.right, lessThanOrEqualTo(viewport.right));
    expect(find.text('Dec'), findsOneWidget);
    expect(find.text('December 1, 2026 · 6 actions'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category indicators use total actions including unclassified', (
    tester,
  ) async {
    final actions = [
      for (var index = 0; index < 2; index++)
        InsightActionRecord(
          id: 'care-$index',
          occurredAt: now,
          category: InsightsCategory.care,
        ),
      InsightActionRecord(
        id: 'romance',
        occurredAt: now,
        category: InsightsCategory.romance,
      ),
      InsightActionRecord(
        id: 'romance-2',
        occurredAt: now,
        category: InsightsCategory.romance,
      ),
      InsightActionRecord(id: 'unclassified-1', occurredAt: now),
      InsightActionRecord(id: 'unclassified-2', occurredAt: now),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: actions,
          reminderHistory: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-category-care-share')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('33% of recorded actions'), findsNWidgets(2));
    expect(find.text('0% of recorded actions'), findsWidgets);
    final trackWidth = tester
        .getSize(
          find.byKey(const ValueKey('insights-category-care-share-track')),
        )
        .width;
    final careBarWidth = tester
        .getSize(find.byKey(const ValueKey('insights-category-care-share-bar')))
        .width;
    expect(careBarWidth / trackWidth, closeTo(2 / 6, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('category cards share row height and align indicators', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final actions = [
      InsightActionRecord(
        id: 'one-communication',
        occurredAt: now,
        category: InsightsCategory.communication,
      ),
      InsightActionRecord(
        id: 'two-romance',
        occurredAt: now,
        category: InsightsCategory.romance,
      ),
      InsightActionRecord(
        id: 'another-romance',
        occurredAt: now,
        category: InsightsCategory.romance,
      ),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: actions,
          reminderHistory: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-category-communication-share-track')),
      350,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final communicationCard = tester.getSize(
      find.byKey(const ValueKey('insights-category-communication-card')),
    );
    final romanceCard = tester.getSize(
      find.byKey(const ValueKey('insights-category-romance-card')),
    );
    expect(communicationCard.height, romanceCard.height);
    expect(
      tester
          .getTopLeft(
            find.byKey(
              const ValueKey('insights-category-communication-share-track'),
            ),
          )
          .dy,
      tester
          .getTopLeft(
            find.byKey(const ValueKey('insights-category-romance-share-track')),
          )
          .dy,
    );
    expect(find.text('action'), findsOneWidget);
    expect(find.text('actions'), findsNWidgets(5));
    expect(find.text('Logged actions'), findsNothing);
    expect(find.text('Conversations and check-ins'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('measured zero has an empty chart but unavailable has no chart', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Activity over time'), findsNothing);

    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: const [],
          reminderHistory: const [],
          historyCoverage: InsightsDateRange(
            DateTime(2026, 1, 1),
            DateTime(2026, 12, 1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('No recorded actions in this period.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No recorded actions in this period.'), findsOneWidget);
    expect(find.textContaining('% of recorded actions'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unclassified actions remain visible in the dashboard', (
    tester,
  ) async {
    final action = InsightActionRecord(id: 'unclassified', occurredAt: now);
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: [action],
          reminderHistory: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.text('1 action not yet categorized'),
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('1 action not yet categorized'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable history differs from measured zero activity', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(onProfile: _noop, bottomPadding: 140, clock: () => now),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    expect(find.text('Every little thing counts.'), findsOneWidget);
    expect(find.text('Activity history not yet available.'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: const [],
          reminderHistory: const [],
          historyCoverage: InsightsDateRange(
            DateTime(2026, 1, 1),
            DateTime(2026, 12, 1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    expect(find.text('0'), findsWidgets);
    expect(find.text('Activity history not yet available.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shell preserves selected reporting period after destination switch',
    (tester) async {
      await tester.pumpWidget(
        TogetherApp(
          authenticationPlatform: TestAuthenticationPlatform(),
          onboardingStorage: CompletedTestOnboardingStorage(),
          clock: () => DateTime(2026, 12, 1, 15),
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Insights').last);
      await tester.pumpAndSettle();
      expect(find.text('Thoughtful actions logged'), findsOneWidget);
      expect(find.text('Activity history not yet available.'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('insights-period-week')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Insights').last);
      await tester.pumpAndSettle();
      expect(find.text('Nov 30 – Dec 6'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dark narrow dashboard supports 2x text without overflow', (
    tester,
  ) async {
    final page = InsightsPage(
      onProfile: _noop,
      bottomPadding: 160,
      clock: () => now,
    );
    await tester.pumpWidget(
      _app(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 900),
            textScaler: TextScaler.linear(2),
          ),
          child: page,
        ),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.text('Your thoughtfulness'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<Text>(find.text('Your thoughtfulness')).style?.color,
      TogetherColors.ink,
    );
    await tester.scrollUntilVisible(
      find.text('Communication'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('chart reserves future dates without making them selectable', (
    tester,
  ) async {
    final actions = [
      InsightActionRecord(
        id: 'elapsed',
        occurredAt: DateTime(2026, 12, 1),
        category: InsightsCategory.care,
      ),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => DateTime(2026, 12, 2),
          actionHistory: actions,
          reminderHistory: const [],
          historyCoverage: InsightsDateRange(
            DateTime(2026, 11, 5),
            DateTime(2026, 12, 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    expect(find.text('Dec 1 – 2, 2026 · 1 action'), findsOneWidget);
    final upcoming = find.byKey(const ValueKey('insights-chart-upcoming-1'));
    expect(upcoming, findsOneWidget);
    expect(
      find.descendant(of: upcoming, matching: find.byType(InkWell)),
      findsNothing,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('insights-chart-axis-label-1')),
          )
          .data,
      '7–13',
    );
    expect(find.text('Upcoming dates'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('consistency heatmap uses explicit coverage and day selection', (
    tester,
  ) async {
    final coverage = InsightsDateRange(
      DateTime(2026, 11, 5),
      DateTime(2026, 12, 2),
    );
    final actions = [
      InsightActionRecord(id: 'a', occurredAt: DateTime(2026, 11, 5)),
      InsightActionRecord(id: 'b', occurredAt: DateTime(2026, 12, 1)),
      InsightActionRecord(id: 'c', occurredAt: DateTime(2026, 12, 1, 13)),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => DateTime(2026, 12, 2),
          actionHistory: actions,
          reminderHistory: const [],
          historyCoverage: coverage,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-day-2026-12-01')),
      350,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('insights-consistency-day-2026-12-01')),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 of 28 days'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('insights-consistency-day-2026-12-01')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tuesday, December 1, 2026 · 2 actions'), findsOneWidget);
    final pageScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('insights-page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(pageScrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('insights-period-week')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('insights-period-week')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Wednesday, December 2, 2026 · 0 actions'),
      350,
      scrollable: pageScrollable,
    );
    expect(
      find.text('Wednesday, December 2, 2026 · 0 actions'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('partial coverage does not claim unknown dates were inactive', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => DateTime(2026, 12, 2),
          actionHistory: const [],
          reminderHistory: const [],
          historyCoverage: InsightsDateRange(
            DateTime(2026, 12, 1),
            DateTime(2026, 12, 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-coverage')),
      350,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('0 active days · 2 days covered'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('insights-consistency-day-2026-11-30')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('heatmap uses fixed intensity thresholds and unknown styling', (
    tester,
  ) async {
    final actions = [
      InsightActionRecord(id: 'one', occurredAt: DateTime(2026, 11, 30)),
      InsightActionRecord(id: 'two-a', occurredAt: DateTime(2026, 12, 1)),
      InsightActionRecord(id: 'two-b', occurredAt: DateTime(2026, 12, 1, 13)),
      InsightActionRecord(id: 'three-a', occurredAt: DateTime(2026, 12, 2)),
      InsightActionRecord(id: 'three-b', occurredAt: DateTime(2026, 12, 2, 13)),
      InsightActionRecord(id: 'three-c', occurredAt: DateTime(2026, 12, 2, 18)),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => DateTime(2026, 12, 2),
          actionHistory: actions,
          reminderHistory: const [],
          historyCoverage: InsightsDateRange(
            DateTime(2026, 11, 29),
            DateTime(2026, 12, 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-day-2026-12-02')),
      350,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('insights-consistency-day-2026-12-02')),
    );
    await tester.pumpAndSettle();
    Color fillFor(String date) {
      final cell = find.byKey(ValueKey('insights-consistency-day-$date'));
      final ink = tester.widget<Ink>(
        find.descendant(of: cell, matching: find.byType(Ink)).first,
      );
      return (ink.decoration! as BoxDecoration).color!;
    }

    expect(fillFor('2026-11-29'), const Color(0xFFEBEDE8));
    expect(fillFor('2026-11-30'), const Color(0xFFDCE8D8));
    expect(fillFor('2026-12-01'), const Color(0xFFA8C9AC));
    expect(fillFor('2026-12-02'), const Color(0xFF6C9874));
    expect(tester.takeException(), isNull);
  });

  testWidgets('secondary metrics distinguish known zero from unavailable', (
    tester,
  ) async {
    final actions = [
      InsightActionRecord(
        id: 'suggested',
        occurredAt: now,
        category: InsightsCategory.care,
        origin: InsightActionOrigin.suggested,
      ),
      InsightActionRecord(id: 'unclassified', occurredAt: now, origin: null),
    ];
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 140,
          clock: () => now,
          actionHistory: actions,
          reminderHistory: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-self-initiated-metric')),
      400,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0 of 1 action with known origin'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Not enough information yet.'), findsWidgets);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('insights-self-initiated-bar')))
          .width,
      0,
    );
    expect(
      find.byKey(const ValueKey('insights-reminder-follow-through-bar')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('heatmap and metric cards adapt at 320dp and 2x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fixture = InsightsDemoFixtures.create(now: now);
    await tester.pumpWidget(
      _app(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 1200),
            textScaler: TextScaler.linear(2),
          ),
          child: InsightsPage(
            onProfile: _noop,
            bottomPadding: 180,
            clock: () => now,
            demoFixture: fixture,
          ),
        ),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('insights-consistency-day-2026-12-01')),
      350,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _app(
  Widget child, {
  bool dark = false,
  bool disableAnimations = false,
}) => ProviderScope(
  child: MaterialApp(
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: child,
      ),
    ),
  ),
);

double _opacityFor(WidgetTester tester, Finder descendant) {
  final fade = find
      .ancestor(of: descendant, matching: find.byType(FadeTransition))
      .first;
  return tester.widget<FadeTransition>(fade).opacity.value;
}

void _noop() {}
