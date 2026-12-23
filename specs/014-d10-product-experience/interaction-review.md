# D10.4 — Design system and interaction consistency review

**Status:** D10.4 analysis accepted at 7d1926a. The proposals below are the review record; D10.5 decisions and the UX Constitution are now normative and take precedence over any conflicting candidate wording.
**Identity to preserve:** warm neutral surfaces, sage/blue/cream accents, editorial typography, humane copy, offline-first privacy, restrained motion and canonical user control.

## Proposed consistency rules

| Area | Proposed rule for concept review | Current evidence / boundary |
|---|---|---|
| Page hierarchy and typography | Every page should communicate one title, one short purpose where needed, one primary task and a clearly subordinate body. Avoid repeating a page title/purpose in an oversized summary unless the summary adds decision value. Distinguish page title, section heading, supporting label and body consistently. | Shared type styles exist; page-level order/density varies. Redundant copy remains a screen-by-screen review question. |
| Density and spacing | Use shared 24 dp page margins, 12 dp gaps between sibling cards/sections, and consistent section rhythm. Compact secondary metadata should not compete with page actions. Prefer content-sized rows and measured growth at large text. | Existing guidance/tokens support this; full visual comparison is unavailable under FLAG_SECURE. |
| Segmented controls and tabs | Use a segmented control only for mutually exclusive peer states that switch in place and preserve a stable page identity. Use navigation/list rows for destinations that push a page. Do not make a persistent configuration preference visually equal to a frequent view/navigation control without a deliberate reason. | Calendar currently puts view and date-system controls together; Care segment opens a page; Insights period selector changes report period. |
| Toolbars and configuration | Put frequent navigation controls near the content they govern; put persistent preferences in an explicit settings/overflow/source-control surface with a visible current state. Maintain back/context/title order on secondary pages. | Calendar sources and date-system controls have separate contexts; proposed grouping/placement needs concepts. |
| Primary/secondary actions | One primary action per task state; destructive and optional actions remain subordinate, explicit, and labeled. Global Quick Actions must not visually compete with page-specific save/add/complete actions. | Shell-level FAB remains present in most nonmodal contexts; exact relevance varies. |
| Cards and collections | Cards should express one record or one coherent summary. Use consistent title/metadata/action order; avoid stacking summary cards that repeat information already visible immediately below. Empty cards should state what is absent and provide one relevant next step only when safe. | Reusable cards/empty states are established. Density and redundancy are hypotheses to validate per route. |
| Forms and validation | Preserve field order across create/edit; label optional vs required; show validation beside the affected field and provide corrective feedback without losing entered data. Save/cancel semantics and dirty-state confirmation should be consistent. | Existing forms include sheets and full pages; D9 has focused keyboard/validation evidence for Special Plan only. |
| Full-page vs modal editors | Use a page for sustained, multi-section or navigable work; use a root modal for short focused entry/detail tasks. A control that navigates to another destination should not masquerade as an in-place tab. Modal dismissal must preserve explicit save/cancel meaning. | Current approved modal helper covers shell. Categorization is present but keyboard/context evidence is uneven. |
| Sheets, dialogs, confirmations | One shared root-modal layer; title, consequence, primary/secondary action order and dismiss behavior consistent. Destructive confirmations should name the affected record and consequence. Avoid stacking modal transitions without a clear parent return. | Root helper and shared dialog components exist; retain them. |
| Empty and populated states | Empty state explains the specific collection and offers the relevant user-controlled action; populated state foregrounds the next meaningful decision. Never imply records or actions exist when none were recorded. Distinguish unavailable, gated, uncertain and truly empty. | Honest empty/gated states are an established strength; Today/Agenda no-false-action acceptance is preserved. |
| Keyboard and scrolling | When keyboard appears, preserve focused field, validation, submit/cancel and system-safe content. Hide global navigation if needed only with a deliberate viewport rule; avoid residual dock padding. Keep bottom actions reachable by scroll and at accessibility text sizes. | Dock hides with keyboard; many pages reserve dock inset; comprehensive route-level runtime evidence is unavailable. |
| Semantic color and appearance | Use semantic color tokens for selected, warning, unavailable, destructive and category states in both themes; never rely on hue alone. Preserve warm identity and contrast pairs. | Shared tokens and light/dark tests exist. No D10.4 screenshot comparison was possible. |
| Accessibility | Interactive controls keep stable accessible names, selected/disabled state, logical focus order and target size. State changes (dock/context/modal visibility) should be predictable to assistive technology. | Shared accessibility tests and semantics exist; full TalkBack route evidence is still missing. |
| Responsiveness | Preserve 24 dp margins, equal semantic columns where required and content-driven vertical growth. At large text, avoid fixed-height/aspect-ratio overflow; ensure modal footer and dock do not cover content. | Existing repo rules and D9 tests support these requirements; proposed changes must retain them. |
| Localization readiness | Keep strings localizable, avoid embedded English-only assumptions in icons/position, and preserve RTL-aware order and calendar date-system clarity. Adding a locale requires an owner decision and separate acceptance. | English is the only registered locale; this review does not authorize Persian translation. |

## Consolidated design-system improvement register

