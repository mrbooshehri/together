# Together Calendar Handover

## Current status — Stage 3.6.C Care Preferences and Inventory integration

Stage 3.6.A assessment and its sequence are accepted. Stage 3.6.B added the gated Care activity provider boundary and neutralized the unsupported Today preference example. Stage 3.6.C adds Care preference and inventory provider boundaries over the canonical shared repositories. The production persistence gate remains closed; normal-mode Care activity, preference and inventory data still belongs to the existing app-scoped sessions. There is no meaningful legacy personal dataset to transfer, so no migration system or bulk compatibility import was built. No session records or demo fixtures were written to storage. The next approved feature is Stage 3.6.D: Cycle records, settings and consent.

### Existing ownership map

| Feature | Current owner and state | Current behavior and dependencies | UI/data boundary to preserve |
|---|---|---|---|
| Today and Agenda | `ApplicationSessions` owns one `AgendaSession`; `AppShell` passes it to `TodayPage` and the Agenda route. `TodayPage` also owns local featured-card completion/snooze/count presentation state. | Normal Agenda is empty. Fictional schedule items are created only under Today/Calendar demo configuration. Agenda completion is temporary and is not a recorded action. | Preserve Today/Agenda routes, shared demo session identity, demo isolation, and the distinction between temporary completion and action history. Do not turn generic suggestions or Agenda completion into `RecordedAction`. |
| Activity library | While the gate is closed, `CareApplicationSession.activities` owns one `CareActivitySession`; the feature page now reads and commands through `careActivityDefinitionsProvider` and `careActivityCommandsProvider`. | Gate-open synthetic/repository mode uses the existing `activityRepositoryProvider` and `ActivityRepository`; gate-closed and Care-demo modes use the session. Demo values are never written. The Overview count remains session-backed while gated. | Preserve the existing library and forms. `ActivityDefinition` and `ActivityRepository` remain the single shared activity model/store; no second Care repository or session transfer exists. |
| Calendar and scheduling | `CalendarPage` owns selected/displayed dates, mode, filters, source switches and expanded-list state in its widget state. Events come from `CalendarDemoFixtures` only when Calendar demo is enabled. | No Android Calendar Provider integration or production planning query is connected. Normal mode has the Together source label but no production plan/event stream. `AgendaSession` is created from the currently visible Calendar demo events when opening Agenda. | Preserve Calendar navigation, event details, PageStorage, filters and read-only source behavior. External events stay transient; do not persist copied event contents. |
| Care preferences and inventory | `CarePage` observes `carePreferenceItemsProvider` and `careInventoryItemsProvider`; `CarePersonalDataCommands` routes writes. With the gate closed the existing `CareApplicationSession` remains the source of truth and publishes reactive snapshots. With an enabled gate and non-demo session, the providers bind to `PartnerPreferenceRepository` and `CareInventoryRepository`. | Demo/fixture sessions remain session-only even under an open test gate. No automatic transfer occurs. Presentation adapters preserve canonical category/context codes, provenance, timestamps, expiry, units and unknown-vs-zero. Legacy/example inventory missing a canonical UUID or creation instant is never fabricated into repository data. Expired preferences remain visible as historical. | Preserve Care Overview, kit and preferences forms, validation, stock calculations, boundary behavior and consent/privacy behavior. The shared PartnerPreference repository is the only preference owner; no Care table/store was added. Unsaved drafts remain local and survive failed saves. Cycle remains session-backed and unchanged. |
| Cycle | `CareApplicationSession.cycle` owns `CycleSession` and legacy `CycleRecord` values; Cycle details/settings receive the same session. | Consent, tracking flags, privacy concealment, estimates, preparation days, records and history are in memory. Cycle calculations derive only from entered records. The repository has canonical consent-event provenance, which the legacy boolean does not provide. | Preserve current consent gate, independent concealment, estimates, history and deletion controls. Do not infer a grant, attach new consent to old records or enable tracking during conversion. |
| Insights and Personal Goals | `ApplicationSessions` owns `PersonalGoalSession`; `InsightsPage` receives it plus optional demo fixtures. Reporting selections are local widget state. | Normal `actionHistory` is absent, so production history is unavailable; demo actions/outcomes are fixture-only. The page has no production action logger, and full goal management is deferred. Goal progress is calculated from supplied records. | Preserve reporting controls, unavailable-vs-zero behavior, chart selection and overview. Do not import demo records or derive recorded actions from suggestions, definitions, or Agenda completion. |
| Appearance/settings | `appearanceControllerProvider` owns current `ThemeMode`; `AppearanceController` persists only appearance through `SharedPreferencesAsync`. Cycle settings remain inside Cycle ownership. | Appearance is restored independently of database lifecycle and applies live. There is no general `SettingsRepository`. Profile links for unimplemented settings destinations remain placeholders. | Keep the current appearance storage path and Profile selector. No encrypted-repository migration or new generic Settings repository is appropriate. |

`ApplicationSessionsNotifier.refresh()` publishes mutations while retaining session object identity. It is not a repository adapter. At the Stage 3.6.A assessment, feature code had no references to concrete repository providers; Stages 3.6.B–C have since added gated Care activity, preference and inventory boundaries. The root `databasePersistenceGateProvider` still defaults to false, and the root lifecycle provider remains inert at startup.

### Repository coverage and compatibility

| Existing feature/data | Available contract/provider | Existing Drift owner | Assessment |
|---|---|---|---|
| Shared activity definitions | `ActivityRepository` / `activityRepositoryProvider` | `DriftActivityRepository` | Direct fit for the Care activity library; preserve definition/context identity. Definition creation is not action logging. |
| Recorded history | `RecordedActionRepository` / `recordedActionRepositoryProvider` | `DriftRecordedActionRepository` | Canonical immutable snapshots/corrections are ready, but no current production action-entry workflow supplies valid records. Existing Insights records lack required snapshot/local-date/time-zone provenance. |
| Partner preferences | `PartnerPreferenceRepository` / `partnerPreferenceRepositoryProvider` | `DriftPartnerPreferenceRepository` | Shared source for Care and future planning; explicit legacy mapping required. |
| Cycle records/settings/consent | `CycleDataRepository` / `cycleDataRepositoryProvider` | `DriftCycleDataRepository` | Contract supports versioned consent and separate history/all-data deletion. Legacy consent booleans are insufficient provenance; migration must remain disabled or require a fresh explicit consent event. |
| Care inventory | `CareInventoryRepository` / `careInventoryRepositoryProvider` | `DriftCareInventoryRepository` | Null quantity and zero remain distinct. Existing model lacks creation/modification instants and may not have a UUID; adapter reports required information. |
| Saved ideas | `SavedIdeaRepository` / `savedIdeaRepositoryProvider` | `DriftSavedIdeaRepository` | Repository is implemented; there is no corresponding saved-ideas editor in the current feature navigation (the Profile destination is a placeholder). Do not migrate demo cards or add a new screen under this assessment. |
| Reminders | `ReminderRepository` / `reminderRepositoryProvider` | `DriftReminderRepository` | Repository and idempotent complete-and-log boundary exist. Reminder creation/management and delivery are not integrated; current workflow destination is a placeholder. No notification scheduler exists. |
| Plans and occasions | `PlanningRepository` / `planningRepositoryProvider` | `DriftPlanningRepository` | Repository supports plan aggregates and complete-and-log; current plan creation is a placeholder and no shared production scheduling query feeds Today/Calendar/Agenda. |
| Availability | `AvailabilityRepository` / `availabilityRepositoryProvider` | `DriftAvailabilityRepository` | Raw inputs can be stored and observed; availability remains derived/uncertain. No current feature editor or inference integration exists. |
| Calendar source configuration | `CalendarSourceRepository` / `calendarSourceRepositoryProvider` | `DriftCalendarSourceRepository` | Configuration contract exists; current normal Calendar source sheet is not connected to Android discovery/permissions. External event contents must remain transient. |
| Personal Goals | `PersonalGoalRepository` / `personalGoalRepositoryProvider` | `DriftPersonalGoalRepository` | Goal definition and derived progress are implemented. The current Insights preview uses session state; full create/edit/manage UI and production action history are absent. |

