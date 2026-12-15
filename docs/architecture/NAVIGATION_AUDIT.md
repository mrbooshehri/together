# Navigation Audit — M0

**R0 baseline checkpoint:** `a96d1c6`; source inspection only for this R0 update.
**Current implementation:** M1 navigation foundation is accepted; M4 P3.5 is complete at approved scope. No R0 emulator or navigation tests were run.

## Current architecture

`AppDestination` in `apps/mobile/lib/app/app_destinations.dart` defines four roots: Today, Calendar, Care, Insights. `TogetherAppShell` in `apps/mobile/lib/app/app_shell.dart` owns one `Navigator` and `GlobalKey<NavigatorState>` per destination, renders them in an `IndexedStack`, and disables tickers for inactive branches. This preserves each branch's nested route and page state when switching tabs.

**M1 scope clarified by the owner:** preserve the existing four dock destinations—Today, Calendar, Care, Insights—without replacement or reordering. Agenda remains a secondary child workflow from Today or Calendar, with parent-specific root Back behavior and child pages popping to Agenda. Profile remains sheet-based and is not promoted to a dock tab; its linked full-page destinations return to the sheet. Planning receives one separate retained non-tab Navigator. M1 is a navigation architecture improvement, not an information-architecture redesign.

M1 removes the former global tab-selection history. Section selection changes the active branch only:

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
  Shell --> Modal[Root modal Navigator: profile, quick actions, forms/details]
  Shell --> Planning[Retained Planning Navigator]
  Profile[Profile sheet result] --> ProfilePage[Root full-page child]
```

`select()` changes only the active branch. `back()` first dismisses an eligible Profile full-page route or pops the active branch; at a non-Today branch root it selects Today, and at Today root it permits normal Android exit. Section switching therefore does not create Android Back history. Agenda remains parent-owned by the Today or Calendar branch, while Profile-linked full pages use a root route that reopens the Profile sheet on return.

## Route and modal findings

| Route/flow | Current owner | Finding |
|---|---|---|
| Today → Calendar/Insights | `select()` | Changes the active branch only; does not push a nested page or create Back history. |
| Profile → Goals/Ideas/Messages/History | Profile sheet plus root full-page route | Full-page child returns to the Profile sheet; dismissing the sheet returns to the originating section and route. |
| Profile → General Activity Library | Profile sheet plus Profile-owned root full-page route | Back returns to the Profile sheet; dismissing it restores the originating section and route. |
| Care → Cycle Details/Settings and Care Activities | Root Navigator | Bypasses the Care branch stack; root page covers shell/dock. Back returns to shell, but route ownership differs from other Care pages. |
| Calendar → Daily Agenda | Currently active branch Navigator (usually Calendar) | Agenda is nested under the caller, preserving Calendar branch context; it can also be opened from Today under Today branch. |
| Quick Log, editor/details forms, Profile, Quick Actions, other sheets | `showTogetherModal` root navigator | Correctly overlays the shell/dock and remains independent from the branch routes. |
| Deep links | None found | No declarative router/deep-link mapping or notification route target exists. `MaterialPageRoute` and branch `onGenerateRoute` establish roots. |

`nested` is a shell boolean updated by known branch route handlers and the shell's `back()` implementation. Planning has a retained shell-owned Navigator boundary without Planning screens. A synthetic route was pushed into that Navigator in widget-test infrastructure and remained present while other sections were selected. Automated shell tests cover destination switching, Profile return, modal behavior, Agenda and no-tab-history behavior.

R0 source inspection found a duplicate call in `openMessageTreasury(returnToProfile: false)`: the non-Profile path pushes the same `/messages/treasury` root page twice. This is a concrete route accumulation defect to fix within an approved implementation package, not in this documentation-only milestone. It may affect the Quick Actions Write a message entry; the Profile return path uses `_pushProfilePage` instead. R0 did not run the app to verify its runtime manifestation.

The accepted historical ADR 15 explicitly specifies “tab history” in the Back order. The current M0 user direction now requires each section's stack to be independent and switching not to create cross-section Back history. This new requirement supersedes that ADR behavior; the ADR should be amended only in a separately authorized documentation/architecture closeout.

## R0 redesign navigation target (approved; not implemented)

The current four dock destinations and M1 stack behavior remain the source baseline. The R0 target adds a **Your Space** retained secondary navigation context alongside the already retained **Planning** context. It does not add either to the permanent dock. The target dock remains Today, Calendar, Care and Insights and is visible on browsing pages, including secondary destinations; modal interactions and active editors cover/disable it. Current source does not keep the dock visible for every root-level full-page workflow, and Your Space has no Navigator or full-page destination yet.

```mermaid
flowchart TD
  Android[Android Back] --> Overlay[Root modal/editor layer]
  Overlay --> Dock[Four-destination shell]
  Dock --> Today[Today retained stack]
  Dock --> Calendar[Calendar retained stack]
  Dock --> Care[Care retained stack]
  Dock --> Insights[Insights retained stack]
  Dock --> Planning[Planning retained context — no dock item]
  Dock --> Space[Your Space retained context — no dock item]
  Today -->|root Back exits normally| Exit[Android exit behavior]
  Calendar -->|root Back| Today
  Care -->|root Back| Today
  Insights -->|root Back| Today
  Planning -->|root Back| Today
  Space -->|root Back| Origin[Exact originating context]
