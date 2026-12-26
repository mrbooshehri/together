# Tasks: D10 — Product Experience & Design System Coherence

## D10.1 — Comprehensive product UX audit (active bounded deliverable)

- [x] T001 Review current D0–D9 governance, roadmap, acceptance records and approved design references in `docs/product/`, `docs/design/`, `docs/architecture/` and `docs/development/`.
- [x] T002 Inventory current normal shell routes, secondary destinations, collections, editors, detail sheets, dialogs and shared UI surfaces from `apps/mobile/lib/app/` and `apps/mobile/lib/features/`.
- [x] T003 Produce `ux-audit.md` with source-backed issues and all required evidence, severity, priority, scenario, direction and confidence fields.
- [x] T004 Map all seven owner-specified user scenarios to current entry paths and canonical owners in `ux-audit.md`.
- [x] T005 Record app-wide patterns, preserved design-system strengths, owner decisions and runtime/visual coverage gaps in `ux-audit.md`.
- [x] T006 Inspect the current installed app/package/emulator hierarchy read-only and preserve `FLAG_SECURE`, application data and owner settings.
- [x] T007 Validate the D10.1 scope and acceptance record in `acceptance-status.md`; confirm no app source or personal data changed.
- [x] T008 Update the D10 milestone roadmap, development plan, progress and handover entries and commit/push the D10.1 audit.

## D10.2 — Scenario-driven user journey analysis

- [x] T009 Document current and target journeys for all seven scenarios, including intent, transitions, decisions, return behavior, terminology and preserved strengths in journeys.md.
- [x] T010 Separate source facts, accepted evidence, experience hypotheses and missing user-research evidence in journeys.md.
- [x] T011 Trace scenario journeys to canonical data owners and protected behavior in journeys.md.
- [x] T012 Record D10.2 criteria and package status in acceptance-status.md.

## D10.3 — Information architecture and navigation review

- [x] T013 Produce current and candidate IA maps and explain the relation between permanent destinations, Planning and Your Space in information-architecture.md.
- [x] T014 Compare the four requested navigation models across discoverability, interaction cost, screen use, continuity and accessibility in information-architecture.md.
- [x] T015 Record current and proposed dock/Quick Actions visibility matrices across all screen categories, including keyboard, modal, Back and safe-area behavior in information-architecture.md.
- [x] T016 Trace route/return architecture, feature entry points and canonical-owner boundaries in information-architecture.md.
- [x] T017 Record D10.3 criteria and preserve D10.5 as the explicit model approval gate in acceptance-status.md.

## D10.4 — Design system and interaction consistency review

- [x] T018 Define proposed coherent rules for hierarchy, density, controls, actions, forms, overlays, states, keyboard, color, accessibility, responsiveness and localization in interaction-review.md.
- [x] T019 Map UX-001 through UX-011 to proposed root-cause rules, journey effects, priority and evidence confidence in interaction-review.md.
- [x] T020 Prepare concrete D10.5 design concept briefs with alternatives and tradeoffs in interaction-review.md.
- [x] T021 Record D10.4 criteria, no-selection boundary and visual coverage limitations in acceptance-status.md.
- [x] T022 Update D10 roadmap and development records and validate documentation-only scope for this analysis checkpoint.

## D10.5 — Owner-approved decisions

- [x] T023 Restore optional Cycle management as a supplemental journey, candidate Care information-architecture subtree, and privacy-preserving state/record/settings flow in journeys.md and information-architecture.md.
- [x] T024 Compare the owner-proposed four-action global Quick Actions candidate with alternative inventories and destination-local replacements in information-architecture.md and design-concepts.md.
- [x] T025 Prepare grouped Your Space and Settings concepts that preserve all destinations, controls and disclosures in information-architecture.md and design-concepts.md.
- [x] T026 Prepare concrete visual sketches and interaction flows in the owner-prioritized sequence in design-concepts.md.
- [x] T027 Update Spec Kit status and roadmap/progress/handover records; preserve D0–D9 and all owner/security boundaries.

## D10.6.A — Global shell, navigation and Quick Actions

- [x] T028 [A] Implement roots-only dock/FAB visibility using route-root state for all four permanent destinations in apps/mobile/lib/app/app_shell.dart.
- [x] T029 [A] Reserve safe-area-aware layout space for the floating dock and remove dock overlap/insets from secondary routes in apps/mobile/lib/app/app_shell.dart and affected page constructors.
- [x] T030 [A] Reduce QuickActionsSheet to the four approved actions and directly invoke the existing general reminder editor in apps/mobile/lib/app/app_shell.dart and apps/mobile/lib/features/scheduling/reminders_page.dart.
- [x] T031 [A] Preserve local Write message, Save idea and Add occasion actions in Message Treasury, Saved Ideas and Occasions pages.
- [x] T032 [A] Add focused shell/widget regressions for root vs secondary visibility, four-action inventory, direct reminder editor, modal/keyboard blocking, origin save/cancel and local shortcut reachability in apps/mobile/test/shell/.
- [x] T033 [A] Verify actual root taps, secondary entry, Back, Android Back, cancellation, modal blocking, root state restoration, keyboard behavior and content reachability; record package acceptance.

## D10.6.B — Shared design-system foundations (depends on A)

- [x] T034 [B] Implement reusable grouped-list cards, destination/settings/status/control/destructive rows and section/divider patterns in apps/mobile/lib/design_system/; retain existing shared context-header patterns.
- [x] T035 [B] Reuse existing collection/empty/unavailable and local-add components; add reusable responsive editor action footer and keyboard-aware TogetherSheetFrame in apps/mobile/lib/design_system/.
- [x] T036 [B] Add focused component tests for live theme mode, semantics, selected/disabled states, narrow widths, large text, RTL, keyboard and modal behavior in apps/mobile/test/design_system/.
- [x] T037 [B] Verify shared sheet pattern on the installed app and record acceptance evidence.

