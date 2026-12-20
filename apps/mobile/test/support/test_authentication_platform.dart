import 'package:together/security/application_lock.dart';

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
