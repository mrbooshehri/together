# Feature Specification: D10 — Product Experience & Design System Coherence

**Feature Branch**: `014-d10-product-experience`  
**Created**: 2026-12-23  
**Status**: D10.6.I2–I4 and G3 refinements owner-approved; D10.6.I5.G3 implementation is in integrated verification with owner visual review pending; H2 modal families owner-approved; H3 implemented/focused-verified; D10.7 remains open
**Input**: Owner-approved milestone to improve consistency of information architecture, visual hierarchy, navigation and interaction patterns after accepted D0–D9 scope.

## User Scenarios & Testing

### User Story 1 — Understand the current experience before changing it (Priority: P1; active D10.1)

As a Together user, I can move among the product’s ordinary destinations and complete meaningful journeys without avoidable confusion about where I am, what matters, or what an action will do. Before proposing a design change, the product team needs a source-backed, experience-wide account of the current application, known friction and evidence gaps.

**Why this priority**: D10 must preserve accepted functionality and Together’s privacy-first, offline-first, AI-free and human-centered identity. An audit is needed before concepts or implementation can be selected.

**Independent Test**: A reviewer can use the current screen/navigation inventory and issue register to identify ordinary destinations, source-backed experience issues, confidence/evidence limitations and the journeys affected without treating tests as proof of UX quality.

**Acceptance Scenarios**:

1. **Given** the normal application routes and current design references, **When** a reviewer follows the audit inventory, **Then** every root destination, secondary destination and shared interaction surface is accounted for.
2. **Given** an issue in the register, **When** the reviewer examines its entry, **Then** it includes affected screen, observation, evidence, principle, affected journey, severity, priority and proposed direction, and distinguishes confirmed behavior from hypothesis or preference.
3. **Given** the existing emulator with the normal Together application installed, **When** non-destructive inspection is available, **Then** the audit records only the observed runtime scope and does not change application data, settings or security controls.
4. **Given** areas concealed by `FLAG_SECURE` or not reached in prior runtime evidence, **When** the audit closes, **Then** those evidence gaps are explicit and no visual acceptance is claimed.

### User Story 2 — Assess journeys across Together (Priority: P2; planned D10.2)

As a user, I can complete journeys around occasions, thoughtful activities, shared time, personal information, reminders, plans and recorded actions with a clear understanding of entry, progress, ownership and return.

**Independent Test**: Each owner-approved scenario has a current-state journey map and identified friction points before any design is selected.

**Acceptance Scenarios**:

1. **Given** the seven requested user scenarios, **When** journey analysis is complete, **Then** every journey shows entry points, page/sheet transitions, key decisions, completion/cancel paths and canonical destination.
2. **Given** accepted D0–D9 behavior, **When** a journey is documented, **Then** it preserves accepted outcomes and existing privacy/security gates.

### User Story 3 — Clarify information architecture and navigation (Priority: P2; planned D10.3)

As a user, I can predict how destinations relate, where actions live, and how Back or dismissal returns me to the prior context.

**Independent Test**: A navigation proposal maps each approved destination and cross-feature entry to a destination owner and a return contract, with unresolved choices called out.

**Acceptance Scenarios**:

1. **Given** current routes and user journeys, **When** information architecture is reviewed, **Then** each proposed change traces to a documented user outcome and preserves the approved four-destination shell unless separately approved.
2. **Given** uncertain route ownership or return behavior, **When** the proposal is submitted, **Then** the uncertainty is surfaced for owner decision rather than silently resolved.

### User Story 4 — Reconcile visual and interaction patterns (Priority: P3; planned D10.4)

As a user, I encounter consistent hierarchy, controls, forms, feedback and responsive behavior while the existing Together visual identity remains recognizable.

**Independent Test**: A pattern review compares representative screens and shared components against approved references, accessibility requirements and observed journey needs.

**Acceptance Scenarios**:

1. **Given** current component and screen implementations, **When** the review is complete, **Then** established strengths and demonstrated inconsistencies are separated from aesthetic preferences.
2. **Given** a proposed pattern change, **When** evaluated, **Then** the rationale identifies affected destinations and cross-feature effects.

### User Story 5 — Review and approve experience concepts (Priority: P1 gate; planned D10.5)

As product owner, I can review specific experience concepts with their rationale, tradeoffs and affected accepted behavior before implementation begins.

**Independent Test**: Each concept has explicit owner disposition and a traceable acceptance boundary before it enters implementation.

**Acceptance Scenarios**:

1. **Given** proposed UX concepts, **When** they are presented, **Then** no concept is represented as approved until the owner explicitly approves it.
2. **Given** a rejected or deferred concept, **When** implementation planning continues, **Then** no source change implementing that concept is made.

### User Story 6 — Implement approved improvements incrementally (Priority: P2; planned D10.6)

As a user, I receive approved experience improvements in bounded increments without losing accepted D0–D9 behavior, canonical data ownership, privacy or security guarantees.

**Independent Test**: Each implementation deliverable has scoped requirements, focused test coverage, integrated emulator evidence, regression results and an independent review.

**Acceptance Scenarios**:

1. **Given** an owner-approved concept, **When** an implementation unit is delivered, **Then** its complete journey works in the normal installed app and does not weaken existing gates.
2. **Given** a change to shared navigation or design components, **When** regression verification runs, **Then** affected contexts, appearances, text scales and accessibility interactions remain usable.

### User Story 7 — Accept an integrated experience (Priority: P2; planned D10.7)

As a user, I can move across representative product journeys with consistent navigation, visual hierarchy and interaction behavior.

**Independent Test**: The product owner reviews integrated journeys and accepts or records limitations against approved concepts.

**Acceptance Scenarios**:

1. **Given** the approved D10 implementation set, **When** integrated acceptance is performed, **Then** cross-feature journeys are verified on the existing emulator with preserved owner data and settings.
2. **Given** remaining gated or unavailable behavior, **When** D10 closes, **Then** it is reported without waiving security, physical-device or release requirements.

## Requirements

### Functional Requirements