## D10.6.C — Calendar and unified Reminders (depends on A–B)

- [x] T038 [C] Replace Calendar’s stacked controls with compact Month/Year and lower-emphasis settings while retaining date-system/source owners and selected-date mapping in apps/mobile/lib/features/calendar/.
- [x] T039 [C] Add a canonical-owner unified reminder projection for general and message-linked records without a merged repository or duplicated content in apps/mobile/lib/features/scheduling/.
- [x] T040 [C] Implement All/General/Messages filters, reminder types, owner-specific message routes, deterministic timing display and truthful delivery status in apps/mobile/lib/features/scheduling/reminders_page.dart.
- [x] T041 [C] Preserve general editor and message-owner workflows; reuse accepted D5 lifecycle evidence and add privacy/timing/owner-route projection regressions in apps/mobile/test/features/reminders_page_test.dart.
- [x] T042 [C] Verify Calendar settings, root-only navigation, Android Back and reminder projection using focused tests and the installed app; record evidence in acceptance-status.md.

## D10.6.D — Care and Cycle (depends on A–B)

- [x] T043 [D] Replace Care’s segmented page-navigation mismatch with a unified hub and dedicated contextual feature destinations in apps/mobile/lib/features/care/ and app navigation.
- [x] T044 [D] Preserve canonical shared Activity Library and existing Care Kit/preferences/reminder paths while adding local creation/access affordances where required.
- [x] T045 [D] Integrate the optional Cycle overview/details/history/settings states without exposing concealed content or changing consent/retention/deletion in apps/mobile/lib/features/care/; existing Cycle page owners and accepted state/privacy tests are reused unchanged.
- [x] T046 [D] Add focused Care navigation and Cycle state/privacy regressions in apps/mobile/test/features/care/.
- [ ] T047 [D] Verify disabled, empty, visible, concealed and deletion synthetic journeys at runtime. Root disabled state and Care Kit/Activity Library entry/back are verified; cycle-record runtime states remain unverified because no isolated runtime fixture workflow was available in the gated installed session. Existing accepted Cycle state/privacy tests remain passing.

## D10.6.E — Your Space and Settings (depends on A–B)

- [x] T048 [E] Implement approved grouped Your Space cards for all seven destinations with accessible rows and preserved return state in apps/mobile/lib/features/space/.
- [x] T049 [E] Group Settings under the four approved categories, retaining all direct controls, native permission flows and gate disclosures in apps/mobile/lib/features/space/.
- [x] T050 [E] Add focused grouping/navigation/control regressions in apps/mobile/test/features/space/; existing app-shell and destination suites remain canonical.
- [ ] T051 [E] Verify every destination/control path and Back state on the existing app. Grouped Your Space navigation and Settings entry were observed; complete integrated per-destination/control runtime traversal during D10.7.

## D10.6.F — Today, Planning and Insights (depends on A–B)

- [x] T052 [F] Apply day-first hierarchy to Today without changing canonical Agenda, suggestions or Recorded Action semantics in apps/mobile/lib/features/today/.
- [x] T053 [F] Apply focused collection/workspace patterns to Planning while preserving canonical task/progress/budget and origin-aware save/cancel behavior in apps/mobile/lib/features/scheduling/.
- [x] T054 [F] Apply summary-first hierarchy to Insights while preserving calculations, periods, goals, history and reports in apps/mobile/lib/features/insights/.
- [x] T055 [F] Add focused tests for projections, empty states, correction/deletion consistency and action truthfulness in apps/mobile/test/features/.
- [x] T056 [F] Verify Today → Agenda/Planning → action history/Insights workflows in the installed app.

## D10.6.G — Remaining feature experience consistency (depends on B–F)

- [x] T057 [G] Review the remaining approved screen inventory against existing page/collection/workspace patterns and canonical owners; apply one shared footer correction to equivalent two-action editors.
- [x] T058 [G] Review empty/gated/concealed states, confirmations, keyboard handling and dirty cancellation against the UX constitution; retain their existing owner flows and tests.
- [x] T059 [G] Add focused regression coverage for shared editor footer geometry and run affected Planning, Care, MessageReminder and component suites without weakening assertions.
- [x] T060 [G] Verify the real Planning → Simple Plan editor and cancel return on the installed emulator; record remaining Cycle runtime and full visual/accessibility coverage for D10.7.

## D10.7 — Integrated UX acceptance (depends on A–G)

- [x] T061 [7] Run the complete Flutter suite, analyze, maintained-source Dart format check and diff checks; classify the six first-run stale test-fixture failures. The rerun passed 927/927. Record the one generated icon-source formatting exception without reformatting its 41k-line generated output.
- [x] T062 [7] Build normal Together debug and release-mode APKs with `--flavor together`, preserving the existing development signing policy. Both builds passed; no registrant source/classpath bypass was used.
- [ ] T063 [7] Complete the integrated journey crosswalk and verify available routes with accepted evidence. Runtime Cycle consent/record/concealment/history/deletion states remain unverified to preserve the existing Cycle setting.
- [ ] T064 [7] Verify light/dark, overlays, compact widths, large text, keyboard, semantics and RTL with tests/runtime evidence. Full pixel review and manual TalkBack traversal remain unverified; `FLAG_SECURE` is preserved.
- [x] T065 [7] Complete DD-01–DD-13, UX-001–UX-011 and DS-01–DS-12 evidence traceability and classify accepted, implemented/unverified, missing, gated and deferred scope; stop before security activation or public release.

