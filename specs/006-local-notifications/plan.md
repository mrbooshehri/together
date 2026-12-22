# Implementation Plan: Local Reminder Notifications

**Branch**: `[006-local-notifications]` | **Date**: 2026-12-22 | **Spec**: [spec.md](./spec.md)

## Summary

Connect existing canonical reminder occurrences to an Android local notification scheduler using an internal Dart scheduler contract and an Android platform adapter. Reconciliation remains the source of desired state. Delivery stays behind the existing production persistence/security gate. A separate permission controller may show Android's `POST_NOTIFICATIONS` dialog only after an explicit user action; permission status and settings access remain independent of delivery. D5 also persists message-linked reminder metadata and occurrence state in the existing SQLCipher foundation schema and routes those occurrences through the same scheduler service. No new runtime package, exact-alarm permission, normal-mode delivery, or message sending is introduced.

## Technical Context

**Language/Version**: Dart/Flutter from the checked-in project SDK configuration; Kotlin for the existing Android host

**Primary Dependencies**: Existing Flutter/Riverpod/scheduling repositories and providers; Android SDK `AlarmManager`, `NotificationManager`, notification channels and broadcast receivers; existing Flutter platform-channel support. No new application runtime dependency.

**Storage**: Existing canonical reminder definitions and SQLCipher-backed durable occurrence records remain authoritative. Message reminders use a dedicated encrypted table and occurrence table because their canonical parent is a Personal Message, not a general ReminderDefinition. Platform scheduling state is derived from these records; no personal schedule copy is stored in unencrypted app preferences.

**Testing**: Focused Flutter unit/provider/widget tests with fake clock, scheduler double and permission-controller fake; focused Android host tests where supported by existing Gradle configuration; normal app-mode APK build/install and runtime checks for no implicit permission prompt, the explicit native permission dialog, and closed-gate no-delivery behavior. Existing lock and Gregorian/Jalali values are read back without changing them.

**Target Platform**: Android only; existing project min/target SDK settings are retained.

**Project Type**: Flutter Android application with Kotlin host integration

**Performance Goals**: Reconciliation is bounded by the existing occurrence horizon and scheduling limits; repeated reconciliation is idempotent and does not add duplicate scheduled work.

**Constraints**: Production persistence and normal delivery remain disabled. No implicit permission prompts; an explicit user action may request Android notification permission without opening the delivery gate. Preserve Cycle eligibility and discreet defaults. Do not store personal schedule metadata in plaintext; non-sensitive permission outcome metadata may be stored locally to avoid repeated prompts and report revocation. Do not use exact alarms or claim precise background execution. Preserve application-lock disabled state and saved Gregorian/Jalali preference. No cloud services, app networking, CI, extra runtime package or unrelated refactor.

**Scale/Scope**: One bounded local scheduling horizon using existing reminder definitions/occurrences and current destinations. No notification history, remote scheduling, additional reminder UI, new navigation, or changes to canonical occurrence semantics.

## Constitution Check

- **One deliverable / bounded scope**: PASS — C3 local reminder notifications only; stop before C4.
- **Existing architecture**: PASS — canonical repositories, occurrence records, reconciliation and Settings/Reminders destinations remain owners; native code is an adapter only.
- **Privacy and security**: PASS — security gate remains closed; normal-mode scheduler is inert; explicit permission request is separate and user initiated; no actual notification delivery; Cycle consent/concealment is required input.
- **Runtime and evidence**: PASS — focused tests plus build/install/runtime verification are planned; implementation acceptance is distinct from production activation and actual delivery verification.
- **Dependencies**: PASS — use existing SDK/platform APIs; no added runtime dependency.
- **Data protection**: PASS — do not duplicate reminder content or schedule metadata in plaintext storage; default payload is discreet.

## Research Decisions

See [research.md](./research.md). Platform-specific delivery uses inexact one-shot scheduling where permitted; reboot recovery must be triggered by an Android lifecycle signal and reconciled from canonical state, never from an unencrypted reminder copy. The exact work boundary and any inability to perform background recovery while the security gate is closed are recorded in research.

## Design and Contracts

- [Data model](./data-model.md) maps canonical occurrences to platform work and defines eligibility/idempotency boundaries.
- [Scheduler contract](./contracts/scheduler.md) describes the internal desired-state adapter boundary and disabled normal-mode behavior.
- [Validation guide](./quickstart.md) defines focused synthetic checks, build/install and runtime assertions.

## Project Structure

```text
apps/mobile/lib/features/scheduling/
├── reminder_notification_scheduler.dart       # internal contract and orchestrator (planned)
├── reminder_notification_reconciliation.dart  # occurrence-to-scheduler reconciliation (planned)
└── scheduling_data_providers.dart              # canonical provider integration (existing; minimal change)

apps/mobile/lib/platform/
└── android_reminder_notification_scheduler.dart # platform-channel adapter (planned)

apps/mobile/android/app/src/main/
├── AndroidManifest.xml                          # narrowly scoped permission/receivers if justified
└── kotlin/dev/together/together/
    ├── MainActivity.kt                          # method-channel registration only
    └── notifications/                           # Android scheduler and lifecycle components (planned)

apps/mobile/test/features/scheduling/
└── reminder_notification_reconciliation_test.dart # isolated synthetic scheduler tests (planned)
```

**Structure Decision**: Extend existing scheduling code and Android host boundary. Prefer the already established MethodChannel pattern in `MainActivity.kt`; keep canonical eligibility and desired-state reconciliation in Dart, and keep Android-specific scheduling/cancellation and lifecycle signals in a small native package. Keep the platform port injectable so normal mode and tests cannot accidentally call Android scheduling.

## Risks and Bounded Decisions

- Android alarms are cleared on reboot and exact alarm behavior/permission is unnecessary. The native lifecycle signal must request reconciliation from canonical encrypted state; because production persistence stays closed in this deliverable, background restoration from app data may remain gated. Do not persist reminder times or payloads outside SQLCipher to work around that gate.
- Notification permission can be denied or revoked. The adapter must report ineligible/unavailable and cancel when possible; normal mode never requests permission.
- OS batching and background limits mean notifications are best-effort. No exact delivery guarantee is claimed.
- If a safe lifecycle path cannot be implemented without plaintext schedule storage, a new runtime dependency, or opening the security gate, record that sub-requirement as blocked and stop at the bounded convergence limit rather than weakening a constraint.

## Complexity Tracking

No constitution violations or new app projects/dependencies are proposed.
