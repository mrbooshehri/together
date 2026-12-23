# D10.1 — Product UX audit

**Audit date:** 2026-12-23  
**Baseline:** accepted D0–D9 at `6a9d69b`  
**Scope:** read-only whole-product experience review; no application-source changes  
**Status:** D10.1 complete for source/document review; visual runtime coverage is explicitly partial

## Method and evidence rules

This audit cross-checked the current Flutter route/widget source against the accepted roadmap and current shared design-system rules. Historical references were treated as historical where they conflict with the current source or D0–D9 acceptance records. Tests were used to confirm intended interaction contracts and coverage, not to infer that a screen is understandable or visually well balanced.

The existing visible API 36 emulator (`emulator-5554`) was inspected without tapping controls or changing settings. The managed `scripts/flutter-dev` session was running, `dev.together.together` remained installed, and the accessibility hierarchy showed the Care Activities page and the normal shell dock. The device reports 1080×2400 at 420 dpi. No screenshot was captured or analyzed because `FLAG_SECURE` must remain active. D9’s accepted tap-based runtime evidence is reused only for the journeys it actually covered.

**Issue confidence:** *Confirmed* means the behavior or structure is directly visible in current source or accepted runtime evidence. It does not automatically establish user impact. *Hypothesis* means the source raises a plausible experience concern that needs scenario or owner review. *Preference* means a possible visual direction without evidence of a usability problem. All three are kept distinct. Severity indicates user impact if the issue is validated; priority indicates proposed order for later D10 consideration, not authorization.

**Severity scale:** Critical = prevents a core journey or creates a serious trust/accessibility failure; Major = causes material friction in an important journey; Moderate = adds repeated effort or uncertainty; Minor = localized, low-impact concern. **No critical issue was confirmed in this read-only audit.** A visual preference by itself is not registered as a defect; proposed directions are tentative and must pass owner review.

## 1. Current screen and navigation inventory