## D10.6.H — Modal Experience Review and Consolidation (supplemental)

- [x] T066 [H1] Read-only scan all modal route APIs and feature call sites, assign stable surface IDs, record purpose, owner, presentation, body/action/state traits and source evidence in `modal-review.md`.
- [x] T067 [H1] Compare common sheet, picker, dialog, editor/detail and high-consequence patterns; distinguish confirmed source differences from unverified visual hypotheses and retain accepted D10.6.B/G patterns.
- [x] T068 [H1] Produce safe synthetic host-widget captures for representative shared modal families, provide the source-derived comparison board, classify historical references, and disclose host-font and installed-pixel limitations.
- [x] T069 [H1] Propose reusable modal families and alternatives; provide a per-surface disposition and list owner decisions without selecting/implementing any pattern.
- [x] T070 [H1] Update feature 014 and development records, verify documentation-only diff and preserve D10.7 unresolved Cycle/TalkBack/visual requirements.
- [x] T071 [H2] Reuse the accepted H1 synthetic comparison board plus the owner's detailed six-family visual/interaction contract; no duplicate concept board was needed or created.
- [x] T072 [H2] Record the owner's selection of the six modal families and H-M15 as a root-centered confirmation dialog before source changes.
- [x] T073 [H2] Specify bounded H3 implementation tasks, component contracts and acceptance tests; do not broaden D10.6.H into unapproved product redesign.
- [x] T074 [H3] Implement shared root dialog/confirmation and animation-aware modal routes; migrate equivalent delete/discard confirmations and date/time pickers while preserving owner-specific consequences, typed results, staged selection, and accepted D10.6.A–G.
- [x] T075 [H3] Add focused modal/confirmation and migrated-workflow regression coverage, run full suite, analysis, formatting and debug build; attempt safe managed-app hot reload and report unavailable direct UI/pixel verification without bypassing FLAG_SECURE.

## D10.6.H3 implementation completion

- [x] T136 [H3] Add one shared root-centered confirmation surface and typed safe/confirm result helper with semantic ordinary/destructive actions and reduced-motion handling.
- [x] T137 [H3] Route date, time, date-range and time-interval pickers through the shared root-sheet helper without changing selection semantics.
- [x] T138 [H3] Migrate routine delete and genuinely dirty discard confirmations; preserve high-consequence restore, Cycle and security explanations and non-confirmation multi-outcome workflows.
- [x] T139 [H3] Reuse shared editor action footers in equivalent short occasion, reminder and Planning form editors while preserving validation/draft contracts.
- [x] T140 [H3] Add single-container, action order, result, compact 2× text and responsive confirmation regression tests; update migrated-flow tests to the approved typed picker and confirmation semantics.
- [x] T141 [H3] Run complete Flutter regression, analysis, maintained-source formatting, diff checks and normal debug build; record precise results and runtime/visual limits.
- [x] T142 [H3] Add explicit H-M01–H-M42 dispositions and update design-system, acceptance and development handover records; stop with D10.7 open.

## D10.6.H3 focused corrections — Calendar current-date lifecycle and Schedule

- [x] T143 [H3] Remove the duplicate Schedule “Add an occasion” entry and selected-date section; retain one Occasions destination that carries the Calendar-selected date to the canonical Occasions creation workflow.
- [x] T144 [H3] Pass the application clock into Agenda so Calendar and Agenda use the same injected local-day source while preserving historical selection and return context.
- [x] T145 [H3] Replace Calendar's cached current day with an initialized active-calendar period and refresh current-day state at local midnight, application resume and widget updates; preserve deliberate historical selection and synchronize Today navigation.
- [x] T146 [H3] Compare Month and Year current-period state through the active Gregorian/Jalali calendar system; add controlled-clock rollover, Today, resume, Jalali-boundary and shell date-prefill regressions.
- [x] T147 [H3] Complete full Flutter suite, analysis, maintained-source format, `git diff --check`, normal debug build, managed-app reload/runtime-error inspection and record installed-app interaction evidence and remaining limits.

## Explicit stop point

D10.2–D10.4 are owner-accepted at checkpoint 7d1926a. D10.5 is owner-approved. D10.6.A–G are complete, and the owner accepts the latest I5.G visual refinements. D10.6.H H1 is accepted; H2 is owner-approved and H3 implementation/focused verification is complete. D10.7 remains open for Cycle runtime states, manual TalkBack and integrated owner visual review. Do not activate production gates or release.

## D10.6.I — Product capability inventory and owner feedback

- [x] T076 [I1] Reconcile current app-shell routes, feature sources, canonical session/repository owners, accepted specifications and existing tests into stable capability inventory CAP-001–CAP-048 in `product-capability-inventory.md`.
- [x] T077 [I1] Register UX-R01–UX-R20 individually, separating owner observations from source-confirmed facts, hypotheses and decisions.
- [x] T078 [I1] Record product organization issues and prioritized owner decision backlog without selecting final navigation architecture or removing routes.
- [x] T079 [I1] Record the proposed I1–I5, H2–H3, D10.7 and D11 sequence; keep D11 proposal-only and retain D10.7 gaps.
- [x] T080 [I1] Update feature 014 and development records; verify documentation-only scope and stop before I2/H2/D10.7/D11.
- [ ] T081 [I2] After owner review, prepare feature-grouping and navigation concepts against I1 capability/scenario evidence; no implementation until an approved concept has a bounded implementation specification.
- [ ] T082 [I3] Define shared visual and interaction decisions after I2 owner direction.
- [ ] T083 [I4] Resolve global calendar and date experience semantics after required owner decisions.
- [ ] T084 [I5] Implement only individually approved product-wide corrections with focused runtime acceptance.
- [ ] T085 [H2–H3] Obtain explicit modal concept decisions and implement only approved, bounded refinements.
- [ ] T086 [7] Finish D10.7 only when existing visual-owner, TalkBack and Cycle-runtime acceptance evidence is available; preserve the open requirements meanwhile.
- [ ] T087 [D11 proposal] Obtain separate owner authorization for future Reports and Reflection discovery before creating implementation tasks.