All repository providers use `RepositoryAccessGuard`, require both enabled persistence and a ready lifecycle, and expose typed contract failures. This assessment found no missing repository contract that justifies schema work. The missing integration capability is application-level schedule assembly: no shared query currently combines Together plans with transient Android calendar projections for Today, Calendar and Agenda. Android calendar discovery and permission handling are also unimplemented. Appearance is intentionally outside these repositories. No source changes, tests or runtime behavior changes were made for this assessment.

**Source evidence:** application ownership and mutation revision are in `apps/mobile/lib/app/application_state.dart` and `apps/mobile/lib/app/app_shell.dart`; Today/Agenda are in `apps/mobile/lib/features/today/today_page.dart` and `apps/mobile/lib/features/agenda/agenda_data.dart`; Calendar state and fixture selection are in `apps/mobile/lib/features/calendar_page.dart` and `apps/mobile/lib/features/calendar/calendar_fixtures.dart`; Care/Cycle sessions are in `apps/mobile/lib/features/care/care_page.dart`, `care_fixtures.dart`, `care_activity_library.dart`, `care_preferences_model.dart`, and `care_inventory.dart`; Insights state and calculations are in `apps/mobile/lib/features/insights/insights_page.dart`, `apps/mobile/lib/domain/insights_calculator.dart`, and `insights_goals.dart`; appearance is in `apps/mobile/lib/main.dart` and `apps/mobile/lib/app/application_state.dart`. Contracts are in `apps/mobile/lib/domain/repository_contracts.dart`; implementations are `storage/activity_action_repositories.dart`, `care_idea_repositories.dart`, `scheduling_planning_repositories.dart`, and `personal_goal_repository.dart`; binding and security boundaries are in `storage/repository_providers.dart`, `repository_access.dart`, `database_providers.dart`, and `database_lifecycle.dart`.

**Confirmed Today copy defect (not changed in this assessment):** `apps/mobile/lib/features/today/today_page.dart` passes `suggestions[alternative]` into the featured reminder card in normal mode, with the initial alternative set to index 0. That text is “Bring her favorite chocolate.”, an unsupported personal-preference claim. The explanatory action and alternative cycling are demo-gated, but this initial suggestion text is not. Record this for a separately authorized correction before Today repository migration; no production behavior was changed here.

`CanonicalCompatibilityAdapters` in `apps/mobile/lib/domain/compatibility_adapters.dart` are pure, non-writing mappings. They exclude data explicitly classified as demo. They preserve canonical ActivityDefinition and PersonalGoal values when eligible; preference mapping preserves user fields while marking authorship/provenance unknown; inventory mapping requires a valid UUID and original creation/modification times; Cycle record mapping requires a verified consent-event association; Cycle settings never convert a legacy consent boolean into a grant. Insight action mapping requires a UUID, immutable snapshot, original local occurrence date, time-zone ID and known origin; reminder outcomes require canonical occurrence and delivery provenance. CalendarEvent, AgendaItem completion and generic Care suggestions have no mapping to historical actions or saved plans.

There is no durable personal repository dataset from pre-3.5 releases to migrate. Session values can exist only while the current process is alive. Before any authorized cutover, the owner must decide what happens to unsaved in-memory values: retain the session until explicit save, request a user-reviewed import, or leave them session-only. No silent bulk write, demo import, dual-write period, guessed metadata or destructive session reset is acceptable.

### Approved Stage 3.6 sequence and implementation status

**Gate before every cutover:** SEC-008 and the applicable pre-persistence security acceptance remain open. No substage may set the gate true by itself. Before repository-backed production writes, those requirements must be independently accepted and the owner must explicitly authorize opening the production gate. Until then, work can use synthetic namespaces only and existing normal-mode sessions remain authoritative.

| Proposed substage | Scope and repository flow | Compatibility/provider work | Focused tests and acceptance | Main risks/dependencies |
|---|---|---|---|---|
| **3.6.B — Care activity library (implemented boundary)** | Care reads via `careActivityDefinitionsProvider`; mutations flow through `careActivityCommandsProvider`. The app-scoped session remains authoritative while the production persistence gate is closed. | Reuses canonical `ActivityDefinition` and `ActivityRepository`. Forms own only unsaved editing state. No legacy-data transfer or feature adapter was needed. Care demos always remain session-only. | Focused tests cover session reactivity, synthetic repository path, validation/conflict behavior, multiple contexts, gate enforcement, demo isolation and Today copy. | Safe integration boundary only; no production persistence cutover. |
| **3.6.C — Care preferences and inventory (implemented boundary)** | Care observes `carePreferenceItemsProvider`/`careInventoryItemsProvider`; commands use the existing `PartnerPreferenceRepository` and `CareInventoryRepository` only when the gate is open outside demo/fixture mode. With the gate closed, the app session remains authoritative. | Forms own unsaved state. Existing canonical IDs, contexts, provenance, expiry, inventory units, nullable quantities and timestamps are preserved. No demo persistence, session transfer, Care-specific preference store or schema change. | Focused synthetic tests cover session reactivity under closed gate, repository projection/update, multiple contexts and provenance, expired history, hard boundaries, quantity null-vs-zero, demo isolation and failed-save draft preservation. | No meaningful legacy dataset exists. Values missing canonical inventory ID/timestamps are not converted or written. Gate stays closed; no production persistence acceptance. |
| **3.6.D — Cycle records and settings** | **Before:** Care, Cycle details and Cycle settings mutate the shared `CycleSession`. **After:** `cycleDataRepositoryProvider` exposes one `CycleDataRepository` load/watch and command path for records, consent events and tracking settings; widgets remain presentation consumers. | No automatic mapping of legacy `consent` boolean or unlinked records. Require reviewed policy for current-session records and explicit fresh consent before any new capture; keep privacy concealment local only if confirmed presentation-only. | Synthetic consent grant/withdrawal, capture denial, record edit/delete, history deletion vs full deletion, restart and gate tests; ensure withdrawal never reactivates or deletes silently. | Highest sensitivity; pending reminder invalidation remains unimplemented. This substage requires a reviewed consent/data-lifecycle UX and cross-domain invalidation design before cutover. |
| **3.6.E — Recorded action capture and Insights history** | **Before:** normal Insights receives no action source; optional inputs/demo fixtures are widget inputs. **After:** an approved action-entry workflow writes through `recordedActionRepositoryProvider`; Insights observes effective action and reminder outcome streams through the existing providers and passes them to the unchanged pure calculator. `InsightActionRecord` is not imported by inference. | The existing quick “Log gesture” route is a placeholder. A production logging workflow and its approved UX is a prerequisite, not part of this assessment. Ensure corrections are append-only and only effective versions reach analytics. | Synthetic explicit logging, snapshot immutability, correction/delete effects, original local date/time zone, denominator/unavailable semantics, and Insights regression tests. | Requires a separately approved action-entry scope; without it normal Insights history remains unavailable and this substage cannot produce real progress. |
| **3.6.F — Plans, reminders, availability, Calendar and Today/Agenda** | **Before:** Calendar uses widget-local state/demo events; Today/Agenda use the demo/session `AgendaSession`. **After:** approved Together-plan/reminder flows use `planningRepositoryProvider`/`reminderRepositoryProvider`; a shared application query composes Together plans with transient read-only Android calendar projections and `calendarSourceRepositoryProvider` settings for Calendar/Agenda/Today. | Also use `availabilityRepositoryProvider`; Today/Agenda completion stays distinct from action logging and complete-and-log calls the atomic idempotent repository command. Android calendar discovery/permission is separate platform work. Current create/plan/reminder/availability destinations are placeholders. | Synthetic plan/step/occasion, source visibility, missing-source, timezone/date, availability uncertainty, completion retry, reminder outcome and cross-domain rollback tests; screen regression tests preserve navigation and filtering. | Depends on Cycle consent invalidation, explicit action-log workflow, planning/scheduling UI approval, and native Calendar Provider/notification work where applicable. Do not copy external event contents or convert demo events. |
| **3.6.G — Personal Goals and Insights summary** | **Before:** Insights reads goals from `PersonalGoalSession`; no production action source exists. **After:** `personalGoalRepositoryProvider` supplies definitions and action-derived progress; dashboard period/chart state remains local. | `PersonalGoal` values are canonical, but demo scenarios must be excluded. Full goal management is deferred and requires its own approved UI scope; no goal count becomes persisted truth. | Synthetic active/paused/empty/unavailable tests, post-creation action eligibility, correction/deletion recomputation, repository observation and reporting-period independence. | Depends on 3.6.E action history. No synthetic defaults, fabricated progress, or relationship score. |
| **3.6.H — Saved Ideas and remaining workflow surfaces** | **Before:** current Profile Saved Ideas destination and create-plan/reminder/availability routes are placeholders. **After:** only approved UI flows use `savedIdeaRepositoryProvider` and corresponding existing Reminder/Planning/Availability providers; no screen is added by migration alone. | Preserve placeholder routes until their feature prompts are approved. Do not invent screens, repositories or actions as part of migration. | Per-workflow synthetic CRUD, observation, deletion, route and accessibility regressions as authorized. | These are currently repository-only capabilities, not existing functional screens. |
| **No migration — Appearance** | Keep `AppearanceController`, `AppearanceSettingsStorage` and `SharedPreferencesAsync`. | No database provider or general Settings repository. | Existing restoration, failure, live-theme and overlay tests remain the acceptance boundary. | Avoid coupling visual settings availability to encrypted database/key lifecycle. |

