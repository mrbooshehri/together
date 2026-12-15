# Feature Dependency Matrix — M0

**Checkpoint:** `a96d1c6` (M4 P3.5 closeout); source inspection for R0, no runtime or tests run in R0.
**Persistence:** Production gate closed. Current database schema is v12; ordinary app sessions remain authoritative.

## Ownership and implementation matrix

| Capability | Canonical model / domain | Current owner and providers | Repository/persistence | UI and tests | Dependencies / limits |
|---|---|---|---|---|---|
| Activities | `ActivityDefinition`, `ActivitySnapshot`, stable General/Care categories/contexts | `ApplicationSessions.care.activities`; `careActivityDefinitionsProvider`, `activityCommandsProvider` | `ActivityRepository`, schema v6; selected only through closed-gate provider | General/Care library, Quick Log picker; activity/provider/shell tests | One shared library. Quick Log needs definitions. Snapshots are separate and immutable. No session transfer. |
| Recorded Actions | `RecordedAction`, correction chain, effective history | `ApplicationSessions.recordedActions`; Recorded Action providers/commands | `RecordedActionRepository`, schema v2+; gated | Quick Log, History/detail/correct/delete, Insights/Goals consumers; focused tests | Requires explicit user capture; does not derive from Agenda completion. Insights/Goals use effective actions. |
| Preferences | `PartnerPreference` canonical; `CarePreference` presentation projection | `CareApplicationSession.preferences`; Care preference providers/commands | `PartnerPreferenceRepository`, schema v3; gated | Care → Her Preferences UI and tests | Shared owner; no second Care preference store. Expired values remain inspectable. |
| Cycle | `CycleRecord`, consent events/settings/deletion scopes | `CareApplicationSession.cycle`; cycle feature-state and command providers | `CycleDataRepository`, schema v3; gated | Care Cycle details/history/settings; consent/deletion tests | Capture requires explicit active verified consent. Normal session empty/disabled. No medical recommendation. |
| Inventory | `InventoryItem` | `CareApplicationSession.inventory`; Care personal-data providers/commands | `CareInventoryRepository`, schema v3; gated | Care Kit CRUD UI/tests | Nullable unknown quantity ≠ zero. |
| Saved Ideas | `SavedIdea` and category | `ApplicationSessions.savedIdeas`; Saved Idea providers/commands | `SavedIdeaRepository`, schema v3; gated | Profile collection, form/details, CRUD/filter tests | Separate from messages and activities; no automatic conversion to plans. |
| Message Treasury | `PersonalMessage`, categories, sent/archive lifecycle | `ApplicationSessions.messages`; `messagesProvider`, `messageTreasuryCommandsProvider` | Session only; no persistent Message repository/table; E2 command coordinates shared `SchedulingApplicationSession` | Profile-linked collection/editor/details and lifecycle tests | Authored by user, no AI/automatic sending. Content is lost when session is recreated. R0 moves its entry into target Your Space without changing ownership. |
| Message Reminders | `MessageReminder` (message link, specific/occasion schedule, status) | Stored in `ApplicationSessions.scheduling` via `SchedulingApplicationSession`; observed by message UUID through scheduling providers | Session only. Persistent `messageRemindersProvider` path is explicitly unsupported until contract/schema extension. | Message Details section and reminder editor/session tests | No Android notification permission/delivery/background execution; requires existing Occasion for occasion-based entry. |
| General Reminders | `ReminderDefinition`, trigger/recurrence/occurrence/outcome | `SchedulingApplicationSession`; scheduling providers/commands | `ReminderRepository`, implemented in schema v4 and retained through v12; gated | No general reminder collection/editor, notification delivery or scheduler. Message-linked reminders are session-only. | Models/repository do not imply a user-facing general reminder feature. Consent-driven scheduling invalidation remains outstanding. R0 target adds a Calendar collection and Quick Action entry, not delivery. |
| Planning | `MomentPlan`, `PlanStep`, dependencies/revisions, `PlanMilestone`, associations, `PlanBudget`, `PlanExpense`, timeline projection | `SchedulingApplicationSession`; `scheduling_data_providers.dart` queries/commands | `PlanningRepository`, schema v12; gated | Planning Overview, Simple/Special creation, details/workspace, tasks, milestones, Timeline and Budget are implemented; synthetic runtime and encrypted P3.5 acceptance recorded | One shared Planning context/state. Session is authoritative in normal app use. Inspiration/resource linking remains unimplemented. |
| Occasions | `Occasion`, minimal calendar occurrence reference | `SchedulingApplicationSession`; planning/occasion providers | `PlanningRepository`, implemented in schema v4 and retained through v12; gated | No dedicated create/manage collection; actual existing occasions can be selected in Message Treasury reminders and referenced by Timeline projections. | Calendar event contents are not persisted wholesale. R0 target is a dedicated Calendar collection using this owner. Holiday datasets are separate offline catalog data with source/license decisions open. |
| Availability | `AvailabilityRule`, exception, commitment/provenance | `SchedulingApplicationSession`; availability providers/commands | `AvailabilityRepository`, implemented in schema v4 and retained through v12; gated | No normal user Availability or Working Hours screen | User/partner ownership and uncertainty semantics must remain visible. R0 proposes My schedule, Her schedule, Exceptions, Shared availability and Holidays; no partner account/calendar synchronization. |
| Calendar sources | `CalendarSourceConfiguration` | `ApplicationSessions.scheduling`; calendar source provider/commands | `CalendarSourceRepository`, implemented in schema v4 and retained through v12; gated | Calendar Sources sheet changes configured metadata | No Android Calendar Provider discovery, permission, event reading or sync. R0 retains this shared owner for calendar and holiday sources; external events remain distinct/transient. |
| Agenda | `AgendaItem`, `AgendaSession`, completion IDs | `ApplicationSessions.agenda`; app shell passes same session to Today/Agenda in demo path | Session only; no production schedule repository/query feeding Today/Agenda | Today Agenda action, full-page Daily Agenda, date/temporary completion tests | Not a durable plan and completion is not Recorded Action. In normal mode empty. |
| Goals | `PersonalGoal`, canonical derived progress | `ApplicationSessions.goals`; goal definitions/session-mode providers and commands | `PersonalGoalRepository`, schema v5; gated | Insights → Goals overview/forms/details; CRUD/progress tests | Progress derives from effective actions since creation. No stored counters. |
| Insights | Derived reports from `InsightActionRecord` and effective Recorded Actions | `ApplicationSessions.recordedActions`, optional debug fixture, goals session/provider | No separate Insights repository; input source is session or debug fixture unless gated repository path enabled | Insights Overview; analytics/goals tests | No normal production logger/history. Missing history ≠ zero history. |
| Appearance | `ThemeMode` value only | `AppearanceController` / `appearanceControllerProvider` | `AppearanceSettingsStorage` → `SharedPreferencesAsync`, non-sensitive | Profile sheet control; theme/state tests | The one ordinary persisted setting. Do not duplicate theme store in future Settings. |
| App Preferences / Privacy | No general settings entity or repository | Profile sheet routes to placeholders; appearance has its own controller | No general SettingsRepository; no app-wide data/privacy storage workflow | Profile Preferences and Settings & Privacy are placeholder pages; Appearance control works separately | R0 target consolidates Settings in Your Space with approved sections. Cycle settings remain CycleDataRepository owned; do not duplicate appearance. |
| Working Hours | Availability domain, no standalone entity added by UI | No screen/provider owner in feature UI | Canonical AvailabilityRepository gated; no UI workflow | Profile Working Hours is a placeholder | R0 target locates schedule rules in Availability under Your Space. Do not duplicate these in generic Settings. |

