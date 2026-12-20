import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';

enum AuthenticationResult { success, cancelled, failed, unavailable }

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
    this.message = '',
    this.busy = false,
  });
  final bool locked;
  final bool concealed;
  final String message;
  final bool busy;

  ApplicationLockState copyWith({
    bool? locked,
    bool? concealed,
    String? message,
    bool? busy,
  }) => ApplicationLockState(
    locked: locked ?? this.locked,
    concealed: concealed ?? this.concealed,
    message: message ?? this.message,
    busy: busy ?? this.busy,
  );
}

final class ApplicationLockController extends Notifier<ApplicationLockState> {
  Timer? _timer;
  DateTime? _backgroundedAt;
  bool _authenticating = false;

  @override
  ApplicationLockState build() {
    ref.onDispose(() => _timer?.cancel());
    return const ApplicationLockState();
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
          state = const ApplicationLockState(locked: false, concealed: false);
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
    _timer?.cancel();
    _backgroundedAt = null;
    state = const ApplicationLockState();
  }

  void recordActivity() {
    if (state.locked || state.concealed) return;
    _armInactivityTimer();
  }

  void _armInactivityTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 60), lockNow);
  }

  void concealForBackground() {
    if (state.locked || state.concealed) return;
    _backgroundedAt = DateTime.now();
    state = state.copyWith(concealed: true);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 60), lockNow);
  }

  Future<void> resumeFromBackground() async {
    final leftAt = _backgroundedAt;
    if (state.locked || leftAt == null) return;
    final elapsed = DateTime.now().difference(leftAt);
    final deviceLocked = await ref
        .read(applicationAuthenticationPlatformProvider)
        .consumeDeviceLock();
    if (elapsed >= const Duration(seconds: 60) || deviceLocked) {
      lockNow();
    } else {
      state = state.copyWith(concealed: false);
      _backgroundedAt = null;
      _armInactivityTimer();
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
            if (blocked) _TogetherLockScreen(state: lock),
          ],
        ),
      ),
    );
  }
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
