# D10 Acceptance Status

**Date:** 2026-12-24
**D10 milestone:** Established; in progress  
**Active package:** D10.7 — Integrated UX acceptance
**D10.1 status:** Accepted foundation at source/document and read-only emulator evidence boundary
**D10.2 status:** Owner accepted at checkpoint 7d1926a
**D10.3 status:** Owner accepted at checkpoint 7d1926a; no model selected
**D10.4 status:** Owner accepted at checkpoint 7d1926a; no design selected
**D10.5 status:** Owner-approved; DD-01–DD-13 and the UX constitution are normative
**D10.6.A status:** Implemented and focused/runtime verified
**D10.6.B status:** Implemented and focused/runtime verified
**D10.6.C status:** Implemented, focused-tested and runtime-verified at checkpoint `547997e`
**D10.6.D status:** Implemented; focused tests and root/secondary runtime paths pass; Cycle-record runtime states remain unverified
**D10.6.E status:** Implemented and focused-tested; grouped navigation and Settings entry observed at runtime; full path traversal is deferred to D10.7
**D10.6.F status:** Implemented, focused-tested and runtime-verified for Today → Agenda, Planning and Activity History/Insights navigation
**D10.6.G status:** Implemented, focused-tested and runtime-verified at focused boundary
**Baseline:** accepted D0–D9 checkpoint `6a9d69b`

## D10.1 criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| AC-001 Current screen/navigation inventory | **Pass** | `ux-audit.md` inventories permanent roots, secondary contexts, collections, editors/details, settings, shared surfaces and route entry paths from current app shell/source. |
| AC-002 Issue fields and confidence | **Pass** | Every issue includes affected screen, behavior, evidence, principle, scenario, severity, priority, proposed direction and confirmed/hypothesis status. |
| AC-003 App-wide patterns and strengths | **Pass** | Audit sections 3–4. |
| AC-004 Seven user scenarios | **Pass** | Audit section 5 maps each requested scenario to entry points and owner/next question. |
| AC-005 Runtime/visual evidence gaps | **Pass** | Audit section 8; screenshot and full TalkBack/performance review are unavailable/not performed. |
| AC-006 No app source or user-state change | **Pass** | Change set is documentation-only. Emulator inspection used package metadata/UI hierarchy only; no navigation tap or preference/permission action. |
| AC-007 D10.2–D10.7 unstarted and approval-gated | **Pass** | Milestone plan/status records future packages as not started; D10.5 explicit owner approval is required before D10.6. |

## Milestone package status

| Package | Status | Acceptance boundary |
|---|---|---|
| D10.1 UX audit | **Complete** | Read-only, evidence-based audit published; no design selected. |
| D10.2 Scenario-driven journeys | **Owner accepted at 7d1926a; supplemental Cycle journey added** | Original seven journeys preserved; J8 Cycle management adds the owner-requested optional and sensitive domain to the journey record. |
| D10.3 IA/navigation review | **Owner accepted at 7d1926a; backlog refined** | Cycle restored in candidate Care IA; Quick Actions alternatives and grouped Your Space/Settings candidates added. No final model selected. |
| D10.4 Design-system/interaction review | **Owner accepted at 7d1926a; concepts prepared** | New specific review concepts build on accepted rules; no final design selected. |
| D10.5 Concepts and owner approval | **Accepted** | Owner explicitly approved consolidated decisions DD-01–DD-13, constitution, and implementation sequence in current authorization. |
| D10.6.A Shell, navigation and Quick Actions | **Accepted at focused runtime boundary** | See criteria below; package source/test/runtime evidence recorded in progress and handover. |
| D10.6.B Shared design-system foundations | **Accepted at component/runtime boundary** | See criteria below; grouped-row app-wide adoption continues through dependent feature packages. |
| D10.6.C Calendar and unified Reminders | **Accepted at focused runtime boundary** | Compact Calendar settings and the shared read index preserve separate reminder owners; see C criteria below. Checkpoint `547997e`. |
| D10.6.D Care and Cycle | **Implemented, partially verified** | Care hub, dedicated Care Kit and Activity Library routes, and existing Cycle privacy/ownership paths are retained. The isolated runtime Cycle-record state sequence (empty/visible/concealed/deletion) remains outstanding under T047; do not claim package acceptance yet. |
| D10.6.E Your Space and Settings | **Implemented, focused/runtime boundary** | Grouped destination cards and the four Settings group labels are in source. 143 combined shell/Care tests passed; the live app showed grouped Your Space and allowed entry to Settings without changing preferences. Full runtime traversal remains for D10.7. |
| D10.6.F Today, Planning and Insights | **Pass, focused/runtime boundary** | Day-first Today order, focused Planning collection/empty state and summary-first Insights are implemented. Five focused suites pass 80 tests; analyzer is clean. Runtime verified Today → Agenda, Planning, Activity History and Insights with the dock only on roots. No synthetic data or preferences changed. |
| D10.6.G Remaining feature experience consistency | **Pass, focused/runtime boundary** | Existing feature patterns and canonical ownership were reviewed; inconsistent two-action editor footers now use one equal-width, large-text responsive shared component. |
| D10.7 Integrated acceptance | **In progress** | Full regression, analysis, formatting, build and integrated journey verification are underway. FLAG_SECURE limits screenshot-based visual acceptance. |

