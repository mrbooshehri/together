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
