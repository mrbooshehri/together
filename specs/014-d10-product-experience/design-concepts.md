# D10.5 preparation — Owner review concept board

**Status:** Historical concept alternatives. The owner has since approved DD-01–DD-13 and the UX Constitution; those normative decisions are in [decision-register.md](./decision-register.md) and [docs/design/UX_CONSTITUTION.md](../../docs/design/UX_CONSTITUTION.md). Alternatives that conflict with those decisions are superseded, not open questions.
**Starting checkpoint:** D10.2–D10.4 accepted analysis at 7d1926a.
**Scope:** Visual and interaction concepts only. No application source changes, prototype implementation, owner-setting changes or security-policy changes.

## Review order

1. Global shell, navigation and Quick Actions.
2. Shared page hierarchy and interaction patterns.
3. Calendar and Care, including optional Cycle management.
4. Your Space and Settings.
5. Remaining feature experiences.

Each numbered section preserves the alternatives and tradeoffs that were reviewed before owner approval. Implementation and acceptance follow the owner-approved register rather than selecting from this historical option set.

## 1. Global shell, navigation and Quick Actions

### Navigation concept N1 — Roots-first shell

**Visual sketch**

    [page title / context]
    [page content; full viewport]
    --------------------------------
    Today    Calendar    Care    Insights      (fixed bottom bar on roots only)

On Today, Calendar, Care and Insights root pages, show a fixed bottom bar with the four equal destinations. When a user enters Planning, Your Space, a collection, detail page, editor or Settings, replace the bar with a compact context header containing an explicit Back/close affordance and context label. Full-screen focus states have no global FAB. Modal rules stay unchanged.

**Flow:** Calendar root → Occasions (bar replaced by “Calendar / Occasions” + Back) → occasion detail/editor → save/cancel → return to Occasions → Back → Calendar. Root switching remains one tap at the four roots and one Back plus root selection while nested.

**Tradeoff:** Most predictable distinction between roots and secondary work; less persistent space and less global interruption. Root switching costs more on secondary pages. Requires consistent context headers and state-preserving root return.

### Navigation concept N2 — Context-aware shell

**Visual sketch**

    [‹ Planning] [Plan name / current task]
    [focused plan workspace]

    [Today] [Calendar] [Care] [Insights]     (only on browse-capable contexts)
    [ + ]                                       (only when action is relevant)

Four-root browsing screens retain a fixed or floating dock. Focused workspaces and editors hide it, showing context/back instead. Planning overview may show root navigation, while plan detail and sub-workspaces hide it. Your Space and Settings use their own context label with explicit return. Quick Actions is present only on agreed broad-capture contexts; it is hidden for editors, detail tasks and configuration.

**Flow:** Today → Plan a moment → plan type/editor → save → Planning overview with plan visible; enter Plan detail → “‹ Planning / Plan name” → Timeline; Back returns to Plan detail, then Planning. Root dock may remain in overview but disappear in focused Timeline.

**Tradeoff:** Can preserve root access during browsing and grant focused space during work. The state rules are harder to learn and must avoid dock popping in/out unpredictably. This is the current analysis discussion candidate, not the selected design.

### Navigation concept N3 — Persistent shell, revised presentation

**Visual sketch**

    [current page / context title]
    [scrolling content with a reserved inset]
    [Today] [Calendar] [Care] [Insights] [+]   (compact fixed/floating rail)

Keep the shell controls available on all nonmodal pages, but compare a fixed anchored bar, current floating pill, and a compact rail with a separated Quick Actions affordance. Context pages show a small origin/context label and keep route state when roots switch.

**Flow:** Your Space → Activity History → tap Calendar → Calendar opens while History remains on its Space stack; return to Your Space → Activity History restores prior scroll/selection. Back from nested page returns within that stack, while selecting a root explicitly changes shell context.

**Tradeoff:** Highest continuous root discoverability and state continuity. It retains persistent screen consumption, and a global FAB can compete with page actions. Requires precise inset/safe-area behavior to avoid content obstruction.

