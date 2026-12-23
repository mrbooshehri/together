# Tasks: Care Activity Reminder Access

**Input**: Design documents from `specs/010-care-activity-reminder-access/`

## User Story 1 — Open shared reminders from a Care activity

**Independent test**: Open Care Activity Details, tap **Open reminders**, assert the callback runs, preparation content remains intact, and no reminder or delivery is created.

- [X] T001 [US1] Add a focused widget regression in `apps/mobile/test/features/care_activities_page_test.dart` covering the explicit reminder callback and unchanged activity preparation data.
- [X] T002 [US1] Thread the existing reminder navigation callback through `apps/mobile/lib/features/care/care_page.dart` and `apps/mobile/lib/features/care/care_activities_page.dart`, and expose the explicit action in `apps/mobile/lib/features/care/care_activity_details.dart`; reuse the app-shell callback in `apps/mobile/lib/app/app_shell.dart`.
- [ ] T003 [US1] Resolve why the installed Care → Activities route does not expose **Open reminders**, then verify explicit navigation to the canonical Reminders page with no reminder mutation, notification request or permission change.
- [X] T004 Record the failed runtime acceptance boundary and remaining D5/D6 requirements in `PROGRESS.md`, `docs/development/DEVELOPMENT_PLAN.md`, and `docs/development/HANDOVER.md`; `git diff --check` passes.

## Dependencies and stopping point

T001 precedes T002. T003 and T004 follow implementation. Stop after the explicit navigation is accepted; do not add activity-linked reminder storage, automatic creation, eligibility recommendations or D7 work.
