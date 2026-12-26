# D10.3 — Information architecture and navigation review

**Status:** Owner-approved D10.6.I2–I4 target architecture, effective 2026-12-24. The four-root D10.5/D10.6 map below is retained as historical/current-baseline evidence and is superseded for I5 implementation.
**Evidence:** Current state from app_shell.dart, app_destinations.dart, route callbacks and D10.2 journeys. No user study or measured interaction costs are claimed.

## Current information architecture

## Latest owner-approved I5 target architecture (normative)

```text
Together
├── Today [permanent root]
│   ├── Day-first summary → Agenda / suggestions / upcoming / recent actions
│   ├── Contextual Plan entry
│   └── Contextual recorded-action capture/review where relevant
├── Calendar [permanent root]
│   ├── Month / Year (true in-place peer state)
│   ├── Selected-day Agenda and supported date-context creation
│   ├── Schedule → Occasions + unified Reminders
│   └── Schedule → Availability + read-only Calendar sources
├── Plans [permanent root workspace]
│   ├── Plans [true in-place tab] → Simple/Special collections and focused workspaces
│   └── Goals [true in-place tab] → canonical goal definitions/details/editors
├── Care [permanent root workspace]
│   ├── Overview [true in-place tab] → meaningful supported readiness and Cycle status
│   ├── Care Kit [true in-place tab] → existing inventory collection/actions
│   ├── Activities [true in-place tab] → canonical Activity Library collection/actions
│   └── Cycle → dedicated overview / records / history / settings workspace
├── Insights [permanent root]
│   ├── Summary and selected-calendar consistency/month navigation
│   ├── Goal progress (projection over effective Recorded Actions)
│   ├── Activity History entry and current Reports access
└── Your Space [secondary personal-management context]
    ├── About her
    ├── Your library → Message Treasury / Saved Ideas / Activity Library
    ├── Quick access → Availability / Activity History
    ├── Application → Settings index
    └── Settings → Appearance / Calendar / Notifications / Cycle settings /
        Privacy & security / Data management / About Together
```

No permanent global FAB/action menu. Contextual create controls stay with the content and its canonical owner. The root dock is five equal accessible slots with no full-width opaque panel; scroll content can continue beneath it but has end clearance. The dock is hidden on focused secondary routes and keyboard editing. The full I5 contract, screen-family matrix and feature relationships are in `docs/design/UX_CONSTITUTION.md` and the current acceptance amendment below.

The Calendar Schedule workspace is a dedicated secondary route, not a Calendar peer tab. General Reminders and linked MessageReminder stay separate owners; the index is a projection. Plans/Goals and Care’s three sections switch in place; a tab cannot push a route-only page. The Cycle settings route from global Settings opens the same Cycle-owned configuration surface as Care.

The settings Date system preference is global, applies to all listed user-facing dates, and does not change canonical stored dates, recurrence anchors, scheduled occurrence times or event instants. `ux-r10` capsule and all visual/spacing/action/count rules are normative in the current `UX_CONSTITUTION.md` section.

## Historical current implementation before I5

    App shell
    ├── Today — permanent
    │   ├── Daily Agenda
    │   ├── Your plans → Planning
    │   └── Quick Actions
    ├── Calendar — permanent
    │   ├── Occasions
    │   ├── General Reminders
    │   └── Device calendar sources
    ├── Care — permanent
    │   ├── Overview → optional Cycle summary → Cycle details/history
    │   │             └── Cycle settings / consent / concealment / independent deletion
    │   ├── Care Kit
    │   ├── Activities segment → pushed Activities page
    │   └── General Reminders
    ├── Insights — permanent
    │   ├── Personal Goals
    │   ├── Monthly Reports
    │   └── Recorded Actions projections/history
    ├── Planning — retained secondary context
    │   └── Plan → detail → preparation/tasks/milestones/timeline/budget
    └── Your Space — retained secondary context
        ├── Availability
        ├── About her and categories
        ├── Activity Library
        ├── Activity History
        ├── Message Treasury → message detail → message-linked reminder
        └── Settings → data management