- **FR-001**: D10 MUST improve product experience through evidence-based work on user journeys, information architecture, navigation, visual hierarchy and interaction consistency.
- **FR-002**: D10 MUST preserve all accepted D0–D9 functionality and its acceptance evidence unless a concrete defect is separately demonstrated and the correction is in scope.
- **FR-003**: The D10.1 audit MUST inventory every ordinary user-facing root and secondary destination, plus shared modal, editor, dialog and state patterns.
- **FR-004**: Each registered issue MUST state affected screen, observed behavior, evidence, violated principle, affected user scenario, severity, priority and proposed direction.
- **FR-005**: The audit MUST distinguish confirmed problems, hypotheses and aesthetic preferences and identify evidence gaps.
- **FR-006**: The audit MUST evaluate all owner-listed scenarios: preparing for occasions, finding thoughtful activities, discovering shared time, remembering personal information, setting reminders, organizing plans and reviewing recorded actions.
- **FR-007**: D10 MUST preserve Together’s Android-only, offline-first, AI-free, human-centered identity, canonical data ownership and existing privacy/security requirements.
- **FR-008**: D10.1 MUST be read-only for application source and runtime state. No source redesign, data mutation, preference/permission change, destructive runner or security-control change is permitted.
- **FR-009**: D10.5 MUST obtain explicit owner approval for proposed experience concepts before implementation of those concepts.
- **FR-010**: D10 work MUST be delivered as bounded, sequentially accepted work packages: audit, journeys, IA/navigation, design patterns, owner-approved concepts, implementation and integrated acceptance.
- **FR-011**: Production persistence and normal notification delivery MUST remain gated until existing mandatory security acceptance is complete.
- **FR-012**: Physical-device evidence and release approval MUST remain separate owner-reserved requirements; D10 MUST not waive them.
- **FR-013**: D10.6.H MUST review existing modal surfaces as a bounded supplemental package, preserve D10.6.A–G acceptance and distinguish source-confirmed implementation from visual/runtime evidence.
- **FR-014**: Modal families, container changes and migrations MUST remain proposals until explicit owner approval; H1 is read-only and MUST NOT modify application source, runtime data, preferences, permissions, production gates or `FLAG_SECURE`.
- **FR-015**: Modal inventory and proposed consolidation MUST preserve root-overlay behavior, canonical data owners, dirty-state protection, consent/privacy, accessible/keyboard behavior and feature-specific confirmation meaning.
- **FR-016**: D10.6.I1 MUST reconcile every user-facing product capability and entry point against current source, accepted specifications/tests and canonical data owners; an inventory MUST not infer usability acceptance from test passage.
- **FR-017**: I1 MUST record UX-R01 through UX-R20 individually and distinguish owner observations, source-confirmed facts, hypotheses and unresolved decisions without claiming unperformed user research.
- **FR-018**: I1 MUST identify product organization questions and a prioritized owner decision backlog while making no final navigation selection, source change or removal of existing entry points.
- **FR-019**: I1 MUST record the ordered D10.6.I2–I5 and H2–H3 work, preserve open D10.7 requirements, and describe D11 only as a proposal pending separate owner authorization.
- **FR-020**: D10.6.I2 MUST compare Concepts A–C against J1–J8 and map every CAP-001–CAP-048 capability to proposed primary and contextual destinations without changing canonical ownership.
- **FR-021**: I2 MUST compare realistic root navigation layouts, feature relationships, focused/secondary context behavior, return paths and sensitive-content boundaries; a recommendation MUST remain a proposal until owner selection.
- **FR-022**: I2 MUST compare informative-hub, in-place tabbed and hybrid Care alternatives across privacy-safe Cycle disabled, empty, populated and concealed states while preserving existing consent/deletion/visibility behavior.
- **FR-023**: I2 MUST record the established global date-preference, Cycle-settings access, Agenda Today-button and floating-dock directions as normative inputs; detailed visual choices remain I3 and date presentation semantics I4.
- **FR-024**: The owner-approved architecture MUST use five permanent roots in this order: Today, Calendar, Plans, Care, Insights. Your Space remains a secondary personal-information/library/configuration context.
- **FR-025**: The five-destination dock MUST be genuinely floating on roots only, use five equally sized accessible targets, have no opaque full-width panel, and reserve enough scroll-end clearance for content to be moved entirely above it. Labels/text MUST not be truncated, shrunk or clipped. Hide on focused secondary routes and keyboard editing.
- **FR-026**: The app MUST remove the global FAB and permanent action menu. All existing creation capabilities MUST remain reachable through contextual actions and canonical editors; no creation capability or owner may be stranded or duplicated.
- **FR-027**: Calendar MUST expose a visible Schedule action opening one dedicated secondary workspace. Schedule MUST group Occasions/Reminders and Availability/Calendar sources without peer tabs, unsupported event types or altered ownership.
- **FR-028**: Plans MUST be a root workspace with true in-place Plans and Goals peer tabs. Plan workspaces and lifecycle remain intact. Goals remain independent canonical records; aggregate progress is available in Insights and derives from effective Recorded Actions.
- **FR-029**: Care MUST use true in-place Overview, Care Kit and Activities peer tabs displaying actual supported content. Activity Library remains one canonical collection reachable through Care and Your Space.
- **FR-030**: Cycle MUST remain a dedicated focused Care workspace with its current overview/record/history/settings lifecycle. Global Settings provides direct access to the same Cycle-owned configuration surface while Care retains its local entry.
- **FR-031**: Settings MUST become the approved compact grouped index and dedicated setting pages: Appearance, Calendar, Notifications, Cycle settings, Privacy & security, Data management and About Together. Preserve security contracts, user preferences and truthful gate disclosures.
- **FR-032**: Gregorian/Jalali MUST be a global Settings → Calendar preference applied consistently to all user-facing date projections and date entry, including Cycle and Insights, without rewriting stored canonical dates, recurrence anchors, scheduled occurrence times, event instants or historical identities.
- **FR-033**: Insights MUST provide month navigation for the relevant consistency/calendar experience with selected-calendar boundaries and no duplicate navigator. UX-R09 must distinguish dashboard period controls, consistency calendar and Monthly Reports; Reports redesign is out of scope.
- **FR-034**: The approved Calendar/Insights/date-picker compound navigator MUST use a rounded recessed capsule filled with the semantic app canvas/background token inside its parent card, without raised fill, prominent border, elevation or shadow. Preserve title and trailing previous/next actions and independent accessible feedback.
- **FR-035**: I5 MUST implement only the approved A–G sequence, each with focused tests, source review, safe visual evidence where possible, integrated runtime verification, acceptance records and normal commits. D10.7 Cycle/TalkBack/owner visual gates remain open.