## D10.2 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| J2-AC-001 Seven scenarios covered | **Pass** | journeys.md contains intent/outcome, source-backed entry and route sequence, decisions/transitions, discovery/return, potential cost/terminology, strengths and target journey for J1–J7. |
| J2-AC-002 Evidence confidence is explicit | **Pass** | Source-confirmed facts are separated from hypotheses and unmeasured experience; D0–D9 evidence is reused without claiming new runtime acceptance. |
| J2-AC-003 Canonical ownership and constraints preserved | **Pass** | Journeys retain separate owners for occasions/plans, activity/action, reminder types and Availability; no automatic sending, inferred partner data or false action claim. |
| J2-AC-004 Proposed journeys are not treated as approved | **Pass** | Every target journey is clearly framed as a D10.5 proposal. |

## D10.3 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| IA-AC-001 Current and proposed maps | **Pass** | information-architecture.md records both with permanent roots, Planning and Your Space contexts, feature paths and canonical owners. |
| IA-AC-002 Dock and Quick Actions coverage | **Pass** | Source-derived current matrix and candidate matrix cover roots, secondary screens, modals, editors, settings, keyboard, Back and Android safe-area concerns. |
| IA-AC-003 Four navigation models compared | **Pass** | Persistent floating, top-level-only, context-dependent, and fixed/floating presentation options include discoverability, cost, screen use, continuity and accessibility tradeoffs. |
| IA-AC-004 Architecture and return implications | **Pass** | Navigator/state, Back, modal, keyboard, inset and owner impacts are stated. |
| IA-AC-005 No final model selected | **Pass** | A discussion recommendation is clearly labeled as a candidate; D10.5 owner decision remains required. |

## D10.4 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| DS-AC-001 Shared patterns defined | **Pass** | interaction-review.md sets proposed rules for all requested visual, form, modal, state, keyboard, accessibility and localization areas. |
| DS-AC-002 Root-caused register maps UX issues | **Pass** | DS-01–DS-09 map audit issues to proposed rules and affected journeys, with priority and evidence confidence. |
| DS-AC-003 Actionable owner concepts | **Pass** | Eight concrete concept briefs include alternatives and tradeoffs; all remain unselected. |
| DS-AC-004 Identity and established behavior preserved | **Pass** | Rules retain Together’s established visual identity, offline/privacy constraints, canonical ownership, accepted D0–D9 outcomes and security gates. |
| DS-AC-005 Visual limitations disclosed | **Pass** | No screenshot/pixel review was made while FLAG_SECURE remains enabled; design rules are proposals, not pixel-verified findings. |

## D10.5 preparation and owner decision criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| C5-AC-001 Concepts are ordered by owner priority | **Pass** | design-concepts.md covers shell/Quick Actions, shared hierarchy, Calendar/Care/Cycle, Your Space/Settings, then remaining feature journeys. |
| C5-AC-002 Cycle management is represented | **Pass** | J8, candidate Care IA, Cycle states, record/history/settings flow and independent deletion are documented without weakening consent or concealment. |
| C5-AC-003 Quick Actions has real alternatives | **Pass** | Four-action candidate and capture-first, broad-four, seven-grouped and contextual alternatives are compared; none is an approved inventory. |
| C5-AC-004 Your Space and Settings grouping is actionable | **Pass** | Two Your Space grouping concepts and the four requested Settings groups are sketched with all current features/controls accounted for. |
| C5-AC-005 Owner-approved decision register is normative | **Pass** | The owner explicitly approved DD-01–DD-13, the UX constitution, sequence and additional direct-open reminder rule; D10.6 implementation is authorized. |
| C5-AC-006 Additional observations are traceable | **Pass** | DS-10–DS-12 record Cycle placement, global Quick Actions scope and grouped Your Space/Settings as owner observations, separate from D10.1 findings. |

