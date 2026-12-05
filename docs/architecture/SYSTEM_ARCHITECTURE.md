# System architecture

Proposed layers: presentation → application → pure Dart domain; data and platform adapters implement contracts at the boundary. Stages 3.5.B and C add gated Drift repository adapters for Activities/Recorded Actions and Preferences/Care/Ideas on the encrypted database foundation. The production persistence gate remains closed, so normal startup and feature UI still use session state. No server is planned.

```mermaid
flowchart LR
 UI[Presentation] --> App[Application]
 App --> Domain[Pure Dart domain]
 Data[Local data adapter] --> Domain
 Platform[Platform adapters] --> App
```

## Proposed event flow

```mermaid
flowchart LR
 Action[User action or OS event] --> App[Application service]
 App --> Domain[Pure Dart policy]
 Domain --> Result[Recommendation or plan]
 Result --> Store[Encrypted local repository]
 Result --> Reconcile[Notification reconciliation]
```

The application shell and feature UIs and in-memory domain/session models are implemented. Stage 3.5.A defines storage-independent repository contracts across the approved domains; Stage 3.5.B implements Activities/Recorded Actions and Stage 3.5.C implements Preferences/Care/Ideas. No feature migration or normal-mode repository access is enabled, and no real personal data is stored.

## Stage 3.5.C — implemented repository boundary

The physical schema is Drift `user_version=3`: schema v2 Activities/Recorded Actions plus v3 Partner Preferences, Cycle consent/history/settings, Care inventory and Saved Ideas. The v2-to-v3 upgrade is transactional; v1 upgrades apply both schema edges in one transaction. Foreign keys, normalized contexts, SQL uniqueness/checks, consent sequence/immutability triggers and inclusive cycle-date overlap guards enforce persisted invariants alongside pure-Dart validation.

Partner preferences remain one shared store. Care inventory has a dedicated canonical inventory repository. Generic Care suggestions and Care activity definitions do not become personal records through this work. Cycle recording requires tracking plus a verified consent grant explicitly associated with the record. A grant does not automatically re-enable tracking; withdrawal disables processing but retains history; history deletion is separate from all-Cycle-data deletion. Saved ideas remain independent and do not create plans, reminders or actions.

Riverpod providers bind these repositories only after the existing lifecycle is ready and the persistence gate is enabled. The gate remains false and app startup is inert. Integration evidence uses synthetic encrypted databases only; no current feature UI/session is migrated. Consent withdrawal cannot yet invalidate persisted pending reminder work because the reminder repository is deferred to Stage 3.5.D. SEC-008, ARM64, physical-device, actual backup/restore and other applicable acceptance gates remain open as tracked; this stage does not change their status.

## Stage 3.5.A — repository boundary and injection convention (historical acceptance)

The pure-Dart `repository_contracts.dart` owns typed repository interfaces and failure codes. It depends only on canonical domain types. Expected absence is a nullable ID lookup; stream queries start with a current immutable snapshot and then emit changes; expected adapter failures use safe typed codes without raw SQL, paths, platform exceptions or personal values. Unexpected defects are not converted into success or empty results. Domain adapters preserve canonical IDs, creation instants, stable taxonomy codes and null-versus-zero semantics.

Riverpod remains outside the domain. Storage-side repository providers are manually declared for the repository interfaces and independently overridable in fresh `ProviderContainer`/`ProviderScope` test scopes. Their defaults check `repositoryAccessGuardProvider` and fail closed as unconfigured; they do not bind concrete implementations. Persistent adapters must check the guard immediately before accessing the database. It reads the existing `databasePersistenceGateProvider` and `databaseLifecycleProvider`; the persistence gate remains closed by default, and neither provider opens storage during ordinary startup.