### D10.1 Active Acceptance Criteria

- **AC-001**: The audit contains a current screen/navigation inventory with route ownership and primary entry path for all normal destinations.
- **AC-002**: Every issue entry includes all required fields and evidence confidence.
- **AC-003**: App-wide consistency patterns and shared design-system strengths are recorded.
- **AC-004**: All seven requested user scenarios are addressed.
- **AC-005**: Runtime/visual coverage limitations and non-destructive emulator inspection results are explicit.
- **AC-006**: No application source files or user data/settings are changed.
- **AC-007**: D10.2–D10.7 remain planned and unstarted, with owner approval required before concept implementation.

### D10.2 Acceptance Criteria — Scenario-driven journeys

- **J2-AC-001**: Each of the seven owner scenarios documents user intent, expected outcome, current entry points and actual source-backed sequence, required actions/decisions/transitions, discoverability, return behavior, potential cost/terminology, preserved strengths and a proposed target journey.
- **J2-AC-002**: Source-confirmed facts, previously accepted evidence, hypotheses and unavailable user-research evidence are explicitly distinguished; no invented usability measures or research claims are used.
- **J2-AC-003**: Target journeys preserve canonical owners, accepted D0–D9 outcomes, explicit consent/privacy and all production gates.
- **J2-AC-004**: Target journeys are proposals for D10.5 review, not approved designs.

### D10.3 Acceptance Criteria — Information architecture and navigation

- **IA-AC-001**: Current and proposed IA maps show permanent roots, Planning and Your Space contexts, feature entry points and canonical ownership.
- **IA-AC-002**: The four requested navigation models are compared across discoverability, interaction cost, screen utilization, continuity and accessibility, with tradeoffs.
- **IA-AC-003**: Current and proposed dock/Quick Actions visibility matrices cover primary destinations, secondary pages, workspaces, details, editors, settings, modals, keyboard, Back/system navigation and safe areas.
- **IA-AC-004**: Route/state preservation, return-to-origin, scroll insets and shell architecture implications are explained without source changes or owner-setting changes.
- **IA-AC-005**: A recommendation may be made for concept exploration, but no final model is selected absent D10.5 owner approval.

### D10.4 Acceptance Criteria — Design system and interaction consistency

