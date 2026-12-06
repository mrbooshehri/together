# Data model status

## Platform and persistence boundary

Together is Android-only. The iOS scaffold is retained but inactive and has no current data, release or verification requirements. Personal feature records remain session-only unless a section explicitly states otherwise. Stage 3.2 persists only non-sensitive appearance mode; no personal record, consent, cycle, inventory, preference, goal, activity or reminder data is written to preferences storage. Stage 3.4.B selected an evaluated Drift/SQLCipher/Kotlin Keystore-envelope architecture. C.3 integrates an explicitly gated encrypted database foundation but no product data is written to it. Security gates in `docs/development/SECURITY_BACKLOG.md` remain mandatory before personal data is stored.

The production personal-data persistence gate remains closed. The encrypted physical schema is now at version 5: foundation metadata plus Activities/Recorded Actions, Partner Preferences, Cycle records/consent/settings, Care inventory, Saved Ideas, Reminders, Plans/Occasions, Availability, Calendar source configuration and Personal Goals. Concrete providers still require the gate and a ready lifecycle; normal startup does not initialize production storage. Synthetic integration databases use separate `c3-test-*` namespaces and are cleaned after tests. The current app continues to use in-memory, session-only feature models; no feature migration or real personal-data write flow is connected.

## Stage 3.5.A — repository contracts (historical contract milestone)

`domain/repository_contracts.dart` defines storage-independent interfaces for the approved domains: shared activity definitions and recorded-action history; reminder definitions, occurrences and outcomes; planning and occasions; partner preferences; Cycle data and Care inventory; saved ideas; availability and calendar-source configuration; and personal-goal definitions. The pre-existing `ActivityRepository` import path remains as a compatibility export. Interfaces use canonical UUIDs, `LocalDate`, stable category/context codes, nullable fields and the existing domain entities; no Drift, SQLite, Riverpod or Android types enter the domain contracts.

Repository conventions: an absent ID lookup returns `null`; collection queries return empty lists when there are no matches; watch streams first emit an immutable current snapshot and then changes; expected failures use typed `RepositoryFailureCode` values without raw platform/database details. Immutable recorded actions append corrections and delete as whole chains. Definitions, plans, reminders, consent and derived values keep their distinct lifecycle semantics. Goal progress and availability results remain derived, not stored as authoritative values. Appearance remains on the existing non-sensitive `AppearanceSettingsStorage`/`SharedPreferencesAsync` path; no second Settings repository or sensitive setting storage was added.

Repository methods own only their documented aggregate write boundary. `PlanningRepository.savePlanAggregate` groups a plan, steps and dependencies. Cross-domain operations—especially plan completion with action logging and consent withdrawal with invalidation of dependent Care work—require explicit application command boundaries and a single future database transaction; the contracts do not claim transaction guarantees. No generic CRUD layer was introduced. Implementations must preserve IDs and creation timestamps, reject uniqueness/invariant conflicts, keep definition deletion from erasing historical action snapshots, and expose typed expected failures.

`storage/repository_access.dart` provides the shared `RepositoryAccessGuard` and Riverpod provider. A repository operation checks both the existing persistence gate and lifecycle phase before storage access; the provider gate remains false and database startup remains inert. At Stage 3.5.A acceptance, Activity and Recorded Action providers bound the v2 Drift repositories only when an explicitly enabled scope also had a ready database; remaining providers were unconfigured at that checkpoint. Stages 3.5.B–E subsequently bound their approved repository groups, including Goals, under the same guard. C.4's replay/memory findings do not waive remaining security gates: real personal-data writes are still NO-GO. Stage 3.5.C–F implementation order is recorded in `docs/product/ROADMAP.md`.

Stage 3.4.B changes the selected storage technology baseline, not the conceptual entity model. At C.3 acceptance the physical database contained only foundation metadata at schema version 1. Stage 3.5.B adds the first feature schema at version 2 as documented below. There is no durable personal dataset from earlier releases to migrate. Test databases are synthetic and removed. The selected engine versions are evaluated baselines rather than permanent version pins.

Stage 3.4.C.1 adds Drift/sqlite3 dependencies and Android native SQLCipher build/loading integration. C.2 adds `AndroidDatabaseKeyVault`, which stores a versioned AES-GCM envelope below `Context.noBackupFilesDir`, with its AES wrapping key in Android Keystore. It separates explicit fresh-key initialization from existing-key retrieval; the latter requires an envelope and an existing database artifact. There is no persisted initialization journal. C.3 adds a small version-1 `TogetherFoundationDatabase`, a file-backed SQLCipher opener that applies the vault key before schema access, and a Riverpod lifecycle provider. The provider defaults closed and startup does not initialize personal storage. No feature owner is migrated and all personal records remain session-only.

## Stage 3.4.C.3 — implemented storage foundation boundary at C.3 acceptance

The only initial physical table is `storage_metadata(singleton INTEGER PRIMARY KEY CHECK(singleton=1), format_version INTEGER CHECK(format_version=1))`, with SQLite `user_version=1`. Creation runs in a Drift transaction. Existing databases must have exactly the supported version and metadata marker; older/partial and forward versions fail closed because no domain migration edge exists yet. The foundation schema contains no personal fields.