### Dependency and data-flow diagram

```mermaid
flowchart TD
  SEC[Security acceptance + explicit gate authorization] --> B[3.6.B Activity library]
  B --> C[3.6.C Preferences + inventory]
  C --> D[3.6.D Cycle consent/data]
  B --> E[3.6.E Recorded action capture + Insights history]
  D --> F[3.6.F Plans/reminders/availability + Calendar/Today/Agenda]
  E --> F
  E --> G[3.6.G Goals + Insights summary]
  F --> H[3.6.H Saved Ideas and remaining approved workflows]
  A[AppearanceController + SharedPreferencesAsync] -. remains separate .-> UI[Profile/theme UI]
  B --> R[Existing guarded Riverpod repository providers]
  C --> R
  D --> R
  E --> R
  F --> R
  G --> R
  H --> R
  R --> DB[Drift v5 / SQLCipher lifecycle]
  DB --> CLOSED{Default gate stays closed until separate approval}
```

The diagram is a proposed dependency order, not an implementation state. Before each feature cutover, synthetic tests must exercise the real repository provider under a test override or explicitly opened synthetic namespace while normal startup remains inert. Acceptance must include closed-gate denial, demo exclusion, no duplicate source of truth, domain-specific compatibility outcomes, reopen behavior, unchanged UI/routes, and no sensitive logs. Only approved post-security cutovers may add production repository use; feature-specific session transfer remains explicit and independently reviewed.

### Unresolved requirements and risks

- SEC-008, ARM64/physical-device compatibility, actual Android backup/restore and other open SECURITY_BACKLOG.md requirements are unchanged; no production cutover may precede their required review.
- Legacy Cycle consent booleans and records without consent-event links cannot be silently imported. Inventory source IDs/timestamps and Insight action snapshots/local-date/timezone may require user decisions or may be non-mappable.
- Generic suggestions, demo fixtures, Calendar demo events, placeholder reminder strings and temporary Agenda completion are not canonical records.
- There is no production action logging, plan/reminder creation, recurrence engine, notification delivery, Android calendar discovery, availability editor or full goal management UI. These need separate scoped approvals, and must not be smuggled into session migration.
- Pending consent-driven scheduling invalidation is still outstanding. It blocks any Cycle-dependent scheduling cutover until implemented and tested atomically.
- A repository-backed surface must not be wired to the default closed production gate in a way that crashes normal empty-state rendering. Define an explicitly reviewed unavailable/session-only UX state for any period while the gate is closed; do not open it as a workaround.

The ownership map and sequence were first recorded during Stage 3.6.A. The revised Stage 3.6 strategy treats each stage as clean feature integration, not legacy-data migration. Existing pure-domain mapping contracts are not invoked automatically by feature startup and are not used to bulk-transfer session values.

## Historical status — Stage 3.5.F consolidated repository acceptance

Stage 3.5.F accepted the existing schema v5 and all gated canonical repositories without changing production schema or ownership. The full default Flutter suite passed **516 tests**. The encrypted storage integration directory passed **48 tests** on the existing visible x86_64 API 36 16 KB emulator `emulator-5554` (runtime page size 16,384). After adding an injected transactional-migration failure case, the Goals integration file passed **7 tests**, including rollback and successful retry. Focused database lifecycle, repository access/gate, schema version and SQLCipher runtime unit tests passed **21 tests**. `flutter analyze` reported no issues and Dart formatting verification checked **142 files with 0 changed**.

The migration tests started from each supported prior schema version (v1, v2, v3 and v4) and advanced to v5, preserving existing records. The additional v4-to-v5 fault injection created an index-name conflict after the goals table DDL; the migration failed without advancing `user_version`, leaving no partial goals table and retaining the synthetic action. Removing the conflicting test index allowed retry to v5. No schema correction was needed.

Repository acceptance covered Activities and immutable snapshots/correction chains; Partner Preferences, Cycle consent/settings/history, Care inventory and Saved Ideas; Reminders, Plans/Occasions, Availability and Calendar sources; and derived Personal Goals. Repository providers remain guarded by the default-closed persistence gate and ready lifecycle. There is no general Settings repository: appearance remains in non-sensitive storage and Cycle settings remain owned by `CycleDataRepository`. No feature-session migration or real personal-data write occurred. Automatic consent-driven invalidation of pending scheduling work remains outstanding.

No security backlog item was closed or downgraded. SEC-008, ARM64/physical-device behavior, actual Android backup/restore and other applicable requirements remain open. The encrypted integration build reused the existing command-scoped Google Maven mirror and verified SQLCipher inputs; SEC-008 remains unresolved. Stage 3.5.F is complete; Stage 3.6.B adds only a gated feature boundary, with production personal-data persistence disabled.
Stage 3.6.C adds only gated Care preference/inventory provider boundaries and no table/schema or security changes. The focused Care, session, repository-access and overlay regression set passed 204 tests; Flutter analysis reported no issues, formatting checked 147 files with no changes, and Git/direct whitespace checks were clean. Synthetic repository doubles exercise projection and CRUD commands; there was no encrypted integration test because this stage made no native/storage implementation changes. The managed Flutter session was not running, so no emulator visual check or hot reload was performed. The production gate remains closed and no real personal-data writes, demo persistence, or session transfer occurred. Normal-mode Care remains session-backed. Appearance remains separately stored and Cycle remains on its current session owner. No security backlog item was closed or downgraded.

## Historical status — Stage 3.5.E Goals and Settings repositories

Stage 3.5.E advances `TogetherFoundationDatabase` to schema version 5. The transactional v4-to-v5 migration adds only canonical `personal_goals` definitions with status/category/frequency indexes and domain checks; earlier migration edges remain and preserve existing domain rows. `DriftPersonalGoalRepository` supports lookup, filtered observation, identity-preserving edits/status changes, deletion, and derived progress using the shared effective Recorded Actions query and `InsightsGoalCalculator`. It does not persist progress counters. The existing Insights UI still owns its `PersonalGoalSession`; no session migration occurred.

The canonical model does not define a separate general Settings entity or `SettingsRepository`, so no duplicate or speculative settings store was introduced. Sensitive Cycle settings remain within `CycleDataRepository`; non-sensitive appearance remains in `AppearanceSettingsStorage`/`SharedPreferencesAsync`. Cycle settings mutation, withdrawal, and deletion regression coverage passed in the existing Stage 3.5.C integration suite. Automatic consent-driven invalidation of pending scheduling work remains outstanding.

Stage 3.5.E focused encrypted integration results on the existing visible x86_64 16 KB emulator `emulator-5554`: Goals **6 passed**, Preferences/Care/Ideas **11 passed**, Scheduling/Planning **8 passed**, Activities/Actions **13 passed**. Coverage includes goal create/edit/pause/filter/delete and observation, effective action correction/deletion affecting derived progress, creation-time exclusion, measured-zero/paused distinction, encrypted goal reopen, v4-to-v5 migration preserving action history, cycle-setting/consent regressions, and the closed persistence gate. `flutter analyze` reported no issues and formatting verification reported no changes. The full regression suite was intentionally deferred to Stage 3.5.F. Builds reused the command-scoped local Google Maven mirror and existing verified SQLCipher inputs; SEC-008 remains open.