The four permanent destinations are backed by independent destination navigators. Planning and Your Space are separate retained shell contexts. Context pages are pushed onto the currently foreground context, with explicit return state in selected flows. The shell-level dock and Quick Actions are overlaid above these navigators except when the keyboard is open or a Planning editor observer marks an editor visible. Root modal overlays cover the entire shell.

## Historical D10.5 / initial I5 target proposal — superseded

This former four-root target and its Quick Actions behavior were accepted and implemented at the earlier D10.5 boundary. The owner’s latest I2–I4 decision above supersedes its navigation/actions for I5; its package evidence remains historical. Canonical screen/data owners remain unchanged.

```text
Together
├── Today [permanent root: global dock + Quick Actions]
│   ├── Selected day: actual Together schedule and Calendar projection
│   ├── Daily Agenda [secondary]
│   ├── Thoughtful suggestion (not a Recorded Action)
│   ├── Looking ahead
│   ├── Your plans → Planning collection [secondary context]
│   └── Recent recorded moments → Activity History [secondary]
├── Calendar [permanent root: global dock + Quick Actions]
│   ├── Month / Year [mutually exclusive in-place state]
│   ├── Calendar settings → date system and read-only sources [modal]
│   ├── Selected-day Agenda [secondary]
│   ├── Occasions → details / editor [secondary]
│   └── Reminders index [secondary]
│       ├── All / General / Messages filters
│       ├── General reminder → canonical general editor/details
│       └── Message reminder → Message Treasury → authored message details
├── Care [permanent root: global dock + Quick Actions]
│   ├── Care Overview
│   ├── Care Kit [focused destination] → inventory details / editor
│   ├── Activity Library [focused destination] → details / editor
│   │   └── Same canonical library as Your Space → Activity Library
│   ├── Contextual preferences → About her owned records / forms
│   └── Optional Cycle care
│       ├── Consent-safe overview → details / record management
│       ├── History and cycle settings
│       └── Independent consent, concealment, retention and deletion
├── Insights [permanent root: global dock + Quick Actions]
│   ├── Reporting-period controls and summary-first dashboard
│   ├── Personal Goals [focused destination] → goal details / editor
│   ├── Activity History [focused destination] → correction / deletion
│   └── Monthly Reports [focused destination]
├── Planning [secondary context; no global dock/FAB]
│   ├── Searchable/filterable plan collection → plan type / editor
│   └── Plan workspace → Tasks / Timeline / Milestones / Budget / Inspiration
├── Your Space [secondary context; no global dock/FAB]
│   ├── About her → categories / detail / editor
│   ├── Your Library
│   │   ├── Message Treasury → authored message / message-linked reminder
│   │   ├── Saved Ideas → detail / editor
│   │   └── Activity Library [same canonical library as Care]
│   ├── Time and History
│   │   ├── Availability → working rules / exceptions / commitments
│   │   └── Activity History → Recorded Action details / corrections
│   └── Settings
│       ├── Personalization → appearance / lock controls
│       ├── Privacy & security → lock/background/session and gate disclosure
│       ├── Notifications & calendar → Android permission / Calendar controls
│       └── Data & information → data management / About Together
└── Overlays and focused forms
    ├── Root modal covers dock and global FAB
    ├── Focused editor keeps its parent context and explicit save/cancel
    └── Android Back dismisses keyboard, then modal/child, then returns to parent
```

### Approved navigation visibility and action matrix

| Screen category | Global dock | Global Quick Actions | Required return / local actions |
|---|---|---|---|
| Today, Calendar, Care and Insights roots | Visible, floating with reserved safe-area layout space | Visible, same four actions everywhere | Root switching preserves supported selected-day, filter, period and scroll state. |
| Planning overview and plan workspaces | Hidden | Hidden | Planning context header/Back; plan state and editor origin remain. |
| Your Space and About her, Message Treasury, Saved Ideas, Activity Library, Availability, Activity History | Hidden | Hidden | Your Space context header/Back; each destination retains canonical owner. |
| Daily Agenda, Occasions, Reminders, Calendar sources/settings and event details | Hidden | Hidden | Calendar parent/Back; Calendar-local Add occasion and Add reminder remain clear. |
| Care Kit, Care Activity Library/details, contextual preference forms, Cycle details/history/settings | Hidden | Hidden | Care parent/Back; Cycle controls stay within Care and preserve privacy lifecycle. |
| Personal Goals, reports and Activity History | Hidden | Hidden | Insights parent/Back; correction/deletion stays with Recorded Actions. |
| Full-page editor, authentication or focused configuration page | Hidden | Hidden | Explicit parent/Cancel/Save and Android Back; preserve draft/validation behavior. |
| Root modal sheet or dialog | Covered and inaccessible | Covered and inaccessible | Dismiss/save/cancel follows modal’s explicit contract; keyboard-safe footer remains reachable. |
| Keyboard-visible editor | Hidden | Hidden | Focused field and footer remain scroll-reachable above IME and system navigation. |

