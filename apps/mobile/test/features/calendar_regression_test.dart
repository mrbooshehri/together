import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/features/agenda/agenda_data.dart';
import 'package:together/l10n/app_localizations.dart';

Widget _calendar({
  required double textScale,
  double width = 320,
  void Function(DateTime, AgendaSession?)? onAgenda,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: Size(width, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TogetherTheme.light(),
      home: CalendarPage(
        clock: () => DateTime(2026, 6, 15),
        onProfile: () {},
        bottomPadding: 24,
        onAgenda: onAgenda,
      ),
    ),
  );
}

void main() {
  testWidgets('selecting an empty month date opens its matching Agenda', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    DateTime? openedDate;
    AgendaSession? openedSession;
    await tester.pumpWidget(
      _calendar(
        textScale: 1,
        width: 390,
        onAgenda: (date, session) {
          openedDate = date;
          openedSession = session;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').first);
    await tester.pumpAndSettle();

    expect(DateUtils.isSameDay(openedDate, DateTime(2026, 6, 20)), isTrue);
    expect(openedSession, isNotNull);
    expect(openedSession!.items, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'production Calendar Month mode renders at normal and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(_calendar(textScale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Month mode at $scale');
        expect(find.byType(CalendarPage), findsOneWidget);
        expect(find.text('Month'), findsOneWidget);
        if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
          expect(find.text('Dinner together'), findsNothing);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('production Calendar Year tiles avoid fixed-height overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (width, scale) in [(320.0, 1.0), (390.0, 2.0)]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(_calendar(textScale: scale, width: width));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Month before Year at $scale',
      );
      final year = find.text('Year');
      await tester.scrollUntilVisible(
        year,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(year);
      await tester.pumpAndSettle();
      // Keep the guard strict so fixed-height tile regressions remain visible.
      expect(tester.takeException(), isNull, reason: 'Year mode at $scale');
      expect(find.text('12 months'), findsOneWidget);
      if (const bool.fromEnvironment('SHOW_CALENDAR_DEMO')) {
        expect(find.text('Dinner together'), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