| Area / destination | Entry and current presentation | Main interaction surface and owner | Audit note |
|---|---|---|---|
| App shell / Today | Permanent dock root; normal landing after launch/unlock | Today branch; root Quick Actions modal; Profile opens retained Your Space context | Four permanent destinations remain Today, Calendar, Care and Insights. |
| Today dashboard | Today dock destination | Scrollable overview: Your plans, contextual thought/featured gesture, Your day/Agenda, Looking ahead and Little moments/Insights or History | The seven broad user outcomes are represented across cards/actions rather than a single linear task flow. |
| Quick Actions | Separate floating dock action from each browsing context | Root modal; Log a gesture, Create a reminder, Plan a moment, Write a message, Save an idea, Remember something, Add an occasion | Actions fan out to different owners and presentation types; completion/return is action-specific. |
| Calendar — Month and Year | Calendar dock destination | Calendar branch; period view, date selection, filters, upcoming events, source sheet | Current modes are selectable independently from the persistent Gregorian/Jalali preference. |
| Calendar date/event | Select date, tap event, or open Agenda | Root date/event sheets; Calendar branch Agenda route | External events are read-only; Together records retain their owning edit paths. |
| Occasions collection | Calendar’s Occasions chip or Quick Actions | Full page in the active section/Planning/Your Space context; canonical Planning owner | Create/edit/details/confirmation sheets are nested from the collection. |
| General Reminders collection | Calendar’s Reminders chip or Quick Actions | Full page in the active context; canonical reminder owner | Separate from Message Treasury’s message-linked reminder section. Delivery stays gated. |
| Calendar Sources | Calendar’s “Calendar sources” action; Settings → Calendar offers an Open Calendar path | Root source sheet, permission/status flows and Android Calendar Provider projection | Source discovery and event reading are read-only and consent-based. |
| Daily Agenda | Today “View agenda”, Calendar date selection or selected events | Full page nested under Today or Calendar branch; temporary agenda completion is not Recorded Action creation | Same user concept can be entered from two parent contexts; Back is parent-aware. |
| Care Overview | Care dock destination, Overview segment | Care branch; Cycle card, Care kit summary, Activity summary and About her/reminder links | Optional Cycle content is consent/concealment controlled. |
| Care Kit | Care section selector | In-page Care destination; item form, detail/actions and deletion confirmation sheets | Unknown quantity and zero are distinct. |
| Care Activities | Care section selector or Your Space Activity Library | Care selector immediately pushes a full Care Activities page; Your Space opens the same library in General presentation | One activity collection/repository serves both presentations. |
| Care Activity forms/details | Activity collection cards/actions | Root forms and detail sheets with edit, duplicate, pause/resume and confirmed delete | “Activities” on Care’s selector does not reveal this route/page distinction. |
| Cycle Details / History | Care card | Full page and date/history views; record form/details sheets | Consent, concealment, history deletion and full deletion remain Cycle-owned. |
| Cycle Settings | Care/Cycle route | Full page with consent, tracking, estimate, privacy and deletion controls | Separate ownership from general Settings is stated. |
| Insights dashboard | Insights dock destination | Long scrollable dashboard with reporting-period selector, summary, category, consistency, metrics, goals and history/report links | Reporting period is a dashboard control, not a destination. |
| Activity History | Insights, Today or Your Space entry | Full page with action details and correction/capture sheets | Canonical Recorded Action history owner; editing/deletion follow accepted C4 semantics. |
| Personal Goals | Insights “Manage goals” | Full page collection/details; add/edit sheets and lifecycle actions | Goal progress derives from effective recorded actions. |
| Reports | Insights “Reports” | Secondary full page | Read-only reporting; durable export remains gated/unavailable. |
| Your Space | Profile control | Retained secondary full-page context with About her, library, Availability, History and Settings groups | Dock stays visible while Your Space is foregrounded, with no tab visually selected. |
| About her | Your Space, Care, or Quick Action “Remember something” | Category overview, search, collection pages and preference forms | Likes & dislikes reuse the existing Care preference state; multiple entries converge on that owner. |
| Message Treasury | Your Space | Full-page collection; editor, details and MessageReminder sheets | Message content is authored and managed, never automatically sent. |
| Saved Ideas | Your Space; Quick Action opens its form | Full-page collection; form and details sheets | Saved Idea remains distinct from activity, message and plan records. |
| Availability | Your Space | Full-page availability hub, rule/date/commitment subflows and holiday views | Shared availability remains explicitly user-entered; uncertain availability is not inferred. |
| Settings | Your Space | One long full page grouped into Personalization, Privacy & security and More settings | Appearance, lock/timeout, notification permission, Calendar, gated data and About entry points. |
| Settings secondary pages | Settings → Calendar, Data management, About Together; notifications use permission panel/status | Calendar opens Calendar; Data management is gate-aware; some entries show honest unavailable explanation; permission control opens native/system settings as needed | Security-gated content is clearly distinguished from available controls. |
| Planning overview | Today “Your plans” or Quick Action “Plan a moment” | Retained non-tab Planning context with search, filters, sorting, collection and type selection | Planning is intentionally not a permanent dock destination. |
| Plan type / Simple Plan | New plan or Quick Action | Root type-selection sheet; Simple Plan form sheet | Lightweight creation remains modal. |
| Special Plan editor | New Special Plan or edit from details | Full page | Complex editor presentation differs from Simple Plan by approved complexity policy. |
| Plan Details / Preparation | Plan collection | Full page/workspace with action sheets, task details, prerequisite/readiness sheet, edit and delete confirmation | Canonical task and recorded-action relationships are preserved. |
| Plan Timeline / Milestones / Budget | Plan Details | Secondary full pages, milestone and expense detail/forms | The workspace has several levels below the collection; Inspiration/resource connections retain their accepted scope. |
| First-run orientation and lock | Today before onboarding completion; Settings | Orientation card, Android-authenticated application-lock controls and timeout selector | The orientation card contains several policy disclosures and a lock control. |
| Shared controls and states | Used throughout the above surfaces | Shared cards, buttons, filters, segmented selectors, date/time selectors, root sheets/dialogs, errors/loading/empty states | A shared system exists, while component choice and page hierarchy are not fully uniform. |

## 2. Issue register

### UX-001 — Calendar view mode and calendar-system preference compete

