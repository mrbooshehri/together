# Research: Local Reminder Notifications

## Decision: Reuse canonical occurrence reconciliation as the only desired-state source

Existing `planReminderOccurrenceReconciliation` computes additions, reactivations and cancellations from canonical definitions, occasions, durable occurrence records and Cycle eligibility. The existing provider invokes the repository/session command and records delivery state separately from actual delivery. Keep this logic authoritative; add an adapter after the committed reconciliation boundary. Platform state is not a second source of truth.

**Rationale:** Existing code already protects recurring identity, event-relative stages, consent invalidation and transactional occurrence updates. A second schedule model could drift or break accepted lifecycle behavior.

**Alternatives considered:** Reimplement occurrence generation in Android (rejected because it duplicates domain rules); schedule directly from reminder definitions without durable occurrences (rejected because canonical occurrence identities and transaction ordering would be lost).

## Decision: Use a native Android platform boundary with no additional runtime package

The app already uses Flutter MethodChannels in `MainActivity.kt` for Android services. Reuse that boundary and existing SDK APIs; keep a Dart interface injectable for focused tests. Android documents the runtime `POST_NOTIFICATIONS` requirement on API 33 and above and explains that exact alarms require special access on modern targets. This feature does not promise exact delivery and should use inexact one-shot scheduling; it must not request exact-alarm access.

Sources: [Android notification permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission), [Android alarm scheduling](https://developer.android.com/develop/background-work/services/alarms), [AlarmManager reference](https://developer.android.com/reference/android/app/AlarmManager).

**Rationale:** This meets the Android-only scope and constitution rule against new app runtime dependencies. Inexact alarms avoid an unapproved exact-timing permission. Notification posting must still check channel and runtime permission eligibility.

**Alternatives considered:** `flutter_local_notifications` (rejected because it adds a runtime dependency and pulls in broader behavior not required here); exact alarms (rejected because exact delivery is not approved and would require special access).

## Decision: Keep normal-mode notification delivery disabled

The production persistence/security gate remains closed. Normal application startup must not request notification permission, schedule alarms, post notifications or persist unencrypted reminder metadata. A separate permission controller may request `POST_NOTIFICATIONS` only after an explicit user action; that OS permission state does not open the production delivery gate. Synthetic scheduling tests continue to inject a recording scheduler double. The current Android app must not create real notification work as a runtime acceptance shortcut.

**Rationale:** Android notification schedule times and payloads can reveal personal routine. The approved encryption gate forbids persisting personal scheduling metadata in plaintext app preferences. The system’s native alarm/notification services are not a substitute for Together’s canonical encrypted data lifecycle.

## Decision: Request Android permission only from explicit user action

Settings and Reminders expose the current Android notification permission and a user-triggered Enable notifications action. Android's system dialog is requested at most once by Together. Denial or dismissal is reported, and subsequent changes are made through Android notification settings. A local boolean outcome record contains no reminder or personal schedule information; it prevents another prompt and lets Together identify permission revoked after a prior grant. Permission state is queried independently of the closed delivery gate.

Sources: [Android runtime permission guidance](https://developer.android.com/training/permissions/requesting), [Android notification permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission), [App notification settings intent](https://developer.android.com/reference/android/provider/Settings#ACTION_APP_NOTIFICATION_SETTINGS).

## Decision: Lifecycle events cause reconciliation, bounded by the existing security gate

Android clears alarms at reboot. Android recommends rescheduling from canonical state after reboot and reacting to time/zone and relevant permission changes. The implementation must re-read canonical encrypted records and run the existing reconciler when the secure path is available; it must not store reminder dates, titles or times in plaintext to enable boot recovery. With production persistence and normal delivery disabled, no real reboot rescheduling is activated in this deliverable. The implementation test suite must simulate lifecycle signals and verify reconciliation/idempotency through the isolated scheduler double. Actual reboot delivery remains gated.

Sources: [Android alarms guide](https://developer.android.com/develop/background-work/services/alarms), [Android broadcast background limits](https://developer.android.com/develop/background-work/background-tasks/broadcasts).

**Rationale:** It preserves the security gate and acknowledges OS background-execution limits. Runtime acceptance can validate adapter behavior and no-prompt behavior without claiming delivery.

## Decision: Follow Together's approved DST resolution policy

The accepted decisions in `docs/adr/DECISIONS.md` require nonexistent local scheduled times to resolve to the first valid instant and repeated local times to resolve to the earlier instant. The Android adapter uses the occurrence's canonical local date, time and time-zone ID and applies that policy when resolving the alarm instant. An occurrence without a canonical `ReminderSchedulingDecision` is left unscheduled; no notification time is invented.

**Rationale:** Android host-zone date conversion or lenient calendar defaults can silently shift DST gaps/overlaps. The policy has explicit Kotlin tests with fixed IANA-zone transition dates.

**Alternatives considered:** `DateTime` in Dart without a time-zone rules package (rejected because `TimeZoneId` is structural only and does not resolve installed IANA rules); platform default local zone (rejected because it would disregard occurrence provenance).

## Baseline and acceptance boundary

- Baseline commit: `99aca3b`.
- Existing runtime target: Android API 36, `minSdkVersion` 24, `targetSdkVersion` 36; Flutter 3.47.7 / Dart 3.13.5 stable.
- Focused canonical reminder regression checks run from `apps/mobile`: `flutter test test/features/scheduling_data_provider_test.dart test/shell/app_shell_test.dart`. Focused scheduler checks: `flutter test test/features/scheduling/reminder_notification_scheduler_test.dart test/features/scheduling/reminder_notification_reconciliation_test.dart test/features/scheduling/reminder_notification_lifecycle_test.dart test/features/scheduling/reminder_notification_privacy_test.dart`.
- Before implementation, the visible emulator showed Application lock unchecked and the saved Jalali preference. These values were re-read after APK installation; app data was not cleared.
- Normal-mode runtime acceptance is a gated-boundary check: no implicit notification permission prompt, scheduled alarm or notification record. An explicit Settings/Reminders action may show the permission dialog and does not prove or activate actual delivery.
- Lifecycle receiver stores only one nonpersonal reconciliation-needed boolean. Canonical occurrence data remains encrypted/repository-owned. A reboot event can be reconciled when Together starts/resumes; production background delivery remains inactive while the security gate is closed.

## Decision: Keep private notification defaults

Visible notification text must use generic, discreet copy. Sensitive reminder titles, Cycle details, occasion names or relationship context must not be included by default. Android notification channel visibility and device lock-screen settings remain user-controlled; Together does not promise a device setting overrides the user’s Android configuration.

Sources: [Android notification channels](https://developer.android.com/develop/ui/views/notifications/channels), [Notification visibility](https://developer.android.com/develop/ui/views/notifications/build-notification#lockscreenNotification).

## Unresolved / gated evidence

- Actual notification delivery, reboot recovery against encrypted production repositories and physical-device behavior cannot be accepted while normal delivery and production persistence remain disabled. The API 36 emulator did exercise the explicit system permission dialog: the owner selected Allow, Android reports `POST_NOTIFICATIONS` granted, and Together scheduled no alarm or posted reminder because its production gate remains closed.
- Android delivery remains subject to platform batching and background limits; no exact-time guarantee is made.