| ID | Root issue | Proposed coherent rule | D10.2/3 journey affected | Priority | Confidence / approval |
|---|---|---|---|---|---|
| DS-01 | UX-001 Calendar controls | Visually separate common view navigation and persistent date-system preference; maintain visible state for both. | Occasions, reminders, shared time | P1 | Source-confirmed hierarchy issue; placement requires owner approval. |
| DS-02 | UX-002 Care selector | Peer selector must switch peer content in place; otherwise render as explicit navigation. | Thoughtful activities | P1 | Source-confirmed mismatch; semantics require owner choice. |
| DS-03 | UX-003 shell navigation | Define consistent root/context/page/modal and Back contracts; make selected context perceptible. | All seven | P1 | Route structure confirmed; confusion hypothesis. |
| DS-04 | Dock / Quick Actions | Specify visibility and task relevance by context; one clear primary action, safe insets, keyboard and modal rules. | All seven; strongest in J1/J2/J5/J6/J7 | P1 | Current behavior source-confirmed; candidate policy awaits D10.5. |
| DS-05 | UX-004 to UX-006 labels and ownership | Explain general vs message-linked reminders, recorded action vs activity, and source/settings ownership where users act. | Activities, reminders, action review | P2 | Content/IA opportunity; user interpretation unmeasured. |
| DS-06 | UX-007 localization scope | Define locale and calendar terminology contract before localization work; keep RTL-ready shared components. | Calendar, all routes | P2 | English-only is confirmed; desired language is owner decision. |
| DS-07 | UX-008/009 scan density | Establish page purpose → summary (only if useful) → primary action → content order; remove no content without journey evidence. | Preparation, activities, personal records | P2 | Hypothesis; no pixel audit performed. |
| DS-08 | UX-010 form modes | Consistent page-vs-modal threshold, keyboard, validation, dirty cancel and action footer rules. | J1/J2/J4/J5/J6 | P2 | Pattern exists, evidence uneven. |
| DS-09 | UX-011 accessible states | Consistent semantics, focus, contrast and reachable controls under TalkBack, RTL, themes, large text and keyboard. | All seven | P2 | Evidence gap; not an observed defect. |
| DS-10 | Owner observation: Cycle absent from proposed IA | Keep optional Cycle under Care, with privacy-safe overview and explicit routes to details/history, record management and settings. Do not duplicate consent, concealment or deletion elsewhere. | Supplemental J8 | P1 | Omission in candidate map confirmed; placement is a concept decision, not a feature defect. |
| DS-11 | Owner observation: global Quick Actions is broad | Treat global actions as a small, predictable quick-capture set or explicitly grouped menu; route other creation to clearly labeled owner destinations. | J1/J4/J5/J7 and all shell contexts | P1 | Seven actions and mixed route semantics are source-confirmed; “oversized” is a product-owner observation, not a measurement. |
| DS-12 | Owner observation: Your Space/Settings grouping | Group related rows within shared collection cards; retain every named feature, setting, gate disclosure and control. | J3/J4/J7 and settings journeys | P2 | Individual destination cards and current headings are source-confirmed; scan inefficiency is an owner-observed hypothesis. |

## Proposed concept shortlist for D10.5

1. **Calendar hierarchy:** a focused month/year navigator plus a lower-emphasis, persistent date-system setting (two viable placements to compare).
2. **Care navigation semantics:** in-page peer tabs versus explicit “Open Activity Library” route with context/back affordance.
3. **Shell navigation policy:** compare persistent dock, roots-only dock and context-dependent policy; compare fixed/floating presentation; use the complete visibility matrix in information-architecture.md.
4. **Context identity:** Planning and Your Space title/back treatment with state-preserving transitions between root and secondary context.
5. **Reminder wayfinding:** distinct creation language and a clearly explained management location for general and message-linked reminders, without changing record ownership.
6. **Action vocabulary:** align Quick Log, Activity History, Little moments and Insights labels around capture, review and aggregate intents.
7. **Page hierarchy baseline:** reusable title/purpose/action/section ordering, validated on Today, Care, Calendar, Insights, Your Space and Settings while retaining current identity.
8. **Form and overlay baseline:** one decision framework for sheet vs page, root-modal behavior, keyboard/reachability, cancel and destructive confirmation.

These are concept briefs, not selected designs. Owner disposition should be recorded per concept with scope, affected accepted behavior, tradeoffs, accessibility plan and runtime acceptance boundary before D10.6.

## Alternatives and tradeoffs

- **Persistent dock:** highest root visibility and continuity; most persistent space cost and possible competition on secondary pages.
- **Top-level-only dock:** strong focused work and less chrome; nested cross-feature navigation needs an explicit alternative.
- **Context-dependent dock:** can fit task intent; adds policy complexity and potential unpredictability.
- **Fixed nav:** stable position and targets; reserves space.
- **Floating nav:** preserves open canvas and brand cue; needs rigorous inset/occlusion/gesture review.
- **One reminder index:** may improve later discovery; risks collapsing semantics unless type and canonical source remain explicit.
- **One activity entry:** reduces duplicate route concepts; may remove useful Care-context access.
- **Persian locale:** could make date-system capability more coherent for Persian readers; requires owner-defined translation, terminology and calendar behavior rather than assumption.
