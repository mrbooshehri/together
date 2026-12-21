# C1 Emulator Acceptance Quickstart

## Preconditions

- Use the existing visible API 36 / 16 KB emulator and installed Together app.
- Confirm the current device ID dynamically; do not launch/reset an AVD, uninstall the app, clear app data, or alter Android security settings.
- Keep `FLAG_SECURE` enabled. Use no personal data.

## Checks

1. Open Together's existing Settings & privacy screen, locate the Application lock card, and authenticate as requested by Android.
2. Select **30 seconds** and confirm the displayed selection.
3. Restart only the app process while preserving the package and data. Reopen Settings and confirm **30 seconds** remains selected.
4. Authenticate to unlock. Record wall-clock time at the last interaction and wait without touching the app. Confirm the lock appears 30–35 seconds later, then authenticate successfully and confirm access returns. Record observed elapsed seconds.
5. Authenticate, disable Application lock, and confirm the disabled state. Send Together to background. Confirm private content is concealed while backgrounded; resume Together and confirm it returns without an app-authentication prompt and stays disabled.
6. Re-enable the lock through Android authentication, retain the 30-second selection, and leave the app locked. Verify secure-window protection remains enabled without capturing private content.
7. Review focused existing `application_lock_test.dart` evidence and recent logs for authentication/privacy regressions. Run that focused suite once only if needed; do not run broad unrelated suites.

## Expected Result

The 30-second selection survives process restart; the actual idle lock occurs within the acceptance window; background content is concealed with the optional lock disabled; resume does not authenticate; screenshot protection remains active. Existing emulator limitations and all physical-device requirements remain explicit. Production persistence and notifications remain disabled.
