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

## Success Criteria

- **SC-001**: Simulated verification covers the execution cap, elapsed cap, retry cap, three-execution no-progress stop, successful-execution delay, and task eligibility.
- **SC-002**: Simulation completes without invoking the Codex executable or modifying repository mission records.
- **SC-003**: Each run leaves a machine-readable record of executions, outcomes, blockers, elapsed time, and next eligible task.

## Assumptions

- The supervisor is a local development tool and introduces no runtime application dependency or external service.
- Codex CLI is installed and authenticated when a real run is started.
- A manifest contains only owner-authorized deliverables and their dependencies.
