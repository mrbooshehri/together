# D10 — Normative owner decision register

## D10.6.I5.G3 owner-approved visual refinements — 2026-12-26

These decisions amend only dock, Calendar geometry/filter and Today empty-card presentation. They preserve all unrelated accepted architecture and behavior.

| ID | Normative decision |
|---|---|
| G3-DD-01 | The floating five-destination dock uses a 64–68 dp normal-scale capsule and one persistent traveling surface that fills the complete selected slot, including either outer end with a matching outer-capsule corner radius. There is no horizontal selection inset. Retain the dark capsule, sage selection, accessible labels/touch targets, stable equal slots, overlay/scroll-clearance behavior and reduced-motion handling. This supersedes G2's inset selection surface and 27 dp selected-icon target; selected icon reference is 24 dp, unselected 21–22 dp, label 11–12 sp and icon-label gap 5–6 dp. |
| G3-DD-02 | Calendar Month/Year is a full available-width selector aligned edge-to-edge with the shared card's content bounds, with two equal segments and remains outside the card. Other segmented controls are full-width only when their parent layout says they are full-width. |
| G3-DD-03 | Month and Year use one compact responsive calendar body. At comfortable normal scale, approximately 260–280 dp is the reference; Month rows distribute the available height across the actual five or six weeks and the Year grid uses four balanced rows. Responsive text/localization may grow geometry; content is never clipped or shrunk. |
| G3-DD-04 | Calendar's six event filters use equal-width balanced rows: three columns by two rows at comfortable width, adapting to two columns for compact space/localization/accessibility text. Chip visible height is about 42 dp with an accessible target of at least 48 dp, dots retain category colors, selected state is semantic sage with dark ink, and no separate legend or horizontal scroll is used. G2's irregular intrinsic wrapping is superseded. |
| G3-DD-05 | Today informational/empty cards use the existing shared horizontal icon-and-title heading pattern where an icon is meaningful, with supporting information and contextual action underneath. The actual Today empty-schedule path must use that component. |

G2's earlier dock dimensions/inset, intrinsic filter wrapping and calendar-height implementation remain historical. G3-DD-01 and G3-DD-03/04 are the active visual contracts for these specific surfaces.

**Status:** D10.6.I2–I4 owner-approved, 2026-12-24. Normative for I5 A–G.
**Authority:** The latest owner prompt supersedes conflicting D10.5 decisions; see [UX Constitution](../../docs/design/UX_CONSTITUTION.md). This register does not alter canonical data owners or security gates.