Global Quick Actions is exactly Log an action, Create reminder, Plan a moment and Remember something. “Create reminder” opens the canonical general-reminder editor directly. Local actions remain Write a message in Message Treasury, Save an idea in Saved Ideas, and Add an occasion in Calendar/Occasions. These labels keep identical meaning in every context; Cycle actions are never global.

The Activity Library has two entry points (Care and Your Space) but one canonical collection and owner. The Reminders index is a privacy-safe read projection, not a merged repository: general reminders remain Scheduling-owned and message-linked reminders remain authored-message-owned. Navigation never duplicates data, sends a message or schedules delivery.

## Candidate information architecture

This organizes by user intent while preserving existing owners. It is a proposal for concept review, not an approved change.

    App shell — keep four accepted permanent destinations unless owner approves a change
    ├── Today · orient and act today
    │   └── Agenda / next steps / recent actions
    ├── Calendar · dates and scheduled records
    │   └── Month/year navigation / date-system preference / occasions / general reminders / sources
    ├── Care · prepare and discover
    │   ├── Overview / Care Kit / Activity Library
    │   └── Optional Cycle care → consent-safe overview / details-history / record management / settings
    ├── Insights · reflect and review
    │   └── Goals / reports / history projections
    ├── Planning workspace · occasion preparation
    │   └── One plan / tasks / milestones / timeline / budget
    └── Your Space · personal records and settings
        └── About her / Availability / Activity History / Message Treasury / Settings

Message-linked reminders remain authored-message-owned. A shared wayfinding surface must preserve that source and type; it must not duplicate records or message content. Cycle remains an optional Care-owned sensitive domain with consent, concealment and independent deletion.

## Your Space and Settings grouping concepts

The current Your Space page uses a separate large card for each destination. A grouped-list-card concept could reduce repeated card chrome while retaining every destination and clear tap target:

    YOUR SPACE
    About her
      About her                           >

    YOUR LIBRARY
      Message Treasury                    >
      Saved Ideas                         >
      Activity Library                    >

    PERSONAL ROUTINES
      Availability                        >
      Activity History                    >

    SETTINGS
      Settings                            >

This is one grouping candidate. Another is keeping About her as a distinct feature card and grouping only the six other entries. The owner should compare scan clarity, familiar destination labels, accessibility semantics and whether Activity Library belongs primarily in Care. Do not remove any route or change its canonical owner.

Settings grouping candidate:

    PERSONALIZATION
      Appearance                          [System / Light / Dark]

    PRIVACY & SECURITY
      Application lock                    [status]
      Background and sensitive-content concealment [always-on status disclosure]
      Session-only and production-gate disclosure

    NOTIFICATIONS & CALENDAR
      Notifications                       [permission status / system settings]
      Calendar                            [controls / read-only sources]

    DATA & INFORMATION
      Data management                     [gate disclosure]
      About Together                      >

All existing controls, Android authentication behavior, permission workflow, Calendar settings, data-management disclosure, About destination and Cycle-specific privacy controls remain. Cycle consent/concealment/deletion stay in Care; the Privacy & Security group can link/explain this ownership without duplicating those controls. Exact grouping and row-vs-inline-control placement require owner review.

## Quick Actions scope comparison

The current seven-row sheet mixes capture, navigation and feature-specific creation: Log a gesture, Create reminder, Plan a moment, Write a message, Save an idea, Remember something and Add an occasion. Several choices open a destination rather than immediately capture a record. The current composition is source-confirmed; “oversized secondary navigation” is an owner concern, not a usability measurement.

