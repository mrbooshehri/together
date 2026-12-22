# Tasks: Local Execution Supervisor

## Phase 1: Implementation and simulation

- [x] T001 Implement bounded sequential supervisor, mission selection, run records, progress detection, retries, and Codex invocation in `tools/together_supervisor.py`.
- [x] T002 Add approved limits and initial C2-first mission manifest in `tools/supervisor/config.json` and `tools/supervisor/mission.json`.
- [x] T003 Add simulated tests for execution/time stops, retry limit, no-progress stop, 15-second success delay, and independent work after a blocker in `tools/test_together_supervisor.py`.

## Phase 2: Governance and acceptance

- [x] T004 Reconcile `AGENTS.md`, `AUTONOMOUS_DEVELOPMENT.md`, `DEVELOPMENT_STRATEGY.md`, and `.specify/memory/constitution.md` with owner-approved bounded progression.
- [x] T005 Document the single future-run command and simulation outcomes in governance and handover records.
- [x] T006 Run simulation and verify the mission gate is validated before any real Codex execution.

## Observed startup defect follow-up (2026-12-22)

- [x] T007 Give each child a temporary workspace-local `CODEX_HOME`, link only the existing auth/config/user-instruction/skill inputs, and keep it ephemeral so app-server `installation_id` initialization does not write into the parent read-only Codex home. The existing auth/config values are linked, never copied; the supervisor ignores abandoned temporary homes.
- [x] T008 Verify launcher environment and cleanup with a fake Codex executable; the resumed existing bounded run then started real child executions 3 and 4 without changing workspace-write or approval defaults or using bypass flags.

## Task selection and state reconciliation correction (2026-12-22)

- [x] T009 Replace package-level C2/C3 manifest entries with individual bounded deliverables across C2–C6, preserving accepted C2/C3/C4 evidence and isolating provider, hardware, security-gate, and owner-decision blockers. Correct all documentation references to repository-relative `docs/development/` paths.
- [x] T010 Reconcile both fresh-run and explicit-resume statuses against current per-deliverable acceptance evidence and documented blocker evidence. Recover stale blockers and execution failures to pending while preserving current blockers and valid accepted states.
- [x] T011 Require repository-relative cited evidence, configured authoritative acceptance checks, and changed evidence in the current execution before recording an accepted result. Record accepted/blocker evidence in the run report.
- [x] T012 Consolidate SEC-008 work into batches of at most five exact artifact files, distinguish `mission_complete` from `blocked_work_remaining`, and preserve all existing execution/time/retry/progress limits and security policy.
- [x] T013 Add regressions for the zero-execution stale-package failure, stale and current blocker recovery, independent progression, rejected acceptance without evidence, current manifest reconciliation, and mission stop-state distinction.
- [x] T014 Validate current repository reconciliation selects `C2-SEC008-batch` after preserving current accepted evidence and requirement blockers; verify the corrected mission without launching a development run.
- [x] T015 Isolate `SUPERVISOR-RESULT: failed` to its deliverable, preserve failure summary/evidence and dependent-task ineligibility, continue independent work, and prevent unchanged failed tasks from automatically retrying. Keep process-level failures run-stopping and lower SEC-008 batch priority without changing its open status or security gate.
