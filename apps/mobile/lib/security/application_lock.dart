import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design_system/design_system.dart';

enum AuthenticationResult { success, cancelled, failed, unavailable }

enum ApplicationLockTimeout {
  immediately,
  seconds30,
  minute1,
  minutes5,
  minutes15,
  minutes30;

  Duration get duration => switch (this) {
    immediately => Duration.zero,
    seconds30 => const Duration(seconds: 30),
    minute1 => const Duration(minutes: 1),
    minutes5 => const Duration(minutes: 5),
    minutes15 => const Duration(minutes: 15),
    minutes30 => const Duration(minutes: 30),
  };

  String get label => switch (this) {
    immediately => 'Immediately when leaving the application',
    seconds30 => '30 seconds of inactivity',
    minute1 => '1 minute of inactivity',
    minutes5 => '5 minutes of inactivity',
    minutes15 => '15 minutes of inactivity',
    minutes30 => '30 minutes of inactivity',
  };

  int get storedSeconds => duration.inSeconds;

  static ApplicationLockTimeout fromStoredSeconds(int? seconds) =>
      ApplicationLockTimeout.values.firstWhere(
        (value) => value.storedSeconds == seconds,
        orElse: () => ApplicationLockTimeout.minute1,
      );
}

@immutable
final class ApplicationLockPreferences {
  const ApplicationLockPreferences({
    this.enabled = true,
    this.timeout = ApplicationLockTimeout.minute1,
  });

  final bool enabled;
  final ApplicationLockTimeout timeout;
}

abstract interface class ApplicationLockSettingsStorage {
  Future<ApplicationLockPreferences> read();
  Future<void> write(ApplicationLockPreferences value);
}

final applicationLockSettingsStorageProvider =
    Provider<ApplicationLockSettingsStorage>(
      (ref) => SharedPreferencesApplicationLockSettingsStorage(),
    );

final class SharedPreferencesApplicationLockSettingsStorage
    implements ApplicationLockSettingsStorage {
  static const _enabledKey = 'together.application_lock.enabled';
  static const _timeoutKey = 'together.application_lock.timeout_seconds';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<ApplicationLockPreferences> read() async => ApplicationLockPreferences(
    enabled: await _preferences.getBool(_enabledKey) ?? true,
    timeout: ApplicationLockTimeout.fromStoredSeconds(
      await _preferences.getInt(_timeoutKey),
    ),
  );

  @override
  Future<void> write(ApplicationLockPreferences value) async {
    // Keep the lock enabled if a write is interrupted while changing the
    // timeout or enabling the lock. The disabled value is written last.
    await _preferences.setInt(_timeoutKey, value.timeout.storedSeconds);
    await _preferences.setBool(_enabledKey, value.enabled);
  }
}

abstract interface class ApplicationAuthenticationPlatform {
  Stream<void> get userInteractions;
  Future<bool> get deviceSecure;
  Future<AuthenticationResult> authenticate();
  Future<bool> consumeDeviceLock();
  Future<void> openDeviceSecuritySettings();
}

final applicationAuthenticationPlatformProvider =
    Provider<ApplicationAuthenticationPlatform>(
      (ref) => const AndroidApplicationAuthenticationPlatform(),
    );

