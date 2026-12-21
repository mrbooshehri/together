# Feature Specification: Dependency Integrity and Provenance Acceptance

**Feature Branch**: `003-dependency-provenance`

**Created**: 2026-12-21

**Status**: Draft

**Input**: User description: "$speckit-specify Start C2 — Dependency integrity and provenance acceptance (SEC-008). Baseline: 18acf7f. Review existing evidence and exact locked dependencies. Identify unresolved Pub, Maven and native build artifacts used by Together. Preserve verified SQLCipher and OpenSSL provenance. Obtain independent integrity/provenance evidence through trusted official upstream sources where available. Compare exact versions and artifact bytes against inputs actually used. Document verified artifacts and precise unresolved artifacts and provenance limitations. Do not upgrade or replace dependencies, add unapproved mirrors, weaken checks, treat same-source checksums as independent provenance, claim without evidence, accept residual risks, repeat unavailable-source attempts, alter production persistence/notifications, or reopen C1/C2 lifecycle verification. Use Spec Kit workflow; update security backlog, plan, progress, handover; commit/push; stop without C3 or gate activation."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Verify exact locked dependency inputs (Priority: P1)

The owner needs evidence that the dependency artifacts used by Together match exact locked versions and bytes obtained independently from trusted official upstream sources where available, so an integrity claim does not rely on the same mirror or cache that supplied the original input.

**Why this priority**: SEC-008 is a mandatory security gate before personal-data persistence; a false or unsupported provenance claim would undermine that gate.

**Independent Test**: Inventory locked Pub dependencies, Maven artifacts used by the Android build, and pinned native/toolchain inputs. For each artifact, compare exact version and bytes against an independently obtained official source or record it unresolved with the exact limitation and shortest next action.

**Acceptance Scenarios**:

1. **Given** an exact dependency or artifact used by the checked-in project, **When** its lock/source, local input, and independent official upstream evidence are compared, **Then** the evidence table identifies the exact version, original source, independent verification result, and PASS or UNRESOLVED status.
2. **Given** an artifact whose original source is a mirror/cache or whose official source provides no independently trustworthy evidence, **When** available official upstream evidence is checked once, **Then** the artifact is not marked PASS without a byte-level or authenticated provenance match, and its remaining action is stated precisely.
3. **Given** previously verified publisher-signed SQLCipher and OpenSSL source inputs, **When** SEC-008 is reconciled, **Then** their existing evidence is preserved without reinterpreting same-host output hashes as independent publisher provenance.

---

### User Story 2 - Preserve the security boundary and close with precise evidence (Priority: P1)

The owner needs the SEC-008 result reflected in the authoritative security and closure records while all other security gates and the production persistence boundary remain unchanged.

**Why this priority**: Dependency evidence must be traceable and must not silently authorize production storage or notifications.

**Independent Test**: Review the updated SEC-008 row, C2 checklist, progress, handover, and convergence result against the evidence table and the approved constitution.

**Acceptance Scenarios**:

1. **Given** verified and unresolved artifact findings, **When** closeout records are updated, **Then** each claim is backed by the evidence table and unrelated SEC-002/004/009 and lifecycle evidence retain their prior status.
2. **Given** an unresolved artifact or provenance limitation, **When** the deliverable ends, **Then** SEC-008 remains OPEN and no residual risk is accepted on the owner's behalf; production persistence and notifications remain disabled.

### Edge Cases

- An official registry exposes a checksum but the exact downloaded bytes cannot be compared; the registry checksum alone is not represented as an independent byte match.
- A mirror-resolved artifact cannot be found in an official upstream repository at the exact version; record its coordinates, current source, and shortest remaining action without substituting a version or repository.
- Native compiled output is locally reproducible or hash-traced but has no independent build attestation; distinguish source signature verification, local build traceability, and cross-machine reproducibility.
- A required upstream endpoint is unavailable; make one bounded attempt, record the endpoint and result, and do not retry absent new evidence.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The inventory MUST include exact locked Pub packages and checksums, Android Maven artifacts actually used by the project, Gradle/toolchain inputs, and native build inputs; project-owned path dependencies MUST be identified separately.
- **FR-002**: Each reported artifact MUST state its exact version, existing acquisition/source path, evidence used for independent verification, and PASS or UNRESOLVED result.
- **FR-003**: PASS MUST require an exact version match and evidence independent of the original mirror/cache, including a byte comparison or authenticated publisher/source provenance appropriate to that artifact. A same-source checksum, TLS transport alone, or local repeat hash MUST NOT be presented as independent publisher verification.
- **FR-004**: The investigation MUST preserve the existing publisher-signature and pinned-hash evidence for SQLCipher 4.21.0 and OpenSSL 4.1.1 and distinguish it from generated native library identity, packaging traceability, and cross-machine reproducibility.
- **FR-005**: The investigation MUST NOT change dependency versions, replace artifacts, add or reconfigure mirrors, weaken verification, or accept residual risks.
- **FR-006**: Unavailable or insufficient provenance MUST be reported with the exact artifact, reason independent verification is unavailable, and the shortest remaining action; unavailable upstream endpoints MUST not be retried without new evidence.
- **FR-007**: Closeout MUST update `docs/development/SECURITY_BACKLOG.md`, `docs/development/DEVELOPMENT_PLAN.md`, `PROGRESS.md`, and `docs/development/HANDOVER.md` with the concrete evidence and limitations.
- **FR-008**: SEC-008 MUST remain OPEN unless every mandatory in-scope provenance requirement is actually satisfied. SEC-002, SEC-004, SEC-009, SEC-019, all other requirement states, production persistence, and notifications MUST remain unchanged.
- **FR-009**: No C1 authentication or C2 integrated lifecycle workflow may be reopened or rerun; this deliverable MUST stop before C3 or production gate activation.

### Key Entities *(include if feature involves data)*

- **Dependency artifact**: A versioned Pub package, Maven module, native source archive, generated native output, or build tool input used by the project.
- **Existing source**: The repository lock/configuration, mirror/cache, signed input location, or toolchain installation from which the current build obtained an artifact.
- **Independent verification evidence**: A trusted official upstream artifact or authenticated publisher statement, compared against the exact locked/local input through a documented method.
- **Provenance limitation**: A missing, inaccessible, unauthenticated, or non-independent evidence link that prevents a PASS claim.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every exact locked Pub dependency and every Android/native build artifact in the bounded inventory has an explicit exact-version and source entry in the evidence table.
- **SC-002**: Every PASS entry has a recorded independent official-source or authenticated publisher evidence path and an exact byte/version comparison; entries without this evidence are UNRESOLVED.
- **SC-003**: Every UNRESOLVED entry states the exact artifact, the missing evidence, and one shortest remaining action, without speculative retries or substitutions.
- **SC-004**: SQLCipher and OpenSSL source-signature evidence remains preserved, and no unrelated security status, dependency version, mirror configuration, or production gate changes.

## Assumptions

- The committed Pub lockfile, Gradle configuration, native build script, existing SEC-008 record, and local build inputs define the inventory boundary.
- Official Pub, Google Maven, Maven Central, Android/Gradle, and upstream publisher sources may be consulted where they are the actual trusted upstream for an artifact.
- Only existing local data and read-only upstream retrieval are used; no unapproved mirror or new dependency is introduced.
- An unresolved result is an acceptable honest deliverable outcome; this task does not authorize owner risk acceptance or a production gate change.
