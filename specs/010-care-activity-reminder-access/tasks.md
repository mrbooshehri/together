# Tasks: Care Activity Reminder Access

**Input**: Design documents from `specs/010-care-activity-reminder-access/`

## User Story 1 — Open shared reminders from a Care activity

**Independent test**: Open Care Activity Details, tap **Open reminders**, assert the callback runs, preparation content remains intact, and no reminder or delivery is created.

- [X] T001 [US1] Add a focused widget regression in `apps/mobile/test/features/care_activities_page_test.dart` covering the explicit reminder callback and unchanged activity preparation data.
- [X] T002 [US1] Thread the existing reminder navigation callback through `apps/mobile/lib/features/care/care_page.dart` and `apps/mobile/lib/features/care/care_activities_page.dart`, and expose the explicit action in `apps/mobile/lib/features/care/care_activity_details.dart`; reuse the app-shell callback in `apps/mobile/lib/app/app_shell.dart`.
- [X] T003 [US1] Add an app-shell integration regression for Care → Activities → Activity Details → Reminders → Back. After the managed debug app was rebuilt and Care → Activities was reopened in a fresh route, the action appeared; the earlier missing-action observation was not reproducible. Verify preparation-note preservation, empty canonical reminders, unscheduled delivery and cleanup.
- [X] T004 Record the accepted feature 010 result and requirement-level D6 status in `PROGRESS.md`, `docs/development/DEVELOPMENT_PLAN.md`, and `docs/development/HANDOVER.md`; run focused analysis, format and `git diff --check`.

## D6 requirement-level completion review

| Approved requirement | Status | Evidence / boundary |
|---|---|---|
| Care Overview and links to activities, preferences, inventory and Cycle | **Accepted** | Phase 3.4.1 and feature 008 accepted evidence; normal mode remains session-backed. |
| Care Kit CRUD and readiness from quantity, threshold and expiry; unknown differs from explicit zero | **Accepted** | Feature 008 integrated inventory/readiness acceptance and accepted focused inventory evidence. |
| User-authored preferences with explicit context, provenance and expiry | **Accepted** | Feature 008 and accepted About her → Care activity integration evidence; Cycle context remains consent/visibility controlled. |
| Shared Care Activity Library CRUD, details, pause/resume, duplication and preparation notes | **Accepted** | Approved Phase 3.4.5 and feature 008 evidence; focused app-shell route regression verifies activity details and preparation text preservation. |
| User-authored Care reminders through one canonical manager; no implicit reminders | **Accepted** | Feature 008 reminder lifecycle evidence plus feature 010 detail-to-manager route verification. |
| Cycle consent, concealment, withdrawal and independent deletion | **Accepted** | Approved Phase 3.4.4 and preserved feature 008 Cycle evidence; not reopened. |
| Actual Planning eligibility evaluation using consent, context, personal boundaries and availability | **Deferred** | Explicitly deferred by approved Phase 3.4.5; no rule or inference introduced. |
| Encrypted persistence for normal Care personal data | **Gated** | Production persistence gate remains closed pending mandatory security evidence. |
| Normal notification delivery for Care reminders | **Gated** | Delivery remains unscheduled and production delivery gate remains closed. |
| Approved D6 functionality that is implemented but remains unverified | **None identified** | The bounded Care workflows are accepted from feature 008 and the feature 010 runtime/test evidence; persistence and delivery are separately gated. |
| Missing, approved and independently achievable D6 functionality | **None confirmed** | Review of approved Care scope and feature 008 found no additional bounded functional gap. D7 was not started. |

## Dependencies and stopping point

T001 precedes T002. T003 and T004 follow implementation. Stop after the explicit navigation is accepted; do not add activity-linked reminder storage, automatic creation, eligibility recommendations or D7 work.