- **Affected screen:** Calendar root, `CalendarModeControls`.
- **Observed behavior:** Month/Year and Gregorian/Jalali are two segmented controls rendered together near the top of Calendar. On a narrow phone they wrap and consume separate vertical rows. The date-system choice is a persistent preference but is presented alongside the everyday view-granularity switch.
- **Evidence:** `apps/mobile/lib/features/calendar/calendar_components.dart` (`CalendarModeControls`); `apps/mobile/lib/features/calendar_page.dart` places it before the calendar, quick collection entries and calendar content. Owner observation confirms the hierarchy feels competing and tall. Existing responsive tests establish fit, not priority or perceived salience.
- **Violated principle:** Separate frequent task controls from persistent configuration and make primary information/action hierarchy clear.
- **Affected scenario:** Reviewing dates, preparing for an occasion, checking shared time, navigating from Today to an Agenda date.
- **Severity / priority:** **Major / P1**.
- **Proposed direction:** Keep everyday Month/Year navigation immediately legible while placing the calendar-system preference in a clearly secondary, still discoverable control. Exact placement and visual form require D10.5 owner approval.
- **Confidence:** **Confirmed structure and owner-reported impact.** No screenshot-based visual measurement was available.

### UX-002 — Care “Activities” selector implies an in-page section but opens a page

- **Affected screen:** Care Overview and Care section selector.
- **Observed behavior:** Overview, Care kit and Activities are equal segments. Selecting Activities updates the selected segment, then `_openCareActivities` pushes a separate full page. Returning resets the selected destination to Overview. Care kit is rendered as an in-page Care destination.
- **Evidence:** `apps/mobile/lib/features/care/care_page.dart` (`_CareSegments`, destination handler, `_openCareActivities`). The Care Activities page is also opened from Your Space as the shared General Activity Library presentation.
- **Violated principle:** A control’s visual semantics and state should match its navigation outcome; peer controls should behave consistently or clearly signal different outcomes.
- **Affected scenario:** Finding thoughtful activities and returning to Care Overview after browsing or editing.
- **Severity / priority:** **Major / P1**.
- **Proposed direction:** Make the selector’s state/action semantics match whether each destination is in-page or a navigation link, while retaining one shared activity owner. D10.5 must choose the pattern.
- **Confidence:** **Confirmed behavior.** The interaction is functional; the mismatch is in the model communicated by the selector.

### UX-003 — The navigation map spans dock roots and retained contexts

- **Affected screen:** App shell, Planning, Your Space, cross-feature entry points.
- **Observed behavior:** The four dock roots coexist with separately retained Planning and Your Space navigators. Some flows push under the selected root, some use Planning, some use Your Space, and Quick Actions may open a sheet or a full page. Back at Planning root returns to Today; Your Space has origin-aware paths; collection destinations opened from another root return through that root’s stack.
- **Evidence:** `apps/mobile/lib/app/app_shell.dart` (Navigator layers, `_pushContextPage`, `openPlanning`, `openYourSpace`, Quick Action routing and `back`). Accepted navigation behavior is recorded in D0–D9; older route audits are historical and include stale claims.
- **Violated principle:** Users should be able to predict destination ownership and return behavior from the visible navigation model.
- **Affected scenario:** Moving among activities, personal information, reminders, plans and action history.
- **Severity / priority:** **Moderate / P1**.
- **Proposed direction:** D10.2–D10.3 should map entry point → destination owner → Back/dismiss result for each requested journey, then identify only demonstrated inconsistencies. Do not add a new navigation architecture by assumption.
- **Confidence:** **Confirmed structural variation; user-facing confusion is a hypothesis** pending scenario-driven review.

### UX-004 — Insights has a long continuous hierarchy and a repeated empty-history explanation

