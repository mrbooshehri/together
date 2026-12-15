# UI Completeness Audit — M0

**R0 baseline:** `a96d1c6` (`feat/stage-3.3-c1-domain-foundations`)
**Scope:** Source-backed status refresh for this documentation milestone. No R0 runtime or tests were run. The separate M4 P3.5 runtime/test evidence is recorded in `docs/development/HANDOVER.md`.
**Production persistence:** Closed.

## Status vocabulary

- **Implemented and functional (bounded):** A user flow is present and operates against the documented in-memory session or approved non-sensitive storage. This does not mean durable personal-data persistence.
- **Implemented but incomplete:** A screen or data capability is present, but its normal-mode source, end-to-end workflow, or platform integration is absent.
- **Placeholder:** A visible route/entry point renders generic placeholder content without its named workflow.
- **Approved direction, not implemented:** Product direction is accepted, but screens/workflows are not present.
- **Missing:** No user-facing workflow was found.
- **Candidate for consolidation:** Existing entry points overlap and should be resolved in a future approved design.
- **Deferred:** Explicitly held for a later stage or separate approval.

The 46 inventory rows below are screen/workflow units, not a count of Flutter widget classes. A screen can contain several workflows; repository APIs are not counted as screens.

## Status totals

| Status | Rows | Interpretation |
|---|---:|---|
| Implemented and functional (bounded/session-only or non-sensitive) | 24 | Core operations work in their current memory-backed scope; this includes Planning P1–P3 and the Plan-a-moment flow. |
| Implemented but incomplete | 10 | UI or repository support exists but has material normal-mode/end-to-end gaps; includes the broader Planning program. |
| Placeholder | 4 | Entry point exists; named workflow is not implemented. |
| Approved direction, not implemented | 0 | All user-facing planning work through M4/P3.5 exists; later target capabilities are counted as missing/deferred below. |
| Missing | 8 | No user-facing workflow was found for this row. |
| **Total** | **46** | Inventory below. |

## Screen and workflow inventory