- **DS-AC-001**: Proposed rules cover page hierarchy, density, segmented controls/tabs, toolbars/configuration, action priority, cards/collections, forms, editor modality, sheets/dialogs, empty/populated states, keyboard/scrolling, semantic color, accessibility, responsiveness and localization readiness.
- **DS-AC-002**: Every D10.1 finding UX-001 through UX-011 maps to a proposed root-cause rule, affected journey, priority and evidence confidence.
- **DS-AC-003**: A prioritized set of concrete D10.5 concepts describes alternatives, tradeoffs and accepted behavior affected; concepts remain unselected.
- **DS-AC-004**: Rules preserve Together’s existing identity and accepted privacy, data-ownership, consent and security requirements.
- **DS-AC-005**: Missing visual/TalkBack/runtime evidence is recorded; no pixel-verified acceptance is claimed while screenshots remain unavailable under FLAG_SECURE.
- **DS-AC-006**: Owner observations added after D10.2–D10.4 acceptance are represented as supplemental design backlog items; they do not rewrite accepted evidence or imply a selected design.

### D10.5 Owner decision acceptance

- **C5-AC-001**: DD-01–DD-13 and the direct-open general reminder behavior are recorded as normative and take precedence over older candidate concepts.
- **C5-AC-002**: The binding UX Constitution is maintained in `docs/design/UX_CONSTITUTION.md` and preserves all non-UX requirements.

### D10.6 Implementation package acceptance

- **D10.6-AC-001**: D10.6.A implements roots-only dock visibility, reserved layout space, exactly four global actions and owner-local actions for removed global shortcuts.
- **D10.6-AC-002**: D10.6.B–G implement shared page, collection, workspace, grouped-row, settings, editor and empty/unavailable patterns without changing canonical owners.
- **D10.6-AC-003**: Each package records focused tests and runtime evidence or a precise runtime blocker; package acceptance is not inferred from passing widget tests alone.
- **D10.6-AC-004**: D0–D9 behavior, session-only boundaries, production gates, notification restrictions, Cycle privacy and secure-window policy remain unchanged.

### D10.7 Integrated UX acceptance

- **D10.7-AC-001 (superseded by I5)**: Final integrated evidence covers the five roots, five-slot roots-only dock, no global FAB, contextual create reachability, secondary/Back/modal/origin behavior and state retention.
- **D10.7-AC-002**: The eight documented user journeys are traced to accepted evidence and current runtime/tests; optional Cycle runtime states are separately classified if no safe isolated fixture is available.
- **D10.7-AC-003**: Empty, populated, validation, unavailable, concealed, theme, compact-width, large-text, keyboard, semantics and RTL behavior are verified with proportionate tests/runtime evidence and explicit gaps.
- **D10.7-AC-004**: The full Flutter suite, Flutter analysis, all non-generated repository Dart formatting, diff checks, normal debug APK and release-mode APK are reported with exact results. A generated-source formatter discrepancy is explicitly classified if present.
- **D10.7-AC-005**: Full visual owner acceptance is not claimed without safe visual evidence; `FLAG_SECURE` is never weakened.
- **D10.7-AC-006**: No D10 acceptance activates production persistence, normal notification delivery or public distribution, and no existing owner data or settings are reset.

### D10.6.H Modal experience review