| Candidate | Global actions | Destination-local creation | Benefit | Tradeoff / question |
|---|---|---|---|---|
| Owner-proposed four-action shortlist | Log an action; Create reminder; Plan a moment; Remember something | Write a message in Message Treasury; Save an idea in Saved Ideas; Add an occasion in Calendar | Smaller global menu, retaining broad capture and organization intents | Still combines capture and navigation; “Create reminder” currently opens the Reminders page. Confirm whether it is context-predictable and whether removed actions remain findable. |
| Capture-focused shortlist | Log an action; Remember something; Save an idea | Reminder and occasion creation in Calendar; message creation in Message Treasury; plan creation in Planning | Global menu is explicitly for capturing/remembering; remaining actions live with their owners | Plan a moment can be a high-value cross-feature action and might become less discoverable. |
| Journey grouping | Log an action; Remember something; Plan a moment; one “Add to calendar” entry | Calendar entry then explicit Occasion or Reminder type; Message Treasury owns writing; Saved Ideas owns saving ideas | Clearer data-owner route and type choice at Calendar | Adds one decision for occasion/reminder, which may be unnecessary for frequent capture. |
| Keep seven, reorganize into two labeled groups | “Capture” rows and “Open a collection” rows | Same canonical destination links | Preserves reachability and makes action type explicit | Does not materially reduce menu length; grouping may retain excessive modal weight. |

No action inventory is approved. Any choice must preserve predictable naming and route semantics, avoid Cycle data/actions in global quick capture, and provide clear labeled creation actions in Calendar, Planning, Message Treasury and Saved Ideas. Removed global actions need a findable destination-local counterpart.

## Proposed navigation concepts

- Keep the four accepted permanent destinations unless owner approves a material change.
- Treat Planning and Your Space as named secondary contexts with an explicit context header/back contract; decide whether the current retained overlay/context behavior is sufficiently legible.
- Make Care’s three entries behave according to their real type: either in-page sections/tabs or clearly labeled page navigation. The design decision is open.
- Separate frequent Calendar view navigation from the less-frequent date-system preference in visual priority while retaining both functions. Exact placement is open.
- Keep general reminders in a general reminder destination and message-linked reminders attached to their authored message. Improve naming/cross-links before considering aggregation.
- Treat Quick Actions as contextual shortcuts to canonical destinations; ensure “open later/manage” remains discoverable.

## Navigation-model comparison

| Model | Discoverability | Interaction cost | Screen use | Continuity | Accessibility | Together journey fit / tradeoff |
|---|---|---|---|---|---|---|
| 1. Persistent floating dock (current baseline) | High visibility for four roots | Low cost to switch roots | Persistent overlay consumes bottom area; secondary-page content reserves dock inset | Strong root switching; can interrupt focused workspace | Current component has semantics and enlarged text mode; modal/keyboard behavior still needs coverage | Quick access helps Today/Calendar/Care/Insights. Planning/Your Space are not represented as peers and nested pages may retain a non-contextual dock. |
| 2. Dock only at top-level destinations | Secondary pages gain content area and focus | Back or explicit root action needed to switch while nested | Less persistent chrome; page-specific footer may use space | Strong focus and hierarchy; weaker global switching | Need consistent back/close affordance and focus order | Good for detail/editor flows; could increase cost for cross-feature journeys from a nested context. |
| 3. Context-dependent dock visibility | Can expose relevant navigation where helpful | Varies by page; can be efficient if rules are stable | Saves space on focused screens | Potentially preserves focus and root access | Visibility changes can be hard to predict; accessibility announcement/semantic state needed | Candidate balance for journey-aware navigation, but rules must be simple and discoverable. |
| 4. Fixed navigation presentation | Familiar anchored bar and stable hit locations | Low repeated motor/visual search cost | Reserves a stable content inset; no floating overlap | Strong continuity | Stable targets; bottom inset and keyboard management remain essential | May suit top-level switching; can make secondary contexts feel like top-level peers if used everywhere. |
| Floating presentation | Visually distinct and leaves canvas visible | Short reach path | Can overlay content and requires inset/scroll accommodation | Keeps shell accessible | Must not obscure focus, system gesture area or actions; contrast/touch targets matter | Preserves current identity but should be evaluated by context, not assumed universal. |

