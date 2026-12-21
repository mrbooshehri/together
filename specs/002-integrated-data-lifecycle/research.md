# Research: Integrated Encrypted Data Lifecycle Acceptance

## Decision: Reuse the current synthetic process-restart harness

- **Rationale**: `integration_test/storage/sqlcipher_domain_restart_app.dart` already seeds, edits/deletes, and verifies repository records across distinct app launches using an isolated key-vault namespace. SEC-019 names integrated process restart as a remaining evidence gap, so this is the smallest approved extension point.
- **Alternatives considered**: A new storage layer or test service would duplicate architecture; another one-process widget test cannot prove process-restart integrity.

## Decision: Treat canonical contracts and approved ADR/data-model rules as authority

- **Rationale**: Repositories exist for activity/action, partner preferences, Cycle, inventory, saved ideas, reminder, planning, availability, calendar source, goals, and messages. Existing integration tests already establish several isolated behaviors. The integrated matrix in `data-model.md` identifies the applicable rule for each and points to existing test evidence.
- **Alternatives considered**: Deriving delete behavior from table foreign keys alone could change or misstate approved retention policy; retesting every previously passed lower-level scenario would waste work.

## Decision: Keep diagnostics assertions synthetic and narrowly scoped

- **Rationale**: Current accepted evidence already inspected emulator log buffers for lifecycle success and a wrong-key failure, recording SQLCipher's generic page-authentication errors with no sentinel, Cycle data, notes, preference, or key bytes. The new pass should add only diagnostic coverage needed for the expanded integrated flow, and must distinguish test-path evidence from the still-gated production path in SEC-005.
- **Alternatives considered**: Enabling production storage to inspect production logs would violate the closed gate; logging full exception details would risk disclosing inputs.

## Decision: Reuse accepted backup/restore and cleanup boundaries

- **Rationale**: Portable backup/restore's actual SAF and process-interruption acceptance is already recorded. SEC-004/SEC-011 system backup/data-transfer evidence is separate and remains gated. The existing lifecycle test verifies cleanup of database, sidecar, envelope backup/new files in an isolated namespace; this evidence can be reused unless expanded artifacts are introduced.
- **Alternatives considered**: Repeating archive or Android Backup Manager flows is explicitly outside this deliverable and would neither close SEC-004 nor improve the scoped deletion evidence.

## Open technical questions

None. The current supported repositories, approved behavior, target emulator, and gates are identified in the repository requirements and this feature's data-model crosswalk.
