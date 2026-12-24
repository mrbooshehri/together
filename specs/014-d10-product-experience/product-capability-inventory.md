# D10.6.I1 — Product capability inventory and owner feedback

**Status:** I1 inventory prepared; owner review required before I2. No source was changed.
**Baseline:** `1ec4108`; D10.6.A–G and H1 evidence remain intact. D10.7 remains open.

## Scope and evidence method

This inventory reconciles current Flutter source, shell routes, domain/session composition, accepted feature specifications and tests. Accepted evidence is reused by reference; this is not a new functional acceptance run. The inventory records source-visible capabilities and known accepted boundaries, not a usability study. “Owner observed” means the owner reported the concern during visual inspection; it is not independently verified user research. “Source confirmed” describes current code structure or behavior and does not by itself prove a visual defect.

Primary source anchors include `apps/mobile/lib/app/app_shell.dart`, `app_destinations.dart`, `application_state.dart`, `features/space/your_space_page.dart`, `features/calendar_page.dart`, `features/care/care_page.dart`, `features/today/today_page.dart`, `features/agenda/agenda_page.dart`, `features/scheduling/`, `features/messages/`, `features/ideas/`, `features/insights/`, and accepted feature tests under `apps/mobile/test/`. The D10 journey, IA, design-concept, interaction and modal records are reused: [journeys](journeys.md), [information architecture](information-architecture.md), [design concepts](design-concepts.md), [interaction review](interaction-review.md), and [modal inventory](modal-review.md).

### Status vocabulary

- **Accepted**: the cited feature/package has accepted evidence at its documented boundary.
- **Implemented / boundary-limited**: source and focused tests exist, but the normal production path remains session-only or security-gated.
- **Gated**: the behavior cannot activate until its existing mandatory gate passes.
- **Deferred**: explicitly outside the approved present scope.
- **Evidence gap**: required runtime, owner visual, or device evidence remains unverified.

## Canonical ownership map

| Domain | Canonical owner | Important boundary |
|---|---|---|
| Today projections and suggestions | Today/application projection over scheduling and recorded-action owners | Suggestions and plans are not recorded actions. |
| Calendar, occasions, availability, plans and general reminders | Scheduling sessions and their domain repositories | Android Calendar Provider projection is read-only and optional. Production persistence/delivery stay gated. |
| Care Kit, contextual preferences, Care activities and Cycle | Care and Cycle sessions/repositories | Cycle participation, concealment, retention and deletion are independent and consent controlled. |
| Authored messages and linked MessageReminder | Message Treasury owns authored records; MessageReminder has its own canonical linked record | No duplicate message body in reminder; reminder never sends a message. |
| Saved Ideas | Saved Ideas session/repository | Distinct from authored messages and plans. |
| Recorded Actions / Activity History | Recorded Action session/repository | Insights, goals and reports project these records; corrections/deletions propagate through the owner. |
| Personal Goals | Goal session/repository | Progress derives from effective recorded actions. |
| App preferences and shell state | Application state / preference owners | App normal-mode personal-data persistence remains session-only pending the production gate. |
| Calendar source projection | Android Calendar Provider read-only adapter | Permission is user controlled; sources default disabled and can be removed independently. |

## Current product capability inventory

The table gives compact complete navigation/surface coverage. “Related / scenarios” refers to the accepted D10 journey set J1–J8: thoughtful occasion preparation, meaningful activity, shared time, remembering personal information, reminders, plans, reflecting on actions, and optional Cycle care. `—` means no separate canonical record owner is implied.

