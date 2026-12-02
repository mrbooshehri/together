# Local setup

Install a compatible stable Flutter SDK, Android SDK for Android builds, or macOS and Xcode for iOS builds. From `apps/mobile`: `flutter pub get`, `flutter run`, `flutter test`, `flutter analyze`. Use `flutter pub get --offline` when the registry is unavailable and packages are already cached. Build Android manually with `flutter build apk --debug`; install with `flutter install` on a connected device. On macOS, use `flutter build ios --simulator` for an iOS simulator build; configure signing separately for physical devices.

Initialization environment: Ubuntu 26.04.1, Flutter 3.47.7, Dart 3.13.5, Java 17, Android SDK 36.0.0, Android platform 37 and build tools 36.0.0. Flutter doctor detects Linux and Chrome; no Android device was connected. iOS requires macOS/Xcode. Pub.dev returned an authorization failure; cached offline resolution worked. The earlier read-only SDK and Git mount blockers were cleared; Git was initialized without a commit.

The generated Android application ID and iOS bundle ID are provisional development identifiers; select release identifiers and signing only in a separate release decision. The default platform configuration is scaffolding and must not be assumed to protect production backups.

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

Normal startup uses the shell. For the debug-only showcase, first stop the managed session with `scripts/flutter-dev stop`; then from `apps/mobile` run `flutter run -d emulator-5554 --dart-define=SHOW_DESIGN_SYSTEM=true`. Quit that run before `scripts/flutter-dev start` to restore the normal persistent session. Use `scripts/flutter-dev reload`, `restart`, `logs`, and `screenshot /tmp/together.png` for live development. Appearance choices are in-memory and reset on restart.
