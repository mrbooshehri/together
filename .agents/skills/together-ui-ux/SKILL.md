---
name: together-ui-ux
description: Apply Together's accepted visual, interaction, accessibility and verification standards to Flutter UI work.
---

# Together UI/UX

Invoke this skill for any user-facing Flutter change, review, visual correction, component, form, navigation or interaction work.

## Authority and scope

1. Read root `AGENTS.md`, `AUTONOMOUS_DEVELOPMENT.md`, `DEVELOPMENT_STRATEGY.md`, `.specify/memory/constitution.md`, `DESIGN.md`, and the active approved Spec Kit requirements.
2. Accepted Together product, architecture, privacy, security, owner and Spec Kit decisions take precedence over generic design advice, Material defaults, or Impeccable suggestions.
3. Use Impeccable as supplementary design expertise when relevant. Do not use it to authorize an architecture change.
4. Work only within the active bounded deliverable. No arbitrary redesign, new features, duplicate repositories, privacy exceptions, or production-gate activation.
5. Preserve canonical data ownership and existing route, draft, Back, save, cancel, consent, concealment and deletion contracts.

## Implementation standards

- Prefer existing Together shared tokens and components. Improve shared components centrally instead of copying their styling into pages.
- Follow Material Design 3 and current Flutter accessibility practices while preserving Together's accepted visual identity and native platform behavior.
- Keep layouts content-driven and responsive. Support safe-area widths, text scaling, RTL readiness, keyboard-visible editing, semantics, focus order, and accessible touch targets.
- Preserve light/dark semantic contrast. Do not substitute arbitrary colors or rely on null/default icon foregrounds where semantic color is required.
- Use the four documented Together card families and central iconography mapping. Mutually exclusive peer selections use the shared traveling selection component; the selected dock background covers the complete item, not an icon-only circle.
- Calendar's full-width Month/Year traveling selector sits immediately above and outside the shared calendar card, with both segments equal width and both outer edges aligned to the card. The card contains the period navigator and reserved body only. Size the shared body from the current Month rows and complete 3×4 Year grid; at comfortable normal scale it is about 264 dp, with row spacing distributed across five rows or compacted across six. Keep filters and Coming up outside the card and stable through mode changes. Year uses equal 60–64 dp normal-scale tiles when full measured labels fit; allow content-driven growth for actual text needs.
- Keep informational/empty-state card icons and titles in one horizontal heading row. Supporting copy follows underneath, then any creation action. Apply this through `TogetherEmptyState` and preserve intentional feature-specific tonal treatments.
- Before changing a selection control, classify it as mutually exclusive peer state, a multi-select/filter, or an option/record picker. Peer-state controls use one persistent traveling selection surface. Preserve the parent workspace and indicator element across updates; changing a `PageStorageKey` with the selected tab is a regression. Ordinary filters, checkboxes and category-card pickers retain their own selection semantics.
- The floating dock's normal geometry is a 64–68 dp rounded capsule, five equal stable hit regions, 24 dp selected and 21–22 dp unselected icons, 11–12 sp labels and 5–6 dp icon/label spacing. One traveling selection surface fills the complete selected slot edge-to-edge, including outer corners that match the capsule radius, and is clipped by the outer capsule. There is no inner horizontal inset or icon-only selection circle. Allow content-driven height growth for readable wrapped labels.
- Calendar filters use a balanced equal-column grid: 3×2 when measured labels fit, 2 columns when width/localization/text scaling requires it. Each visible pill is about 42 dp high with an accessible target of at least 48 dp; gaps are 8 dp. Selected pills use sage plus dark ink, never black. Keep category dots and labels visible. The grid remains outside the shared card, does not use travel animation, and consistently filters Month, Year and Coming up.
- Respect reduced-motion settings. Prefer Flutter animation primitives already used by Together; avoid adding dependencies without explicit review.
- Label current-state defects as defects or unresolved review items, never as intended standards.

## Verification gate

Passing widget or unit tests alone does not establish visual quality. For changed user-facing behavior, use proportional evidence: focused tests, responsive/text-scale checks, both themes, accessibility semantics, actual tap/navigation/keyboard behavior, and safe runtime inspection when required by the active deliverable. Keep host renderings, accessibility hierarchy, emulator observation and owner visual acceptance clearly distinct. Preserve `FLAG_SECURE`; never use a screenshot bypass or destructive emulator test procedure. Run formatting, analysis and required tests. Report gaps honestly.

## References

- [Visual standards](references/visual-standards.md)
- [Component standards](references/component-standards.md)
- [Interaction standards](references/interaction-standards.md)
- [Motion standards](references/motion-standards.md)
- [Acceptance checklist](references/acceptance-checklist.md)
- Root `DESIGN.md` for the concise design contract.
- `docs/design/DESIGN_SYSTEM.md` and `docs/design/UX_CONSTITUTION.md` for accepted patterns and precedence history.
- `specs/014-d10-product-experience/acceptance-status.md` for current D10 status and owner review boundaries.


### Typography and Today dashboard

Use Together's bundled DM Sans/Vazirmatn semantic typography system and keep the fonts offline with their licenses. Preserve Persian/Arabic glyph fallback, mixed-script bidi and accessibility scaling. For Today, use the shared time-led agenda and upcoming-event record components, and a date-grouped journal over canonical Recorded Actions. Preserve existing query/order/visibility and action semantics. Dock press feedback must be clipped and distinct from traveling selection. See the visual, component, interaction, motion and acceptance references for measurable checks.

### Calendar detail and reminder refinement

For Calendar details, use one full localized date/time group, keep source secondary, and retain only supported notes/actions; external events stay read-only. Occasion cards are date-led and must not invent recurrence. Reminder status is conditional on both the existing delivery gate and Android permission. Keep MessageReminder under Message Treasury. Build Coming up only from derived, resolvable occurrences grouped by stable reminder-definition ID; use deterministic order, exact in-card expansion and no language that implies delivery while the gate is closed. Consult the current feature-014 acceptance rows and this skill's component, interaction, motion and acceptance references.