| ID | Capability and user purpose | Current parent, entry points and surfaces/actions | Related / scenarios | Canonical owner | Status / discoverability / duplicate-entry notes |
|---|---|---|---|---|---|
| CAP-001 | Today schedule: understand what is on today | Today root; day schedule card, Agenda entry | Calendar, reminders, plans; J1/J3/J5/J6 | Scheduling projection | D10.6.F accepted; View agenda affordance is UX-R14 concern. |
| CAP-002 | Thoughtful suggestions: find a possible action | Today root; suggestion cards and Quick Actions/log route | Activity Library, actions; J2/J7 | Suggestion projection; no action record until logged | Accepted; must remain distinct from completed/recorded activity. |
| CAP-003 | Looking ahead: notice upcoming moments | Today root; upcoming section and Calendar links | Calendar, occasions, plans; J1/J3 | Scheduling projection | Accepted; empty schedule is not availability. |
| CAP-004 | Your Plans entry: reach planning | Today root → Your plans | Planning; J6 | Scheduling | Accepted; second route is global Quick Action Plan a moment. |
| CAP-005 | Recent recorded moments: review recent actions | Today root → recent action rows/history | Recorded Actions; J7 | Recorded Action session | Accepted projection; no implied action when absent. |
| CAP-006 | Daily Agenda: inspect one date | Today View agenda; Calendar selected-day Agenda | Calendar; J1/J3/J5/J6 | Scheduling projection | Accepted; duplicate entry points intentionally converge. |
| CAP-007 | Calendar month/year: browse dates and records | Calendar root; Month/Year switch, period controls, selected day | Occasions, reminders, availability; J1/J3/J5/J6 | Scheduling + date preference | Compact toolbar accepted. UX-R02/R08/R09/R10/R11 need decisions/evidence. |
| CAP-008 | Calendar date-system preference: choose Gregorian/Jalali | Calendar toolbar/settings surface; date selection and mapping | All date-bearing features; J1–J8 | Calendar preference currently observed by Calendar | Implemented locally; global scope requested in UX-R02, Cycle and Insights do not consume it (UX-R08). |
| CAP-009 | Calendar source management: project device calendars | Calendar settings → sources; discover, enable, filter | Agenda/planning context; J3/J6 | Android read-only source adapter | Native Calendar accepted at prior boundary; permission/source behavior retained. |
| CAP-010 | Calendar event details: inspect event | Calendar/Agenda event tap → details surface | Calendar, planning; J1/J3 | Scheduling or read-only external projection | Accepted; external events stay read-only and visually distinguished. |
| CAP-011 | Occasions collection: create/manage occasions | Calendar prominent Occasions chip → collection/editor/detail | Calendar, plans, reminders; J1/J3/J5 | Scheduling | Accepted functionality; chip prominence is owner concern UX-R06. Local Add occasion is retained. |
| CAP-012 | General reminders: define personal reminders | Calendar Reminders chip/index or global Quick Action → canonical editor; edit/detail/pause/resume/cancel/delete | Today, occasions; J5 | Scheduling | C3/D5 and unified index accepted at stated boundaries; production delivery gated. |
| CAP-013 | Message-linked reminders: remember authored messages | Message Treasury context → reminder create/edit; unified Reminders index → Treasury owner | Messages; J4/J5 | Message Treasury + linked MessageReminder owner | D5 accepted; no automatic sending; separate identity, no copied message body. |
| CAP-014 | Unified reminder discovery: find/manage both reminder types | Calendar → Reminders; All/General/Messages filter and owner-specific open | Today, Treasury; J5 | Read projection over scheduling and Message Treasury | D10.6.C accepted; does not merge owners or schedule delivery. |
| CAP-015 | Care Overview: orient to care preparation | Care root; grouped links to kit, activities, preferences, Cycle and related workflows | J1/J2/J8 | Care session | D10.6.D accepted at source/runtime boundary; owner still reports confusion (UX-R07/R17). |
| CAP-016 | Care Kit inventory: track readiness items | Care → Care Kit; add/edit/remove, quantity, threshold, expiry/readiness | Planning/occasion prep; J1 | Care inventory repository | D6/feature 008 accepted; preserve existing owner and behavior. |
| CAP-017 | Care preparation notes: retain preparation context | Care Kit item/details and preparation workflow | Occasions/plans; J1 | Care inventory/preparation owner | Feature 008 accepted; reminder link is manual and no reminder is created implicitly. |
| CAP-018 | Activity Library: discover/edit reusable activities | Care → Activity Library; also Your Space → Your Library → Activity Library; details/form/archive | Care and Today suggestions; J2 | Care Activity owner | Accepted; two entry points converge on one canonical library (not duplicate feature owners). |
| CAP-019 | Contextual preferences: capture preferences for activity selection | Care overview/preferences → activity context; add/edit/delete supported entries | Activities/About her; J2/J4 | Care preference owner | D6 accepted; no inferred preference or automatic consent. |
| CAP-020 | Cycle overview and participation: optional private tracking | Care → Cycle; consent/enable/disable, privacy-safe summary, settings | Care; J8 | Cycle session/repository | D6 accepted; D10.7 runtime Cycle states still open. UX-R07 requests organization/info/discoverability review. |
| CAP-021 | Cycle records: privately record cycle events | Cycle details/form/history; settings control estimates/visibility | Care; J8 | Cycle repository | Accepted source/tests; runtime states not fully verified. Sensitive details remain concealed as configured. |
| CAP-022 | Cycle history management and deletion | Cycle history/settings; delete history or all Cycle data independently | Care and privacy; J8 | Cycle repository | Existing independent controls preserved; never expose Cycle dates in unrelated summaries. |
| CAP-023 | Planning collection: find and create plans | Today → Your plans and Care/Calendar context where linked; search/filter/sort; create | J1/J3/J6 | Scheduling | D10.6.F accepted; session-backed; production persistence gate remains closed. |
| CAP-024 | Simple Plan workspace: organize a lightweight plan | Planning collection → New plan → Simple Plan editor/detail | J6 | Scheduling | Accepted; origin-aware save/cancel retained. |
| CAP-025 | Special Plan workspace: structure preparation | Planning → Special Plan; details, tasks, timeline, milestones, budget, inspiration | J1/J6 | Scheduling | Accepted; progress is derived from canonical plan records. |
| CAP-026 | Plan tasks and readiness: track preparation | Plan workspace → task management; create/edit/complete/reorder supported tasks | Care Kit/Agenda; J1/J6 | Scheduling plan task owner | Accepted; no inferred completion. |
| CAP-027 | Plan timeline and milestones: sequence work | Plan detail → timeline/milestones | Occasions/reminders; J1/J6 | Scheduling | Accepted; date/dependency semantics retained. |
| CAP-028 | Plan budget: manage budget entries and totals | Plan detail → Budget; add/edit/delete entries | J6 | Scheduling | Accepted exact calculations; no duplicate finance owner. |
| CAP-029 | Plan inspiration: link ideas to a plan | Plan workspace → inspiration and Saved Ideas links | J2/J6 | Scheduling links + Saved Ideas | Accepted; canonical ideas remain Saved Ideas-owned. |
| CAP-030 | Availability and working rules: manage personal and manually shared availability | Your Space → Time and History → Availability; rules, exceptions, commitments, edit/delete | Calendar/planning; J3/J6 | Scheduling Availability | D5 accepted at checkpoint; no invented partner data. Holiday coverage beyond Solar Hijri 1405 remains outstanding. |
| CAP-031 | Your Space / About her: remember personal information | Dock profile/context → About her; categories, collections, add/edit/delete/detail; contextual Care entry | J4 | About-her/scheduling context owner | Accepted; accessible from profile and context; exact broader placement is an I2 decision. |
| CAP-032 | Message Treasury: privately author and revisit messages | Your Space library, profile/context and message-reminder owner route; collection, editor, details, archive/delete, reminder | J4/J5 | Message Treasury | D5/D10.6.C accepted; no automatic external communication. |
| CAP-033 | Saved Ideas: keep inspirations | Your Space library; Saved Ideas collection, add/edit/detail/delete; plan link | J2/J6 | Saved Ideas | Accepted; local Add idea replaces removed global shortcut. |
| CAP-034 | Quick Actions: start four global tasks | Root FAB: Log an action, Create reminder, Plan a moment, Remember something; root modal | J2/J5/J6/J7 | Delegates to canonical feature owners | D10.6.A accepted; Create reminder directly opens existing editor. Write message, Save idea, Add occasion remain local. |
| CAP-035 | Recorded Action capture: log an action that occurred | Root Quick Action Log; editor/confirmation | J2/J7 | Recorded Action session | C4/D7 accepted; never equate suggestion/completion with a recorded action. |
| CAP-036 | Activity History: review/correct/delete recorded actions | Insights or Your Space → Activity History; detail/edit/delete | J7 | Recorded Action session | Accepted; downstream projections/goal calculations update. |
| CAP-037 | Insights dashboard: reflect on recorded patterns | Insights root; reporting periods, summaries, consistency/calendar projection, category breakdown | J7 | Read projection over Recorded Actions | D7 accepted; date system currently not global; month/period navigation exists on dashboard (UX-R08/R09 needs target clarification). |
| CAP-038 | Personal Goals: set personal intentions and review progress | Insights dashboard → Manage goals → focused Goals page; create/edit/pause/resume/complete | J7 | Personal Goal owner + effective actions | D7 accepted; placement/discoverability is owner concern UX-R18. |
| CAP-039 | Monthly Reports: review period summary | Insights → Reports; current month totals/categories and comparison | J7 | Read projection over Recorded Actions | D7 accepted; report view is fixed to current month; UX-R09 target is ambiguous. |
| CAP-040 | Settings personalization: configure appearance | Your Space → Settings → Personalization; System/Light/Dark control | All scenarios | App preference owner | D8/D10 source/test accepted; owner feedback asks dark icon contrast review (UX-R03/R12). |
| CAP-041 | Settings privacy/security: configure lock and inspect protections | Settings → Privacy & security; optional lock, timeout, Lock now, mandatory concealment/gate disclosures | All scenarios | App security/session owners | C1/D8 accepted; never make mandatory protections optional. |
| CAP-042 | Notification permission and delivery disclosure | Settings → Notifications & calendar; native POST_NOTIFICATIONS workflow and status/settings link | J5 | Android permission + gated scheduler | Permission flow accepted; permission is separate from delivery gate. Delivery remains gated. |
| CAP-043 | Calendar settings and source access | Settings → Notifications & calendar → Calendar row → Calendar root → settings | Calendar scenarios | Calendar preference/source owners | Source confirms indirect “Open Calendar” path. Owner requests global date preference (UX-R02); direct organization is a decision, not an accepted implementation change. |
| CAP-044 | Data management, backup/restore and retention disclosure | Settings → Data & information → Data management; export/backup/restore status and approved deletion controls | All scenarios | Storage/security owner | C2 lifecycle and backup/restore isolated evidence accepted; normal production path gated. Universal delete-all/retention policy deferred. |
| CAP-045 | About Together and unavailable states | Settings → Data & information → About Together; unavailable Calendar/Notifications/Data states | All scenarios | — | Truthful disclosures accepted; do not imply gated capability is active. |
| CAP-046 | Onboarding and authentication | First run / app lock; authentication, background concealment and secure-window behavior | All scenarios | App security/session owners | C1 evidence accepted; physical-device security requirements remain deferred/unverified. |
| CAP-047 | Android Calendar Provider integration | Calendar → discover sources → enable/disable/read external events; permission settings | J1/J3/J6 | Android Provider read-only projection | Native workflow accepted at emulator boundary; source defaults disabled; no real fixture access for this inventory. |
| CAP-048 | Localized date and text presentation | Shared date formatting, RTL-ready widgets, current Gregorian/Jalali selector in Calendar | All scenarios | App localization/date owners | Jalali translation is deferred; one global date-system behavior is not implemented across Cycle/Insights (UX-R02/R08). |

