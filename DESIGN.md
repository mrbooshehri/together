---
name: Together
description: A private, thoughtful space for care, planning, and reflection.
colors:
  canvas: "#F3F3F0"
  surface: "#FFFFFF"
  primary-text: "#202320"
  secondary-text: "#626860"
  border: "#DEDFD9"
  dark-canvas: "#202421"
  dark-surface: "#303630"
  dark-primary-text: "#F4F4ED"
  dark-secondary-text: "#B3BCB3"
  sage: "#C5DECB"
  blue: "#BCD3E9"
  cream: "#EBE6D2"
  rose: "#E7C9C6"
  lavender: "#DDD6E9"
  muted-sage: "#D5E1DD"
  destructive-foreground: "#943C36"
  destructive-background: "#F5E0DD"
typography:
  brand:
    fontFamily: "DM Sans"
    fontSize: "16px"
    fontWeight: 600
  display:
    fontFamily: "DM Sans"
    fontSize: "40px"
    fontWeight: 700
    lineHeight: 1.125
  page:
    fontFamily: "DM Sans"
    fontSize: "32px"
    fontWeight: 700
    lineHeight: 1.219
  section:
    fontFamily: "DM Sans"
    fontSize: "24px"
    fontWeight: 600
    lineHeight: 1.25
  card:
    fontFamily: "DM Sans"
    fontSize: "18px"
    fontWeight: 600
    lineHeight: 1.333
  record:
    fontFamily: "DM Sans"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.375
  body:
    fontFamily: "DM Sans"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
  supporting:
    fontFamily: "DM Sans"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.429
  metadata:
    fontFamily: "DM Sans"
    fontSize: "13px"
    fontWeight: 500
    lineHeight: 1.385
  label:
    fontFamily: "DM Sans"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.429
  navigation:
    fontFamily: "DM Sans"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.333
rounded:
  small: "12px"
  medium: "18px"
  large: "24px"
  sheet: "28px"
  pill: "999px"
spacing:
  x4: "4px"
  x8: "8px"
  x12: "12px"
  x16: "16px"
  x20: "20px"
  x24: "24px"
  x32: "32px"
components:
  contextual-action:
    backgroundColor: "{colors.sage}"
    textColor: "{colors.primary-text}"
    rounded: "{rounded.pill}"
  segmented-track:
    backgroundColor: "#DFE8DD"
    rounded: "{rounded.pill}"
  floating-dock:
    backgroundColor: "{colors.primary-text}"
    rounded: "{rounded.pill}"
---

# Design System: Together

## Overview

Together is a warm, premium, editorial mobile experience for thoughtful care, planning, and reflection. Its visual character is calm and personal: generous page identity, clear content, restrained surfaces, and a small semantic pastel palette. Visual richness should help users recognize meaning and state, not add decoration for its own sake.

This document records accepted design standards and source-visible implementation. It is not an acceptance claim for every screen. Known owner review items and implementation gaps are listed separately so they are not mistaken for patterns.

## Colors

The palette pairs warm neutral canvases with readable ink and a restrained set of semantic pastels. Use `TogetherColors` in `apps/mobile/lib/design_system/tokens/tokens.dart`; do not scatter literal colors in feature widgets.

