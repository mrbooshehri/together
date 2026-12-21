# Feature Specification: Authentication Emulator Acceptance

**Feature Branch**: `001-auth-emulator-acceptance`

**Created**: 2026-12-21

**Status**: Draft

**Input**: User description: "Complete the remaining available emulator acceptance for C1 authentication: verify the selected 30-second timeout by settings readback and elapsed-time locking; verify background content concealment with the application lock disabled; confirm existing authentication and privacy protections remain intact. Preserve prior verification, resolve directly related defects only, retain app data, keep production persistence and notifications disabled, and leave physical-device/biometric/Keystore checks deferred. Stop after C1."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Verify the selected inactivity timeout (Priority: P1)

The owner configures the existing optional application lock to 30 seconds and can confirm that choice remains selected after the app process is restarted. After Android authentication unlocks Together, the app locks again after 30 seconds without user interaction.

**Why this priority**: This is the remaining available emulator acceptance evidence for the already implemented configurable lock and timeout.

**Independent Test**: On the existing installed Together app and emulator, authenticate, select 30 seconds, read the selected setting back after a process restart, authenticate again, stop interacting, and observe the app lock after the elapsed timeout.

**Acceptance Scenarios**:

1. **Given** the existing installed app and its current data, **When** the user successfully authenticates and selects the 30-second timeout, **Then** Settings displays 30 seconds as the selected timeout.
2. **Given** the 30-second timeout has been selected, **When** Together is restarted without clearing app data, **Then** Settings still displays 30 seconds.
3. **Given** the user has unlocked Together with the app lock enabled and the 30-second timeout selected, **When** no interaction occurs for 30 seconds, **Then** Together returns to its locked state within 35 seconds of the last interaction and successful Android authentication unlocks it.

---

### User Story 2 - Verify concealment without the app lock (Priority: P1)

The user may disable the optional application lock while Together still conceals its content whenever the app leaves the foreground. Returning to Together reveals content without requiring the optional app lock, while Android's recent-app screenshot protection remains enabled.

**Why this priority**: Content concealment is an independent privacy protection and must remain enabled when the optional authentication gate is disabled.

**Independent Test**: On the existing emulator, authenticate to disable the app lock, verify the disabled state, background Together, observe the concealment state in the app on resume, and confirm the application lock remains off.

**Acceptance Scenarios**:

1. **Given** the optional application lock is disabled, **When** Together moves to the background, **Then** private app content is concealed.
2. **Given** app content is concealed and the optional lock is disabled, **When** Together resumes, **Then** content is shown without an authentication prompt and the lock remains disabled.
3. **Given** the app lock is either enabled or disabled, **When** Together is present in Android's recent-apps view, **Then** platform screenshot protection remains enabled.

### Edge Cases

- Android authentication is canceled while changing the timeout or disabling the lock; the prior setting remains selected.
- The timeout elapses while Together is foregrounded and idle; resuming interaction after the timeout shows the locked state.
- Background concealment occurs while the application lock is off; return does not convert it into an authentication lock.
- The emulator cannot produce eligible biometric success or nonmatching-fingerprint evidence; these checks remain deferred to appropriate physical hardware.
- Secure-window behavior may prevent capture of private app content. Do not disable it to produce screenshots; record the visual limitation and use safe state/behavior evidence.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The selected 30-second timeout MUST be visible in Settings after it is saved.
- **FR-002**: The selected 30-second timeout MUST remain selected after an app process restart that preserves installed app data.
- **FR-003**: With the application lock enabled, successful Android authentication MUST unlock Together; 30 seconds without user interaction MUST return Together to its locked state within 35 seconds, and successful Android authentication MUST unlock it again.
- **FR-004**: With the application lock disabled, backgrounding Together MUST conceal app content and resuming MUST reveal it without an application-lock authentication prompt.
- **FR-005**: The application lock MUST remain disabled after the background concealment and resume check.
- **FR-006**: Existing Android authentication protections and the app's recent-app screenshot protection MUST remain enabled; canceled authentication MUST preserve the prior setting.
- **FR-007**: Verification MUST preserve installed app data and MUST NOT uninstall Together, clear app data, reset the emulator, or disable `FLAG_SECURE`.
- **FR-008**: Production personal-data persistence and notification delivery MUST remain disabled. Verification data MUST be synthetic or limited to non-sensitive lock settings.
- **FR-009**: Physical-device authentication, biometric success/failure, and Keystore verification MUST remain separately deferred and MUST NOT be claimed as passed by emulator evidence.
- **FR-010**: Only defects directly required to satisfy these criteria may be corrected. Previously passed authentication/settings evidence remains valid unless new evidence establishes a regression.

### Key Entities

- **Application lock setting**: The optional enabled state and selected inactivity timeout already exposed by Together Settings.
- **Concealment state**: The app's foreground/background privacy presentation, independent of whether the optional application lock is enabled.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The Settings screen shows the 30-second timeout both immediately after selection and after one app process restart that retains app data.
- **SC-002**: In one recorded emulator trial, the lock screen returns between 30 and 35 seconds after the last user interaction with the unlocked app.
- **SC-003**: One emulator background/resume trial with the app lock off confirms concealment while backgrounded, no authentication prompt on resume, and the lock remains off.
- **SC-004**: Existing authentication, cancellation-preserves-setting, and `FLAG_SECURE` protections remain intact; no screenshot requires disabling secure-window protection.
- **SC-005**: The focused verification result, limitations, and explicit hardware-deferred status are recorded in the handover, `PROGRESS.md`, and C1 checklist; SEC-020 remains partial.

## Assumptions

- Use the existing visible API 36 / 16 KB emulator and installed debug app, preserving their current application data and configuration.
- Existing widget/fake-clock tests already verify timeout boundaries and lock-off concealment; retain that evidence and perform only the missing emulator checks unless a related defect appears.
- The 30-second timeout is a foreground inactivity timeout, reset by user interaction, not a notification or background scheduling feature.
- Physical-device authentication, biometric, and Keystore evidence remains outside this emulator deliverable and does not become waived or accepted.