### Quick Actions concept Q1 — Four-action shortlist (owner-proposed candidate)

    Quick actions
    A few things you can do from anywhere
    ┌───────────────────────────────┐
    │ Log an action              →  │
    │ Create reminder            →  │
    │ Plan a moment              →  │
    │ Remember something         →  │
    └───────────────────────────────┘

Flow: tap FAB → choose one explicitly labeled action → route to existing capture/editor/collection flow → save/cancel → return to origin. “Create reminder” should be labeled to disclose that it opens the general Reminders destination if that remains its behavior; message-linked reminders remain in message details.

### Quick Actions alternatives

- **Q2 Capture-first:** Log an action, Remember something, Save an idea. Calendar owns Add occasion and general reminder; Message Treasury owns Write a message; Planning owns new plans. Shortest menu and strongest “quick capture” promise, but Plan a moment is less globally visible.
- **Q3 Broad four:** Log an action, Plan a moment, Remember something, Save an idea. Calendar and Message Treasury own their creations. This favors capture over reminder; general reminders may be harder to discover.
- **Q4 Seven grouped:** retain existing actions under “Capture” (Log, Remember, Save idea, Write message) and “Plan and remember” (Plan, Reminder, Occasion). All functionality stays globally reachable, but menu remains long and partly acts as secondary navigation.
- **Q5 Contextual menu:** show a small set of approved global capture actions plus destination-local clearly named create controls. A menu entry “Create reminder” and Calendar row “New general reminder” remain distinguishable; Message detail uses “Remind me about this message.”

No shortlist is approved. The owner should choose which actions are truly global and whether the FAB should exist on secondary contexts. Whichever inventory is selected, keep action names stable, avoid context-dependent meaning for the same label, preserve origin on cancel, and retain destination-local routes for removed global actions.

## 2. Shared page hierarchy and interaction

### Concept P1 — Quiet editorial page

    [‹ Back]                              [optional profile]
    Page title.
    One sentence only when it clarifies purpose or state.

    [one primary action, if this task needs one]

    Section title
    ┌ One coherent collection / summary ─────────┐
    │ title   supporting detail              →   │
    └───────────────────────────────────────────┘
    12 dp sibling spacing · 24 dp page margins

Rules: one page identity, no duplicate page-introduction summary, one primary action per task state, secondary/destructive actions subordinate, collections share title/metadata/affordance order. Empty, gated, uncertain and populated states use the same structure but distinct language and semantics.

### Concept P2 — Task workspace

    [‹ Context]       Plan name
    Section / current stage
    Form fields or related tools
    [scrollable body]
    [Save]   [Cancel]                         (only while editing)

Use page for multi-section work and root modal for short focused entry/detail. A control that navigates to another route is a link/row, not a tab. Dirty cancel names whether changes will be discarded. Keyboard opens with focused field, validation, footer actions and scroll inset intact; shell actions hide in editor states. This concept retains the existing shared modal helper and accessibility targets.

## 3. Calendar and Care, including Cycle

### Calendar concept C1 — Frequent control first

    Calendar
    [‹ previous period]  Month / Year  [next period ›]
    Date system: Gregorian  [Change]
    [calendar grid]
    [filters]
    [selected-day agenda / upcoming]
    [Sources / occasions / reminders entry points]

Alternative C2 puts Gregorian/Jalali choice in a compact calendar-settings row or menu, with the current system named in the period header. Both keep the preference visible/current and available without making it equal to period navigation. Flow: switch month/year freely → view remains in the selected system; change date system → calendar and selected date convert consistently; return to the same date context. Owner approval is required for placement.

### Care concept CA1 — Care landing with named sections

    Care
    [Overview] [Care Kit] [Activities]     (only if all switch in place)
    Cycle care · optional
    [privacy-safe state summary]          [Details / Settings]
    Care kit summary
    A few activity ideas
    [Open Activity Library →]

If Activities remains a full page, alternative CA2 renders it as a clearly labeled “Activity Library” link in the Care page rather than an in-place-looking segment. Care Kit and Overview may remain peer in-page sections if they genuinely switch in place. Do not select one until owner review.

### Optional Cycle state concepts

