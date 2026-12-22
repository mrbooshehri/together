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

## Reporting boundary

Passing synthetic scheduler/adapter and APK checks can accept implementation at its gated boundary. The owner-selected Android permission result verifies only the standard permission workflow; it does not activate production persistence or notification delivery. Reboot/time-zone scheduling against encrypted production data and actual notification delivery remain gated until the existing security prerequisites pass.
