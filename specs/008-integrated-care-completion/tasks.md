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

- [ ] T004 **BLOCKED at runtime readback.** About her showed the synthetic “Enjoys chamomile tea” Like with explicit Everyday care context, and the activity had that context, but its detail view omitted the preference in the observed workflow. The provider/projection correction and focused host checks pass; reopen the matching activity after hot reload and confirm its preference card before marking this task complete. Reuse accepted Cycle evidence unless this workflow reveals a defect.

## Phase 4: User Story 3 - User-authored Care reminder

**Goal**: Verify Care opens the existing reminder manager and delivery stays disabled.

- [x] T005 In normal installed-app UI, open Care reminders from Care Overview, create, edit and delete one synthetic reminder, and verify the saved state plus “Delivery not scheduled” copy. No notification permission was requested.

## Phase 5: Bounded closeout

- [x] T006 Review logs, read back lock/calendar settings without changing them, record evidence and the remaining blocker in `PROGRESS.md`, `docs/development/DEVELOPMENT_PLAN.md`, and `docs/development/HANDOVER.md`; perform one bounded convergence review and commit/push normally.