Individual repositories own only documented aggregate writes. Cross-repository work must use an explicit application command contract and a single database transaction when atomicity is required; `CompleteAndLogPort` is the established plan-completion/action-log example. No general unit-of-work API or generic CRUD repository was added. `AppearanceSettingsStorage` remains the isolated non-sensitive appearance setting path. C.4 closes selected replay and process-interruption checks only; see `SECURITY_BACKLOG.md` for remaining gates before personal-data persistence.

## Stage 2 completion boundary and Stage 3 direction

Stage 2 closes with the approved Today, Calendar, Daily Agenda, Care and Insights UI plus in-memory personal data. The shell's `IndexedStack` preserves destination branches while the process runs; it is not persistence. Stage 3.2 moves the existing shared sessions under the application ProviderScope. Care receives the same cycle, inventory, preference and activity session owners for its Overview and secondary pages. Insights calculates from explicitly supplied action/reminder records and an application-owned session-only goal collection. Today and Daily Agenda share one application-owned demo schedule session; there is no production schedule query. These are functioning UI/session flows, not a production data architecture.

The ten Stage 2.2 architecture principles are recorded in `docs/adr/DECISIONS.md`: shared app-level state/repository contracts; one general activity library with contextual Care views; separate activity definitions and historical action records; shared partner preferences; one scheduling query service; derived analytics; encrypted personal database; incremental migration; preservation of the accepted UI/shell; and deferral of advanced Insights. They guide Stage 3 but do not indicate these capabilities already exist.

The active product target is Android-only; the existing iOS scaffold is retained but inactive. Flutter remains the UI framework and Kotlin is reserved for Android-specific integrations. Riverpod with manually declared providers and `shared_preferences` for appearance are implemented for Stage 3.2. Stage 3.4.B selected an evaluated baseline of Drift 2.35.4, locally compiled SQLCipher 4.21.0/OpenSSL 4.1.1, and a native Kotlin Android Keystore envelope for a random 256-bit database key. This selection does not mean a production database, storage-backed repository, key lifecycle or sensitive-data persistence has been implemented. Before sensitive data is persisted, fail-closed initialization/replay handling, key memory exposure, metadata durability, backup exclusion, consent/data lifecycle, logging and deletion gates must pass. See `docs/development/SECURITY_BACKLOG.md` and `docs/product/ROADMAP.md`.

Native calendar integration, production notification scheduling, action/reminder logging, rule-based planning and persistent analytics remain absent. Debug fixtures are gated by the shared build-mode-aware configuration; profile/release rejection has helper-level tests but no compiled-application verification. Stage 2.4 implementation/test results are recorded in `docs/product/ACCEPTANCE_CRITERIA.md` and are not production architecture acceptance.

Stage 3.4.C.1 completes the native build integration: the app packages locally built SQLCipher libraries for arm64-v8a and x86_64, loads Android `libsqlcipher.so` explicitly, and checks SQLCipher/SQLite versions in memory before `runApp`. The debug APK passed 16 KB ZIP and ELF alignment checks and launched on the x86_64 16 KB emulator. Google Maven artifacts were resolved through the existing user-local mirror after direct official URLs returned HTTP 404; their integrity remains open under SEC-008. C.1 creates no database and does not authorize personal-data persistence.

## Cycle session integration — Phase 3.4.4

`ApplicationSessions` creates and owns one `CycleSession` inside the application provider scope. The shell injects that same instance into `CarePage`, which passes it to `CycleDetailsPage` and `CycleSettingsPage`; Cycle History remains a destination within Cycle details. Care Overview, Cycle calendar, History, and settings therefore observe the same in-memory records and settings across shell navigation. History deletion clears cycle records only; consent/tracking state, privacy preference, estimate preference, preparation setting, and unrelated Care inventory/preferences are separate and retained.

Normal mode creates a default empty `CycleSession` (tracking disabled and consent false). Synthetic records are created only by the debug-only `SHOW_CARE_DEMO`/`CARE_DEMO_STATE` fixture path. There is no persistent cycle repository and a process restart discards records, settings, and consent authorization.

