# Navigation Audit — M0

**Checkpoint:** `7d03534`; source is the current Flutter shell.
**Status:** M0 baseline plus M1-approved target. M1 implementation is authorized but paused at preflight because the target destination list conflicts with the verified current shell and omits Insights ownership.

## Current architecture

`AppDestination` in `apps/mobile/lib/app/app_destinations.dart` defines four roots: Today, Calendar, Care, Insights. `TogetherAppShell` in `apps/mobile/lib/app/app_shell.dart` owns one `Navigator` and `GlobalKey<NavigatorState>` per destination, renders them in an `IndexedStack`, and disables tickers for inactive branches. This preserves each branch's nested route and page state when switching tabs.

**M1 target differs from this baseline:** the approved M1 prompt names five bottom destinations—Today, Agenda, Calendar, Care, Profile—and a separate retained Planning Navigator. Agenda is currently a secondary `AgendaPage` route; Profile is currently a root modal sheet; Insights is currently a dock destination. M1 must not change this target into application code until the owner clarifies whether Insights is to move out of the dock and where its entry point belongs. The phrase “existing five” is not true of the checked-in source at `7d03534`.

The shell also owns a separate `history` list of previously selected tabs:

```mermaid
flowchart TD
  Root[MaterialApp root Navigator]
  Shell[TogetherAppShell]
  Root --> Shell
  Shell --> Tabs[IndexedStack]
  Tabs --> T[Today Navigator]
  Tabs --> C[Calendar Navigator]
  Tabs --> K[Care Navigator]
  Tabs --> I[Insights Navigator]
  T -. tab selection history .-> H[Global AppDestination history]
  C -. tab selection history .-> H
  K -. tab selection history .-> H
  I -. tab selection history .-> H
  Shell --> Modal[Root modal Navigator: profile, quick actions, forms/details]
  K -. root push outside branch .-> RootPages[Cycle details/settings and Care Activity Library]
  Profile[Profile sheet result] --> BranchRoute[Secondary page pushed on currently selected branch]
```

`select()` appends the outgoing destination to `history`. `back()` first pops the active destination navigator; if that branch is at root, it pops `history` and switches to the previously selected destination. `PopScope` permits platform exit only at Today root when the tab history is empty. Thus the four branch stacks are independent, but the **Back behavior is globally coupled to tab-switch history**. Example: Today → Calendar → Care → Insights then Back at an Insights root returns to Care, then Calendar, then Today. This is the observed mechanism matching the reported repeated-Back problem.

## Route and modal findings

| Route/flow | Current owner | Finding |
|---|---|---|
| Today → Calendar/Insights | `select()` | Changes active tab and adds tab history; does not push a nested page. |
| Profile → Goals/Ideas/Messages/History | Currently selected branch Navigator | Secondary page is attached to whichever section happened to open Profile. Back returns to that branch, but the route identity is not feature-owned. |
| Profile → General Activity Library | Root Navigator | Unlike other library/history pages, pushed above the shell on root. |
| Care → Cycle Details/Settings and Care Activities | Root Navigator | Bypasses the Care branch stack; root page covers shell/dock. Back returns to shell, but route ownership differs from other Care pages. |
| Calendar → Daily Agenda | Currently active branch Navigator (usually Calendar) | Agenda is nested under the caller, preserving Calendar branch context; it can also be opened from Today under Today branch. |
| Quick Log, editor/details forms, Profile, Quick Actions, other sheets | `showTogetherModal` root navigator | Correctly overlays the shell/dock and remains independent from the branch routes. |
| Deep links | None found | No declarative router/deep-link mapping or notification route target exists. `MaterialPageRoute` and branch `onGenerateRoute` establish roots. |

`nested` is a shell boolean updated by known route-opening handlers and the shell's `back()` implementation. Root Navigator pushes from inside feature pages (Cycle/Care Library) do not use the same nested bookkeeping as branch pushes. Automated shell tests cover destination switching, feature routes, modal dock coverage, and direct navigation flows, but no test was found asserting the approved independent-tab Back contract across a sequence of section switches.

The accepted historical ADR 15 explicitly specifies “tab history” in the Back order. The current M0 user direction now requires each section's stack to be independent and switching not to create cross-section Back history. This new requirement supersedes that ADR behavior; the ADR should be amended only in a separately authorized documentation/architecture closeout.

## Proposed architecture

Keep one persistent nested Navigator per major section in the IndexedStack. Treat bottom-navigation taps as selection only. Back pops the active section's route stack; it does not unwind prior section selections. Preserve each branch's route stack, scroll position and selected state while switching. Root-level modals remain on the root Navigator above the shell.

