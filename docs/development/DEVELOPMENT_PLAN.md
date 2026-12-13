# Together Master Development Plan

**Plan status:** M3 P2.6 Integration and Acceptance complete at approved scope
**Repository checkpoint:** P2.6 builds on `e448cae`; final acceptance evidence and exact test outcomes are recorded in `HANDOVER.md`.
**Current implementation status:** Planning and preparation task workflows are session-backed. Focused encrypted PlanningRepository coverage now exercises P2.2–P2.4 mutations through the existing SQLCipher test harness. Shared derived progress uses canonical PlanStep data; no schema change was needed. Production persistence remains closed.
**Production personal-data persistence:** NO-GO; gate remains closed.

**M1 validation note:** Focused navigation, Agenda and accessibility tests pass (45 tests); `flutter analyze`, formatting and `git diff --check` pass. The full Flutter suite reached 619 passing tests and two confirmed baseline failures (the date-dependent Insights period assertion and responsive modal timeout); both reproduced from pre-M1 `HEAD` and are retained in `docs/product/BACKLOG.md`. The actual debug build and runtime checks passed on the existing visible API 36 16 KB emulator at runtime page size 16384.

This document is the readable planning index. Historical milestone records remain in `ROADMAP.md`, `HANDOVER.md`, and their original acceptance documents. This plan does not reopen or rewrite accepted work.

## Product vision

Together is an offline-first, completely AI-free companion for an individual who wants to be a more attentive, thoughtful partner. It helps the user remember what they learn, write in their own voice, keep ideas, organize intentions, follow through, record what actually happened, and reflect without scoring the relationship or creating guilt.

The product is human-first: Together may organize and occasionally surface information the user explicitly saved, but it does not infer a partner's feelings, author messages, or turn a suggestion into a commitment. The user decides what to do. Message sending, purchases, calls, bookings, and other external actions are never automatic.

## Baseline and present state

- Android-only Flutter application; Riverpod owns app-level providers and sessions.
- **Current implementation at M0 checkpoint:** four dock destinations—Today, Calendar, Care, Insights—with Profile as a sheet and Agenda as a secondary route.
- **M1 target (owner clarification):** preserve the four existing dock destinations—Today, Calendar, Care, Insights. Agenda remains a secondary child workflow whose root Back returns to Today or Calendar according to its entry point; Agenda child pages pop to Agenda. Profile remains a sheet; its Message Treasury, Saved Ideas and Settings links open full-page destinations, whose Back returns to Profile and whose sheet dismissal returns to the originating section and route. Planning receives a separate retained non-tab Navigator.
- Session-backed, user-facing flows exist for Care, activities, Cycle, action capture/history, Goals, Saved Ideas, Message Treasury, and configured message reminders.
- Canonical domain entities, Drift repositories, schema v9, SQLCipher, and the Kotlin Keystore envelope exist for synthetic repository development. The lifecycle and repository gate remain closed for normal product use.
- Appearance is the one ordinary setting stored outside the encrypted database, via the existing non-sensitive `AppearanceController`/`SharedPreferencesAsync` path.
- Planning, occasions, general reminder management, working-hours/availability management, onboarding, and native Android calendar access do not have complete user-facing workflows.
- See [UI completeness audit](../design/UI_COMPLETENESS_AUDIT.md), [journey map](../product/USER_JOURNEY_MAP.md), [navigation audit](../architecture/NAVIGATION_AUDIT.md), and [feature dependency matrix](../architecture/FEATURE_DEPENDENCY_MATRIX.md).

## Programs and sequence

Status terms: **Accepted** means implementation and acceptance evidence exist at the recorded scope; **Proposed** means sequencing is recommended but implementation is not authorized; **Open** means required work remains; **Blocked** means a stated gate prevents the next action.