Lightweight integration review (2026-12-01): the two settings entry points (Care Overview and Cycle details) intentionally push the same settings page with the same session; Cycle History is not duplicated as a top-level destination. No Care-feature TODO/FIXME/HACK markers were found. `typicalCycleLength` and `typicalPeriodDuration` remain declared as legacy fields and are not read by active estimate calculations. The current limitation is session-only ownership and lifecycle, not duplicated session state.

## Care activity library integration — Phase 3.4.5

`ApplicationSessions` constructs one `CareActivitySession` and owns its lifetime. In debug Care demo mode it initializes from fictional fixtures; normal mode initializes empty. The Care Overview summary reads counts from that instance. Its action pushes `CareActivitiesPage` with the same instance; the secondary page does not create another session or permanent shell destination. The application provider scope and shell keep the instance alive across Care-internal navigation and switches between permanent destinations for the process lifetime. The library route hides the floating dock and returns to the previous Care scroll position.

Creation, edit, availability, duplication, and deletion mutate this shared in-memory session. The Overview rebuilds after the library route returns. Duplicate drafts remain detached until Save. Cancelled duplicate and delete-confirmation flows do not mutate saved entries. “Available for planning” is not a planning decision: there is no eligibility evaluator, recommendation engine, schedule, reminder, or historical activity log in this architecture.

Milestone F source review found no Care activity TODO/FIXME/HACK markers, second session owner, or duplicate library route. Activity notes and period-specific names are omitted from the Overview summary; demo examples are debug-only; normal-mode activities start empty.

### Deferred Care activity production capabilities

Activities are not persisted. Persistent encrypted storage, authentication/security integration, production data lifecycle and secure deletion, actual planning eligibility evaluation, reminder and schedule integration, and activity history are future work requiring separate decisions. Demo fixtures are debug-only; normal mode creates no fictional personal activities.

## Phase 2 application shell

Phase 2 uses Flutter Navigator instances inside an IndexedStack: each destination owns an independent branch and inactive branches have tickers disabled. The four route identifiers are /today, /calendar, /care and /insights. Typed quick-action and profile identifiers lead only to placeholders. A root modal sheet precedes branch pop; otherwise back returns through tab history and exits normally at the Today root. Repeated selected-tab taps do nothing. Flutter built-ins avoid a new routing package; notification and external deep-link dispatch remain future work. Stage 3.2 persists only non-sensitive appearance mode; missing or invalid settings default to System.

## Insights analytics — Phase 3.5.1

The Insights shell destination hosts one `InsightsPage` in its existing IndexedStack branch. Its local selected reporting period and chart/heatmap selection remain widget-owned; `PersonalGoalSession`, demo fixture and clock are supplied from application scope. Switching tabs does not introduce another Insights route or store. The page accepts action/reminder history and coverage, then calls the pure-Dart `InsightsAnalyticsCalculator`; goal previews use `InsightsGoalCalculator` over explicit action records and each goal's own frequency window. Presentation owns period selection and visual state; analytics calculations do not import Flutter.

The shell currently supplies no production action or reminder source. In normal mode, unavailable history is represented as unavailable rather than an invented empty dataset, and the goal list starts empty. `SHOW_INSIGHTS_DEMO` is a debug-only gate for isolated fictional action/reminder fixtures and goals. Nothing is persisted or automatically logged. No planning, reminder scheduler, consent/data lifecycle integration, or production analytics repository is part of this milestone.

## Stage 3.2 application-state boundary

One `ProviderScope` wraps the app. Manually declared Riverpod providers own the injectable clock, immutable `DemoSettings`, `ApplicationSessions` and `AppearanceController`. `ApplicationSessionsNotifier.refresh()` emits a new revision while retaining session identity, making mutations reactive across destinations without replacing mutable session objects. Application-level sessions are Agenda, Care (Cycle, inventory, preferences, Care activity library and demo checklist state), and Insights goals/demo history. Today and Daily Agenda share the same `AgendaSession`. Presentation-only filters, expanded cards, scroll position, form drafts, selected dates/periods, chart/heatmap selection and animation state stay in widgets.

