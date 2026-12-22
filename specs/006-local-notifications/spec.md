# Feature Specification: Local Reminder Notifications

**Feature Branch**: `006-local-notifications`

**Created**: 2026-12-22

**Status**: Implemented — gated production scheduler, explicit Android permission flow, and isolated synthetic delivery verification

**D5 MessageReminder follow-up**: Accepted at the isolated synthetic runtime boundary on 2026-12-23. Encrypted persistence/migration, application-facing lifecycle integration, process-restart recovery, one generic Android delivery, cancellation/deletion and cleanup were verified. Production persistence and normal notification delivery remain gated.

**Input**: User description: "$speckit-specify Start C3 — Local notification implementation. Baseline: 99aca3b. Follow the approved Together constitution and Spec Kit methodology. Complete the approved local notification implementation behind the existing production security gate. Reuse canonical reminder definitions, durable occurrence records and existing reconciliation logic. Implement Android local notification scheduling and cancellation. Support reminder edits, deletion, enable/disable, recurrence, reboot, time-zone changes and relevant permission changes. Prevent duplicate and obsolete notifications. Preserve approved notification privacy defaults and Cycle consent. Keep notifications consistent with canonical reminder occurrences. Reuse existing Settings and Reminders destinations. Verify with synthetic records and isolated scheduler test doubles. Build and install an updated APK. Keep production persistence and normal notification delivery disabled; do not schedule actual notifications or request notification permissions in normal application mode. Preserve owner’s disabled application-lock preference and Gregorian/Jalali behavior. Report implementation acceptance separately from production activation and actual delivery verification. Update progress and remaining-work records. Stop after this deliverable; do not start C4."

**C3 follow-up input**: The owner authorized a standard Android notification permission workflow. Permission may be requested after an explicit user action in Settings or Reminders, independent from the production delivery gate. No automatic or repeated request is allowed; actual scheduling/delivery remains gated.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Reconcile reminder changes (Priority: P1)

As a Together user, I want my local reminders represented by the correct pending notifications so that edits, deletion and enable/disable changes do not leave duplicate, stale or missing reminders.

**Why this priority**: Correct correspondence between canonical reminder occurrences and scheduled work is the core value and prevents misleading reminders.

**Independent Test**: Use synthetic reminders and an isolated scheduler double to reconcile initial occurrences, then edit, delete, disable and re-enable definitions; inspect scheduled and canceled identifiers after each operation.

**Acceptance Scenarios**:

1. **Given** an enabled reminder with eligible future occurrences, **When** reconciliation runs, **Then** each eligible occurrence has at most one scheduled notification and no unrelated occurrence is changed.
2. **Given** a reminder is edited or deleted, **When** reconciliation runs, **Then** obsolete scheduled notifications are canceled and only occurrences matching the current canonical definition remain scheduled.
3. **Given** a reminder is disabled and later enabled, **When** reconciliation runs, **Then** its ineligible occurrences are canceled while disabled and its currently eligible future occurrences are scheduled once after re-enabling.

---

### User Story 2 - Keep notifications current across recurrence and lifecycle changes (Priority: P1)

As a user with recurring reminders, I want scheduling to follow the current local time and platform eligibility after recurrence, reboot, time-zone and permission changes.

**Why this priority**: A durable local schedule must remain consistent when device conditions change, while making no promise of exact background execution.

**Independent Test**: With a fake clock and scheduler double, reconcile recurring synthetic occurrences before and after simulated reboot, time-zone changes and permission grant/revocation; compare desired and actual scheduler states.

**Acceptance Scenarios**:

1. **Given** a recurring reminder crosses a materialization boundary, **When** reconciliation runs, **Then** eligible occurrences are scheduled once within the approved bounded horizon and obsolete ones are removed.
2. **Given** the device reboots or its time zone changes, **When** the platform lifecycle reconciliation runs, **Then** notifications are recalculated from canonical local date/time and current zone without duplicating valid work.
3. **Given** notification permission becomes unavailable, **When** reconciliation runs, **Then** no new notification is scheduled and the existing user-facing reminder state remains understandable; when permission later becomes available, eligible work is reconciled once.

---

### User Story 3 - Preserve privacy and the production gate (Priority: P1)

As a user, I want notification content and Cycle-related scheduling to respect Together’s privacy choices, and I want normal app use to remain gated until production security prerequisites are satisfied.

**Why this priority**: Scheduling must not expose sensitive content or bypass consent and security requirements.

**Independent Test**: Use synthetic reminder and Cycle cases with isolated scheduler doubles; inspect notification payloads and schedule/cancel transitions while exercising consent, concealment, withdrawal and disabled production mode.

**Acceptance Scenarios**:

1. **Given** a notification is prepared for an eligible synthetic occurrence, **When** it is scheduled, **Then** its visible content follows the approved discreet default and does not expose sensitive reminder or Cycle details.
2. **Given** Cycle consent is absent, withdrawn or Cycle information is concealed, **When** reconciliation runs, **Then** dependent pending/scheduled work is canceled or remains unscheduled according to canonical eligibility and no sensitive payload is produced.
3. **Given** the production security gate is closed, **When** Together runs in normal application mode, **Then** it neither requests notification permission nor schedules or delivers real notifications.
4. **Given** the user explicitly selects Enable notifications in Settings or Reminders, **When** Android has not previously answered the request, **Then** Together shows the native permission dialog and reports granted, denied, or dismissed without changing delivery-gate state. After denial or dismissal, Together offers Android notification settings instead of repeatedly prompting.
5. **Given** the isolated synthetic notification test app has permission, **When** it schedules, edits, restarts, cancels and deletes synthetic reminders, **Then** the shared Android scheduler delivers only generic notification content once, removes obsolete work, and leaves the normal Together app and its closed production gate unchanged.

### User Story 4 - Schedule message-linked reminders (Priority: P1)

As a Together user, I want my reminders linked to authored Message Treasury items to survive restart and use the shared reminder scheduler so edits and lifecycle changes do not create stale or duplicate notifications.

**Independent Test**: In the isolated encrypted synthetic application, create a synthetic authored message and linked reminder through repository/application commands; edit it, reopen the encrypted store, reconcile twice, then cancel and delete it while inspecting shared scheduler requests and occurrence rows.

**Acceptance Scenarios**:

1. **Given** an authored synthetic message and an active linked reminder, **When** the reminder is created and the app process is restarted, **Then** encrypted persistence recovers the same reminder ID, message relationship, civil schedule and stable occurrence identity.
2. **Given** a scheduled linked reminder is edited, **When** shared occurrence reconciliation runs, **Then** the old request is replaced or cancelled and at most one current notification uses generic private content.
3. **Given** a linked reminder is paused, resumed, cancelled, archived with cancellation, completed by the user's sent confirmation, or deleted with its message, **When** reconciliation or deletion completes, **Then** obsolete platform work is cancelled while existing Message Treasury lifecycle choices remain intact.
4. **Given** a message-linked reminder is stored, **When** the database is inspected through its domain repository, **Then** it references the canonical authored message and does not duplicate message title, body or private note.
5. **Given** reconciliation runs repeatedly or the app restarts, **When** the same linked reminder remains eligible, **Then** the existing occurrence and Android notification identity are reused and no authored message is automatically sent.

### Edge Cases

- Multiple reconciliation triggers occur for the same occurrence before or after process restart.
- A reminder edit changes its local time, recurrence, enabled state or linked occasion date while an old notification is pending.
- Time-zone changes alter the instant represented by a future local occurrence, including a daylight-saving gap or overlap.
- Reboot or permission change occurs while the app was stopped and several past occurrence times have elapsed.
- A permission request is denied, later granted in OS settings, or revoked after scheduling.
- Cycle consent is withdrawn or concealment is enabled while dependent notifications are scheduled.
- Canonical occurrence persistence fails or the production gate is closed; scheduling must not get ahead of durable canonical state.
- Platform scheduling rejects an item or reaches its scheduling limit; reconciliation must retain canonical reminder data and recover on a later pass.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The application MUST derive notification work from canonical reminder definitions and durable reminder occurrence records.
- **FR-001a**: The application MUST schedule only occurrences with a canonical resolved local date, time and time-zone decision; it MUST NOT invent a time for a date-only or unresolved occurrence.
- **FR-002**: The application MUST schedule eligible future occurrences and cancel occurrences that become obsolete after reminder edits, deletion, disablement, recurrence changes or occasion-date changes.
- **FR-003**: Repeated reconciliation MUST be idempotent: one eligible canonical occurrence MUST NOT create duplicate pending notifications.
- **FR-004**: The application MUST reconcile after device reboot, time-zone change, app startup and relevant notification permission changes, subject to platform execution limits.
- **FR-005**: Scheduling MUST use a bounded near-term horizon and MUST NOT claim exact background execution or delivery guarantees.
- **FR-006**: Scheduling MUST use the current local time-zone rules when resolving canonical local occurrence dates and times, and MUST handle nonexistent or repeated local times deterministically under existing domain rules.
- **FR-007**: Notification presentation MUST follow approved discreet defaults and MUST NOT expose sensitive reminder content on the lock screen by default.
- **FR-008**: Cycle-dependent scheduling MUST obey current Cycle enabled, explicit-consent, concealment and withdrawal rules, and MUST cancel newly ineligible pending/scheduled work during reconciliation.
- **FR-009**: With the production security gate closed, Together MUST NOT schedule or deliver notifications. It MUST NOT request permission implicitly; it MAY show the native permission dialog only after the user explicitly selects Enable notifications.
- **FR-010**: The user MUST continue to manage reminders and see reminder status through existing Settings and Reminders destinations without a new navigation destination.
- **FR-011**: Permission denial, revocation, platform scheduling failure, unavailable storage or a closed security gate MUST leave canonical reminder data intact and MUST be reported without falsely claiming a notification was scheduled.
- **FR-012**: The deliverable MUST provide isolated synthetic verification of scheduling, cancellation, idempotency, privacy and lifecycle reconciliation. Actual Android notification delivery MAY be exercised only from a separately identified debug test app with independent synthetic encrypted data and permission; normal Together application mode MUST remain unable to schedule or deliver while the production gate is closed.
- **FR-013**: Android notification permission MUST be independent from the production delivery gate. An explicit user action MAY request permission through Android's native system dialog; Together MUST report granted, denied, dismissed, disabled, and subsequently revoked states, MUST NOT request again after denial or dismissal, and MUST provide a route to Android notification settings when permission needs changing.
- **FR-014**: Message-linked reminders MUST persist their schedule and lifecycle metadata in the encrypted repository, retain a canonical relationship to the authored message, and MUST NOT copy message content into reminder or occurrence records.
- **FR-015**: Message-linked reminders MUST use the existing bounded occurrence reconciliation and notification scheduler. Edits and lifecycle transitions MUST prevent obsolete or duplicate work, and deleting the message MUST cancel currently scheduled work before cascading linked encrypted records.
- **FR-016**: Message-linked reminder notifications MUST use approved generic content and MUST NOT send an authored message automatically.