| Program | Stage / milestone | Status | Outcome / dependency |
|---|---|---|---|
| Product foundations | Stages 1–2.4 | Accepted | Brand/design system, offline/no-AI decisions, four-destination shell, application sessions, appearance setting. |
| Canonical data and security | Stages 3.1–3.7 | Accepted at their documented scope | Domain model, encrypted database/repository foundation, gated repositories, integration boundaries, and consolidated architecture/product audit. Real personal-data persistence remains blocked by security gates. |
| Session-backed product workflows | Stages 3.8.A–D | Accepted | Recorded Actions, Goals, shared Activity Library, canonical classification, Saved Ideas. |
| Message Treasury | Stage 3.8.E2.A–D | Accepted at session-only scope | Collection, editor, details/lifecycle, configured message reminders. No notification delivery or durable message storage. Two automated-test coverage gaps are recorded in E2 closeout. |
| Master product/development audit | M0 | **Complete — documentation closeout** | Consolidated product, screen, journey, architecture, navigation, security, and sequence audit. No application behavior changed. |
| Navigation foundation | M1 | **Accepted** | Four dock destinations preserved; section switching no longer creates Back history; Agenda remains a parent-aware secondary child workflow; Profile sheet/full-page lifecycle is explicit; Planning has a retained non-tab Navigator boundary; Settings ownership remains Profile-owned. Focused tests, analysis, formatting, debug build and visible-emulator runtime checks passed. Two baseline suite failures remain documented in `docs/product/BACKLOG.md`. See `NAVIGATION_AUDIT.md`. |
| Planning Experience 1.0 | P1.1 — Planning Overview and Entry Points | **Implemented** | Shared-state overview and common Simple/Special selection boundary; no plan creation. Schema v7 adds nullable plan classification and undated standalone anchors without guessing legacy values. |
| Planning Experience 1.0 | P1.2 — Plan Collection, Search and Filters | **Implemented; review pending** | Local case-insensitive title/description search, type and lifecycle filters, removable status chips, deterministic sorting, result counts and separate empty/no-match states. Collection state survives leaving and reopening the retained Planning Navigator. No schema, repository, persistence or plan lifecycle changes. |
| Planning Experience 1.0 | P1.3 — Simple Plan Creation | **Implemented; review pending** | Root modal editor creates undated, date-only or timed Simple Plan drafts with optional description/preparation tasks through the shared aggregate command. Zero-step and zero-dependency aggregates are valid; invalid dependency edges remain rejected. Session and encrypted repositories preserve aggregate validation/atomicity. No schema change; production persistence remains closed. |
| Planning Experience 1.0 | P1.4 — Special Plan Creation | **Implemented; review pending** | Retained Planning full-page editor requires a category and name; creates undated/date-only Special Plan drafts with optional description and empty checklist. `SpecialPlanCategory` codes and MomentPlan serialization v2 preserve null versus `other`; schema v8 migration preserves plan aggregates. Persistence gate remains closed. |
| Planning Experience 1.0 | P1.5 — Plan Details and Lifecycle | **Implemented; review pending** | Shared retained-stack details and identity-preserving edits; explicit Draft→Planned→Active→Completed lifecycle, unfinished cancellation and terminal reopening; active empty plans may be explicitly completed. Atomic aggregate deletion preserves independent recorded actions. Schema v9 migration preserves plans and child history while adding the `planned` status constraint. Production persistence remains closed. |
| Planning Experience 1.0 | P1.6 — Integration and Acceptance | **Complete at approved scope** | Full regression suite run once (650 passed, 4 failed); two documented baseline failures remain. Two stale/flaky test interactions were corrected and their focused tests pass. Focused Planning tests (50) and encrypted scheduling/planning integration/migration tests (11) pass; analysis, format and diff checks pass. Representative Simple and Special journeys passed on the visible 16 KB emulator. Production persistence and security gates remain unchanged. |
| Planning Experience 1.0 | M3 / P2.1 — Special Plan Workspace | **Complete at approved scope** | Extends Special Plan Details with Overview, Tasks and derived Progress sections using existing session/provider state. Runtime initially verified empty workspace states; P2.2 now adds normal task creation and closes populated-state runtime coverage. Production persistence remains closed. |
| Planning Experience 1.0 | M3 / P2.2 — Preparation Task Management | **Complete at approved scope** | Shared task UI serves Simple Plan Details and Special Plan Tasks. Atomic PlanningRepository commands support create, edit, complete, reopen, and confirmed eligible deletion. PlanStep JSON v2 adds nullable notes/UTC metadata and a retained completion-history marker; schema remains v9. Focused tests and session-backed runtime acceptance are recorded in HANDOVER.md. |
| Planning Experience 1.0 | M3 / P2.3 — Task Organization | **Complete at approved scope** | Shared Simple/Special task UI adds independent priority, optional local-date deadline with advisory plan-date warning, deterministic filters/sorts and explicit manual-order persistence. PlanStep JSON v3 reads v1/v2 compatibly and remains in schema-v9 `payload_json`; no database migration. Focused tests and visible 16 KB emulator exercised editing, filtering, sorting and manual reorder. Production persistence remains closed. |
| Planning Experience 1.0 | M3 / P2.4 — Task Dependencies | **Complete at approved scope** | Shared Simple/Special task management edits prerequisite edges atomically through PlanningRepository, derives Ready/Blocked from canonical statuses, prevents starting/completing blocked tasks, and rejects invalid/cyclic/protected mutations. Existing dependency graph and schema v9 are reused. Focused model/command/UI/provider and synthetic 16 KB runtime checks passed; encrypted mutation acceptance is included in P2.6. Production persistence remains closed. |
| Planning Experience 1.0 | M3 / P2.5 — Workspace Progress | **Complete at approved scope** | Added shared derived progress for canonical task statuses, required completion, dependency readiness, local-date deadlines and deterministic next-task ordering. Special Plan Progress shows completion, breakdown, attention counts and up to three ready tasks; Simple Plan summaries use the same calculation. No redundant counters, schema or repository changes. Focused tests and synthetic 16 KB runtime updates passed. |
| Planning Experience 1.0 | M3 / P2.6 — Integration and Acceptance | **Complete at approved scope** | The full Flutter suite ran once (678 passed, 3 failed before focused cleanup); the third failure was a stale Planning fixture corrected and verified in a 41-test focused rerun. The two documented pre-M1 baseline failures remain. Encrypted PlanningRepository task mutation, dependency, rollback, protected-history, close/reopen and legacy-payload coverage passed (12 integration tests). Integrated Special and Simple Plan runtime workflows passed on the visible 16 KB emulator. Production persistence remains closed. |
| Planning Experience 1.0 | P3 — Special Plan Organization | Proposed | Optional milestones, preparation timeline, optional budget. Depends on P2; must remain optional and non-pressuring. |
| Planning Experience 1.0 | P4 — Resource Connections | Proposed | Explicit user linking of Saved Ideas, Message Treasury, and Occasions. Never auto-convert one domain into another. Depends on accepted P1–P3 workflows and message/occasion persistence decisions. |
| Planning Experience 1.0 | P5 — Scheduling Integration | Proposed | Reminders, Calendar, and Agenda projections. Depends on plan identity/lifecycle, recurrence/time-zone rules, scheduler decisions, consent invalidation, and platform-specific approvals. |
| Planning Experience 1.0 | P6 — Today Integration | Proposed | Contextual preparation opportunities, upcoming deadlines, and relevant saved information based only on explicit user data. Depends on P1–P5 and approved Today behavior. |
| Product capability | Message Treasury durable storage and delivery | Open / separately scoped | Session-only message content and reminders today. Requires approved schema/repository extension and all persistence security gates; notification delivery requires its own privacy/permission design. |
| Product capability | Settings, privacy, and working hours | Consolidation approved; implementation open | One Profile-owned Settings destination with separate App Preferences and Privacy & Data sections; preserve existing appearance storage and keep Working Hours in Availability/Planning. |
| Production readiness | SEC-001–SEC-021 | Open / blocked as listed | Maintain `docs/development/SECURITY_BACKLOG.md` as authority. SEC-008, SEC-009, SEC-011, SEC-012, SEC-013, SEC-019 and other applicable requirements remain open. No feature milestone may open the persistence gate implicitly. |
| Release | Manual Android release acceptance | Not started | Requires explicit release scope, security gates, production persistence decision, supported-device verification, privacy review, and manual release authorization. No CI/CD. |

