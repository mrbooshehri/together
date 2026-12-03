# Local setup

Together is an Android-only Flutter application. Install a compatible stable Flutter SDK, Android SDK, Java and Android build tools. From `apps/mobile`: `flutter pub get`, `flutter run`, `flutter test`, `flutter analyze`. Use `flutter pub get --offline` when the registry is unavailable and packages are already cached. Build Android manually with `flutter build apk --debug`; install with `flutter install` on a connected device. The retained iOS scaffold is inactive; no macOS, Xcode, CocoaPods or iOS build is required.

The environment versions recorded here are historical initialization notes and must be rechecked before a build. Android SDK/build-tool compatibility and 16KB native-library behavior are active verification requirements. iOS scaffold settings are not evidence of supported or verified iOS builds.

The generated Android application ID is a provisional development identifier; select a release identifier and signing only in a separate release decision. The retained iOS bundle identifier is inactive scaffold. The default Android platform configuration is scaffolding and must not be assumed to protect production backups.

## Persistent Android development session

Keep the existing `ourpot_api36` emulator visible and connected as `emulator-5554`; do not create another AVD. This workflow requires `tmux`, Flutter, and Android `adb`. From the repository root:

```sh
scripts/flutter-dev start       # Start, or reuse, the Together tmux session
scripts/flutter-dev status
scripts/flutter-dev reload      # Flutter hot reload (r)
scripts/flutter-dev restart     # Flutter hot restart (R)
scripts/flutter-dev logs        # Recent Flutter terminal output
scripts/flutter-dev screenshot /tmp/together.png
scripts/flutter-dev attach      # Detach with Ctrl-b, then d
scripts/flutter-dev stop        # Quit Flutter; leave emulator running
```

The session runs `flutter run -d emulator-5554` from `apps/mobile`. It persists independently of the invoking terminal while the local tmux server and Flutter process remain running, but not across a machine restart or if the process exits. `start` reuses the managed session and refuses to launch a second Together Flutter process found outside it; use that process's own terminal or stop it before creating the managed session. The helper does not start or hide the emulator. `status` indicates session existence, not application health: check `logs` for startup, reload, and runtime errors. Terminal logs can contain a local VM service URL; do not share them indiscriminately.

After each meaningful, valid Dart/UI change, run `scripts/flutter-dev reload` and inspect `scripts/flutter-dev logs`; use `restart` when reload cannot apply a change or initialization must rerun. Restart Flutter and rebuild only when required, such as native changes. The helper sends commands and does not monitor files automatically. Capture screenshots when visual verification is needed, using synthetic content only; the default screenshot location is `/tmp/together-emulator.png`. Do not commit private screenshots or runtime logs.

## Phase 2 application shell

Normal startup uses the shell. For the debug-only showcase, first stop the managed session with `scripts/flutter-dev stop`; then from `apps/mobile` run `flutter run -d emulator-5554 --dart-define=SHOW_DESIGN_SYSTEM=true`. Quit that run before `scripts/flutter-dev start` to restore the normal persistent session. Use `scripts/flutter-dev reload`, `restart`, `logs`, and `screenshot /tmp/together.png` for live development. System/Light/Dark appearance is restored across process restarts; personal session data is not.
