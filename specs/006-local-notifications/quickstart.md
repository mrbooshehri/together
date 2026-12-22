# Validation Quickstart

## Prerequisites

- Existing Flutter/Android toolchain and the already running visible API 36 emulator.
- Keep Together installed with its data. Do not clear storage, uninstall, reset the emulator, or change the owner’s app-lock choice.
- Use only synthetic reminder/occasion/Cycle records. Keep production persistence and normal notification delivery disabled.

## Recorded baseline

At implementation start, `emulator-5554` was the visible API 36 device; the installed app showed Application lock unchecked and the 30-second timeout, and the saved calendar system was Jalali. After the updated APK was installed by the managed Flutter workflow, the app opened without an application-lock screen, Settings still showed the lock unchecked and the 30-second timeout, and Calendar still showed Jalali selected. No app data was cleared.

## Focused scheduler checks

From `apps/mobile` run the feature’s focused scheduler/reconciliation unit and widget tests. Expected results:

1. Reconcile synthetic eligible occurrences into a recording scheduler and observe exactly one stable request per occurrence.
2. Repeat reconciliation three times and verify identical desired scheduler state.
3. Edit, disable, delete or change recurrence/occasion date and verify obsolete IDs are canceled while unrelated IDs remain.
4. Simulate process start, reboot, time-zone change, permission grant/denial/revocation and scheduling failure with fake clock/state. Verify reconciliation and no duplicate work.
5. Simulate Cycle consent absent/withdrawn and concealment enabled; dependent work remains unscheduled/canceled and payloads contain only generic text.
6. With the production gate closed, verify the normal app adapter returns disabled and never invokes the native scheduler. Permission-state reads must not request permission.

Use the test names created by the implementation tasks; do not broaden to unrelated repository suites. Unit/widget tests use a permission-controller fake and never invoke the Android system dialog or post notifications.

## Android build and runtime check

1. Build the debug APK using the managed development workflow and install it with the existing data-preserving path on the current emulator.
2. Before any explicit action, confirm no notification permission prompt appears and no real notification is scheduled or delivered.
3. Open Settings → Notifications or Reminders → Enable notifications. Verify the genuine Android permission dialog. The owner chooses Allow or Don't allow; Together reports the resulting state and must not schedule/deliver notifications because the security gate remains closed.
4. If refused or dismissed, confirm a subsequent page refresh offers Android notification settings instead of requesting the dialog again. Revoke a granted permission only when the owner elects to do so in Android settings; verify revoked-state feedback on return.
5. Confirm application lock remains off and the previously selected Jalali calendar remains selected after relaunch.
6. Inspect managed Flutter logs for runtime exceptions and confirm the emulator remains visible.

## Isolated synthetic Android delivery

This procedure uses the distinct debug package `dev.together.together.syntheticnotificationtest`. It does not replace, stop, clear, or modify `dev.together.together`; its permission and app data are independent. Build and install only this test flavor:

```sh
cd apps/mobile
flutter build apk --debug --flavor syntheticNotificationTest \
  --target integration_test/notifications/synthetic_notification_harness.dart
adb install -r build/app/outputs/flutter-apk/app-syntheticnotificationtest-debug.apk
adb shell monkey -p dev.together.together.syntheticnotificationtest 1
```

The harness initializes only its `c3-test-synthetic-notification-lifecycle-v1` encrypted namespace. The owner selects **Enable test notifications** and grants the native permission dialog. The test app then creates a reminder whose stored title is a synthetic sensitive sentinel, schedules it at +2 minutes, edits the same occurrence/request to +4 minutes, and separately schedules then cancels and deletes records due at +3 minutes.

Before the edited occurrence is due, restart only the synthetic app process:

```sh
adb shell am force-stop dev.together.together.syntheticnotificationtest
adb shell monkey -p dev.together.together.syntheticnotificationtest 1
```