At the Stage 3.5.E checkpoint, the production persistence gate remained closed. No personal records were migrated or written outside synthetic test namespaces, and no security backlog item was closed or downgraded. Stage 3.5.F subsequently completed as described above; automatic consent-driven scheduling invalidation, dependency integrity, ARM64/physical-device behavior, backup/restore and other applicable security gates remain open.

## Historical status — Stage 3.5.D Scheduling and Planning repositories

Stage 3.5.D advances `TogetherFoundationDatabase` to schema version 4. The transactional v3-to-v4 migration adds reminder definitions/occurrences/outcome revisions, Moment Plans/steps/dependencies/schedule revisions, occasions with minimal optional external-event references, availability rules/exceptions/known commitments, calendar source configuration and complete-and-log idempotency records. The migration preserves all prior Activities/Actions and Preferences/Care/Ideas records.

Four gated repositories are now concrete: `DriftReminderRepository`, `DriftPlanningRepository`, `DriftAvailabilityRepository` and `DriftCalendarSourceRepository`. Reminder and plan completion use the shared Recorded Actions repository inside one Drift transaction with an idempotency ledger. Tests injected SQL failures after action insertion and verified the cross-domain operation rolled back. Plan aggregates enforce canonical dependency graphs and review state while preserving completed steps. Availability keeps unknown partner state uncertain. Calendar source identity is provider/account/calendar scoped; missing sources remain disabled until explicit rediscovery confirmation. No recurrence engine, notification delivery, consent-event invalidation integration, Android Calendar Provider access, availability inference or feature migration is implemented.

Stage 3.5.D ran 8 focused encrypted integration tests on the existing visible x86_64 16 KB emulator `emulator-5554`; Stage 3.5.B (13 tests) and C (11 tests) integration regressions also passed after the schema advance. Flutter analysis reported no issues. The v3-to-v4 migration test preserved existing Activity/Action data. All test records used a synthetic namespace. The production persistence gate remains closed, all real personal records remain session-only, and no security backlog item was closed or downgraded. The existing command-scoped Google Maven mirror and verified SQLCipher inputs under `/tmp` were reused; this does not resolve SEC-008.

## Historical status — Stage 3.5.C Preferences, Care and Ideas

Stage 3.5.C advances `TogetherFoundationDatabase` to schema version 3. The transactional v2-to-v3 migration adds shared Partner Preferences plus normalized contexts, Cycle consent events/records/settings, Care inventory and Saved Ideas. Existing Activity/Recorded Action rows are preserved; v1 databases advance through v2 to v3 in one upgrade transaction. The production persistence gate remains false and app startup does not open the database.

The four C repositories use canonical IDs, stable named codes, timestamps, local dates and null semantics. Partner preference expiry is inclusive; unknown provenance is preserved. Cycle recording requires tracking plus a verified consent grant explicitly associated with the record. Consent sequencing is monotonic; withdrawal appends and disables tracking without deleting history; deleting Cycle history and deleting all Cycle data are distinct operations. Inventory null quantity remains unknown and zero remains known empty. Saved ideas have typed gift/activity/message/other categories and remain separate from plans, reminders and actions. Care continues to consume the shared preference/activity domains; no second mutable store or UI migration was added.

Stage 3.5.C focused Android SQLCipher/Drift integration: **11 tests passed** on existing visible x86_64 16 KB emulator `emulator-5554` (runtime page size 16,384), covering preference queries/expiry/observation/transaction rollback, consent sequencing/withdrawal atomic rollback/deletion/unknown provenance, inventory unknown-vs-zero, idea type, encrypted persistence after reopen, gated Riverpod bindings, and v2-to-v3 migration preserving Activity/Action records. Stage 3.5.B Activity/Action integration regression: **13 passed**, including the updated v1-to-v3 migration path. Focused host domain/storage tests: **28 passed**. `flutter analyze` and formatting results are recorded in the final Stage 3.5.C acceptance commit. Gradle used the existing user-local mirror through a one-command `GOOGLE_MAVEN_MIRROR` variable and existing verified SQLCipher inputs under `/tmp`; the repository and global mirror configuration were not modified. This does not resolve SEC-008.

At the C milestone cutoff, all repository tests used a synthetic namespace. No real personal information was persisted, production startup remained inert, and the gate remained closed. SEC-008 and other security requirements were unchanged; Stage 3.5.D began afterward as recorded above.

## Historical status — Stage 3.5.B Activities and Recorded Actions

Stage 3.5.B adds schema version 2 to `TogetherFoundationDatabase`: shared activity definitions, normalized contexts, append-only recorded actions and immutable versioned activity snapshots. The v1-to-v2 migration creates the related tables, indexes and guards in a transaction. `DriftActivityRepository` supports identity-preserving create/edit, contextual/category/planning filters, observation and definition deletion without deleting historical snapshots. `DriftRecordedActionRepository` writes action/snapshot pairs atomically, appends non-branching corrections, exposes effective leaves separately from correction history, and deletes full correction chains explicitly. Plan-step and reminder-occurrence IDs are retained without premature cross-domain foreign keys.

Only the Activity and Recorded Action Riverpod providers are concrete. They require the existing ready database lifecycle and persistence gate on provider access, every operation, and each stream emission. The gate remains false in the application; startup does not create/open production storage. The existing Care session and UI remain unchanged, no feature migration was performed, and no real personal information was persisted.

Stage 3.5.B validation on 2026-12-05: 13 Android SQLCipher/Drift integration tests passed on the existing visible x86_64 `together_api36_16k` AVD (`emulator-5554`, runtime 16,384-byte pages). Coverage included CRUD/filtering/observation, transactional context replacement, immutable action/snapshot guards, snapshots surviving definition edits/deletion, correction effectiveness/history/deletion, missing/unsupported snapshot detection, append rollback, encrypted data after close/reopen, index presence, and v1-to-v2 migration. A focused host run passed 52 tests across repository access/gate, schema-version, ActivityDefinition, RecordedAction, and Care activity regressions. `flutter analyze` reported no issues; final formatting verification reported 0 changed files. No full Flutter suite was run for this scoped stage.

The integration build reused the verified SQLCipher outputs and source-signature checks under `/tmp/together-stage-3.4.A.1-R.9Fgy3R/evidence/`; only temporary symlinks under `/tmp` combined the existing split inputs. Gradle used command-scoped `GOOGLE_MAVEN_MIRROR=https://en-mirror.ir` because direct Google Maven access was unavailable. The Pub generator packages resolved offline from the existing cache. These do not resolve SEC-008: mirror/cache dependency integrity remains unverified. No source inputs or POC evidence were added to Git.

At the Stage 3.5.B close, production personal-data persistence remained **NO-GO**. SEC-008, SEC-009, SEC-011–013 and other applicable requirements remained as listed in `SECURITY_BACKLOG.md`; the repository providers were inaccessible with the default closed gate. Stage 3.5.C was the next milestone at that historical checkpoint.

## Historical status — Stage 3.5.A repository foundation

Stage 3.5.A adds storage-independent repository contracts for activities and action history, reminders, plans and occasions, shared partner preferences, Cycle data and Care inventory, saved ideas, availability, Calendar source configuration, and personal goals. It reuses canonical domain entities and the existing ActivityRepository import path. Contracts define null/empty query semantics, initial-snapshot watch streams, typed failures without raw database/platform detail, aggregate write boundaries, and preservation of IDs/creation instants. Manual Riverpod override points exist for each personal-data repository; their unbound defaults fail closed. Appearance stays on `AppearanceSettingsStorage` and `SharedPreferencesAsync`.

`RepositoryAccessGuard` and its Riverpod provider check the persistence gate and current lifecycle phase immediately before repository access. The gate remains false. No domain repository implementation, feature table, data migration, or personal-data write flow was added. Focused shared-contract plus domain tests **113 passed**; Flutter analysis reported no issues; formatting verification reported 5 Dart files checked and 0 changes. The full suite was not rerun for this contract-only milestone; Stage 3.4.C.4's 507-pass full-suite result is historical. The database foundation is accepted only for the existing C.4 scope; personal-data persistence remains NO-GO.

Repository implementation sequence: B Activities and recorded actions; C Preferences, Care and Ideas; D Reminders, Planning, Availability and calendar sources; E Goals and Settings; F repository acceptance. Cross-domain operations require explicit application command boundaries and transactional implementations; this stage provides no transaction guarantee.