## D10.6.I1 stop point

I1 was limited to current-source inventory and registering owner observations. The owner accepted it at the documentation/source-review boundary, authorizing this I2 analysis only. No application source, emulator, app data, preferences, permissions, accepted feature evidence or security gate was modified.

## D10.6.I2 — Product ecosystem and information architecture concepts

- [x] T088 [I2] Compare Concepts A (four accepted roots + strengthened Planning), B (Today/Plan/Care/Reflect) and C (five roots) with realistic floating dock/FAB sketches and screen-space/context behavior in `ecosystem-concepts.md`.
- [x] T089 [I2] Map CAP-001–CAP-048 to proposed primary and contextual destinations across the three concepts, retaining the canonical owner for each capability.
- [x] T090 [I2] Walk J1–J8 through every concept and compare discovery, route transitions, potential confusion/cost, return behavior and sensitive-content boundaries.
- [x] T091 [I2] Compare informative Care hub, consistent tabbed Care workspace and hybrid alternatives, including Cycle disabled, enabled/empty, enabled/populated and concealed synthetic states.
- [x] T092 [I2] Record Planning/Goals, Calendar/Occasions/Reminders/Availability, Your Space/libraries, Insights/history/reports and settings placement alternatives; preserve established global date, Cycle Settings, Agenda Today-button and dock directions.
- [x] T093 [I2] Prepare prioritized owner design decision register and recommendation with concrete tradeoffs; do not select an architecture or begin source work.
- [x] T094 [I2] Update Spec Kit and development records; validate documentation-only scope and stop before I3–I5, H2–H3, D10.7 and D11.
- [ ] T095 [I3] Define shared visual and interaction decisions after owner direction on this architecture board.
- [ ] T096 [I4] Specify global calendar/date presentation details without modifying stored dates, recurrence anchors or scheduled occurrences.
- [ ] T097 [I5] Implement only approved bounded product-wide corrections with focused runtime acceptance.

## D10.6.I2 stop point

At the original I2 boundary, A/B/C and Care concepts were unselected. The owner subsequently selected Concept C, Care Concept B and the I2–I4 design contract in the current request. I5 is authorized; H2–H3 and D10.7 remain pending; D11 remains proposal-only.

## D10.6.I2–I4 owner approval update

The owner approved Concept C (Today, Calendar, Plans, Care, Insights), the complete shared interaction/date contract and the phased I5.A–G sequence. This decision supersedes conflicting D10.5 four-root/FAB/Care-hub decisions. I5 source implementation is authorized only within the package boundaries below. Preserve original package evidence as historical and record regressions against the latest contract.

## D10.6.I5 — phased approved implementation

- [x] T098 [I5.A] Remove global FAB/Quick Actions while preserving Log action, general reminder creation, Plan a moment and Remember something through contextual canonical workflows.
- [x] T099 [I5.A] Add Plans as fifth independent root and implement genuine five-slot floating dock with non-opaque background, accessible full labels, safe scroll clearance, keyboard/secondary hiding and restored root state.
- [x] T100 [I5.A] Add app-shell regression for five destinations, tap navigation, retained date/filter/scroll state, Back, creation reachability, 320–600dp and large text.
- [x] T101 [I5.B] Implement true Plans/Goals in-place tabs using existing Planning and Personal Goal owners; preserve goal lifecycle, plan workspace actions and derived Insights progress.
- [x] T102 [I5.B] Implement true Care Overview/Care Kit/Activities tabs with actual collections and existing actions; retain one Activity Library owner and contextual preference flows.
- [x] T103 [I5.B] Add direct Settings access to the existing Cycle settings owner; verify synthetic privacy states and retain local Care entry.
- [x] T104 [I5.C] Add visible Calendar Schedule route and grouped Occasions/Reminders, Availability/sources workspace; preserve date context, Back and read-only external events.
- [x] T105 [I5.C] Implement recessed shared period capsule and selected-date creation; improve Agenda date-cell spacing and conditional Today button.
- [x] T106 [I5.D] Implement approved Your Space group labels and compact Settings index with dedicated focused settings pages and all existing controls/disclosures.
- [x] T107 [I5.E] Reuse the existing `together.calendar.dateSystem` preference through Settings → Calendar and apply it to user-facing date projections, date pickers, Agenda, Cycle and Insights without creating another preference owner.
- [x] T108 [I5.E] Verify Jalali date-entry conversion and selected-calendar month/year boundaries; retain canonical civil dates/instants, recurrence anchors and scheduled occurrences. Existing recurrence/scheduler evidence is reused because display conversion has no write path to those owners.
- [x] T109 [I5.F] Apply shared typography/spacing, dark icon contrast, subtle grouped separators, meaningful count, destination-action and title/action layout rules across affected screens.
- [x] T110 [I5.F] Provide Insights consistency-calendar month navigation using the selected calendar period without a redundant navigator or Reports redesign.
- [x] T111 [I5.F] Trace UX-R01–UX-R19 to correction/retained behavior and explicit evidence; keep UX-R20 proposal-only.
- [x] T112 [I5.G] Run the complete test suite, Flutter analysis, maintained-source format check and normal debug APK build; verify changed routes on the existing emulator through the managed session.
- [x] T113 [I5.G] Produce and inspect a dedicated source-derived light/dark UX-R10 comparison; verify responsive widths and large text in the host suite; preserve `FLAG_SECURE` and label evidence accurately.
- [x] T114 [I5.G] Update acceptance, design system, roadmap, progress and handover; perform a bounded source/test/diff review and prepare the package checkpoint. Stop before H2–H3, D10.7 closeout, D11 or production activation.

