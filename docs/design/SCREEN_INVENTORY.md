# Screen inventory

Statuses describe the current implementation; older phase notes below are historical where superseded by a later section. The Phase 2 shell and Option A navigation are implemented. Today, Calendar, Daily Agenda, Care, Insights, explicit Quick Log/History, Personal Goals, the General Activity Library, Saved Ideas and the Planning overview plus Simple and Special Plan creation are implemented in their approved scopes. Full plan workspace, onboarding, occasion management and availability remain outside the delivered screen scope. Valid statuses: Not designed, Concept proposed, Under review, Approved, In development, Implemented, Validated.

## Stage 2 implementation boundary

Permanent shell destinations are Today, Calendar, Care and Insights. Secondary destinations include Daily Agenda, Planning, Care activities, Cycle details (Overview/History), Cycle settings, General Activity Library, Quick Log, Recorded Action History, Personal Goals and Saved Ideas. They use their owning feature's session or provider boundaries. Planning has a retained non-tab Navigator; its overview searches, filters and sorts canonical plans. Simple Plan creation uses a root-level modal; Special Plan creation uses a full-page editor within the retained Planning Navigator. Both produce session-backed Drafts. Special Plans require an explicit structured category, with schema-v8 nullability retained for legacy unclassified records. Plan Details, the Special Plan Overview/Tasks/Progress workspace, milestones, Timeline and Budget screens are implemented; P3.4 encrypted schema-v12 migration and repository acceptance passed. Working hours and other unimplemented settings/privacy destinations remain placeholders. The Profile sheet's appearance selector works through non-sensitive appearance storage. Care activities and the Profile Activity Library are two contextual presentations of the same activity collection. The Quick Log action workflow is implemented; reminder management remains deferred. Onboarding, occasion management, availability and advanced Insights pages remain outside the delivered screen scope.

Delivered screens and actions are UI/session implementations, not production-ready persistent personal-data services. Normal mode does not inject synthetic personal schedule, Care, cycle or Insights history. Explicit debug demo flags provide isolated fictional data. The encrypted database and canonical repositories are implemented behind a closed production persistence gate; ordinary application startup does not open them. Quick Log and History provide explicit session-only action capture and review. Native calendar access, notification delivery/scheduling and planning execution remain unimplemented. `DATA_MODEL.md` and `SYSTEM_ARCHITECTURE.md` distinguish current sessions from gated repository capabilities.

Final control baseline is in `DESIGN_SYSTEM.md`: adaptive shared segmented controls, Care animation/reduced-motion behavior, filter pills, full-width anchored dropdowns, theme-live overlays, native date fields/picker, dock/FAB contrast, animated Calendar/Insights period controls, Care kit quantity behavior and Profile Appearance spacing. At 320 dp / 2×, the floating dock wraps to two rows without clipping but occupies more vertical space.

The former initialization screen has been replaced by the approved application shell.

The development-only design system showcase is implemented for review; its illustrative preview is not an approved Today screen.

## Stage 3.8.C.3 — Activity and Goal interaction refinements

Care Activity details foreground the schema-v6 General category and optional Care subtype, followed by activity name, planning availability, relevant situations, preparation requirements and grouped management actions. The sheet is scrollable and remains a root modal. Activity forms and details consistently use “Relevant situations”; the form includes a contextual helper. Section-level Add actions use compact object-specific `TogetherAddButton` labels, while empty-state actions remain primary.

Goal forms use “Target actions per week” or “Target actions per month,” with corresponding helpers and Reporting period first. Goal Details remains a full page, showing measured zero separately from unavailable history and recent eligible recorded actions when available.

## Stage 3.8.D — Saved Ideas

Profile's Gift ideas entry opens the full-page Saved Ideas collection. It supports All/Gift/Activity/Message/Other filters, empty and filtered-empty states, compact Add idea, category/titled cards with optional note previews, and a simple details sheet with Edit and confirmed Delete. Create/edit use the approved root-level Concept B sheet with four selectable category tiles, title and optional notes, adaptive hints, fixed footer and unsaved-change confirmation. The existing canonical SavedIdea model and Riverpod commands/providers are reused. With the production persistence gate closed, normal-mode data uses the existing application-scoped session and is not durable; demo fixtures remain in-memory.


## Daily Agenda — Phase 3.3

Approved design implemented and validated. Accessible from Today’s View agenda action and Calendar’s daily schedule Open agenda action, using the existing dock and destination navigation. Scheduled events group into all-day, Morning (before 12:00), Afternoon (12:00–before 18:00), and Evening (18:00 onward); unscheduled activities are Flexible. Together activity completion is temporary and reversible; external events are read-only. Production scheduling, persistence, native calendar integration and reminder engines remain deferred.

The approved Agenda date strip begins today, or at the selected Calendar date when outside that window; Today resets both selection and window. The summary shows all activities and completion progress for actionable Together activities only. Activity and section times follow the system time-format preference.


## Care Overview — Phase 3.4.1

Implemented and validated at session-only scope. Overview includes optional cycle presentation, temporary care activity completion, and Care kit and Preferences summary links. Normal mode defaults to tracking disabled with no fictional cycle records or implied consent. Care demo scenarios are synthetic and debug-only.

## Care kit — Phase 3.4.2

Implemented session-only inventory: quantity and expiry are separate, expired items do not count as usable stock, and an unknown quantity is not zero. Add, edit, confirmation before deletion, and checking quantities are available without persistence. Demo items are fictional; normal inventory starts empty. Production storage and reminders remain deferred; Together does not provide medication guidance.