`AppearanceSettingsStorage` isolates platform storage behind an injectable interface. The production adapter uses `SharedPreferencesAsync` for only System/Light/Dark mode. Startup waits for an initial read before constructing the themed MaterialApp, preventing an incorrect-theme app flash. Invalid/unavailable reads safely resolve to System. Theme mode changes are immediate; best-effort writes are serialized and failures do not crash the app or undo the active mode. Root `TogetherApp` accepts storage/clock/demo overrides for deterministic tests. Provider containers are isolated per app/test. The app-level session objects hold no plugin subscription or disposable native resource; the Riverpod appearance notifier follows its provider container's lifecycle.

This boundary does not introduce repositories, personal-data persistence, sensitive-data backups, encryption, secure key management or data lifecycle controls. All personal feature sessions reset on process recreation. Appearance mode is the only persistent application setting.

## Stage 3.3.C.2 — canonical contracts without migration

Pure-Dart value contracts now cover action history/corrections, plans and steps, occasions, reminder definitions/occurrences/outcomes, shared partner preferences, cycle consent and deletion semantics, inventory, availability, calendar source configuration and transient event projections, saved ideas, and canonical personal goals. They use C.1 values and do not import Flutter, Riverpod, Drift, or Android APIs. Existing application providers and feature sessions remain the UI's owners; C.2 adds no repository implementation, session adapter, persistence, notification delivery, planner, calendar discovery, or security capability. A domain contract must not be interpreted as feature availability or durable data ownership.

Correction chains expose one effective action/outcome while retaining prior versions in memory; analytics consumes effective recorded actions only. Plan complete-and-log is an idempotency-keyed port contract, not an implemented transaction. Plan steps retain explicit sequence order, and external event changes require review of approved/active plans; event removal does not delete the Together plan. Consent history deterministically orders same-instant events and treats unknown legacy provenance as non-authorizing. Cycle withdrawal disables tracking and preserves records; deleting history preserves settings/consent, and deleting all Cycle data clears all Cycle state. Availability is conservative and never guarantees partner availability. Calendar source records describe scoped Android provider configuration; actual event contents are transient projections. Reminder contexts that require Cycle consent are invalidated on withdrawal. None of these contracts resolves IANA timezone rules or DST.

Stage 3.3.C.3 adds explicit versioned entity-specific JSON contracts for canonical persistable values, plus narrow, non-writing compatibility adapters. Serialization remains independent of Drift/SQLite and is not persistence. Unsupported schema versions preserve raw payloads in explicit exceptions; unknown closed enum codes fail instead of defaulting. External calendar content, Insights reports, and query results remain transient or derived.

Canonical compatibility adapters are opt-in only. They require a source classification, exclude demo fixtures, and report missing identifiers, timestamps, consent provenance, action snapshots or reminder delivery history rather than fabricating them. They do not execute at startup and do not move application session ownership. Cycle records now retain an optional authorizing consent-event ID; unlinked legacy records remain ineligible even after a later consent grant.

Shared partner preferences expose a conservative boundary predicate for future eligibility checks: an explicit, unexpired boundary only blocks its matching context. Likes and dislikes do not create hard eligibility rules. No planner currently consumes this predicate.

The focused audit corrected two domain gaps: overnight availability now includes both the evening and after-midnight segments; and skipping a required plan step records explicit approval, which can satisfy dependencies while remaining visible as skipped. Material plan revisions now reject terminal plans. Dependency graphs reject mismatched or incomplete runtime step snapshots. These are pure-Dart rules, not storage transaction guarantees.