## D10.5 owner decision acceptance

The explicit authorization in the current owner request accepts the approved decision register and UX constitution as normative. DD-01 through DD-13 and the additional direct-open rule for Quick Actions → Create reminder take precedence over older candidate concepts. This acceptance does not waive later visual review or any D0–D9 security/persistence boundary.

## D10.6.A acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| A-AC-001 Dock and global FAB visible only at four root destinations | **Pass** | Focused shell suite verifies route entry/back visibility; live emulator hierarchy showed Today/Calendar/Care/Insights and Quick actions at root, with the dock absent on Care Activity Library. |
| A-AC-002 Floating dock has reserved safe-area layout; hidden pages do not retain dock padding | **Pass, focused** | Shell Scaffold reserves bottomNavigationBar space; affected secondary page insets were changed to safe-area + 24 dp. Live hierarchy bounds place dock above Android system navigation. Full-screen pixel review is unavailable under FLAG_SECURE. |
| A-AC-003 Exactly four global actions; reminder opens canonical general editor | **Pass** | Widget suite checks four rows and removed shortcuts; live tap opened General reminder editor and disclosed it would not send automatically. Cancelled with Android Back; no record created. |
| A-AC-004 Removed global shortcuts remain locally reachable | **Pass** | App-shell tests tap local Add message, Add idea and Add occasion paths. |
| A-AC-005 Modal, Back, root state and origin behavior | **Pass, focused** | App-shell tests cover modal occlusion, editor save/cancel, secondary Back and origin return; live Back returned from Activity Library to Care root. |
| A-AC-006 Keyboard hides global navigation and focused controls remain usable | **Pass, focused** | On the emulator the reminder name field opened Android IME (`mInputShown=true`); the root modal resized above it and accessibility hierarchy contained no dock/FAB destinations. Android Back dismissed keyboard/editor and restored Care root/dock. |

## D10.6.B acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| B-AC-001 Common grouped navigation/settings/control/status/destructive rows exist and share spacing and semantics | **Pass, component** | `TogetherGroupedSection`, `TogetherGroupedListCard` and `TogetherGroupedRow` expose typed row variants; automated tests cover enabled/disabled actions, status content, dividers and 48 dp hit targets. Screen adoption occurs in D10.6.C–G. |
| B-AC-002 Shared collections, empty states, local creation and status use existing token-aware primitives | **Pass, retained** | Existing `TogetherCard`, `TogetherEmptyState`, `TogetherSectionHeader` and `TogetherAddButton` remain canonical. No screen-local replacement or dependency was added. |
| B-AC-003 Shared editor footer adapts to narrow width and large text | **Pass, component/runtime** | Saved Ideas uses `TogetherEditorActionFooter`; widget regression verifies action order, touch size, wrap and callbacks at 280 dp/2× text. Installed-app Add idea showed Cancel/Save; Cancel returned to the empty collection with no write. |
| B-AC-004 Short sheet content uses a shared keyboard-aware, root-modal presentation | **Pass, focused runtime** | Quick Actions now uses `TogetherSheetFrame`; existing root modal helper remains in use. Widget tests exercise viewInsets; installed emulator confirmed the frame and four actions after hot reload. |
| B-AC-005 Theme, semantics, RTL and scaling remain supported | **Pass, component** | Tests cover light/dark, RTL, 2× text, selected/disabled semantics and no layout exceptions. Full screen pixel inspection remains unavailable under FLAG_SECURE. |