- **Affected screen:** Insights dashboard.
- **Observed behavior:** One scroll view contains reporting controls, thoughtfulness summary, category grid, consistency, secondary metrics, goals, history, reports and a relationship-strength caveat. When no history is available, the summary is followed by a card with “Every little thing counts,” an explanation that insights grow as actions are recorded, and “Activity history not yet available.”
- **Evidence:** `apps/mobile/lib/features/insights/insights_page.dart`, dashboard section order and `!historyAvailable` block. Widget tests cover empty/populated states and fitting at constrained sizes; they do not prove the priority is easy to scan.
- **Violated principle:** Establish one clear primary interpretation per section and avoid repeated explanatory copy that delays useful actions.
- **Affected scenario:** Reviewing recorded actions and understanding why Insights is empty or what to do next.
- **Severity / priority:** **Moderate / P2**.
- **Proposed direction:** Audit hierarchy and empty-state wording as one focused journey; retain the neutral, non-scoring meaning and only one clear next step if approved.
- **Confidence:** **Confirmed content/length; scan burden is a hypothesis** requiring visual or scenario review.

### UX-005 — Calendar source management is separated from Calendar controls

- **Affected screen:** Settings → Calendar and Calendar root.
- **Observed behavior:** Settings’ Calendar entry explains read-only access and provides Open Calendar. The Calendar sources action is a text button after the calendar, filters/legend/upcoming content and any occasion summary, rather than alongside the initial view controls.
- **Evidence:** `apps/mobile/lib/features/space/your_space_page.dart` (`SettingsPage` and `UnavailableDestinationPage`); `apps/mobile/lib/features/calendar_page.dart` source action appears after the main calendar content. D8 runtime evidence confirms the Open Calendar route, not the subsequent discoverability of Sources.
- **Violated principle:** Put a control near its conceptual owner and make important configuration discoverable without searching the entire data view.
- **Affected scenario:** Finding shared time or distinguishing Together events from device-calendar events.
- **Severity / priority:** **Moderate / P2**.
- **Proposed direction:** Review one canonical route to source settings and keep source identity/read-only consent explanation nearby. Do not duplicate source configuration or bypass Android permission prompts.
- **Confidence:** **Confirmed placement and route; discoverability impact is a hypothesis** without visual/runtime task testing.

### UX-006 — Reminder entry points use two different mental models

- **Affected screen:** Quick Actions, Calendar/Reminders, Message Treasury details.
- **Observed behavior:** General reminders are reached through the Calendar collection or global Quick Action. Message-linked reminders are managed inside an authored message’s details. They share notification-related language but have different relationship, authoring and lifecycle contexts.
- **Evidence:** `apps/mobile/lib/app/app_shell.dart` quick-action handlers; `apps/mobile/lib/features/scheduling/reminders_page.dart`; `apps/mobile/lib/features/messages/message_details_sheet.dart` and `message_reminder_editor_sheet.dart`. D5 acceptance preserves these separate canonical relationships and confirms no auto-send.
- **Violated principle:** Similar terms and actions should communicate whether they share scope and where a user should manage them.
- **Affected scenario:** Setting a reminder for a general event versus remembering an authored message.
- **Severity / priority:** **Moderate / P2**.
- **Proposed direction:** Make general vs message-linked scope explicit at entry and in collection labels; preserve canonical ownership and do not duplicate message content. D10.2 should validate whether users expect one list or context-specific management.
- **Confidence:** **Confirmed separation; confusion is a hypothesis.** No consolidation is recommended without owner approval and data-ownership review.

### UX-007 — The only supported app locale is English while Calendar supports Jalali dates

- **Affected screen:** App-wide strings; most visibly Calendar, settings and forms used with Jalali dates.
- **Observed behavior:** `AppLocalizations.supportedLocales` contains only English. User-facing text in many D0–D9 screens remains literal English; Jalali month/date arithmetic is implemented, but this is not a Persian-language app experience.
- **Evidence:** `apps/mobile/lib/l10n/app_localizations.dart`, `lib/l10n/app_en.arb`, `apps/mobile/lib/features/calendar/calendar_components.dart`, and hard-coded text in Calendar, Care, Planning and Your Space.
- **Violated principle:** Language/calendar presentation should be coherent for the audience and support accessible comprehension.
- **Affected scenario:** Using Jalali Calendar and completing any of the seven requested journeys in a preferred language.
- **Severity / priority:** **Moderate / P2**.
- **Proposed direction:** Ask the owner to define supported language scope and expected Persian/RTL experience before translation or locale behavior is designed. Do not infer language preference from Jalali selection.
- **Confidence:** **Confirmed language coverage; product need/priority requires owner review.**