| ID | Normative decision |
|---|---|
| DD-01 | Five permanent destinations, in order: Today, Calendar, Plans, Care, Insights. Your Space is a secondary management context. |
| DD-02 | Genuine floating five-slot dock on roots only; equal independent accessible targets; no opaque full-width dock panel; content may scroll beneath with full end clearance. Hide on focused secondary routes and keyboard editing. |
| DD-03 | Remove the permanent global FAB/action menu. Preserve all existing creation capabilities through contextual owner-local actions and canonical editors. |
| DD-04 | Keep primary destinations, collections and focused workspaces distinct; Back/origin and retained state are predictable. |
| DD-05 | Calendar is date/event-focused with compact Month/Year controls and a visible Schedule action opening a dedicated secondary workspace; no Schedule peer tabs. |
| DD-06 | Care has true in-place peer tabs Overview, Care Kit and Activities, each showing real content. |
| DD-07 | Your Space is secondary and grouped as About her, Your library, Quick access, Application. Activity Library has one canonical collection and two useful entries. |
| DD-08 | Settings is a compact grouped navigation index with dedicated focused settings pages for Appearance, Calendar, Notifications, Cycle settings, Privacy & security, Data management and About Together. |
| DD-09 | Use reusable grouped-list, responsive action, row and collection patterns; meaningful text wraps without truncation/shrinking/clipping. |
| DD-10 | Today remains day-first: actual Agenda, relevant suggestion, upcoming, Planning entry and recent Recorded Actions. Suggestions/preparation do not imply recorded actions. |
| DD-11 | Plans is a root workspace with true in-place Plans and Goals tabs. Plan workspaces remain intact; Goals are canonical independent records. |
| DD-12 | Insights is summary-first. It shows aggregate goal progress derived from effective Recorded Actions and offers month navigation in the relevant consistency/calendar experience. |
| DD-13 | Unified Reminders remains a privacy-safe read projection over distinct General and MessageReminder owners; no duplicate repository/content/occurrences or automatic message sending. |
| DD-14 | Schedule groups Occasions and unified Reminders under Scheduled moments; Availability and Calendar sources under Time management. External events stay read-only. |
| DD-15 | Cycle is a dedicated focused Care workspace with existing overview, record, history and settings capabilities. Global Settings links to the same Cycle-owned settings surface; Care retains local access. |
| DD-16 | Gregorian/Jalali is one global Settings → Calendar preference and applies consistently to user-facing dates, Cycle and Insights included. Presentation conversion must not rewrite canonical dates, recurrence anchors, scheduled occurrence times, instants or historical identities. |
| DD-17 | UX-R09 must distinguish dashboard period controls, consistency calendar and Monthly Reports. No redundant navigators or Reports redesign. D11 Reports and Reflection is proposal-only. |
| DD-18 | Responsive title/action patterns: one row if both naturally fit; otherwise full-width title then full-width action. No standalone small second-row action. One creation action per empty/populated state. |
| DD-19 | Keep meaningful counts only; remove decorative/redundant zero counts. Use readable theme-aware semantic icons, subtle group separators and clear destination affordances across the application. |
| DD-20 | UX-R10 period navigation capsule is one rounded compound control with canvas-background semantic fill, recessed in its parent surface; no raised fill, prominent border, elevation or shadow. Apply to compatible Calendar, Insights and date-picker navigators. Independent arrows retain accessible/pressed/focus/disabled behavior; synthetic light/dark comparison and owner visual acceptance are required. |
| DD-21 | Keep Together’s warm minimal editorial identity and existing token system. Typography directions are mapped to current roles and accessibility scaling; spacing uses 4/8/12/16/24/32 dp relationships. |

## D10.6.I5.G owner-approved refinement — current

The following refinements are normative for the latest I5.G correction package and supersede only the earlier selected-icon-circle treatment and generic peer-selection motion detail. All other owner-approved architecture and modal decisions remain unchanged.

| ID | Normative decision |
|---|---|
| G-DD-01 | The floating dock selection surface covers the complete selected destination (icon and label) as one dark-sage rounded surface. Selected icon and label use the sage foreground; inactive icon/label remain muted but accessible. Five equal slot widths and positions remain stable. The previous small selected-icon circle is explicitly superseded. |
| G-DD-02 | Mutually exclusive selections use one traveling surface with 300 ms ease-out motion, smooth foreground transition and gentle dock icon scaling. A rapid change retargets from the current rendered location. No first-render animation; reduced-motion platform/media settings make the transition immediate. The decoration has no separate semantics and never intercepts input. |
| G-DD-03 | Shared semantic icons use the vendored Lucide identifiers through `TogetherIconography`; component mappings are centralized and tested. Existing state/category and platform-specific symbols retain their semantic role. |
| G-DD-04 | Cards use informational/empty, record, feature-destination and featured-summary families. Card geometry is parent-owned under one 24 dp gutter; content padding uses established 16–20 dp tokens, heights are content-driven, and pastel emphasis is reserved for meaningful summary/category/state. Empty primary creation actions are comfortable and intrinsic when they fit; section actions remain compact. |
| G-DD-05 | Today, Calendar and Agenda use the shared application-local injected clock. Current-day state refreshes on local midnight, application resume and parent/root updates; following-today advances while deliberate historical selection and browsed periods are preserved. Today navigation synchronizes selection and active-calendar period. |
| G-DD-06 | Schedule contains only Occasions and Reminders under Scheduled moments, plus Availability and Calendar sources under Time management. Occasions retains selected-date prefill through the Schedule route. |

## D10.6.I5.G — Unified Calendar Month/Year refinement (owner-approved)