`DatabaseLifecycleCoordinator` is owned by a Riverpod Notifier provider and serializes open/create/close. `databasePersistenceGateProvider` is false by default; `build()` is inert and the normal shell does not read it, so normal launch does not touch the production no-backup path. Fresh creation additionally requires explicit authorization and no database, envelope, Keystore alias, WAL, SHM, rollback-journal or master-journal artifact. Existing open requires an existing main database and never creates one. The opener applies the key before schema statements, verifies the configured SQLCipher engine, marker, integrity and connection pragmas, and never falls back to ordinary SQLite. Synthetic tests use a debug-only `c3-test-*` file and Keystore namespace and are cleaned after validation.

At C.3 acceptance, this foundation did not change domain models or session ownership; the application did not create/open the production database at startup, and no feature tables or repositories existed. Stage 3.5.B's limited v2 addition is described below. No live-session migration, production personal-data write flow, deletion/retention implementation, backup/restore test or physical ARM64 runtime evidence exists. See SEC-001 through SEC-021 in `docs/development/SECURITY_BACKLOG.md` before enabling any personal-data persistence.

## Stage 2 handover boundary

The approved Stage 2.2 data/architecture direction is summarized in `docs/adr/DECISIONS.md`: shared application state and repository contracts; one reusable activity-definition library; distinct definitions, plans and historical action records; shared preference data; a shared scheduling query service; derived analytics; encrypted personal storage; incremental migration; preservation of the accepted UI/shell; and advanced Insights deferred. These are approved principles, not evidence that shared production repositories, durable schedules, action logging, encrypted storage, or a scheduler have been implemented.

All user-authored Care inventory, Care preferences, Cycle records/settings/consent, activity definitions and personal goals are session-only. Appearance is the one persistent application setting and is stored separately through `SharedPreferencesAsync`; appearance is non-sensitive and is not a personal-data repository. Agenda items and completions are temporary session data. `InsightActionRecord` and reminder outcome records can be supplied to pure-Dart calculations and debug fixtures, but the normal application has no production logger/history source. Creating an activity definition or completing an Agenda item does not create a historical action. The Stage 3 proposed repository/schema/security sequence is in `docs/product/ROADMAP.md`; no persistence schema or migration is finalized.

## Today and Daily Agenda — current session/demo data

Today does not query a production schedule repository. In normal mode, the application-owned `AgendaSession` is empty; the application does not synthesize personal events or history. With the debug-only `SHOW_TODAY_DEMO` flag, application initialization builds the shared fictional schedule fixture and injects the same session into Today and the Daily Agenda route. Today presents the selected day's filtered view of that session. Agenda completion state is temporary to the session, so completion made on Today is reflected in the corresponding Agenda view and vice versa while the app process remains alive. The Today-only demo does not enable unrelated Calendar, Care, or Insights demos. Calendar's separately enabled demo can also open Agenda with its event-backed session.

`AgendaItem` represents an item presented in a dated schedule, while `AgendaSession` owns the temporary list and completion IDs. Together-sourced items can be temporarily completed; external calendar items remain read-only. This is not a production schedule query, a durable plan, or a record of a completed real-world gesture. The Today featured demo card also has temporary presentation state; neither it nor Agenda completion writes an `InsightActionRecord`.

Keep these concepts distinct: a generic Care suggestion is explanatory presentation and has no completion state; an `ActivityDefinition` is a reusable activity-library definition; an `AgendaItem` is an item placed in a temporary date-specific schedule; an `InsightActionRecord` is an explicit logged action supplied to analytics. Creating a suggestion or reusable definition, or temporarily completing an Agenda item, does not create a recorded action, affect Insights, or count toward a personal goal.

There is no production Today schedule repository, durable planned-activity model, or activity-history/logging flow. Production repository and persistence structures elsewhere in this document remain proposed or deferred unless explicitly identified as implemented session state.

## Application state ownership — Stage 3.2

The root `ProviderScope` owns an `ApplicationSessions` aggregate assembled by a manually declared Riverpod `NotifierProvider`. It contains the existing in-memory Agenda session; Care fixture, CycleSession, inventory/preferences collections, CareActivitySession and demo completion set; and Insights `PersonalGoalSession` plus optional fixture. It also receives the injectable clock and one immutable debug-only `DemoSettings` snapshot. Provider revisions make existing mutable session mutations observable while preserving each session object's identity. No repository or persistence layer is implied by this ownership boundary.

Each independently created ProviderScope/ProviderContainer creates separate session instances. Disposing the app provider scope releases the appearance controller; the current session objects own no external stream or native resources. `AppearanceController` restores and persists only ThemeMode (`system`, `light`, `dark`) via the injectable settings-storage interface and `SharedPreferencesAsync`. Read failures or invalid values use System; a new process container begins with fresh personal sessions even when appearance mode is restored.

## Cycle session model — implemented, session-only

`CycleRecord` represents a manually recorded period with a stable ID, local start date, optional local end date, optional notes, and creation/update timestamps. A missing end date means the record is ongoing. `CycleSession` holds the records and their current settings in memory: tracking enabled, explicit consent authorization, privacy concealment, estimates enabled, and preparation-window days. Care owns one session instance and passes it to Cycle details and Cycle settings; mutations are reflected by the owning Care page.