### UX-008 — Today and Your Space carry many distinct outcomes in long scroll contexts

- **Affected screen:** Today dashboard and Your Space landing page.
- **Observed behavior:** Today orders plans, featured/contextual action, Agenda, future schedule and recorded moments vertically. Your Space orders seven cards under five groups. These are understandable source structures, but several primary journeys begin below the first viewport and secondary destinations require scrolling.
- **Evidence:** `apps/mobile/lib/features/today/today_page.dart` normal-mode child sequence; `apps/mobile/lib/features/space/your_space_page.dart` group/card sequence. D9 hierarchy inspection confirmed Today’s first screen and main shell but did not measure comparative discovery/time-to-task across destinations.
- **Violated principle:** High-frequency outcomes should be findable at a glance while secondary actions remain available without visual competition.
- **Affected scenario:** Starting a plan, finding Availability/About her, remembering information, or reviewing an action.
- **Severity / priority:** **Moderate / P2**.
- **Proposed direction:** Validate entry-point priority and scan order with D10.2 scenarios before considering card compression or rearrangement. Current page length alone is not sufficient evidence for redesign.
- **Confidence:** **Confirmed content order; user impact is a hypothesis.**

### UX-009 — Care overview’s first-run/sparse-state density may compete with the intended next action

- **Affected screen:** Care Overview, particularly with Cycle disabled and no personal records.
- **Observed behavior:** Care combines title/subtitle, section selector, Cycle card, Care Kit/activity summaries and an About her link. The normal state deliberately has no fictional health or inventory data; no evidence establishes which next action users most need.
- **Evidence:** `apps/mobile/lib/features/care/care_page.dart`; D6 acceptance records disabled/empty consent-safe states. Existing tests prove state behavior, not reading priority.
- **Violated principle:** A screen should make its next useful user-controlled action clear without implying data, consent or health guidance.
- **Affected scenario:** Finding a thoughtful activity, preparing for an occasion, or managing optional Cycle care.
- **Severity / priority:** **Minor / P3**.
- **Proposed direction:** Validate intent and next-action order in Care journeys; preserve no-consent/no-inference defaults. This is not a confirmed layout defect.
- **Confidence:** **Hypothesis.**

### UX-010 — Editor presentation varies by complexity, but cross-page keyboard behavior lacks runtime evidence

- **Affected screen:** Simple Plan/Special Plan, goals, activity, message, reminder, availability and settings forms.
- **Observed behavior:** Some forms/details use root sheets and fixed actions; complex Special Plan and management workflows use full pages. This aligns with existing approved interaction policy. D9 confirms one Special Plan validation case at large text/keyboard inset; other form classes have widget coverage but no D10-wide runtime comparison.
- **Evidence:** `docs/design/DESIGN_SYSTEM.md` form policy; relevant sheet/page source and D9 acceptance. Existing `FLAG_SECURE` prevents screenshot review.
- **Violated principle:** Keyboard, focus and action-footer behavior should remain consistent and predictable across equivalent forms.
- **Affected scenario:** Creating/editing plans, reminders, personal information and messages.
- **Severity / priority:** **Moderate / P2**, pending evidence; **not a confirmed defect**.
- **Proposed direction:** Compare equivalent required/optional/error/keyboard states during D10.4 with actual visual/runtime evidence before proposing a shared pattern.
- **Confidence:** **Coverage gap / hypothesis.**

### UX-011 — App-wide localization, assistive-technology and perceived-performance acceptance is incomplete

- **Affected screen:** All destinations and overlays.
- **Observed behavior:** Automated tests cover multiple widths, text scales, RTL and some semantics. No full screen-reader/TalkBack journey, screenshot inspection, or controlled task-time/perceived-performance study was performed in D10.1. Previous logs note skipped frames on startup; this audit did not measure startup or interaction latency.
- **Evidence:** D9 and prior acceptance matrices; current `apps/mobile/test/shell/accessibility_test.dart`, `responsive_test.dart`, design showcase tests; emulator security policy.
- **Violated principle:** Accessibility and perceived responsiveness require direct user-facing verification, not only layout pass/fail.
- **Affected scenario:** Every requested journey, with higher impact in calendar, forms and secondary destinations.
- **Severity / priority:** **Moderate / P2** as an evidence gap, not a confirmed runtime defect.
- **Proposed direction:** Plan safe TalkBack and performance checks in the appropriate later D10 work package; never disable `FLAG_SECURE` or use personal data for screenshot capture.
- **Confidence:** **Confirmed evidence gap.**