At C.3 close, the product schema remained a conceptual readiness matrix in `DATA_MODEL.md`. Stage 3.5.B now adds only the Activities/Recorded Actions tables and repositories; there is still no feature migration, durable production personal data, Android calendar API, notification scheduler, actual IANA/DST resolver, or secure-deletion guarantee. The selected encrypted storage foundation exists, but applicable security gates remain prerequisites before sensitive persistence. No persistent dataset from earlier releases needs migration. Any later live-session handoff requires an explicit idempotent and verified process.

## Stage 3.3.C.1 — shared domain foundations

The pure-Dart domain now owns common identity/time/taxonomy value types and the shared `ActivityDefinition`/`ActivitySnapshot` contracts (`apps/mobile/lib/domain/value_types.dart`, `activity_definition.dart`, `activity_snapshot.dart`). Care's existing category/context enums are a presentation compatibility adapter (`features/care/care_activity_adapter.dart`); `CareActivitySession` is still the sole mutable activity-library owner, and its Riverpod/application lifetime is unchanged. The Care form/session bridge converts local form timestamps to `UtcInstant` and creates UUIDv4 identifiers using secure randomness.

These are in-memory domain foundations with explicit serialization contracts, not a repository or persisted schema. C.2 now attaches snapshots through the canonical `RecordedAction` value, but there is still no production action logger or stored history. Timezone identifiers receive structural validation only; there is no IANA rule database, daylight-saving resolver, or scheduled local-time policy implementation. Personal activity data and notes remain nonpersistent.

## Stage 3.4.B — selected storage architecture

The selected evaluated baseline is Drift 2.35.4 over SQLCipher 4.21.0 with OpenSSL 4.1.1, using locally compiled native libraries from publisher-signature-verified sources for source-to-output traceability. C.1 adds Drift/sqlite3 dependencies and the verified Android source-build integration; Gradle packages arm64-v8a and x86_64 libraries from ignored build output. The sqlite3 hook explicitly loads Android `libsqlcipher.so` and disables package-binary fallback. Startup checks the in-memory SQLCipher 4.21.0 / SQLite 3.54.1 engine before the shell. This check creates no file-backed database. Kotlin owns the device-bound Android Keystore envelope around a random 256-bit database key. Flutter Secure Storage is not used for database keys; SQLite3MultipleCiphers and package-provided encryption binaries were not selected. These are architecture decisions and C.1/C.2 implementation evidence, not production persistence or security acceptance.

## Stage 3.4.C.2 — native key-envelope boundary (implemented; no database)

`AndroidDatabaseKeyVault` stores a version-1 AES-256-GCM envelope under `Context.noBackupFilesDir/together/private-data-v1/`. Its wrapping key is a non-exportable Android Keystore AES key configured for GCM with randomized encryption. The envelope authenticates its format version, app package and alias as associated data. `AtomicFile` writes the envelope and syncs before commit. No key-state journal is written or read, so a replayed `KEY_READY` marker is not authority to create a database.

Fresh initialization is a separate explicit call and succeeds only when the database path, envelope and Keystore alias are all absent. Existing-key retrieval requires both an envelope and an existing database file. Any partial combination fails closed without replacement, reset or plaintext fallback. The vault does not create or open a database and is not wired to persist application records. C.3 must make the SQLCipher open/create operation respect this boundary: on a new install create the envelope then initialize the database in the same controlled lifecycle; after a crash or any envelope/database mismatch, do not auto-create or overwrite, and require reviewed recovery. SQLCipher open/integrity failure must never fall back to an empty database. In-process initialization is serialized using a shared lock; no cross-process guarantee is claimed.

`DatabaseKeyMaterial` exposes the key only through a callback-scoped temporary `ByteArray`, clears that copy after each callback, and clears its retained buffer when closed. This minimizes lifetime but does not guarantee JVM/native provider zeroization. The envelope and future database path are below Android's no-backup directory; actual Android backup/restore and database exclusion remain open. No anti-rollback protection, key rotation/recovery, database schema, repository, or personal-data persistence is implemented.


## Stage 3.4.C.3 — encrypted database foundation (implemented; persistence gate closed)