```

Approved target behavior:

- Contexts retain in-process routes, scroll positions, filters, searches and selections. Process death starts a fresh browsing session at Today; this is not process restoration.
- Back is hierarchical, never tab-switch history. Calendar, Care, Insights and Planning roots return to Today; Your Space root returns to its originating context. Today root follows normal Android exit behavior.
- A contextual shortcut returns to the exact origin. Quick Action save/cancel returns to the origin. Editing temporarily replaces record details and restores them after save/cancel.
- Prevent duplicate consecutive destinations. Modal dismissal returns to the prior route. The dock is hidden/unavailable during modal interactions and active editors.

The route-stack lifecycle for re-entering Planning/Your Space and retaining an exact originating route, active dock reselection, the exact primary action for every record, and the safest approach for replacing details during edit remain unresolved design/architecture decisions. R0 records them; it does not choose implementations or add a Navigator.

### R0 navigation acceptance scenarios for later scoped work

1. Switch among all four dock destinations and retain each stack/state without adding Back history; Today at root still exits normally.
2. Push children under Calendar/Care/Insights/Planning; Back pops locally and each non-Today root returns to Today.
3. Open Your Space contextually from Today, Calendar, Care and Insights; browse and return to each exact origin, preserving session state.
4. Open Planning from Today and a contextual entry point; return to its existing context without duplicate roots and Back from Planning root returns to Today.
5. Launch every Quick Action; success, cancellation and validation failure restore the exact origin; no consecutive duplicate route is added.
6. Open details, enter edit, save/cancel, and verify details plus collection state restore without duplicating the destination.
7. Open a root modal from a browsing page; verify dock exclusion, keyboard/back priority, dirty-form confirmation and return to the same route.
8. Force-stop/restart the app and confirm a fresh browsing session starts on Today. Verify no claim of process-death route restoration.

## Proposed architecture

Keep one persistent nested Navigator per major section in the IndexedStack. Treat bottom-navigation taps as selection only. Back pops the active section's route stack; it does not unwind prior section selections. Preserve each branch's route stack, scroll position and selected state while switching. Root-level modals remain on the root Navigator above the shell.

```mermaid
flowchart TD
  Android[Android system Back]
  Root[Root Navigator]
  Shell[Together shell / active destination]
  Tabs[IndexedStack — retained branches]
  Today[Today Navigator and stack]
  Calendar[Calendar Navigator and stack]
  Care[Care Navigator and stack]
  Insights[Insights Navigator and stack]
  Agenda[Agenda secondary child workflow]
  Profile[Profile root sheet]
  Planning[Planning Navigator — retained, not a dock tab]
  Modal[Root modal route]
  Android -->|modal first| Modal
  Android -->|otherwise| Shell
  Shell --> Tabs
  Tabs --> Today
  Tabs --> Calendar
  Tabs --> Care
  Tabs --> Insights
  Today -. child workflow .-> Agenda
  Calendar -. child workflow .-> Agenda
  Shell --> Profile
  Shell --> Planning
  Shell -->|Back at non-Today section root| Today
  Today -->|explicit Planning entry| Planning
  Agenda -->|explicit Planning entry| Planning
  Calendar -->|explicit Planning entry| Planning
