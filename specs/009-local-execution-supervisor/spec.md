# Feature Specification: Local Execution Supervisor

**Feature Branch**: `009-local-execution-supervisor`  
**Created**: 2026-12-22  
**Status**: Approved for implementation

## User Scenarios & Testing

### User Story 1 - Run bounded development missions (Priority: P1)

The owner starts one local command and the supervisor runs eligible Together deliverables sequentially within the approved execution and time limits.

**Independent Test**: Simulated task results demonstrate task selection, stop limits, transient retry behavior, delay policy, and progress-based stopping without starting Codex.

**Acceptance Scenarios**:

1. **Given** eligible mission tasks, **When** the supervisor runs, **Then** it selects the highest-priority task whose dependencies are accepted.
2. **Given** the execution or elapsed-time limit is reached, **When** another task is eligible, **Then** the current run stops without starting another run.
3. **Given** three consecutive executions lack substantive progress, **When** the third finishes, **Then** the run stops.
4. **Given** a transient execution failure, **When** retries remain, **Then** the supervisor retries at most twice and records each outcome.

### User Story 2 - Continue around precise blockers (Priority: P2)

The owner can see outcomes and blockers, and eligible independent work can continue after a task is precisely blocked.

**Independent Test**: A simulated blocked task with an independent eligible task records the blocker and selects the independent task.

**Acceptance Scenarios**:

1. **Given** a blocked task and an independent eligible task, **When** the blocker is recorded, **Then** the independent task may run.
2. **Given** all remaining tasks are blocked or dependency-ineligible, **When** selection occurs, **Then** the run stops and reports the blockers.

## Requirements

### Functional Requirements

- **FR-001**: The supervisor MUST cap a run at 20 Codex executions and eight hours.
- **FR-002**: The supervisor MUST allow no more than two transient retries per task execution.
- **FR-003**: The supervisor MUST stop after three consecutive executions without substantive implementation, verified evidence, or closure of an outstanding requirement.
- **FR-004**: The supervisor MUST wait 15 seconds between successful executions.
- **FR-005**: The supervisor MUST use workspace-write permissions without approval-bypass or sandbox-bypass flags.
- **FR-006**: The supervisor MUST select eligible tasks by declared priority and accepted dependencies, and record accepted, blocked, failed, and pending outcomes.
- **FR-007**: Documentation-only checkpoint edits MUST NOT count as progress by themselves.
- **FR-008**: Simulation MUST validate stopping, retry, selection, and progress-detection behavior without launching Codex.
- **FR-009**: A supervisor invocation MUST stop at its limits and MUST NOT launch another invocation automatically.
- **FR-010**: Mission entries MUST represent individual bounded deliverables; package-level statuses MUST NOT suppress independent requirements.
- **FR-011**: On fresh runs and resumes, persisted accepted/blocker states MUST be reconciled against current authoritative development, security and evidence records. Execution failures MUST return to pending and MUST NOT become requirement blockers.
- **FR-012**: A deliverable MUST NOT be marked accepted without cited, repository-relative evidence paths that exist, satisfy its configured acceptance checks, and include evidence changed during that execution.
- **FR-013**: The supervisor MUST distinguish a fully accepted mission from unresolved work that is blocked or dependency-ineligible.
- **FR-014**: A task-local `SUPERVISOR-RESULT: failed` MUST preserve the task's failure summary/evidence, keep its dependents ineligible, and allow independent pending work to continue. The unchanged failed task MUST remain ineligible on later runs until its task definition or watched evidence changes.
- **FR-015**: A Codex child process failure (nonzero process return code after transient retries) MUST stop the run as a supervisor execution failure.

## Success Criteria

- **SC-001**: Simulated verification covers the execution cap, elapsed cap, retry cap, three-execution no-progress stop, successful-execution delay, and task eligibility.
- **SC-002**: Simulation completes without invoking the Codex executable or modifying repository mission records.
- **SC-003**: Each run leaves a machine-readable record of executions, outcomes, blockers, elapsed time, and next eligible task.
- **SC-004**: A fresh run with stale package-level blocker records still selects the highest-priority current individual deliverable; obsolete blockers recover to pending while current blockers and valid accepted evidence remain intact.
- **SC-005**: An accepted result without verified current evidence is not recorded as accepted, and the run continues to an independent eligible deliverable when one exists.
- **SC-006**: No eligible work reports `mission_complete` only when all deliverables are accepted; otherwise the stop reason identifies blocked work remaining.
- **SC-007**: A task-local failure followed by independent eligible work records the failed task and continues the independent task, while a supervisor-wide child process failure still stops the run.

## Assumptions

- The supervisor is a local development tool and introduces no runtime application dependency or external service.
- Codex CLI is installed and authenticated when a real run is started.
- A manifest contains only owner-authorized deliverables and their dependencies.
