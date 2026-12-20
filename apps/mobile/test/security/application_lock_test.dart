import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/security/application_lock.dart';

void main() {
  testWidgets('cold launch protects content until genuine platform success', (
    tester,
  ) async {
    final platform = _FakePlatform();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          applicationAuthenticationPlatformProvider.overrideWithValue(platform),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: ApplicationLockGate(child: Text('private content')),
        ),
      ),
    );

    expect(find.text('Together is locked'), findsOneWidget);
    expect(_blockedPrivateContent, findsOneWidget);
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(platform.authenticationCalls, 1);
    expect(find.text('private content'), findsOneWidget);
  });

  testWidgets('cancellation remains locked and manual lock restores barrier', (
    tester,
  ) async {
    final platform = _FakePlatform()..result = AuthenticationResult.cancelled;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          applicationAuthenticationPlatformProvider.overrideWithValue(platform),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: ApplicationLockGate(child: Text('private content')),
        ),
      ),
    );

    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(find.text('Unlock was cancelled.'), findsOneWidget);
    expect(_blockedPrivateContent, findsOneWidget);

    platform.result = AuthenticationResult.failed;
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(
      find.text('Authentication did not succeed. Try again.'),
      findsOneWidget,
    );
    expect(_blockedPrivateContent, findsOneWidget);

    platform.result = AuthenticationResult.success;
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(find.text('private content'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('private content')),
    );
    container.read(applicationLockProvider.notifier).lockNow();
    await tester.pump();
    expect(_blockedPrivateContent, findsOneWidget);
    expect(find.text('Together is locked'), findsOneWidget);
  });

  testWidgets('missing Android screen lock never opens content', (
    tester,
  ) async {
    final platform = _FakePlatform()..secure = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          applicationAuthenticationPlatformProvider.overrideWithValue(platform),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: ApplicationLockGate(child: Text('private content')),
        ),
      ),
    );
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(
      find.text('Set a screen lock in Android settings to protect Together.'),
      findsOneWidget,
    );
    expect(_blockedPrivateContent, findsOneWidget);
    expect(platform.authenticationCalls, 0);
  });

  test(
    'lock settings persist and protected changes require Android auth',
    () async {
      final storage = _FakeSettingsStorage();
      final platform = _FakePlatform();
      final container = ProviderContainer(
        overrides: [
          applicationLockSettingsStorageProvider.overrideWithValue(storage),
          applicationAuthenticationPlatformProvider.overrideWithValue(platform),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(applicationLockProvider.notifier);
      await controller.restoreSettings();
      expect(container.read(applicationLockProvider).lockEnabled, isTrue);
      expect(
        container.read(applicationLockProvider).timeout,
        ApplicationLockTimeout.minute1,
      );

      platform.result = AuthenticationResult.cancelled;
      expect(
        await controller.setTimeout(ApplicationLockTimeout.minutes5),
        isFalse,
      );
      expect(
        container.read(applicationLockProvider).timeout,
        ApplicationLockTimeout.minute1,
      );
      expect(storage.value.timeout, ApplicationLockTimeout.minute1);

      platform.result = AuthenticationResult.success;
      expect(
        await controller.setTimeout(ApplicationLockTimeout.minutes5),
        isTrue,
      );
      platform.result = AuthenticationResult.cancelled;
      expect(await controller.setLockEnabled(false), isFalse);
      expect(container.read(applicationLockProvider).lockEnabled, isTrue);
      expect(storage.value.enabled, isTrue);

      platform.result = AuthenticationResult.success;
      expect(await controller.setLockEnabled(false), isTrue);
      expect(container.read(applicationLockProvider).lockEnabled, isFalse);
      expect(storage.value.enabled, isFalse);

      final restarted = ProviderContainer(
        overrides: [
          applicationLockSettingsStorageProvider.overrideWithValue(storage),
          applicationAuthenticationPlatformProvider.overrideWithValue(platform),
        ],
      );
      addTearDown(restarted.dispose);
      await restarted.read(applicationLockProvider.notifier).restoreSettings();
      expect(restarted.read(applicationLockProvider).lockEnabled, isFalse);
      expect(
        restarted.read(applicationLockProvider).timeout,
        ApplicationLockTimeout.minutes5,
      );
      expect(
        await restarted
            .read(applicationLockProvider.notifier)
            .setLockEnabled(true),
        isTrue,
      );
      expect(restarted.read(applicationLockProvider).lockEnabled, isTrue);
      expect(storage.value.enabled, isTrue);
    },
  );

  testWidgets('disabled app lock still conceals content in background', (
    tester,
  ) async {
    final storage = _FakeSettingsStorage()
      ..value = const ApplicationLockPreferences(enabled: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          applicationLockSettingsStorageProvider.overrideWithValue(storage),
          applicationAuthenticationPlatformProvider.overrideWithValue(
            _FakePlatform(),
          ),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: ApplicationLockGate(child: Text('private content')),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ApplicationLockGate)),
    );
    await container.read(applicationLockProvider.notifier).restoreSettings();
    await tester.pump();
    expect(find.text('private content'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('private content'), findsOneWidget);
    expect(_blockedPrivateContent, findsOneWidget);
    expect(find.text('Together is locked'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('private content'), findsOneWidget);
    expect(_blockedPrivateContent, findsNothing);
  });

  testWidgets('background conceals immediately and device lock requires auth', (
    tester,
  ) async {
    final platform = _FakePlatform();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          applicationAuthenticationPlatformProvider.overrideWithValue(platform),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          home: ApplicationLockGate(child: Text('private content')),
        ),
      ),
    );
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    expect(find.text('private content'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('Together is locked'), findsNothing);
    expect(_blockedPrivateContent, findsOneWidget);

    platform.deviceLocked = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(find.text('Together is locked'), findsOneWidget);
    expect(find.text('private content'), findsOneWidget);
    expect(_blockedPrivateContent, findsOneWidget);
  });

  testWidgets(
    'inactivity timeout locks after 60 seconds and interaction resets it',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            applicationAuthenticationPlatformProvider.overrideWithValue(
              _FakePlatform(),
            ),
          ],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            home: ApplicationLockGate(child: Text('private content')),
          ),
        ),
      );
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 59));
      expect(find.text('Together is locked'), findsNothing);
      await tester.tap(find.text('private content'));
      await tester.pump(const Duration(seconds: 59));
      expect(find.text('Together is locked'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Together is locked'), findsOneWidget);
    },
  );

  testWidgets(
    'configurable inactivity timeouts and immediate background lock',
    (tester) async {
      final platform = _FakePlatform();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            applicationLockSettingsStorageProvider.overrideWithValue(
              _FakeSettingsStorage(),
            ),
            applicationAuthenticationPlatformProvider.overrideWithValue(
              platform,
            ),
          ],
          child: MaterialApp(
            theme: TogetherTheme.light(),
            home: ApplicationLockGate(child: Text('private content')),
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ApplicationLockGate)),
      );
      final controller = container.read(applicationLockProvider.notifier);

      for (final timeout in [
        ApplicationLockTimeout.seconds30,
        ApplicationLockTimeout.minute1,
        ApplicationLockTimeout.minutes5,
        ApplicationLockTimeout.minutes15,
        ApplicationLockTimeout.minutes30,
      ]) {
        expect(await controller.setTimeout(timeout), isTrue);
        await controller.unlock();
        await tester.pumpAndSettle();
        final duration = timeout.duration;
        await tester.pump(duration - const Duration(seconds: 1));
        expect(find.text('Together is locked'), findsNothing);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Together is locked'), findsOneWidget);
      }

      expect(
        await controller.setTimeout(ApplicationLockTimeout.immediately),
        isTrue,
      );
      await controller.unlock();
      await tester.pumpAndSettle();
      expect(find.text('Together is locked'), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('Together is locked'), findsOneWidget);
    },
  );
}

final _blockedPrivateContent = find.ancestor(
  of: find.text('private content'),
  matching: find.byWidgetPredicate(
    (widget) => widget is IgnorePointer && widget.ignoring,
  ),
);

final class _FakePlatform implements ApplicationAuthenticationPlatform {
  bool secure = true;
  bool deviceLocked = false;
  AuthenticationResult result = AuthenticationResult.success;
  int authenticationCalls = 0;

  @override
  Stream<void> get userInteractions => const Stream<void>.empty();

  @override
  Future<bool> get deviceSecure async => secure;

  @override
  Future<AuthenticationResult> authenticate() async {
    authenticationCalls++;
    return result;
  }

  @override
  Future<bool> consumeDeviceLock() async {
    final result = deviceLocked;
    deviceLocked = false;
    return result;
  }

  @override
  Future<void> openDeviceSecuritySettings() async {}
}

final class _FakeSettingsStorage implements ApplicationLockSettingsStorage {
  ApplicationLockPreferences value = const ApplicationLockPreferences();

  @override
  Future<ApplicationLockPreferences> read() async => value;

  @override
  Future<void> write(ApplicationLockPreferences value) async {
    this.value = value;
  }
}