## D10.6.I5.G owner review boundary

- [x] T119 [I5.G] Obtain owner visual acceptance of the supplied UX-R10 light/dark comparison. The owner accepted this capsule after inspecting the installed Together app; no screenshot bypass was used.

## D10.6.I5.G — owner visual correction follow-up

- [x] T120 [I5.G] Preserve the owner-accepted UX-R10 recessed Calendar capsule and register this as a bounded correction pass against the existing approved decisions.
- [x] T121 [I5.G] Restore a rounded floating five-destination dock with exact semantic light/dark tokens, no global FAB or opaque full-width panel, and retain reserved content clearance.
- [x] T122 [I5.G] Replace Plans/Goals and Care tabs with the shared rounded TogetherSegmentedControl; keep in-place selection and workspace state.
- [x] T123 [I5.G] Apply the shared A/C adaptive action header to Calendar Schedule, Today section actions and representative populated collections; use one Care Kit empty-state action.
- [x] T124 [I5.G] Apply exact grouped Settings categories, divider-free row spacing, selectable Appearance rows, semantic theme-aware icons, meaningful-count policy and visible destination affordance.
- [x] T125 [I5.G] Add focused responsive, semantic, token and synthetic host-render regression coverage; keep host golden/font limitations distinct from app pixels.
- [x] T126 [I5.G] Complete full Flutter suite, analysis, maintained-source format check, debug build, safe installed-app runtime verification and handover updates, including keyboard-visible Occasion and Reminder interaction.
- [ ] T127 [I5.G] Obtain owner visual review of all corrected surfaces. Do not equate host renders, tests or UI hierarchy with visual acceptance.

## D10.6.I5.G — focused corrections from dbfd8db

- [x] T128 [I5.G] Remove unintended embedded Care horizontal padding and verify adjacent Care/Planning card boundaries against the shared 24 dp page gutter.
- [x] T129 [I5.G] Use measured responsive empty-state actions: intrinsic normal-size sage action when it fits, card-content width only when active text-scale constraints require it.
- [x] T130 [I5.G] Reflow Insights period title and recessed navigator inline when title + 12 dp + navigator slot fits; otherwise stack and verify rendered rectangles.
- [x] T131 [I5.G] Keep Insights goal information aggregate-only, remove empty setup messaging and leave goal creation/management to Planning → Goals.
- [x] T132 [I5.G] Add measurable skill acceptance assertions and reconcile the 1,063/958 historical test-count discrepancy without claiming unsupported cause.
- [x] T133 [I5.G] Keep Personal Goals management exclusively in Planning → Goals; suppress empty goal content/actions in Insights and retain only data-backed aggregate progress with contextual navigation.
- [x] T134 [I5.G] Combine the Insights granularity selector, concise selected-period label and recessed period navigator in one responsive semantic card; preserve selected-calendar boundaries and current-period behavior.
- [x] T135 [I5.G] Verify period-card geometry, Gregorian/Jalali and cross-year labels, empty/populated goal states, full regressions, analysis, formatting, debug build and safe managed-app runtime reload; update the acceptance record and stop at owner visual review.
- [ ] T133 [I5.G] Complete full suite, analysis, formatting and debug build (passed). New correction surfaces' manual installed-app tap/visual verification is **blocked**: CUA inventory returned no apps/windows, and the active DTD Flutter driver reports “The flutter driver extension is not enabled.” Managed hot reload and runtime-error query succeeded/clean, but do not satisfy UI-interaction acceptance. Resolve access to the normal emulator UI, then perform safe taps and preserve the owner visual review boundary.

## D10.6.I5.G — current-date and shared selection refinement

- [x] T148 [I5.G] Apply the whole-item dark-sage dock selection and shared 300 ms traveling selection behavior to mutually exclusive controls; support interrupted retargeting and platform reduced-motion settings.
- [x] T149 [I5.G] Centralize and apply the requested semantic Lucide mappings for root navigation, Schedule, Planning/Care and Settings.
- [x] T150 [I5.G] Preserve the single Occasions Schedule entry and date prefill; add a focused app-facing route test for the exact grouped destinations.
- [x] T151 [I5.G] Refresh Today, Calendar and Agenda from the application-local clock at midnight, resume and relevant updates; preserve deliberate historical selection and use active-calendar period boundaries.
- [x] T152 [I5.G] Add fake-clock, schedule, card/suggestion, icon, equal-slot, selection-interruption, reduced-motion and responsive regression coverage.
- [x] T153a [I5.G] Run full Flutter tests, analysis, maintained-source format check, diff check and debug build. Results: 977 passed/0 failed; analysis clean; 265 maintained Dart files format-clean; diff clean; debug APK built.
- [ ] T153b [I5.G] Verify changed current-source UI in the existing installed app. **Blocked:** hot reload rejected shared widget API field changes; hot restart could discard unsaved session-only state. Prior safe taps were against the pre-change installed build and are not claimed for this package.
- [x] T154 [I5.G] Update design system, skill references, D10 Spec Kit and development records; review the diff and commit/push without changing emulator data or preferences.