Fixed versus floating describes presentation independently from when navigation is visible. No model is selected. Proposed concept should compare them together in at least primary, nested, focused-editor and keyboard contexts.

## Current dock and Quick Actions visibility matrix

Source-derived matrix. Visible means the shell widget is rendered; a root modal can obscure it. The table does not claim that a control is useful in that context.

| Screen category / current context | Dock | Quick Actions | Source-backed behavior / concern |
|---|---|---|---|
| Today, Calendar, Care, Insights roots | Visible | Visible | Shell overlay is present. |
| Daily Agenda page | Visible | Visible | Secondary route in the active destination navigator. |
| Calendar occasions/reminders/source sheet or route | Visible behind route/modal | Visible behind route/modal | General reminders/occasions are opened in context; sheet overlays cover shell. |
| Care Kit / Care Overview | Visible | Visible | Root Care tab; segment changes local state. |
| Care Activities full page | Visible | Visible | Care segment pushes route; FAB/dock remain above it. |
| Activity detail modal | Covered by root modal | Covered by root modal | Root modal helper covers shell; not interactable while modal is active. |
| Planning overview / plan detail / nested workspaces | Visible | Visible | Independent planning navigator sits below shell controls. |
| Special Plan editor | Hidden | Hidden | Planning route observer sets planningEditorVisible; shell hides dock. |
| Simple Plan editor sheet / creation flow | Covered by root modal | Covered by root modal | Modal overlay is root-level. |
| Your Space root | Visible, no selected dock item | Visible | Retained context without own dock item. |
| Availability / About her / categories / Activity History | Visible | Visible | Space navigator pages remain under shell controls. |
| Settings / data management / unavailable destination | Visible | Visible | Secondary pages in Space/context stack. |
| Message Treasury / message detail | Visible | Visible | Treasury route in Space; detail sheet overlays shell. |
| Quick Actions menu itself | Covered by root modal | Covered by root modal | Open action is global; menu is modal. |
| Recorded Action capture / preference / idea editor sheets | Covered by root modal | Covered by root modal | Modal covers shell and docks. |
| Any page with software keyboard open | Hidden | Hidden | Build condition excludes dock when viewInsets.bottom > 0. |
| System Back/gesture in primary root | Visible | Visible | PopScope delegates to app back handling unless Today root can exit; platform gesture visual behavior was not runtime-tested here. |
| System navigation/safe-area boundary | Positioned above safe bottom padding | Same combined row | Bottom uses media padding + 12 dp; content pages reserve dock-related inset. Collision/occlusion under system gesture and display cutouts not measured here. |

## Candidate visibility matrix for D10.5 concepts

This is a candidate policy to review, not final selection. It follows model 3 (context-dependent) as a discussion baseline and keeps a fixed/floating presentation undecided.

