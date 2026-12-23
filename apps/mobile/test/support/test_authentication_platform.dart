import 'package:together/security/application_lock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';

/// Synthetic platform response used only by widget tests that need to inspect
/// application pages behind the production lock gate.
final class TestAuthenticationPlatform
    implements ApplicationAuthenticationPlatform {
  const TestAuthenticationPlatform();

  @override
  Stream<void> get userInteractions => const Stream<void>.empty();

  @override
  Future<bool> get deviceSecure async => true;

  @override
  Future<AuthenticationResult> authenticate() async =>
      AuthenticationResult.success;

  @override
  Future<bool> consumeDeviceLock() async => false;

  @override
  Future<void> openDeviceSecuritySettings() async {}
}

final class CompletedTestOnboardingStorage
    implements OnboardingSettingsStorage {
  const CompletedTestOnboardingStorage();

  @override
  Future<bool> readCompleted() async => true;

  @override
  Future<void> writeCompleted(bool completed) async {}
}

/// Unlocks the production gate when a fixture mounts [TogetherApp]. Standalone
/// page fixtures intentionally do not own the application lock and need no
/// synthetic authentication interaction.
Future<void> enterTestApplication(WidgetTester tester) async {
  final unlockButton = find.text('Unlock Together');
  if (unlockButton.evaluate().isNotEmpty) {
    await tester.ensureVisible(unlockButton);
    await tester.tap(unlockButton);
    await tester.pump(const Duration(milliseconds: 500));
  }
}
