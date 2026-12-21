# Feature Specification: Atomic Key-Envelope Interruption Acceptance

**Feature Branch**: `004-atomic-envelope-interruption`

**Created**: 2026-12-21

**Status**: Acceptance assessment; unresolved exact interruption boundaries

**Input**: User description: C2 — SEC-002 atomic key-envelope acceptance from checkpoint `04ab47a`.

## User Scenarios & Testing

### User Story 1 - Recover from key-envelope write interruption (Priority: P1)

A maintainer verifies that interruption during descriptor synchronization or within atomic commit/recovery leaves the envelope and its related encrypted database in a valid prior or committed state. Synthetic records must remain recoverable, while invalid combinations fail closed.

**Why this priority**: SEC-002 is a mandatory P0 prerequisite before any personal-data write.

**Independent Test**: On the existing Android emulator, interrupt each named operation in isolated synthetic storage, reopen through the existing key vault and SQLCipher path, verify envelope/database consistency and synthetic record recovery, and clean all artifacts.

**Acceptance Scenarios**:

1. **Given** a previously committed envelope and synthetic encrypted database, **When** execution is interrupted during descriptor sync, **Then** a fresh process recovers a valid prior or committed envelope and corresponding database and recovers the synthetic record.
2. **Given** a previously committed envelope and synthetic encrypted database, **When** execution is interrupted within `AtomicFile.finishWrite` commit/recovery, **Then** reopening yields a valid prior or committed envelope and corresponding database; inconsistent state fails closed without data replacement.
3. **Given** synthetic artifacts from a completed check, **When** cleanup runs, **Then** synthetic database, sidecars, envelope artifacts and test Keystore alias are removed.

### Edge Cases

- A first-write interruption has no prior envelope; reopening must fail closed and must not manufacture a key or database.
- Process termination before or after a named operation does not count as interruption within that operation.
- Process-kill evidence does not establish power-loss durability.

## Requirements

### Functional Requirements

- **FR-001**: Evidence MUST distinguish an interruption inside descriptor sync from termination before or after the call.
- **FR-002**: Evidence MUST exercise interruption inside `AtomicFile.finishWrite`, including its commit/recovery path, or record the exact deterministic exercise limitation.
- **FR-003**: Reopen verification MUST confirm the envelope is valid and corresponds to the database state, preserve synthetic records, and fail closed for inconsistent or first-write state.
- **FR-004**: Previously accepted before-write, partial-write, and after-sync process-interruption evidence MUST be reused without unnecessary repetition.
- **FR-005**: Verification MUST use isolated synthetic storage and clean database, sidecar, AtomicFile and synthetic Keystore artifacts.
- **FR-006**: Production persistence, notifications and physical-device requirements MUST remain unchanged; SEC-008 remains pending.
- **FR-007**: No power-loss durability claim may be based on process termination evidence.

### Key Entities

- **Key envelope**: Encrypted database-key metadata protected by the Android Keystore wrapping key.
- **Synthetic encrypted database**: Isolated SQLCipher store containing only synthetic verification records.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Each requested operation boundary has either reproducible in-operation interruption evidence with successful reopen checks, or an exact limitation stating why that boundary cannot be exercised reliably with the current platform/harness.
- **SC-002**: All accepted prior interruption evidence remains intact and is not rerun without need.
- **SC-003**: No synthetic test artifact remains after any executed check.
- **SC-004**: SEC-002 status accurately reflects passed evidence and any unresolved boundary; no gate is opened.

## Assumptions

- The existing `AtomicFile`, Android Keystore, SQLCipher implementation and synthetic verification harness are authoritative.
- Existing documented C.3 interruption evidence is accepted and should be preserved.
- A simulated exception, forced close, or termination immediately before/after an operation is not evidence of interruption inside the operation.
- Exact interruption may remain unresolved if the existing public Android API and harness provide no reliable in-operation control point.