## 3. App-wide consistency patterns

1. **One shell, three kinds of navigation context.** Four permanent sections coexist with retained Planning and Your Space contexts. This is workable and often correctly preserves origin, but the model is only implicit in the route stack. D10.2 should test context/Back expectations before D10.3 considers changes.
2. **Segmented controls serve different concepts.** Calendar uses them for view mode and date system; Care uses them for Overview/Kit plus a full-page Activities route; Insights uses them for reporting period; Settings uses them for appearance. Their reusable component is consistent, but equal visual treatment can imply equal frequency and behavior.
3. **Sheets are common and the root-modal helper is a strength.** Collections/forms/details generally use root sheets, while complex editors and history/workspaces use pages. The distinction is purposeful in the approved design docs; keyboard and navigation evidence is not equally deep for every screen.
4. **Canonical ownership is stronger than the visible conceptual map.** Message reminders, general reminders, cycle records, preferences, availability rules, activity definitions and Recorded Actions have distinct correct owners. Labels and entry points should help users understand these boundaries rather than visually merging the underlying records.
5. **Status language usually protects trust.** Empty, unavailable, loading, security-gated, uncertain and user-entered states are often distinguished; normal mode avoids fictional records and implied consent. This is a core strength. Some Insights empty-history copy is repetitive.
6. **The editorial identity is recognizable across the shell and feature cards, while hierarchy varies by page.** Shared tokens do not by themselves establish consistent page-level order, density or action emphasis. Current tests validate geometry and state more than real-screen scan order.
7. **Localization is narrower than calendar capability.** Jalali/Gregorian functionality and RTL support exist, while only English is registered as an app locale. This is a confirmed product-scope question, not a translation task for D10.1.

## 4. Existing design-system strengths to preserve

- Warm neutral surfaces, sage/blue/cream signature colors, editorial typography and the `together.` shell header provide a distinct Together identity.
- Light/dark tokens, semantic color pairs, RTL directionality, scalable typography, adaptive layout and 48 dp interaction targets are encoded in shared components and tests.
- Lucide icon mapping is centralized; cards, buttons, chips, segmented controls, date/time controls, headers and empty/error/loading states are reusable.
- Root modal presentation covers the shell, while simple forms/details use sheets and complex workspaces use pages according to existing approved rules.
- Privacy language is direct; Cycle consent/concealment is independent; external Calendar events are read-only; empty normal states do not fabricate records; reminders do not automatically send authored messages.
- The shell’s four permanent destinations and retained secondary contexts are accepted and must not be changed without a scoped owner decision.

## 5. Requested user-journey coverage

| Scenario | Current entry path and canonical owner | D10.1 audit result / next question |
|---|---|---|
| Prepare for occasions | Today context / Calendar → Occasions or Plan; Quick Actions → Add an occasion; occasions and plans have separate canonical owners | Multiple valid entry points exist. D10.2 should test whether users understand the distinction between occasion and preparation plan. |
| Find thoughtful activities | Care → Activities or Your Space → Activity Library; both show one activity collection | Same data, different visible navigation model. Validate the Care segment/page mismatch and whether category/filter state is discoverable. |
| Discover shared time | Your Space → Availability; explicitly entered own/shared rules, commitments and exceptions | Avoid inferred partner schedule. Journey should distinguish known, free, busy and uncertain states. |
| Remember personal information | Quick Actions → Remember something; Your Space/Care → About her and categories | Multiple paths reach shared preference ownership. Validate category naming and return-to-origin expectation. |
| Set reminders | Quick Actions/Calendar → general Reminders; Message Treasury details → message-linked reminder | Separate scopes are sound. Test how entry labels signal which type is being created and later managed. |
| Organize plans | Today → Your plans or Quick Actions → Plan a moment → Planning; plan details expose preparation, milestones, Timeline and Budget | Several workspace layers. Validate how users discover plan type and the relationships between preparation and deeper tools. |
| Review recorded actions | Today Little moments, Insights, and Your Space → Activity History | Canonical history is shared; validate which entry best serves a user who wants either quick reflection or full correction/history. |

