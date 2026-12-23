# D10.5 — Accepted product-owner decisions

**Status:** Accepted normative requirements.  
**Approval source:** Owner authorization at the start of D10.6/D10.7 execution, 2026-12-24.  
**Authoritative policy:** [Together UX Constitution](../../docs/design/UX_CONSTITUTION.md).

| Decision | Required outcome |
|---|---|
| DD-01 | N1: global dock appears only on Today, Calendar, Care and Insights roots. Hide on every secondary context and focused workflow. No ad hoc visibility exceptions. |
| DD-02 | Retain a floating dock and allocate layout space so it does not overlap content. Respect system navigation, safe areas, compact width, large text and keyboard. Remove obsolete dock padding on hidden pages. |
| DD-03 | Global Quick Actions has exactly four actions: Log an action, Create reminder, Plan a moment and Remember something. |
| DD-04 | Use primary destination, collection and focused-workspace page patterns with clear local hierarchy/actions. |
| DD-05 | Calendar uses a compact Month/Year toolbar and a lower-emphasis Calendar settings action. Show Gregorian/Jalali state, preserve date mapping and existing source/Agenda/filter/occasion/reminder behavior. |
| DD-06 | Care is a unified hub with dedicated focused destinations for Care Kit, Activity Library and Cycle. Remove tab-like controls that push pages. |
| DD-07 | Your Space uses grouped destination cards and contains About her, Message Treasury, Saved Ideas, Activity Library, Availability, Activity History and Settings. |
| DD-08 | Settings uses Personalization, Privacy & security, Notifications & calendar, and Data & information groups; preserve all controls, disclosures and gates. |
| DD-09 | Implement a reusable grouped-list pattern for compact, accessible related navigation and setting rows. |
| DD-10 | Today is day-first: actual schedule/Agenda, thoughtful suggestion, Looking ahead, Your Plans, recent recorded moments. |
| DD-11 | Planning uses a focused collection and contextual plan workspaces; preserve canonical plan calculations and origin-aware save/cancel. |
| DD-12 | Insights is summary-first, preserving metrics, goals, history and reports while avoiding repeated explanatory copy and relationship scoring. |
| DD-13 | A unified, privacy-safe reminder index projects General and MessageReminder records with explicit type and canonical owner; never merge repositories or duplicate message content. |
| DD-03a | Quick Actions → Create reminder opens the existing general reminder creation editor directly. It does not first open the collection. |
| DD-03b | Write a message, Save an idea and Add an occasion remain available through local actions in Message Treasury, Saved Ideas and Calendar/Occasions. |

## Binding constraints

The exact UX constitution is in docs/design/UX_CONSTITUTION.md. In summary: human-centered offline-first Together identity, canonical data owners, stable Back/return semantics, no false records/actions/consent/availability, Cycle privacy lifecycle, accessibility and RTL readiness, production persistence closed, notification delivery disabled, secure-window protection unchanged, synthetic data only and no destructive emulator operations.

No decision authorizes unrelated feature work or overrides any existing security, privacy, consent, persistence, notification or release gate.