| ID | Normative decision |
|---|---|
| G-DD-07 | Calendar Month and Year share one rounded card, one Month/Year traveling segmented control, one period heading/navigation region, and a responsive reserved body sized to the larger current-scale layout. Switching views does not move the card, filters or Coming up. Calendar content fades briefly inside the reserved viewport; reduced motion removes that transition. |
| G-DD-08 | Year is a three-column/four-row month grid using full localized Gregorian/Jalali month names. Preserve event-category markers and current-period highlighting; remove repetitive zero-event counts and empty placeholders. Selecting a month opens that Month view without navigating directly to Agenda. |
| G-DD-09 | Calendar has one wrapping six-choice category control: All, Occasions, Plans, Care, Reminders and Calendar. It is also the event-color explanation; each category retains its semantic colored dot and readable label. Its single filtered projection drives Month, Year and Coming up, persists across view/period changes, and never modifies source records. |
| G-DD-10 | Calendar category dots are positioned inside date-cell surfaces, including selected sage cells. Reserve a stable indicator band so event presence does not move date numerals; keep all categories contained and today distinct from selection. Apply the same rule to Gregorian, Jalali, Year and weekly Agenda cells. |
| G-DD-11 | Rounded shared interactive components clip subtle theme-aware pressed/focus/hover effects to their visible shape. Preserve focus visibility, semantic feedback, 48 dp targets and intentional long-press/tooltip behavior; do not globally disable ink feedback. |
| G-DD-12 | Your day / Agenda uses one weekly calendar card. Its Monday-first week navigator moves exactly seven local civil days while preserving selected weekday; selecting a date updates its scheduled sections, and Go to today appears only when away from today. Calendar return and current-day synchronization remain intact. |
| G-DD-13 | Agenda all-day items use one “All day” section heading with standard event record rows/cards and no nested all-day card or repeated label. Timed events retain chronological order and actual times; event-count wording is singular/plural accurate. |
| G-DD-14 | Cycle uses the same recessed period-navigator component for active-calendar one-month movement and conditional Today while retaining its Cycle-specific legend, range treatments and estimate/privacy behavior. Calendar, Agenda and Cycle share the Monday-first local-civil weekday-offset rule. |
| G-DD-15 | The shared period navigator remains context-aware: Calendar Month = one month, Calendar Year = one year, Agenda = one week, Cycle = one active-calendar month, and Insights = one selected reporting period. A reusable visual component does not imply identical domain semantics. |
| G-DD-16 | Calendar's Month/Year traveling selector sits immediately above and outside the shared calendar card. The card keeps a responsive body measured for six Month rows and four compact Year rows; normal Year tiles target 60–64 dp when measured full month labels fit, and grow only for actual text needs. |
| G-DD-17 | Calendar filter pills use intrinsic width in a start-aligned Wrap with 8 dp horizontal and 4 dp vertical gaps. They share rows when content fits, never use a horizontal scroller or one-chip-per-row sizing, and retain the existing category projection/semantics. |
| G-DD-18 | The dock is a 72–76 dp normal-scale floating capsule with 6 dp outer inset, five equal stable slots, one persistent traveling whole-item surface, 27 dp selected and 22 dp inactive icons. Content-driven height may grow when labels need wrapping; labels are never clipped or shrunk. |
| G-DD-19 | Mutually exclusive peer selections use shared traveling motion with stable component lifetime. Planning/Care parent scroll-view keys do not vary with selected tabs; each workspace retains its independent scroll offset through tab changes. Multi-select filters, checkboxes and non-segmented option-card pickers retain their own selection behavior. |
| G-DD-20 | Informational/empty-state cards place an optional semantic icon and title in one horizontal heading row; supporting text follows below and creation action follows copy. Preserve meaningful feature-specific tonal treatments such as Saved Ideas' cream accent. |

## Historical D10.5 decisions (superseded where conflicting)

The earlier four-root N1 dock, four-action global Quick Actions, Care hub with dedicated pages, grouped four-section Settings, and initial Calendar settings placement were accepted and implemented at their recorded D10.5/D10.6 boundaries. The latest owner decision supersedes these for I5. Preserve their historical evidence and unaffected behavior, but do not use them to block the five-root/contextual-creation/true-tab architecture.

## Binding constraints

Preserve canonical data ownership, offline-first/AI-free operation, user-authored actions, explicit consent and Cycle privacy, Calendar read-only defaults, mandatory application protections, `FLAG_SECURE`, session-only/production persistence gates, disabled normal notification delivery and all existing physical-device/security/release requirements. Use synthetic data only. D10.6.H2–H3 are authorized by the owner decisions below; do not start D11.