## D10.6.C acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| C-AC-001 Calendar controls use one compact Month/Year selector and a secondary settings action | **Pass, focused/runtime** | Focused Calendar regression tests pass. Installed app hierarchy shows the compact Month/Year control and a Calendar settings action; settings exposes date-system choice and existing source management. Gregorian/Jalali mapping tests pass, preserving the selected canonical day. |
| C-AC-002 General and message-linked reminders are discoverable from one privacy-safe index while retaining their canonical owners | **Pass, focused/runtime** | RemindersPage reads general definitions and MessageReminder records through their separate providers with All/General/Messages filters. Message rows show no authored title/body/note and identify Message Treasury as owner. Focused test and live Messages-filter empty state verify projection behavior. |
| C-AC-003 Reminder status and timing are truthful and deterministic | **Pass, focused** | Explicit dates show configured local date/time; relative dates resolve only through the canonical occasion; missing occasions show “Timing unavailable.” Message rows state delivery is not scheduled. Stable ID tie-break and existing D5 lifecycle evidence are reused. |
| C-AC-004 Owner workflows and navigation remain intact | **Pass, focused/runtime** | General editor/actions are unchanged. Message-linked rows open Message Treasury with the canonical authored message details selected. Calendar → Reminders hides root dock/FAB and Android Back returns to Calendar with them restored. |
| C-AC-005 No duplicate repository, message content or delivery behavior is introduced | **Pass, source review** | No merged repository or occurrence-writing code was added. Index is read-only and has no notification scheduler calls. Production persistence and normal delivery gates remain closed. |
| C-AC-006 Focused regressions and scoped analysis pass | **Pass** | Reminders, shell, Calendar regression, Gregorian/Jalali and source navigator suites passed; `flutter analyze` passed. Existing focused tests cover Calendar scaling and source navigation. |

## D10.6.D acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| D-AC-001 Care is a hub with dedicated Care Kit and Activity Library destinations | **Pass, focused/runtime** | Segmented page navigation was removed. Focused Care suites passed 117 tests. On the existing emulator, Care → Care Kit and Care → Activity Library opened full pages with Back headers and no global dock; Back returned to Care. |
| D-AC-002 Contextual preferences, reminders, About her and Cycle remain discoverable through their canonical owners | **Pass, focused** | Care hub provides grouped rows for Contextual preferences, reminders and About her where their existing callbacks are available. Contextual preferences route into the canonical Activity Library and existing detail behavior. Existing Cycle overview/details/settings routes and tests remain unchanged. |
| D-AC-003 Cycle consent, concealment, retention and deletion semantics are preserved | **Pass, source and existing tests reused** | No Cycle command, state model, retention or deletion implementation changed. Previously accepted Cycle state/privacy tests were retained; this package did not repeat them. |
| D-AC-004 Integrated runtime Cycle states | **Unverified** | Disabled overview was observed. No isolated installed-session fixture was used to exercise Cycle empty/visible/concealed/history/deletion states at runtime; T047 remains open. |
| D-AC-005 Care focused suites and analysis pass | **Pass** | 117 focused Care Overview, Activity Library and Care Kit tests passed. Scoped analysis had one test-helper parameter issue, corrected; final analysis result is recorded in the package checkpoint. |

## D10.6.E acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| E-AC-001 Seven Your Space destinations are preserved and grouped | **Pass, focused** | About her, shared library (Message Treasury, Saved Ideas, Activity Library), Time and History (Availability, Activity History), and Settings are represented by grouped rows with the existing callbacks/owners. Existing app-shell tests cover each collection route and origin return. |
| E-AC-002 Settings organization uses the four approved groups and retains existing controls | **Implemented, source/test** | Personalization, Privacy & security, Notifications & calendar, and Data & information headings are present. Appearance, app lock and timeout, Lock now, notification permission, Calendar and Data management callbacks remain on existing owners. No privacy toggle or gate behavior changed. |
| E-AC-003 Focused integrated regression passes | **Pass** | Combined shell/Care suite passed 143 tests; scoped analyzer and formatting checks are clean. |
| E-AC-004 Installed app grouping and Back/return behavior | **Partial runtime** | The existing emulator showed grouped Your Space rows and entered Settings; no settings/permission value was changed. Full traversal of each destination/control and return state remains for D10.7. |