- **H1-AC-001**: Every production modal surface and development-only modal showcase surface has a stable ID, source/entry path, purpose, complexity, owner, presentation family, content/action/state behavior and disposition; repeated call sites are grouped only when their shared implementation and variants are stated.
- **H1-AC-002**: The inventory compares sheet/dialog geometry, headers, body/field patterns, footers, scrolling, keyboard, Back/barrier/drag/save/cancel/dirty behavior, nested transitions, theme, accessibility, responsive behavior and existing evidence. Unspecified measurements are labeled unknown.
- **H1-AC-003**: The comparison board distinguishes source-derived descriptions, safe current synthetic renderings, historical references and unavailable evidence; no screenshot/pixel claim is made for the secure installed app when no safe capture is available.
- **H1-AC-004**: Confirmed inconsistencies, hypotheses and strengths are separated and prioritized. Previously accepted D10.6.B/G patterns are preserved and not reopened without a demonstrated defect.
- **H1-AC-005**: Candidate reusable modal families, alternatives, per-surface dispositions and owner decisions are documented without selecting a final design or modifying source.
- **H1-AC-006**: H1 leaves D10.7 Cycle runtime, TalkBack and owner visual acceptance requirements intact and preserves all D0–D9, security and production-gate boundaries.
- **H2-AC-001**: The six modal families and H-M15 single root confirmation-dialog disposition are explicitly owner-approved before implementation; unselected behavior remains unchanged.
- **H3-AC-001**: Shared route, sheet frame, selection, picker and confirmation components preserve root ownership, typed results, keyboard/safe-area behavior, draft/dirty contracts, theme and accessibility semantics; equivalent routes reuse them without duplicate domain behavior.
- **H3-AC-002**: Ordinary confirmations use sage confirmation actions and neutral safe actions; destructive and dirty-discard confirmations use the theme-aware destructive palette, record-specific consequences, and Keep/Cancel first. Pristine forms do not ask to discard.
- **H3-AC-003**: H-M01–H-M42 each receive an explicit migration disposition: shared family, compliant/preserved, deliberate exception, or blocked/deferred with reason. Sensitive Cycle, backup/restore and security safeguards remain intact.
- **H3-AC-004**: Focused tests cover single-container routes, themes, responsive action layout, keyboard/validation, Back/Cancel/save/dirty state, staged Apply, date/time semantics and reduced motion. Full regression, analysis, maintained-source formatting, diff and debug build results are recorded.
- **H3-AC-005**: Representative installed-app checks are performed where safe access exists. Host evidence, runtime interaction, screenshot/pixel evidence and owner visual acceptance are distinguished; no `FLAG_SECURE` bypass or owner-state changes occur.

### D10.6.I1 Capability inventory and owner feedback

- **I1-AC-001**: A current-source inventory covers all roots, secondary destinations, collection/detail/editor/modal actions, settings, sensitive workflows and feature-local creation/navigation entries with stable capability IDs.
- **I1-AC-002**: Each inventory item records purpose, current parent/location, entry points/surfaces/actions, related scenarios/capabilities, canonical data owner, implementation/acceptance/gate/defer status, and discoverability or competing-entry concerns.
- **I1-AC-003**: The inventory reconciles current source with accepted D0–D9 and D10 evidence; source facts, accepted evidence, owner observation and unverified visual hypotheses are distinguishable.
- **I1-AC-004**: UX-R01–UX-R20 are individually registered and trace to current-source facts, capability IDs or unresolved product decisions without implying approval.
- **I1-AC-005**: Product organization questions cover Care/Cycle, Planning/Goals, Calendar/Occasions/Reminders, Your Space/libraries, Insights/Reports, global Settings and date presentation, and include a prioritized owner decision backlog.
- **I1-AC-006**: Roadmap sequence includes I1–I5, H2–H3, open D10.7 and proposed D11 Reports and Reflection; D11 is not approved for implementation.
- **I1-AC-007**: I1 changes documentation only, preserves D0–D9/D10.6.A–G/H1 evidence and all privacy/security gates, and stops before I2/H2/D10.7/D11.

### D10.6.I2 Product ecosystem and information architecture concepts

- **I2-AC-001**: Concepts A, B and C each have a product map and realistic mobile navigation sketch with root destinations, floating dock, FAB, contextual navigation and reserved content-space behavior.
- **I2-AC-002**: Every CAP-001–CAP-048 item maps to primary and relevant contextual destinations in all materially relevant concepts, while canonical feature/data ownership is explicitly retained.
- **I2-AC-003**: The candidate architectures are evaluated against J1–J8, including discovery, route/decision cost, Back/return, potential confusion and sensitive-content boundaries without invented usability measurements.
- **I2-AC-004**: Planning/Goals, Calendar/Occasions/Reminders/Availability, Care/Cycle, Your Space/libraries, Insights/History/Reports and global/feature-local settings have explicit placement alternatives.
- **I2-AC-005**: Three Care concepts (informative hub, consistent tabs, hybrid) show synthetic disabled, enabled/empty, enabled/populated and concealed Cycle states without medical inference or changed lifecycle behavior.
- **I2-AC-006**: Established owner directions for global Gregorian/Jalali preference, consistent date presentation, Calendar arithmetic preservation, Agenda Today control, Cycle Settings access and floating-dock behavior are recorded as constraints; I3/I4 work is not prematurely specified.
- **I2-AC-007**: A prioritized owner design decision register and recommendation explain concrete tradeoffs while leaving architecture unselected and unimplemented.
- **I2-AC-008**: I2 is documentation-only; D0–D9, D10.6.A–G/H1 evidence, security gates and owner state are preserved. H2–H3, I3–I5 and D10.7 remain pending; D11 remains proposal-only.