## Data flow today

```mermaid
flowchart LR
  UI[Feature UI / local forms]
  Riverpod[Feature Riverpod query and command providers]
  Sessions[ApplicationSessions session owners]
  Gate[Production persistence gate — CLOSED]
  Repos[Canonical Drift repositories]
  SQL[SQLCipher schema v12]

  UI --> Riverpod
  Riverpod -->|normal mode while gate closed| Sessions
  Riverpod -->|only if explicitly open and lifecycle ready| Repos
  Gate -. blocks ordinary production selection .-> Repos
  Repos --> SQL
```

The diagram describes implemented boundaries, not an instruction to open the gate. The production gate stays closed. There is no live-session migration, normal startup database initialization, or meaningful historical dataset to transfer.

## Reuse opportunities

1. The implemented Planning UI reuses `MomentPlan`, `PlanStep`, milestones, associations, budgets, `PlanningRepository`, `SchedulingApplicationSession`, and shared providers/commands; redesign should retain that owner rather than create `PlannedActivity` or screen-owned collections.
2. Calendar and Agenda should consume the same future planning/scheduling query assembly, while keeping external Android events separate from Together plans.
3. Care activity library, General Activity Library and Quick Log already share one ActivityDefinition owner.
4. Care preferences project the shared PartnerPreference; no second repository.
5. Goals and Insights already share effective Recorded Actions and a shared classification resolver.
6. Message reminders share scheduling session ownership but need an accepted persistent contract/table extension before gate-enabled persistence.
7. Appearance should remain a single non-sensitive controller/storage path even if its UI is relocated.

