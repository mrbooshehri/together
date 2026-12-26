import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_page.dart';
import 'package:together/features/care/cycle_calendar_history.dart';
import 'package:together/features/care/cycle_details_page.dart';
import 'package:together/features/care/cycle_settings_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  final today = DateTime(2026, 12, 1);

  CycleSession enabledSession() => CycleSession(
    enabled: true,
    consent: true,
    typicalCycleLength: 30,
    typicalPeriodDuration: 5,
    preparationDays: 3,
    records: [
      CycleRecord(
        id: 'history-1',
        start: DateTime(2026, 10, 2),
        end: DateTime(2026, 10, 6),
        notes: 'Completed fictional record note.',
        createdAt: DateTime(2026, 10, 2),
        updatedAt: DateTime(2026, 10, 6),
      ),
    ],
  );

  Widget detailsApp(CycleSession session, {bool dark = false}) => MaterialApp(
    theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: CycleDetailsPage(
      session: session,
      clock: () => today,
      summary: (_) => Text(
        session.hidden ? 'Cycle information hidden' : 'Visible cycle details',
      ),
      onChange: () {},
    ),
  );

  Widget settingsApp(
    CycleSession session, {
    bool dark = false,
    double scale = 1,
  }) => MaterialApp(
    theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: CycleSettingsPage(session: session, onChange: () {}),
  );

  Widget careApp({CareFixture? fixture, double scale = 1, bool dark = false}) =>
      MaterialApp(
        theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: ProviderScope(child: child!),
        ),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 180,
          clock: () => today,
          fixture:
              fixture ?? const CareFixture(scenario: CareScenario.disabled),
        ),
      );

  testWidgets(
    'Cycle details opens settings with the same session and returns',
    (tester) async {
      final session = enabledSession();
      await tester.pumpWidget(detailsApp(session));
      await tester.tap(find.byTooltip('Cycle settings'));
      await tester.pumpAndSettle();

      final page = tester.widget<CycleSettingsPage>(
        find.byType(CycleSettingsPage),
      );
      expect(identical(page.session, session), isTrue);
      expect(find.text('Cycle settings.'), findsOneWidget);
      expect(find.text('Preparation.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Estimates.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Estimates.'), findsOneWidget);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Cycle details.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('disabled Care action opens settings and hides estimates', (
    tester,
  ) async {
    await tester.pumpWidget(careApp());
    await tester.tap(find.text('Explore cycle tracking'));
    await tester.pumpAndSettle();

    expect(find.text('Cycle settings.'), findsOneWidget);
    expect(find.text('Tracking disabled'), findsOneWidget);
    expect(find.text('Preparation.'), findsNothing);
    expect(find.text('Estimates.'), findsNothing);
    expect(find.textContaining('days'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Care.'), findsOneWidget);
    expect(find.text('Explore cycle tracking'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('consent from Care synchronizes without adding cycle data', (
    tester,
  ) async {
    await tester.pumpWidget(careApp());
    await tester.scrollUntilVisible(
      find.text('Explore cycle tracking'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Explore cycle tracking'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cycle-tracking-switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('She has agreed to cycle tracking.'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Enable tracking'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Everyday care.'), findsOneWidget);
    expect(find.text('Little ways to care.'), findsOneWidget);
    expect(find.text('Cycle details'), findsOneWidget);
    expect(find.textContaining('Estimated next period'), findsNothing);
    expect(find.textContaining('Last recorded'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('estimate changes synchronize back to Care overview', (
    tester,
  ) async {
    await tester.pumpWidget(
      careApp(fixture: CareFixture.example(CareScenario.upcoming, today)),
    );
    await tester.ensureVisible(find.text('Cycle details'));
    await tester.tap(find.text('Cycle details'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cycle settings'));
    await tester.pumpAndSettle();

    final estimatesSwitch = find.byKey(
      const ValueKey('cycle-estimates-switch'),
    );
    await tester.scrollUntilVisible(
      estimatesSwitch,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(estimatesSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(estimatesSwitch).value, isFalse);
    expect(
      tester
          .widget<CycleSettingsPage>(find.byType(CycleSettingsPage))
          .session
          .estimatesEnabled,
      isFalse,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(CarePage), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Cycle overview'), findsOneWidget);
    expect(find.text('Everyday care.'), findsOneWidget);
    expect(find.textContaining('In about'), findsNothing);
    expect(find.textContaining('Estimated next period'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings privacy toggle synchronizes with Cycle details', (
    tester,
  ) async {
    final session = enabledSession();
    await tester.pumpWidget(detailsApp(session));
    await tester.tap(find.byTooltip('Cycle settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hide cycle information'));
    await tester.pumpAndSettle();

    expect(session.hidden, isTrue);
    await tester.scrollUntilVisible(
      find.text('Concealed throughout Care. This is visual privacy only.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Concealed throughout Care. This is visual privacy only.'),
      findsOneWidget,
    );
    expect(find.text('30 days'), findsNothing);
    // The selected preparation-window preference is a setting, not a
    // concealed cycle date or statistic.
    expect(find.text('5 days'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Cycle information hidden'), findsOneWidget);
    expect(find.textContaining('October'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('privacy switch changes the shared visibility preference', (
    tester,
  ) async {
    final session = enabledSession();
    await tester.pumpWidget(settingsApp(session));
    final privacySwitch = find.byKey(const ValueKey('cycle-privacy-switch'));
    await tester.scrollUntilVisible(
      privacySwitch,
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(tester.widget<Switch>(privacySwitch).value, isFalse);
    await tester.tap(privacySwitch);
    await tester.pumpAndSettle();
    expect(session.hidden, isTrue);
    expect(tester.widget<Switch>(privacySwitch).value, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tracking agreement opens its read-only details sheet', (
    tester,
  ) async {
    final session = enabledSession();
    await tester.pumpWidget(settingsApp(session));
    final agreement = find.byKey(const ValueKey('tracking-agreement-details'));
    await tester.scrollUntilVisible(
      agreement,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(agreement);
    await tester.pumpAndSettle();
    await tester.tap(agreement);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('tracking-agreement-sheet-title')),
      findsOneWidget,
    );
    expect(find.text('Agreement confirmed'), findsOneWidget);
    expect(find.textContaining('Cycle tracking is enabled'), findsOneWidget);
    expect(session.consent, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('visible history summary includes an ongoing record', (
    tester,
  ) async {
    final session = CycleSession(
      enabled: true,
      consent: true,
      records: [
        CycleRecord(
          id: 'ongoing',
          start: DateTime(2026, 11, 29),
          createdAt: DateTime(2026, 11, 29),
          updatedAt: today,
        ),
      ],
    );
    await tester.pumpWidget(settingsApp(session));
    await tester.scrollUntilVisible(
      find.text('Recorded periods'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('1 recorded period'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (label, concealed, trackingEnabled) in [
    ('visible while enabled', false, true),
    ('concealed while enabled', true, true),
    ('concealed while disabled', true, false),
  ]) {
    testWidgets('history deletion $label retains unrelated session settings', (
      tester,
    ) async {
      final session = enabledSession()
        ..records.add(
          CycleRecord(
            id: 'ongoing-history',
            start: today.subtract(const Duration(days: 3)),
            notes: 'Ongoing fictional record note.',
            createdAt: today.subtract(const Duration(days: 3)),
            updatedAt: today,
          ),
        )
        ..hidden = concealed
        ..estimatesEnabled = false
        ..preparationDays = 7;
      if (!trackingEnabled) session.withdrawConsent();
      await tester.pumpWidget(settingsApp(session));
      final deleteAction = find.byKey(const ValueKey('delete-cycle-history'));
      await tester.scrollUntilVisible(
        deleteAction,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        find.text('2 recorded periods'),
        concealed || !trackingEnabled ? findsNothing : findsOneWidget,
      );
      await tester.ensureVisible(deleteAction);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
      await tester.pumpAndSettle();
      await tester.tap(deleteAction);
      await tester.pumpAndSettle();
      expect(find.text('Delete cycle history?'), findsOneWidget);
      await tester.tap(find.text('Keep history'));
      await tester.pumpAndSettle();
      expect(session.records, hasLength(2));
      expect(session.records.first.notes, 'Completed fictional record note.');
      expect(session.records.last.end, isNull);
      expect(session.records.last.notes, 'Ongoing fictional record note.');

      await tester.ensureVisible(deleteAction);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
      await tester.pumpAndSettle();
      await tester.tap(deleteAction);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete history'));
      await tester.pumpAndSettle();

      expect(session.records, isEmpty);
      expect(session.hidden, concealed);
      expect(session.enabled, trackingEnabled);
      expect(session.consent, trackingEnabled);
      expect(session.estimatesEnabled, isFalse);
      expect(session.preparationDays, 7);
      expect(
        find.text('No recorded periods'),
        concealed || !trackingEnabled ? findsNothing : findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('protected empty history keeps deletion available', (
    tester,
  ) async {
    for (final (label, concealed) in [
      ('concealed', true),
      ('tracking disabled', false),
    ]) {
      final session = CycleSession(hidden: concealed, estimatesEnabled: false);
      if (!concealed) session.withdrawConsent();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(settingsApp(session));
      final deleteAction = find.byKey(const ValueKey('delete-cycle-history'));
      await tester.scrollUntilVisible(
        deleteAction,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        tester.widget<TextButton>(deleteAction).onPressed,
        isNotNull,
        reason: label,
      );
      await tester.ensureVisible(deleteAction);
      await tester.pumpAndSettle();
      await tester.tap(deleteAction);
      await tester.pumpAndSettle();
      expect(find.text('Delete cycle history?'), findsOneWidget);
      expect(
        find.textContaining('Any recorded period dates and notes'),
        findsOneWidget,
        reason: label,
      );
      await tester.tap(find.text('Keep history'));
      await tester.pumpAndSettle();

      expect(session.records, isEmpty, reason: label);
      expect(session.hidden, concealed, reason: label);
      expect(session.enabled, isFalse, reason: label);
      expect(session.consent, isFalse, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('privacy change from settings updates Care after returning', (
    tester,
  ) async {
    await tester.pumpWidget(
      careApp(fixture: CareFixture.example(CareScenario.upcoming, today)),
    );
    await tester.ensureVisible(find.text('Cycle details'));
    await tester.tap(find.text('Cycle details'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cycle settings'));
    await tester.pumpAndSettle();
    final privacySwitch = find.byKey(const ValueKey('cycle-privacy-switch'));
    await tester.scrollUntilVisible(
      privacySwitch,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(privacySwitch);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();

    expect(find.text('Cycle information hidden'), findsOneWidget);
    expect(find.textContaining('Estimated next period'), findsNothing);
    expect(find.textContaining('Last recorded'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled tracking does not expose retained history counts', (
    tester,
  ) async {
    final session = enabledSession()..disable();
    await tester.pumpWidget(detailsApp(session));
    await tester.tap(find.byTooltip('Cycle settings'));
    await tester.pumpAndSettle();

    expect(find.text('Tracking disabled'), findsOneWidget);
    expect(find.text('1 recorded period'), findsNothing);
    expect(find.text('October 2, 2026'), findsNothing);
    expect(find.text('Preparation.'), findsNothing);
    expect(find.text('Estimates.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preparation window options update the shared range', (
    tester,
  ) async {
    final session = exampleCycleSession(CareScenario.upcoming, today);
    await tester.pumpWidget(settingsApp(session));
    expect(session.preparationDays, 3);
    await tester.scrollUntilVisible(
      find.text('Preparation.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('preparation-option-1')), findsOneWidget);

    for (final (days, highlightedDay, ordinaryDay) in [
      (1, DateTime(2026, 12, 5), DateTime(2026, 12, 4)),
      (3, DateTime(2026, 12, 3), DateTime(2026, 12, 2)),
      (5, DateTime(2026, 12, 1), DateTime(2026, 11, 30)),
      (7, DateTime(2026, 11, 29), DateTime(2026, 11, 28)),
    ]) {
      final option = find.byKey(ValueKey('preparation-option-$days'));
      await tester.scrollUntilVisible(
        option,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(session.preparationDays, days);
      expect(
        cycleDayStatus(session, highlightedDay, today),
        CycleDayStatus.preparation,
      );
      expect(
        cycleDayStatus(session, ordinaryDay, today),
        CycleDayStatus.ordinary,
      );
      expect(
        find.textContaining(
          'Allow $days ${days == 1 ? 'day' : 'days'} to prepare her preferred essentials',
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('estimates toggle preserves recorded history and stats', (
    tester,
  ) async {
    final session = exampleCycleSession(CareScenario.upcoming, today);
    await tester.pumpWidget(settingsApp(session));
    final estimatesSwitch = find.byKey(
      const ValueKey('cycle-estimates-switch'),
    );
    await tester.scrollUntilVisible(
      find.text('Estimates.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(estimatesSwitch, findsOneWidget);

    expect(tester.widget<Switch>(estimatesSwitch).value, isTrue);
    expect(
      tester.widget<Switch>(estimatesSwitch).thumbColor!.resolve({}),
      Colors.white,
    );
    expect(
      tester.widget<Switch>(estimatesSwitch).trackColor!.resolve({
        WidgetState.selected,
      }),
      const Color(0xff83ad8b),
    );
    expect(session.calculations.averageCycleLength, 30);
    expect(session.calculations.averagePeriodDuration, 5);
    expect(
      cycleDayStatus(session, DateTime(2026, 12, 6), today),
      CycleDayStatus.estimated,
    );
    await tester.tap(estimatesSwitch);
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(estimatesSwitch).value, isFalse);
    expect(
      tester.widget<Switch>(estimatesSwitch).trackColor!.resolve({}),
      const Color(0xffbfc5bd),
    );
    expect(session.preparationDays, 3);
    expect(
      find.text(
        'Recorded history remains available. Future estimates and preparation windows are disabled.',
      ),
      findsOneWidget,
    );
    expect(
      cycleDayStatus(session, DateTime(2026, 12, 6), today),
      CycleDayStatus.ordinary,
    );
    expect(
      cycleDayStatus(session, DateTime(2026, 12, 3), today),
      CycleDayStatus.ordinary,
    );
    expect(
      cycleDayStatus(session, session.records.last.start, today),
      CycleDayStatus.recorded,
    );
    expect(session.records, hasLength(3));
    expect(session.calculations.averageCycleLength, 30);
    expect(session.calculations.averagePeriodDuration, 5);

    await tester.tap(estimatesSwitch);
    await tester.pumpAndSettle();
    expect(
      cycleDayStatus(session, DateTime(2026, 12, 6), today),
      CycleDayStatus.estimated,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'preparation selector is visible but disabled with estimates off',
    (tester) async {
      final session = exampleCycleSession(CareScenario.upcoming, today)
        ..estimatesEnabled = false
        ..preparationDays = 7;
      await tester.pumpWidget(settingsApp(session));
      final option = find.byKey(const ValueKey('preparation-option-7'));
      await tester.scrollUntilVisible(
        option,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(option);

      expect(session.preparationDays, 7);
      expect(tester.widget<Semantics>(option).properties.enabled, isFalse);
      expect(
        (tester
                    .widget<Container>(
                      find.byKey(const ValueKey('preparation-selected-7')),
                    )
                    .decoration
                as BoxDecoration)
            .color,
        TogetherTheme.light().colorScheme.surfaceContainerLow,
      );
      expect(
        find.text('Preparation windows require cycle estimates.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'partial averages render independently of legacy typical values',
    (tester) async {
      final session = enabledSession();
      await tester.pumpWidget(settingsApp(session));
      await tester.scrollUntilVisible(
        find.text('Estimates.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Based on recorded history'), findsOneWidget);
      expect(find.text('Average cycle'), findsOneWidget);
      expect(find.text('Average period'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(session.typicalCycleLength, 30);
      expect(session.typicalPeriodDuration, 5);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, scale, dark) in [
    (320.0, 1.0, false),
    (320.0, 2.0, false),
    (390.0, 2.0, false),
    (430.0, 1.5, true),
  ]) {
    testWidgets('settings responsive $width scale=$scale dark=$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = enabledSession();
      await tester.pumpWidget(settingsApp(session, dark: dark, scale: scale));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Estimates.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Cycle estimates'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
