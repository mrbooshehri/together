# Tasks: Integrated Encrypted Data Lifecycle Acceptance

**Input**: Design documents from `specs/002-integrated-data-lifecycle/`.

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, and `quickstart.md`.

**Tests**: Emulator-backed integration verification is explicitly required by the specification and C2 scope.

## Phase 1: Setup

- [X] T001 Reconcile SEC-005/006/019 and accepted repository, backup/restore, and cleanup evidence into the domain matrix in `specs/002-integrated-data-lifecycle/data-model.md`; mark which existing tests can be reused.

## Phase 2: Foundational

- [X] T002 Inspect the existing process-phase harness, 12 repository adapters, and focused lifecycle assertions; confirm the isolated namespace and normal persistence-gate boundaries in `apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart` and `apps/mobile/lib/storage/repository_providers.dart`.

## Phase 3: User Story 1 — Preserve encrypted domain state across restart (P1)

**Independent Test**: Synthetic repository records and references across all 12 areas reopen with expected values after the harness runs in separate Android app-process launches.

- [X] T003 Extend synthetic seed and verification phases to exercise repository areas missing from the current restart flow, including partner preferences, Cycle data/consent, availability, calendar-source configuration, and personal goals, in `apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart`.
- [X] T004 Add reopen assertions for all domain records, state transitions, and canonical references defined in `specs/002-integrated-data-lifecycle/data-model.md` in `apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart`.

## Phase 4: User Story 2 — Apply deletion and retention without collateral loss (P1)

**Independent Test**: Every supported repository deletion/retention rule passes with unrelated sentinels retained and no referential-integrity violations after operations and reopen.

- [X] T005 Extend the isolated harness to exercise each uncovered repository deletion/retention boundary, including the distinct Cycle withdrawal, history-only deletion, and full deletion operations, in `apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart`.
- [X] T006 Assert unrelated-domain sentinels, owned-child behavior, approved immutable snapshots/history, canonical references, and zero foreign-key violations after each applicable operation and reopen in `apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart`.
- [X] T007 Review directly related focused repository coverage; no repository contract defect was reproduced, so no additional policy or implementation change was needed.

## Phase 5: User Story 3 — Keep diagnostics safe and remove test artifacts (P1)

**Independent Test**: Relevant success/failure Android logs contain no synthetic sensitive values, and the isolated namespace is cleaned without touching other storage.

- [X] T008 Verify the harness reports only safe phase/failure classifications and that synthetic cleanup removes the namespace's database and associated artifacts, reusing or narrowly extending `apps/mobile/integration_test/storage/sqlcipher_lifecycle_test.dart`.
- [X] T009 Run the integrated synthetic success phases on the existing emulator, inspect their relevant `main`, `system`, and `crash` logs for sentinel leakage, and reuse the already accepted wrong-key failure-log evidence from `docs/development/SECURITY_BACKLOG.md`; record actual results in `docs/development/HANDOVER.md`.

## Phase 6: Evidence and closeout

- [X] T010 Update `docs/development/SECURITY_BACKLOG.md`, `docs/development/DEVELOPMENT_PLAN.md`, `PROGRESS.md`, and `docs/development/HANDOVER.md` with concrete SEC-005/006/019 evidence and remaining production/device gates.
- [X] T011 Run one bounded Spec Kit convergence assessment against this feature's `spec.md`, `plan.md`, and `tasks.md`; append only directly required gaps if found and stop after the bounded correction attempt. No remaining specified gap was found; tasks remain unchanged beyond completion status.

## Phase 7: Application-facing C2 integration

- [X] T012 Review application composition and canonical state ownership for Plans, Reminders, Recorded Actions, and Message Treasury; document the session-only default and MessageReminder's unsupported persistent path without changing production policy.
- [X] T013 Add an isolated provider/command integration target using the existing synthetic encrypted-storage namespace mechanism and a test-scoped persistence gate override; leave normal app composition unchanged.
- [X] T014 Verify a representative cross-domain create/edit/restart/retrieve/delete workflow through application-facing providers and commands, including canonical links, on the existing emulator with data-preserving test-package-only process restarts. Seed, edit, and final verification/deletion phases completed after distinct process force-stops; fresh provider reads confirmed deletion; cleanup-only launch removed the test namespace.
- [X] T015 Perform independent review of the focused implementation, update applicable acceptance evidence and preserve all outstanding production security blockers. Independent review found no concrete isolation or relationship/deletion-order issue; provider snapshot readback was adjusted to wait past invalidation's cached value.

## Dependencies and stopping point

- T001 → T002 → T003 → T004 → T005 → T006 → T007 → T008 → T009 → T010 → T011.
- Tasks share one namespace and emulator and are sequential; no parallel work is appropriate.
- Original Phase 6 stopping point: stop after T011 and C2 lifecycle closeout. Phase 7 is the only subsequently authorized extension for application-facing integration; do not start notification implementation, repeat accepted backup/restore, close unrelated security requirements, or open production persistence.