## Current checkpoint and next action

M3 P2.1–P2.6 is complete at the approved scope. P2.6 closeout evidence is recorded in `HANDOVER.md`; the visible 16 KB emulator is left on the populated Special Plan Tasks section with one completed prerequisite and one ready dependent task. Schema remains v9. Production persistence and all security gates remain unchanged. M4 has not started.

## Explicit non-goals and gates

- No AI, LLM, generated or rewritten messages, external AI integration, telemetry, backend, cloud synchronization, or automated external communication.
- No couple account/collaboration in initial Planning.
- No relationship score, guilt-driven streaks, or conversion of unlogged actions into failures.
- No automatic conversion from idea → plan, suggestion → commitment, plan → action, or message → sent state.
- Planning changes use session-backed feature state while the production persistence gate is closed. Encrypted repository/migration tests use synthetic records only; no session data is transferred and no real personal-data writes are enabled.
- Advanced task management, milestones, budgets, resource linking, reminder scheduling and Calendar integration remain deferred to separately scoped Planning milestones.

## Authority and references

Product and design decisions: `docs/adr/DECISIONS.md`, `docs/product/PRD.md`, `docs/design/DESIGN_APPROVALS.md`. Security status: `docs/development/SECURITY_BACKLOG.md`. Historical acceptance: `docs/development/HANDOVER.md` and `docs/product/ROADMAP.md`. The M0 audit documents are current-state assessment, not authorization to implement their proposals.