## D10.6.F acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| F-AC-001 Today presents the selected day’s actual Agenda before suggestions, then Looking ahead, Plans and recent actions | **Pass, focused/runtime** | Today now has one canonical schedule section directly after its date heading; duplicate schedule and repeated empty-attention copy were removed. Focused test checks section order from the widget tree and synthetic Agenda projection. ADB accessibility hierarchy showed the same order and the dock below scroll content. |
| F-AC-002 Today completion/suggestions remain separate from logged actions | **Pass, regression** | Existing regression verifies marking a suggestion complete creates no Recorded Action. It passed with the updated layout. No completion or action semantics changed. |
| F-AC-003 Planning uses a focused collection and keeps local creation within the collection | **Pass, focused/runtime** | Removed the large generic introduction card and redundant subtitle. The collection keeps canonical search/filter/sort and empty-state creation; populated collections get one compact local New plan action. Existing plan creation, filters, date, progress and cancel suites pass. Emulator entry/back showed Planning without the root dock and the concise empty state. |
| F-AC-004 Insights is summary-first and retains truthful metrics and secondary destinations | **Pass, focused/runtime** | Removed the duplicate tagline above the “Your thoughtfulness” summary. Period controls, calculations, unavailable/zero distinction, Goals, Activity History and Reports remain. Focused Insights tests pass; emulator showed period controls then summary and navigated to Activity History. |
| F-AC-005 Focused suite, analysis, formatting and diff checks | **Pass** | Today demo/integrity, Today suggestions, Planning overview, app shell and Insights suites passed **80 tests, 0 failures**; flutter analyze reported no issues; changed Dart files formatted and git diff --check passed. |
| F-AC-006 Installed integrated paths | **Pass, synthetic/empty runtime** | On existing emulator-5554, actual Today → Agenda → Back, Today → Planning → Back, Today → Activity History and dock → Insights transitions were exercised through taps/Android Back and accessibility hierarchy. Secondary destinations had Back and no dock; root destinations restored the dock. No records, settings or permissions were changed. |

## D10.6.G acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| G-AC-001 Remaining feature surfaces retain approved page/collection/workspace patterns and canonical owners | **Pass, source review** | Reviewed the approved screen inventory against feature sources and D0–D9 acceptance records. Existing routes and canonical owners remain; no new navigation, repository or user capability was needed. |
| G-AC-002 Equivalent two-action editors use one shared, consistent footer | **Pass** | Simple Plan, Special Plan, Care Activity and MessageReminder editors use `TogetherEditorActionFooter`. Labels, save/cancel callbacks, dirty confirmation and validation behavior remain owner-local. |
| G-AC-003 Footer presentation preserves equal actions at normal scale and reflows at large text/narrow width | **Pass, focused** | Grouped-list widget tests assert equal-width/touch-target actions at normal scale and stacked, reachable controls at 2× text. Care, planning and reminder focused suites cover form operation. |
| G-AC-004 Empty, populated, validation, cancellation and keyboard states remain intact | **Pass, focused/retained** | Planning and Care suites verify populated/empty, validation and dirty-cancel behavior; reminder tests retain message ownership/editor entry. Shared action footer keyboard placement remains covered by the Care form regression. |
| G-AC-005 Representative installed workflow opens the revised editor and returns without writing | **Pass, runtime** | Existing emulator: Today → Your plans → New plan → Simple plan opened the real editor, showed Cancel/Save, and Cancel returned to the unchanged Planning empty state (0 plans). No record or preference changed. Screenshot/pixel review remains blocked by FLAG_SECURE and requires owner visual review under D10.7. |

## D10.7 integrated UX acceptance status

| Criterion group | Status | Evidence / limitation |
|---|---|---|
| Full Flutter regression, repository formatting and analysis | **Pending** | Final suite and static checks have not yet completed. |
| Debug and release-mode APK builds | **Pending** | D10.7 normal builds remain to run. |
| Integrated journeys, states and accessibility | **In progress** | D10.6 runtime evidence is reused; D10.7 must close remaining root/secondary journeys and classify unavailable runtime states. |
| Full visual acceptance in light/dark and screenshots | **Blocked without owner visual review** | FLAG_SECURE remains enabled. No screenshot workaround is permitted; passing widget tests do not substitute for visual review. |

## Preserved status

- D0–D9 remain accepted at the recorded boundaries. The D9 matrix and checkpoint are unchanged.
- Production persistence and normal notification delivery remain gated; this audit does not affect their status.
- SEC-008, system-backup, holiday licensing, physical-device and release requirements remain outstanding/deferred as recorded in their authoritative documents.
- D10.6.A–C include approved application changes using session/synthetic data only. The existing app was updated through the managed development session without clearing data; no owner setting, permission or security control changed. `FLAG_SECURE` remains enabled. Full screenshot-based visual acceptance is still unavailable.