## Care preferences — Phase 3.4.3

Implemented session-only preferences support explicit categories, types, contexts, temporary expiry, and protected editing. Expired preferences remain visible but are excluded from active counts. Demo data is fictional; normal mode starts empty. Production persistence, inference, and recommendations remain deferred.

## Cycle details and settings — Phase 3.4.4

Implemented and validated at session-functionality scope. Cycle details is a secondary page opened from Care Overview and contains Overview and History destinations; it is not a permanent navigation destination. The page includes recorded, estimated, and preparation calendar ranges, calculated history statistics, record workflows, and a link to Cycle settings. Cycle settings covers explicit consent, tracking enable/disable, estimates, preparation window, privacy concealment, tracking agreement details, and confirmed history deletion. Care Overview, Cycle details, History, and settings share one in-memory `CycleSession` owned by the Care page. Normal mode starts disabled and empty; `SHOW_CARE_DEMO` with `CARE_DEMO_STATE` enables fictional, date-relative debug fixtures. No cycle data or settings persist across application restart.

## Care activity library — Phase 3.4.5

Implemented and accepted at UI and session-functionality scope. Care Overview includes a private-data-free summary card with empty, populated, and all-paused states and links to the secondary Care activities page; the library is not a permanent navigation destination. The page provides horizontally scrollable category filters, session-derived counts, activity cards and details, protected add/edit forms, pause/resume, independent duplicate drafts, and confirmation before deletion. Selection and saved activity state remain available when returning through the shell's preserved Care branch.

Normal mode starts with an empty activity library. Fictional examples are used only by the debug `SHOW_CARE_DEMO` fixture path. Activity notes and period-specific names are not shown in the Overview summary. “Available for planning” describes a user-controlled library flag only; Together does not yet evaluate actual planning eligibility or schedule activities. Activity definitions and changes are in-memory and are discarded when the application process ends.

Milestone F final acceptance on 2026-12-01: 303 default tests passed; 77 focused activity/library/Overview tests, 126 Care/Cycle regressions, and one debug demo-mode integration test passed. `flutter analyze` and formatting verification were clean. Managed emulator screenshots cover populated, empty and all-paused summary states; populated and empty library states; compact filters and duration metadata; dark mode; and 320 dp / 2× text scale.

## General Activity Library — Stage 3.8.C

The Profile Activity Library is a full-page general collection implemented by reusing the Care Activity Library page and presentation components. It displays the approved title/subtitle, summary counts, horizontal category filters and activity cards. Create/edit and simple details use protected root modal sheets; planning availability, duplication and confirmed deletion use the existing activity commands. The Care page shows the contextual Care subset, while General and Quick Log read the same authoritative collection. No schema or repository was added. With persistence disabled, normal-mode activities remain in the existing application-scoped Care session and reset on process restart; no fictional seed data or demo transfer occurs.

Stage 3.8.C.1 uses compact shared category-dropdown and context-pill controls and standardizes ordinary secondary-page headers across the library, Action History, Goals and Agenda. The six approved General category labels are awaiting owner approval of the additive canonical classification and schema design; the current single-category model still serves Care and Insights compatibility.

## Insights Overview — Phase 3.5.1

Implemented and accepted at session-only analytics scope. The dashboard includes Week, Month, Quarter and Year reporting, comparable-period totals, elapsed trend buckets with distinct upcoming positions, category distribution including separately identified unclassified actions, a coverage-aware 28-day consistency heatmap, origin/reminder metrics with explicit denominators, and personal-goal progress previews. Goal progress uses each goal's own Monday–Sunday week or calendar month, independently of the dashboard period. Normal mode has no production history source or fictional goals; synthetic records and goal scenarios require debug `SHOW_INSIGHTS_DEMO`. Stage 3.8.A adds explicit action capture/history; Stage 3.8.B adds Goals management. All normal personal records remain session-only while the production persistence gate is closed.

## Personal Goals — Stage 3.8.B

The Goals destination is linked from the Insights Personal Goals card. It supports active/completed views, progress summaries, create/edit forms, details, pause/resume, explicit completion/reopen and confirmed deletion. Progress uses effective Recorded Actions and the canonical calculator; no goal action is synthesized. The workflow retains app-session ownership while persistence is gated.

Final acceptance (2026-12-02): 358 default tests passed; the focused Insights/domain/widget/shell suite passed 58 tests; analysis, formatting and diff checks were clean. Emulator review covered all reporting periods, historical navigation, populated and unavailable states, goal scenarios, dark mode and narrow 2× text. Screenshots are under `screenshots/insights-final/` and `screenshots/`.

## Stage 3.8.E2.A–B — Message Treasury

Message Treasury is an implemented Profile secondary destination. It provides session-only collection search, category/status filters, saved and draft cards, and a root writing editor. Details, sharing, archive management and reminders remain deferred.

Message Treasury cards now open a Message Details sheet for reading and lifecycle actions. Copy/share, sent marking, archive/restore and deletion are session-only; reminder behavior remains deferred.
### Message Details — reminder extension (Stage 3.8.E2.D)

The details sheet includes configured message reminders between Copy/Share and private metadata. Saved messages use “A moment to share”; drafts use “A moment to write.” Users can add, edit, pause, resume, and cancel individual reminders. The editor uses existing root-modal, date-picker and time-picker patterns and selects only actual Together occasions. Configured reminders do not imply notification delivery.