At C.3 acceptance, `TogetherFoundationDatabase` defined only `storage_metadata` at schema version 1. Stage 3.5.B advances the schema to version 2 with the Activities and Recorded Actions tables and an explicit transactional v1-to-v2 migration. Fresh creation remains transactional; unsupported, partial or forward `user_version` values fail without destructive migration. `SqlCipherDatabaseOpener` uses the approved Android sqlite3 hook, verifies the pinned engine before file access, opens existing files in read/write-existing mode, and applies the short-lived 32-byte key through `sqlite3_key` before any schema statement. It verifies `cipher_version`, SQLCipher integrity, the foundation marker, non-plaintext database header, and the active foreign-key, temporary-storage, synchronous, secure-delete and WAL settings. There is no ordinary SQLite fallback.

One Riverpod `DatabaseLifecycleNotifier` owns a serialized coordinator. Its persistence gate defaults false; merely constructing the provider or launching the app reads/writes no personal storage. Fresh creation additionally requires explicit authorization and refuses the database, WAL, SHM, rollback-journal, master-journal, envelope or Keystore-alias conflict. Existing opening refuses to create a missing main database. Key, malformed metadata, engine, schema and close failures are typed and do not expose raw exception detail in state. A failed close retains the database handle for retry rather than opening a second connection. The C.2 key vault remains the only key-management owner.

Synthetic integration tests use a debug-only `c3-test-*` namespace in `noBackupFilesDir`; it cannot overlap the production path and its dedicated cleanup removes database sidecars, envelope and Keystore alias. Normal app startup was verified on the existing visible x86_64 API 36 16 KB AVD (runtime 16384 bytes); the production no-backup directory was absent after launch. No personal data, feature table, repository, data migration, or automatic startup open was introduced. Manifest backup exclusion is configured, and the vault path is under Android `noBackupFilesDir`, but actual backup/restore remains untested.

C.3 validation: 8 focused Flutter lifecycle/schema unit tests passed; 7 Android SQLCipher/Drift integration tests passed on the 16 KB x86_64 AVD; a separate two-APK process-stop/relaunch test wrote then read one synthetic record after `am force-stop`; 11 Gradle JVM key-envelope tests and 2 Android instrumentation key-vault tests passed. Flutter analysis had no issues and Dart formatting verification was clean. The debug APK packaged `libsqlcipher.so` for arm64-v8a and x86_64, passed `zipalign -c -P 16 4`, and current source library LOAD segments have 0x4000 alignment. The runtime logs contained no exception/overflow; normal cold-start renderer-width-zero and skipped-frame notices appeared. ARM64 runtime, physical-device behavior and backup/restore remain unverified. SEC-001 remains blocked because an old valid envelope was not replayed against an existing database; SEC-008 and the other gates remain as recorded in `SECURITY_BACKLOG.md`. C.3 does not authorize personal-data persistence.

## Stage 3.5.B — Activities and Recorded Actions repositories

`activity_definitions` and normalized `activity_contexts` implement the one shared activity library; contextual Care queries filter this same repository. `recorded_actions` and immutable versioned `activity_snapshots` store action history independently of definition edits/deletion. Transactional operations replace definition contexts and append an action with its snapshot together. Correction edges are unique per parent and immutable; effective queries return only correction-chain leaves, while history queries retain all versions and explicit deletion removes the whole chain. External plan/reminder references are stored without cross-domain foreign keys until those repositories arrive. Unsupported snapshot versions are reported as typed repository failures without changing stored payloads.

Schema version 2 migrates the existing v1 foundation tables in a transaction and creates category/context/date indexes, constraints and guards. The Activity and Recorded Action Riverpod providers check the existing database gate and ready lifecycle before binding concrete Drift adapters. Repository methods and stream emissions check access again and map storage failures to sanitized typed codes. The gate remains false and the normal application does not open production storage; no feature session ownership or UI behavior changed. The Android integration test uses separate synthetic namespaced databases only.
