# Tasks: Authentication Emulator Acceptance

**Input**: [spec.md](./spec.md), [plan.md](./plan.md), [research.md](./research.md), [quickstart.md](./quickstart.md)

## Phase 1: User Story 1 — Verify the selected inactivity timeout (P1)

**Goal**: Obtain only the missing 30-second settings readback and actual elapsed-time lock evidence while preserving app data.

**Independent Test**: The selected value remains 30 seconds after process restart and the app locks within 30–35 seconds after the last interaction.

- [X] T001 [US1] Review the existing SEC-020 and handover evidence and confirm the emulator/app/session state without changing installed data in `docs/development/SECURITY_BACKLOG.md`, `docs/development/HANDOVER.md`, and `apps/mobile/test/security/application_lock_test.dart`.
- [X] T002 [US1] Run the existing focused application lock widget tests in `apps/mobile/test/security/application_lock_test.dart` once and retain the prior results unless a regression appears.
- [X] T003 [US1] On the existing emulator, select 30 seconds, verify it after a data-preserving process restart, measure one real idle-lock trial, confirm Android authentication unlocks afterward, and record the measured idle interval/environment and UI-capture limitation in `docs/development/HANDOVER.md`.

## Phase 2: User Story 2 — Verify concealment without the app lock (P1)

**Goal**: Confirm background concealment remains independent from the optional app lock and existing authentication/privacy protection remains intact.

**Independent Test**: With app lock disabled, backgrounding conceals content; resuming shows content without an auth prompt; lock remains disabled; secure-window protection remains enabled.

- [X] T004 [US2] Use Android authentication to disable the optional lock, verify the disabled state and no app-auth screen on resume, observe the white heart concealment view in Android Recents, then restore lock enabled with 30 seconds selected and record evidence in `docs/development/HANDOVER.md`.
- [X] T005 [US2] Confirm `FLAG_SECURE` remains enabled without disabling it or capturing private content, and preserve existing authentication/cancellation evidence in `apps/mobile/android/app/src/main/kotlin/dev/together/together/MainActivity.kt` and `docs/development/SECURITY_BACKLOG.md`.

## Phase 3: Evidence and closeout

- [X] T006 Record emulator-only acceptance, exact limitations, unchanged persistence/notification gates, and deferred physical-device checks in `docs/development/DEVELOPMENT_PLAN.md`, `docs/development/SECURITY_BACKLOG.md`, `PROGRESS.md`, and `docs/development/HANDOVER.md`.
- [X] T007 Run one bounded Spec Kit convergence assessment against `specs/001-auth-emulator-acceptance/spec.md`, `specs/001-auth-emulator-acceptance/plan.md`, and this `specs/001-auth-emulator-acceptance/tasks.md`; stop after passing emulator acceptance or recording a blocker.

## Dependencies and stopping point

- T001 → T002 → T003 → T004 → T005 → T006 → T007; all runtime tasks are sequential on the same preserved emulator.
- No parallel tasks are appropriate because checks depend on state changed by earlier checks.
- Stop after T007. Do not select or start C2. Keep SEC-020 partial until its physical-device requirements pass.

## Phase 4: Owner-reported persistence regression follow-up

- [X] T008 [US2] Reproduce successful Android-authenticated disablement on the installed `e13b615` app, navigate to Calendar and back to Settings, force-stop/relaunch without clearing app data, confirm no application auth prompt and a disabled switch, confirm the Jalali preference remains selected, inspect `FLAG_SECURE`, run the focused lock suite, and record that no current defect or test-cleanup writer was reproduced. Preserve the owner choice as disabled; do not restore enabled as cleanup.
