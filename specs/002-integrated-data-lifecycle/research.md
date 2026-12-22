# Research: Integrated Encrypted Data Lifecycle Acceptance

## Decision: Reuse the current synthetic process-restart harness

- **Rationale**: `integration_test/storage/sqlcipher_domain_restart_app.dart` already seeds, edits/deletes, and verifies repository records across distinct app launches using an isolated key-vault namespace. SEC-019 names integrated process restart as a remaining evidence gap, so this is the smallest approved extension point.
- **Alternatives considered**: A new storage layer or test service would duplicate architecture; another one-process widget test cannot prove process-restart integrity.

## Decision: Exercise the application provider and command boundary in a test-scoped container

- **Composition baseline**: `main.dart` constructs the normal `ProviderScope`; `databasePersistenceGateProvider` defaults to false and `DatabaseLifecycleNotifier.build` is inert. Scheduling, Recorded Actions, Message Treasury, Care and Ideas providers choose application-owned sessions while the gate is closed or demo data is active. Repository providers require both the gate and ready encrypted lifecycle state. With a ready database, no demo settings and a test-scoped gate override, application query providers and command providers select the existing repository adapters.
- **Bounded integration**: The target workflow shares an existing synthetic Occasion among a Plan anchor, a Message Treasury record and an Event Reminder. Its Recorded Action references both a PlanStep and ReminderOccurrence. The test uses existing application-facing stream/query providers and command classes rather than direct repository calls for these records.
- **Known disconnected path**: `MessageReminder` schedule records are owned by `SchedulingApplicationSession`; there is no encrypted repository contract. The provider still observes that session, and persistent `SchedulingCommands` returns `unsupportedOperation` for message-reminder mutations. This bounded deliverable does not invent a persistence policy or schema for that separate record type.
- **Boundary**: The gate override is confined to the synthetic test container and uses `MethodChannelDatabaseKeyVault.synthetic`. The default provider and normal Together composition remain closed and unchanged. Existing process-restart, 12-repository lifecycle, backup/restore and security evidence is reused without rerun.
- **Alternatives considered**: Opening the normal application gate or migrating MessageReminder storage would expand production data policy and acceptance scope. Testing repositories directly would fail to prove that application providers choose them.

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
