# Implementation Plan: Authentication Emulator Acceptance

**Branch**: `feat/stage-3.3-c1-domain-foundations` | **Date**: 2026-12-21 | **Spec**: [spec.md](./spec.md)

## Summary

Complete only the emulator-verifiable remainder of C1 for the already implemented application lock: read back the selected 30-second timeout after a data-preserving process restart, measure the real inactivity lock, and verify background concealment while the lock is off. Reuse existing code and previously passed tests. Change application code only if a directly related defect is reproduced.

## Technical Context

**Language/Version**: Existing Together Flutter/Dart app with Android Kotlin integration; no version or dependency change.
**Primary Dependencies**: Existing app lock controller, Android system authentication, preferences, and managed Flutter session.
**Storage**: Existing non-sensitive application-lock settings only. Do not initialize production personal-data storage.
**Testing**: Existing focused `test/security/application_lock_test.dart`; manual checks on the existing visible API 36 x86_64 / 16 KB Android emulator.
**Target Platform**: Existing Android emulator only for this deliverable.
**Project Type**: Existing Flutter mobile application.
**Performance Goals**: Inactivity lock occurs 30–35 seconds after the last user interaction in a recorded trial.
**Constraints**: Preserve installed app data, emulator configuration, authentication and `FLAG_SECURE`; no uninstall, clear-data, reset, app reinstall, or security-flag bypass. Physical-device authentication, biometric, and Keystore acceptance remains deferred. Persistence and notification delivery stay disabled.
**Scale/Scope**: One installed app, one existing emulator, two missing runtime behaviors and their evidence.

## Constitution Check

- **Pass — scope**: One C1 emulator deliverable; no redesign, unrelated work, or reopening passed requirements.
- **Pass — privacy/security**: Existing Android authentication and secure-window protection remain on. Use only lock settings; no personal data. Do not change production persistence or notification gates.
- **Pass — verification**: Preserve existing test evidence and perform focused emulator checks. Record actual timings and observable state; separate hardware-dependent requirements.
- **Pass — closure**: One bounded assessment and correction attempt per gap; stop after emulator acceptance and documentation. Do not start C2.

## Validation Design

1. Discover the connected emulator dynamically and confirm API level/runtime page size without changing its configuration.
2. Preserve the existing app installation and data. Authenticate through the existing Android prompt, select 30 seconds, and confirm Settings readback.
3. Restart only the app process, not its data or package, re-authenticate, and confirm the 30-second selection remains.
4. With the lock enabled, record the last interaction time and observe the app return to its locked state within 30–35 seconds. Do not send activity while measuring.
5. Authenticate to disable the optional lock. Move the app to background and resume it; verify concealment before resume, no authentication gate after resume, and the disabled state remains. Restore the lock to enabled with 30 seconds selected and leave the app locked if possible.
6. Confirm `FLAG_SECURE` remains present from existing Android source/runtime window flags. Do not capture private content or disable the flag for screenshots.
7. Preserve existing focused widget-test evidence. Run the focused suite once only if needed to establish the current baseline or a behavior is changed.

## Project Structure

```text
specs/001-auth-emulator-acceptance/
├── spec.md
├── plan.md
├── research.md
├── quickstart.md
├── checklists/requirements.md
└── tasks.md

apps/mobile/lib/security/application_lock.dart
apps/mobile/lib/features/space/your_space_page.dart
apps/mobile/android/app/src/main/kotlin/dev/together/together/MainActivity.kt
apps/mobile/test/security/application_lock_test.dart
docs/development/DEVELOPMENT_PLAN.md
docs/development/SECURITY_BACKLOG.md
PROGRESS.md
docs/development/HANDOVER.md
```

**Structure Decision**: This is a verification and evidence deliverable over existing code. No new application module, dependency, data model, API, or test harness is planned.

## Complexity Tracking

No constitution violations or new abstractions.
