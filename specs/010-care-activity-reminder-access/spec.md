# Feature Specification: Care Activity Reminder Access

**Feature Branch**: `010-care-activity-reminder-access`

**Created**: 2026-12-23

**Status**: Accepted at the bounded D6 navigation scope

**Input**: User-authorized D6 continuation: close the approved Care Activity-to-reminder navigation gap while preserving user authorship, existing reminder ownership and disabled delivery.

## User Scenarios & Testing

### User Story 1 - Open shared reminders from a Care activity (Priority: P1)

When reviewing a saved Care activity and its preparation notes, a user can open the existing Reminders destination directly. The user remains responsible for creating any reminder; Together does not infer a date, copy activity text into a new reminder or schedule delivery.

**Why this priority**: Care activities have preparation details, and the approved activity-library design deferred reminder/scheduling integration. A direct route completes the explicit workflow without changing reminder data ownership.

**Independent Test**: Open a synthetic Care activity detail, choose **Open reminders**, and verify the existing canonical Reminders page appears with no new reminder or notification.

**Acceptance Scenarios**:

1. **Given** a Care activity with or without preparation notes, **When** the user opens its details, **Then** an explicit **Open reminders** action is available.
2. **Given** the activity detail, **When** the user selects **Open reminders**, **Then** Together opens the existing reminder manager and leaves reminder records unchanged.
3. **Given** no explicit reminder creation action was selected, **When** the manager opens, **Then** no reminder was created, no notification is delivered, and delivery remains described as unscheduled.

### Edge Cases

- An activity has preparation notes or has none; both can open the shared reminder manager without changing the activity.
- The reminder manager is empty or already contains reminders; navigation does not add, edit or delete any reminder.
- The normal notification gate is closed; navigation does not request permission or trigger scheduling.

## Requirements

### Functional Requirements

- **FR-001**: Care Activity Details MUST provide a user-triggered route to the existing canonical reminder manager.
- **FR-002**: Opening the reminder manager MUST NOT create, edit, copy, link or delete a reminder.
- **FR-003**: Activity preparation requirements MUST remain visible in activity details and MUST NOT be converted into reminder content or a schedule automatically.
- **FR-004**: Reminder delivery MUST remain unscheduled; the workflow MUST NOT request notification permission or invoke delivery.
- **FR-005**: The route MUST use the existing Care and scheduling navigation/state owners and MUST add no reminder collection or persisted field.

### Key Entities

- **Care Activity**: Existing user-authored activity definition, including optional preparation requirements.
- **Reminder**: Existing user-authored canonical scheduling record managed through the shared Reminders destination.

## Success Criteria

### Measurable Outcomes

- **SC-001**: In the installed app, a user can reach the canonical Reminders destination from a Care Activity Details view with one explicit action.
- **SC-002**: Opening the destination leaves the reminder collection unchanged in all focused host and integrated checks.
- **SC-003**: The normal notification gate and permission state remain unchanged, and the reminder destination continues to state that delivery is not scheduled.

## Runtime acceptance record

Tracing confirmed the callback chain: the app shell passes the existing `openReminders` callback to `CarePage`; Care → Activities passes it to `CareActivitiesPage`; and the details sheet renders **Open reminders** only when the callback is non-null. The normal route passed the callback after a fresh route was opened on the rebuilt managed app. The earlier missing-action observation was not reproducible after restoring the current managed debug app and reopening Care → Activities in a fresh route. On a smaller 600 dp host-test viewport, the action is below the sheet viewport, so the app-shell regression explicitly scrolls it into view before tapping.

Focused verification passed: the app-shell test exercises Care → Activities → Activity Details → Reminders → Back, verifies the synthetic preparation note remains unchanged, the manager is empty, and no reminder was created. Scoped analysis and format checks report no issues. On the existing API 36 emulator, a fresh debug APK was built and installed with data-preserving `adb install -r` under the normal Together package. With a synthetic activity requiring preparation, the live accessibility tree exposed **Open reminders** and its preparation note. Tapping the action opened the canonical Reminders page, which displayed **No reminders yet** and **Delivery is not scheduled yet**. Back returned to Care Activities; reopening the activity showed the same preparation note and action. The activity was deleted through the app UI. Calendar and notification permissions remained granted; no permission prompt or notification was triggered. Production persistence and normal delivery remain gated.

## Assumptions

- The existing Care Overview reminder route and canonical Reminders page remain authoritative.
- This deliverable adds navigation only. Activity-to-reminder identity links, activity planning evaluation, automatic reminders and delivery remain out of scope.
- Feature 008 remains accepted and unchanged; this is a separate approved D6 follow-up.
