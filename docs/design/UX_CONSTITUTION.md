# Together UX Constitution

**Status:** Normative owner-approved D10 design policy. The D10.6.I2–I4 owner approval in the current execution supersedes conflicting D10.5 navigation and interaction decisions below.
**Scope:** D10 implementation and acceptance. These rules do not relax security, privacy, accessibility or accepted product behavior.

## Navigation

- Organize navigation around user intent rather than Flutter modules.
- The five permanent destinations are Today, Calendar, Plans, Care and Insights. Your Space remains a secondary personal-information, library and configuration destination.
- Show a genuinely floating five-destination dock only on primary destinations. Each destination receives equal, independent accessibility semantics and touch area. Use a compact selected-icon treatment without truncating labels, shrinking accessible text, or hiding accessible names.
- Do not place an opaque full-width dock panel behind the dock. Scrollable content can pass beneath the floating component, while the scroll extent reserves enough clearance to bring its final item completely above the dock.
- Hide the dock on focused secondary routes, details/editors, Settings, authentication and keyboard-focused editing. Preserve destination state, selected dates, filters, scroll position and unfinished work. Parent context and Back behavior must be visible and predictable.
- There is no permanent global FAB or action menu. Place creation beside the content it affects: contextual dashboard actions, one meaningful primary action in an empty collection, header action in a populated collection, or selected-date actions in Calendar. Preserve Log action, Create reminder, Plan a moment and Remember something through discoverable contextual entry points and existing canonical editors. Do not duplicate or strand a creation capability.
- A contextual FAB is allowed only in a genuinely justified focused workflow, never as the default collection action or in competition with the floating dock.
- Header/action layout has two approved forms: (A) title and action on one row when measured space permits; (C) full-width title followed by full-width action when it does not. Choose using actual available width and text scale. Do not ellipsize, shrink fonts or clip meaningful text; let content-driven geometry wrap. Never show duplicate empty-state and header creation actions.
- Segmented controls/tabs are mutually exclusive peer states that switch content in place. They must not disguise pushed navigation routes. Destination navigation is separately labeled. Preserve supported state and predictable save, cancel, dismiss and Android Back contracts.
- Calendar exposes a visible Schedule action to a dedicated secondary Schedule workspace; Calendar does not gain Schedule peer tabs. Schedule groups Occasions and unified Reminders under Scheduled moments, and Availability and Calendar sources under Time management. Calendar source configuration remains user-controlled and read-only.
- Plans is a root workspace with true peer tabs Plans and Goals. Goals are independent canonical definitions, not plan tasks; aggregate progress is an Insights projection of effective Recorded Actions.
- Care is a root workspace with true peer tabs Overview, Care Kit and Activities, each showing its actual supported content. Activity Library remains one canonical collection and can also be opened from Your Space.
- Cycle is a dedicated focused Care workspace. Its existing overview, record management, history and settings remain Care/Cycle-owned. Global Settings offers direct access to the same Cycle configuration surface; local Care access remains.
- Settings is a compact grouped navigation index with dedicated focused pages: Personalization (Appearance), Calendar (global calendar preference and current source/access controls), Notifications, Care (Cycle settings), Privacy & data (Privacy & security, Data management), and Information (About Together). Do not add unsupported settings to fill a group.
- Gregorian/Jalali is one global preference owned through Settings → Calendar and consumed consistently by user-facing date projections, including Cycle and Insights. Presentation conversion must never rewrite canonical dates, recurrence anchors, scheduled occurrence times or instants. Calendar basis remains independent of language/locale.
- Insights retains month navigation for the relevant consistency/calendar experience. Investigate existing period controls and Monthly Reports separately; do not add redundant navigators or redesign Reports under this approval.

## Page hierarchy and visual identity

- Preserve Together’s warm, minimal, editorial identity and shared tokens.
- Use one clear page identity. Avoid redundant headings, promotional subtitles, repeated descriptions and unnecessary summary cards.
- Prioritize meaningful content/actions over decorative chrome. Large editorial cards are reserved for genuinely prominent information; utility/navigation destinations use compact grouped rows.
- Reuse shared typography, spacing, color, radius, icon and component tokens. Keep the approved 24 dp page margins and 12 dp related-item spacing while adapting for compact widths and accessibility.
- Use primary-destination, collection and focused-workspace patterns appropriate to their user intent.
- Refine existing theme tokens rather than creating a parallel system. Root-title direction is 32–34 sp; focused workspace title 26–28 sp; section heading 18–20 sp; item title about 16 sp; body 15–16 sp; support copy 13–14 sp. Actual scale remains accessibility-aware.
- Use a coherent spacing scale beginning with 4, 8, 12, 16, 24 and 32 dp. Correct crowded repeated rows/cells, including Agenda date cells.
- Use shared tonal surfaces and subtle grouped separators. Semantic icon colors and supporting text must retain readable light/dark contrast across the entire application.
- Counts remain only when they communicate meaningful state, totals, readiness or progress. Remove decorative pills and redundant zero counts; never fabricate or badge a meaningless count.
- Secondary navigation uses clear labels and visible action affordance. Prefer specific labels (for example “All plans”, “All events” or “Activity history”) when they state the destination better than generic “View all”.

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
- Treat menstruation naturally and respectfully, never as inherently secret or shameful. Show concealment or lock language only when the user’s actual privacy state requires it; never expose Cycle information contrary to current settings.
- Preserve optional application lock, mandatory background concealment and secure-window requirements.
- Keep accessible names and selected/disabled states meaningful, maintain focus order and touch targets, support text scaling and light/dark contrast, and retain RTL readiness.
- Production persistence remains closed and normal notification delivery disabled until their mandatory security gates pass. Permission does not activate delivery. FLAG_SECURE remains enabled.

