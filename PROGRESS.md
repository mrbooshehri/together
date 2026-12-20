# Together development progress

**Last updated:** 2026-12-20 13:31 UTC
**Current deliverable:** SEC-020 optional application lock and configurable timeout.
**Implementation:** Lock defaults enabled when no setting is stored; local preference and timeout choices restore before app content appears. Timeout choices are immediate on leave, 30 seconds, 1, 5, 15, and 30 minutes; one minute is default. Disabling an enabled lock and changing timeout require Android authentication. Initial setup offers an informed toggle. Manual Lock now remains available while enabled. Background concealment and `FLAG_SECURE` remain independent.

**Verification:** PASS — focused application-lock tests for enabling/disabling, persisted preferences across controller reconstruction, cancellation preserving settings, timeout boundaries, immediate background lock, independent background concealment, manual lock and device-lock behavior. PASS — focused Privacy settings and first-run onboarding widget tests. PASS — scoped analyzer and formatting. PASS — debug APK built at `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, installed with `adb install -r`, and launched on API 36 / 16 KB `emulator-5554`; cold launch displayed Android's real `BiometricPrompt` credential fallback. **Android runtime settings changes/restart behavior are not yet verified:** the prompt is waiting for the owner to enter the test credential directly on the emulator.

**Incident:** An initial `flutter install` invocation defaulted to a missing release APK and uninstalled the existing Together package before failing. The prior app-local preferences were cleared. No new test settings had been changed. The built debug APK was then installed successfully with `adb install -r`. Android security settings were not changed; production persistence and notifications remain disabled.

**Blockers / limitations:** Complete actual emulator authentication before testing Privacy toggle, timeout update, cancel behavior and persistence across a process restart. Physical-device requirements remain separate and unverified. No change was made to database encryption, Keystore protection, Cycle consent, backup protection or notification delivery.

**Active subagents:** None.
**Git:** Changes are pending normal commit and fast-forward push from `1255b35`.