## D10.6.I5.G — Unified Calendar Month/Year refinement

- [x] T155 [I5.G] Put Month/Year mode, the active-calendar period label and accepted recessed navigator in one shared card; reserve responsive content height for six Month weeks or four Year rows and transition only its inner content.
- [x] T156 [I5.G] Render Year as exactly three columns/four rows with full localized month names, matching event-category indicators and current-period emphasis; remove zero-count text/placeholders and route month selection to its Month view.
- [x] T157 [I5.G] Make the six category chips the sole color key/filter, wrap them with accessible labels and dots, and use the same filtered projection for both calendar views and Coming up without changing stored data.
- [x] T158 [I5.G] Add geometry, five/six-week, category-projection, filter persistence, Month selection, Gregorian/Jalali, responsive/text-scale, theme and reduced-motion regression tests.
- [x] T159 [I5.G] Record the approved Month/Year, filter and motion contracts in DESIGN.md, the Together UI/UX skill and feature 014 records.
- [x] T160a [I5.G] Run full Flutter tests, analysis, maintained-source formatting, diff checks and normal debug build: 985 tests passed; analyzer clean; 266 maintained Dart files format-clean; diff clean; debug APK built.
- [ ] T160b [I5.G] Current-source installed-app interaction remains **blocked**. Managed `scripts/flutter-dev reload` was rejected because const `TogetherCard` fields were removed; Flutter recommends hot restart. A restart or in-place reinstall could discard session-only state, so neither was performed. Owner visual acceptance remains pending.

## D10.6 — Calendar, Agenda, Cycle and interaction refinements

- [x] T161 [I5.G] Keep Calendar event category dots inside their Gregorian and Jalali date cells, including selected sage surfaces, with a reserved stable indicator band and no overflow for all categories.
- [x] T162 [I5.G] Standardize clipped, subtle pressed/focus/hover feedback across rounded shared filters, cards and contextual actions while retaining semantics and touch-target size.
- [x] T163 [I5.G] Replace Agenda's date strip with a unified Monday-first weekly card and shared week navigator; preserve selected weekday across exact seven-day movement and use synchronized current-day behavior.
- [x] T164 [I5.G] Simplify Agenda all-day records to one heading with standard event records; preserve real timed order and correct singular/plural wording.
- [x] T165 [I5.G] Use the shared recessed navigator in Cycle for active-calendar month movement and conditional Today; share civil weekday offset logic across Calendar, Agenda and Cycle.
- [x] T166 [I5.G] Run complete Flutter regression (**1,000 passed, 0 failed**), Flutter analysis (clean), maintained-source format (**270 files, 0 changes**), diff check (clean) and normal debug APK build (success).
- [ ] T167 [I5.G] Verify current-source installed-app UI. **Blocked:** CUA has no app/window; DTD hot reload fails with `(-32603)` and managed logs identify removed const-class fields that require a hot restart. Restart/reinstall was avoided to preserve possible session-only records while persistence remains gated. The package remains installed; no current-source runtime interaction is claimed.
- [x] T168 [I5.G] Update DESIGN.md, Together UI/UX skill references, Spec Kit acceptance/decisions/plan/tasks and development progress/handover; preserve D10.7 as open and stop at this package boundary.

## D10.6.I5.G2 — Integrated visual and motion correction

- [x] T169 [I5.G2] Trace Calendar selector/filter geometry, dock layout, every shared segmented selection, Planning/Care parent lifetimes, and informational card heading implementations to their shared source components; classify ordinary filters, checkboxes and option-card pickers separately.
- [x] T170 [I5.G2] Move Calendar Month/Year outside the unified card, restore intrinsic start-aligned filter wrapping, and compact the responsive 3×4 Year grid while preserving the shared calendar body and period semantics.
- [x] T171 [I5.G2] Restore the floating dock's 72 dp normal baseline and contained whole-item traveling selection. Keep Planning/Care parent subtrees stable, restore each tab's scroll offset, and move MessageReminder's peer method selection to the shared traveling control.
- [x] T172 [I5.G2] Correct the shared informational/empty-state heading row and bring Saved Ideas' existing tonal empty-state treatment into the same heading alignment without removing its semantic accent.
- [x] T173 [I5.G2] Add geometry and state-lifetime regressions for selector/card bounds, chip row sharing, normal/large-text Year tiles, dock containment, card icon/title alignment, and actual intermediate Planning/Care indicator travel; retain reduced-motion/interruption tests.
- [x] T174 [I5.G2] Run the complete Flutter suite (**1,004 passed, 0 failed**), analysis (clean), maintained-source format (**270 files, 0 changed**), diff check (clean) and normal debug APK build (success). Managed hot restart loaded current source; emulator-5554 accessibility taps verified all five roots, Plans → Goals, Care Overview/Activities and Calendar Month/Year plus Reminders/All selection. The app was left on Today; the Together package remained installed and managed logs had no Flutter exception/fatal match. Owner pixel/animation acceptance remains pending because `FLAG_SECURE` was preserved. No H2–H3, D11 or D10.7 closeout started.

## D10.6.I5.G3 — Final Calendar, Navigation and Component Polish — 2026-12-26

