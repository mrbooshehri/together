import '../support/test_authentication_platform.dart';

import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:together/app/app_shell.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/app_destinations.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/canonical_care_models.dart'
    show PreferenceAuthor, PreferenceProvenance;
import 'package:together/domain/repository_contracts.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/features/space/your_space_page.dart';
import 'package:together/features/space/settings_pages.dart';
import 'package:together/features/agenda/agenda_page.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/features/scheduling/occasions_page.dart';
import 'package:together/features/scheduling/schedule_page.dart';
import 'package:together/features/care/care_activity_adapter.dart';
import 'package:together/features/care/care_preferences_model.dart';
import 'package:together/features/care/cycle_settings_page.dart';
import "package:together/main.dart";

void scrollToEnd(WidgetTester tester, Finder scrollable) {
  final state = tester.state<ScrollableState>(scrollable);
  state.position.jumpTo(state.position.maxScrollExtent);
}

void main() {
  testWidgets('switching sections does not create Android Back history', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Make the little things count.'), findsOneWidget);
    expect(find.text('The little things add up.'), findsNothing);
  });

  testWidgets('Plans is a primary root destination', (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plans').last);
    await tester.pumpAndSettle();
    expect(find.text('No plans yet.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('floating dock overlays the scroll viewport with end clearance', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    final scrollable = find
        .descendant(
          of: find.byKey(const PageStorageKey('today')),
          matching: find.byType(Scrollable),
        )
        .first;
    final dockRect = tester.getRect(
      find.byKey(const ValueKey('navigation-dock-surface')),
    );
    expect(tester.getRect(scrollable).bottom, greaterThan(dockRect.top));

    scrollToEnd(tester, scrollable);
    await tester.pumpAndSettle();
    final lastContent = find.text('No moments recorded yet.');
    expect(lastContent, findsOneWidget);
    expect(tester.getRect(lastContent).bottom, lessThanOrEqualTo(dockRect.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today opens retained Planning and Back returns to Today', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-plans')),
      160,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('today')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    final todayScroll = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const PageStorageKey('today')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    final todayOffset = todayScroll.pixels;
    await tester.tap(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    expect(find.text('No plans yet.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsOneWidget);

    final application = ProviderScope.containerOf(
      tester.element(find.byType(TogetherAppShell)),
    ).read(applicationSessionsProvider).sessions;
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    expect(find.text('Simple plan'), findsOneWidget);
    expect(find.text('Special plan'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    expect(find.byType(TogetherAppShell), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsOneWidget);
    expect(todayScroll.pixels, todayOffset);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your plans creation is reflected on Today', (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-plans')),
      160,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('today')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('today-your-plans')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('continue-simple-plan')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('simple-plan-name')),
      'Today connected synthetic plan',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('simple-plan-save')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.textContaining('1 saved plans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your Space retains its child route and returns to origin', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(find.text('Calendar.'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    expect(find.text('Your Space'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Saved Ideas'),
      180,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('Saved ideas.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.drag(spaceScroll, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Your Space'), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    expect(find.text('Calendar.'), findsOneWidget);
    expect(
      tester
          .widget<TogetherNavigationDock>(find.byType(TogetherNavigationDock))
          .selected,
      AppDestination.calendar,
    );
  });

  testWidgets("starts on Today and switches destinations", (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    expect(find.text("Make the little things count."), findsOneWidget);
    await tester.tap(find.text("Calendar").last);
    await tester.pumpAndSettle();
    expect(find.text('Calendar.'), findsOneWidget);
    await tester.tap(find.text("Care").last);
    await tester.pumpAndSettle();
    expect(find.text('Care.'), findsOneWidget);
    expect(find.byKey(const ValueKey('care-hub-activities')), findsOneWidget);
    await tester.tap(find.text("Insights").last);
    await tester.pumpAndSettle();
    expect(find.text("Insights."), findsOneWidget);
  });

  testWidgets('Schedule opens Reminders and Back returns to Schedule', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-open-schedule')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('schedule-reminders')));
    await tester.pumpAndSettle();
    expect(find.byType(TogetherNavigationDock), findsNothing);
    expect(find.byTooltip('Quick actions'), findsNothing);
    expect(find.text('Reminders'), findsOneWidget);
    expect(
      find.text('Manage general and message-linked reminders in one place.'),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.byKey(const ValueKey('schedule-occasions')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Schedule exposes Availability and shared Calendar settings', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-open-schedule')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('schedule-availability')));
    await tester.pumpAndSettle();
    expect(find.text('Availability'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('schedule-calendar-sources')));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarSettingsPage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('calendar-date-system-selector')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('settings-calendar-sources')));
    await tester.pumpAndSettle();
    expect(find.text('Calendar sources'), findsNWidgets(2));
    expect(find.byTooltip('Quick actions'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarSettingsPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('empty Insights leaves goal management under Plans', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    final insightsScroll = find
        .descendant(
          of: find.byKey(const ValueKey('insights-page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text(
        'These insights reflect your recorded actions, not the strength of your relationship.',
      ),
      300,
      scrollable: insightsScroll,
    );
    expect(find.text('View goals'), findsNothing);
    expect(find.byKey(const ValueKey('insights-goals-card')), findsNothing);
    await tester.tap(find.text('Plans').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('planning-workspace-goals')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('planning-workspace-goals')));
    await tester.pumpAndSettle();
    expect(find.text('Goals'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsOneWidget);
    expect(find.byType(TogetherNavigationDock).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('goal-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Goals'), findsWidgets);
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    expect(find.text('Make the little things count.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Insights opens the read-only session report and returns', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(TogetherActionRow, 'Reports'),
      220,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('insights-page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(
      find.byKey(const ValueKey('insights-page-scroll')),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TogetherActionRow, 'Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Reports.'), findsOneWidget);
    expect(find.text('0 recorded moments this month'), findsOneWidget);
    expect(
      find.text('No complete activity history is available.'),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const ValueKey('insights-page-scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('Insights.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Calendar reminder collection keeps local creation reachable', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calendar-open-schedule')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('schedule-reminders')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('General reminder'));
    await tester.pumpAndSettle();
    expect(find.text('General reminder'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Synthetic local reminder');
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save reminder'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Save reminder')).bottom, lessThan(480));
    tester.view.resetViewInsets();
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();
    final application = ProviderScope.containerOf(
      tester.element(find.byType(TogetherAppShell)),
    ).read(applicationSessionsProvider).sessions;
    final reminders = await application.scheduling
        .watchReminderDefinitions()
        .first;
    expect(reminders, hasLength(1));
    expect(reminders.single.title, 'Synthetic local reminder');
    expect(find.byTooltip('Quick actions'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('secondary route hides root dock and Back restores it', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();

    expect(find.byType(TogetherNavigationDock), findsOneWidget);
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(find.byType(TogetherNavigationDock), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('calendar-open-schedule')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('schedule-occasions')));
    await tester.pumpAndSettle();
    expect(find.text('No occasions yet.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TogetherNavigationDock), findsOneWidget);
    expect(find.text('Calendar'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Your Space and Settings expose grouped focused workflows', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    expect(find.text('Your Space'), findsOneWidget);
    expect(find.text('Your library'), findsOneWidget);
    expect(find.text('Quick access'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('your-space-about-her')));
    await tester.pumpAndSettle();
    expect(find.byType(AboutHerPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    final returnSpaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('your-space-settings')),
      120,
      scrollable: returnSpaceScroll,
    );
    expect(find.text('Application'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('your-space-settings')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-settings')));
    await tester.pumpAndSettle();
    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsPage),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(find.byKey(const ValueKey('settings-appearance')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-cycle')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-privacy-security')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings-notifications')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('settings-calendar')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-data-management')),
      120,
      scrollable: settingsScroll,
    );
    expect(
      find.byKey(const ValueKey('settings-data-management')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-about-together')),
      120,
      scrollable: settingsScroll,
    );
    expect(
      find.byKey(const ValueKey('settings-about-together')),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-privacy-security')),
      120,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-privacy-security')),
    );
    await tester.tap(find.byKey(const ValueKey('settings-privacy-security')));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacySecuritySettingsPage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-session-storage-status')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings-production-storage-status')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings-mandatory-protection-status')),
      findsOneWidget,
    );
    expect(find.text('Personal content is session-only.'), findsOneWidget);
    expect(find.text('Encrypted production storage is gated.'), findsOneWidget);
    expect(
      find.text('Background and recent-app content protection.'),
      findsOneWidget,
    );
    final privacyScroll = find
        .descendant(
          of: find.byType(PrivacySecuritySettingsPage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('application-lock-toggle')),
      120,
      scrollable: privacyScroll,
    );
    expect(
      find.byKey(const ValueKey('application-lock-toggle')),
      findsOneWidget,
    );
    expect(find.text('1 minute of inactivity'), findsOneWidget);
    tester.state<ScrollableState>(privacyScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    tester.state<ScrollableState>(settingsScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-appearance')));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceSettingsPage), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(AppearanceSettingsPage))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-notifications')),
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-notifications')),
      120,
      scrollable: settingsScroll,
    );
    await tester.tap(find.byKey(const ValueKey('settings-notifications')));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsSettingsPage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-permission-panel')),
      findsOneWidget,
    );
    expect(find.text('Notifications'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-data-management')),
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-data-management')),
      120,
      scrollable: settingsScroll,
    );
    await tester.tap(find.byKey(const ValueKey('settings-data-management')));
    await tester.pumpAndSettle();
    scrollToEnd(tester, find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Encrypted production storage is currently disabled.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings Calendar opens the shared Calendar settings page', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('your-space-settings')),
      120,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('your-space-settings')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-settings')));
    await tester.pumpAndSettle();
    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsPage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-calendar')),
      120,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('settings-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-calendar')));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarSettingsPage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('calendar-date-system-selector')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings-calendar-sources')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('settings-calendar-sources')));
    await tester.pumpAndSettle();
    expect(find.text('Calendar sources'), findsNWidgets(2));
    expect(find.byTooltip('Quick actions'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarSettingsPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byKey(const ValueKey('your-space-settings')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings opens the canonical Cycle settings workspace', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();

    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    scrollToEnd(tester, spaceScroll);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-settings')));
    await tester.pumpAndSettle();

    final cycleSettingsRow = find.byKey(const ValueKey('settings-cycle'));
    await tester.ensureVisible(cycleSettingsRow);
    await tester.tap(cycleSettingsRow);
    await tester.pumpAndSettle();
    expect(find.byType(CycleSettingsPage), findsOneWidget);
    expect(find.text('Cycle settings.'), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(CycleSettingsPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('About her remains reachable as a local Your Space destination', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('your-space-about-her')));
    await tester.pumpAndSettle();
    expect(find.byType(AboutHerPage), findsOneWidget);
    expect(find.text('About her'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Saved Ideas retains local idea creation after shortcut removal',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Saved Ideas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved Ideas'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('idea-add')));
      await tester.pumpAndSettle();

      expect(find.text('What are you thinking?'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('idea-title-field')),
        'A synthetic idea',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('idea-save')));
      await tester.pumpAndSettle();

      final application = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      ).read(applicationSessionsProvider).sessions;
      expect(application.savedIdeas.ideas, hasLength(1));
      expect(application.savedIdeas.ideas.single.title, 'A synthetic idea');
      expect(find.text('Saved ideas.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Message Treasury and Calendar retain local message and occasion creation',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Message Treasury'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Message Treasury'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-add')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('message-add')));
      await tester.pumpAndSettle();
      expect(find.text('Write a message').last, findsOneWidget);
      expect(find.byType(TogetherNavigationDock), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Message Treasury'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Calendar exposes local occasion creation without the dock', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('calendar-open-schedule')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('schedule-occasions')));
    await tester.pumpAndSettle();
    expect(find.text('No occasions yet.'), findsOneWidget);
    expect(find.byType(TogetherNavigationDock), findsNothing);
    await tester.tap(find.byKey(const ValueKey('occasion-add-first')));
    await tester.pumpAndSettle();
    expect(find.text('Add an occasion'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calendar date context reaches occasion creation', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    final application = ProviderScope.containerOf(
      tester.element(find.byType(TogetherAppShell)),
    ).read(applicationSessionsProvider).sessions;
    final selectedDate = DateUtils.dateOnly(
      application.clock().add(const Duration(days: 1)),
    );

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        ValueKey(
          'CellContent-${selectedDate.year}-${selectedDate.month}-${selectedDate.day}',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AgendaPage), findsOneWidget);
    expect(
      DateUtils.dateOnly(
        tester.widget<AgendaPage>(find.byType(AgendaPage)).initialDate,
      ),
      selectedDate,
    );
    expect(
      DateUtils.isSameDay(
        tester.widget<AgendaPage>(find.byType(AgendaPage)).clock!.call(),
        application.clock(),
      ),
      isTrue,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester.state<CalendarPageState>(find.byType(CalendarPage)).selected,
      selectedDate,
    );
    await tester.tap(find.byKey(const ValueKey('calendar-open-schedule')));
    await tester.pumpAndSettle();
    expect(
      DateUtils.dateOnly(
        tester.widget<SchedulePage>(find.byType(SchedulePage)).selectedDate!,
      ),
      selectedDate,
    );
    expect(
      find.text('For ${DateFormat.yMMMMd().format(selectedDate)}'),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('schedule-add-occasion')), findsNothing);
    expect(find.byKey(const ValueKey('schedule-occasions')), findsOneWidget);
    expect(find.text('Occasions'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('schedule-occasions')));
    await tester.pumpAndSettle();
    final occasionsPage = tester.widget<OccasionsPage>(
      find.byType(OccasionsPage),
    );
    expect(DateUtils.dateOnly(occasionsPage.initialDate!), selectedDate);
    await tester.tap(find.byKey(const ValueKey('occasion-add-first')));
    await tester.pumpAndSettle();
    expect(find.text(DateFormat.yMMMMd().format(selectedDate)), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Care activity details opens canonical Reminders and Back preserves activity',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      );
      final application = container.read(applicationSessionsProvider).sessions;
      const activityName = 'Synthetic preparation reminder route';
      const preparationNotes = 'Keep the synthetic notes exactly as written.';
      final now = DateTime(2026, 12, 23);
      final activity = createCareActivityDefinition(
        id: '00000000-0000-4000-8000-000000000910',
        name: activityName,
        category: ActivityCategory.preparation,
        context: CareContext.everydayCare,
        requiresPreparation: true,
        preparationNotes: preparationNotes,
        createdAt: now,
        lastModifiedAt: now,
      );
      expect(application.care.activities.create(activity, now: now), isNull);

      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      final careLibraryEntry = find.byKey(
        const ValueKey('care-hub-activities'),
      );
      await tester.tap(careLibraryEntry);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const PageStorageKey<String>('care-workspace')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text(activityName),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey<String>('care-workspace')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text(activityName));
      await tester.pumpAndSettle();
      await tester.tap(find.text(activityName));
      await tester.pumpAndSettle();

      expect(find.text(preparationNotes), findsWidgets);
      expect(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('activity-detail-open-reminders')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reminders'), findsOneWidget);
      expect(
        find.text('Manage general and message-linked reminders in one place.'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('No reminders yet.'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No reminders yet.'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const PageStorageKey<String>('care-workspace')),
        findsOneWidget,
      );
      expect(find.text(activityName), findsOneWidget);
      final recovered = application.care.activities.activities.single;
      expect(recovered.id, activity.id);
      expect(recovered.preparationNotes, preparationNotes);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Your Space opens the shared general activity library', (
    tester,
  ) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Activity Library'),
      180,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(find.text('Activity Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity Library'));
    await tester.pumpAndSettle();
    expect(find.text('Activity library.'), findsOneWidget);
    expect(find.text('Little ways to make her feel loved.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'About her contextual preference reaches activity details through both app routes',
    (tester) async {
      await tester.pumpWidget(_returningUserApp());
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TogetherAppShell)),
      );
      final application = container.read(applicationSessionsProvider).sessions;
      const activityName = 'Offer synthetic chamomile tea';
      final now = DateTime(2026, 12, 22);
      final activity = createCareActivityDefinition(
        id: '00000000-0000-4000-8000-000000000101',
        name: activityName,
        context: CareContext.everydayCare,
        createdAt: now,
        lastModifiedAt: now,
      );
      expect(application.care.activities.create(activity, now: now), isNull);

      await tester.tap(find.byTooltip('Profile and settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('your-space-about-her')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Likes & dislikes'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('about-her-add-first')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('about-her-title')),
        'Synthetic chamomile preference',
      );
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is DropdownButtonFormField<PreferenceContext>,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Everyday care').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('about-her-save')));
      await tester.pumpAndSettle();

      final preference = application.care.preferences.single;
      expect(preference.title, 'Synthetic chamomile preference');
      expect(preference.canonicalCategoryCode?.value, 'about.likes');
      expect(preference.contexts, {PreferenceContext.everyday});
      expect(preference.authoredBy, PreferenceAuthor.user);
      expect(preference.provenance, PreferenceProvenance.explicit);
      expect(find.byKey(const ValueKey('about-her-add-first')), findsNothing);
      expect(
        find.byKey(const ValueKey('about-her-add-detail')),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      final spaceScroll = find
          .descendant(
            of: find.byType(YourSpacePage),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Activity Library'),
        180,
        scrollable: spaceScroll,
      );
      await tester.tap(find.text('Activity Library'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(activityName),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(
                const PageStorageKey<String>('care-activities-library'),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text(activityName));
      await tester.pumpAndSettle();
      await tester.tap(find.text(activityName));
      await tester.pumpAndSettle();
      expect(
        find.text('Your recorded preferences for this context'),
        findsOneWidget,
      );
      expect(find.text('like: Synthetic chamomile preference'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('activity-details-close')));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      final careLibraryEntry = find.byKey(
        const ValueKey('care-hub-activities'),
      );
      await tester.tap(careLibraryEntry);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(activityName),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey<String>('care-workspace')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text(activityName));
      await tester.pumpAndSettle();
      await tester.tap(find.text(activityName));
      await tester.pumpAndSettle();
      expect(
        find.text('Your recorded preferences for this context'),
        findsOneWidget,
      );
      expect(find.text('like: Synthetic chamomile preference'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Your Space opens the Saved Ideas collection', (tester) async {
    await tester.pumpWidget(_returningUserApp());
    await tester.pumpAndSettle();
    await enterTestApplication(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    final spaceScroll = find
        .descendant(
          of: find.byType(YourSpacePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Saved Ideas'),
      180,
      scrollable: spaceScroll,
    );
    await tester.ensureVisible(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('Saved ideas.'), findsOneWidget);
    expect(find.text('A few thoughts to come back to.'), findsOneWidget);
    expect(find.text('No ideas saved yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile appearance spacing adapts and remains theme-aware', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Widget app() => ProviderScope(
      overrides: [
        appearanceSettingsStorageProvider.overrideWithValue(
          _TestAppearanceStorage(),
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: TogetherTheme.light(),
          darkTheme: TogetherTheme.dark(),
          themeMode: ref.watch(appearanceControllerProvider),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: TextButton(
                  onPressed: () => showTogetherModal<void>(
                    context,
                    (_) => const ProfileSheet(),
                  ),
                  child: const Text('Open profile'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();
    final appearanceHeading = find.text('Appearance');
    final appearanceControl = find.byType(TogetherSegmentedControl<ThemeMode>);
    final settingsRow = find.ancestor(
      of: find.text('Settings & privacy'),
      matching: find.byType(ListTile),
    );
    await tester.ensureVisible(appearanceHeading);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(appearanceHeading).dy -
          tester.getBottomLeft(settingsRow.first).dy,
      24,
    );
    expect(
      tester.getTopLeft(appearanceControl).dy -
          tester.getBottomLeft(appearanceHeading).dy,
      12,
    );
    final scroll = find
        .ancestor(
          of: appearanceHeading,
          matching: find.byType(SingleChildScrollView),
        )
        .first;
    expect(
      tester
          .widget<SingleChildScrollView>(scroll)
          .padding!
          .resolve(Directionality.of(tester.element(appearanceHeading)))
          .bottom,
      16,
    );
    expect(
      Theme.of(tester.element(appearanceHeading)).brightness,
      Brightness.light,
    );

    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(appearanceHeading)).brightness,
      Brightness.dark,
    );
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _TestAppearanceStorage implements AppearanceSettingsStorage {
  @override
  Future<String?> readAppearance() async => null;

  @override
  Future<void> writeAppearance(String value) async {}
}

Widget _returningUserApp() => TogetherApp(
  authenticationPlatform: TestAuthenticationPlatform(),
  onboardingStorage: _CompletedOnboardingStorage(),
);

class _CompletedOnboardingStorage implements OnboardingSettingsStorage {
  @override
  Future<bool> readCompleted() async => true;

  @override
  Future<void> writeCompleted(bool completed) async {}
}