## Current status — Stage 3.4.C.4 security acceptance (foundation accepted; personal persistence still gated)

C.4 closes SEC-001 for the tested replay protocol only and SEC-010 for the process-interruption transition after envelope commit but before database creation. On the existing visible x86_64 API 36 16 KB emulator, 3 replay/mismatch integration tests passed; the synthetic envelope-only app process was force-stopped and relaunched, and both existing-open and fresh-init retry failed closed with the envelope unchanged and no database created. The synthetic namespace was cleaned afterward. No general rollback resistance or physical power-loss behavior is claimed.

C.4 also fixed a Dart MethodChannel key-buffer defect: immutable codec-owned `Uint8List` views could throw during clearing after the key had been copied, failing lease creation. The implementation best-effort clears the decoded value when mutable, always clears owned transfer/lease buffers, and tolerates an immutable codec view. Focused key-vault/lifecycle/schema unit tests **9 passed**; replay integration tests **3 passed**; the full default Flutter suite **507 passed once**; analysis and formatting checks are recorded for C.4. No real personal data or production database was created.

Readiness: encrypted storage foundation **accepted at this scoped level**; synthetic-only repository development **GO**; real personal-data persistence **NO-GO**; public release **NO-GO**. SEC-008 dependency artifact integrity, ARM64 runtime, physical-device Keystore behavior, actual Android backup/restore, broader lifecycle/logging/deletion acceptance and other P0 gates remain open as listed in `SECURITY_BACKLOG.md`. The default persistence gate remains closed.

## Historical status — Stage 3.4.C.3 encrypted database foundation (implementation complete; personal persistence still gated)

At C.3 acceptance, `TogetherFoundationDatabase` was version 1 and contained only `storage_metadata`; there were no domain tables or repositories. The lifecycle gate defaulted closed and was not invoked during ordinary startup. Fresh initialization required explicit authorization and absence of database/envelope/Keystore/sidecar artifacts. Existing open was non-creating. SQLCipher was verified and keyed before schema statements, with integrity/configuration checks and no SQLite fallback. Typed failures preserved artifacts; a database handle remained owned after a failed close for safe retry. Stage 3.5.B's schema-v2 extension is documented in the current-status section above.

C.3 validation on 2026-12-05: focused lifecycle/schema tests **8 passed**; Android SQLCipher/Drift integration tests **7 passed** on existing visible `together_api36_16k` (`emulator-5554`, runtime 16,384-byte pages); separate synthetic writer/reader APKs passed a true process stop/relaunch readback; Gradle JVM key-vault suite **11 passed**; Android key-vault instrumentation **2 passed**. Flutter analysis reported no issues; Dart formatting verification passed. Debug APK assembly and ordinary no-demo managed Flutter launch succeeded. APK contains arm64-v8a/x86_64 `libsqlcipher.so`; `zipalign -c -P 16 4` passed and inspected ELF LOAD segments use 0x4000 alignment. Normal startup logs contained no exception/overflow; cold startup showed renderer-width-zero and skipped-frame notices. The normal app's `no_backup` directory was absent after startup. The existing user-local Google Maven mirror was supplied only through the command environment; artifact integrity remains unresolved under SEC-008.

All C.3 database tests used synthetic test namespaces and data. No production key/data file was created by normal startup, no user feature state was migrated, and no real personal data was persisted. SEC-007 is complete only at the encrypted foundation scope. At C.3 closeout, SEC-001 remained blocked pending older-envelope replay acceptance; C.4 now closes only that tested replay scope. SEC-008 and remaining pre-persistence gates stay open/blocked. ARM64 runtime, physical-device behavior, actual Android backup/restore, power-loss durability, key rotation/recovery and complete logging review remain unverified/deferred. Current initialization interruption coverage is limited to the envelope-committed/database-absent process-stop transition described above.

## Stage 3 platform decision

Together is Android-only. Flutter remains the framework; Kotlin is reserved for Android integrations. The iOS scaffold is retained but inactive, with no iOS support, build, release or verification commitments. GitHub is code hosting only: no API, Actions, CI/CD, remote builds, remote testing or authenticated artifact verification. Local commits and normal pushes to the configured origin are authorized at reviewed checkpoints; never force-push or commit secrets, personal data, keys, credentials, machine-specific configuration or disposable POC artifacts.

## Historical status — Stage 3.4.B encryption architecture selected (2026-12-04)

Stage 3.4.A is closed as investigation and disposable POC. Stage 3.4.B selected the evaluated baseline: Drift 2.35.4; locally compiled SQLCipher 4.21.0/OpenSSL 4.1.1 from publisher-signature-verified sources; native Kotlin Android Keystore envelope for a random 256-bit database key; Android private backup-excluded storage; and existing application-level Riverpod ownership. Flutter Secure Storage is not selected for database keys. SQLite3MultipleCiphers and package-provided encryption binaries were not selected. Version numbers are evaluated baselines, not permanent update prohibitions.

The selection did not itself implement persistence. C.2 now implements the native key-envelope boundary, but personal records remain session-only and there is still no physical schema, repository, database, or sensitive-data store. The POC used synthetic data outside the repository. x86_64 SQLCipher/Drift runtime checks passed on 4 KB and 16 KB environments, but current-protocol process interruption, actual Android backup/restore, ARM64 and physical-device Keystore behavior, and power-loss durability remain unverified. The old POC journal HMAC did not prevent replay of a valid `KEY_READY` state. Production C.2 writes and reads no journal; fresh key initialization requires no database/envelope/alias, while normal retrieval requires an existing database and envelope. A replayed marker with a missing database is rejected. SEC-001 remains blocked until C.3 proves that replay of an old envelope beside an existing database cannot lead to database replacement or plaintext/empty fallback. Detailed IDs and gates are in `docs/development/SECURITY_BACKLOG.md`.

Stage 3.4.C.1 and C.2 are implemented at their stated scopes. No real personal data may be persisted until all pre-persistence gates are accepted. Power-loss simulation, cross-machine reproducibility, advanced root-level rollback protection, key rotation and advanced recovery remain deferred V1 hardening with explicit residual risk.

## Historical status — Stage 3.4.C.1 native build integration (complete)

Added exact Drift 2.35.4 and sqlite3 3.9.2 direct dependencies, an explicit sqlite3 hook selecting Android `libsqlcipher.so` without package-binary fallback, Android startup verification of SQLCipher 4.21.0 / SQLite 3.54.1 using an in-memory probe, and `tools/android/build_sqlcipher_android.sh`. The script verified the publisher-signed source archives and built API-24 arm64-v8a/x86_64 libraries with 16 KB ELF alignment and generated license notices under ignored `apps/mobile/build/` output. No artifacts or source archives were added to Git.

The debug APK assembled for arm64-v8a/x86_64, packaged both `libsqlcipher.so` files plus license notices, included no `libsqlite3.so`, passed 16 KB `zipalign`, and retained 0x4000 ELF LOAD alignment. Packaged hashes equal the generated binaries after `llvm-strip --strip-unneeded`. It installed and launched through `scripts/flutter-dev` on the existing x86_64 16 KB emulator (`emulator-5554`, runtime page size 16384); the startup preflight accepted the pinned engine before the Today screen rendered. Screenshot: `artifacts/stage-3.4-c1/normal-startup.png`. The runtime log contained no Flutter exception or overflow; transient startup zero-width renderer and skipped-frame notices were present.

Official Google Maven artifact URLs returned HTTP 404 in this environment. C.1/C.2 builds used the existing user-local Gradle mirror script with command-scoped `GOOGLE_MAVEN_MIRROR`; no mirror configuration changed or entered Git. Integrity of Gradle/Pub artifacts remains open under SEC-008. The x86_64 raw library hash differs from the earlier POC due to its different `SOURCE_DATE_EPOCH`: the older one-ABI run used 1796368884 (hash `2ba326f3…2a807316b`); C.1 uses 1796368822 (hash `8a752638…762b9b47`), matching the existing same-epoch two-ABI reproducibility evidence. ARM64 runtime and database creation remain unimplemented or separately gated; no personal data may be persisted.

## Historical status — Stage 3.4.C.2 production key envelope (complete at key-boundary scope)