`CycleCalculations` derives averages from records only. Average cycle length is the mean of calendar-day intervals between consecutive recorded starts. Average period duration is the mean of inclusive durations for completed records. The next estimated start uses the latest recorded start plus the rounded recorded-history average; estimates and preparation windows are suppressed when tracking or estimates are disabled, privacy is concealed where sensitive UI is rendered, or history is insufficient/outdated. Preparation days are configurable, defaulting to three. Estimates never create or complete records.

The legacy `typicalCycleLength` and `typicalPeriodDuration` fields remain on `CycleSession` for compatibility, but active estimates do not read them. Their eventual removal or migration requires an explicit model decision; do not silently use them as estimate inputs.

## Care activity library — shared canonical model, gated repository boundary

`ActivityDefinition` is now the shared pure-Dart activity definition. It uses a validated UUIDv4, required trimmed name, namespaced `ActivityCategoryCode`, a set of `ActivityContextCode` values, optional description, optional positive whole-minute duration, optional Care personal notes, preparation-required flag with conditional preparation notes, planning-availability flag, and UTC creation/modification instants. Context codes are unique; `care.any_time` is mutually exclusive with specific contexts. Category/context serialization uses stable string codes, never enum ordinals. The Care presentation adapter maps the existing localized Care category/context selectors to those codes. The current Care UI still selects one context at a time; the domain model accepts multiple applicable contexts.

`ActivityDefinition` is the single shared activity model and `ActivityRepository` is the canonical repository; there is no separate persistent Care library. The Care library UI now reads and mutates through a feature provider boundary backed by `ActivityRepository` when the database persistence gate is explicitly open. The provider preserves create-conflict and update-not-found behavior and delegates domain persistence to the existing repository. Form controllers and unsaved drafts remain local to the form. Care category/context adapters map the existing UI to stable shared codes, including multiple applicable contexts.

The production persistence gate remains closed, so normal application use continues to use the existing app-scoped `CareActivitySession` as the source of truth. This session exposes a reactive stream for the provider boundary and preserves identifiers, creation timestamps and duplicate semantics. Care demo mode always uses the session path and never writes fixtures to the repository. No existing session records were transferred, and no compatibility migration was created because there is no meaningful user dataset to preserve. The Overview's summary remains session-backed while the gate is closed. Duplicate drafts remain unsaved until confirmed; deletion still requires confirmation.

Today’s fictional prompt was changed to neutral wording and no longer claims chocolate or another preference as user-provided. This change does not create an activity, action record, recommendation or schedule. Today/Agenda completion remains presentation/session state and is not converted into `RecordedAction`.

`ActivitySnapshot` is an immutable version-1 value object that copies only activity name, category code, applicable contexts, estimated duration, and preparation-required state. It excludes personal notes, description and preparation notes. Explicit action notes belong to `RecordedAction`, not to the reusable-definition snapshot. Unsupported snapshot versions raise `UnsupportedActivitySnapshotVersion` with the original payload retained for recovery; callers must not silently discard it. C.2 adds in-memory action records and correction validation, but there is still no production action logger or persisted snapshot/history storage.

Stage 3.3.C.1 also introduces Flutter-independent value types: `UuidV4`, microsecond `UtcInstant`, Gregorian `LocalDate`, wall-clock `LocalTime`, structurally validated `TimeZoneId`, and stable namespaced activity category/context codes. `TimeZoneId` does not validate against installed IANA rules and provides no daylight-saving resolution. These types have explicit string/integer JSON contracts and deterministic validation. UUID creation defaults to `Random.secure()` and permits an injected random source only for deterministic tests.

Planning availability is only a library setting. It does not evaluate consent, applicable context, personal boundaries, or other eligibility constraints; no planner currently consumes these definitions. With the production gate closed, activity names, notes, session state, and operations remain in memory and are not written or logged by normal application use.

## Stage 3.5.B — Activities and Recorded Actions repositories

The version-2 Drift schema adds `activity_definitions`, normalized `activity_contexts`, append-only `recorded_actions`, and one immutable `activity_snapshots` row per action. Indexes support category/context and local-date/category/activity lookups. Constraints cover stored ID shape, required text, positive durations, timestamp ordering, known origin codes, single-child correction chains, snapshot versions/payload presence, context ownership, and `care.any_time` exclusivity. Definition-context replacement, action-plus-snapshot append, and the v1-to-v2 migration are transactional.

At B acceptance, `DriftActivityRepository` implemented the one shared activity library. Care-specific views use category/context query filters; deleting a definition removes its contexts but leaves historical action references and snapshots intact. `DriftRecordedActionRepository` appends immutable action/snapshot pairs and corrections, returns only terminal versions for effective queries, retains inspectable history, and deletes an entire correction chain when explicitly requested. At that milestone, plan/reminder IDs were retained without foreign keys; schema v4 adds the related relationships without changing the historical B contract. Unsupported snapshot versions produce a typed failure while preserving stored payloads. Drift errors cross the repository boundary as sanitized typed failures.

Riverpod binds only these two concrete repositories, and every operation and stream emission checks the existing lifecycle gate. The production gate remains false; ordinary startup does not open or create the database. Validation uses synthetic `c3-test-activity-actions-*` namespaces on the existing visible x86_64 16 KB emulator. No Care session/UI migration, normal-mode personal-data access, repository implementation for the other domains, or production logging was added. The v2 schema and repository capability are development foundations, not authorization to persist real personal data; SEC-008 and the other applicable gates remain unchanged.