## 6. Prioritized D10 implementation backlog (not authorization)

| Proposed order | Root cause / journey | Candidate D10 package | Depends on / approval |
|---|---|---|---|
| P1 | Frequent Calendar navigation control competes with persistent date-system preference (UX-001) | D10.2 scenarios → D10.3 hierarchy proposal → D10.5 owner decision → bounded Calendar implementation | Owner approval before UI implementation; preserve both date systems and the stored preference. |
| P1 | Care peer selector implies uniform in-page section behavior (UX-002) | D10.2 activity-discovery journey → D10.3 selector/navigation concept → D10.5 approval | Choose semantics only with owner review; preserve one Activity Library and existing routes. |
| P1 | Entry/return rules span dock, Planning, Your Space and Quick Actions contexts (UX-003) | Journey maps and explicit route/Back contract before any shell change | Preserve accepted four dock destinations and accepted D0–D9 navigation; owner approval for material navigation change. |
| P2 | English-only app experience alongside Jalali support (UX-007) | Define language scope and audit localized string coverage | Owner decision on language(s), RTL/terminology and calendar-language behavior. |
| P2 | Source settings/reminder types/empty-history messages are less cohesive than their data owners (UX-004–006) | D10.2 journey evidence; D10.4 content/interaction review; only then D10.5 concept | Preserve canonical boundaries, explicit permissions, generic notification content and no automatic message send. |
| P2 | Keyboard/accessibility/performance confidence is uneven (UX-010–011) | D10.4 focused runtime evidence where safe; D10.7 integrated checks | Keep `FLAG_SECURE`, synthetic-data boundary and current emulator data/preferences. |
| P3 | Today/Care/Your Space scan order and content density hypotheses (UX-008–009) | Validate actual user task order and visual scan patterns first | Do not reduce content or redesign from length/count alone. |

## 7. Decisions requiring product-owner review

1. Confirm which UX concepts, if any, proceed to D10.5 and their exact acceptance boundary; this audit does not select a redesign.
2. Decide whether Together should add a Persian locale and what localized Gregorian/Jalali, RTL and terminology behavior is desired.
3. Approve any change to Calendar date-system preference placement, Care segment semantics, or the accepted dock/secondary-context navigation model before implementation.
4. Confirm whether general and message-linked reminders should remain separately managed while sharing clearer labels, or whether a broader management view is desired; any such view must retain canonical reminder ownership.
5. Confirm whether later visual acceptance must use a secure approved review method that preserves `FLAG_SECURE`; D10.1 did not attempt screenshot access.

## 8. Coverage gaps and limitations

- No screenshot or pixel-level review of Together pages was performed. `FLAG_SECURE` remains enabled, and this audit did not change it.
- Emulator runtime inspection was read-only and limited to the currently visible Care Activities page plus the shell accessibility hierarchy. D9’s accepted runtime checks cover only its documented Quick Actions, Planning and empty-state paths; they do not establish experience quality for every destination.
- The emulator was not navigated through every route in D10.1 to avoid turning the audit into a broad interaction campaign. All route inventory entries were checked against current shell/page source and relevant prior acceptance records.
- No partner, owner or usability-study participants were interviewed. Issues marked hypothesis remain subject to journey review.
- No TalkBack full-flow review, controlled tap-count/task-time measurement, startup latency measurement or screen-reader evaluation was conducted.
- Existing design screenshots are shared-component previews/showcases, not a current screenshot set of all production screens. Their design evidence is limited to the labeled showcase surfaces.
- Only English is registered as a supported locale. Persian localization and its product acceptance criteria remain an owner decision.
- Existing D10 audit documents describe source-backed scope; no test result is presented as proof of good UX.
