# Feature Specification: Integrated Encrypted Data Lifecycle Acceptance

**Feature Branch**: `002-integrated-data-lifecycle`

**Created**: 2026-12-21

**Status**: In progress — integrated repository lifecycle and application-composition integration are verified at the isolated synthetic boundary; production-path acceptance remains gated

**Input**: User description: "Complete the outstanding emulator-verifiable integrated data lifecycle work required by SEC-019, including the related SEC-005 and SEC-006 diagnostic and lifecycle evidence. Reuse existing SQLCipher repositories, canonical data ownership, lifecycle coordinator and isolated synthetic verification harness. Verify approved deletion and retention rules for every currently supported persistent personal-data domain, canonical relationships and foreign-key integrity following deletion and retention, unrelated-record isolation, Cycle consent/concealment/withdrawal/deletion rules, process-restart integrity, sensitive-content-safe diagnostics, and synthetic database/storage-artifact cleanup. Preserve completed backup/restore evidence, keep production persistence and notifications disabled, and leave all other security gates separately tracked."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Preserve encrypted domain state across restart (Priority: P1)

The owner needs evidence that approved synthetic domain changes remain coherent after a real application-process restart, without enabling application persistence for personal data.

**Why this priority**: Integrated persistence and recovery behavior is the central evidence gap before any production persistence decision.

**Independent Test**: Exercise the existing isolated encrypted-storage harness on the existing Android emulator in separate application launches, then compare repository results and database integrity after reopen.

**Acceptance Scenarios**:

1. **Given** a fresh isolated namespace and explicit synthetic verification authorization, **When** representative records and canonical links are written through their current repositories and the app process is restarted, **Then** the records and links reopen unchanged and remain encrypted.
2. **Given** an encrypted synthetic database with supported domain records, **When** approved edits, deletion and retention operations run and the process is restarted, **Then** the post-restart repository state matches each domain's approved behavior and foreign-key checks report no violations.
3. **Given** Plans, Reminders, Recorded Actions and Message Treasury are accessed through their application provider and command boundaries in an isolated synthetic repository scope, **When** records are created and edited across distinct app-process launches, **Then** later application reads recover the edits and preserve their canonical links; application-command deletion removes the linked records and cleanup removes only the synthetic namespace.

---

### User Story 2 - Apply deletion and retention without collateral loss (Priority: P1)

The owner needs each supported persistent personal-data repository to honor its approved deletion and retention rules while preserving records in unrelated domains.

**Why this priority**: Incorrect deletion or cross-domain loss can irreversibly remove user data or retain data the owner explicitly removed.

**Independent Test**: Seed synthetic records and canonical relationships in every current persistent repository, execute its supported deletion and retention operations, and assert both affected and unrelated records through repository APIs.

**Acceptance Scenarios**:

1. **Given** synthetic records in each current persistent domain, **When** each approved deletion/retention operation is applied, **Then** deleted records, retained history, snapshots and canonical links match the approved domain rules, and unrelated-domain sentinels remain intact.
2. **Given** Cycle consent, settings, and records, **When** consent is withdrawn, Cycle history alone is deleted, and all Cycle data is deleted in their distinct operations, **Then** processing is disabled on withdrawal, history-only deletion preserves consent and settings, full deletion clears Cycle records/settings/consent, and unrelated records remain.
3. **Given** the resulting domain state, **When** canonical references and foreign-key integrity are inspected after each deletion/retention boundary and after reopen, **Then** references remain valid or are preserved only where the approved model explicitly allows historical snapshots, with no foreign-key violations.

---

### User Story 3 - Keep lifecycle diagnostics safe and remove test artifacts (Priority: P1)

The owner needs evidence that successful and failed encrypted lifecycle operations do not expose personal content or storage secrets, and that isolated synthetic test artifacts are removed afterward.

**Why this priority**: Diagnostics and test cleanup are part of the security boundary for encrypted local data.

**Independent Test**: Use unique synthetic sentinel values, exercise representative success and typed failure paths, inspect relevant emulator log buffers, then run namespace cleanup and confirm the synthetic database and associated storage artifacts are absent.

**Acceptance Scenarios**:

1. **Given** synthetic values and a successful lifecycle operation, **When** relevant logs and diagnostics are reviewed, **Then** no synthetic content, Cycle values, notes, preferences, key material, envelope bytes, or passphrases appear.
2. **Given** a representative encrypted-database failure, **When** the failure is surfaced and logs are reviewed, **Then** the failure remains typed/sanitized and no sensitive synthetic value or key material appears.
3. **Given** a completed isolated test namespace, **When** its documented cleanup runs, **Then** database, WAL/SHM/journal, key-envelope, backup, temporary, and other associated synthetic artifacts are removed without touching other namespaces or application data.

### Edge Cases