```mermaid
flowchart TD
  Android[Android system Back]
  Root[Root Navigator]
  Shell[Together shell / active destination]
  Tabs[IndexedStack — retained branches]
  Today[Today Navigator and stack]
  Agenda[Agenda Navigator and stack]
  Calendar[Calendar Navigator and stack]
  Care[Care Navigator and stack]
  Profile[Profile Navigator and stack]
  Insights[Insights entry and owner unresolved]
  Planning[Planning Navigator — retained, not a dock tab]
  Modal[Root modal route]
  Android -->|modal first| Modal
  Android -->|otherwise| Shell
  Shell -->|hierarchical Back| Today
  Shell -->|hierarchical Back| Agenda
  Shell -->|hierarchical Back| Calendar
  Shell -->|hierarchical Back| Care
  Shell -->|hierarchical Back| Profile
  Shell --> Tabs
  Tabs --> Today
  Tabs --> Agenda
  Tabs --> Calendar
  Tabs --> Care
  Tabs --> Profile
  Shell --> Planning
  Today -->|explicit Planning entry| Planning
  Agenda -->|explicit Planning entry| Planning
  Calendar -->|explicit Planning entry| Planning
```

### M1-approved navigation decisions

- Each major destination retains its own route stack; section switching changes selection only and never appends Back history.
- Back respects Android keyboard/input dismissal, dismisses eligible root modals, pops the active destination hierarchy, returns from any non-Today root to Today, and exits normally at Today root.
- Planning has one retained non-tab Navigator shared by all Planning entry points.
- Settings has one owner under Profile. Generic App Preferences and Settings & Privacy are consolidated; Appearance keeps its existing controller/storage source, Cycle settings remain owned by Cycle, and Working Hours belongs to Availability/Planning.

### Destination ownership target

- **Today:** root daily overview and contextual entry points.
- **Calendar:** month/year and date/event projections; Calendar-owned event/date sheets and daily view entry.
- **Care:** Care Overview, preferences, inventory, activities and Cycle subroutes (Cycle data remains inside Care ownership; do not make separate bottom destinations).
- **Profile:** Profile overview and its owned library destinations, Message Treasury and Settings; root modal remains appropriate for the Profile menu entry.
- **Insights:** current feature remains implemented, but M1's five-destination target omits it. Its destination/entry/stack ownership is unresolved and must be specified before code changes.
- **Planning:** one retained, non-tab Planning Navigator owned by the shell, entered explicitly from Today, Agenda, Calendar or other approved flows. It keeps its route history without a dock item.
- **Settings:** one Profile-owned destination. It reuses `AppearanceController` and does not add an appearance store; Cycle settings stay in Care/Cycle and Working Hours stay in Availability/Planning.

## Back and cross-feature policy

Approved precedence: respect Android keyboard/input dismissal; dismiss eligible root modal without changing destination; pop the active section/Planning route; from any non-Today root return to Today without adding a Today route; at Today root use normal Android application exit. Back never traverses tab-selection history. Dirty-form confirmation behavior remains authoritative.

For cross-feature links, route to the owning destination and select it; then push the destination's route on its owner Navigator. Do not push an Activity Library, Goals, or other screen onto a caller's unrelated stack. Return behavior should restore the origin only when the user explicitly invokes a “return to…” action or the flow is modal; avoid automatic loops between feature roots. Preserve one stable route identity/state per feature.

## Migration considerations and risks

1. Remove global tab-selection history and revise `PopScope`/root-back semantics.
2. Centralize route-opening APIs so branch ownership is explicit; reconcile current root pushes for Care details and General Activity Library.
3. Planning receives its own retained Navigator; confirm the target entry/return integration as P1 is scoped.
4. Define active-section behavior when opening Profile/library targets from a secondary screen.
5. Preserve each branch's navigator key, scroll state, selected date/period and modal isolation.
6. Avoid duplicate routes and stale `nested` values after root routes/modals close.
7. Deep links/notification entry must wait until targets and privacy behavior are approved; none are currently supported.

## Focused acceptance scenarios for a future implementation

1. Switch through Today → Agenda → Calendar → Care → Profile; Back at Profile root returns to Today, not to the previous dock selection.
2. Push a secondary route inside Care; Back returns to Care Overview; Back at Care root returns to Today.
3. Open an existing Calendar selection, switch to Care, then return to Calendar; date, month/year mode, filter, scroll and route stack are preserved.
4. Open Planning from Today, navigate within Planning, switch to another section and return; Planning route context is retained. Back pops Planning children and returns Planning root to Today.
5. Open Settings from Profile; Back returns to Profile. Appearance continues using the existing controller/storage path.
6. Open/dismiss root modal from each destination; modal dismissal leaves active destination and stack unchanged.
7. Open Care Cycle details/settings and General Activity Library; each follows the documented feature owner and one Back returns to its parent.
8. Repeated section switching creates no route or Back history; tapping the active destination follows the existing no-op behavior.
9. After owner resolves Insights ownership, confirm it remains reachable and Back follows its documented stack policy.

No routes, stack handling, or tests were changed in M0. M1 application work is blocked until the five-target/current-four discrepancy and Insights ownership are clarified.
