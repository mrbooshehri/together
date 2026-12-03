# Data model status

## Platform and persistence boundary

Together is Android-only. The iOS scaffold is retained but inactive and has no current data, release or verification requirements. Personal feature records remain session-only unless a section explicitly states otherwise. Stage 3.2 persists only non-sensitive appearance mode; no personal record, consent, cycle, inventory, preference, goal, activity or reminder data is written to preferences storage. Drift/SQLCipher persistence remains gated by Stage 3.4 encryption verification.

The production persistent schema remains proposed. The current app also has in-memory, session-only models for implemented Today, Calendar, Daily Agenda, Care, inventory, preferences, cycle, and Insights presentations. These are not production repositories or durable storage.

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

## Care activity library — implemented, session-only

`ActivityDefinition` is now the shared pure-Dart activity definition. It uses a validated UUIDv4, required trimmed name, namespaced `ActivityCategoryCode`, a set of `ActivityContextCode` values, optional description, optional positive whole-minute duration, optional Care personal notes, preparation-required flag with conditional preparation notes, planning-availability flag, and UTC creation/modification instants. Context codes are unique; `care.any_time` is mutually exclusive with specific contexts. Category/context serialization uses stable string codes, never enum ordinals. The Care presentation adapter maps the existing localized Care category/context selectors to those codes. The current Care UI still selects one context at a time; the domain model accepts multiple applicable contexts.

`CareActivitySession` remains the only mutable in-memory activity library. It rejects duplicate UUIDs, updates a saved activity without changing identity or creation timestamp, changes planning availability without erasing other fields, filters by the Care adapter category, reports total and available counts, and creates an unsaved duplicate draft with a new UUID and timestamps. The draft is added only after the user saves it. Deletion is initiated through a confirmation flow in the UI. The session remains owned by `CarePage` and shared with its Overview summary and secondary activity-library route. Normal mode creates an empty session. Fictional examples use valid fixed synthetic UUIDv4 values and remain isolated behind the existing debug Care demo fixture mechanism.

`ActivitySnapshot` is an immutable version-1 value object that copies only activity name, category code, applicable contexts, estimated duration, and preparation-required state. It excludes personal notes, description and preparation notes. Explicit action notes belong to the deferred `RecordedAction` model, not to the reusable-definition snapshot. Unsupported snapshot versions raise `UnsupportedActivitySnapshotVersion` with the original payload retained for recovery; callers must not silently discard it. Snapshot creation/serialization exists as a domain foundation only: there is no recorded action history or persisted snapshot storage yet.

Stage 3.3.C.1 also introduces Flutter-independent value types: `UuidV4`, microsecond `UtcInstant`, Gregorian `LocalDate`, wall-clock `LocalTime`, structurally validated `TimeZoneId`, and stable namespaced activity category/context codes. `TimeZoneId` does not validate against installed IANA rules and provides no daylight-saving resolution. These types have explicit string/integer JSON contracts and deterministic validation. UUID creation defaults to `Random.secure()` and permits an injected random source only for deterministic tests.

Planning availability is only a library setting. It does not evaluate consent, applicable context, personal boundaries, or other eligibility constraints; no planner currently consumes these definitions. Activity names, notes, session state, and operations are not persisted or logged.

## Insights analytics and goals — Phase 3.5.1, session-only

`InsightActionRecord` represents one explicitly logged action with a stable ID, local occurrence instant, optional analytics category and optional origin. It is separate from reusable `ActivityDefinition`; creating or enabling a library definition never creates an analytics action. Analytics categories (`InsightsCategory`) are separate from Care library categories. Only a small explicit typed mapping from Care activity category to analytics category exists; personal gestures and other ambiguous cases remain unclassified. `InsightReminderOutcomeRecord` represents an explicitly supplied reminder outcome; pending outcomes are excluded from the follow-through denominator.

`InsightsReportingPeriod` resolves Week (Monday–Sunday), calendar Month, calendar Quarter, Year and Custom ranges to inclusive local calendar days. Current partial periods compare the same elapsed day count in the immediately preceding natural period, capped at that period's end; completed historical periods compare full natural periods. Custom ranges clamp future ends to today and compare an equal elapsed inclusive span immediately before the custom start. `InsightsAnalyticsCalculator` is pure Dart and deduplicates action/reminder IDs, excludes future actions by period resolution, and returns totals, category/unclassified counts, time buckets, daily counts, chart buckets and denominator-aware rates. Month chart buckets are calendar weeks clipped to the selected month; Week uses days; Quarter and Year use months. Visual future positions have no action count and are not selectable as logged history.

Consistency days cover a rolling 28-calendar-day window through the last elapsed selected-period day. A non-null coverage range means dates inside it are measured (including zero); dates outside coverage are unknown (`null`). Active-day counts are descriptive and do not imply streaks or missed activity. Self-initiated ratio divides self-initiated actions by actions with known origin. Reminder follow-through divides completed eligible reminders by reminders with known outcomes; unknown outcomes do not count as failures.

`PersonalGoal` stores typed category association, positive target, weekly/monthly frequency, active/paused state, timestamps and optional completion metadata. `PersonalGoalSession` holds the in-memory goal definitions used by the preview. `InsightsGoalCalculator` resolves each goal's own local Monday–Sunday week or calendar month, independent of dashboard selection, counts unique matching eligible actions only through today, and preserves unclassified actions as unclassified for category-specific goals. A null action-history source means unavailable; an empty source means measured zero. Paused goals do not receive active progress. Actual counts remain visible when targets are exceeded; only the progress ratio is capped.

No production action/reminder history source, logging flow, goal-management UI, or persistent analytics/goal storage is implemented. Normal mode has no default or synthetic goals. The debug-only `SHOW_INSIGHTS_DEMO` fixture path supplies fictional records; `INSIGHTS_DEMO_GOAL_STATE` selects goal display scenarios only beneath that gate.

Normal mode has unavailable Insights history and no synthetic goals; Insights demo records are isolated behind `SHOW_INSIGHTS_DEMO`, not `SHOW_CARE_DEMO`. Synthetic date-relative Care cycle records are provided only through the debug Care demo fixture path. No cycle record, setting, or consent authorization currently survives a process restart.

## Persistent model requirements — deferred

Future durable models require stable IDs, explicit timestamps, referential integrity, indexes, transactions and versioned migrations. Keep local dates, UTC instants and recurrence calendar systems distinct. Avoid storing derived analytics without justification. Care activity persistence is deferred and requires a separately approved encrypted-storage design, authentication/security integration, retention/export/deletion lifecycle, and a decision about backup behavior before user-authored activity notes are durable. Cycle persistence additionally requires encrypted storage, key lifecycle, persistent consent records, authenticated/biometric access policy, and verified secure deletion before real sensitive data is retained. Reminder/scheduling integration and historical activity logs are also deferred.

```mermaid
erDiagram
 ACTIVITY_DEFINITION ||--o{ ACTIVITY_LOG : categorizes
 PLAN ||--o{ PLAN_STEP : contains
 REMINDER ||--o{ REMINDER_INTERACTION : records
```
This diagram is conceptual; no persistent schema is implemented.