## Stage 3.5.C — Preferences, Care and Ideas repositories

At C acceptance, Drift `user_version` was 3; `storage_metadata.format_version` remained 1. The transactional v2-to-v3 migration added Partner Preferences, normalized preference contexts, Cycle consent events, Cycle records, Cycle tracking settings, Care inventory and Saved Ideas. The v1-to-v2 and v2-to-v3 steps run within one upgrade transaction for v1 databases, preserving Activity and Recorded Action rows.

`DriftPartnerPreferenceRepository` is the single preference owner for future Care/planning consumers. It persists stable type/category/context codes, author/provenance, notes and inclusive local-date expiry; context replacement is atomic. Queries without an effective date include expired historical preferences; queries with an effective date omit preferences whose expiry precedes that date. `DriftCareInventoryRepository` preserves null quantity (unknown) separately from numeric zero and stores canonical unit/category/metadata without medication behavior. `DriftSavedIdeaRepository` stores independent idea definitions with stable `idea.gift`, `idea.activity`, `idea.message` and `idea.other` codes. Saved ideas do not create plans, reminders or actions. Legacy SavedIdea payloads without a type deserialize as `idea.other`; unknown codes remain errors.

`DriftCycleDataRepository` appends consent events using a contiguous monotonic sequence beginning at zero; SQL also guards sequence order and event immutability. Cycle capture requires tracking enabled and a verified grant active at the record's creation instant, with that grant ID explicitly attached. Unknown legacy provenance never authorizes capture. Appending a grant does not enable tracking. Withdrawal appends the event and disables tracking in one repository transaction while retaining records and consent history. History deletion removes records only; explicit delete-all removes records, settings and consent events. Database constraints and domain validation prevent overlapping date ranges and multiple ongoing records. No cycle prediction, medical guidance or notification logic is included.

The four new Riverpod providers use the same `RepositoryAccessGuard` and ready database lifecycle. All repositories remain behind the application persistence gate, which is still false; these implementations were exercised only with synthetic encrypted data. No Care preference/activity duplicate store, session/UI migration, real personal-data write, backup change or security-gate status change was introduced. This section records Stage 3.5.C acceptance; Stage 3.5.D's current schema/repository status follows. SEC-008 and applicable pre-persistence security gates remain unchanged.

## Stage 3.5.D — Scheduling and planning repositories

Schema version 4 adds transactional v3-to-v4 tables and indexes for minimal Calendar source configurations, manual/external-reference Occasions, Moment Plans and steps, dependency edges and schedule revisions, four-strategy Reminder definitions, recurrence occurrences and outcome revisions, idempotency records, Availability rules/exceptions and known commitments. The migration is one transaction and preserves v3 records.

Gated repositories are provided for Reminders, Planning, Availability and Calendar source configuration. Logical reminder occurrence IDs and signed 32-bit notification IDs remain stable across delivery rescheduling. Outcome revisions preserve correction history and expose the effective revision. Reminder follow-through and Recorded Action creation, and plan-step completion with action creation, share one Drift transaction plus an idempotency record; injected SQL failures verified rollback of the action and corresponding outcome/step. The repository layer does not include a recurrence executor, notification delivery, Android calendar discovery, planning engine or availability inference. Consent withdrawal does not automatically invalidate pending reminder occurrences because no scheduling or consent-event integration exists yet.

Plan/step/dependency aggregates are saved transactionally and validated against canonical lifecycle and dependency-graph rules. Completed steps and their action references are preserved through rescheduling; material edits to approved/active plans require review. Availability records preserve subject, provenance, overnight intervals, local effective dates and uncertainty. Calendar source identity uses provider/account/calendar IDs rather than display names; missing sources remain disabled until explicit rediscovery confirmation. Occasions retain only a minimal external occurrence reference, never copied event content.

Stage 3.5.D synthetic SQLCipher/Drift integration ran on the existing visible x86_64 Android 16 KB emulator. The migration and repositories do not open the production persistence gate, change session ownership or write real personal data. SEC-008 and all existing security gates remain unchanged.

## Stage 3.5.E — Goals and settings ownership

Schema version 5 adds `personal_goals`, storing the canonical goal definition payload and indexed status, optional category, frequency, target and creation instant. The v4-to-v5 migration is transactional; v1-to-v4 migration edges remain intact and upgrade through v5. Goal IDs, status/category/frequency stable codes, positive target validation, timestamps and optional completion metadata are preserved. Editing an existing goal preserves its original ID and `createdAt`; activation/pausing is represented by the canonical status. Definition deletion is explicit and does not delete action history.

`DriftPersonalGoalRepository` provides ID lookup, ordered snapshots, status/category/frequency filters, mutation and deletion. It derives progress through the existing pure-Dart `InsightsGoalCalculator` from `DriftRecordedActionRepository.queryEffective`; correction ancestors are excluded, deleting a correction chain changes derived progress, and action instants before goal creation are ineligible. Each goal uses its own current local week or month. Measured empty history returns zero; paused progress remains unavailable (`null` count); repository/storage unavailability is a typed failure rather than zero. Progress counters and quality scores are never persisted. `watchProgress` observes goal and action table changes. The Riverpod adapter uses the shared ready-lifecycle/access guard and the production gate remains false.