## D10.6.H2 — owner-approved modal design decisions (2026-12-25)

The owner approved these modal families for implementation in D10.6.H3. They refine modal presentation and do not alter D10 navigation, canonical owners, data contracts, privacy policy or security gates.

Implementation status: H3 uses a shared root confirmation component/helper, the existing root sheet helper for picker families, and the dispositions in `modal-review.md`. This status does not constitute installed-app visual acceptance or D10.7 closure.

| ID | Normative decision |
|---|---|
| H-DD-01 | Action and simple option selection use compact rounded root sheets with task-specific headings, semantic interactive rows, concise support copy only where useful, and predictable dismissal. Simple selection may close before dispatch. |
| H-DD-02 | Multi-selection remains staged and retains explicit Apply/Cancel semantics where already required. |
| H-DD-03 | Short create/edit flows use the shared keyboard-aware sheet frame and responsive editor footer; existing validation, draft, Save, Cancel, Back and dirty-state contracts remain authoritative. Complex plan/goal work remains full-page. |
| H-DD-04 | Short record detail uses identity-first hierarchy, meaningful metadata/content, contextual actions and separated destructive actions. Long/complex records remain on dedicated pages. |
| H-DD-05 | Typed date/time controls share root-sheet framing while retaining calendar system, range, exact-entry, selection and cancellation semantics. No stored date or recurrence semantics change. |
| H-DD-06 | Routine destructive and dirty-discard confirmation use one centered, content-driven root dialog with one backdrop, one rounded semantic surface and responsive accessible actions. Safe/cancel action is first. Ordinary confirmation is sage; destructive confirmation uses the existing theme-aware destructive palette. |
| H-DD-07 | Dirty editors use “Discard changes?” / “Unsaved changes will be lost.” with “Keep editing” first and safe by default, then “Discard”. Pristine editors do not prompt. |
| H-DD-08 | Delete confirmations name the record and explain actual consequences. Feature-specific consequences and stronger Cycle, data/backup, restore and security protections are preserved; they are not flattened into generic copy. |
| H-DD-09 | Calendar source rediscovery confirmation (H-M15) is one root-centered confirmation dialog. Continue/Enable remains a user choice and never grants Android permission or bypasses its standard permission flow. |
| H-DD-10 | Modal transitions use native Flutter motion with prompt interruption, immediate action feedback and reduced-motion behavior. Existing accepted dismiss rules are preserved unless the owner explicitly approved a change. |

## G4 pixel geometry decisions — 2026-12-26

| ID | Normative decision |
|---|---|
| G4-DD-01 | The navigation selection is one continuous stadium occupying the complete selected slot `(i*W/5, 0, W/5, H)` with radius `min(W/5,H)/2` for every index. Clip the complete dock to its outer stadium. No endpoint-specific square edge, inset crescent or extra selected-icon background is permitted. |
| G4-DD-02 | Each root destination centers a single icon/label column with stable 24 dp icon slot, 6 dp gap and shared label baseline. Normal references are 66 dp overall height, 24 dp selected and 21–22 dp unselected glyphs. Adaptive growth follows measured accessibility needs. |
| G4-DD-03 | Calendar Month uses exactly `ceil((leadingOffset + daysInMonth)/7)` rows. After weekday header and gap, divide the shared body among those visible rows; never render/reserve an invisible sixth week or leave blank body space below actual rows. Year uses three columns/four rows, 8 dp gaps and derived equal tile height. Empty labels center in both axes; card bottom padding is intentionally 20 dp. |
| G4-DD-04 | Calendar filter dot and complete label are one centered intrinsic group inside each equal-width pill. Keep the approved balanced three-column/two-row layout where labels fit and adapt responsively otherwise. |
| G4-DD-05 | Today compact month labels use the active calendar's localized short-month symbol, not arbitrary substring truncation, and expose the full date accessibly. |
| G4-DD-06 | Actual Today, Calendar and navigation feature paths must be covered by geometry tests. Synthetic host comparison boards are supporting component evidence only and cannot be called installed-app pixel or owner visual acceptance. |

## D10 integrated refinement — superseding decisions

