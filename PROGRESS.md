# Together development progress

**Last updated:** 2026-12-21 04:19 UTC
**Current deliverable:** SEC-020 optional application lock and configurable timeout.
**Implementation:** Lock defaults enabled when no setting is stored; local preference and timeout choices restore before app content appears. Choices are immediate on leave, 30 seconds, 1, 5, 15, and 30 minutes; one minute is default. Disabling an enabled lock and changing timeout require Android authentication. Initial setup offers an informed toggle. “Lock now” remains available while enabled. Background concealment and `FLAG_SECURE` remain independent.

**Verification:** PASS — focused application-lock tests (8) for enable/disable, persistence across controller reconstruction, cancellation preserving settings, timeout boundaries, immediate background lock, independent concealment when disabled, manual lock and device-lock behavior. PASS — focused Privacy settings/onboarding widget tests, scoped analysis and formatting. PASS — API 36 / 16 KB emulator: cold launch displayed Android `BiometricPrompt`, successful system credential authentication reached Today; real timeout cancellation left the previous selection unchanged; authenticated change to one minute was read back after actual process force-stop/relaunch; authenticated disable persisted across another process restart and launched without the app-lock screen; re-enable showed the switch checked and Lock now available. A real prompt for 30 seconds was invoked and Together later relocked, but the selected value was not read back at that point, so exact 30-second runtime timing is unverified. Debug APK built and installed at `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.

**Runtime limitations:** Background concealment with the app lock off is covered by focused widget tests; no new Android screenshot capture was made. Physical-device requirements remain separate/unverified. Production persistence and notifications remain disabled. The emulator is currently at Together’s lock screen.

**Incident:** An initial `flutter install` defaulted to a missing release APK and uninstalled the existing Together package before failing. Prior app-local preferences were cleared; no new setting had been changed. The built debug APK was then installed successfully with `adb install -r`. Android security settings were not changed.

**Git:** Implementation and pending/partial runtime evidence checkpoint `acf68ab` is pushed to origin by normal fast-forward. Final runtime documentation closeout is pending.