No independent general `SettingsRepository`, entity or sensitive setting set is defined by the canonical contracts, and no speculative settings table was added. `CycleTrackingSettings` remains part of the sensitive `CycleDataRepository` aggregate with consent rules enforced there; non-sensitive System/Light/Dark appearance remains on `AppearanceSettingsStorage`/`SharedPreferencesAsync`. These owners are intentionally not duplicated or moved into a generic store. Automatic consent-driven invalidation of pending scheduling work remains outstanding; repository CRUD does not imply a scheduler or invalidation subscriber.

## Stage 3.5.F — consolidated repository acceptance

The v1-to-v5 migration chain and all repository groups have been exercised with synthetic SQLCipher databases on the existing x86_64 Android 16 KB emulator. The acceptance run verified fresh initialization, upgrades from each supported prior version (v1, v2, v3 and v4), encrypted reopen, existing-record preservation, repository query/mutation/observation behavior, and a deliberately injected v4-to-v5 DDL collision. The injected failure left `user_version=4`, did not leave the `personal_goals` table, preserved the existing action, and allowed a clean retry to v5. No schema change was required.

All repository providers remain behind the default-closed persistence gate and ready-lifecycle guard; normal application startup does not initialize production storage. The existing session-backed feature owners and UI were not migrated. Appearance remains in its separate non-sensitive settings storage; Cycle settings remain owned by `CycleDataRepository`. SEC-008 and the existing device, backup/restore, physical-device and other security gates remain unchanged. Automatic consent-driven invalidation of pending scheduling work is still outstanding.

## Insights analytics and goals — Phase 3.5.1, session-only

`InsightActionRecord` represents one explicitly logged action with a stable ID, local occurrence instant, optional analytics category and optional origin. It is separate from reusable `ActivityDefinition`; creating or enabling a library definition never creates an analytics action. Analytics categories (`InsightsCategory`) are separate from Care library categories. Only a small explicit typed mapping from Care activity category to analytics category exists; personal gestures and other ambiguous cases remain unclassified. `InsightReminderOutcomeRecord` represents an explicitly supplied reminder outcome; pending outcomes are excluded from the follow-through denominator.

`InsightsReportingPeriod` resolves Week (Monday–Sunday), calendar Month, calendar Quarter, Year and Custom ranges to inclusive local calendar days. Current partial periods compare the same elapsed day count in the immediately preceding natural period, capped at that period's end; completed historical periods compare full natural periods. Custom ranges clamp future ends to today and compare an equal elapsed inclusive span immediately before the custom start. `InsightsAnalyticsCalculator` is pure Dart and deduplicates action/reminder IDs, excludes future actions by period resolution, and returns totals, category/unclassified counts, time buckets, daily counts, chart buckets and denominator-aware rates. Month chart buckets are calendar weeks clipped to the selected month; Week uses days; Quarter and Year use months. Visual future positions have no action count and are not selectable as logged history.

Consistency days cover a rolling 28-calendar-day window through the last elapsed selected-period day. A non-null coverage range means dates inside it are measured (including zero); dates outside coverage are unknown (`null`). Active-day counts are descriptive and do not imply streaks or missed activity. Self-initiated ratio divides self-initiated actions by actions with known origin. Reminder follow-through divides completed eligible reminders by reminders with known outcomes; unknown outcomes do not count as failures.

`PersonalGoal` stores typed category association, positive target, weekly/monthly frequency, active/paused state, timestamps and optional completion metadata. `PersonalGoalSession` still owns the in-memory goal definitions used by the current UI; the new Drift repository is separately implemented for synthetic gated repository development and is not connected to that session. `InsightsGoalCalculator` resolves each goal's own local Monday–Sunday week or calendar month, independent of dashboard selection, counts unique matching eligible actions only through today, and preserves unclassified actions as unclassified for category-specific goals. A null action-history source means unavailable; an empty source means measured zero. Paused goals do not receive active progress. Actual counts remain visible when targets are exceeded; only the progress ratio is capped.

No production action/reminder history source, logging flow, goal-management UI, or persistent analytics/goal storage is implemented. Normal mode has no default or synthetic goals. The debug-only `SHOW_INSIGHTS_DEMO` fixture path supplies fictional records; `INSIGHTS_DEMO_GOAL_STATE` selects goal display scenarios only beneath that gate.

Normal mode has unavailable Insights history and no synthetic goals; Insights demo records are isolated behind `SHOW_INSIGHTS_DEMO`, not `SHOW_CARE_DEMO`. Synthetic date-relative Care cycle records are provided only through the debug Care demo fixture path. The current application-owned Cycle session remains non-persistent; the new repository's encrypted persistence tests use synthetic namespaces only, and the production gate is closed.

## Production persistence acceptance — deferred

