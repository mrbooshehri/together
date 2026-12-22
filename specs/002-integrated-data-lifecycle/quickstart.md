# C2 Integrated Data Lifecycle Validation

## Preconditions

- Worktree is based on the authorized C2 checkpoint and repository guidance has been read.
- Existing visible API 36 x86_64 emulator is booted and its runtime page size is 16,384 bytes. Discover device IDs dynamically; do not reset/wipe the AVD or clear installed app data.
- SQLCipher build inputs are the approved local inputs and the managed Flutter session is available. If dependency/build recovery fails, report the exact blocker; do not substitute artifacts.
- All harness data is synthetic and uses the dedicated C2 namespace. Normal production persistence and notification gates remain closed.

## Validation sequence

1. Run only the focused existing repository tests needed to cover a rule missing from the integrated scenario matrix in `data-model.md`; preserve earlier passed evidence and do not rerun backup/restore acceptance.
2. From `apps/mobile`, run each synthetic phase as a separate debug app launch (replace `<device-id>` with the dynamically discovered emulator ID):

   ```sh
   flutter run --no-resident -d <device-id> --target integration_test/storage/sqlcipher_domain_restart_app.dart --dart-define=C2_INTEGRATED_LIFECYCLE_PHASE=seed
   adb -s <device-id> shell am force-stop dev.together.together
   flutter run --no-resident -d <device-id> --target integration_test/storage/sqlcipher_domain_restart_app.dart --dart-define=C2_INTEGRATED_LIFECYCLE_PHASE=mutate
   adb -s <device-id> shell am force-stop dev.together.together
   flutter run --no-resident -d <device-id> --target integration_test/storage/sqlcipher_domain_restart_app.dart --dart-define=C2_INTEGRATED_LIFECYCLE_PHASE=verify
   ```

   The integration build updates the installed debug package in place and preserves its data. It does not uninstall the app, clear app data, or reset the AVD. Force-stop only the harness process between phases.
3. Confirm each phase's safe result status. After mutations and reopen, compare expected records/relationships and require zero referential-integrity violations.
4. Review relevant `main`, `system`, and `crash` log buffers for successful and representative failure phases. Search for test sentinels without echoing or recording them in the handover.
5. Run harness cleanup for its dedicated namespace. Confirm database, WAL/SHM/journal/master-journal, key envelope and applicable backup/new/temp artifacts are absent; verify no other namespace or installed app data was removed.
6. Record synthetic verification separately from still-gated production-path diagnostics, Android system backup/data transfer, ARM64/physical-device, and other security requirements.

## Expected outcome

Every scoped repository lifecycle assertion passes across process restart, unrelated sentinels remain, referential-integrity checks are empty, reviewed logs contain no sensitive synthetic values, and cleanup is limited to the dedicated namespace. Failure at a named security boundary remains a blocker; it does not authorize weakening encryption, bypassing consent, or opening production persistence.

## Application composition integration (isolated evidence)

The normal app composition keeps `databasePersistenceGateProvider` false, so Plans, Reminders, Recorded Actions, and Message Treasury providers/commands use `ApplicationSessions` and are session-only. This workflow explicitly overrides that gate only inside a `ProviderContainer` with `MethodChannelDatabaseKeyVault.synthetic(namespace: 'c3-test-c2-provider-workflow-v1')` and `DemoSettings()`; it does not touch the production root or notification scheduler.

Use the isolated package `dev.together.together.syntheticnotificationtest` and `integration_test/storage/sqlcipher_application_integration_app.dart`. Run the app once to seed, force-stop and relaunch to edit, then force-stop and relaunch to verify read-provider recovery, canonical relationships and command deletion. The test target decides seed/edit/verify from the encrypted synthetic records. Finally rebuild with `--dart-define=C2_APP_CLEANUP_ONLY=true`, launch once to clean only this synthetic namespace, and relaunch `dev.together.together` to leave the existing app visible. Use data-preserving installs only; never clear data or alter owner settings.

The app-facing flow edits Plan, Reminder and Message records, verifies their canonical Occasion/PlanStep/ReminderOccurrence relationships plus a Recorded Action across actual process restarts, then deletes through the application command boundary and checks fresh provider snapshots. `MessageReminder` itself remains session-only and outside encrypted persistence. These results establish application integration in the isolated synthetic scope only; they do not enable or accept production persistence. Existing SEC-008, physical-device, system-backup and other unavailable evidence retains its existing mandatory status.