| # | Screen / workflow | Status | Verified behavior and limitation | Evidence |
|---:|---|---|---|---|
| 1 | Today, normal mode | Implemented but incomplete | Shows date, Your plans entry, a featured thought card and agenda affordances. It does not assemble upcoming plans, general reminders, occasions, availability or explicit saved context in normal mode. | `apps/mobile/lib/features/today/today_page.dart`; `docs/architecture/DATA_MODEL.md` “Today and Daily Agenda” |
| 2 | Today, debug demo mode | Implemented but incomplete | Fictional suggestion, agenda and summary fixtures appear only through explicit debug flags; completion is temporary presentation/session state and is not a Recorded Action. | `today_page.dart`, `app/demo_configuration.dart`, `agenda/agenda_data.dart` |
| 3 | Calendar, normal mode | Implemented but incomplete | Month/Year navigation, selection and filters render. Normal mode has no external event projection or user-managed occasion/reminder collections. Selecting an empty date only changes selection and returns; it does not open the daily detail/Agenda flow. | `features/calendar_page.dart`, `features/calendar/calendar_month_view.dart`, `calendar_year_view.dart` |
| 4 | Calendar synthetic event/detail flow | Implemented but incomplete | Event and date details are reachable when Calendar demo fixtures supply events; these do not represent Android Calendar integration. | `calendar_page.dart`, `features/calendar/calendar_daily_sheet.dart`, `calendar_event_details.dart`, `calendar_fixtures.dart` |
| 5 | Calendar source configuration | Implemented but incomplete | Calendar-source configuration is observed and can be enabled/disabled via a sheet. No Android provider discovery, permission flow, event query or synchronization exists. | `calendar_page.dart`, `features/calendar/calendar_components.dart`, `features/scheduling/scheduling_data_providers.dart` |
| 6 | Daily Agenda | Implemented but incomplete | Date selection and temporary completion work for Together agenda items; normal mode is empty, completion is reversible/in-memory, and it does not create a plan or action. | `features/agenda/agenda_page.dart`, `agenda_data.dart` |
| 7 | Care Overview | Implemented and functional (bounded) | Shows optional cycle presentation and links to activity, preference, inventory and cycle areas. Normal mode is empty/disabled by default; no durable personal records. | `features/care/care_page.dart`, `docs/design/SCREEN_INVENTORY.md` |
| 8 | Care → Her Preferences | Implemented and functional (bounded) | Create/edit/view/delete, categories/contexts/expiry, active vs expired. User-entered only; session-backed while gate closed. This is the established location and should remain distinct from app Settings. | `features/care/care_preferences.dart`, `care_personal_data_providers.dart` |
| 9 | Care inventory / kit | Implemented and functional (bounded) | CRUD and quantity/expiry/minimum-stock semantics; unknown quantity remains distinct from zero. Session-backed normally. | `features/care/care_kit.dart`, `care_personal_data_providers.dart` |
| 10 | Care Activity Library | Implemented and functional (bounded) | Contextual Care presentation of the one shared ActivityDefinition collection; CRUD, contexts, pause/resume, duplicate and confirmed delete. | `features/care/care_activities_page.dart`, `care_activity_library.dart`, `care_activity_providers.dart` |
| 11 | General Activity Library | Implemented and functional (bounded) | Profile entry shows the same authoritative collection with General classification; shared with Care and Quick Log. | `care_activities_page.dart`, `docs/design/DESIGN_APPROVALS.md` Stage 3.8.C.2 |
| 12 | Cycle details and history | Implemented and functional (bounded) | Record/history/details and calculations operate under explicit session consent rules. No prediction/medical advice or durable normal-mode history. | `features/care/cycle_details_page.dart`, `cycle_calendar_history.dart`, `cycle_data_providers.dart` |
| 13 | Cycle settings and consent | Implemented and functional (bounded) | Explicit tracking choice, consent/history operations and privacy controls; separate history deletion vs full-data deletion in canonical flow. Session-only in ordinary runtime. | `features/care/cycle_settings_page.dart`, `cycle_data_providers.dart`, `docs/architecture/DATA_MODEL.md` |
| 14 | Quick Log / action capture | Implemented and functional (bounded) | Selects shared activity, records time/date/time-zone and explicit note; session fallback, immutable snapshot semantics. No automatic logging. | `features/insights/recorded_actions_page.dart`, `recorded_action_providers.dart` |
| 15 | Recorded Action History, correction and deletion | Implemented and functional (bounded) | Effective history, details, append-only correction view and explicit whole-chain delete. Session-only in normal mode. | `recorded_actions_page.dart`, `recorded_action_session.dart`, provider tests |
| 16 | Insights Overview | Implemented and functional (bounded) | Reporting periods, calculations, goals and coverage-aware states use explicit history/session/demo fixture. No normal-mode production source or analytics persistence. | `features/insights/insights_page.dart`, `domain/insights_calculator.dart` |
| 17 | Personal Goals overview/forms/details | Implemented and functional (bounded) | CRUD, progress and lifecycle; progress derives from effective actions. Uses app session with gate closed. | `features/insights/personal_goals_page.dart`, `personal_goal_providers.dart` |
| 18 | Saved Ideas collection/editor/details | Implemented and functional (bounded) | Search/filter, CRUD, categories and confirmed deletion; normal mode uses app session, demo records are not persisted. | `features/ideas/saved_ideas_page.dart`, `saved_idea_form_sheet.dart`, `saved_idea_session.dart` |
| 19 | Message Treasury collection/editor | Implemented and functional (bounded) | Search, category/status filters, saved/draft/custom category state and user-authored content; app-scoped session only. | `features/messages/message_treasury_page.dart`, `message_treasury_editor_sheet.dart`, `message_treasury_session.dart` |
| 20 | Message Details and lifecycle | Implemented and functional (bounded) | Body-only copy/share, explicit manually marked sent/undo, archive/restore, edit and confirmed delete. Never sends automatically. | `features/messages/message_details_sheet.dart`, `message_sharing.dart` |
| 21 | Message reminder configuration | Implemented and functional (bounded) | Multiple specific-date or actual-occasion reminders per saved/draft message; edit/pause/resume/cancel and lifecycle choices. Session-only; not notification delivery. | `message_reminder_editor_sheet.dart`, `message_details_sheet.dart`, `scheduling_sessions.dart` |
| 22 | Profile sheet and library links | Implemented but incomplete | Appearance works; library/history/message links work; Preferences, Working Hours and Settings & Privacy route to placeholder pages. It is an overloaded sheet relative to the approved Your Space collection destination. | `app/app_shell.dart` (`ProfileSheet`, `showProfile`) |
| 23 | Quick Actions | Implemented but incomplete | Log action, write message, save idea and Plan a moment open real flows. Create Reminder remains a placeholder. Remember something and Add an occasion are not offered. | `app/app_shell.dart` (`QuickActionsSheet`, `_handleQuickAction`) |
| 24 | Appearance setting | Implemented and functional | System/Light/Dark control applies immediately and persists only theme mode through non-sensitive SharedPreferences. It is the only ordinary persisted app setting. | `app/application_state.dart` (`AppearanceController`) |
| 25 | Planning/reminder/availability repository integration | Implemented but incomplete | Planning has full P1–P3 user flows and shared providers/repositories. General reminder and availability contracts/providers exist without user management screens; normal Planning UI uses the shared session while the production gate is closed. | `domain/repository_contracts.dart`, `features/scheduling/`, `storage/scheduling_planning_repositories.dart` |
| 26 | Profile → Preferences | Placeholder | Generic placeholder page; not a functioning preference/settings workflow. Do not confuse with Care → Her Preferences. | `app/app_shell.dart` `openPlaceholder`; `AppDestination` enum |
| 27 | Profile → Working Hours | Placeholder | Generic placeholder; no working-hours editor or rules UI. | `app/app_shell.dart`, `l10n/app_en.arb` |
| 28 | Profile → Settings & Privacy | Placeholder | Generic placeholder; Appearance is a separate working control in the Profile sheet. | `app/app_shell.dart`, `application_state.dart` |
| 29 | Quick Action → Create Reminder | Placeholder | Entry exists but opens generic placeholder. Message reminders do not make this a general reminder workflow. | `app/app_shell.dart` `_handleQuickAction` |
| 30 | Quick Action → Plan a Moment | Implemented and functional (bounded) | Opens the shared plan-type selection flow and the supported Simple/Special Plan editor. | `app/app_shell.dart` `_handleQuickAction`, `features/scheduling/` |
| 31 | Planning Experience 1.0 overall workflow | Implemented but incomplete | P1.1–P1.6 and M3/M4 through P3.5 are implemented and accepted. Earlier P4 resource connections, P5 scheduling and P6 Today integration remain proposals; no broader infrastructure or authorizing scope is implied. | `features/scheduling/`, `domain/planning_models.dart`, `storage/scheduling_planning_repositories.dart`, `docs/development/HANDOVER.md` |
| 32 | Onboarding / getting started | Missing | No onboarding flow, profile capture or progressive setup UI found. | `apps/mobile/lib/features` inventory; `app_shell.dart` starts Today |
| 33 | Planning overview and plan listing/filters | Implemented and functional (bounded) | Overview, search, type/status filters, sorting and collection counts run against shared session state; filter/sort context is retained in the Planning navigator. | `features/scheduling/planning_overview_page.dart`, `scheduling_data_providers.dart` |
| 34 | Simple Plan create/edit | Implemented and functional (bounded) | Simple Plan create/edit preserves identity and supports optional descriptions/dates/time and preparation tasks. | `simple_plan_editor_sheet.dart`, `plan_details_page.dart` |
| 35 | Plan details / workspace | Implemented and functional (bounded) | Full details and lifecycle; Special Plans have Overview/Tasks/Progress workspace sections. | `plan_details_page.dart`, `planning_overview_page.dart` |
| 36 | Flexible plan task management | Implemented and functional (bounded) | Task CRUD, completion/reopen, priority/deadline, ordering, dependencies/readiness and derived progress; protected operations reject atomically. | `plan_task_management.dart`, `domain/planning_models.dart`, `storage/scheduling_planning_repositories.dart` |
| 37 | Special Plan organization | Implemented and functional (bounded) | Special Plan category and unified workspace; task prep, timeline, milestone and budget workflows. Inspiration/resource linking is not present. | `special_plan_editor_page.dart`, `plan_details_page.dart`, `plan_milestones_page.dart`, `plan_timeline_page.dart`, `plan_budget_page.dart` |
| 38 | Optional milestones | Implemented and functional (bounded) | Milestone CRUD, explicit reach/reopen history and many-to-many task associations are supported. | `plan_milestones_page.dart`, `planning_models.dart`, PlanningRepository |
| 39 | Optional budget | Implemented and functional (bounded) | Currency/limit setup, expense CRUD and derived summaries are supported; normal UI is session-backed. | `plan_budget_page.dart`, `domain/planning_budget.dart`, `domain/budget_money.dart` |
| 40 | Occasion create/edit/manage | Missing | Occasion model and repository exist; no occasion-management page/form. | `domain/planning_models.dart`; scheduling repository/provider files |
| 41 | General Reminder definition management | Missing | Reminder models, occurrences and repository exist, but no user-facing reminder management/create screen. | `domain/reminder_models.dart`; no reminder page |
| 42 | Notification delivery / background schedule | Missing / deferred | No Android notification delivery, permissions, background scheduler or recurrence executor. Configured message reminders are not delivered. | `docs/architecture/SYSTEM_ARCHITECTURE.md`, `docs/architecture/REMINDER_ENGINE.md` |
| 43 | User/partner Working Hours and availability UI | Missing | Domain and gated repository support exists; no working-hours/rules/commitments UI. Availability remains uncertain where data is missing. | `domain/availability_models.dart`, `scheduling_planning_repositories.dart` |
| 44 | Android Calendar event integration | Missing / deferred | Calendar source config exists, but no provider discovery, runtime permission, read/query or event projection integration. | `docs/adr/05-native-calendar.md`, `docs/architecture/PLATFORM_CAPABILITIES.md` |
| 45 | Today contextual saved-information aggregation | Missing | No production schedule/suggestion aggregation across plans, reminders, occasions, Care, saved data or availability. | `today_page.dart`; `docs/architecture/DATA_MODEL.md` |
| 46 | Privacy/data management controls | Missing | Cycle-specific privacy and deletion controls exist, but there is no app-wide privacy, export, backup, per-domain deletion or recovery screen. | `docs/development/SECURITY_BACKLOG.md`; no Settings page |