### Key Entities

- **Reminder Definition**: A canonical user-authored instruction including trigger, recurrence, enabled state and any approved relationship to an occasion or Cycle eligibility.
- **Reminder Occurrence**: A durable canonical instance of a reminder for a particular date/time and status.
- **Notification Work Item**: A platform-facing pending notification derived from one eligible canonical occurrence, with a stable identity used to update or cancel it.
- **Notification Eligibility**: The result of current reminder state, consent/concealment, permission, time-zone and production-gate conditions.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In synthetic reconciliation scenarios, 100% of eligible occurrences within the configured horizon map to exactly one pending work item, and 100% of obsolete items are canceled after the relevant change.
- **SC-002**: Repeating any reconciliation scenario at least three times produces no additional duplicate work items and leaves the same desired scheduler state.
- **SC-003**: Synthetic reboot, time-zone, recurrence and permission transitions converge to the expected scheduler state in every specified scenario without changing unrelated reminder occurrences.
- **SC-004**: Privacy checks find no sensitive reminder or Cycle detail in default visible notification content, no implicit permission prompt, and no real scheduled notification in normal mode while the security gate is closed.
- **SC-005**: The updated app can be installed on the existing emulator without clearing app data, and preserves the disabled application-lock preference and saved Gregorian/Jalali preference.
- **SC-006**: The existing emulator displays the genuine Android permission dialog only after the explicit user action. Granting permission changes the reported OS permission state but leaves notification scheduling and delivery disabled while the production security gate is closed.
- **SC-007**: On the existing emulator, the separate synthetic test app delivers one generic Android reminder after edit and process restart, delivers none for cancelled/deleted reminders or the obsolete edited time, and cleans its synthetic encrypted records and scheduled/visible notifications without changing Together state.
- **SC-008**: In the isolated encrypted synthetic application, linked reminder create/edit/reopen/reconcile/cancel/delete retains canonical message relationships and stable occurrence identity; repeated reconciliation leaves at most one current generic Android notification and deletion cancels platform work before encrypted rows cascade.

## Assumptions

- Existing desired-state reconciliation and canonical occurrence records remain authoritative; this deliverable connects them to a local Android scheduler without changing domain semantics.
- The approved notification privacy default is discreet content that avoids exposing personal reminder details on the lock screen.
- Production persistence and normal notification delivery stay disabled because mandatory security requirements remain open. Synthetic scheduler tests use isolated doubles; explicit Android permission UI is verified through the normal installed app and owner-selected system dialog.
- Only a canonical occurrence with a resolved local date/time/time-zone decision is eligible for a notification. Date-only or unresolved occurrences remain unscheduled until canonical scheduling logic resolves them.
- OS permission is requested only after an explicit user action; requesting/granting permission never changes the production delivery gate or implies real reminder delivery is active.
- The isolated debug test app uses a distinct Android application ID, its own synthetic SQLCipher namespace and its own notification permission. Its harness entrypoint is not connected to the normal Together scheduler provider or production security gate.
- Reboot, time-zone and permission observers may run only when Android/platform lifecycle permits; reconciliation is eventual and bounded by OS execution constraints.
- No changes to application-lock behavior, calendar presentation, holiday data or Gregorian/Jalali date identities are in scope.