- [x] T175 [G3] Replace the inset dock selection with a full-slot traveling surface; align normal-scale dock height, icon, label and gap to the approved measurable targets while preserving five stable slots, safe-area/scroll behavior and reduced motion.
- [x] T176 [G3] Make the Calendar Month/Year selector fill the shared card's available content width, outside the card, and confirm no compact segmented controls were unintentionally expanded.
- [x] T177 [G3] Balance the shared Month/Year body around actual row needs and implement the equal 3×2 Calendar filter grid with responsive 2-column reflow, stable category colors, sage selection and accessible targets.
- [x] T178 [G3] Verify the actual Today empty-schedule feature path uses the shared horizontal icon/title pattern; add a route-level geometry regression rather than relying only on an isolated component test.
- [x] T179 [G3] Add/extend measurable geometry and motion assertions for dock endpoints, selector/card alignment, body dimensions, responsive filters, selected styles and Today card heading alignment.
- [x] T180 [G3] Run complete Flutter suite (**1,008 passed / 0 failed**), analysis (clean), maintained-source formatting (**270 files / 0 changed**), diff check (clean), normal debug build (success), authorized managed hot restart, root/Calendar/Schedule/filter taps and recent runtime-log inspection. Package and both runtime permissions remained installed/granted. Accessibility interaction evidence is not pixel/motion acceptance; owner visual review and D10.7 remain open.

## D10.6.I5.G4 — Pixel geometry and rendering corrections

- [x] T181 [G4] Make all five root selections one full-slot stadium with uniform `min(slotWidth,dockHeight)/2` radius; center stable icon/label groups on actual app-shell destinations.
- [x] T182 [G4] Calculate Calendar Month rows from the exact active-calendar offset/month length, fill the shared body through visible rows only, and center Year labels without phantom marker reservations.
- [x] T183 [G4] Center each Calendar filter's semantic dot and full label as a single intrinsic group; retain equal responsive pills and selected/unselected semantic colors.
- [x] T184 [G4] Use active-calendar localized short month names in the Today compact badge and retain full accessible date semantics.
- [x] T185 [G4] Add actual feature-path geometry assertions and deterministic 393 dp light/dark synthetic boards covering dock endpoints/middle, Gregorian/Jalali five/six-week months, empty/populated Year, all filter choices and Today date systems.
- [x] T186 [G4] Inspect comparison boards; run complete Flutter suite (**1,018 passed / 0 failed**), analysis (clean), maintained-source format (**271 files / 0 changed**), `git diff --check` (clean) and normal debug APK build (success). Authorized `scripts/flutter-dev restart` loaded the current source; safe ADB hierarchy/taps verified Month/Year and all five root selections. Together package path and Calendar/notification permission grants were unchanged. Host comparison boards were inspected as geometry/color evidence only; no screenshot or installed pixel claim. Owner visual acceptance remains pending.
# D10.6.I5.G5 — Secondary pages and shared component refinement

- [x] T187 [G5] Keep the localized active-calendar Agenda week range and intrinsic recessed navigator together at normal mobile widths; preserve selected weekday, clock and navigation contracts. Tests cover locale pattern, cross-year range, accessibility and 320/360/393/430/600 dp at 1×/2×.
- [x] T188 [G5] Implement explicit compact, normal and full-width shared action geometry; promote a stacked responsive header action to normal dimensions; remove duplicated Availability heading.
- [x] T189 [G5] Group existing official holiday periods by active-calendar start month in independent accessible monthly accordion surfaces with one qualification surface and reduced-motion behavior.
- [x] T190 [G5] Apply semantic sage selected styling through shared category-filter chips without changing filter selection semantics or dots.
- [x] T191 [G5] Refine Reminders with compact permission/gate status, one General/Occasion creation sheet, single empty-state action and canonical settings navigation while preserving reminder owners.
- [x] T192 [G5] Align Schedule and Settings with canonical Calendar settings; refine existing Calendar sources sheet without changing staged selection or permission lifecycle.
- [x] T193 [G5] Keep event dots within date cells and refine localized short-month Coming-up record cards with full accessible dates and actual event timing semantics.
- [x] T194 [G5] Add responsive/semantic feature-path tests and safe 393 dp synthetic host gallery for Agenda, Public Holidays, Reminders and Calendar settings in light/dark. Actual-feature gallery was visually inspected; test font fallback means it establishes geometry/color, not typography.
- [x] T195 [G5] Diagnose Jalali/Gregorian selection latency from source and runtime measurement where available; no unsafe ordering or persistence delay was introduced. Source confirms the UI selection updates immediately while preference writes remain serialized. Profile-mode frame timings could not be collected from the managed debug session, so release-quality smoothness is not claimed.
- [x] T196 [G5] Full Flutter suite passed (**1,031 passed / 0 failed**); analysis clean; formatter checked **274 files / 0 changed**; `git diff --check` clean; normal together debug APK built. ADB runtime taps/hierarchy verified Agenda week navigation/Today, Availability/holiday expansion, Reminders filtering/choice, Calendar settings and sources. Owner visual acceptance remains pending.

## D10 integrated UI/UX refinement — 2026-12-26

- [x] T219 [D10] Standardize all calendar-date and time-selection entry points on the shared picker components; show picker Today only when draft date differs from today or displayed period differs, update draft only, retain civil-date bounds, and preserve non-five-minute time precision across mode switching. This supersedes the earlier always-visible Today instruction.
- [x] T220 [D10] Project Public holidays as current/upcoming local-civil periods only; keep dataset/coverage qualifications once, group distinct holiday names within independent monthly disclosures, and preserve original source records.
- [x] T221 [D10] Align Availability overview cards and adjustments; use one subject-aware working-hours editor with explicit timezone ownership, keyboard-safe controls and shared time fields; retain consent, validation, and schedule owners.
- [x] T222 [D10] Present effective latest Recorded Actions as a local-date journal with grouped date/time details, expandable correction history and preserved correction/deletion contracts.
- [x] T223 [D10] Refine Planning and Personal Goals hierarchy, Plan/Goal records and details, simple-plan dedicated-page creation, and Special Plan grouped destinations without changing lifecycle, progress, task, budget or canonical ownership rules.
- [x] T224 [D10] Remove the duplicate Schedule Calendar-settings destination while retaining Occasions, Reminders and Availability; preserve Settings as the canonical standalone Calendar-settings entry.
- [x] T225 [D10] Complete current-source focused and full regressions (**1,058 passed / 0 failed**), Flutter analysis (clean), maintained-source formatting (**277 files / 0 changes**), `git diff --check` (clean), normal Together debug build (success) and safe partial installed-app route/hierarchy checks. R03 fuzzy timezone search remains blocked until its offline data/license dependency is resolved.
- [ ] T226 [D10.7] Complete safe installed-app route interaction, Cycle sensitive runtime-state and TalkBack acceptance. Current package was hot-restarted; route-by-route emulator interaction and installed pixel acceptance were not established in this batch. Keep owner visual acceptance pending; preserve `FLAG_SECURE`.

