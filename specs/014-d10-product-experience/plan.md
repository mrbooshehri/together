# Implementation Plan: D10 — Product Experience & Design System Coherence

**Branch**: `014-d10-product-experience` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

D10 is an owner-approved product-experience milestone after accepted D0–D9 and before production security completion and feature freeze. D10.6.I2–I4 and prior I5 design decisions are owner-approved; H1 inventory and D10.6.A–G evidence remain preserved. H2's six modal families and H-M15 centered confirmation were approved and implemented at H3; the owner accepts the H3 modal visuals. The active D10.6.I5.G3 package corrects the approved full-segment dock, full-width Calendar selector, balanced compact Month/Year body, adaptive equal filter grid and actual Today empty-card heading. D10.7 stays open for integrated runtime, manual TalkBack, Cycle runtime states and remaining owner visual acceptance. Proposed D11 Reports and Reflection is not authorized.

The current authorized D10.6 refinement adds contained event indicators, shared shape-clipped interaction feedback, a weekly Agenda calendar card, simplified all-day records and Cycle reuse of the recessed period navigator. Calendar, Agenda and Cycle share the Monday-first local-civil weekday-offset rule. It preserves current date/event privacy, canonical date ownership and existing period-specific semantics; it does not close D10.7.

The analysis deliverables are [journeys.md](./journeys.md), [information-architecture.md](./information-architecture.md), and [interaction-review.md](./interaction-review.md), building on [ux-audit.md](./ux-audit.md). The D10.5 review board is [design-concepts.md](./design-concepts.md). It adds optional Cycle management, concrete Quick Actions alternatives and grouped Your Space/Settings concepts.

## Technical Context

**Language/Version**: Dart / Flutter (existing project toolchain)
**Primary Dependencies**: Existing Together navigation, scheduling, session, and design-system components; no new dependencies
**Storage**: Existing canonical session/repository owners; production persistence remains gated
**Verification**: Focused shell widget suite; actual root/secondary/action taps through managed Android runtime and read-only accessibility hierarchy; scoped analyzer/format/diff.
**Target Platform**: Existing Android application, inspected non-destructively  
**Project Type**: Flutter Android application; D10.1–D10.4 change product/design documentation only
**Performance Goals**: No performance behavior changed or measured
**Constraints**: Preserve D0–D9, normal app installation, app data, owner settings, permissions, `FLAG_SECURE` and all security gates  
**Scale/Scope**: Seven owner-specified journeys, current and candidate information architecture, dock/Quick Actions behavior and shared interaction rules

## Constitution Check

- **Bounded work:** PASS — D10.1 audit only; explicit stop before D10.2.
- **Traceability:** PASS — Spec Kit feature 014 and source/product/design evidence cited in the audit.
- **Architecture/privacy/security:** PASS — no source change, personal-data read, feature behavior or gate activation.
- **Runtime safety:** PASS — read-only emulator/package/hierarchy inspection; no route action, permission change, screenshot, reset, uninstall or cleanup.
- **Owner approval:** PASS — redesign ideas are directions only; D10.5 requires explicit owner approval before D10.6 implementation.
- **Accepted work:** PASS — D0–D9 acceptance records remain unchanged and authoritative.

## D10 work-package sequence