| Screen category | Candidate dock behavior | Candidate global Quick Actions behavior | Rationale / open check |
|---|---|---|---|
| Four permanent roots | Present | Present | Fast global orientation and capture. Compare fixed/floating. |
| Daily Agenda | Present only if this is treated as a root-adjacent browse state; otherwise hide with explicit root/back | Present only if action applies to selected day; otherwise hide | Confirm action context and avoid generic interruption. |
| Calendar secondary lists (Occasions, general Reminders, sources) | Hide while focused, with stable back/context label | Hide unless a directly relevant creation action is offered in-page | Avoid implying these are roots; preserve a visible return path. |
| Care Kit/Overview sections | Present as one Care root context | Present | These are in-root sections; current actions apply. |
| Care Activities/library | Show Care context/back and consider root switching; decide whether dock persists | Hide or offer contextual “add activity” only when approved | Resolve segment/page mismatch first; no new action implied. |
| Detail sheets/dialogs | Hidden/covered | Hidden/covered | Existing root modal behavior already establishes this. |
| Planning overview | Present with clear Planning context if root switching is retained | Contextual only when action is relevant; no accidental generic action | Compare continuity vs focus and preserve plan state. |
| Plan detail, timeline, milestones, budget | Hide or collapse to explicit Plan/back context in focused workspaces | Hide by default | Reduce competing actions; ensure easy return and no lost plan state. |
| Editors (page or sheet) | Hidden | Hidden | Focused task and keyboard needs; explicit save/cancel/back remains. |
| Your Space and its lists/details | Show clear Space/context identity; root switch affordance is open | Hidden by default or limited to relevant capture | No Space item currently maps to dock selection. Avoid ambiguous global add. |
| Settings and data management | Hide; provide clear back to Space/origin | Hide | Configuration task; prevent unrelated capture and keep settings hierarchy clear. |
| Message Treasury list | Keep contextual route/back; dock visibility open | Only message-relevant capture if explicitly contextual | Preserve separation from general reminder and other owners. |
| Message detail/reminder editor | Hide/covered | Hide/covered | The local authored-message context should remain primary; existing modal coverage applies to sheets. |
| Keyboard-visible editor | Hidden | Hidden | Current behavior; maintain safe scrolling, focus and submit/cancel access. |
| Any modal overlay | Covered | Covered | Existing full-shell modal rule. |

## Back, dismiss, state and architecture implications

1. Current shell maintains separate navigators for the four permanent roots plus Planning and Your Space. A selected-root stack is retained while secondary contexts are foregrounded. This supports state continuity but makes route ownership implicit.
2. back() prioritizes Space, then Planning, then selected root; Space can return to Planning. Quick Action plan cancellation snapshots/restores origin. These are useful behaviors to preserve or intentionally replace with an explicit route contract.
3. Candidate navigation policy requires explicit state for context identity, dock visibility, Quick Actions visibility, modal coverage, keyboard and editor focus. Existing shell booleans already encode some of this; a D10.6 change may require central policy/route metadata rather than screen-specific exceptions. No code change is authorized here.
4. Any nav consolidation must keep canonical owners: About her/preferences, Availability, activity library, Recorded Actions, reminders and message Treasury remain distinct. A shared navigation destination is not permission to merge repositories.
5. Content safe-area insets currently include dock height in many pages. Hiding the dock without a matching inset policy could leave excess blank space; showing it without reserved scroll padding could obscure bottom actions. Each concept must specify viewport and scroll-inset contracts.

## Material owner decisions for D10.5

- Which visibility model (1–3) should be prototyped, and should presentation be fixed, floating or contextually mixed?
- Should the dock remain visible on nested routes, Planning/Your Space, settings, and focused workspaces? Which contexts justify global Quick Actions?
- Should Care Activities be an in-page section, a clearly labeled secondary page, or a separately named destination?
- Should Calendar’s Gregorian/Jalali choice be visibly persistent, and where should it sit relative to month/year navigation?
- Should general reminders and message-linked reminders merely cross-link or appear in one management index? Any index must retain explicit type and canonical ownership.
- Should daily Agenda completion/capture actions be scoped to the selected date, and how should Quick Actions behave there?
- What secure method should later design acceptance use while preserving FLAG_SECURE?

## Tradeoffs and recommendation for discussion

The best discussion candidate is context-dependent visibility with a stable, explicit context/back indicator, while retaining the four permanent roots at top level. It can reduce persistent chrome in focused tasks without making root navigation disappear from ordinary browsing. Its risk is rule complexity: if users cannot predict when the dock appears or a global action changes meaning, discoverability and accessibility worsen. A simpler roots-only model may be more coherent than many exceptions. Owner review should compare both against the seven journeys before choosing; this is a recommendation for concept exploration, not a selected product design.

## Current normative refinement — December 26, 2026

The D10-IR decisions supersede candidate copy above. The five-root architecture and approved secondary workspaces remain authoritative. Personal Goal management is exclusively Planning → Goals. Calendar settings has one standalone Settings entry under Your Space; Schedule continues to own navigation to Occasions, Reminders and Availability. Date-picker Today is always visible in picker sheets and changes only the draft; this does not change main Calendar's conditional Today rule. Public holidays are a forward-looking Availability adjustment, and Action history is a retrospective Insights destination.