### Coverage reconciliation

The inventory includes all accepted D10 J1–J8 scenario groups. Existing feature tests cover shell/accessibility/responsive behavior and dedicated calendar, care/Cycle, availability, planning, message/reminder, idea, action, goals, report, data-management and permission flows. These tests are evidence of tested behavior only, not a substitute for owner visual judgment. Runtime/visual gaps remain those already listed in D10.7 acceptance status; I1 does not repeat those checks.

## Owner feedback register

All statements in the first column are owner feedback. The second column records the current source fact where one is confirmable. “Decision / unresolved” separates design questions from evidence. This register does not authorize implementation.

| ID | Owner observation | Current-source evidence | Classification and D10.6.I2+ question |
|---|---|---|---|
| UX-R01 | Bottom dock reads as having a background container, not genuinely floating over scrolling content. | `TogetherNavigationDock` currently renders its own rounded surface; shell reserves bottom layout space. Source confirms container/presentation, not the owner’s visual judgment. | Owner-observed visual issue. Decide whether visual treatment changes while retaining DD-02 floating presentation and reserved non-overlap. |
| UX-R02 | Gregorian/Jalali selection belongs in global Settings and applies consistently to all app dates, including Cycle. | Current stored date-system preference is surfaced/consumed by Calendar; Cycle uses locale/Gregorian `DateFormat` and does not read that preference. | Partly source-confirmed inconsistency plus owner direction. Decide global owner/location, scope, migration and calendar-sensitive presentation; reconcile with DD-05. |
| UX-R03 | Settings icons lack sufficient dark-mode contrast. | Settings uses themed icons; repository tests cover theme propagation but cannot establish visual contrast for this exact screen. | Owner-observed visual issue; visual owner review/contrast evidence required. |
| UX-R04 | Grouped Settings dividers are too harsh. | Settings uses shared grouped rows/dividers. | Owner-observed; evaluate shared divider token/intensity, not a screen-specific redesign. |
| UX-R05 | Settings explanatory text is unnecessarily long. | Source includes multi-sentence session-only, gate, permission and privacy disclosures. | Owner-observed copy-density concern. Retain all security truth while shortening/scanning copy; identify exact strings in I2/I3. |
| UX-R06 | Prominent Occasions and Reminders chips in Calendar have poor UX. | `calendar_page.dart` places both as prominent `ActionChip` destinations. | Owner-observed and source-confirmed controls. Decide local hierarchy/placement; preserve both routes and creation reachability until replacement is approved. |
| UX-R07 | Cycle is disconnected, overview is not sufficiently informational, and Cycle settings are hard to find from global Settings. | Care owns Cycle routes; global Settings currently discloses Cycle-specific privacy controls are in Care settings but has no direct Cycle settings route. | Owner-observed organization concern plus source-confirmed path. I2 must evaluate Care/Cycle relationship and a discoverable settings link without moving ownership or exposing concealed data. |
| UX-R08 | Insights calendars must respect global calendar preference. | Insights period/consistency displays use locale/Gregorian formatting; no global CalendarDateSystem state is consumed. | Source-confirmed integration gap relative to proposed global preference; decide which surfaces convert and how period arithmetic maps. |
| UX-R09 | Insights calendar must support month navigation. | Insights dashboard reporting period has previous/next/current controls; Reports page computes current month with no month navigation. | Owner observation with ambiguous target. Ask whether this means consistency grid, dashboard month period, Monthly Reports, or all; do not claim no navigation app-wide. |
| UX-R10 | Calendar navigation controls should visually integrate with their surface, especially in dark mode. | Shared period navigator is used in Calendar and Insights; source defines shared themed component but pixels have not been inspected here. | Owner-observed visual issue; check owner reference and both surfaces before changing shared component. |
| UX-R11 | Agenda date cells need spacing; Today button should appear only when selection differs from today. | Calendar month view already conditionally shows “Go to today” when selected/displayed period differs. Agenda page uses its own selected-day header/navigation, not the same date-cell implementation. | Mixed: owner-observed spacing concern; conditional Today control is source-confirmed in Calendar, so clarify whether request concerns Agenda or another control. |
| UX-R12 | Care and other application icons need an app-wide dark-mode contrast review. | Theme/token tests exist; no comprehensive rendered contrast review is recorded. | Owner-observed scope; define icon audit surfaces and contrast criterion in I3. |
| UX-R13 | Add item/create buttons need one consistent position and interaction policy. | Local creation actions are owned by collections/forms; four root Quick Actions also exist, while message/idea/occasion local Add actions intentionally remain. | Owner-observed policy question. Inventory local actions by page type, distinguish global from contextual and do not remove access without replacement. |
| UX-R14 | Secondary navigation such as View agenda lacks obvious affordance. | Today has a text/trailing “View agenda” action that navigates to the Agenda destination. | Owner-observed; source confirms navigation. Decide shared row/button semantics and affordance. |
| UX-R15 | Collection count indicators need a consistent meaningful-use policy. | Counts appear in multiple feature surfaces; there is no one documented app-wide rule in source. | Owner-observed; inventory count locations, distinguish meaningful state from decorative redundancy, define empty/filtered semantics. |
| UX-R16 | View all actions need a more polished consistent interaction. | Several overview/summary sections link to collections/details with locally composed actions; no single View all component/policy is authoritative. | Owner-observed; identify occurrences and choose a shared pattern consistent with primary/secondary action rules. |
| UX-R17 | Care is still confusing after hub redesign; separators are harsh; reconsider tabbed, hub and other options. | Accepted D10.6.D uses hub + dedicated pages; the previous tabs are not current implementation. | Owner-observed concern; preserve accepted evidence but reopen only this new design question. Compare scenarios and alternatives in I2; no final selection here. |
| UX-R18 | Personal Goals are hard to discover and may be misplaced under Insights. | Goals are a dedicated page reached through an Insights dashboard summary/manage-goals action. | Owner-observed and source-confirmed placement. I2 should compare scenario fit and alternate placements, retaining the same goal owner and action-derived progress. |
| UX-R19 | Inventory every feature and reconsider the product as an ecosystem organized around intentions/scenarios. | Source includes the 48 capability entries above; accepted J1–J8 provide existing scenario foundation. | Owner direction. I1 inventory supplies traceability; I2 should cluster needs/overlap and options without selecting final navigation architecture. |
| UX-R20 | Propose separate D11 Reports and Reflection milestone for later discovery/design. | Current accepted D7 scope includes Insights, Personal Goals and Monthly Reports. No D11 implementation spec/authorization exists. | Roadmap proposal only. D11 is not approved for implementation; owner approval and later discovery/design are required. |