### D10.6.I2–I4 owner-approved decision acceptance

- **I24-AC-001**: The five-root Concept C and all exact owner refinements are recorded as normative; older conflicting four-root/FAB/Care-hub concepts are marked superseded while their historical evidence remains intact.
- **I24-AC-002**: The user-approved I5.A–G sequence is traceable to bounded requirements and explicit package dependencies.
- **I24-AC-003**: The global date rule and recessed UX-R10 capsule contract are recorded once in authoritative design guidance and tied to required safety/pixel/owner acceptance.
- **I24-AC-004**: D0–D9 and unaffected D10.6 evidence remain preserved; production security gates, owner state and D10.7 open criteria are unchanged.

### D10.6.I5 implementation acceptance packages

- **I5A-AC-001**: Five root destinations retain independent navigators/state and present accessible non-truncated labels in a genuinely floating equal-slot dock with no opaque full-width panel and safe scroll-end clearance.
- **I5A-AC-002**: Global FAB/action menu is absent. Log action, general reminder, plan creation and Remember something remain discoverable through contextual creation paths using their existing canonical workflows.
- **I5A-AC-003**: Actual root/secondary taps, Android Back, route restoration, compact-width and large-text layouts are verified; stop if an approved model cannot meet readability without material redesign.
- **I5B-AC-001**: Plans/Goals and Care Overview/Care Kit/Activities switch content in place and preserve tab-specific scroll/state where supported.
- **I5B-AC-002**: Goal definitions stay independent of plans; Care Kit and Activity Library tabs expose real collections and existing actions.
- **I5B-AC-003**: Cycle overview/records/history/settings remain Care/Cycle-owned, privacy-correct across disabled/consent/empty/populated/concealed/deletion states, and reachable from Settings without a second settings owner.
- **I5C-AC-001**: Calendar Schedule action opens the secondary workspace grouping Occasions/Reminders and Availability/sources, with owner/context Back restoration and no Schedule tabs.
- **I5C-AC-002**: Calendar remains date/event-focused; selected-date creation uses only supported operations and preserves date context. External provider events remain read-only.
- **I5C-AC-003**: UX-R10 period navigation follows recessed capsule contract in compatible surfaces; Agenda date cells have breathing space and Today appears only when selected date differs.
- **I5D-AC-001**: Your Space uses approved four groups and keeps all seven destinations/contexts reachable.
- **I5D-AC-002**: Settings uses the approved compact index/dedicated pages, preserving actual values, lock/auth, mandatory concealment, notification permission/delivery distinction and session-only/gate disclosures.
- **I5E-AC-001**: All required date-bearing capabilities consume the shared preference consistently, and date entry/picker/month periods use supported calendar semantics.
- **I5E-AC-002**: Preference switching never changes canonical date values, recurrence anchors, event instants or existing scheduled occurrences; round-trip, month/leap/boundary tests pass.
- **I5F-AC-001**: UX-R01–R19 shared visual, action, count, divider, icon, Agenda and Goals placement requirements are traced to code/evidence; R20 stays D11 proposal-only.
- **I5F-AC-002**: Insights consistency/calendar month navigation changes query the correct selected-calendar period and preserve metric semantics; Reports receives no redesign.
- **I5G-AC-001**: Full tests, analysis, maintained-source formatting and debug build results are recorded; representative installed runtime flows and safely rendered visuals are reported separately.
- **I5G-AC-002**: Owner visual acceptance is obtained where explicitly required; no pixel acceptance is claimed from widget tests or hierarchy alone; `FLAG_SECURE` is preserved.
- **I5G-AC-003**: After owner accepts UX-R10, any additional approved visual corrections remain a bounded continuation of I5.G; the accepted capsule is preserved, and all other surfaces remain unaccepted until their specific owner review.
- **I5G-AC-004**: Shared dock, segmented tabs, grouped Settings/Appearance, app-wide icon semantics, Schedule action, A/C responsive headers and Care Kit empty state consume approved centralized tokens and are covered by focused synthetic widget/render tests.
- **I5G-AC-005**: The selected Calendar system is visible in the period heading together with its year; removing duplicate labels does not change canonical dates or calendar arithmetic.
- **I5G-AC-006**: Insights omits goal setup and isolated navigation when the canonical goal collection is empty; when goal data exists, only a truthful aggregate summary is displayed and any goal-management entry is attached to that summary. Individual goals and lifecycle controls remain under Planning → Goals.
- **I5G-AC-007**: Insights combines period granularity, selected-period label and the existing recessed navigator in one semantic card. Labels are concise and unambiguous in Gregorian/Jalali periods, including cross-year weeks; measured responsive reflow preserves 48 dp navigator targets and selected-calendar period boundaries.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Every normal root/secondary destination and shared interaction surface identified in current source is represented in the audit inventory.
- **SC-002**: 100% of numbered issues include the nine required audit fields: affected screen, observation, evidence, principle, scenario, severity, priority, proposed direction and confidence/status.
- **SC-003**: All seven owner-specified user scenarios appear in the audit’s journey coverage map.
- **SC-004**: The audit reports zero source or runtime data/settings mutations during D10.1.
- **SC-005**: Every future implementation concept has an owner approval gate identified before D10.6.
- **SC-006**: Every inventoried modal surface has one explicit disposition and evidence confidence, while visual evidence gaps remain visible.

