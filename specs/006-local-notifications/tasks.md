# Tasks: Local Reminder Notifications

**Input**: Design documents in `specs/006-local-notifications/`.

**Prerequisites**: `spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/scheduler.md`, `quickstart.md`.

**Tests**: Use isolated synthetic data, fake time, recording scheduler doubles and permission-controller fakes. The normal Together identity never invokes real notification posting. Actual posting is allowed only from the separate debug test identity described in the final phase, after the owner grants its independent Android permission.

## Phase 1: Setup

**Purpose**: Establish focused test and build baseline without changing user state.

- [X] T001 Record focused existing reminder reconciliation test commands and current Android target/min SDK in `specs/006-local-notifications/research.md`.
- [X] T002 Confirm normal app mode keeps notification scheduling disabled and preserve application lock/Jalali settings on the existing emulator; record baseline in `specs/006-local-notifications/quickstart.md`.

## Phase 2: Foundational scheduler boundary

**Purpose**: Define a testable adapter whose closed-gate behavior cannot perform real Android work.

- [X] T003 Add the injectable scheduler request/result and no-prompt platform contract in `apps/mobile/lib/features/scheduling/reminder_notification_scheduler.dart`.
- [X] T004 Add a recording fake and focused contract tests for stable identity, idempotent replacement/cancel, errors and closed-gate no-op behavior in `apps/mobile/test/features/scheduling/reminder_notification_scheduler_test.dart`.

## Phase 3: User Story 1 - Reconcile reminder changes (Priority: P1)

**Goal**: Keep scheduled work aligned with committed canonical occurrences after reminder changes.

**Independent Test**: Synthetic repository results and fake clock produce exactly the desired notification identifiers; repeated reconciliation is stable and obsolete work is canceled without touching unrelated items.

- [X] T005 [US1] Add failing tests for eligible occurrences, three repeated reconciliations, edits, deletion, enable/disable, recurrence/occasion changes and unrelated IDs in `apps/mobile/test/features/scheduling/reminder_notification_reconciliation_test.dart`.
- [X] T006 [US1] Implement a bounded occurrence-to-scheduler reconciliation service using existing canonical definitions, committed occurrence results and Cycle eligibility in `apps/mobile/lib/features/scheduling/reminder_notification_reconciliation.dart`.
- [X] T007 [US1] Persist stable notification ID and scheduled/cancelled/failed delivery transitions through existing scheduling commands and repository contracts in `apps/mobile/lib/features/scheduling/scheduling_sessions.dart` and `apps/mobile/lib/features/scheduling/scheduling_data_providers.dart`.
- [X] T008 [US1] Add the Android inexact one-shot schedule/cancel adapter with generic private payload, channel eligibility and closed production-gate handling in `apps/mobile/android/app/src/main/kotlin/dev/together/together/notifications/AndroidReminderNotificationScheduler.kt`.
- [X] T009 [US1] Register the internal notification method channel without changing unrelated Android host behavior in `apps/mobile/android/app/src/main/kotlin/dev/together/together/MainActivity.kt`.
- [X] T010 [US1] Verify synthetic tests for duplicate prevention, cancellation, failure results, generic payload and canonical-state consistency in `apps/mobile/test/features/scheduling/reminder_notification_reconciliation_test.dart`.

## Phase 4: User Story 2 - Reconcile recurrence and lifecycle changes (Priority: P1)

**Goal**: Recompute eligible work after startup, recurrence horizon, reboot/time-zone signals and permission changes without relying on stale platform state.

**Independent Test**: Simulated lifecycle events and permission states trigger the same bounded canonical reconciliation using fake time, with no duplicate or unrelated schedule changes.

- [X] T011 [US2] Add failing fake-lifecycle tests for app start/resume, reboot, time-zone change, permission grant/denial/revocation and scheduling limits in `apps/mobile/test/features/scheduling/reminder_notification_lifecycle_test.dart`; add local-time gap/overlap tests in `apps/mobile/android/app/src/test/kotlin/dev/together/together/notifications/LocalReminderTimeResolverTest.kt`.
- [X] T012 [US2] Implement lifecycle-driven reconciliation requests and permission-state checks without prompting or persisting personal schedule data outside encrypted canonical storage in `apps/mobile/lib/features/scheduling/reminder_notification_reconciliation.dart` and `apps/mobile/android/app/src/main/kotlin/dev/together/together/notifications/ReminderNotificationLifecycleReceiver.kt`.
- [X] T013 [US2] Add only the manifest declarations required for the gated Android lifecycle adapter in `apps/mobile/android/app/src/main/AndroidManifest.xml`; verify the closed normal-mode gate cannot schedule alarms or post notifications.
- [X] T014 [US2] Verify recurrence, restart/reboot simulation, time-zone changes, permission changes and fail-closed behavior with the recording scheduler in `apps/mobile/test/features/scheduling/reminder_notification_lifecycle_test.dart`.

## Phase 5: User Story 3 - Preserve privacy and gate behavior (Priority: P1)

**Goal**: Keep discreet defaults, Cycle consent/concealment rules and normal-mode delivery disabled.

**Independent Test**: Synthetic Cycle states and notification requests prove ineligible work stays canceled/unscheduled, visible payloads are generic, and normal mode produces neither permission prompt nor real notification.

