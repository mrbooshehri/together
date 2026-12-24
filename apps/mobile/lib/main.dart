import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "app/app_shell.dart";
import "app/application_state.dart";
import "app/calendar_date_system_scope.dart";
import "app/demo_configuration.dart";
import "design_system/design_system.dart";
import "design_system/showcase/design_system_showcase.dart";
import "l10n/app_localizations.dart";
import "storage/database_providers.dart";
import "storage/sqlcipher_runtime.dart";
import "security/application_lock.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (defaultTargetPlatform == TargetPlatform.android) {
    verifyInstalledSqlCipher();
  }
  runApp(const TogetherApp());
}

/// Production shell; the showcase is available only in debug builds.
class TogetherApp extends StatefulWidget {
  const TogetherApp({
    super.key,
    this.showShowcase = DemoConfiguration.designSystem,
    this.appearanceStorage,
    this.onboardingStorage,
    this.clock,
    this.demoSettings,
    @visibleForTesting this.authenticationPlatform,
  });
  final bool showShowcase;
  final AppearanceSettingsStorage? appearanceStorage;
  final OnboardingSettingsStorage? onboardingStorage;
  final AppClock? clock;
  final DemoSettings? demoSettings;
  @visibleForTesting
  final ApplicationAuthenticationPlatform? authenticationPlatform;
  @override
  State<TogetherApp> createState() => _TogetherAppState();
}

class _TogetherAppState extends State<TogetherApp> {
  @override
  Widget build(BuildContext context) {
    if (kReleaseMode && widget.authenticationPlatform != null) {
      throw StateError(
        'Authentication test overrides are unavailable in release builds.',
      );
    }
    return ProviderScope(
      overrides: [
        if (widget.appearanceStorage != null)
          appearanceSettingsStorageProvider.overrideWithValue(
            widget.appearanceStorage!,
          ),
        if (widget.onboardingStorage != null)
          onboardingSettingsStorageProvider.overrideWithValue(
            widget.onboardingStorage!,
          ),
        if (widget.clock != null)
          appClockProvider.overrideWithValue(widget.clock!),
        if (widget.demoSettings != null)
          demoSettingsProvider.overrideWithValue(widget.demoSettings!),
        if (widget.authenticationPlatform != null)
          applicationAuthenticationPlatformProvider.overrideWithValue(
            widget.authenticationPlatform!,
          ),
      ],
      child: _AppearanceBootstrap(showShowcase: widget.showShowcase),
    );
  }
}

class _AppearanceBootstrap extends ConsumerStatefulWidget {
  const _AppearanceBootstrap({required this.showShowcase});
  final bool showShowcase;

  @override
  ConsumerState<_AppearanceBootstrap> createState() =>
      _AppearanceBootstrapState();
}

class _AppearanceBootstrapState extends ConsumerState<_AppearanceBootstrap> {
  late final Future<void> _restore;

  @override
  void initState() {
    super.initState();
    // Construct the app-scoped lifecycle owner without opening storage. The
    // default persistence gate is closed; feature flows must explicitly invoke it.
    ref.read(databaseLifecycleProvider);
    _restore = _restoreStartupSettings();
  }

  Future<void> _restoreStartupSettings() async {
    await Future.wait([
      ref.read(appearanceControllerProvider.notifier).restore(),
      ref.read(calendarDateSystemProvider.notifier).restore(),
      ref.read(applicationLockProvider.notifier).restoreSettings(),
    ]);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _restore,
    builder: (context, snapshot) =>
        snapshot.connectionState == ConnectionState.done
        ? _TogetherMaterialApp(showShowcase: widget.showShowcase)
        : const ColoredBox(color: TogetherColors.canvas),
  );
}

class _TogetherMaterialApp extends ConsumerWidget {
  const _TogetherMaterialApp({required this.showShowcase});
  final bool showShowcase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appearanceControllerProvider);
    final dateSystem = ref.watch(calendarDateSystemProvider);
    return MaterialApp(
      builder: (context, child) => CalendarDateSystemScope(
        system: dateSystem,
        child: ApplicationLockGate(child: child ?? const SizedBox.shrink()),
      ),
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TogetherTheme.light(),
      darkTheme: TogetherTheme.dark(),
      themeMode: mode,
      home: showShowcase && kDebugMode
          ? Builder(
              builder: (context) => DesignSystemShowcase(
                isDark: Theme.of(context).brightness == Brightness.dark,
                onThemeChanged: (dark) => ref
                    .read(appearanceControllerProvider.notifier)
                    .setMode(dark ? ThemeMode.dark : ThemeMode.light),
              ),
            )
          : const TogetherAppShell(),
    );
  }
}