| Package | Deliverable | Dependency / gate | Current status |
|---|---|---|---|
| D10.1 | Comprehensive product UX audit | Current source and recorded evidence | **Complete** |
| D10.2 | Scenario-driven user journey analysis | D10.1 findings; bounded journey scenarios | Owner accepted at 7d1926a |
| D10.3 | Information architecture and navigation review | D10.2 journey evidence; preserve accepted navigation unless approved | Owner accepted at 7d1926a |
| D10.4 | Design-system and interaction consistency review | D10.1–D10.3 evidence | Owner accepted at 7d1926a |
| D10.5 | Proposed UX concepts and owner approval | D10.2–D10.4 proposals | **Owner decisions accepted** |
| D10.6.A | Shell, navigation and Quick Actions | D10.5 DD-01–03 | **Accepted at focused runtime boundary** |
| D10.6.B | Shared design-system foundations | D10.6.A | **Accepted at component/runtime boundary** |
| D10.6.C | Calendar and unified Reminders | D10.6.A–B | **Accepted at focused runtime boundary** |
| D10.6.D | Care and Cycle | D10.6.B | **Implemented; Care routes verified, Cycle record states unverified** |
| D10.6.E | Your Space and Settings | D10.6.B–D | **Implemented; grouped routes and Settings groups observed, no setting changed** |
| D10.6.F | Today, Planning and Insights | D10.6.A–E | **Accepted at focused runtime boundary** |
| D10.6.G | Remaining feature experience consistency | D10.6.B–F | **Accepted at source/focused/runtime boundary** |
| D10.6.H H1 | Modal inventory and comparative analysis | Accepted D10.6.B/G modal foundations; read-only source evidence | **Complete at documentation/comparison boundary; installed-app pixels unavailable** |
| D10.6.H H2 | Modal concept selection and authorized consolidation | H1 record; owner approved six modal families | **Owner-approved; recorded in decision register** |
| D10.6.H H3 | Shared modal implementation and integrated acceptance | H2; existing design-system modal/selection/picker infrastructure | **Implemented and focused-verified; installed-app visual acceptance remains pending** |
| D10.6.I1 | Product capability inventory and owner feedback register | Current source, accepted D0–D9/D10 records | **Current bounded documentation package; stop at owner review** |
| D10.6.I2 | Product ecosystem and information architecture concepts | Accepted I1 and owner review | **Owner-approved; Concept C selected, I5 authorized** |
| D10.6.I3 | Shared visual and interaction decisions | Owner-approved design contract | **Owner-approved; UX-R10 recessed capsule contract included** |
| D10.6.I4 | Global calendar and date experience | Owner-approved global preference and preservation rules | **Owner-approved; implementation in I5.E** |
| D10.6.I5.A | Shared foundations and application shell | I2–I4; existing architecture/components | **Implemented and focused/runtime verified** |
| D10.6.I5.B | Planning and Care workspaces | I5.A shell | **Complete at focused/runtime boundary** |
| D10.6.I5.C | Calendar, Schedule and Availability | I5.A/B shared foundations | **Complete at focused/runtime boundary; UX-R10 owner visual review remains in I5.G** |
| D10.6.I5.D | Your Space and hierarchical Settings | I5.A shared navigation | **Complete at focused/runtime boundary** |
| D10.6.I5.E | Global date-system integration | I5.A/C shared preference access | **Complete at focused/runtime boundary** |
| D10.6.I5.F | Application-wide refinement and Insights | I5.A–E | **Complete at focused/runtime boundary** |
| D10.6.I5.G | Integrated verification and owner review | I5.A–F | **G3 implementation in integrated verification; owner visual review pending** |
| D10.6.I5.G goal/period refinement | Owner-approved goal placement and unified Insights period card | I5.G implementation; existing date/goal owners | **Owner-accepted at visual review** |
| D10.6.H2–H3 | Modal concept approval and consolidation | H1; explicit owner selection before source change | **H2 approved; H3 implemented; D10.7 owner visual review remains open** |
| D10.7 | Integrated product-experience acceptance | Authorized D10.6 work | **Open; Cycle runtime, TalkBack and owner visual evidence remain outstanding** |
| Proposed D11 | Reports and Reflection discovery and delivery | Separate owner authorization required | **Proposal only; implementation not approved** |

## Phase 0 — Research findings

See [research.md](./research.md). This audit requires no library/platform API decisions. Current source evidence confirms the two owner observations and English-only localization coverage. User impact for scan order, route mental model, source discoverability, reminder mental models, forms and Care density remains partially hypothetical until journey review and visual/runtime evaluation.

## Phase 1 — D10.1 artifacts

- `ux-audit.md`: current screen/navigation inventory, issue register, patterns, strengths, seven-scenario map, prioritized backlog, approval decisions and coverage gaps.
- `acceptance-status.md`: D10.1 status and gates; D10 as a whole remains in progress.
- `quickstart.md`: read-only validation procedure and stopping boundary.
- `tasks.md`: bounded D10.1 audit/doc tasks only; future packages remain in the milestone table above.
- No data model or application contracts are needed for a read-only audit. No application source files are in the change set.

## Phase 2 — D10.2–D10.4 analysis artifacts

- journeys.md: seven source-grounded current journeys and proposed target journeys with uncertainty explicitly labeled.
- information-architecture.md: current/candidate IA, all four navigation-model comparisons, current and candidate dock/Quick Actions visibility matrices, route/back/architecture implications and owner decisions.
- interaction-review.md: proposed shared rules, DS-01–DS-12 register, prioritized D10.5 concept shortlist and tradeoffs.
- acceptance-status.md: separate D10.2, D10.3 and D10.4 criteria and status.
- No application code, design asset, app data, setting, permission, security control or emulator state is changed.

## Phase 3 — D10.5 owner-review artifacts

- design-concepts.md: prioritized visual/interaction concept board with alternatives, journey flows and open decisions; not a selected or approved design.
- journeys.md and information-architecture.md: supplemental Cycle journey/IA; unchanged seven owner scenarios are retained.
- No application source or runtime mutation is in scope. Owner decision is required to select concepts before D10.6.

## Phase 4 — D10.6.H H1 modal inventory and comparative analysis

- `modal-review.md`: stable IDs H-M01–H-M42, source-derived current-state evidence matrix, four current synthetic shared-widget captures, comparison board, inconsistency register, duplication map, candidate modal families, per-surface disposition and open owner decisions.
- `acceptance-status.md` and `tasks.md`: H1 criteria marked at source/documentation/comparison boundary; installed-app visual acceptance remains unverified and H2 tasks remain unstarted.
- The inventory records current root-sheet, picker-sheet, themed-dialog and direct backup-dialog profiles. H-M15 is a source-confirmed AlertDialog-in-sheet mismatch; accepted D10.6.B/G patterns are preserved. Temporary host test harness passed 4 render cases and was removed; PNGs remain under `docs/design/screenshots/d10h-modal-board/`. Host-font artifacts and lack of feature-specific/runtime captures are disclosed.
- No application source, screenshots, runtime data, owner preference, permission or security setting was changed. No visual acceptance is claimed while `FLAG_SECURE` is preserved.