The physical schema and gated adapters now cover Activities, Recorded Actions, shared Partner Preferences, Cycle records/consent/settings, inventory, Saved Ideas, Reminders, Planning, Availability, Calendar source configuration and goal definitions; they have been exercised with synthetic data only. They are not connected to feature sessions and do not authorize durable real personal data. Before enabling them for users, satisfy all applicable security-backlog gates for dependency integrity, runtime/device compatibility, backup/restore, deletion/retention, consent lifecycle, logging and operational recovery. The Cycle tables preserve consent events, but production consent UI integration, pending-work invalidation, broader data lifecycle and security acceptance remain outstanding. Keep local dates, UTC instants and recurrence calendar systems distinct; derived analytics and goal progress remain calculations, not authoritative stored facts. No general Settings table/repository exists; Cycle settings and appearance retain their distinct existing owners.

```mermaid
erDiagram
 ACTIVITY_DEFINITION o|--o{ RECORDED_ACTION : snapshots_source
 RECORDED_ACTION ||--o{ RECORDED_ACTION : correction_chain
 MOMENT_PLAN ||--o{ PLAN_STEP : contains
 OCCASION o|--o{ MOMENT_PLAN : anchors
 PLAN_STEP ||--o{ PLAN_STEP_DEPENDENCY : prerequisite_or_dependent
 REMINDER_DEFINITION ||--o{ REMINDER_OCCURRENCE : generates_later
 REMINDER_OCCURRENCE ||--o{ REMINDER_OUTCOME_REVISION : corrects
 RECORDED_ACTION o|--o| PLAN_STEP : may_log_completion
 PARTNER_PREFERENCE {
   uuid id PK
 }
 CYCLE_RECORD {
   uuid id PK
 }
 CYCLE_CONSENT_EVENT {
   uuid id PK
 }
 CYCLE_TRACKING_SETTINGS {
   string scope PK
 }
 INVENTORY_ITEM {
   uuid id PK
 }
 AVAILABILITY_RULE {
   uuid id PK
 }
 CALENDAR_SOURCE_CONFIGURATION {
   uuid id PK
 }
 SAVED_IDEA {
   uuid id PK
 }
 PERSONAL_GOAL {
   uuid id PK
 }
```
This diagram is conceptual. External calendar projections are transient and are not entities in the persistent model. No persistent schema is implemented.

## Stage 3.3.C.2 — canonical domain contracts (implemented in memory)

The following pure-Dart domain contracts are now implemented under `apps/mobile/lib/domain/`. They validate values and in-memory relationships; they are not repositories, persistent stores, or a migrated source of truth. Existing feature sessions remain the owners used by the UI until a separately approved live migration stage.

| Domain | Implemented contract | Boundary |
| --- | --- | --- |
| Activities/history | `RecordedAction`, `RecordedActionHistory` | Versioned immutable `ActivitySnapshot`; action notes are explicit; corrections append, cannot branch/cycle, and only leaf/effective versions count. Removing any version removes its whole correction chain in the pure in-memory contract. |
| Planning | `Occasion`, external occurrence reference, `MomentPlan`, sequenced `PlanStep`, dependency graph, schedule revisions, complete-and-log command/port | Approval and lifecycle transitions are validated; required steps gate completion unless an explicit approved skip is stored; graph checks reject duplicate/self/cross-plan/cyclic edges. The port describes future atomic/idempotent behavior but performs neither. |
| Reminders | Definition, recurrence, four trigger strategies, stages/conditions, scheduling decision, occurrence, delivery state, outcome revisions | Recurrence and scheduling decisions are distinct; monthly anchor day is retained and clamped. Occurrence identity and signed 32-bit notification-ID bounds are validated, but allocation, scheduling, persistence and delivery are absent. An outcome history permits one effective correction chain; unknown/pending do not count as failures. |
| Preferences | `PartnerPreference` | One canonical shared value type supports type, stable category/context codes, author/provenance, expiration and timestamps. The existing Care preferences session/UI has not been migrated. Unknown legacy provenance stays unknown and no behavior inference occurs. |
| Care | Canonical `CycleRecord`, ordered `CycleConsentEvent` history, tracking settings, deletion scopes, canonical `InventoryItem` | Consent ties use timestamp, sequence, then UUID; unknown legacy consent does not authorize processing. Withdrawal, history deletion and all-Cycle-data deletion are separate pure state transitions. Unknown inventory quantity remains distinct from known zero. Existing Care session models remain in use. |
| Availability | Recurring rules, exceptions, known commitments, resolver | Ownership and provenance are typed. Overnight local intervals are supported. Commitments remain busy; exceptions override recurring rules; unresolved unavailability wins; no evidence is uncertain. Partner availability is never guaranteed. No actual timezone-rule/DST resolution exists. |
| Calendar sources | Source configuration and transient external event projection | Source identity is provider/account/calendar scoped and independent of display name; sources default disabled and rediscovery requires review. Projection supports all-day and timed events, and is not stored. No Android Calendar Provider integration exists. |
| Ideas | `SavedIdea` | Saving an idea does not create a plan, reminder, or recorded action. |
| Goals | Existing `PersonalGoal` now has UUID identity, UTC creation/completion instants, stable category codes and explicit JSON; `PersonalGoalSession` remains session-only | Progress is derived from effective actions at/after goal creation and the goal's own week/month; unavailable history remains distinct from measured zero. Completion counts are not stored as authoritative values. |

At C.2 acceptance, serialization was partial. Stage 3.3.C.3 adds explicit canonical JSON contracts; none of them imply a database or durable personal data.