| ID | Normative decision |
|---|---|
| D10-IR-01 | Supersedes G5's dual-entry Calendar settings navigation: Your Space → Settings → Calendar settings is the sole standalone entry. Schedule retains Occasions, Reminders and Availability; contextual Calendar source links remain only where needed and converge on the canonical configuration. |
| D10-IR-02 | **Superseded by owner correction R01 below.** The recessed period navigator and Monday-first picker grid remain; Today is conditional on draft date and displayed active-calendar period, and remains draft-only. Main Calendar behavior is unchanged. |
| D10-IR-03 | Public holidays are forward-looking. Omit elapsed periods, project only the remaining civil dates from an ongoing period without rewriting its source record, group each period once by its original start month and distinguish dataset-unavailable from no remaining supported periods. |
| D10-IR-04 | Availability keeps user schedules separate from explicitly shared partner schedules. A partner timezone must be supplied, not inferred. Equivalent schedule edits use one subject-aware keyboard-safe form and existing validation/domain rules. |
| D10-IR-05 | Action history shows effective latest versions by recorded local date; correction versions remain accessible through expandable record detail. Existing corrections and destructive confirmation semantics remain canonical. |
| D10-IR-06 | Special Plan details use the actual plan title, one Preparation context with existing progress/task behavior, grouped Milestones/Timeline/Budget/Inspiration entry points and one valid primary lifecycle action. Plan cancellation remains a confirmed contextual-menu action. Goals remain exclusively managed in Planning → Goals. |

## D10 owner visual correction decisions R01–R18 — 2026-12-26

These owner-approved corrections refine existing D10 screens and shared components. They do not reopen navigation, data ownership, security, or production-gate decisions.

| ID | Superseding decision |
|---|---|
| R01 | A date sheet hides Today only when its draft date is today and its displayed active-calendar month contains today. Otherwise show it, disabled with an explanation when today is outside the permitted range. It updates the draft only. |
| R02 | Every time-sheet caller uses one authoritative draft in the shared 5 min/Exact picker. Keep numeric wheel and exact fields synchronized, retain exact non-five-minute values until deliberate change, and remove redundant time summaries. |
| R03 | Weekday controls have stable equal geometry and localized meaning. New My-schedule rules may use a verified device zone; partner zones are never inferred; existing zones are retained. User-facing timezone selection must ultimately use offline fuzzy city/country/region/identifier search and persist canonical IANA IDs. **That searchable index is blocked**: the repository contains neither an approved bundled location/alias dataset nor a reviewed offline dependency/source/license. Current work only implements explicit safe timezone values and verified device prefill. |
| R04 | Public holidays remain forward-looking local-civil projections over the licensed dataset. Keep qualifications, attribution, exact coverage and limitations in one collapsed disclosure; do not extend coverage or alter source records. |
| R05 | Unavailable-day records use rose date-led cards, retain the actual full date and actions, and omit a redundant status label. Empty collections retain one in-card action. |
| R06 | Known commitments use one editor sheet with draft date, start, end and timezone fields. Nested pickers return to the same draft; only the final Save commits. Existing restrictions and record identity remain. |
| R07 | Commitment cards use cream date tiles and actual local date/time plus stored timezone; they do not invent titles or convert stored zones. |
| R08 | Deleting a commitment, unavailable day, or working-hours rule uses the shared centered destructive confirmation. Back, barrier dismissal and cancellation do not delete; only explicit confirmation dispatches one deletion. |
| R09 | Logging supports a standalone action title/category/date/time/notes without creating a reusable Activity. Optional Activity Library saving is explicit and off by default. Existing activity links remain when selected; all entry points use the same editor. Keep persistence gates closed. |
| R10 | Action history keeps one title hierarchy in empty and populated states, groups effective latest versions by recorded local date, and shows the contextual Log action only for populated lists. |
| R11 | Action detail presents actual date/time/timezone, expandable real correction history, correction action and quiet confirmed deletion. Immutable version semantics stay unchanged. |
| R12 | Planning keeps Plans/Goals as peers, uses compact secondary filters and a shared plan record with actual title, meaningful category, date and lifecycle status. |
| R13 | Both Simple and Special plan creation remain dedicated pages with one responsive target-date field and identical safe keyboard-aware footer. Existing type selection, fields, validation and draft semantics remain. |
| R14 | Simple and Special plan details share title/date/preparation hierarchy. Special destinations remain grouped and Inspiration owns its link management. Existing plan capabilities and lifecycle rules remain. |
| R15 | Preparation progress uses actual derived counts, meaningful next actions and an expandable complete breakdown. Do not show empty attention cards or 0/0 ratios, and do not infer lifecycle changes. |
| R16 | Goals remain under Planning. Compact Active/Completed filters, existing paused membership, actual current/target values and derived percentage are retained. |
| R17 | Goal editing remains a sheet; target count has bounded decrement/increment plus direct numeric input, and shared sage form actions preserve validation/draft contracts. |
| R18 | Goal detail uses actual title/status, one derived period progress surface, grouped configuration, contextual lifecycle actions and existing manual completion/history/delete rules. |