final class AndroidApplicationAuthenticationPlatform
    implements ApplicationAuthenticationPlatform {
  const AndroidApplicationAuthenticationPlatform();
  static const _channel = MethodChannel('dev.together.together/app_lock_v1');
  static const _activityChannel = EventChannel(
    'dev.together.together/app_activity_v1',
  );

  @override
  Stream<void> get userInteractions =>
      _activityChannel.receiveBroadcastStream().map<void>((_) {});

  @override
  Future<bool> get deviceSecure async =>
      await _channel.invokeMethod<bool>('isDeviceSecure') ?? false;

  @override
  Future<AuthenticationResult> authenticate() async {
    try {
      final value = await _channel.invokeMethod<String>('authenticate');
      return switch (value) {
        'success' => AuthenticationResult.success,
        'cancelled' => AuthenticationResult.cancelled,
        'failed' => AuthenticationResult.failed,
        _ => AuthenticationResult.unavailable,
      };
    } on PlatformException {
      return AuthenticationResult.unavailable;
    } on MissingPluginException {
      return AuthenticationResult.unavailable;
    }
  }

  @override
  Future<bool> consumeDeviceLock() async {
    try {
      return await _channel.invokeMethod<bool>('consumeDeviceLock') ?? true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> openDeviceSecuritySettings() =>
      _channel.invokeMethod<void>('openSecuritySettings');
}

final applicationLockProvider =
    NotifierProvider<ApplicationLockController, ApplicationLockState>(
      ApplicationLockController.new,
    );

@immutable
final class ApplicationLockState {
  const ApplicationLockState({
    this.locked = true,
    this.concealed = true,
    this.lockEnabled = true,
    this.timeout = ApplicationLockTimeout.minute1,
    this.settingsRestored = false,
    this.message = '',
    this.settingsMessage = '',
    this.busy = false,
  });
  final bool locked;
  final bool concealed;
  final bool lockEnabled;
  final ApplicationLockTimeout timeout;
  final bool settingsRestored;
  final String message;
  final String settingsMessage;
  final bool busy;

  ApplicationLockState copyWith({
    bool? locked,
    bool? concealed,
    bool? lockEnabled,
    ApplicationLockTimeout? timeout,
    bool? settingsRestored,
    String? message,
    String? settingsMessage,
    bool? busy,
  }) => ApplicationLockState(
    locked: locked ?? this.locked,
    concealed: concealed ?? this.concealed,
    lockEnabled: lockEnabled ?? this.lockEnabled,
    timeout: timeout ?? this.timeout,
    settingsRestored: settingsRestored ?? this.settingsRestored,
    message: message ?? this.message,
    settingsMessage: settingsMessage ?? this.settingsMessage,
    busy: busy ?? this.busy,
  );
}

final class ApplicationLockController extends Notifier<ApplicationLockState> {
  Timer? _timer;
  DateTime? _backgroundedAt;
  bool _authenticating = false;
  bool _settingsRestored = false;

  @override
  ApplicationLockState build() {
    ref.onDispose(() => _timer?.cancel());
    return const ApplicationLockState();
  }

  Future<void> restoreSettings() async {
    if (_settingsRestored) return;
    _settingsRestored = true;
    ApplicationLockPreferences preferences = const ApplicationLockPreferences();
    try {
      preferences = await ref
          .read(applicationLockSettingsStorageProvider)
          .read();
    } catch (_) {
      // Missing or unreadable preferences retain the secure defaults.
    }
    state = state.copyWith(
      lockEnabled: preferences.enabled,
      timeout: preferences.timeout,
      locked: preferences.enabled,
      concealed: preferences.enabled,
      settingsRestored: true,
      settingsMessage: '',
    );
  }

  Future<bool> setLockEnabled(bool enabled) async {
    if (enabled == state.lockEnabled) return true;
    state = state.copyWith(busy: true, settingsMessage: '');
    if (!enabled && !await _authenticateForSettings()) return false;
    final next = ApplicationLockPreferences(
      enabled: enabled,
      timeout: state.timeout,
    );
    if (!await _saveSettings(next)) return false;
    _timer?.cancel();
    _backgroundedAt = null;
    state = state.copyWith(
      lockEnabled: enabled,
      locked: enabled ? state.locked : false,
      concealed: false,
      busy: false,
      settingsMessage: '',
    );
    if (enabled && !state.locked) _armInactivityTimer();
    return true;
  }

  Future<bool> setTimeout(ApplicationLockTimeout timeout) async {
    if (timeout == state.timeout) return true;
    state = state.copyWith(busy: true, settingsMessage: '');
    if (!await _authenticateForSettings()) return false;
    final next = ApplicationLockPreferences(
      enabled: state.lockEnabled,
      timeout: timeout,
    );
    if (!await _saveSettings(next)) return false;
    state = state.copyWith(timeout: timeout, busy: false, settingsMessage: '');
    if (state.lockEnabled && !state.locked && !state.concealed) {
      _armInactivityTimer();
    }
    return true;
  }

  Future<bool> _authenticateForSettings() async {
    if (_authenticating) return false;
    _authenticating = true;
    state = state.copyWith(busy: true, settingsMessage: '');
    try {
      final platform = ref.read(applicationAuthenticationPlatformProvider);
      if (!await platform.deviceSecure) {
        state = state.copyWith(
          busy: false,
          settingsMessage:
              'Set up Android device security before changing this setting.',
        );
        return false;
      }
      final result = await platform.authenticate();
      if (result != AuthenticationResult.success) {
        state = state.copyWith(
          busy: false,
          settingsMessage: switch (result) {
            AuthenticationResult.cancelled =>
              'Authentication was cancelled. Your setting was not changed.',
            AuthenticationResult.failed =>
              'Authentication did not succeed. Your setting was not changed.',
            AuthenticationResult.unavailable => 'Android authentication is unavailable. Your setting was not changed.',
            AuthenticationResult.success => '',
          },
        );
        return false;
      }
      return true;
    } catch (_) {
      state = state.copyWith(
        busy: false,
        settingsMessage: 'Android authentication is unavailable. Your setting was not changed.',
      );
      return false;
    } finally {
      _authenticating = false;
    }
  }

  Future<bool> _saveSettings(ApplicationLockPreferences value) async {
    try {
      await ref.read(applicationLockSettingsStorageProvider).write(value);
      return true;
    } catch (_) {
      state = state.copyWith(
        busy: false,
        settingsMessage: 'The setting could not be saved. No change was made.',
      );
      return false;
    }
  }

  Future<void> unlock() async {
    if (_authenticating) return;
    _authenticating = true;
    state = state.copyWith(busy: true, message: '');
    try {
      final platform = ref.read(applicationAuthenticationPlatformProvider);
      if (!await platform.deviceSecure) {
        state = state.copyWith(
          busy: false,
          message: 'Set a screen lock in Android settings to protect Together.',
        );
        return;
      }
      switch (await platform.authenticate()) {
        case AuthenticationResult.success:
          state = state.copyWith(
            locked: false,
            concealed: false,
            busy: false,
            message: '',
          );
          _backgroundedAt = null;
          _armInactivityTimer();
        case AuthenticationResult.cancelled:
          state = state.copyWith(busy: false, message: 'Unlock was cancelled.');
        case AuthenticationResult.failed:
          state = state.copyWith(
            busy: false,
            message: 'Authentication did not succeed. Try again.',
          );
        case AuthenticationResult.unavailable:
          state = state.copyWith(
            busy: false,
            message: 'Android authentication is unavailable. Check your device screen lock and try again.',
          );
      }
    } catch (_) {
      state = state.copyWith(
        busy: false,
        message: 'Authentication is unavailable. Try again.',
      );
    } finally {
      _authenticating = false;
    }
  }

  void lockNow() {
    if (!state.lockEnabled) return;
    _timer?.cancel();
    _backgroundedAt = null;
    state = state.copyWith(
      locked: true,
      concealed: true,
      busy: false,
      message: '',
    );
  }

  void recordActivity() {
    if (!state.lockEnabled || state.locked || state.concealed) return;
    _armInactivityTimer();
  }

  void _armInactivityTimer() {
    _timer?.cancel();
    final timeout = state.timeout.duration;
    if (timeout == Duration.zero) return;
    _timer = Timer(timeout, lockNow);
  }

  void concealForBackground() {
    if (state.concealed) return;
    _backgroundedAt = DateTime.now();
    state = state.copyWith(concealed: true);
    _timer?.cancel();
    if (!state.lockEnabled) return;
    if (state.timeout == ApplicationLockTimeout.immediately) {
      lockNow();
    } else {
      _timer = Timer(state.timeout.duration, lockNow);
    }
  }

  Future<void> resumeFromBackground() async {
    final leftAt = _backgroundedAt;
    if (leftAt == null) return;
    final elapsed = DateTime.now().difference(leftAt);
    final deviceLocked = await ref
        .read(applicationAuthenticationPlatformProvider)
        .consumeDeviceLock();
    if (state.lockEnabled &&
        (elapsed >= state.timeout.duration || deviceLocked)) {
      lockNow();
    } else {
      state = state.copyWith(locked: false, concealed: false);
      _backgroundedAt = null;
      if (state.lockEnabled) _armInactivityTimer();
    }
  }
}

final class ApplicationLockGate extends ConsumerStatefulWidget {
  const ApplicationLockGate({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<ApplicationLockGate> createState() =>
      _ApplicationLockGateState();
}

final class _ApplicationLockGateState extends ConsumerState<ApplicationLockGate>
    with WidgetsBindingObserver {
  StreamSubscription<void>? _userInteractionSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _userInteractionSubscription = ref
        .read(applicationAuthenticationPlatformProvider)
        .userInteractions
        .listen(
          (_) => ref.read(applicationLockProvider.notifier).recordActivity(),
          onError: (Object _) {},
        );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_userInteractionSubscription?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(applicationLockProvider.notifier);
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      controller.concealForBackground();
    } else if (state == AppLifecycleState.resumed) {
      unawaited(controller.resumeFromBackground());
    }
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(applicationLockProvider);
    final blocked = lock.locked || lock.concealed;
    return PopScope(
      canPop: !blocked,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) =>
            ref.read(applicationLockProvider.notifier).recordActivity(),
        onPointerMove: (_) =>
            ref.read(applicationLockProvider.notifier).recordActivity(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              excluding: blocked,
              child: IgnorePointer(ignoring: blocked, child: widget.child),
            ),
            if (lock.locked) _TogetherLockScreen(state: lock),
            if (lock.concealed && !lock.locked)
              const _BackgroundPrivacyScreen(),
          ],
        ),
      ),
    );
  }
}