The existing-to-canonical boundary is deliberate: `ActivityDefinition` is already the shared model used by the Care activity library; `CareActivitySession`, current `CarePreference`, feature `InventoryItem`, `CycleSession`/fixture `CycleRecord`, `AgendaItem`/`AgendaSession`, `CalendarEvent`, Insights action/outcome inputs, and `PersonalGoalSession` remain their current session/presentation owners. The canonical `InventoryItem` is in `domain/inventory_item.dart`; it has not replaced the feature model. C.3 adds explicit pure-Dart mapping adapters only. They are never called at startup, do not write data, and do not alter session ownership.

`RecordedActionHistory` is the canonical in-memory history validator, not a production action logger. Analytics' canonical goal calculator consumes its effective records only. Definition snapshots exclude descriptions, personal notes and preparation notes; explicitly entered action notes live on the recorded action. Atomic correction/deletion, uniqueness across persisted records, transaction guarantees and secure deletion require a future repository and database boundary.

Reminder recurrence defines weekly empty weekdays as the anchor weekday. Context conditions with an expiration require a supplied evaluation instant; an omitted instant cannot make an expiring context valid. A context that depends on Cycle consent becomes invalid after withdrawal. The contracts do not generate occurrences or invoke notifications.

For plans anchored to an external Occasion, an event date/time change is material: an approved or active plan must move to review-required before any schedule is changed. If the source event disappears or access is revoked, retain the Together plan and action snapshots, mark the plan for review, and do not silently delete or reschedule it. Pending event-triggered notifications must be invalidated by a future scheduler adapter; this behavior is specified but not implemented. Completed steps and recorded actions remain untouched by rescheduling; callers append revisions only to incomplete steps.

Date/time values retain date-only values, local wall-clock values, UTC instants and timezone identifiers as distinct types. `TimeZoneId` checks structure only. The approved DST policy (first valid time for gaps, earlier instant for repeated times), device timezone-change behavior and local-time resolution remain deferred until a timezone rules source is approved and tested on Android.

## Stage 3.3.C.3 — serialization and migration readiness (implemented; no persistence)

`domain/canonical_serializers.dart` provides named, entity-specific JSON encoders/decoders for PartnerPreference; Cycle consent events/history, settings, records/sets and state; InventoryItem; CalendarSourceConfiguration; AvailabilityRule, AvailabilityException and KnownCommitment; SavedIdea; external event occurrence references and Occasions; plan anchors/plans/steps/dependencies/graphs/schedule revisions and complete-and-log commands; reminder recurrence, all four trigger variants, stages/conditions, definitions, selected scheduling decisions, occurrences/sets and outcome correction histories. `ActivityDefinition`, `ActivitySnapshot`, `RecordedAction`/history and `PersonalGoal` expose their direct contracts. Persisted entity payloads use `schemaVersion: 1` (snapshots use their `formatVersion`). UUIDs are canonical UUIDv4 strings; instants are UTC epoch microseconds; dates and local times use distinct ISO-like string values; nullable values are always emitted explicitly. Enums use stable named string codes, never ordinals. Unknown enum codes reject decoding. Unsupported entity or snapshot versions throw an exception retaining an immutable copy of the raw payload. Open namespaced category/context values retain unknown well-formed codes rather than being remapped to a known category.

These are serialization contracts only: there is no general reflection framework, Drift schema, SQL migration, production repository, restart persistence, database atomicity, or encryption. Insights reports, availability query results and external calendar event content remain derived/transient and intentionally have no persistence codec.

### Compatibility adapter outcomes

`CanonicalCompatibilityAdapters` takes an explicit source classification and returns mapped, excluded-demo, or requires-information results. It never writes records or runs automatically.

| Existing input | Mapping | Preserved / unresolved |
| --- | --- | --- |
| `ActivityDefinition` | Direct immutable reuse | Demo source is excluded. No second activity owner is created. |
| `CarePreference` | `PartnerPreference` | Text, type, category/context, local expiry date and timestamps are retained. Author/provenance become `unknown` / `unknownLegacy`; invalid string IDs or missing temporary expiry require review. |
| Feature `InventoryItem` | Canonical inventory when caller supplies original UUID and creation/modification instants | Nullable quantity stays nullable, unit/notes/brand/category/expiry/check date are preserved. Legacy UI IDs and absent timestamps require information; quantity is never coerced to zero. |
| Feature `CycleRecord` | Canonical date-only record candidate | Notes, date fields and timestamps retained. Invalid IDs and absent verified consent association remain explicit unresolved information; record stays unlinked and cannot enter consent-gated processing. |
| `CycleSession` | Settings candidate | Preparation/estimate/privacy settings retained; tracking is forced off where old boolean consent has no versioned provenance. No consent event is fabricated. Legacy typical length/duration are not mapped. |
| `PersonalGoal` | Direct immutable reuse | Demo fixture sources are excluded. Existing canonical IDs and values remain intact. |
| `InsightActionRecord` | No `RecordedAction` produced | Legacy inputs lack immutable snapshot, original local date, time-zone ID and stable canonical identity/origin; adapter names required information. |
| `InsightReminderOutcomeRecord` | No canonical reminder history produced | Occurrence identity, delivery provenance and append-only correction identity are absent. |
| Agenda completion, calendar reminder text, generic Care suggestions, demo fixtures | No adapter exists | They are not actual recorded actions, planned Together items, reminders, or personal records. |

