# Care Activity Reminder Access Validation

## Focused host check

From `apps/mobile`, run the Care Activity page widget tests, including the new callback assertion. Verify a Care activity with preparation notes retains those notes in details, the explicit **Open reminders** action invokes the existing callback, and no reminder state changes before an explicit create action.

## Installed app

Use the existing emulator and Together install. From Care, open Care activities, open a synthetic activity, then select **Open reminders**. Confirm the canonical Reminders destination and **Delivery is not scheduled yet** copy. Confirm no reminder was added and no notification permission prompt or delivery occurred. Preserve all existing app data and owner settings; clean only the synthetic activity if one was created.