## Assumptions

- D10 is a new product-experience milestone after accepted D0–D9 and before production security completion and feature freeze, as directed by the owner.
- D10.1 may establish the milestone-level outline while executing only the audit package; later packages require their own bounded scope and acceptance evidence.
- Existing design and navigation documents include historical snapshots. Current source and explicitly accepted runtime evidence determine the present-state inventory.
- Visual inspection that would require disabling `FLAG_SECURE` is unavailable and will not be attempted.
- Current D10.6.H source inventory is not itself proof of visual quality; a host-widget comparison artifact or safe owner review is still needed before visual modal acceptance.
- D10.6.I1 capability and feedback inventory is source-grounded; user-reported visual concerns remain owner observations until a safe visual review or explicit owner decision establishes a product direction.
- No preferred redesign is implied by the three known owner observations; D10.5 remains the approval point for concepts.

## G4 pixel geometry requirements

- Root dock selected shape uses one full-slot stadium with uniform mathematical radius `min(W/5,H)/2`, no endpoint exceptions; its fixed icon/label group is vertically centered with a 24 dp slot and 6 dp gap.
- Month calendar body height is distributed across only the actual `ceil((offset + days)/7)` rows after the weekday header. Year uses equal 3×4 tiles and the same body. Empty month labels center without reserved event bands; both modes preserve intentional 20 dp bottom card padding.
- Each balanced Calendar pill centers its semantic dot and full label together within an equal-width target.
- Today compact month badge uses an active-calendar localized short month name and remains one line; full date remains accessible.
- Feature widget geometry is asserted at supported widths. Safe synthetic host renders and runtime interaction are separate evidence classes. Owner visual acceptance is pending and no FLAG_SECURE bypass is permitted.