`AndroidDatabaseKeyVault` (`apps/mobile/android/app/src/main/kotlin/dev/together/together/storage/`) generates a random 256-bit database key, wraps it with a non-exportable Android Keystore AES-256-GCM key, and atomically stores a strict version-1 authenticated envelope under `Context.noBackupFilesDir`. No persisted state journal is used. Separate fresh-init and existing-key APIs enforce that fresh initialization sees no database, envelope or alias, while existing-key retrieval requires an envelope and an existing database file. Missing, inaccessible, malformed/tampered and inconsistent states are typed and fail closed; an existing alias/envelope is never replaced. It creates no database and is not connected to personal feature sessions.

`DatabaseKeyMaterial` exposes callback-scoped byte copies and clears them after the callback and on close. This reduces exposure but does not guarantee JVM/native memory zeroization. C.3 must create/open the SQLCipher database under one explicit lifecycle, check database integrity before use, reject any missing/mismatched artifacts without reset or fallback, and keep key material scoped to the open operation. Actual Android backup/restore, atomic-write process interruption, physical-device behavior, ARM64 runtime and power-loss durability remain open or blocked.

C.2 validation: 11 JVM key-envelope tests and 2 Android instrumentation tests passed. The instrumentation tests exercised the actual Android Keystore on the visible `together_api36_16k` AVD (`emulator-5554`, runtime page size 16384) using synthetic artifacts; they covered create/reopen, alias removal, envelope tampering, no-backup path and replay-marker rejection when the database is missing. Focused Flutter SQLCipher preflight tests passed 5; `flutter analyze` reported no issues; Dart formatting changed 0 files. The managed Flutter session rebuilt and launched the normal Today screen with no demo flags. Logs contained no exception or overflow; transient renderer-width-zero and skipped-frame notices appeared. Production persistence remains NO-GO; SEC-008 and the other open gates remain in `SECURITY_BACKLOG.md`.

## Current status — Stage 3.2 shared state and appearance

Stage 3.2 is accepted at the application-state, non-sensitive settings, Android debug-build and normal-mode runtime scope. Root `ProviderScope` owns manual Riverpod providers for shared sessions, demo configuration, clock and appearance. Existing Agenda, Care and Insights session instances survive navigation for the app process. The Today demo and Daily Agenda share the same schedule/completion session. Feature filters, selections, forms, scroll and animation remain widget-local.

Appearance alone is persisted, using `SharedPreferencesAsync` behind the testable `AppearanceSettingsStorage` abstraction. Startup restores System/Light/Dark before building the themed app; invalid/missing/read failures fall back to System, writes are best effort and theme updates are immediate. Dark, Light, and System selection were checked across actual process termination and relaunch on `emulator-5554`. A synthetic Care preference disappeared after process termination, confirming the session-only boundary. Normal-mode Today, Calendar, Care, and Insights were opened and visually checked.

Android debug packaging and managed launch succeeded using a user-local Gradle mirror init script and temporary `FLUTTER_STORAGE_BASE_URL` / `GOOGLE_MAVEN_MIRROR` environment values. The user-reported manual `assembleDebug` completed in 1m 8s; the managed workflow also rebuilt and installed successfully. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, package `dev.together.together`, version `0.1.0`, min SDK 24, target SDK 36. The user-local `~/.gradle/init.d/mirrors.gradle` was inspected but not changed or committed. The mirror endpoints are third-party sources; this is development acceptance, not evidence that official Google Maven retrieval is reliable or a production supply-chain approval. See `docs/product/ACCEPTANCE_CRITERIA.md` for the command, screenshots, and reproducibility/security limitations.

The earlier Stage 2.5 report below is historical for its validation and screenshots. Stage 3.2 dependencies resolved to `flutter_riverpod` 3.5.0 and `shared_preferences` 2.5.6. The Android preferences implementation pulls JNI transitively; 16KB memory-page verification remains a future native/release gate. No Drift, SQLCipher, secure storage, database schema, production repositories, notification scheduling or native calendar integration was added. Stage 3.2 acceptance does not close those production security and persistence requirements.

Git history is preserved: reviewed Stage 2 baseline `51af37e` and Android-only documentation checkpoint `2a9fed1`. Changes are committed only in reviewed local checkpoints; no remote push occurred.

## Current status — Stage 2.5 final consolidation (2026-12-02)

Stage 2 is complete and ready for closure. The current accepted application includes Today, Calendar, Daily Agenda, Care and Insights Overview in the approved shell, plus their secondary Care and Cycle pages. These are UI and session-backed features; the app has no storage-backed production repository or durable personal-data store. A domain `ActivityRepository` contract exists without a production implementation. See `docs/design/SCREEN_INVENTORY.md` for implemented destinations and placeholders, `docs/architecture/SYSTEM_ARCHITECTURE.md` for state ownership, and `docs/product/ROADMAP.md` for the proposed Stage 3 sequence.

The latest executed full suite is **405 passing Flutter tests**, from the Stage 2.4.G.2 implementation/validation session on 2026-12-02 (not a new Stage 2.5 test run). The associated focused Calendar/navigator/Insights/Profile suite passed 51 tests; analyzer, formatting, diff and direct whitespace checks were clean. Managed reload succeeded. Light/dark Calendar navigation and the Profile Appearance sheet at 320 dp / 2× were visually reviewed. Emulator was restored to 1080×2400, density 420, font scale 1.0, light mode, Today. Runtime review did not find a reproducible Flutter exception or overflow.

Final design baseline: adaptive shared `TogetherSegmentedControl` and `TogetherFilterPill`; anchored full-width dropdown menus; shared native date picker/date fields with sage selected-day styling and balanced actions; overlays update with live theme; dark-mode dock contrast and sage FAB; compact animated shared Calendar/Insights period navigation with conditional calendar-check shortcuts; Insights abbreviated localized ranges; independent Care kit quantity controls; and the final Profile Appearance spacing (24 dp before heading, 12 dp before selector, 16 dp above safe area). Details are in `docs/design/DESIGN_SYSTEM.md` and `DESIGN_APPROVALS.md`.

The ten Stage 2.2 architecture principles and Stage 3.1 technology decisions are recorded in `docs/adr/DECISIONS.md`. Riverpod and appearance-only `shared_preferences` are implemented for Stage 3.2. Drift, SQLCipher and the native Kotlin Keystore envelope have been selected as an evaluated baseline, but production persistence, key lifecycle and repositories remain gated by `SECURITY_BACKLOG.md`. Stage 3.3–3.8 are tracked in `docs/product/ROADMAP.md`; security gates must pass before sensitive personal information is persisted.

Outstanding: no production database/repositories, persistent personal data, encryption/key lifecycle, native Calendar integration, or production notification scheduling. Some profile workflow destinations, full action logging, personal goal management, advanced Insights pages and planning behaviors remain placeholders/deferred. Helper-level debug isolation tests do not replace compiled profile/release verification. At 320 dp / 2× text, the navigation dock wraps into two rows and reduces vertical content space, though it did not clip in the latest visual check. Renderer-width-zero/skipped-frame notices were reported in earlier startup logs, not reproduced as Flutter exceptions in the latest review. The repository baseline is now tracked; direct whitespace and Git diff checks are available.

## Stage 2.3 final acceptance — historical record

Stage 2.3 is complete and accepted, including documentation-only Stage 2.3.C. D01–D05 corrections cover Today reminder integrity, shared debug-only demo gating, normal-mode Calendar source isolation, consistent Today/Agenda demo session data, and generic Care suggestion semantics. D06–D07 corrected `ANALYTICS_ENGINE.md` and `DATA_MODEL.md`. The latest Stage 2.3.B validation results are historical context, not newly executed Stage 2.3.C checks: default suite 366 passed; Care Overview 45 passed; Cycle settings 22 passed; Upcoming and Ongoing Care demo suites 46 passed each; analyzer reported no issues; formatting verification left 82 files unchanged. See `docs/product/ACCEPTANCE_CRITERIA.md` for the acceptance record.

At the Stage 2.3 boundary, profile/release demo isolation had helper-level tests but no compiled-application verification; files were untracked; startup renderer-width-zero/skipped-frame notices had been seen; and Care segmented labels wrapped at 320 dp / 2×. Stage 2.4.A resolved the label wrapping; the other limitations are reviewed in the current Stage 2.5 status above. Production persistence, encryption, shared production repositories, native calendar integration and notification scheduling were not implemented by Stage 2.3.C and remain deferred.