R03's dataset decision is the only identified scope blocker. Do not substitute a handcrafted partial location list, inferred partner timezone, remote service, fixed offset, or unreviewed dependency. The other R decisions may proceed and be verified independently.
# D10.6.I5.G5 — Secondary pages and shared components

The following owner-approved refinements are normative for this bounded package and supersede conflicting local presentation details without reopening G1–G4 architecture:

- Agenda keeps a flexible localized, active-calendar week range adjacent to the intrinsic recessed navigator at normal widths. The label may be two lines; cross-year ranges show both years; full endpoints remain accessible. Stacking is only a constrained responsive fallback.
- Shared action variants distinguish compact inline contextual actions (32–36 dp visible), normal in-card actions (≥48 dp), and full-width standalone actions (≥48 dp with normal icon/type). A reflowed header promotes its action to the normal full-width variant.
- Public holidays use one qualification surface and independent monthly accordion groups. Each complete existing holiday period appears once under its active-calendar start month; no dataset or coverage expansion is permitted.
- Shared category filters use semantic sage selection in light/dark, neutral unselected surfaces and restrained color transitions, retaining each filter's existing single/multi-select behavior and meaningful dots. No traveling selector is used.
- Reminders uses one Add reminder choice flow to dispatch to existing General/Occasion editors. Compact status separately reports Android permission and Together delivery gate. Permission settings route through Settings → Notifications; granting OS permission does not activate delivery. MessageReminder remains authored-message owned.
- Schedule and global Settings converge on the existing Calendar settings page and source-sheet lifecycle. Opening the sheet does not itself request permission.
- Coming-up cards use the active calendar's localized short-month formatter, one-line compact tile and grouped title/category/actual timing hierarchy. Full dates stay in accessibility semantics.
- Shared selection-motion performance is not declared smooth without measured runtime frames. Preserve immediate preference semantics and report profile-mode limitations accurately.

## D10 residual global interaction and timezone decisions — 2026-12-27

| ID | Normative decision |
|---|---|
| R19-01 | Every interactive surface owns one shape-clipped, restrained semantic pressed state. Preserve focus, hover, selection, disabled and platform semantics. Cancellation, scroll takeover, route removal and menu dismissal clear temporary feedback. Global splash removal is prohibited. |
| R19-02 | Record operations use a shared anchored rounded contextual menu with an accessible 48×48 dp ellipsis target, adaptive readable rows, semantic icons and stable ordering. Destructive operations are last and require existing confirmation; outside/back dismissal cannot mutate records. |
| R19-03 | Ordinary enabled Save/Create actions use the sage primary design-system variant; disabled validation remains disabled. Confirmation buttons are equal geometry in pairs and reflow together under width/text constraints. |
| R03-01 | Offline timezone search is backed by a deterministic filtered GeoNames cities15000 index validated against pinned IANA TZDB Zones/Links. GeoNames supplies location names only; IANA remains authority for identifiers/calculation. Runtime network and location access are prohibited. The complete language-tagged alternateNamesV2 archive was not retrieved; city-script aliases are present, complete Persian country alias coverage is not claimed. |
| R03-02 | Persist canonical supported IANA IDs, retain distinct city/region results, use deterministic exact/prefix/substring/fuzzy ranking and preserve existing valid legacy aliases without rewriting historical records. Never silently substitute UTC or infer a partner zone. |
