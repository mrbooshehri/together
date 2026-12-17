import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar/calendar_components.dart';
import 'package:together/features/calendar/together_period_navigator.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/value_types.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'period navigation geometry, callbacks and colors $brightness',
      (tester) async {
        var previous = 0;
        var next = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: Column(
                children: [
                  TogetherPeriodNavigator(
                    variant: TogetherPeriodSurface.month,
                    previousLabel: 'previous month',
                    nextLabel: 'next month',
                    onPrevious: () => previous++,
                    onNext: () => next++,
                  ),
                  TogetherPeriodNavigator(
                    variant: TogetherPeriodSurface.year,
                    previousLabel: 'previous year',
                    nextLabel: 'next year',
                    onPrevious: () => previous++,
                    onNext: () => next++,
                  ),
                ],
              ),
            ),
          ),
        );
        final month = find.byKey(
          const ValueKey('calendar-month-navigation-pill'),
        );
        final year = find.byKey(
          const ValueKey('calendar-year-navigation-pill'),
        );
        expect(tester.getSize(month), const Size(112, 40));
        expect(tester.getSize(year), const Size(96, 32));
        final arrowCapsule = find.byKey(
          const ValueKey('calendar-month-navigation-arrow-capsule'),
        );
        expect(tester.getSize(arrowCapsule), const Size(96, 32));
        final dividers = find.byKey(
          const ValueKey('period-navigation-divider'),
        );
        expect(dividers, findsNWidgets(2));
        for (final divider in [dividers.first, dividers.last]) {
          expect(tester.getSize(divider), const Size(1, 20));
          final dividerContainer = tester.widget<Container>(divider);
          expect(
            dividerContainer.color,
            brightness == Brightness.dark
                ? TogetherColors.calendarNavDividerDark
                : TogetherColors.calendarNavDividerLight,
          );
          final stack = tester.widget<Stack>(
            find.ancestor(of: divider, matching: find.byType(Stack)).first,
          );
          expect(stack.children.last, isA<IgnorePointer>());
        }
        final monthColor =
            (tester.widget<Container>(month).decoration! as BoxDecoration)
                .color;
        final yearColor =
            (tester.widget<Container>(year).decoration! as BoxDecoration).color;
        expect(monthColor, isNot(yearColor));
        expect(
          monthColor,
          brightness == Brightness.dark
              ? TogetherColors.calendarNavTrackDark
              : TogetherColors.calendarNavTrackLight,
        );
        expect(
          (tester.widget<Container>(arrowCapsule).decoration! as BoxDecoration)
              .color,
          brightness == Brightness.dark
              ? TogetherColors.calendarNavArrowDark
              : TogetherColors.calendarNavArrowLight,
        );
        for (final (label, color) in [
          (
            'previous month',
            brightness == Brightness.dark
                ? TogetherColors.calendarNavIconDark
                : TogetherColors.calendarNavIconLight,
          ),
          (
            'next month',
            brightness == Brightness.dark
                ? TogetherColors.calendarNavIconDark
                : TogetherColors.calendarNavIconLight,
          ),
        ]) {
          expect(
            tester
                .widget<Icon>(
                  find.descendant(
                    of: find.byTooltip(label),
                    matching: find.byType(Icon),
                  ),
                )
                .color,
            color,
          );
        }
        for (final label in [
          'previous month',
          'next month',
          'previous year',
          'next year',
        ]) {
          expect(tester.getSize(find.byTooltip(label)), const Size(48, 48));
          await tester.tap(find.byTooltip(label));
        }
        expect(previous, 2);
        expect(next, 2);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('RTL reverses chevrons, disabled action stays disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: TogetherPeriodNavigator(
              variant: TogetherPeriodSurface.month,
              previousLabel: 'previous',
              nextLabel: 'next',
            ),
          ),
        ),
      ),
    );
    final previous = find.descendant(
      of: find.byTooltip('previous'),
      matching: find.byIcon(Icons.chevron_right),
    );
    expect(previous, findsOneWidget);
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byTooltip('previous'),
              matching: find.byType(InkWell),
            ),
          )
          .onTap,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'sources modal is full width and updates once at scale $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final selected = <String>{
          'Together activities',
          'Personal calendar — Example',
          'Work calendar — Example',
        };
        const sources = [
          'Together activities',
          'Personal calendar — Example',
          'Work calendar — Example',
        ];
        var changes = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: TogetherTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
                padding: const EdgeInsets.only(bottom: 24),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showTogetherModal<void>(
                    context,
                    (_) => StatefulBuilder(
                      builder: (context, update) => CalendarSourcesSheet(
                        sources: sources,
                        isDemo: true,
                        selected: selected,
                        onChanged: (source, value) => update(() {
                          changes++;
                          value
                              ? selected.add(source)
                              : selected.remove(source);
                        }),
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final sheet = find.byType(CalendarSourcesSheet);
        expect(tester.getSize(sheet).width, 320);
        expect(tester.getSize(sheet).height, lessThanOrEqualTo(688));
        if (scale == 1) expect(tester.getSize(sheet).height, lessThan(600));
        expect(find.text('3 of 3 calendars visible'), findsOneWidget);
        await tester.ensureVisible(find.text('Personal calendar — Example'));
        await tester.tap(find.text('Personal calendar — Example'));
        await tester.pumpAndSettle();
        expect(changes, 1);
        expect(find.text('2 of 3 calendars visible'), findsOneWidget);
        await tester.ensureVisible(find.text('Done'));
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('long source lists scroll within the modal limit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final sources = List.generate(25, (i) => 'Example calendar $i');
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTogetherModal<void>(
                context,
                (_) => CalendarSourcesSheet(
                  selected: const {},
                  sources: sources,
                  onChanged: (_, _) {},
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(CalendarSourcesSheet)).height,
      lessThanOrEqualTo(688),
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -1800),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Example calendar 24')).dy,
      lessThan(800),
    );
    expect(find.text('Done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rediscovered calendar requires an explicit review action', (
    tester,
  ) async {
    final source =
        CalendarSourceConfiguration(
          id: UuidV4.parse('00000000-0000-4000-8000-000000000001'),
          providerId: 'android-calendar-provider',
          accountScope: 'local',
          providerCalendarId: '12',
          displayName: 'Personal',
        ).rediscover(
          displayName: 'Personal calendar',
          scopedIdentity: 'android-calendar-provider|local|12',
        );
    CalendarSourceConfiguration? reviewed;

    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: CalendarSourcesSheet(
            sources: const ['Together activities'],
            selected: const {'Together activities'},
            configuredSources: [source],
            onChanged: (_, _) {},
            onReviewConfiguredSource: (value) async {
              reviewed = value;
            },
          ),
        ),
      ),
    );

    expect(find.text('Review before enabling'), findsOneWidget);
    await tester.tap(find.byTooltip('Review calendar source'));
    await tester.pumpAndSettle();
    expect(reviewed, same(source));
    expect(tester.takeException(), isNull);
  });
  testWidgets('dark sources switch changes once and Done dismisses safely', (
    tester,
  ) async {
    final selected = <String>{'Together activities'};
    var changes = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: const EdgeInsets.only(bottom: 30)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTogetherModal<void>(
                context,
                (_) => StatefulBuilder(
                  builder: (context, update) => CalendarSourcesSheet(
                    sources: const [
                      'Together activities',
                      'Personal calendar — Example',
                      'Work calendar — Example',
                    ],
                    isDemo: true,
                    selected: selected,
                    onChanged: (source, value) => update(() {
                      changes++;
                      value ? selected.add(source) : selected.remove(source);
                    }),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 calendars visible'), findsOneWidget);
    expect(
      tester.getBottomRight(find.text('Done')).dy,
      lessThanOrEqualTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio - 30,
      ),
    );
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(changes, 1);
    expect(find.text('0 of 3 calendars visible'), findsOneWidget);
    expect(find.byTooltip('Close'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarSourcesSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