Cycle records now carry an optional `consentEventId`. Null means unverified historical provenance and a later grant does not fill the link. Eligibility requires the referenced explicit/documented grant to be the active grant at record creation and current tracking authorization to remain enabled. This is an in-memory rule; atomic consent persistence and deletion remain future repository requirements.

### Physical-schema readiness matrix — conceptual only

The conceptual entities below are introduced physically in dependency order as features are approved. Current physical schema v5 contains the foundation plus all bundles through Personal Goals; these tables have only synthetic encrypted test data and remain behind the closed production gate. This is not authorization for live personal data. Cycle settings stay in the Care/Cycle aggregate; appearance remains separate and non-sensitive. No general Settings table is defined.

| Bundle / order | Entities | Keys, constraints and indexes | Transaction and deletion behavior |
| --- | --- | --- | --- |
| 0. Security gate | No tables | Verified dependency provenance, key and encryption checks | Fail closed before any personal data is written. |
| 1. Shared activity and history | ActivityDefinition, RecordedAction, correction history | UUID PK; unique correction child (one child per parent); indexes by occurrence local date/category and definition reference; optional definition FK `SET NULL`, snapshots retained | Definition edit/delete does not edit snapshots. Correcting appends one version. Deleting any action deletes the whole correction chain atomically. |
| 2. Preferences, inventory, ideas, goals | PartnerPreference, InventoryItem, SavedIdea, PersonalGoal | UUID PK; indexes for category/context/expiry, stock category, idea type/category, goal status/category and goal frequency | Partner preference/idea/goal deletion is explicit. Goal progress is derived from effective actions and is never stored. |
| 3. Occasions and Calendar configuration | Occasion, CalendarSourceConfiguration | UUID PK; unique provider/account/calendar scoped source identity while present; occasion lookup by date/source reference | Source rename updates display metadata only. External event contents are not stored. Removed sources should retain a reviewable tombstone while references exist. |
| 4. Planning bundle | MomentPlan, PlanStep, PlanStepDependency, PlanStepScheduleRevision | UUID PK; unique `(plan_id, sequence)`; unique dependency triple; indexes by anchor/date/status; FKs within bundle; action FK nullable | Plan, steps, dependency graph and revisions are committed together. Deletion/cancellation preserves completed-step and action snapshots per approved lifecycle; material edits to approved plans require review. |
| 5. Reminder bundle | ReminderDefinition, recurrence/trigger configuration, ReminderOccurrence, scheduling decision, delivery/outcome revisions | UUID PK; unique logical occurrence `(reminder_id, recurrence_date, stage_id)`; unique signed 32-bit notification ID while allocated; unique outcome correction child; indexes by due local date/state | Definition reconciliation, occurrences, chosen schedule and delivery/outcome append are transactional. Reminder history is retained unless explicitly deleted. |
| 6. Care bundle | CycleTrackingSettings, CycleConsentEvent, CycleRecord, canonical InventoryItem if not already in bundle 2 | UUID PK; unique consent ordering `(occurred_at, sequence, id)`; index by local start date; record consent FK to grant | Consent and record updates are atomic. Withdrawal disables processing but retains records; delete-history removes records only; delete-all removes settings, records and consent history. |
| 7. Availability bundle | AvailabilityRule, AvailabilityException, KnownCommitment | UUID PK; indexes by subject/date/effective range/time zone | Explicit expiration and ownership; no inference from absence. |

Recommended minimum order is security gate → shared identity/code/snapshot contracts → ActivityDefinition/RecordedAction → referenced domain bundles only as needed. The numbered table bundles are not a mandatory one-shot initial schema. A schema-version increment must introduce a table and its transactional dependencies together, validate counts/constraints before switching, retain a recoverable pre-migration copy until verified, and never destructively reset on failure. No durable personal dataset exists from previous releases, so no migration of prior app data is required. Any future live-session handoff must be explicitly approved, idempotent and verified.

### Stage 3.4 security handoff — all outstanding

Before persisting sensitive information, verify trusted dependency provenance/integrity; compare SQLCipher and SQLite3MultipleCiphers; test Android native library loading and actual 16 KB page compatibility; positively verify encryption and fail closed; test wrong/missing keys; prove database, WAL, rollback journals and temporary files remain confidential; implement device-bound key generation/storage/recovery/rotation policy; exclude all personal database artifacts from Android automatic backup; and make migration, corruption and missing-key behavior non-destructive. Explicit deletion must cover dependent rows, WAL/journals and remaining recoverable artifacts while documenting that software deletion cannot promise forensic erasure. No encryption dependency or capability is installed in C.3.

### Canonical entities still deferred from physical storage at Stage 3.3.C.3

At the Stage 3.3.C.3 checkpoint, no canonical feature entities were persisted. Stages 3.5.B–E have since added the gated schema and repository implementations described above. These remain development foundations; sensitive production writes still require the closed lifecycle gate and all applicable security acceptance. Conceptual entities are introduced physically as feature needs require, with related records migrated transactionally; there is no requirement to create every approved table in one initial schema. Database migrations must be non-destructive and recoverable.