The immediately preceding Phase 3.5.1 Insights acceptance is recorded below as historical context. Its acceptance remains at the documented UI/session-calculation scope; no new tests or screenshots were produced for Stage 2.3.C.

Insights milestones A–F are complete at current UI and session-calculation scope. `InsightsPage` is the existing `/insights` IndexedStack destination. It owns selected reporting/chart/heatmap state and an in-memory goal session while mounted. Pure-Dart calculators consume explicit action/reminder records; the shell has no production history source. `SHOW_INSIGHTS_DEMO` gates fictional debug data, and `INSIGHTS_DEMO_GOAL_STATE` selects goal display states only under that gate. Week, Month, Quarter, Year and custom domain periods use local calendar days; trend buckets and heatmap coverage semantics are described in `docs/architecture/DATA_MODEL.md`.

Final acceptance validation: 358 default Flutter tests passed; 58 focused Insights/domain/widget/shell tests passed; `flutter analyze`, format verification and `git diff --check` passed. Managed emulator review covered all reporting periods, historical navigation, goal scenarios, dark mode and 320 dp / 2× text. Startup logs included renderer-width-zero notices and skipped frames, with no reproducible application exception or overflow. Normal mode has no action/reminder history source and begins with no synthetic goals. No logging, persistence, full goal management, authentication, consent/data lifecycle integration, notification or scheduling is implemented.

Fresh Insights review screenshots are under `screenshots/insights-final/` and `screenshots/`. This status supersedes the older handover note below that says Phase 3.5 has not started; earlier Calendar and Care diagnostics remain historical.

Date: 2026-11-30

> **Superseded status note — 2026-12-01:** This handover is a historical Calendar diagnostic snapshot. Its runtime flags, incomplete-component list, and test-count statements below are not current. Phase 3.2 Calendar and Phase 3.3 Daily Agenda have since advanced, and Phase 3.4.4 Cycle details/settings is complete at session/UI scope. The current managed Care demo was verified with `flutter run -d emulator-5554 --dart-define=SHOW_CARE_DEMO=true --dart-define=CARE_DEMO_STATE=upcoming`. See `docs/design/SCREEN_INVENTORY.md`, `docs/architecture/SYSTEM_ARCHITECTURE.md`, and `docs/product/ACCEPTANCE_CRITERIA.md` for current status. Historical root-cause notes below are retained for diagnostic context, not as descriptions of current defects.

> **Care status — 2026-12-01 snapshot:** Phase 3.4 Care Manager, including Phase 3.4.5 Care activity library Milestone F, was complete at UI and session-functionality scope. `CarePage` owns one `CareActivitySession`; the Overview summary and secondary library route share it, and the shell preserves it while the app process remains alive. Normal mode starts with an empty activity library. `SHOW_CARE_DEMO` uses fictional examples. No persistence, planner, scheduling, reminders, or activity history is implemented. At the time of this snapshot, Phase 3.5.1 Insights had not started. Final Care suite at that point: 303 passing tests; focused activity/library/Overview tests: 77 passed; Care/Cycle regression tests: 126 passed; debug demo-mode integration: 1 passed. Analysis and formatting were clean. A simulated keyboard inset leaked from an existing widget test into its next test; teardown now resets it, and the shell-level session-preservation test passes in suite order. The Care screenshots are under `screenshots/care-activities/`.

## Current runtime

The active repository is `/home/mhmd/Repos/github.com/mrbooshehri/together`. The managed session is `together-flutter`, running:

```text
flutter run -d emulator-5554
```

The connected device is `emulator-5554` (`ourpot_api36`, Android 16/API 36). The Android application package is `dev.together.together`. The current session has no Dart defines, so `SHOW_CALENDAR_DEMO` and `SHOW_TODAY_DEMO` are false. The normal application entry point is `apps/mobile/lib/main.dart`.

## Verified widget architecture

```text
TogetherApp
└── TogetherAppShell
    ├── IndexedStack of destination Navigators
    │   └── CalendarPage (apps/mobile/lib/features/calendar_page.dart)
    │       └── SafeArea → ListView
    │           ├── TogetherShellHeader
    │           ├── Calendar heading and period selector
    │           ├── Month: TogetherCard → _Month → TableCalendar
    │           ├── Year: _Year → GridView.builder → _YearMonthTile
    │           ├── _YearLegend
    │           ├── occasion TogetherGradientCard
    │           └── Calendar sources action
    └── TogetherNavigationDock
```

Shell routing is in `apps/mobile/lib/app/app_shell.dart:118-160`. The Calendar route is selected at `app_shell.dart:138-142`. Calendar state, Month/Year presentation, TableCalendar integration, Year tiles, legend, occasion card, source sheet, and event card are currently concentrated in `apps/mobile/lib/features/calendar_page.dart`.

## Verified root causes

The repeated Year overflow is caused by the Year `GridView.builder` using an indirect fixed geometry:

```dart
gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: columns,
  crossAxisSpacing: 10,
  mainAxisSpacing: 10,
  childAspectRatio: 1.65,
)
```

Location: `calendar_page.dart:392-400`.

Each `_YearMonthTile` also contains TogetherCard padding, a scaled month label, an 8 dp gap, and an indicator row (`calendar_page.dart:416-472`). At larger text scales, the aspect-ratio-derived height is not content-driven and produces bottom overflow. The correct direction is content-driven Rows/Columns or another adaptive delegate; no code change was made in this handover.

The earlier TableCalendar runtime failure was caused by `lastDay: DateTime(2035)`, which means January 1, 2035 rather than the end of the year. The current source uses `DateTime(2035, 12, 31)` and bounds Month/Year navigation to 2020–2035. TableCalendar is wrapped in a keyed subtree to avoid stale internal page-controller state. Historical logs still contain earlier exceptions; a fresh cleared-log reproduction is still desirable.

The occasion card is rendered by the parent page after mode-specific content (`calendar_page.dart:205-212`). Its current source alignment is the page’s 24 dp ListView padding, but earlier screenshots reflected inconsistent placement caused by Year-specific content and prior implementations.

`TogetherEventCard` exists at `calendar_page.dart:490 onward`, but it is only used by the temporary Year “Coming up” list. Month mode no longer renders an event-card collection, so the shared event-card architecture is incomplete.

## Current implementation status

Implemented and retained:

- TableCalendar Month mode.
- Compact Year month tiles.
- Shared Calendar state: current date, focused period, selected date, mode, filters, and demo flag.
- Month/Year switching and navigation.
- Category indicators and legend.
- Calendar source sheet.
- Root-navigator modal presentation.
- Floating navigation and bottom clearance calculation.
- TogetherEventCard component, partially connected.

Incomplete or structurally inconsistent:

- Month and Year do not yet share a fully unified page hierarchy.
- Year still has a mode-specific “Coming up” event section.
- Month has no shared event-card list.
- Occasion/event ordering and shared card presentation require a coordinated presentation refactor.
- Dedicated Calendar geometry and visual regression coverage is missing.

The approved design is the Unified Calendar: Month and Year are modes of one page. Changing mode changes information granularity, not page identity or shared structure. Both modes should share the header, calendar surface treatment, legend/filter access, event-card language, and next-occasion placement.

## Test coverage gap

The reported 46 passing tests are primarily domain, design-system, shell, showcase, and responsive-shell tests. They do not assert Calendar tile dimensions, section ordering, occasion-card width or placement, event-card geometry, Year-specific content, or visual spacing.

The previous responsive tests had `tester.takeException()` assertions removed during earlier overflow debugging. Those assertions must be restored before relying on the responsive suite as a rendering-error guard. No application tests were changed during this diagnostic or handover task.

## Recommended next approach

Use a targeted Calendar presentation-layer refactor while retaining the current state and data logic (option B from the diagnostic report):

- Keep `_CalendarPageState`, TableCalendar, filters, sources, date bounds, modal helper, and synthetic provider behavior.
- Split shared page structure from Month and Year surfaces.
- Replace the aspect-ratio Year grid with content-driven adaptive month tiles.
- Connect one shared event-card collection component where event lists are approved.
- Place one shared occasion card after the shared event section.
- Add focused Calendar widget and geometry tests before further visual tuning.

Do not replace TableCalendar, add native calendar integration, implement Daily Agenda, or introduce new backend or automation infrastructure.

