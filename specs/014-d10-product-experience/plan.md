# Implementation Plan: D10 — Product Experience & Design System Coherence

**Branch**: `014-d10-product-experience` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

D10 is an owner-approved product-experience milestone after accepted D0–D9 and before production security completion and feature freeze. D10.1–D10.6.G are complete at their recorded boundaries. D10.7 integrated acceptance is active; the full regression passes, both normal APK modes build, and the remaining acceptance limitations are full visual owner review, manual assistive-technology review and runtime Cycle record states.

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
| D10.7 | Integrated product-experience acceptance | D10.6.A–G | **In progress; suite/build pass, limited visual/assistive/Cycle evidence** |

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

## Project Structure

```text
specs/014-d10-product-experience/
├── spec.md
├── plan.md
├── research.md
├── ux-audit.md
├── acceptance-status.md
├── quickstart.md
├── tasks.md
└── checklists/requirements.md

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