## Phase 5 — D10.6.I1 capability inventory and owner feedback

- `product-capability-inventory.md`: CAP-001–CAP-048 mapped to current navigation, entry points, surfaces, scenario relationships, canonical owners, accepted/gated/deferred status and discoverability/competing routes.
- UX-R01–UX-R20 are recorded individually with owner-observed input, confirmable source facts and unresolved decisions separated. The prioritized I2 owner decision backlog covers ecosystem grouping, Care/Cycle, Planning/Goals, Calendar/Occasions/Reminders, Your Space/libraries, Insights/Reports, global settings/date experience and shared interaction policies.
- The ordered sequence is I1–I5, H2–H3, D10.7 and proposed D11. D11 is not approved for implementation. This phase changes documentation only and ends before I2/H2/D10.7.

## Phase 6 — D10.6.I2 product ecosystem and IA concepts

- `ecosystem-concepts.md`: Concepts A–C, comparative evaluation and visual shell sketches; all CAP-001–CAP-048 are mapped to primary/context destinations in each relevant architecture without changing owners.
- J1–J8 walkthroughs compare discovery, route transitions, return behavior, possible cost/confusion and sensitive boundaries. Care hub, tabbed and hybrid alternatives show Cycle disabled/no-consent, enabled/empty, enabled/populated and concealed synthetic states.
- A prioritized owner decision board gives a recommendation and tradeoffs without selecting an architecture. Established global date, Cycle Settings, Agenda Today-button and dock directions remain normative; I3 visual choices and I4 date rendering details are not started.
- This phase is documentation only and stops before implementation, H2–H3, I3–I5 or D10.7. D11 remains proposal-only.

## Project Structure

```text
specs/014-d10-product-experience/
├── spec.md
├── plan.md
├── research.md
├── ux-audit.md
├── modal-review.md
├── product-capability-inventory.md
├── ecosystem-concepts.md
├── acceptance-status.md
├── quickstart.md
├── tasks.md
└── checklists/
    ├── requirements.md
    └── ux.md

docs/product/ROADMAP.md
docs/product/ACCEPTANCE_CRITERIA.md
docs/development/DEVELOPMENT_PLAN.md
docs/development/HANDOVER.md
docs/design/SCREEN_INVENTORY.md
PROGRESS.md
```

## Risks and decisions

- Screenshots are unavailable while `FLAG_SECURE` remains enabled. No weakened security or screenshot workaround is permitted.
- Existing design docs contain historical R0 baselines. Current source and D0–D9 acceptance evidence take precedence; source-backed discrepancies are called out instead of silently rewriting historical records.
- Persian locale scope, calendar preference placement, Care selector semantics and any material route change need owner approval in later D10 packages.
- Production persistence, notification delivery, physical-device requirements and public release remain outside D10.1 and retain their existing mandatory status.

## D10.6/D10.7 acceptance execution

The D10.5 owner decision register and [UX Constitution](../../docs/design/UX_CONSTITUTION.md) are normative. D10.6.A–G are implemented sequentially with focused tests and runtime evidence recorded per package in `acceptance-status.md`. D10.7 reuses accepted D0–D9 and earlier D10 evidence, then verifies remaining installed flows, regression, format, analysis and APK builds. Do not reopen accepted evidence without a demonstrated regression.

## Stop condition

Stop at D10 acceptance. Production persistence, normal notification delivery and public distribution remain gated. Do not waive physical-device or security requirements. D10 cannot be marked fully owner-accepted until required owner visual review is completed through a FLAG_SECURE-safe method; do not capture screenshots by weakening security.

## G4 pixel geometry correction package

Scope: correct only the dock, Calendar grid/filter and Today compact badge rendering discrepancies reported after G3. Shared implementation ownership stays in the navigation dock, existing Calendar views/filter pill and active-calendar formatter. Acceptance proceeds through actual feature-path geometry tests and synthetic 393 dp boards, followed by full regression/analyzer/format/debug build and authorized managed hot restart plus safe interactions. Host-rendered boards do not substitute for installed-app pixel or owner acceptance. D10.7 remains open.
# D10.6.I5.G5 — Bounded implementation plan

This package refines only the existing secondary-page and shared-component flows named in the owner request. Implementation order: shared action/filter/date primitives; Agenda week header and compact event card; Public holidays groups; Reminders permission/creation/status; Calendar settings/source-sheet presentation; feature-path tests and host gallery. Existing repository/domain owners and permission flow remain unchanged.

Dependencies: feature 014's accepted G1–G4 and H3 records, repository-owned `together-ui-ux` standards, accepted D10 architecture, and existing session-scoped synthetic providers. Do not repeat audits, reopen modal consolidation or use integration runners against the owner emulator.

Acceptance boundary: full suite and checks pass, safe runtime interactions verify the current source, host goldens are inspected with test-font limits identified, and owner visual acceptance remains pending. Performance profiling is reported only when a profile-capable target can produce timing evidence.