## Architecture and integration gaps

- The domain/repository capability for Planning, general Reminders, Availability and Occasions exists without normal user workflows; UI must not imply durable operation while gate closed.
- `MessageReminder` has session ownership under scheduling but no persistent reminder repository/table support. This is a real future schema/contract gap, not evidence that general reminder repository covers it.
- Today and Agenda do not consume a shared production scheduling query. Normal Agenda is empty; current demo completion is temporary.
- Calendar source configuration is not Android calendar access. Calendar demo fixtures are synthetic and separately gated.
- Settings ownership is intentionally narrow: Appearance persists outside DB; Cycle settings/consent belong to CycleDataRepository; no general SettingsRepository.
- AppShell route placement is inconsistent for root-pushed Care Activity/Cycle routes vs branch-pushed Goals/Ideas/Messages/History; see `NAVIGATION_AUDIT.md`.

## M1 route ownership decisions

M1 preserves the four existing dock destinations (Today, Calendar, Care, Insights). Agenda is a secondary child workflow: its parent is Today or Calendar, its root Back returns to that parent, and child pages pop to Agenda. Profile remains sheet-based; Message Treasury, Saved Ideas and Settings opened from it are full-page destinations whose Back returns to the sheet, while sheet dismissal returns to the originating section and route. Planning receives a retained non-tab Navigator. Existing feature/domain ownership otherwise remains unchanged; this navigation clarification does not change repositories or state ownership.

## Test evidence inventory (not rerun in M0)

Relevant tests exist under `apps/mobile/test/` for Activity definitions/providers/library, Care preferences/inventory/Cycle, action and Goals providers/workflows, Insights, Saved Ideas, message/reminder sessions/widgets, scheduling providers, Calendar, Planning and shell. Encrypted repository integration tests exist under `apps/mobile/integration_test/storage/`; P3.5 acceptance is summarized in `docs/development/HANDOVER.md`. Their existence does not prove enabled production persistence, native Android calendar access, notification delivery, or a user workflow where none exists. No R0 tests were run.

## R0 target architecture mapping (approved direction; not implemented)

The redesigned navigation, screen inventory and presentations are specified in `NAVIGATION_AUDIT.md` and `docs/design/SCREEN_INVENTORY.md`. The approved target introduces a retained Your Space context while keeping the four existing dock destinations; it relocates access, not domain ownership. Favorites, preferences, interests, personal details and boundaries need a compatibility review against the existing canonical `PartnerPreference` before screen or storage changes. Offline holiday datasets need source/licensing/coverage decisions. The production gate and all security-backlog statuses remain unchanged. R0 is the only active redesign milestone.
