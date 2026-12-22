# Tasks: Integrated Care Completion

**Input**: Design documents from `specs/008-integrated-care-completion/`

**Scope**: Verify the existing integrated synthetic D6 Care journey and fix only a defect directly exposed by acceptance.

## Phase 1: Current evidence and safe host verification

- [x] T001 Review current Care source, accepted D6/Cycle/inventory/action/reminder evidence, security constraints and owner-emulator protection.
- [x] T002 Run focused host-only tests for Care Overview, inventory/threshold/expiry, contextual preferences/activity details, Cycle gating as needed, and canonical reminder create/manage. Do not pass an emulator to any test runner.

## Phase 2: User Story 1 - Care Kit readiness

**Goal**: Verify that inventory edits update Care Kit and Care Overview consistently.

- [x] T003 In normal installed-app UI, create or update one synthetic item and verify readiness summary behavior across Care Kit and Care Overview; reuse accepted host evidence for unknown-versus-zero, threshold and expiry boundaries.

## Phase 3: User Story 2 - Explicit contextual preference

**Goal**: Verify the explicit preference/activity connection and existing privacy visibility conditions.

- [x] T004 Save a synthetic explicit preference through About her, then verify its matching activity details through both Care → Activities and Your Space → Activity Library. Only active matching context is displayed; unrelated, expired and Cycle-specific context remains excluded unless Cycle eligibility is active and visible. Confirm with the integrated app-shell regression and normal installed-app UI; reuse accepted Cycle evidence.

## Phase 4: User Story 3 - User-authored Care reminder

**Goal**: Verify Care opens the existing reminder manager and delivery stays disabled.

- [x] T005 In normal installed-app UI, open Care reminders from Care Overview, create, edit and delete one synthetic reminder, and verify the saved state plus “Delivery not scheduled” copy. No notification permission was requested.

## Phase 5: Bounded closeout

- [x] T006 Review logs, read back lock/calendar settings without changing them, record the accepted scope and evidence in `PROGRESS.md`, `docs/development/DEVELOPMENT_PLAN.md`, and `docs/development/HANDOVER.md`; commit/push normally and stop at feature 008.
