# Together UX Constitution

**Status:** Normative owner-approved D10 design policy, effective at D10.5 approval checkpoint 2026-12-24.  
**Scope:** D10 implementation and acceptance. These rules do not relax security, privacy, accessibility or accepted product behavior.

## Navigation

- Organize navigation around user intent rather than Flutter modules.
- Globally expose navigation only at the four permanent roots: Today, Calendar, Care and Insights. Secondary contexts and focused workflows use contextual Back/parent navigation.
- Use a floating dock with reserved, non-overlapping layout space on roots. Do not overlay bottom content.
- Keep global navigation distinct from contextual actions. Quick Actions is a four-action global menu: Log an action, Create reminder, Plan a moment, Remember something.
- The same control label must have the same meaning in every context. Quick Actions → Create reminder directly opens the existing general reminder editor.
- Write a message, Save an idea and Add an occasion remain available through clearly labeled local actions in Message Treasury, Saved Ideas and Calendar/Occasions.
- Segmented controls are for mutually exclusive peer states that switch in place. Page navigation is a clearly labeled link or row.
- Preserve supported destination state, selected dates, filters, scroll position and unfinished work. Parent context and Back behavior must be visible and predictable. Save, cancel, modal dismissal and Android Back must behave consistently.

## Page hierarchy and visual identity

- Preserve Together’s warm, minimal, editorial identity and shared tokens.
- Use one clear page identity. Avoid redundant headings, promotional subtitles, repeated descriptions and unnecessary summary cards.
- Prioritize meaningful content/actions over decorative chrome. Large editorial cards are reserved for genuinely prominent information; utility/navigation destinations use compact grouped rows.
- Reuse shared typography, spacing, color, radius, icon and component tokens. Keep the approved 24 dp page margins and 12 dp related-item spacing while adapting for compact widths and accessibility.
- Use primary-destination, collection and focused-workspace patterns appropriate to their user intent.

## Interaction

- Provide a clearly labeled primary action where appropriate; keep optional/destructive actions subordinate.
- Prefer short focused sheets for simple tasks and full pages for sustained or complex work.
- Preserve user input after validation errors. Keep dirty-state confirmation, save and cancel behavior consistent.
- Keep fields, validation feedback, submit/cancel controls and system-safe content reachable with keyboard and text scaling.
- Reuse grouped-list cards, destination/settings/status/control/destructive rows, section headings, dividers, record cards, local-create actions, editor footers and shared empty/unavailable states.
- Shared components respond to appearance changes, including while overlays are open.

## Trust, privacy and accessibility

- Never imply records, consent, availability or completed actions exist when absent.
- Distinguish empty, unavailable, uncertain, concealed and security-gated states.
- Preserve Cycle’s independent consent, concealment, retention, withdrawal and deletion behavior and its canonical Care ownership.
- Preserve optional application lock, mandatory background concealment and secure-window requirements.
- Keep accessible names and selected/disabled states meaningful, maintain focus order and touch targets, support text scaling and light/dark contrast, and retain RTL readiness.
- Production persistence remains closed and normal notification delivery disabled until their mandatory security gates pass. Permission does not activate delivery. FLAG_SECURE remains enabled.

## Approved decision register

| ID | Normative decision |
|---|---|
| DD-01 | N1 — roots-only global dock |
| DD-02 | Floating dock with reserved, non-overlapping layout space |
| DD-03 | Q1 — exactly four global Quick Actions |
| DD-04 | Primary destinations, collections and focused workspaces are distinct page patterns |
| DD-05 | Compact Calendar toolbar with secondary settings |
| DD-06 | Unified Care hub with dedicated feature pages |
| DD-07 | Grouped destination cards in Your Space |
| DD-08 | Grouped Settings cards with direct controls where appropriate |
| DD-09 | Reusable grouped-list pattern |
| DD-10 | Day-first Today hierarchy |
| DD-11 | Focused Planning collection and plan workspaces |
| DD-12 | Summary-first Insights dashboard |
| DD-13 | Unified reminder index, preserving separate canonical ownership |

Additional approved behavior: Quick Actions → Create reminder directly opens the existing general reminder creation editor through its canonical command flow. These decisions are bounded. They do not authorize feature expansion, data-owner changes, production-gate activation or public release.