## Product organization issues and I2 owner decision backlog

Prioritized for owner discussion; these are questions/options, not selected architecture:

1. **Scenario-first product map (highest priority):** determine the task/intent clusters that should orient the ecosystem (prepare, plan shared time, remember preferences/messages, reflect, manage private Cycle information). Compare the accepted four-root shell with candidate groupings, preserving canonical owners.
2. **Care and optional Cycle:** choose whether Cycle remains a dedicated Care destination, a clearer Care subsection, or another discoverable structure; define what overview status can safely show and how consent/settings/history are found. Keep Cycle optional, concealed when configured, independently deletable and Care/Cycle-owned.
3. **Planning and Personal Goals:** decide whether goals remain under Insights, become a Planning-adjacent destination, or receive another cross-scenario entry. Keep goal definitions canonical and progress derived from recorded actions.
4. **Calendar, Occasions and Reminders:** decide whether occasions/reminders stay as Calendar-local destinations, become a broader planning/scheduling group, or receive another discovery route. Keep General and MessageReminder ownership distinct and retain all creation paths.
5. **Your Space and libraries:** assess About her, Message Treasury, Saved Ideas, Activity Library, Availability and Activity History as one user-space context versus scenario-specific contextual entries. Preserve existing contextual entry points and single Activity Library owner.
6. **Insights versus Reports:** decide whether Reports are a deeper Insights destination or a future reflection context. Clarify UX-R09 target and the intended periods/date navigation for dashboard, consistency calendar and Monthly Reports.
7. **Global Settings and date experience:** decide owner-visible global location for Gregorian/Jalali and whether it applies to every rendered app date, including Cycle; define exceptions for canonical date storage, external events, language/locale, alarms, and historical records. Preserve Cycle privacy.
8. **Shared interaction policies:** decide the rules and exceptions for Add/create placement, View all/secondary navigation affordances, counts, dark-mode icon contrast, dividers, Calendar chips and dock appearance. These can be addressed as shared patterns rather than independent screen redesigns.
9. **D11 proposal boundary:** decide whether to authorize a later D11 Reports and Reflection discovery package after D10, not implementation now.

## Roadmap and stopping boundary

| Sequence | Package | Status / boundary |
|---|---|---|
| 1 | D10.6.I1 — capability inventory and owner feedback register | Owner-accepted at documentation/source-review boundary, checkpoint `549e87b`. |
| 2 | D10.6.I2 — product ecosystem and information architecture concepts | Complete at documentation boundary; owner architecture/design decision pending. |
| 3 | D10.6.I3 — shared visual and interaction decisions | Planned; depends on owner direction from I2. |
| 4 | D10.6.I4 — global calendar and date experience | Planned; applies established global-preference direction; presentation details depend on I3/I2. |
| 5 | D10.6.I5 — approved product-wide corrections | Planned; only after approval and bounded specifications. |
| 6 | D10.6.H2–H3 — modal concept approval and consolidation | H1 inventory preserved; H2 approval and H3 implementation are not started. |
| 7 | D10.7 — final integrated UX acceptance | Remains open; Cycle runtime, TalkBack and owner visual acceptance are not waived. |
| 8 | Proposed D11 — Reports and Reflection discovery and delivery | Proposal only; not approved for implementation. |

No application source, user data, emulator state, permission, preference, security gate or accepted D0–D9 evidence was changed by I1.