final class _BackgroundPrivacyScreen extends StatelessWidget {
  const _BackgroundPrivacyScreen();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: TogetherColors.canvas,
    child: Center(
      child: Icon(Icons.favorite_rounded, color: TogetherColors.sage, size: 44),
    ),
  );
}

final class _TogetherLockScreen extends ConsumerWidget {
  const _TogetherLockScreen({required this.state});
  final ApplicationLockState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(TogetherSpacing.x24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 44,
                  color: TogetherColors.sage,
                ),
                const SizedBox(height: TogetherSpacing.x16),
                Text(
                  'Together is locked',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: TogetherSpacing.x8),
                Text(
                  'Unlock with your Android fingerprint or device screen lock to see personal content.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (state.message.isNotEmpty) ...[
                  const SizedBox(height: TogetherSpacing.x16),
                  Text(state.message, textAlign: TextAlign.center),
                ],
                const SizedBox(height: TogetherSpacing.x24),
                TogetherButton(
                  label: state.busy
                      ? 'Waiting for Android…'
                      : 'Unlock Together',
                  onPressed: state.busy
                      ? null
                      : () =>
                            ref.read(applicationLockProvider.notifier).unlock(),
                  loading: state.busy,
                ),
                const SizedBox(height: TogetherSpacing.x12),
                TextButton(
                  onPressed: () => ref
                      .read(applicationAuthenticationPlatformProvider)
                      .openDeviceSecuritySettings(),
                  child: const Text('Set up device security'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