## R0 redesign and usability findings

Approved target architecture and the target screen-by-screen presentation matrix are recorded in `SCREEN_INVENTORY.md` and `NAVIGATION_AUDIT.md`; they are not current implementation claims. Known design issues to address through R1–R7: Planning discoverability and hidden Special Plan destinations; empty Calendar dates not opening Agenda; an overloaded Profile sheet; inconsistent fields, filters and destructive-action patterns; unclear estimated/actual expense fields; keyboard-compressed editors; unused vertical space in some sheets; repeated summary headings; and root-route accumulation. M1 removed cross-tab Back history, but source inspection also found that direct non-Profile Message Treasury navigation calls `_pushRootPage` twice in `app_shell.dart`; this is an unresolved source defect, not fixed in R0.

Screenshot coverage is incomplete, especially Cycle management, Goals, Action History, Message Treasury, Saved Ideas, General Activity Library and deeper Settings/Availability pages. Existing screenshots/design previews are evidence only for their recorded screen and theme; no R0 emulator run or screenshot refresh was performed.

## Design references found

The repository contains the shared design-system previews/showcases in `docs/design/screenshots/` and `apps/mobile/lib/design_system/showcase/`, plus approved screen rules and interaction decisions in `DESIGN_APPROVALS.md`, `DESIGN_SYSTEM.md` and `SCREEN_INVENTORY.md`. No Planning Experience 1.0 screen mockups or original planning image references were found. Existing artifacts under `artifacts/` from earlier stages are runtime screenshots, not a Planning design specification.

