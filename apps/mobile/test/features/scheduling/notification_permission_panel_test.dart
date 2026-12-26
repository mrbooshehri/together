import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/scheduling/notification_permission_panel.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';

void main() {
  testWidgets('permission is not requested until the user selects Enable', (
    tester,
  ) async {
    final controller = _FakePermissionController();
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    expect(controller.requestCalls, 0);
    expect(find.text('Enable notifications'), findsOneWidget);
    await tester.tap(find.text('Enable notifications'));
    await tester.pumpAndSettle();

    expect(controller.requestCalls, 1);
    expect(find.textContaining('were not allowed'), findsOneWidget);
    expect(find.text('Open Android settings'), findsOneWidget);
  });

  testWidgets('a denied request routes to settings without repeating prompt', (
    tester,
  ) async {
    final controller = _FakePermissionController(
      requestResult: NotificationPermissionRequestResult.denied,
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Android settings'));
    await tester.pumpAndSettle();

    expect(controller.requestCalls, 1);
    expect(controller.settingsCalls, 1);
    expect(find.textContaining('will not ask again here'), findsOneWidget);
  });

  testWidgets('a dismissed request is reported and not repeated', (
    tester,
  ) async {
    final controller = _FakePermissionController(
      requestResult: NotificationPermissionRequestResult.dismissed,
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable notifications'));
    await tester.pumpAndSettle();

    expect(controller.requestCalls, 1);
    expect(find.textContaining('prompt was dismissed'), findsOneWidget);
    expect(find.text('Open Android settings'), findsOneWidget);
  });

  testWidgets('revoked permission status provides Android settings action', (
    tester,
  ) async {
    final controller = _FakePermissionController(
      initialState: NotificationPermissionState.revoked,
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('turned off in Android settings'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open Android settings'));
    await tester.pumpAndSettle();
    expect(controller.settingsCalls, 1);
    expect(controller.requestCalls, 0);
  });

  testWidgets(
    'compact reminder status separates permission and delivery gate',
    (tester) async {
      final controller = _FakePermissionController(
        initialState: NotificationPermissionState.granted,
      );
      var settingsOpens = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationPermissionControllerProvider.overrideWithValue(
              controller,
            ),
          ],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            home: Scaffold(
              body: NotificationPermissionPanel(
                compact: true,
                onOpenSettings: () => settingsOpens++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reminder delivery'), findsOneWidget);
      expect(
        find.textContaining('Android permission is granted'),
        findsOneWidget,
      );
      expect(find.textContaining('delivery is not active'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(controller.requestCalls, 0);
      expect(settingsOpens, 0);
    },
  );

  testWidgets('conditional compact notice disappears when both gates allow', (
    tester,
  ) async {
    final controller = _FakePermissionController(
      initialState: NotificationPermissionState.granted,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationPermissionControllerProvider.overrideWithValue(
            controller,
          ),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: const Scaffold(
            body: NotificationPermissionPanel(
              compact: true,
              hideWhenDeliveryAvailable: true,
              deliveryGateOpen: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('reminder-delivery-unavailable-notice')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'available delivery leaves no reserved notice spacing and narrow gated notice reflows',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final granted = _FakePermissionController(
        initialState: NotificationPermissionState.granted,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationPermissionControllerProvider.overrideWithValue(granted),
          ],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: const Scaffold(
              body: Column(
                children: [
                  NotificationPermissionPanel(
                    compact: true,
                    hideWhenDeliveryAvailable: true,
                    deliveryGateOpen: true,
                  ),
                  SizedBox(key: ValueKey('after-delivery-notice'), height: 8),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .getTopLeft(find.byKey(const ValueKey('after-delivery-notice')))
            .dy,
        0,
      );
      expect(tester.takeException(), isNull);

      final denied = _FakePermissionController(
        initialState: NotificationPermissionState.denied,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationPermissionControllerProvider.overrideWithValue(denied),
          ],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: NotificationPermissionPanel(
                compact: true,
                hideWhenDeliveryAvailable: true,
                deliveryGateOpen: true,
                onOpenSettings: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('conditional notice routes denied permission to settings', (
    tester,
  ) async {
    final controller = _FakePermissionController(
      initialState: NotificationPermissionState.denied,
    );
    var settingsOpens = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationPermissionControllerProvider.overrideWithValue(
            controller,
          ),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: Scaffold(
            body: NotificationPermissionPanel(
              compact: true,
              hideWhenDeliveryAvailable: true,
              deliveryGateOpen: true,
              onOpenSettings: () => settingsOpens++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reminder delivery is unavailable'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    expect(settingsOpens, 1);
  });

  testWidgets(
    'closed Together gate does not present permission settings as a bypass',
    (tester) async {
      final controller = _FakePermissionController(
        initialState: NotificationPermissionState.denied,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationPermissionControllerProvider.overrideWithValue(
              controller,
            ),
          ],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            home: const Scaffold(
              body: NotificationPermissionPanel(
                compact: true,
                hideWhenDeliveryAvailable: true,
                deliveryGateOpen: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reminder delivery is not active'), findsOneWidget);
      expect(find.textContaining('security gate'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
    },
  );
}

Widget _app(_FakePermissionController controller) => ProviderScope(
  overrides: [
    notificationPermissionControllerProvider.overrideWithValue(controller),
  ],
  child: MaterialApp(
    theme: TogetherTheme.light(),
    home: const Scaffold(body: NotificationPermissionPanel()),
  ),
);

final class _FakePermissionController
    implements NotificationPermissionController {
  _FakePermissionController({
    this.initialState = NotificationPermissionState.notRequested,
    this.requestResult = NotificationPermissionRequestResult.denied,
  });

  NotificationPermissionState initialState;
  final NotificationPermissionRequestResult requestResult;
  int requestCalls = 0;
  int settingsCalls = 0;

  @override
  Future<NotificationPermissionState> state() async => initialState;

  @override
  Future<NotificationPermissionRequestResult> request() async {
    requestCalls++;
    initialState = switch (requestResult) {
      NotificationPermissionRequestResult.granted =>
        NotificationPermissionState.granted,
      NotificationPermissionRequestResult.denied =>
        NotificationPermissionState.denied,
      NotificationPermissionRequestResult.dismissed =>
        NotificationPermissionState.dismissed,
      NotificationPermissionRequestResult.settingsRequired =>
        NotificationPermissionState.denied,
      NotificationPermissionRequestResult.unavailable =>
        NotificationPermissionState.unavailable,
    };
    return requestResult;
  }

  @override
  Future<bool> openSettings() async {
    settingsCalls++;
    return true;
  }
}