## D10 owner visual correction pass R01–R18

- [x] T227 [D10] Implement conditional picker Today behavior and the shared time-picker presentation while preserving draft-only confirmation, bounds, exact precision and call-site semantics (R01–R02).
- [x] T228 [D10] Align localized equal-width weekday controls, schedule subject ownership, and one-sheet known-commitment drafts; retain existing timezone IDs and verified device-zone prefill. Record offline fuzzy timezone search as a precise R03 blocker; no partial location index or network lookup (R03, R06).
- [x] T229 [D10] Refine forward-looking holiday disclosure/projection, date-led unavailable/commitment records, and explicit delete confirmations across the affected schedule owners (R04–R08).
- [x] T230 [D10] Add direct one-time action logging with optional explicit Activity Library save; preserve canonical action/history/Insights/goal semantics and production persistence gates (R09).
- [x] T231 [D10] Stabilize action history/detail/correction hierarchy and align Plan/Goal collections, dedicated Plan creation, shared Plan details, preparation progress, goal editor and goal detail with existing domain owners (R10–R18).
- [x] T232 [D10] Finish current full regression, analysis, formatting, debug build and safe partial runtime evidence; keep owner visual acceptance and D10.7 integrated/Cycle/TalkBack requirements open; keep production persistence and normal notification delivery gates closed. R03 fuzzy timezone search remains explicitly blocked.


## D10.6.I5 — Today Dashboard and Typography Foundation

- [x] T203 [I5] Bundle licensed DM Sans (Latin) and Vazirmatn (Arabic-script fallback) at registered 400/500/600/700 weights; retain pinned source/license/hash provenance and keep runtime offline.
- [x] T204 [I5] Add centralized semantic typography roles to the existing Together design tokens and theme, preserving system text scaling, RTL and active-calendar behavior.
- [x] T205 [I5] Render Today agenda entries with a time-led record card, reuse the canonical CalendarEventCard for Looking ahead, and group existing effective Recorded Actions into a local-date journal timeline without changing owners or record semantics.
- [x] T206 [I5] Keep the approved Today contextual reminder card intact and use shared typography. Clip dock press feedback to a subtle destination stadium while preserving the persistent traveling selection, focus and cancellation behavior.
- [x] T207 [I5] Add font-manifest/weight/glyph-fallback, width/text-scale, real Today agenda/timeline, upcoming-card and dock press-cancellation tests; inspect actual route widgets rather than only typography samples.
- [x] T208 [I5] Complete the full Flutter suite (**1,047 passed, 0 failed**), Flutter analysis (clean), maintained-source formatting (**276 files, 0 changed**), diff check (clean), normal Together debug build (success), managed-app hot restart and representative actual navigation/accessibility-hierarchy checks. Installed-app pixel and owner visual acceptance remain separate and pending.
- [x] T209 [I5] Record font provenance and package evidence; preserve D10.7 as open and stop without beginning D11 or production activation.

## D10.6.I5 — Planning, Occasions, Calendar Detail and Reminder Refinement

- [x] T210 [I5] Use the accepted short Calendar record-detail sheet with full active-calendar dates/ranges, actual times/all-day state, category dot/label, secondary source, and supported notes while preserving external read-only boundaries.
- [x] T211 [I5] Normalize Android Calendar Provider's exclusive all-day end into the final included civil date; a one-day event must not render as a same-date range.
- [x] T212 [I5] Align empty Plans and Goals around the same text-only full-width peer selector and shared empty-state structure/spacing, retaining each canonical creation workflow and populated management.
- [x] T213 [I5] Refine occasion cards as date-led records using the shared active-calendar short-month tile, without inventing recurrence or changing stored-date meaning.
- [x] T214 [I5] Make reminder delivery status conditional on both the existing internal gate and current Android permission; preserve canonical Settings → Notifications, and remove redundant empty Message section states.
- [x] T215 [I5] Group existing resolvable upcoming occurrences by stable reminder-definition ID, with deterministic chronological ordering, three initial groups, exact in-card expansion and reduced-motion/expanded semantics.
- [x] T216 [I5] Add focused feature-path tests and safe synthetic visual fixtures for Calendar details, Plans/Goals, Occasions, permission/gate combinations, Message filter, and recurring/cross-year preview; inspect host renderings without describing them as installed pixels.
- [x] T217 [I5] Run the complete Flutter suite (**1,056 passed / 0 failed**), analysis, maintained-source formatting (**277 files / 0 changed**), diff check and normal Together debug build; verify representative installed-app routes through the managed session.
- [x] T218 [I5] Record evidence, limitations and D10.7 boundary in Spec Kit/development records without changing owner settings, records, permissions, FLAG_SECURE or production gates.