## Documentation inconsistencies observed

Earlier inventory/architecture notes overstated missing Planning screens and underreported the C.2 activity classification and E2 message lifecycle/reminder UI; these are now corrected in the current inventory, while older phase entries remain explicitly historical. Top-level schema summaries in `SYSTEM_ARCHITECTURE.md` and `DATA_MODEL.md` also lagged at v9/v10 despite the current v12 database and P3.5 closeout; R0 corrects those current summaries without altering historical schema records. `NAVIGATION_AUDIT.md` records M1's actual stack behavior separately from the approved R0 navigation target.

Some older `HANDOVER.md` sections describe earlier checkpoints as current. This M0 closeout adds an explicit current checkpoint while retaining those entries as historical records.

## Overall conclusion

The current app has substantial session-backed user flows and accepted Planning through M4/P3.5, but it does not implement the approved redesign information architecture and retains important incomplete journeys. R0 establishes the baseline and target map only. The largest remaining gaps are Your Space/About her, general reminder/occasion management, availability/Holidays, full Settings/privacy, native Calendar integration, contextual Today assembly and Planning Inspiration/resource links. Production persistence readiness remains separate and blocked by the security backlog.

## M1 navigation target clarification

The audit inventory is a verified snapshot at `7d03534`: it contains four dock destinations (Today, Calendar, Care, Insights), with Agenda as a secondary route and Profile as a sheet. M1 preserves these destinations and presentations and adds only a retained non-tab Planning navigation context. No screen status or application code is changed by this note.