The historical Calendar notes above are retained for context. For Care activity behavior and deferred production requirements, use `docs/architecture/DATA_MODEL.md`, `docs/architecture/SYSTEM_ARCHITECTURE.md`, `docs/design/SCREEN_INVENTORY.md`, and the Phase 3.4.5 entry in `docs/design/DESIGN_APPROVALS.md`.

## Stage 3.3.C.3 — validation and migration readiness (2026-12-03)

Canonical pure-Dart serialization contracts and compatibility mappings are implemented for the current model foundation. Versioned codecs preserve stable string codes, nullable values (including unknown inventory quantity), UTC microsecond instants, date-only/local-time values, immutable activity snapshots and correction history. Unsupported entity/snapshot versions preserve the raw payload and fail explicitly. No generic reflection serializer, storage format dependency, live-session migration, production repository, or Drift schema was added.

Compatibility adapter behavior is explicit: existing user-authored activity definitions, Care preferences/inventory, eligible Cycle model candidates, and PersonalGoal values can be mapped without mutating their current owners. Demo fixtures are excluded. Cycle candidates with no verified consent association remain ineligible; legacy settings that imply tracking or consent require a verified versioned grant. Legacy Insights records without snapshots, origin, occurrence local date or zone report missing information. Temporary Agenda state, Calendar reminder strings, generic Care suggestions, and demo fixtures do not become canonical personal history.

Focused domain/serialization/mapping/cross-domain suite: **106 passed**. Full default Flutter suite: **493 passed**. `flutter analyze`: no issues. Formatting the edited domain/test files changed one test file; the final project-wide `dart format --output=none --set-exit-if-changed .` checked 112 files and found 0 changes. `git diff --check` and the direct trailing-whitespace scan of every edited file were clean. These are pure-Dart and repository checks only; they do not prove persistent transactions, real DST rules, restart durability, encryption, or Android integration.

### Physical schema readiness and Stage 3.4 handoff

| Incremental bundle | Dependencies / integrity boundary | Required validation |
|---|---|---|
| Activities + RecordedActions + correction versions | UUID primary keys; category/context indexes; action-definition reference nullable; unique correction predecessor/root constraints; retain snapshot after definition deletion; correction chain changes transactionally | Round-trip, unique IDs, immutable snapshots, one effective leaf, whole-chain deletion, idempotent retries |
| Preferences + Cycle settings/consent/records + inventory | Consent events precede associated records; deterministic event ordering; preference expiry index; Cycle records keyed independently; inventory nullable quantity | Consent withdrawal, legacy unverified records, history-only vs all-Cycle deletion, unknown vs zero |
| Occasions + MomentPlans + steps/dependencies/revisions | Plan/step UUID FKs; same-plan dependency constraint; unique sequence and dependency pairs; cycle prevention; action/plan links nullable | Approval, dependency graph, completed-step preservation, transactional complete-and-log |
| Reminders + recurrences/triggers + occurrences + deliveries/outcomes | Stable logical occurrence key; signed 32-bit notification ID unique while allocated; one effective outcome chain; optional plan/occasion/action references | Duplicate occurrence prevention, persisted scheduling decision, recurrence boundary, outcome correction |
| Availability + calendar source configuration | Subject/provenance IDs; unique source identity within Android account/provider scope; source name not identity | Precedence, overnight intervals, revoked/missing source, rediscovery review |
| Goals + saved ideas | Goal/action eligibility indexed by effective occurrence and category; ideas have no implicit plan/action FK | Goal creation boundary, effective-action-only progress, unavailable vs zero |

Minimum dependency order: secure database/key preflight first; then Activities with RecordedActions as one transactional bundle; then shared Preferences with Cycle consent/settings/records as one gated bundle; then planning/occasion records; then reminders; then availability/source configuration; then goals and ideas as individually needed. Introduce a bundle only with its feature and integrity tests. There is no legacy durable personal dataset requiring import. A future live-session handoff must be explicit, idempotent, and verified; it is not part of C.3.

Before Stage 3.4 implementation, verify trusted dependency provenance/integrity; compare SQLCipher and SQLite3MultipleCiphers; test Android native library loading and actual 16 KB page compatibility; positively verify encryption; fail closed for wrong/missing keys without deleting data; cover database, WAL, journal and temporary files; establish device-bound key generation, storage, restore/recovery and rotation policy; exclude automatic Android backups; and test non-destructive migration failure and explicit deletion. None of these security capabilities is implemented by the C.3 serializers or tests.

## Stage 3.3.C.1 — Shared Domain Foundations (2026-12-03)

Baseline verification started from clean `master` commit `e7bde08` (Stage 3.2 acceptance) on branch `feat/stage-3.3-c1-domain-foundations`; no prior user changes were present. The branch contains the C.1 implementation only; no database, UI redesign, new dependency or sensitive-data persistence was introduced.

Implemented pure-Dart `UuidV4`, `UtcInstant` (UTC microseconds), `LocalDate`, `LocalTime`, structural-only `TimeZoneId`, namespaced activity category/context code types, canonical `ActivityDefinition`, and version-1 immutable `ActivitySnapshot`. Activity snapshots exclude description and personal/preparation notes. An unsupported snapshot version throws an explicit exception preserving the raw payload. The `ActivityRepository` contract now accepts typed UUIDs but still has no implementation.

The Care UI/session keeps its existing `CareActivitySession` as the sole mutable activity-library owner. `care_activity_adapter.dart` maps its localized enums to canonical codes; creation uses secure UUIDv4 generation and UTC timestamps. Debug-only activity examples have fixed, valid synthetic UUIDv4 identifiers. No fixture was added to the normal session. Insights' existing Care-category mapping now reads stable category codes.

Validation for C.1 at its acceptance: focused domain/Care/Insights compatibility suite — 124 tests passed; full default Flutter suite — 438 tests passed; Flutter analysis — no issues; Dart formatting verification — unchanged after formatting. No emulator build was required for that pure-Dart change. `TimeZoneId` does not confirm actual IANA database availability or resolve DST. Care UI continues to select one context even though the domain accepts multiple. C.2 subsequently attaches snapshots to canonical in-memory recorded actions; neither these actions nor any personal session data are persistent.

## Stage 3.3.C.2 — Canonical Domain Entities (complete)

Implemented in-memory pure-Dart contracts for recorded actions and correction chains; MomentPlan, Occasion, plan steps, dependencies and schedule revisions; reminders with trigger strategy, recurrence, scheduling decisions, occurrence delivery and outcome corrections; shared partner preferences; canonical Cycle consent/settings/records/deletion scopes; canonical inventory; availability rules/exceptions/commitments and conservative resolution; scoped Calendar source configuration and transient all-day/timed projections; SavedIdea; and UUID-backed PersonalGoal progress. The canonical Insights goal calculator counts only effective recorded actions at/after goal creation, while the existing session-only goal owner remains in place. These entities do not replace the UI's Care/Cycle/Agenda models or sessions.

Pure in-memory rules reject correction branches/cycles, plan dependency cycles and invalid completion, duplicate logical reminder occurrences, multiple independent outcome roots, invalid consent ordering/provenance, invalid Cycle overlap, and inconsistent availability/source values. Cycle withdrawal retains records and disables tracking; deleting history retains consent/settings; deleting all Cycle data clears all Cycle information. Unknown legacy consent is preserved but cannot authorize processing. Calendar sources default disabled and rediscovery requires review. This milestone adds no repository, session migration adapter, database, production serialization format for every entity, notification delivery, Android calendar integration, DST resolver, planner, transaction, secure deletion, or persistence.

C.2 validation: focused canonical/foundation/goal domain suite — 66 tests passed; updated plan lifecycle test — 8 passed; an earlier Care/Calendar/Insights compatibility regression batch — 234 tests passed; final full default Flutter suite — 476 tests passed; `flutter analyze` — no issues; Dart formatting — 106 files checked, 0 changed; `git diff --check` and the direct trailing-whitespace scan — clean. The full suite includes the final source changes. No emulator build was needed for these pure-Dart contracts. No new dependencies or persistence were added. Implementation/tests commits: `6b9b6c1` (`feat: add canonical domain entity contracts`) and `27a4342` (`fix: require validated steps before plan completion`). Documentation commits: `ad093e4` plus the final handover update.
