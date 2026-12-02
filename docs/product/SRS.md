# Software requirements specification

Requirements distinguish intended product behavior from the current UI/session implementation. “Implemented (session scope)” does not imply durable or production-safe storage.

- FR-01: voluntary local profiles, preferences and boundaries; sensitive fields optional.
- FR-02–04: multiple OS calendars, read-only by default; observation rules, changes and recurrence; manually entered schedules; partner availability is estimated, never presented as confirmed. Operate without permission.
- FR-05–07: editable activity library, correctable logs, initiative distinct from contextual triggers, and configurable occasion preparation; preserve the recurrence calendar system.
- FR-08–10: consent-based optional menstrual care (core V1), distinguish estimated from confirmed cycles; personalized Care Kit inventory and temporary contexts. No diagnosis, fertility prediction, medication recommendation or treatment scheduling.
- FR-11–13: deterministic explainable recommendations with hard constraints and reason codes; bounded local reminders, idempotent actions, user-approved plans and no automated external actions.
- FR-14: V1 personal behavior reporting, missing data distinct from zero, no partner or relationship scoring; optional index disabled by default.
- Nonfunctional: offline operation, encrypted local storage, minimized data retention, accessible localized UI, no telemetry, backend, automatic communication or direct network access without explicit decision. The current shell and approved feature UI/session scopes are implemented; production encrypted storage and integrations remain future requirements.

## Delivered Cycle scope — Phase 3.4.4

FR-08 cycle UI/session scope is implemented: manual period records can be created, edited, completed, inspected, and deleted; recorded-history calculations distinguish confirmed records from estimates; Cycle details presents calendar ranges and History; Cycle settings requires explicit consent to enable tracking and supports disabling, estimate and preparation preferences, privacy concealment, and confirmed history deletion. History deletion is available even when tracking is disabled or cycle information is concealed. Normal mode starts with tracking disabled, no consent and no fictional records. Debug demo mode uses synthetic, date-relative fixtures.

This delivery is session-only. Records, settings and consent authorization are lost on process restart. Encrypted persistence, durable consent records, authentication/biometric protection and verified secure deletion are not implemented. Notification and care-planning engine integration is also deferred. The legacy `typicalCycleLength` and `typicalPeriodDuration` fields are retained but excluded from active estimates, which use recorded history only.

## Planned calendar source discovery

Future OS calendar discovery is Android-only and permission-aware, using Android Calendar Provider without separate provider-account sign-in. The app automatically discovers available calendars, refreshes on foreground return, offers manual refresh, and indicates newly discovered sources. Calendar discovery does not imply visibility: newly discovered external calendars start disabled until explicitly enabled, and visibility choices persist by stable source identifier after approved local persistence exists. Calendar additions, removals, and renames and event additions, changes, and deletions must be reflected, including through native change observation where supported. Permission revocation and offline access to locally available calendar data must be handled while preserving local-first privacy and read-only defaults. The retained iOS scaffold is outside the active requirements.

## Delivered Insights scope — Phase 3.5.1

FR-14 has a UI and deterministic calculation foundation, not a production data source. Week, Month, Quarter, Year and custom domain periods use local calendar-day boundaries. Comparisons use equivalent elapsed portions for current partial periods. Explicit actions are counted once by stable ID; categories remain separate from Care categories and unclassified actions remain visible. Trend buckets use day, calendar-week or month boundaries as appropriate; upcoming positions are not measured zeros. Consistency distinguishes measured zero from unknown coverage. Self-initiated and reminder follow-through ratios use only known eligible denominators. Personal goal summaries use session-only definitions and goal-specific calendar windows independent of dashboard selection.

The shell has no production action/reminder logging source. Normal mode shows unavailable history and no synthetic goals; fictional data is behind the debug-only `SHOW_INSIGHTS_DEMO` gate. Production action/reminder logging, persistent encrypted analytics and goal storage, consent/data lifecycle integration, authentication/biometric protection, full goal management, notification/scheduling integration and history beyond the available recorded source remain outstanding.
