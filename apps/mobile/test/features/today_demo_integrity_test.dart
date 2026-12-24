import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/features/agenda/agenda_page.dart';
import 'package:together/features/today/today_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/main.dart';

void main() {
  testWidgets('Today agenda action has a clear destination affordance', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      _app(
        TodayPage(
          onProfile: _noop,
          onCalendar: _noop,
          onInsights: _noop,
          onPlanning: _noop,
          onAgenda: (_, _) => opened++,
          bottomPadding: 160,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('View agenda'),
      180,
      scrollable: _todayScrollable(),
    );
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    await tester.tap(find.text('View agenda'));
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today agenda affordance mirrors in RTL layouts', (tester) async {
    await tester.pumpWidget(
      _app(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: TodayPage(
            onProfile: _noop,
            onCalendar: _noop,
            onInsights: _noop,
            onPlanning: _noop,
            bottomPadding: 160,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('View agenda'),
      180,
      scrollable: _todayScrollable(),
    );
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today plans icon uses a readable dark surface foreground', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const TodayPage(
          onProfile: _noop,
          onCalendar: _noop,
          onInsights: _noop,
          onPlanning: _noop,
          bottomPadding: 160,
        ),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-plans')),
      240,
      scrollable: _todayScrollable(),
    );
    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('today-your-plans')),
        matching: find.byIcon(Icons.calendar_month_outlined),
      ),
    );
    expect(icon.color, TogetherTheme.dark().colorScheme.onSurface);
    expect(tester.takeException(), isNull);
  });

  testWidgets('normal Today has an honest empty reminder card', (tester) async {
    if (DemoConfiguration.today) return;
    await tester.pumpWidget(
      _app(
        const TodayPage(
          onProfile: _noop,
          onCalendar: _noop,
          onInsights: _noop,
          onPlanning: _noop,
          bottomPadding: 160,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Nothing urgent.'),
      180,
      scrollable: _todayScrollable(),
    );
    expect(find.text('Nothing urgent.'), findsOneWidget);
    expect(find.byType(TogetherPill), findsNothing);
    expect(
      find.text('Nothing needs your attention right now.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.info_outline), findsNothing);
    expect(find.textContaining('chocolate'), findsNothing);
    expect(find.textContaining('example schedule'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('debug Today explanation identifies fictional information', (
    tester,
  ) async {
    if (!DemoConfiguration.today) return;
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.textContaining('Example information'), findsOneWidget);
    expect(find.textContaining('fictional'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('normal Calendar sources only list the Together source', (
    tester,
  ) async {
    if (DemoConfiguration.calendar) return;
    await tester.pumpWidget(
      _app(CalendarPage(onProfile: _noop, bottomPadding: 160)),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage calendar sources'));
    await tester.pumpAndSettle();

    expect(find.text('Together activities'), findsOneWidget);
    expect(find.text('Personal calendar — Example'), findsNothing);
    expect(find.text('Work calendar — Example'), findsNothing);
    expect(
      find.text(
        'Device calendars are read-only. Choose which calendars appear in Together.',
      ),
      findsOneWidget,
    );
    expect(find.text('1 of 1 calendars visible'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today-only demo opens its corresponding Agenda schedule', (
    tester,
  ) async {
    if (!DemoConfiguration.today || DemoConfiguration.calendar) return;
    await tester.pumpWidget(
      const TogetherApp(
        authenticationPlatform: TestAuthenticationPlatform(),
        onboardingStorage: CompletedTestOnboardingStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    final todayScroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    todayScroll.jumpTo(todayScroll.maxScrollExtent);
    await tester.pumpAndSettle();
    final completeDinner = find.byTooltip('Complete Dinner together');
    await tester.tap(completeDinner);
    await tester.pumpAndSettle();
    expect(find.text('Give her a call'), findsOneWidget);
    expect(find.byTooltip('Mark Dinner together incomplete'), findsOneWidget);
    todayScroll.jumpTo(
      (todayScroll.maxScrollExtent - 160).clamp(0, todayScroll.maxScrollExtent),
    );
    await tester.pumpAndSettle();
    expect(find.text('View agenda'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    await tester.tap(find.text('View agenda'));
    await tester.pumpAndSettle();
    expect(find.byType(AgendaPage), findsOneWidget);
    expect(find.text('3 activities'), findsOneWidget);
    expect(find.text('A little breathing room.'), findsNothing);
    final agendaScroll = tester
        .state<ScrollableState>(
          find
              .byWidgetPredicate(
                (widget) =>
                    widget is Scrollable &&
                    widget.axisDirection == AxisDirection.down,
              )
              .last,
        )
        .position;
    agendaScroll.jumpTo(agendaScroll.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Give her a call'), findsOneWidget);
    expect(find.text('Dinner together'), findsOneWidget);
    expect(find.text('Personal appointment'), findsOneWidget);
    expect(find.text('Work focus block'), findsNothing);
    expect(find.byTooltip('Mark Dinner together incomplete'), findsOneWidget);
    agendaScroll.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Back'));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Mark Dinner together incomplete'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Finder _todayScrollable() => find
    .descendant(
      of: find.byKey(const PageStorageKey('today')),
      matching: find.byType(Scrollable),
    )
    .first;

Widget _app(Widget home, {bool dark = false}) => ProviderScope(
  overrides: [
    onboardingSettingsStorageProvider.overrideWithValue(
      _CompletedOnboardingStorage(),
    ),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: home,
  ),
);

class _CompletedOnboardingStorage implements OnboardingSettingsStorage {
  @override
  Future<bool> readCompleted() async => true;

  @override
  Future<void> writeCompleted(bool completed) async {}
}

void _noop() {}
