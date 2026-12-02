import "package:flutter/foundation.dart";
import "package:flutter/material.dart";

import "app/app_shell.dart";
import "app/demo_configuration.dart";
import "design_system/design_system.dart";
import "design_system/showcase/design_system_showcase.dart";
import "l10n/app_localizations.dart";

void main() => runApp(const TogetherApp());

/// Production shell; the showcase is available only in debug builds.
class TogetherApp extends StatefulWidget {
  const TogetherApp({
    super.key,
    this.showShowcase = DemoConfiguration.designSystem,
  });
  final bool showShowcase;
  @override
  State<TogetherApp> createState() => _TogetherAppState();
}

class _TogetherAppState extends State<TogetherApp> {
  final appearance = ValueNotifier<ThemeMode>(ThemeMode.system);
  @override
  void dispose() {
    appearance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: appearance,
    builder: (context, mode, _) => MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TogetherTheme.light(),
      darkTheme: TogetherTheme.dark(),
      themeMode: mode,
      home: widget.showShowcase && kDebugMode
          ? Builder(
              builder: (context) => DesignSystemShowcase(
                isDark: Theme.of(context).brightness == Brightness.dark,
                onThemeChanged: (dark) =>
                    appearance.value = dark ? ThemeMode.dark : ThemeMode.light,
              ),
            )
          : TogetherAppShell(appearance: appearance),
    ),
  );
}