- **Disabled/no consent:** a restrained “Cycle care is optional” card with one action to review/enable settings; no personal history, estimate or inferred state.
- **Enabled, empty:** Cycle card says no record has been added and offers an explicit record action plus settings; empty is distinct from disabled.
- **Enabled, populated and visible:** minimal summary, direct route to details/history, separate settings link; no health interpretation or recommendation.
- **Concealed:** generic concealed state and explicit reveal control; no date/detail text leaks into card or unrelated pages.
- **Settings/history management:** consent and estimates/preparation preferences grouped in Cycle settings; record edit/delete in Cycle detail/history; independent “Delete cycle history” confirmation names only Cycle history and does not imply other Care data is removed.

Flow: Care overview → review optional Cycle state → if disabled, settings/consent decision → user chooses → return to Care with corresponding empty/visible state → open details/history → add/edit/delete a record → Back to Care. Conceal/reveal is an independent action. The existing consent, concealment, estimate preference and independent deletion behavior must remain exact.

## 4. Your Space and Settings

### Your Space concept S1 — Group related destinations

    Your Space
    ┌ ABOUT HER ────────────────────────────┐
    │ About her                         →   │
    └───────────────────────────────────────┘
    ┌ YOUR LIBRARY ─────────────────────────┐
    │ Message Treasury                  →   │
    │ Saved Ideas                       →   │
    │ Activity Library                  →   │
    └───────────────────────────────────────┘
    ┌ PERSONAL ROUTINES ────────────────────┐
    │ Availability                      →   │
    │ Activity History                  →   │
    └───────────────────────────────────────┘
    Settings                              →

Alternative S2 keeps Settings in its own grouped card and places About her, Message Treasury, Saved Ideas, Activity Library, Availability and Activity History in three category cards. These layouts reduce repeated large-card surfaces while preserving six named feature destinations and Settings. Owner review should decide whether grouping reflects users’ mental model and whether Activity Library is primarily reached from Care.

### Settings concept ST1 — Four groups

    Settings
    PERSONALIZATION
      Appearance                  [System]
    PRIVACY & SECURITY
      Application lock            [On/Off]   >
      Background concealment      [status]   >
      Privacy and storage status  [disclosure]
    NOTIFICATIONS & CALENDAR
      Notifications               [permission] >
      Calendar                    [read-only settings] >
    DATA & INFORMATION
      Data management             [gated status] >
      About Together                         >

Flow: tap a row → enter its existing control/destination → use native permission/authentication only where already required → Back returns to Settings at prior position. Important state is visible in the row; gate disclosures remain beside the unavailable action and must not imply that permission unlocks gated delivery/storage. Cycle controls remain owned by Care; Privacy & Security may link to Cycle settings but must not duplicate consent/deletion controls.

## 5. Remaining feature experiences

### Cross-feature concept R1 — contextual entry, canonical destination

Keep contextual actions close to the originating task and use a clearly named destination link for later management. Examples: Activity details → Open reminders; Today → Agenda day; occasion → its preparation plan; action insight → Activity History. Contextual links should state what opens and preserve origin on cancel; create/edit/delete remains in the canonical owner.

### Concepts for D10.5 selection

| Priority | Concept family | Owner decision |
|---|---|---|
| 1 | N1/N2/N3 plus Q1–Q5 | Dock visibility/presentation, Quick Actions global inventory and destination-local replacements. |
| 2 | P1/P2 | Shared page and focused-editor hierarchy, card grouping and interaction rules. |
| 3 | C1/C2 plus CA1/CA2 and Cycle state concepts | Calendar preference hierarchy; Care sections; Cycle visibility and placement across optional/empty/visible/concealed/history/settings states. |
| 4 | S1/S2 plus ST1 | Your Space group membership; Settings category/row structure. |
| 5 | R1 | Which cross-feature links need explicit destination/return copy. |

For each selected concept, owner review should record accepted variant, rejected/deferred alternatives, affected routes, preserved behaviors, accessibility/large-text/RTL treatment, synthetic runtime acceptance and any secure visual-review method that preserves FLAG_SECURE. No concept is approved by this document.