### Primary
- **Canvas** (#F3F3F0 light, #202421 dark): application page background.
- **Surface** (#FFFFFF light, #303630 dark): cards and grouped surfaces.
- **Primary text** (#202320 light, #F4F4ED dark): titles and essential content.
- **Supporting text** (#626860 light, #B3BCB3 dark): supporting information and secondary controls.
- **Border** (#DEDFD9 light, #495149 dark): restrained boundaries where structure needs them.

### Secondary
- **Sage** (#C5DECB): contextual primary actions and selected states with dark ink foreground.
- **Blue** (#BCD3E9), **cream** (#EBE6D2), **rose** (#E7C9C6), **lavender** (#DDD6E9), and **muted sage** (#D5E1DD): meaningful category or summary accents. Apply only where category/state meaning exists; no universal feature-to-color assignment is implied.

### Named Rules
**Semantic Surface Rule.** Dark and light appearances use paired semantic tokens. Preserve category, success, warning, error, privacy, and destructive meanings; do not recolor all icons or cards uniformly.

## Typography

Use the Flutter Material theme text styles and `TogetherTypography` tokens. DM Sans is the bundled primary Latin family and Vazirmatn is the bundled Arabic-script fallback. Both are local offline assets with registered 400/500/600/700 weights; provenance and licenses are in `docs/design/font-provenance.md`.

### Hierarchy
- **Display** (44 sp, bold): rare high-level editorial display.
- **Page** (32 sp, bold): root destination identity.
- **Section** (24 sp, semibold): major content section.
- **Card** (18 sp, semibold): record or card title.
- **Body** (15 sp, regular): readable content.
- **Label** (14 sp, medium): controls and short metadata.
- **Caption** (12 sp, regular): low-priority metadata only when legible.

Keep text scaling enabled. Let meaningful titles, buttons and labels wrap; never shrink or ellipsize essential content to force a layout.

## Layout

Use symmetrical 24 dp page gutters and available safe-area width. Cards and section headers fill their parent; compact controls remain intrinsic. Parent collections own a 12 dp gap between related standalone cards. Use the existing spacing values 4, 8, 12, 16, 20, 24, 32 and 48 dp. Two-column grids use equal columns with 12 dp gaps where the content supports them.

The five equal root destinations are Today, Calendar, Plans, Care, and Insights. The rounded dock floats above root scrolling content; scroll extent must let the last item clear it. It is hidden on focused secondary routes and while editing with the keyboard. Do not add a global FAB. Follow the accepted navigation and contextual-creation contract in `docs/design/DESIGN_SYSTEM.md` and Spec Kit feature 014.

## Elevation & Depth

Prefer tonal grouping and restrained shadows over stacked elevated cards. Use the existing subtle and floating shadow tokens only for components whose interaction requires depth, such as the floating dock. Calendar's period navigator is the approved recessed capsule: its fill matches the semantic canvas exactly and must not be raised.

## Shapes

Use the centralized 12, 18, 24, 28, 32 dp and pill radii. Group related navigation rows in one card with comfortable spacing; ordinary Settings and Your Space rows do not need visible dividers. Preserve intentional separators in data displays and controls where they clarify structure.

## Components

- **Navigation dock:** one rounded floating capsule, five equal independently accessible destinations, and no full-width opaque backing panel. At normal text scale target 64–68 dp height, 24 dp selected and 21–22 dp unselected icons, 11–12 sp labels and a 5–6 dp icon/label gap. One traveling sage-toned surface fills the complete selected slot edge-to-edge and is clipped by the outer capsule; it has no horizontal inset or selected-icon circle. Slots remain stable and equal. Let height grow only when readable labels need it.
- **Segmented controls:** `TogetherSegmentedControl` for mutually exclusive peer states that switch in place. Use rounded tonal track and selected segment; never use tabs to disguise route navigation.
- **Contextual creation:** `TogetherContextualAction`/`TogetherButton` with compact sage treatment and a 48 dp minimum target. `TogetherResponsiveActionHeader` uses same-row A or full-width C based on measured fit.
- **Secondary navigation:** `TogetherSectionAction` is text-forward with an explicit destination label and arrow affordance.
- **Grouped destinations:** `TogetherGroupedListCard` and `TogetherGroupedRow` for related utility/navigation items, with semantic leading icon and chevron colors.
- **Forms:** `TogetherTextField`, shared date/time controls and existing validators. Preserve entered values on validation failure and keep form actions reachable above the keyboard.
- **Sheets and dialogs:** use shared root-modal infrastructure so overlays cover the complete shell. Preserve Back, dismissal, dirty-state and owner-specific save/cancel contracts. Feature-wide modal consolidation remains the H2–H3 boundary.
- **Collections:** empty global collections show one useful in-card create action. Filtered-empty states explain that no records match without pretending the collection itself is empty. Populated collections retain local creation and record management.
- **Calendar period control:** use `TogetherPeriodNavigator`; preserve the recessed canvas cutout and independent accessible targets.
- **Unified Calendar Month/Year surface:** place a full-available-width Month/Year segmented control immediately above and outside the shared rounded calendar card; its outer edges align with the card and the two segments share the width equally. The card contains the active-calendar period heading/navigation and Month/Year body only. At normal scale, the shared body is sized from the larger current view, approximately 264 dp at a comfortable mobile width; five-week rows spread through it and six-week rows use tighter spacing. Four Year rows fill that same body. Mode changes keep card, filters and Coming up within 0.5 dp. Year tiles stay equal, target 60–64 dp when measured full Gregorian/Jalali names fit, and use subtle neutral unselected and sage selected surfaces. Grow for measured accessibility/localized text needs; never clip or shrink labels. Selecting a month opens that Month view and does not jump to Agenda.
- **Calendar category filters:** the six choices—All, Occasions, Plans, Care, Reminders and Calendar—form a balanced equal-column grid below the shared card and double as the event-color key. Use three columns/two rows when measured labels fit at normal text scale; use two columns when compact width, localization or accessibility scaling needs more room. Keep equal-width/equal-height pills, 8 dp gaps, about 42 dp visual height and at least 48 dp targets. Selected uses semantic sage (#C5DECB) with dark ink, never black; all categories except All retain their semantic dot and readable label. Do not animate these filters with the traveling selection treatment. One choice filters Month indicators, Year markers and Coming up; All restores every otherwise-permitted category. Keep filters and Coming up outside the shared calendar card.
- **Calendar date indicators:** category dots sit inside each date cell, including within a selected sage cell. Reserve a stable indicator band so adding or removing events never moves the day number. Keep dots centered and contained in Gregorian, Jalali, Year and weekly Agenda cells; show distinct today and selected treatments. The shared filter remains the sole color key. Fit all available category dots without overflowing the cell.
- **Shared period navigation:** use `TogetherPeriodNavigator` for Calendar Month (one month), Calendar Year (one year), Agenda (one Monday-first week), Cycle (one month in the active calendar) and Insights (the selected reporting period). Preserve each context's own period semantics and conditional current-period action. The capsule uses the exact canvas token, independent accessible targets and stable geometry. Calendar, Agenda and Cycle derive weekday columns from the same local-civil-date Monday-first helper.
- **Your day / Agenda:** beneath the existing page header, use one rounded weekly calendar card with the week range, recessed navigator and seven date cells. Previous/next move exactly seven civil days and preserve the selected weekday; tapping a cell selects that date. Keep the selected-day heading and scheduled sections below the card. Show Go to today only when the selected date differs from today. All-day items use one section heading and ordinary event rows/cards—no nested card or repeated “All day” label. Timed events remain chronological with their actual times. Singular/plural copy agrees with the count.
- **Cycle calendar:** retain recorded, estimated and preparation-window treatments and the explanatory legend. Use the shared recessed month navigator, with a conditional current-day action; do not add forecasts or alter Cycle calculations. The displayed calendar date and weekday columns use the same local civil date mapping as Calendar and Agenda.
- **Rounded interaction feedback:** custom rounded filters, cards and contextual actions clip pressed/focus/hover effects to their visible shape using shared theme-aware feedback. Keep a minimum 48 dp target, visible keyboard focus and accessibility feedback. Do not remove feedback globally or disable intentional long-press behavior.

### Card families and semantic icons

Use the four established card families through `TogetherCard` variants: informational/empty-state cards place an optional leading icon and title in one horizontal heading row, with supporting copy below and any create action after the copy; record cards use an outline icon, grouped title/metadata, and a chevron only when navigable; feature destination cards use a tonal icon container, title/description, and whole-row navigation; featured summary cards reserve semantic tonal surfaces for meaningful emphasis. Use content-driven height, one 24 dp parent gutter, 16–20 dp internal padding from tokens, and consistent 8–12 dp icon/text gaps. Empty-state create actions are normal comfortable sage actions (48 dp minimum) aligned to card content; populated-section actions may use compact contextual treatment. Never nest another page gutter in embedded collections.

Use `TogetherIconography` for shared semantic glyphs. Root dock: house, calendar-days, notebook-pen, hand-heart, chart-no-axes-column. Planning/Care/Schedule: flag, briefcase-medical, refresh-cw, calendar-range, party-popper, alarm-clock, clock-4, calendar-cog. Your Space: user-round, book-heart, mails, lightbulb, library, history. Settings: settings, sun-moon, calendar-cog, alarm-clock, refresh-cw, shield-check, database, info. Preserve category/status and Android platform icons where their meaning is specific.

### Selection state and motion

Mutually exclusive state controls use the shared `TogetherSegmentedControl` and `TogetherMotion.selection` (300 ms, ease-out cubic). One selection surface travels from the previous segment to the next; text/icon foregrounds transition smoothly and labels, targets and surrounding geometry stay stable. Rapid changes retarget from the current visual position. Parent workspace state must remain mounted across tab changes; a changed scroll-view key must not recreate the indicator or discard the workspace state. The five-root dock uses the same motion language with one selected surface covering the full slot (including outer rounded ends whose radius matches the capsule), 24 dp selected and 21–22 dp unselected icons, and stable 11–12 sp labels. It has no internal horizontal selection inset. This supersedes both the older selected-icon circle and the later inset-oval geometry/27 dp icon target. Calendar filter pills use restrained color feedback only, not traveling selection. Reduce motion immediately when Flutter's media setting or platform accessibility feature requests it; initial rendering is not animated.

## Do's and Don'ts

### Do:
- **Do** reuse Together tokens and shared components before introducing a new pattern.
- **Do** distinguish empty, unavailable, uncertain, concealed, and gated states truthfully.
- **Do** keep actions beside the content they affect and preserve canonical data ownership.
- **Do** test compact widths, large text, keyboard layout, both appearances, and actual navigation.
- **Do** preserve privacy, consent, Cycle concealment, `FLAG_SECURE`, and production gates.

### Don't:
- **Don't** use a global FAB or duplicate a creation action in the same empty collection.
- **Don't** infer partner availability, consent, feelings, or unrecorded actions.
- **Don't** add automatic interpersonal messaging, AI behavior, or decorative fake data.
- **Don't** use truncation, forced font shrinking, fixed-height clipping, or inaccessible touch targets for meaningful content.
- **Don't** treat passing functional tests as visual or accessibility acceptance.

## Remaining acceptance boundary (not approved patterns)

The current I5 refinement implements the normal-sized in-card action, aligned shared card geometry, About her single-action pattern, Planning-only goal management, keyboard-safe Occasion/Reminder forms, semantic text/icon hierarchy, date synchronization and shared selection motion. Their automated and runtime evidence is recorded in Spec Kit feature 014; remaining installed-app visual judgment belongs to the owner and D10.7. H3 modal visuals are owner-accepted. Further product-wide modal changes remain outside this package; do not treat host tests as owner visual acceptance.

## G4 pixel geometry acceptance

The G4 geometry contract is normative for the actual feature widgets and supplements the component rules above:

- **Root dock:** for dock width `W`, height `H`, slot width `S = W / 5`, and selected index `i`, the single persistent indicator occupies `(left: i*S, top: 0, width: S, height: H)` and has stadium curvature `min(S,H)/2`. Clip the whole dock to its outer stadium. Do not special-case endpoint corners, inset the indicator, or add an icon circle. Center one `Column(mainAxisSize: min)` per target with a fixed 24 dp icon slot, 6 dp gap and stable label slot/baseline. Normal references are 66 dp dock height, 24 dp selected icon, 21–22 dp inactive icons and 11–12 sp labels; increase geometry when accessible text requires it.
- **Calendar body:** Month and Year use one responsive body calculation. In Month, visible week count is `ceil((leadingOffset + daysInMonth)/7)`; divide body height remaining after the weekday header by exactly that count. Five-week months must not render or reserve a sixth row. Center date content within each row and keep category dots inside the date surface. At the comfortable 393 dp reference, a 264 dp body is a target, not a fixed universal height. Year uses three columns/four rows, 8 dp row gaps, and tile height `(bodyHeight - 3*8 dp)/4`. Center empty-month labels in both axes; do not reserve invisible indicator space. Both views keep the same card and finish with intentional 20 dp bottom padding. No `Expanded`/`Spacer` may stand below the grid to fake body fill.
- **Calendar filters:** retain the balanced 3×2 grid when measured text fits, adapting to two columns when needed. Each equal-width pill has an equal interaction target; its dot and complete label form one centered intrinsic horizontal group (7 dp dot, 6 dp gap, approximately 42 dp visible chip and at least 48 dp interaction target). Do not use an expanded label or leading-aligned content row. Categories remain named and semantic colors are preserved.
- **Today badge:** use the active calendar's localized short-month symbol, not arbitrary string truncation. For example Gregorian December is `DEC`, and Jalali Dey is `DEY`. Keep it on one line and expose the complete date in semantics; full-date formatting elsewhere is unchanged.
- **Evidence:** feature-path widget tests assert geometry and state at supported widths; synthetic 393 dp host-rendered comparison boards assert both appearances and selections. Host renderings may use a fallback test font, so they prove component geometry/color only—not Android typography or installed-app pixels. Preserve `FLAG_SECURE`; owner visual acceptance remains separate.

## G5 secondary-page refinements

- **Action roles:** contextual section actions are compact and intrinsic (32–36 dp visible height, 12–16 dp horizontal padding, 16–18 dp icon). In-card actions use comfortable normal geometry (at least 48 dp, 18–20 dp horizontal padding, normal 14 sp label). A standalone full-width action also stays at least 48 dp high and centers icon plus label as one group. When a section header reflows, switch from compact to normal full-width geometry; never stretch a thin compact pill across the page.
- **Weekly Agenda:** keep the localized date range flexible beside the intrinsic recessed navigator at normal mobile widths. Permit two lines and include both endpoint years when the week crosses a year. Only stack under genuinely constrained width/text scale. Semantics expose both complete dates.
- **Public holidays:** one qualification surface precedes independent monthly accordion groups. Group each complete existing streak by its start month under the selected calendar; do not duplicate boundary-crossing periods or extend dataset coverage. Each group uses one rounded surface, a 48 dp disclosure target, 16–20 dp padding and restrained 220–250 ms size/chevron motion. Multiple groups may stay open; honor reduced motion.
- **Filter chips:** all shared category-filter chips use semantic sage selection with high-contrast ink in light and dark themes, neutral unselected surfaces and restrained color transition. Preserve each filter's existing single/multi-select behavior and category dots only where meaningful. Filters do not use traveling selection motion.
- **Reminders:** the compact status reports Android permission separately from Together's delivery gate; granted permission never implies delivery activation. Permission management routes to Settings → Notifications. Use one Add reminder entry point to choose General or Occasion and then enter the canonical existing owner editor. Keep MessageReminder authored-message ownership and privacy-safe projections intact.
- **Calendar settings:** Schedule and Settings converge on the same Calendar settings page. Its date-system choice and Calendar sources entry preserve the existing owners and staged source lifecycle. Opening the source sheet never requests permission by itself.

## D10 integrated refinement — picker, availability, history and planning

The latest owner-approved navigation rule supersedes the earlier dual-entry Calendar settings direction: **Your Space → Settings → Calendar settings is the sole standalone Calendar settings entry.** Schedule retains Occasions, Reminders and Availability. Calendar feature contexts retain only necessary source-management access; those links converge on the one canonical configuration surface.

Every bottom-sheet date picker keeps the shared recessed period navigator with displayed active-calendar month/year and previous/next controls. Show Today when the draft date differs from today **or** the displayed period differs from today's active-calendar period. Hide it only when the draft is today and the displayed period contains today. Today changes only the draft and period, then still requires Select; an out-of-range Today remains visible but disabled with an accessible explanation. Remove its layout slot/divider when hidden and keep arrows right-aligned. Picker grids follow Together's Monday-first convention; cancel/back preserves the parent draft. This R01 decision supersedes the earlier always-visible picker shortcut rule; main Calendar behavior is unchanged.

Public holidays are a forward-looking view over the existing licensed dataset. Omit elapsed periods, clip an ongoing period to its remaining civil dates without rewriting source data, and group once under the original start month. Keep supported-empty distinct from unsupported-period states; retain region, coverage and attribution once. Availability separates the user's own schedule from explicitly shared partner information, requires supplied partner timezone, and uses one symmetric editor. Adjustments are focused destinations and must not change availability calculation semantics.

Action history groups the existing effective/latest action versions by their recorded local dates. Keep corrections in an expandable detail section and use existing detail, correction and confirmed deletion behavior. Special Plan details use the actual plan title, one Preparation context with existing derived progress and task controls, grouped Milestones/Timeline/Budget/Inspiration navigation and one valid state-dependent lifecycle action; cancellation is discoverable in the contextual menu. Goals remain managed exclusively under Planning → Goals.

These are component and interaction contracts, not permission to change domain ownership, event inclusion, date storage, recurrence semantics, timezone interpretation or production gates.

## D10 owner corrections R01–R18 — 2026-12-26

This supplement supersedes conflicting local details above for the listed correction surfaces.

- **Date pickers (R01):** hide Today only when the draft date is today and the displayed active-calendar month contains today. Otherwise show it, disabled with an accessible bounds explanation when needed. Today changes the draft and period only. This supersedes the older always-visible picker shortcut rule; main Calendar visibility is unchanged.
- **Time picker (R02):** one synchronized draft drives the 5 min wheel, Exact numeric inputs and returned value. Exact 09:07 stays 09:07 until a deliberate wheel selection changes it. Use a continuous row selection strip, readable tabular numerals, adjacent compact AM/PM and no duplicate summary.
- **Timezone (R03):** retain existing saved canonical IDs; prefill only a verified device zone for a new personal rule; require supplied partner zones. Fuzzy city/country/region/identifier search is approved but not implemented because no offline licensed location/alias index or reviewed dependency is present. Do not invent a partial list or use network lookup.
- **Availability records/editors (R05–R08):** unavailable-day tiles are rose date-led records without a redundant status label; commitments are cream date-led records and both use one complete subject-preserving edit sheet. Deletes require the shared centered destructive confirmation and mutate only after explicit confirmation.
- **Action logging/history (R09–R11):** a one-time action may be recorded from a direct title/category/date/time/notes form with no library record. Saving a reusable Activity is a separate explicit opt-in. History groups effective latest versions by recorded local day; correction history expands in detail and existing correction provenance remains canonical.
- **Plans and goals (R12–R18):** the Plans/Goals primary selector remains distinct from compact filters. Creation stays dedicated pages for both plan kinds; Goal editing stays a modal sheet. Target date is an always-visible field. Detail/progress surfaces use actual values, grouped configuration and valid state-aware actions without new lifecycle or scoring rules.
- **Evidence:** synthetic widget tests exercise behavior and geometry; host goldens do not prove installed-app pixels. Runtime route checks and owner visual acceptance are separate. D10.7 remains open.
- **Event records:** compact date tiles use the active calendar's localized short-month formatter on one line. Keep title primary; category and actual timing/date range form secondary metadata. Preserve full-date accessibility semantics and source ordering/visibility.

## D10 residual implementation correction — interaction and timezone index

This supplement supersedes the R03 sentence above that said an offline index was not implemented. `TogetherTimezoneSearchIndex` loads the bundled filtered GeoNames index once, parses it off the UI isolate, and validates every location mapping against the pinned IANA TZDB IDs/Links during deterministic generation. App runtime has no network/location permission dependency. Search returns canonical TZDB identifiers, retains distinct same-name regions, normalizes Persian/Arabic variants and Latin diacritics, and ranks exact/prefix matches before substring and bounded typo matches. See `tools/timezone_index/README.md` for source URLs, dates, licenses, checksums, retained fields, size and download limitation. No GPS, coordinate or population data is bundled.

**Permanent interaction standard (R19):** one visible shape owns press feedback. Shared surfaces clip feedback to their actual rounded, pill, stadium or cell bounds; neutral states use restrained theme-aware tonal overlay (about 4–8% as a starting point), with distinct focus/hover/selected/disabled states. Pointer release, cancellation, scroll takeover, route removal and menu opening clear transient state. Keep keyboard focus, semantics and platform activation. Do not globally disable feedback. A card with a trailing menu gives the menu target localized feedback and only makes the card interactive when its body has a real action.

Record operations use `TogetherOverflowMenu`: an ellipsis target of at least 48×48 dp with an accessible record-specific label, an anchored rounded adaptive surface, semantic icons and consistent 48 dp rows. Order edit, applicable lifecycle operations and then destructive actions, separated before destructive operations. Deletion menu selection opens the shared confirmation; it never deletes immediately. Outside tap, Back and route removal dismiss without mutation. Contextual menu availability remains owned by each feature's domain rules.

Shared contextual header actions align to the trailing edge on a row below the title/peer selector when necessary. Empty collections keep their single creation action inside the empty card. Enabled ordinary form saves resolve to the semantic sage primary style; disabled state remains disabled. Destructive confirmations place Cancel first, use equal-width matching actions when horizontal, and stack both actions together at constrained width/text scale. Picker fields use a shared date/time field family with distinct calendar and clock icons.

**Current implementation evidence:** the shared date picker still has conditional Today behavior; the wheel picker derives unchanged columns from their live controllers; Exact hour rendering is two-digit; commitment Starts/Ends use `TogetherTimeField`; availability and record menus route through `TogetherOverflowMenu`; goal and correction save routes use `TogetherButton`. These source corrections require current-source runtime inspection and owner review before visual acceptance. Tests distinguish host widget geometry from installed-app evidence.

## Typography foundation — DM Sans and Vazirmatn

Use locally bundled **DM Sans** as Together's primary Latin family. The four registered weights are real 400/500/600/700 instances generated from the official Google Fonts variable TTF at optical size 14; the source and font-tools version are documented in `docs/design/font-provenance.md`. The source and derived files retain the SIL Open Font License text in the app assets. **Vazirmatn** is the ordered Arabic-script fallback for Persian, Arabic, localized numerals and mixed-script content; it is bundled locally with matching weights. This preference does not change application language, calendar system or RTL behavior. Do not fetch fonts at runtime or add typography network access.

`TogetherTypography` is the semantic scale. It distinguishes brand (16/600), primary editorial title (40/700), secondary page title (32/700), section (24/600), card (18/600), record (16/600), body (16/400, 1.5 line height), supporting (14/400), metadata (13/500), normal action (14/600), compact action (13/600), and navigation (12/500). Existing specialized roles may remain when their purpose is distinct. Text scaling remains enabled; layouts grow or reflow rather than shrink, truncate meaningful copy or clip.

## Today record and journal patterns

- **Your day:** use a neutral, time-led record card: centered localized time/all-day tile, event title, category dot and category label. Show a trailing completion control only for existing actionable Agenda items. Show an end time when the record has one. Do not invent a detail chevron for a non-navigable row.
- **Looking ahead:** reuse `CalendarEventCard`; its active-calendar short-month tile, title, category and meaningful time range stay grouped, and the full-card Calendar navigation remains intact.
- **Your plans:** keep the existing compact destination row with notebook-pen tonal icon container and chevron; do not add another creation action.
- **Little moments:** one neutral card groups existing recent recorded actions by their persisted local date, newest date first. The timeline rail is measured from actual content and connects date-group markers only. Action titles remain actual records, not progress/quality scoring. Retain the existing history destination and empty/unavailable wording; do not alter action timestamps.
- **Dock press feedback:** selected travel remains the existing full-slot stadium. Press/focus feedback is a subtle theme-aware StadiumBorder ink overlay clipped to the target, and must not obscure the selected destination or become a second persistent selected treatment.
- **Evidence:** actual feature-path widget assertions cover responsive geometry, state, semantics and navigation. The G5 host gallery uses Agenda, Public Holidays, Reminders and Calendar settings rendering paths in light/dark. Flutter test-font goldens are inspected for layout/surface geometry only, not Android typography or installed-app pixels. Profile-mode frame claims require profile-capable runtime evidence; do not infer release performance from debug/emulator behavior.

## Planning, Occasions, Calendar detail and Reminders

- **Plans/Goals empty workspaces:** use the same full-width text-only Plans/Goals traveling selector, spacing, and one shared empty-state card family. The card has a horizontal semantic icon/title row, supporting copy, and exactly one comfortable intrinsic-width sage creation action. Plans uses notebook-pen and “No plans yet.”; Goals uses flag and “No goals yet.” Populated collection headings, status filters and lifecycle actions remain as they are. Goal management stays exclusively under Planning → Goals.
- **Occasions:** use a date-led record card with one active-calendar short-month tile (about 54×60 dp), flexible title/metadata, and the existing contextual menu. Display only year or recurrence meaning actually represented by the record; do not infer an upcoming/next occurrence from its stored date.
- **Calendar event details:** use the short record-detail sheet: title with neutral close control; category dot/label below; one neutral grouped information surface for full localized active-calendar date/range and actual time/all-day meaning; source information after it; notes or record-specific actions only where that event supports them. Do not nest the compact date tile or oversized category pill in this sheet. External device events remain read-only.
- **Reminder delivery notice:** show the compact muted bell-off surface only when effective delivery is unavailable. Effective availability requires both the current Android permission and Together's existing delivery gate. If permission is denied and the gate is open, link to canonical Settings → Notifications. If the internal gate is closed, state that accurately and do not imply Android settings can bypass it. When permission and the existing gate allow delivery, remove the notice and its spacing.
- **Reminder definitions:** show each canonical definition once with a tonal alarm-clock icon, title, user-facing type, meaningful recurrence/configured timing, quiet enabled/disabled state and existing menu. Never expose trigger strategy codes or repeat a global delivery-unavailable message on every record. MessageReminder stays owned by Message Treasury; under All, omit its section when no linked records exist; under Messages, use the canonical empty state and Message Treasury destination.
- **Coming up reminders:** group only existing derived pending/scheduled occurrences by stable reminder-definition ID, not title. Omit an unresolved occurrence without a projected target rather than displaying its recurrence anchor as an expected date. Sort within groups by target date/time and logical identity, and groups by first target then definition ID. Each group is one card with a shared compact date tile, one title, recurrence/timing and an exact “N more occurrences” disclosure. Single-occurrence groups have no disclosure. Initially show three groups, then reveal all groups in place with View all/Show less. Expanded dates stay within their definition's card. Expected dates do not claim that notifications are scheduled or delivered while the gate is closed.
- **Motion and accessibility:** reminder occurrence disclosure uses Together's restrained native size/chevron motion, exposes expanded state, keeps tap targets accessible and honors reduced motion. All date tiles use the shared active-calendar short-month formatter with a full date in semantics. Verify actual feature widgets in both appearances, at compact/wide widths and increased text scale; synthetic host renderings do not prove installed-app pixels.


## D10.6 — Typography and Today refinements

DM Sans is Together's bundled primary Latin typeface. Vazirmatn is the bundled Arabic-script fallback for Persian, Arabic, localized digits and mixed-script runs. Both families are registered locally at real 400/500/600/700 weights; no runtime font download or typography network dependency is used. Source commits, licenses and asset hashes are documented in `docs/design/font-provenance.md`.

Use the semantic `TogetherTypography` roles in `tokens.dart`; the scale is a hierarchy of roles, not a rule to force all copy into the same size. Primary display is 40/700, page title 32/700, section 24/600, card 18/600, record 16/600, body 16/400 with 1.5 line-height, supporting 14, metadata 13/500, action 14/600, compact action 13/600, and navigation 12/500. Accessibility scaling stays enabled. Persian/Arabic fallback and RTL must be checked with mixed-script and localized-number fixtures.

Today schedule records use a neutral time-led tile, with title and semantic category grouped beside it. Looking ahead reuses `CalendarEventCard` and the shared active-calendar short-month formatter. Recent recorded moments group existing effective actions by their recorded local date in a neutral journal timeline; the date grouping does not imply progress or relationship scoring. The accepted cream-toned contextual reminder card remains unchanged.

The dock keeps one full-slot traveling selection. Press feedback is a subtle semantic overlay clipped to the actual stadium hit surface; it is not a second selection background, and cancelling a press leaves selection unchanged.