## Approved decision register

| ID | Normative decision |
|---|---|
| DD-01 (superseded 2026-12-24) | Five roots: Today, Calendar, Plans, Care and Insights |
| DD-02 (refined 2026-12-24) | Genuinely floating five-destination dock on roots only; no opaque full-width panel; content scrolls beneath with sufficient end clearance |
| DD-03 (superseded 2026-12-24) | Remove permanent global FAB/Quick Actions menu; preserve creation through contextual actions and canonical editors |
| DD-04 | Primary destinations, collections and focused workspaces are distinct page patterns |
| DD-05 (refined 2026-12-24) | Calendar stays a primary date/event destination with compact Month/Year controls and a visible Schedule route, not Schedule peer tabs |
| DD-06 (superseded 2026-12-24) | Care peer tabs: Overview, Care Kit and Activities; each tab shows real content |
| DD-07 | Grouped destination cards in Your Space |
| DD-08 (refined 2026-12-24) | Compact grouped Settings index; dedicated configuration pages including global Calendar and direct Cycle settings access |
| DD-09 | Reusable grouped-list pattern |
| DD-10 | Day-first Today hierarchy |
| DD-11 (refined 2026-12-24) | Plans is a root workspace with true Plans/Goals peer tabs; focused plan workspaces remain |
| DD-12 (refined 2026-12-24) | Summary-first Insights; measured goal progress, action history and relevant consistency month navigation remain visible |
| DD-13 | Unified reminder index, preserving separate canonical ownership |

| DD-14 | Calendar → Schedule dedicated secondary workspace groups Occasions/Reminders and Availability/Calendar sources |
| DD-15 | Your Space is secondary with approved About her, Your library, Quick access and Application groups |
| DD-16 | Contextual creation and responsive action layouts follow the rules above; no capability is removed |
| DD-17 | Gregorian/Jalali is a global preference, consumed across all user-visible date projections without rewriting canonical schedule data |
| DD-18 | Month navigation is available for the relevant Insights consistency/calendar experience, with no redundant navigators |
| DD-19 | Approved calendar navigator is a recessed capsule matching the application canvas background within a containing card; shared across compatible Calendar, Insights and picker controls |
| DD-20 | Counts, icons, separators, spacing, titles and navigation affordances follow the shared visual rules above |

The 2026-12-24 owner approval is normative and supersedes the conflicting D10.5 proposals. It does not change canonical data ownership, security/privacy requirements, production gates or release approval.

## Owner-approved I5 architecture amendment — 2026-12-24

The latest owner-approved five-root architecture and interaction contract in feature 014 supersedes conflicting older D10.5 four-root/FAB/Care-hub statements. The normative source is [the feature decision register](../../specs/014-d10-product-experience/decision-register.md). This amendment preserves all unaffected requirements, canonical owners, privacy and production gates. Calendar, Plans, Care, Settings and global date details are summarized in that register and implemented only through approved I5 packages.

### I5.E evidence note — 2026-12-24

The established Settings → Calendar preference is consumed by one application-level scope and retained under `together.calendar.dateSystem`. Visible dates and supported pickers use the selected calendar, while canonical storage, event instants, recurrence basis and scheduled occurrences remain unchanged. I5.E evidence and remaining I5.F/G work are recorded in feature 014 acceptance status.

### I5.F refinement evidence — 2026-12-24

Grouped-list separators use the shared semantic border color at reduced opacity so related rows remain grouped without a hard divider. Neutral icons follow the active theme foreground; fixed pastel tiles may retain dark ink where that is the high-contrast foreground. Privacy/security copy should be concise while retaining every security and availability disclosure. Secondary destination actions pair an explicit destination label with an obvious interactive affordance. Counts remain only when their state/total/readiness/progress meaning is clear; zero and filtered totals must not imply unmeasured records. Today/Calendar/Plans/Care/Insights creation remains contextual to its owning content. Insights consistency uses its existing selected reporting-period navigator; no duplicate period controls are added.

### I5.G verification note — 2026-12-24

At compact width and 2× text, keep the five independently accessible root destinations in one equal-width row and allow labels to wrap naturally. Do not trade accessibility for a second dock row, truncation or smaller text. The 320 dp/2× Planning route now passes the no-overflow regression. The source-derived light/dark UX-R10 comparison in `docs/design/evidence/d10i5-uxr10/` is review material, not installed-app pixel or owner acceptance.

### I5.G owner correction note — 2026-12-24

UX-R10's recessed Calendar capsule is owner-accepted and preserved. The remaining owner visual corrections use a genuinely rounded floating dock with the approved dark/light surfaces, shared rounded Plans/Care segment controls, compact filled Schedule action, exact grouped Settings categories, selectable Appearance rows, explicit semantic dark-mode icon colors and measured A/C action placement. Empty collections retain one primary creation action; ordinary Settings rows have no divider line; counts remain only for measured meaningful state. Implementation evidence and the remaining focused visual review are recorded in `specs/014-d10-product-experience/acceptance-status.md`. Source-derived visuals and host-widget tests do not count as installed-app visual acceptance.