- A deletion operation fails partway through a transaction: all affected domain records and relationships remain at the pre-operation state.
- Cycle withdrawal or deletion fails: consent, tracking settings, and records remain mutually consistent; no later grant is implicitly attached to legacy records.
- A plan/activity/message relationship is deleted: approved immutable snapshots and independent records remain, and intentionally retained historical identifiers are not mistaken for broken foreign keys.
- A database or repository open fails: diagnostics expose only safe failure classification, not input data or cryptographic material.
- Cleanup encounters an unrelated namespace: only the current synthetic namespace and its associated artifacts are removed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Verification MUST use the existing lifecycle coordinator, encrypted repositories, canonical ownership rules, and isolated synthetic namespace. No application runtime dependency, new storage architecture, production persistence, or notification delivery may be introduced or enabled.
- **FR-002**: The inventory under test MUST cover every currently supported persistent personal-data repository: activity definitions, recorded actions, partner preferences, Cycle data and consent, care inventory, saved ideas, reminders and their history, planning and occasions, availability, calendar-source configuration, personal goals, and personal messages/categories.
- **FR-003**: For each listed repository, verification MUST exercise the supported deletion and retention behavior that has an approved canonical rule, and MUST assert any deliberately unsupported deletion behavior without inventing a new policy.
- **FR-004**: Verification MUST assert canonical ownership and relationship outcomes, including immutable activity/plan/action snapshots, linked records, reminder history, and retained/deleted child rows as required by approved rules.
- **FR-005**: Deleting or retaining records in one domain MUST NOT unintentionally delete or alter unrelated domain records; synthetic sentinels MUST prove isolation.
- **FR-006**: Cycle consent grant, withdrawal, processing eligibility, settings, history-only deletion, and full Cycle-data deletion MUST remain distinct and follow approved rules. Withdrawal disables processing; deleting history preserves consent/settings; full deletion clears Cycle records, settings, and consent without deleting unrelated-domain data.
- **FR-007**: Foreign-key integrity and canonical relationship validity MUST be checked after relevant successful deletion/retention operations and after encrypted database reopen. Transaction failures MUST leave the affected aggregate coherent.
- **FR-008**: Representative successful and failed lifecycle diagnostics MUST be inspected for sensitive content, including synthetic values, Cycle data, notes, preferences, passphrases, keys, and envelope bytes. Safe typed failure information may remain available.
- **FR-009**: Synthetic cleanup MUST remove the current namespace's encrypted database and applicable sidecars, envelope/backup/temporary storage artifacts, and verification markers; it MUST preserve unrelated namespaces and installed application data.
- **FR-010**: Previously accepted backup/restore, authentication, and unrelated security evidence MUST be reused rather than rerun or reopened without a directly related defect. No new backup/restore workflow is in scope.
- **FR-011**: SEC-002, SEC-004, SEC-008, SEC-009, physical-device requirements, and other separately tracked gates MUST retain their existing status. Evidence in this deliverable MUST NOT be used to infer their completion or open the production persistence gate.
- **FR-012**: Application integration evidence MUST exercise normal read/write provider and command boundaries for Plans, Reminders, Recorded Actions and Message Treasury against the existing encrypted repositories, using only an isolated synthetic key-vault namespace and test-scoped persistence authorization.
- **FR-013**: The default Together application persistence gate MUST remain false. Repository integration evidence from the isolated synthetic test scope MUST NOT imply that normal workflows are already durable or open the production persistence gate.

### Key Entities *(include if feature involves data)*

- **Persistent personal-data domain**: A current canonical repository-owned collection such as actions, preferences, Cycle data, plans, reminders, inventory, messages, or goals.
- **Canonical relationship**: An approved reference between domain records, with explicitly defined ownership, deletion, retention, and snapshot behavior.
- **Cycle consent event**: A separately retained grant or withdrawal that controls eligibility for Cycle processing and is independently removable only through full Cycle-data deletion.
- **Synthetic namespace**: An isolated verification identity for encrypted database, key-envelope, and associated temporary artifacts.
- **Lifecycle diagnostic**: A safe observable outcome of initialization, repository access, failure, cleanup, or process restart that must not reveal sensitive values.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All 12 current persistent repository areas named in FR-002 have at least one integrated synthetic assertion for their supported retention/deletion behavior, with explicit pass/fail evidence.
- **SC-002**: Every approved Cycle consent and deletion mode passes its distinct behavior checks, with unrelated-domain sentinels retained.
- **SC-003**: Every in-scope foreign-key check after lifecycle operations and reopen reports zero violations; every required canonical reference/snapshot assertion passes.
- **SC-004**: Every surviving, edited, and deleted synthetic sentinel has the expected state after an actual application-process restart.
- **SC-005**: Relevant success and failure log buffers contain none of the synthetic sensitive sentinels or key/passphrase/envelope values.
- **SC-006**: Cleanup leaves no current-namespace database, sidecar, envelope, backup, temporary, or marker artifacts and does not remove another namespace.
- **SC-007**: Existing production persistence and notification gates remain closed, and separately tracked security requirements retain their prior statuses.
- **SC-008**: One representative Plans–Reminders–Recorded Actions–Message Treasury workflow can create, edit, recover after actual app-process restart, validate canonical relationships, and delete records through application-facing providers/commands in isolated encrypted synthetic storage; the default production gate remains closed.

## Assumptions

- Existing repository contracts, approved data-model decisions, and `SECURITY_BACKLOG.md` define deletion and retention behavior; this deliverable does not invent new domain policy.
- All personal data used in verification is synthetic. Repository harness gate overrides are limited to isolated test namespaces and do not alter normal app startup or production configuration.
- Runtime evidence uses the existing Android emulator and process-restart harness. Physical-device, power-loss, full production-path, and other separately gated acceptance remains outside this deliverable.
- Completed portable backup/restore and process-interruption evidence is accepted at its documented boundary and is not repeated here.