- [X] T015 [US3] Add Cycle consent, concealment, withdrawal and generic-payload tests in `apps/mobile/test/features/scheduling/reminder_notification_privacy_test.dart`.
- [X] T016 [US3] Integrate current Cycle eligibility and security-gate checks at the canonical reconciliation boundary in `apps/mobile/lib/features/scheduling/reminder_notification_reconciliation.dart`.
- [X] T017 [US3] Verify focused privacy tests and Settings/Reminders status copy accurately states that normal delivery remains disabled in `apps/mobile/test/features/scheduling/reminder_notification_privacy_test.dart` and `apps/mobile/test/shell/app_shell_test.dart`.

## Phase 6: Verification and closeout

**Purpose**: Verify the deliverable at the accepted gated boundary and record remaining activation evidence.

- [X] T018 Build and install `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk` through the managed workflow without clearing app data; verify Settings and Reminders, no implicit permission prompt or delivery, application lock still disabled, Jalali preference retained, and no runtime errors on the visible emulator.
- [X] T019 Update `docs/development/DEVELOPMENT_PLAN.md`, `PROGRESS.md`, `docs/development/HANDOVER.md`, and `docs/product/ROADMAP.md` with implementation evidence, runtime evidence, and separate production activation/delivery gates.
- [X] T020 Run bounded Spec Kit convergence against `specs/006-local-notifications/spec.md`, `plan.md`, and `tasks.md`; append only evidenced in-scope gaps, allow one correction attempt, and stop after accepted or blocked status.

## Dependencies and stopping point

- T003–T004 establish the fakeable platform boundary before any story work.
- User Stories 1–3 are sequential because they share one scheduler and gate boundary; each remains independently testable with the recording scheduler.
- T018 depends on completion of focused story checks; T019 and T020 close out only this C3 deliverable.
- Production activation, actual notification delivery, and any feature beyond C3 are outside this stopping point.

## Phase 7: Explicit Android notification permission

**Purpose**: Let the user manage Android notification permission without changing the production delivery gate.

- [X] T021 Add a permission controller contract and focused tests proving status reads do not request permission, explicit requests are one-shot, and the delivery-gate wrapper remains unchanged.
- [X] T022 Implement native `POST_NOTIFICATIONS` request/result handling, dismissed/denied/granted/revoked status, and Android notification-settings navigation using the existing MethodChannel.
- [X] T023 Replace the Settings Notifications placeholder and add the same permission status/action to Reminders; refresh status after returning from Android settings and state clearly that permission does not activate gated delivery.
- [X] T024 Verify denial/dismissal feedback, no second prompt after a recorded refusal, Android settings action, revoked-state feedback, and no scheduler activation with the production gate closed using isolated controller/UI tests.
- [X] T025 Build and install through the existing managed session without clearing app data; verify the native permission dialog appears only after explicit user action, record the owner-selected result, confirm OS permission state, and verify no reminder alarm or notification is created while the production gate remains closed.

T021–T024 extend C3's explicit user action path only. Permission-state collection and requests are independent from production persistence and notification-delivery gates.

## Phase 8: Isolated synthetic Android delivery

**Purpose**: Verify the shared Android scheduler end to end using only a separately identified debug app and synthetic encrypted records.

- [X] T026 Add the `syntheticNotificationTest` Android flavor and an interactive harness that uses the existing SQLCipher synthetic key vault, reminder repository, reconciliation service, scheduler, and permission controller in `apps/mobile/android/app/build.gradle.kts`, `apps/mobile/android/app/src/syntheticNotificationTest/AndroidManifest.xml`, and `apps/mobile/integration_test/notifications/synthetic_notification_harness.dart`.
- [X] T027 Build/install the distinct test package on the existing emulator; have the owner grant its notification permission; verify generic actual delivery, edited request replacement, restart reconciliation without duplicates, and cancelled/deleted reminders do not deliver using `apps/mobile/integration_test/notifications/synthetic_notification_harness.dart` and the focused Android quickstart.
- [X] T028 Remove all test alarms, visible test notifications, and synthetic encrypted records; independently review that production package, preferences, permissions, and delivery gate remain unchanged, recording evidence in `specs/006-local-notifications/quickstart.md`.
- [X] T029 Complete the C3 acceptance record for isolated synthetic delivery while preserving the separately gated production activation and unrelated Calendar, holiday and external blockers in `docs/development/DEVELOPMENT_PLAN.md`.

T026–T029 apply only to the separate `dev.together.together.syntheticnotificationtest` debug identity. They do not open the production database or notification-delivery gates and do not alter the normal Together application identity.

## Phase 9: D5 message-linked reminder persistence and scheduling

**Purpose**: Connect approved Message Treasury reminders to encrypted persistence and the existing shared occurrence/scheduler path without changing authored-message behavior or production gates.

- [X] T030 Add schema v15 tables and migration for encrypted message reminder metadata and occurrence state, with canonical Personal Message foreign-key cascade and no duplicated authored content.
- [X] T031 Route persistent Message Details/editor and Message Treasury lifecycle commands through the message reminder repository; preserve session behavior, occasion suspension, sent completion, archive choice, cancellation and deletion semantics.
- [X] T032 Project eligible message reminders to the existing `ReminderOccurrence` domain and shared notification reconciler, preserving stable IDs and cancelling obsolete work before message deletion.
- [X] T033 Extend the isolated synthetic test app to create/edit/restart/reconcile/cancel/delete a message-linked reminder with synthetic encrypted data and actual generic Android notification delivery; verify the v14→v15 migration and repeated-reconciliation idempotence without running the Flutter integration runner on the owner emulator.
- [X] T034 Run focused validation and independent review, record actual evidence and remaining gates, and stop at this D5 deliverable.

T030–T034 remain within D5. They do not activate normal production persistence or delivery, start D6, change owner settings, send authored messages, or revisit accepted C2/C3 evidence.