```

### M1-approved navigation decisions

- Each major destination retains its own route stack; section switching changes selection only and never appends Back history.
- The four current dock destinations remain Today, Calendar, Care and Insights. Agenda stays secondary with its existing entry points and behavior; Profile stays a sheet.
- Back respects Android keyboard/input dismissal, dismisses eligible root modals, pops the active destination hierarchy, returns from any non-Today root to Today, and exits normally at Today root.
- Planning has one retained non-tab Navigator shared by all Planning entry points.
- Settings has one owner under Profile. Generic App Preferences and Settings & Privacy are consolidated; Appearance keeps its existing controller/storage source, Cycle settings remain owned by Cycle, and Working Hours belongs to Availability/Planning.

### Destination ownership target

- **Today:** root daily overview and contextual entry points.
- **Calendar:** month/year and date/event projections; Calendar-owned event/date sheets and daily view entry.
- **Care:** Care Overview, preferences, inventory, activities and Cycle subroutes (Cycle data remains inside Care ownership; do not make separate bottom destinations).
- **Profile:** remains the existing root sheet and is not a dock destination. Opening Message Treasury, Saved Ideas or Settings from Profile opens the appropriate full-page destination; Back returns to the Profile sheet, and dismissing Profile returns to the originating section and route. Reuse existing Navigator/modal ownership and add no Navigator without a demonstrated requirement.
- **Insights:** remains the fourth existing dock destination and retains its own section stack.
- **Agenda:** remains a secondary child workflow, opened from Today or Calendar. Today → Agenda → Back returns to Today; Calendar → Agenda → Back returns to Calendar. Agenda child pages pop to Agenda. It is not an independent section root or dock tab.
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

## Focused acceptance scenarios for M1 implementation

1. Switch through Today → Calendar → Care → Insights; section changes add no Android Back history, and each section's nested route/state is retained.
2. Push a secondary route inside Care; Back returns to Care Overview; Back at Care root returns to Today.
3. Open an existing Calendar selection, switch to Care, then return to Calendar; date, month/year mode, filter, scroll and route stack are preserved.
4. Open Agenda from Today and press Back; it returns to Today. Open Agenda from Calendar and press Back; it returns to Calendar. Push an Agenda child page and verify Back returns to Agenda.
5. Open Planning from Today, navigate within Planning, switch to another section and return; Planning route context is retained. Back pops Planning children and returns Planning root to Today.
6. Open Profile as a sheet, then open Message Treasury, Saved Ideas or Settings; each opens its full-page destination, Back returns to the Profile sheet, and dismissing Profile returns to the original section and route. Appearance continues using the existing controller/storage path.
7. Open/dismiss root modal from each destination; modal dismissal leaves active destination and stack unchanged.
8. Open Care Cycle details/settings and General Activity Library; each follows the documented feature owner and one Back returns to its parent.
9. Repeated section switching creates no route or Back history; tapping the active destination follows the existing no-op behavior.

M1 changed navigation ownership and shell behavior at the approved scope. The four-tab, secondary-Agenda, sheet-based-Profile scope is preserved. Focused shell, Agenda and accessibility tests passed (45); the full suite had 619 passes and two confirmed baseline failures recorded in `docs/product/BACKLOG.md`. Flutter analysis, format verification and diff checks passed. The visible API 36 emulator (`emulator-5554`) ran the current `dev.together.together` debug app at 16384-byte pages. Runtime verified all four tabs, Today-root navigation, Agenda from Today and Calendar (using only compile-time debug synthetic Calendar fixtures), Profile child return/dismissal, modal dismissal and retained Calendar state. Planning retention was verified with a synthetic widget-test route. Screenshots are in ignored local `artifacts/m1-runtime/`; managed logs showed no Flutter exceptions, overflows, duplicate GlobalKeys or navigation assertion errors. The managed session and visible emulator were left on normal Today with demo flags disabled. Production persistence remains closed.