On startup, the harness reopens the existing synthetic SQLCipher store and runs the existing reconciliation service. Verify that one pending request exists for the edited occurrence; the original +2 minute time, cancelled +3 minute reminder and deleted +3 minute reminder produce no notification. At the edited time, verify Android displays exactly one notification with only `Together reminder` / `You have a reminder.` content and no synthetic sentinel. Allow for Android's documented inexact alarm window when waiting. After observation, tap **Clean synthetic test data and notifications** and confirm no harness-owned alarm or active notification remains and the synthetic key/database namespace has been removed. Do not use the test app to change production preferences or gate state.

**Recorded runtime evidence (2026-12-22, existing API 36 emulator):** The test package was installed separately and the owner selected Allow in its native dialog. Before restart, one pending edited request was present and two other request IDs were recorded as cancelled. After process-only restart, Android showed one recreated request for the same 22:30 local trigger. The original, cancelled and deleted times elapsed without notification. Android then recorded one active notification at 22:30:04.827 local under the synthetic package, with title `Together reminder` and text `You have a reminder.`; the stored sentinel did not appear. After harness cleanup, there were no active alarms or notifications for either app package, and the synthetic app had no `databases` directory. The original Together package remained installed and `POST_NOTIFICATIONS` remained granted. A no-flavor debug build still produced `applicationId=dev.together.together`. No owner lock/calendar preference was changed. The Android screenshot capture was black because the existing secure window hides app pixels; no security flag was changed, and the owner operated the UI directly.

## Reporting boundary

Passing synthetic scheduler/adapter, permission, and isolated test-app delivery checks can accept implementation at its gated boundary. Actual posting from the isolated synthetic test identity does not activate production persistence or normal notification delivery. Reboot/time-zone scheduling against production records remains gated until the existing security prerequisites pass.
# D5 message-linked reminder follow-up

Schema v15 adds encrypted message reminder metadata and occurrence rows. The accepted C3 general reminder scheduler, SQLCipher lifecycle, Android permission and generic notification evidence remains reused without repeating those checks.

Focused source checks:

```bash
cd apps/mobile
dart format --output=none --set-exit-if-changed lib/domain/repository_contracts.dart lib/storage/message_reminder_repository.dart lib/storage/message_treasury_tables.dart lib/storage/together_foundation_database.dart lib/features/scheduling/scheduling_data_providers.dart lib/features/messages/message_treasury_providers.dart lib/features/messages/message_details_sheet.dart lib/features/messages/message_reminder_editor_sheet.dart integration_test/notifications/synthetic_notification_harness.dart
flutter analyze --no-pub
flutter test test/domain/message_reminder_test.dart
```

On the existing emulator, build/install only the isolated `syntheticNotificationTest` identity with `adb install -r`; do not use Flutter's integration runner on the owner's installed application. Tap message-linked create, edit and encrypted-store reopen. The encrypted-store button is not a process restart: after the owner confirms these actions, force-stop and relaunch only `dev.together.together.syntheticnotificationtest`, then confirm startup recovers and reconciles the linked reminder. Inspect actual delivery for generic content and confirm the edited schedule replaces the prior request. Then tap cancel, delete and cleanup and confirm no synthetic alarms, records or active notifications remain. Read back the Together package and owner settings before/after any permitted install. Production persistence and normal notification delivery remain gated throughout.

Do not reset, uninstall or clear app data.

**Recorded D5 runtime evidence (2026-12-23, existing API 36 emulator):** Confirmed the APK manifest targets only `dev.together.together.syntheticnotificationtest`, installed it with `adb install -r`, and opened it without changing the normal Together package. The harness exercised its SQLCipher v14→v15 migration. The owner created and edited a linked reminder and reopened the encrypted store; the UI reported recovery of the reminder and canonical message relationship. After a process-only force-stop/relaunch of the synthetic package, Android retained one request for the edited occurrence. Android posted one notification in its inexact alarm window with title `Together reminder` and body `You have a reminder.`; the synthetic message sentinel was absent, and the notification manager showed one new post with no update/duplicate. The owner then cancelled the reminder, deleted the authored message, and ran synthetic cleanup. Post-checks found no active notification, no scheduled synthetic alarm, and no synthetic database directory. The Together package remained installed, its `POST_NOTIFICATIONS` permission remained granted, and the managed Flutter session remained running. No normal Together persistence or delivery gate was changed.
