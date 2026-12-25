# Shared design system

The owner approved the Phase 1 shared design concept and implementation scope. Source: `apps/mobile/lib/design_system/`; use `design_system.dart` as its public entry point. The debug-only showcase is development scaffolding, not a production page. The shell/navigation and feature screens are approved individually through their scoped design and implementation prompts; approval of this shared system alone does not approve additional screens.

## Tokens

### R1.1 visual foundation (accepted)

The design-system source defines the approved foundation tokens. Light foundations are canvas `#F3F3F0`, surface `#FFFFFF`, primary text `#202320`, secondary text `#626860`, decorative border `#DEDFD9`, and inverse text `#FFFFFF`. Dark foundations are canvas `#202421`, surface `#303630`, primary text `#F4F4ED`, secondary text `#B3BCB3`, decorative border `#495149`, and inverse text `#202320`. The earlier raw muted palette values remain available where already used; body secondary text resolves to the higher-contrast secondary tokens.

Signature colors remain sage `#C5DECB`, powder blue `#BCD3E9`, cream `#EBE6D2`, rose `#E7C9C6`, lavender `#DDD6E9`, and muted sage `#D5E1DD`. Connection, Care, and Moments gradients retain their approved colors and diagonal orientation. Their text remains dark ink in both appearances.

Semantic pairs are separate from signature colors: Success `#DDECE0` / `#365E40`, Warning `#F3E8CC` / `#795B24`, Error `#F5E0DD` / `#943C36`, and Information `#DFEAF4` / `#365A78` (background / foreground). These pairs are used for semantic status treatments, including status pills, in either appearance.

Typography uses platform system sans-serif with no bundled font: Display 44/50sp, 700; Page 32/38sp, 700; Section 24/30sp, 600; Card 18/24sp, 600; Body 15/22sp, 400; Label 14/20sp, 500; Caption 12/16sp, 400. TextStyle height values are line-height multipliers. System scaling, platform font fallback, and directional text remain enabled.

Spacing tokens are 4, 8, 12, 16, 20, 24, 32, and 48dp; standard card padding is 20dp, page and sheet horizontal margins are 24dp, related cards are separated by 12dp, and form fields by 16dp. Radius tokens are 12, 18, 24, 28, and 32dp plus pill/circular shapes; 28dp is the adaptive sheet radius. Interactive targets remain at least 48×48dp. Existing shadow, motion, and icon-size tokens are unchanged.

The approved decorative border values do not meet the 3:1 non-text contrast target when used as the sole active-control outline. They remain unchanged for decorative borders and dividers. A supplemental `controlOutline` uses the approved secondary-text color for active outlined inputs, dropdowns, and date controls. Current measured text contrast ratios (foreground/background) are: primary/secondary text on light canvas 14.28:1 / 5.15:1 and light surface 15.88:1 / 5.72:1; dark canvas 14.23:1 / 8.06:1 and dark surface 11.21:1 / 6.34:1. Semantic pairs are 6.06:1, 5.17:1, 5.61:1, and 5.95:1 respectively. Active control outlines measure at least 5.15:1 against their foundation surfaces. Dark ink on each approved signature-gradient endpoint measures at least 10.81:1. These values pass the requested 4.5:1 normal-text and 3:1 non-text thresholds; exact approved values were preserved.

The debug showcase presents light/dark foundations, signature colors and gradients, semantic pairs, inverse text, the full type hierarchy, spacing/radii, scaled text, and RTL content. Focused widget coverage exercises 320, 375, 390, and 430dp widths; 1×, 1.5×, and 2× text; LTR and RTL; and both themes. R1.1 visual runtime verification was completed and accepted before R1.2 began; the prior HTTP 403 build blocker is resolved and is not an active limitation.

Shared token changes have global visual effects on screens that consume `ThemeData` or the palette: editorial text roles and line heights, active form/control outlines, semantic status colors, and inverse foregrounds may change appearance. R1.1 did not redesign or separately accept feature pages.

### R1.2 shared cards, buttons, iconography and overflow menus

R1.2 is the only active work package. `TogetherCard` now provides Featured (24dp, 20dp, signature pastel/dark foreground), Standard (24dp, 20dp, neutral surface with subtle 4.3%-ink/8dp/2dp light shadow), Compact record (18dp, 16dp), and Inline supporting (12dp, 12dp) variants. Dark neutral cards rely on surface tone instead of shadows. Gradient feature cards retain their existing shared component and dark foreground. Explicit padding remains supported; legacy `prominent` and `elevated` parameters remain source-compatible.

`TogetherButton` provides sage Primary, signature-pastel Contextual primary, outlined neutral Secondary, charcoal Exceptional emphasis, semantic Destructive, and text Tertiary actions. All use pill geometry, 48dp minimum height, 22dp horizontal padding, the 14sp/500 label token and 20dp icon spacing/sizing. `outlined` and `text` remain compatibility aliases. Ordinary Save actions use sage; charcoal is reserved for exceptional emphasis. Buttons grow with wrapping text and retain Material disabled, focus and pressed states.

`TogetherIconButton` uses a 42–44dp circular surface within a 48dp target, a 24dp icon and semantic labels/tooltips. Neutral surfaces adapt their foreground to the theme; contextual pastels keep dark ink. `TogetherOverflowMenu<T>` is an anchored `MenuAnchor` with icon-and-label actions, caller-controlled visibility/enabled state, a destructive divider, viewport-aware placement, outside-tap dismissal, and explicit Android Back dismissal through `PopScope`. It owns no record actions or confirmation policy.

### R1.2 revision — swipe-to-reveal actions (active)

The mobile collection presentation for common record actions is `TogetherSlidableCard`: the original card translates over a continuous action background, clipped to the original rounded outline. Content width and layout remain unchanged. `TogetherSlidableAction` descriptors carry stable IDs, labels, semantic Lucide symbols, semantic pastel colors, availability and callbacks. The visible action count adapts to available width and text scale; every available action remains exposed as a named semantics action and can also be supplied to record details. Full swipes reveal only and never execute an action. Complex/workspace actions remain in bottom action sheets; sorting and lightweight selection may use anchored selectors; details remain content-first with alternative action access; destructive operations require confirmation.

`TogetherSlidableController` owns one-open-record and hint state for a collection. `TogetherSwipeConfiguration` is a shareable in-memory preference interface: Automatic maps to leftward swipes in LTR and rightward swipes in RTL; explicit Swipe left/Swipe right choices are physical-direction overrides. A reusable direction selector and dismissible “Swipe a card to reveal actions.” hint are provided. This revision does not add durable storage or Settings UI; integration belongs later at Your Space → Settings → Personalization → Swipe actions. Existing anchored overflow uses are retained for selectors and compatibility and are not migrated feature-wide.

Dark neutral icon buttons now use a distinct filled circle with a visible outline, and destructive menu/icon text uses the dark theme error foreground; light-mode styling is unchanged. The previously showcased desktop-style record overflow presentation is superseded by the slidable-card showcase. Focused implementation and runtime verification are complete; R1.2 remains active pending user visual acceptance. No feature collections were migrated.

Final corner correction: the slidable action tray extends the adjacent action color beneath the translated foreground at the opposite rounded edge, with the entire composition clipped to the original outer card. This prevents canvas-colored corner gaps during partial and full reveals while keeping the closed card visually clean. A pixel-rendering regression test checks actual corner pixels in both physical swipe directions.

Lucide is the shared icon family. `TogetherSymbol` and `TogetherIconography` provide a semantic mapping so app features do not import generated provider symbols. R1.2 samples use 16, 20, 24, 32 and 48dp sizes; directional back/chevron symbols mirror in RTL. The vendored regular-weight icon package is upstream version 4.0.5 at immutable commit `ad59c41b62fa5a23b49908043cb2150e2f4a233d`. Its local source, exact file hashes and license notices are recorded under `packages/lucide_icons_flutter/`. Only its Flutter dependency, regular icon map and one local font are included; no runtime network access is used.

The debug showcase now demonstrates all card/button/icon/menu variants and an integrated sample layout in both appearances. Shared component changes intentionally affect existing TogetherCard, TogetherButton and TogetherIconButton call sites across feature screens; those screens were not individually redesigned. Focused component and showcase tests cover light/dark rendering, 320/375/390/430dp widths, 1×/1.5×/2× scale, LTR/RTL, target sizing, menu selection and dismissal. Runtime acceptance and screenshots are recorded in the current handover.

ThemeData provides light/dark ColorScheme, typography and common component defaults; TogetherPalette extends it for supplemental semantic colors and supports interpolation. Components: card, gradient card, button, icon button, pill, section header, page header, date tile, text field, empty, loading and error states. Components are presentation-only. Prefer directional layout, labels, keyboard/semantic behavior and 48 dp targets; do not clamp text scaling or rely on color alone. Static reduced-motion loading is used when platform animations are disabled.

## Remaining work and decisions

The showcase controls are localized but illustrative sample text is provisional English; no Persian translation has been implemented. R1.1 foundation foreground/background pairs and active control outlines pass focused contrast checks; exhaustive assistive-technology review remains follow-up work. Physical-device review remains outstanding. Together is Android-only; the retained iOS scaffold is not an active target.

## R0 redesign presentation target (approved direction; not implemented)

The R0→R8 redesign retains the existing light/dark palette above as its starting point. It does not finalize typography, icon family or refined design tokens. Target presentation rules:

- Full pages for collections, workspaces, reports, settings and complex editors. Content-driven adaptive root bottom sheets for ordinary details, lightweight editors and selectors. Centered editorial dialogs for confirmations.
- Content-first details with one principal action and compact secondary actions. Reuse shared outlined fields with external labels, clear required/optional states and keyboard-aware forms. Cancel/Save footers are equal width with an accessible narrow-layout fallback.
- Editorial pastel identity, elegant typography and spacious adaptive layouts; floating cards, moderate radii and subtle shadows; soft rounded pastel buttons; circular icon buttons; compact overflow menus; soft-pill segmented controls and filled filters.
- Sage switches, rounded-square checkboxes with shared interaction states, soft-red destructive actions, rounded-outline icons and no decorative illustrations. Empty states remain editorial; loading uses skeletons; errors use soft-red cards.
- Dark theme uses soft sage-charcoal surfaces while retaining signature pastels. Appearance remains System/Light/Dark with immediate application and the existing durable, non-sensitive preference source.
- Navigation visibility follows the current owner-approved roots-only policy documented in the D10 I2–I4 amendment below. Earlier visibility guidance for secondary destinations is superseded.

R1.1 is accepted. R1.2 supersedes the earlier R0 dark Save-button treatment for ordinary actions: ordinary Save uses sage, while charcoal remains available only for exceptional emphasis. R1.2 also establishes Lucide as the approved icon family. Feature-page migration remains outside this work package.

## Responsive width

Production screens and showcases should use the available safe-area width with symmetrical 24 dp horizontal page margins. Avoid fixed content or card widths on phones and avoid duplicated horizontal padding. Stretch section headers, cards, and gradient surfaces to their parent's available width when they are content sections; preserve intrinsic sizing for intentionally compact controls. Distribute two-column grids equally from the available width with a 12 dp gap, and allow labels to wrap. Validate widths and larger text sizes without clipping or horizontal overflow; adapt deliberately for other form factors.

## Phase 2 application shell — historical, superseded

The earlier four-destination dock with a separate global action is superseded by the owner-approved D10 I2–I4 shell. Current implementation uses five roots, a rounded floating capsule, no global FAB, no opaque full-width dock panel, and natural label wrapping without shrinking or clipping. See the normative D10 amendment below.

## Global modal overlays

Application-level sheets are presented through the root navigator so their barrier and content cover the entire application shell, including the floating navigation dock. No global quick-action button is present. Shared presentation uses safe areas, scrolling, and keyboard insets.

### D10.6.H — approved modal families and shared confirmation

Use six purpose-led families: compact action/option selection sheets; keyboard-safe short create/edit sheets; short record-detail sheets; configuration/multi-selection sheets; shared date/time pickers; and centered consequential confirmation dialogs. Complex editors and sustained workflows stay full pages. Do not duplicate domain behavior to share visual framing.

`showTogetherModal<T>` is the typed root-sheet route for short surfaces. It covers the whole shell, uses the Together sheet shape/safe-area behavior and preserves the caller's typed result and dismissal contract. Selection components keep Apply/Cancel staging when applicable. `showTogetherDatePicker`, `showTogetherDateRangePicker`, `showTogetherTimePicker` and `showTogetherTimeIntervalPicker` all use that shared route while retaining calendar system, bounds, precision, interval and return semantics. `TogetherEditorActionFooter` remains the shared two-action footer for equivalent short forms; each feature continues to own validation, saves, drafts and domain commands.

`showTogetherDialog<T>` provides root route ownership for centered dialogs. `showTogetherConfirmation` returns `true` for the confirmed action, `false` for the safe action and `null` on route dismissal. `TogetherConfirmationDialog` is one rounded dialog surface over one backdrop, with content-driven scrollable text and accessible action targets. Ordinary confirmations use neutral safe plus sage confirm actions. Destructive confirmations place the safe action first and use Together's semantic destructive palette. Dirty forms use “Discard changes?” / “Unsaved changes will be lost.” / “Keep editing” / “Discard”, and show it only when their draft is genuinely dirty. Delete confirmations name the record and explain actual consequences; never replace domain consequence text with generic copy. H-M15's Calendar source confirmation is a single centered root dialog; Continue remains explicit user consent and never grants Android permission.

Keep high-consequence backup/restore and security dialogs content-rich and feature-specific under the shared root route. Cycle consent and independent deletion retain their full privacy consequence. Typed quantity entry and multi-outcome Mark-sent/Undo/Archive workflows are not binary confirmations. Do not flatten these exceptions. Modal route transitions use Flutter's native default motion and select `AnimationStyle.noAnimation` when platform animation is disabled. Preserve immediate interaction feedback and interruption safety; no decorative motion or animation dependency is added. Current tests validate host widget behavior; installed-app pixel acceptance remains separate and pending in D10.7.

## Secondary-page headers

Secondary pages with ordinary back navigation use one compact header row: a back arrow at the left, the `together.` wordmark immediately beside it, and the circular Profile control at the right when appropriate. The page title and subtitle follow below the row; do not add a separate redundant Back row. Reuse `TogetherSecondaryPageHeader`. Sensitive Care pages may retain their dedicated privacy controls and omit the Profile control when those controls define the page's safe navigation context.

## Responsive text scaling

Scalable-text components must adapt vertical sizing. Calendar grids preserve seven semantic columns while allowing row heights to grow; accessibility scaling is never disabled to preserve appearance.

Calendar visual-density rule: normal-scale date rows remain compact and adaptive growth is reserved for measured accessibility needs. Passing overflow tests alone does not establish visual acceptance.

Calendar uses the maintained TableCalendar component with Together styling. Related standalone cards use a parent-owned 12 dp gap; scalable calendar rows remain compact at normal scale and adapt only for accessibility needs.

Year View Concept A uses lightweight, read-only miniature month calendars with shared seven-column arithmetic, 12 dp card spacing, current-month/date semantics, and shared Calendar event visibility.

Year overview uses compact month tiles with category indicators and no miniature date grids. The annual planning overview preserves normal-scale density and shares Calendar event data.

Calendar Month and Year are coordinated modes of one page. Shared surfaces, event cards, and occasion summaries retain consistent widths, ordering, and spacing; mode changes only information granularity.

## Insights visual semantics — Phase 3.5.1

Insights follows the same 24 dp page margins, editorial headings, rounded surfaces, soft category colors, theme-aware neutral surfaces and floating-dock clearance. Chart bars distinguish elapsed recorded buckets from upcoming dates; upcoming markers are not zero-valued measurements. Heatmap cells distinguish measured zero, activity intensity and unknown coverage. Goal progress uses actual counts and a capped visual indicator without capping the displayed count. Ratios show their eligible numerator/denominator and use an em dash where no denominator is available. The visuals communicate recorded activity, not relationship quality or goal performance scores.

## Stage 3.8.C.3 interaction refinements

Section-header Add actions use the shared compact `TogetherAddButton`: object-specific text plus a plus icon, consistent sage/neutral styling, a compact 32 dp visual pill at normal text scale and at least a 48 dp touch target. Text and target geometry grow as needed for accessibility scaling. Keep empty-state and page-level primary actions visually stronger; do not make compact section actions full-width. Prefer labels such as “Add item,” “Add activity,” “Add idea,” “Add reminder,” and “Add occasion” over an unlabeled “Add.”

Saved Ideas uses a category-first Concept B form: four selectable category tiles in a two-column grid (Gift, Activity, Message, Other) with category-specific soft surfaces and a visible selected indicator, followed by a required title and optional multiline Personal notes field. Title and note hints adapt to the selected category. Add/edit forms are root-level modal sheets with scrollable content, fixed Cancel/Save actions, safe-area and keyboard handling, and unsaved-change protection. The collection is a full page with compact filters and Add idea; simple idea details use a sheet with Edit and confirmed Delete. Ideas remain session-backed while production persistence is gated and do not automatically create other domain objects.

Activity context fields and read-only metadata use “Relevant situations”; the editor adds “Choose when this activity is relevant.” Existing context codes and “Any time” exclusivity are unchanged. Care Activity details use the canonical General category as the prominent classification, show the optional Care subtype when present, then the activity name, planning status, relevant information and preparation details. Edit is the primary dark action; pause/resume and duplicate are secondary; confirmed Delete is separated as destructive. The sheet remains a scrollable root modal and adapts to short viewports and text scaling.

## R1.3.1 — Shared text field foundation

`TogetherTextField` is the shared outlined text field for existing and future forms. Existing constructor parameters and defaults remain compatible: single-line, no clear action, no counter unless a maximum length is configured, and no new field adornments unless requested. The field uses Together theme palette borders (including the semantic focus outline and error color), with inline helper/error text and built-in Material semantics. It supports optional externally owned controller/focus node or state-owned local instances, explicit keyboard actions, input formatters, capitalization, submit callbacks and read-only behavior.

Opt-in behavior includes a clear action, grapheme-aware Flutter maximum-length enforcement and optional count, growing multiline input with optional maximum height/internal scrolling, prefix/suffix text, semantic Lucide icons, accessible trailing actions and password visibility. Clear and configured actions are unavailable for disabled/read-only fields; clear preserves focus when already focused. Existing `leading` and `trailing` widgets remain supported. No feature pages were migrated and no form-level draft, cross-field navigation, footer, picker or selector architecture was added.

Focused widget coverage lives in `apps/mobile/test/design_system/text_field_test.dart`; the component and selection regressions remain in their existing test files. The debug showcase includes controlled examples for the new optional behavior. R1.3.1 implementation/visual acceptance status and its latest verification are recorded in `docs/development/HANDOVER.md`; later R1.3 work packages remain separate.

## R1.3.2 — Shared date and time controls

R1.3.1 and R1.3.2 (including C1) are accepted. R1.3.2 extends the shared outlined date field and replaces the previous native date-dialog presentation with the approved provisional root-level calendar bottom sheet. It provides optional standard date shortcuts, bounded date selection, a unified provisional date range, a shared time field and coordinated time wheels with exact-minute entry, plus a unified start/end interval editor. Picker values are provisional until confirmed; Cancel, drag dismissal and Android Back do not commit them. Time remains represented by `TimeOfDay`; null is not midnight. Device 12/24-hour formatting is the default, with an explicit local override parameter; no preference provider or storage was added. Overnight intervals require an explicit per-control option and are not globally normalized.

Existing `TogetherDateField` string-value and `showTogetherDatePicker` named-argument call sites remain source-compatible. Those existing callers now receive the approved bottom-sheet calendar through the shared helper; no feature-specific form was migrated. The legacy `initialEntryMode` parameter is retained but has no effect because the approved sheet has no alternate text-entry mode. New shared APIs are `TogetherDateRange`, `showTogetherDateRangePicker`, `TogetherDateRangeField`, `TogetherTimeField`, `TogetherTimeFormatPreference`, `TogetherTimePrecision`, `formatTogetherTime`, `TogetherTimeInterval`, `TogetherTimeIntervalField`, `showTogetherTimePicker` and `showTogetherTimeIntervalPicker`. See the current R1.3.2 handover for final API, test, runtime and limitation details. Gregorian date interpretation remains with this shared calendar; this work does not introduce Jalali conversion or new localization infrastructure.

R1.3.2-C1 adds a continuous directional date-range band behind sage endpoint circles and makes root picker sheets inherit the invoking field's text direction. Single-time and interval flows share the same rounded-band wheel and configurable `TogetherSegmentedControl` appearance (`trackColor`, `selectedColor`, and `selectedForegroundColor`); existing segment colors are unchanged when these optional arguments are omitted. Exact entry uses numeric hour/minute fields and a separate AM/PM control in 12-hour mode. Interval endpoint tiles expose provisional values; invalid precision conversion never rounds, and the interval remains uncommitted until Apply. Date/time fields use one shared surface with a fixed trailing-action slot. No feature pages or persistence behavior changed. Focused acceptance is recorded in `docs/development/HANDOVER.md`.

## R1.3.3 — Adaptive selection infrastructure (implemented; pending owner acceptance)

Shared selection options use stable string identifiers independent of display labels and may provide a Lucide-mapped icon, supporting description, search terms and enabled state. Inline single and multiple choices use wrapping soft pills with sage selected fill and checkmarks; small mutually exclusive modes may continue using `TogetherSegmentedControl`. Adaptive single selection considers label length, usable width, scale and collection size to choose inline pills, lightweight rows or a selection field that opens a sheet. Long collections can require a searchable sheet. The existing immediate anchored `TogetherDropdownField` remains source-compatible and unchanged.

Dedicated single- and multi-selection sheets maintain provisional state. Single selection uses Cancel / Select; multiple selection uses Cancel / Apply. Android Back, outside dismissal and Cancel discard provisional changes. Optional clearing is an explicit choice, and unavailable selections remain represented rather than being silently replaced. Search includes labels, stable IDs and caller-provided terms; filtering never removes selected values. Multi-selection supports configurable minimum/maximum and caller validation, selected counts, and Clear all when permitted. Domain eligibility and persistence remain outside the controls. No production pages are migrated and no datasets or storage are added.

Implemented APIs include `TogetherSelectionOption`, `TogetherSelectionPresentation`, `TogetherInlineSingleSelection`, `TogetherInlineMultiSelection`, `TogetherAdaptiveSingleSelection`, `TogetherSingleSelectionField`, `TogetherMultiSelectionField`, `showTogetherSingleSelectionSheet`, and `showTogetherMultiSelectionSheet`. `TogetherDropdownField` retains its existing immediate anchored behavior. The debug showcase contains synthetic examples. Focused tests (111), analysis, formatting and emulator checks are recorded in the R1.3.3 handover; owner acceptance is pending.

The focused R1.3.3 correction pass standardizes multi-selection indicators as 24 dp rounded-square checkboxes with visible contrast against selected rows, separates multi-selection and inline row entries with 4 dp gaps, uses an external label for the shared outlined search field, and gives unavailable options a readable neutral surface and secondary-text color in both themes. Runtime review found no defect in the fully settled standard single-selection sheet, so its layout and row spacing remain unchanged. Current tests and runtime evidence are recorded in the latest R1.3.3 handover entry.

Goal forms place Reporting period before the target field and label the target “Target actions per week/month” with a matching helper. Targets count recorded actions, not distinct activity definitions. Goal Details remains a full page ordered as identity/status, progress, reporting target, eligible recent actions, configuration and management. Available zero history is shown as zero progress/empty history; unavailable history says progress cannot currently be measured.


### Modal dismissal and content

Choose controls by purpose: read-only event details and daily schedules use a close X and drag handle; calendar sources use Done and a drag handle; quick actions use a drag handle; create and edit forms use Cancel and Save; confirmation dialogs use Cancel and Confirm. System back remains available. Non-destructive read-only sheets also allow outside taps and downward swipes. Forms with unsaved changes must not silently discard input. Do not impose a single control set in the shared modal helper.

Close controls use a neutral theme-aware surface rather than the primary sage accent and provide localized labels and at least 48 dp touch targets. Avoid duplicate dismissal actions and unnecessary repetition of information. Sheets are content-driven with viewport-aware limits and scrolling, preserve full accessible information, adapt to text scaling, and clear system safe areas.

The current quick-actions sheet still inherits an X from its shared frame; updating that unrelated presentation is separate work.

### Interaction consistency — approved in Stage 3.8.B.1

- Collection and management screens use full pages.
- Self-contained create/edit forms and simple item details use modal bottom sheets.
- Detailed history, analytics, and complex multi-step workflows use full pages.
- Destructive actions require confirmation. Forms with unsaved changes require discard confirmation.
- Reuse shared Together form fields, selectors, buttons, and date pickers. New interaction patterns require explicit design approval.
- Application-level sheets use the root modal presentation so they cover the shell and floating controls. Forms retain scrollable content, a stable action footer, keyboard and safe-area handling, and their draft after a failed save.

Two-action focused editors use `TogetherEditorActionFooter`: the secondary action precedes the primary action, both actions have equal width at ordinary scale, and large text or a narrow viewport stacks them while retaining full labels and minimum touch targets. The component owns presentation only; each feature retains its own validation, save, discard confirmation and domain command.

Quick Log and self-contained Recorded Action corrections follow the same root-level form-sheet pattern as Goals and Care Inventory: external labels, neutral filled fields, shared selectors, rounded top surface and drag handle, scrollable content, and fixed Cancel/Save actions. Dirty drafts require confirmation before dismissal. The action-history collection remains a full page; the existing action-detail sheet is retained.

Activity forms use the shared single-select dropdown for the required General category and a conditional shared dropdown for the optional Care subtype when the General category is Care. Compact wrapping `TogetherFilterPill` controls retain multiple context selection; selected semantics and “Any time” exclusivity remain. Library views filter on their respective authoritative classification: General categories in the General Activity Library and specialized Care categories in the Care view. Unclassified legacy definitions are identified as such.

### General Activity Library — Stage 3.8.C

The Profile Activity Library is a full-page collection using the established secondary-page header. Its collection surface reuses the Care Activity Library cards, summary, category filters, details, and protected create/edit sheets. General and Care views share one authoritative activity-definition collection; Care is a contextual subset, while Quick Log selects from the full shared collection. Activity definition notes and preparation notes remain definition fields and are not copied into historical action snapshots. Planning availability is a user-controlled definition flag, not a record-logging eligibility rule. Normal mode does not seed fictional activities; demo fixtures remain in-memory and isolated.

## Stage 2.4 accepted shared-control baseline

- `TogetherSegmentedControl` is a full-width neutral segmented surface with no per-segment borders or checkmarks. It uses equal-width horizontal segments when labels fit, then a vertical arrangement when width or text scale requires it. It keeps full labels, semantics, keyboard focus, 48 dp targets and selection through layout changes. Care navigation opts into a 200 ms ease-in-out moving selection, except when reduced motion is requested.
- `TogetherFilterPill` supplies compact rounded single- or multi-select filters; feature owners retain their category colors, selection behavior and scrolling/wrapping policy.
- Activity definition forms use `TogetherDropdownField` for the existing category and compact `TogetherFilterPill` context choices. Compact pills size to measured labels, retain 48 dp touch targets, show selected values clearly, and wrap against available width and text scale.
- `TogetherDropdownField` uses a full-width anchored menu aligned to its field, scroll-constrained to available viewport/keyboard space, with full-width option targets and sage selected styling. Back and outside taps dismiss without losing form state.
- At the original Stage 2.4 acceptance, `TogetherDateField` and `showTogetherDatePicker` used Flutter's native calendar, year/date-input modes and locale-driven weekday order. R1.3.2 supersedes that presentation with the approved provisional bottom-sheet calendar, arrows plus optional month swipe, and confirm/cancel behavior. Existing helper call sites and date bounds remain compatible; the picker intentionally has no separate text-entry mode. Calendar weekdays follow the active Material locale rather than forcing Monday-first order.
- Root-level sheets/dialogs and nested fields resolve current theme values while open; they do not depend on stale theme snapshots. Form selections and values survive live appearance changes.
- Historical D10.5 four-root dock/FAB note: **superseded by the D10.6.I2–I4 owner-approved direction above**. The D10.6 implementation uses five roots, no global FAB and the recessed UX-R10 period capsule.
- Calendar and Insights share the compact 30 dp visual period-navigation capsule with 48 dp touch targets, merged arrow control and visible dividers. Calendar Month/Year shows a left calendar-check shortcut only away from today; Insights shows it away from its current period. The capsule expands/collapses over about 200 ms with reduced-motion support and stationary arrows. Insights period ranges use localized abbreviated month names.
- Care kit quantity controls share inventory state; plus on unknown quantity initializes one, and status/summary updates immediately. Profile Appearance has 24 dp before its heading, 12 dp before the selector and 16 dp bottom padding above the safe area.

This accepted component behavior is the baseline for subsequent UI work. It does not imply all future localized strings, every Material control variant, physical-device behavior, or assistive-technology combinations have been exhaustively reviewed.

### D10.6.I5.G final corrections — 2026-12-25

Globally empty creation-enabled collections use a comfortable, full-width primary action within the empty-state card; populated collections use a compact contextual header action. Filtered-empty states keep a distinct clear-filter route. Together `bodySmall` maps to the semantic supporting foreground while titles and body copy retain the primary foreground role. Occasion and Reminder sheet forms share `TogetherModalScrollContent`: it constrains long content to the viewport, applies the IME inset once, allows scrolling/dismiss-on-drag and disables its inset animation when reduced motion is requested. Feature-owned validation, draft, save and cancel behavior remains with each editor. Installed keyboard interaction was verified; installed pixel contrast and owner visual acceptance remain pending because `FLAG_SECURE` is preserved.

## D10.6.I2–I4 owner-approved application-wide refinement (2026-12-24)

The latest D10 owner approval supersedes the older four-root/separate-FAB statement above for the application shell. It authorizes the I5 implementation of a five-root genuine floating dock (Today, Calendar, Plans, Care, Insights), no permanent global FAB/action menu, contextual creation, five equal accessible slots, no opaque full-width dock panel, and sufficient reserved end-of-scroll clearance. Labels may wrap naturally and accessible text size must be preserved; no ellipsis, font shrinking or fixed-height clipping for meaningful labels. The dock is hidden on focused secondary workflows and keyboard editing.

### Type and space roles

Use the existing token system rather than create parallel tokens. Root titles use the existing Page role (32 sp base, with natural wrapping); focused workspace titles use the closest existing Page/Section composition around the approved 26–28 sp direction; section headings use the existing Section role; item labels use Card/Body roles; body/supporting information use Body/Label/Caption roles. Any exact token adjustment must be made centrally and verified against text scaling, not locally duplicated. Use existing spacing tokens with the approved 4/8/12/16/24/32 dp relationship scale. Keep component height content-driven.

### Shared surface and action contracts

- Contextual create buttons follow the owner-approved responsive title/action patterns: same row only when both naturally fit; otherwise a full-width title followed by full-width action. No standalone small second-row button, ellipsis, automatic font reduction or clipping.
- Empty collections expose one meaningful primary creation action; populated collections use a header action. Avoid duplicate header and empty-state actions.
- Calendar’s visible Schedule route opens a secondary grouped Schedule workspace; no Schedule peer tab. Occasions/Reminders are grouped as Scheduled moments; Availability/sources as Time management. Keep external source content read-only and existing owners separate.
- Plans is a root workspace with actual in-place Plans and Goals peer tabs. Care is a root workspace with actual in-place Overview, Care Kit and Activities content. Tabs must not push navigation-only pages.
- Cycle remains a dedicated focused Care workspace. Its overview, records, history and configuration use the existing Cycle owner. Global Settings offers a deep link to the same Cycle configuration; the local Care entry remains. Concealed state controls any information shown outside the Cycle detail.
- Settings is a compact grouped navigation index with dedicated focused pages for Appearance, Calendar, Notifications, Cycle settings, Privacy & security, Data management and About Together. Keep disclosures concise without hiding session-only or security-gate truth.
- Theme-aware semantic icon colors, readable supporting text and subtle grouped separators apply across all features. Keep counts only when they communicate state, total, readiness or progress.
- Secondary navigation labels state the destination or outcome (such as All plans, All events, Activity history) and provide a clear tap affordance.

### Approved Calendar period-navigation capsule (UX-R10)

Calendar navigation retains its leading period title and trailing previous/next actions inside one shared rounded compound capsule. The capsule background exactly uses the semantic application canvas/background theme token and therefore reads as a recessed cutout within its containing Calendar card in both appearances. No hardcoded color, arbitrary opacity, raised surface, prominent border, elevation or shadow. An internal separator may be subtle. Arrow colors, icon sizing, stroke weight, spacing and vertical alignment are theme-aware and consistent. Keep each action independently accessible with touch, focus, pressed and disabled feedback. Titles wrap responsively without ellipsis or forced shrinking. Use this same pattern for compatible Calendar Month/Year, Insights period and date-picker navigators. UX-R10 requires dedicated synthetic light/dark comparisons and owner visual acceptance.

### Global calendar system

Gregorian/Jalali is a global preference owned through Settings → Calendar and consumed by every user-facing date-bearing capability, including Today, Calendar, Agenda, Occasions, Reminders, Availability, Planning, Cycle, inventory expiry, Messages, Saved Ideas, Activity History, Goals, Insights, Reports and date pickers. Display and input use the selected basis. Calendar-aware period boundaries use the selected calendar. Conversion is a presentation/query-boundary concern only: do not rewrite stored canonical dates, recurrence anchors, scheduled occurrence times, event instants or historical identities. Keep calendar system independent of text locale. Preserve existing recurrence and licensed holiday scope.

### I5.F shared refinement notes

Grouped-list dividers use the semantic palette border at 62% alpha only in groups where separation is useful; compact Settings groups use comfortable row padding and no internal divider. Neutral icon foregrounds follow explicit semantic theme tokens; dark ink is reserved for fixed light pastel tile backgrounds. Settings supporting text is concise but must preserve session-only, permission, delivery, encryption-gate and mandatory-protection truth. Secondary destination actions keep full labels and a visible directional/action affordance. Count indicators communicate a measured total, readiness, state or progress; decorative and redundant zero badges are omitted. Existing contextual creation and section-action patterns remain in place. The existing Insights reporting-period control navigates the consistency window; do not add a competing calendar navigator. Host tests and accessibility hierarchy do not replace safe owner visual acceptance.

### I5.G responsive dock and visual evidence

The root dock stays a single row of five equal destinations at large text sizes; labels wrap and touch targets remain independently accessible. The dock is a real Stack overlay above the full-height root scroll viewport. Its trailing clearance is part of scroll extent, not a reserved bottom panel; system bottom inset is included once. Content can move behind the dock, and the final item can scroll completely above it. Host responsive regression passes at 320, 360, 393, 430 and 600 dp, at 1× and 2× text. The UX-R10 review board in `docs/design/evidence/d10i5-uxr10/period-capsule-comparison.svg` is a source-derived vector comparison using the existing canvas/card tokens and shared component dimensions. It supports light/dark review but is not a screenshot of the installed app, nor a substitute for owner visual acceptance.

## Stage 2.4 accepted shared-control baseline

- `TogetherSegmentedControl` is the shared rounded tonal segment control. Its track and selected segment use the approved light/dark tokens below, with no full-width underline indicator. It uses equal-width horizontal segments when labels fit, then a full-width vertical arrangement when width or text scale requires it. It keeps full labels, semantics, keyboard focus, 48 dp targets and selection through layout changes. Plans and Care workspace tabs use this component; animated selection respects reduced-motion settings.
- `TogetherFilterPill` supplies compact rounded single- or multi-select filters; feature owners retain their category colors, selection behavior and scrolling/wrapping policy.
- `TogetherDropdownField` uses a full-width anchored menu aligned to its field, scroll-constrained to available viewport/keyboard space, with full-width option targets and sage selected styling. Back and outside taps dismiss without losing form state.
- `TogetherDateField` and `showTogetherDatePicker` retain Flutter's accessible native calendar, year/date-input modes, feature-specific bounds and locale-driven weekday order. The selected date uses a readable sage surface in both themes; action buttons have safe margins and accessible targets. A custom Monday-first calendar is intentionally not introduced.
- Root-level sheets/dialogs and nested fields resolve current theme values while open; they do not depend on stale theme snapshots. Form selections and values survive live appearance changes.
- Historical D10.5 four-root dock/FAB note: **superseded by the D10.6.I2–I4 owner-approved direction above**. The D10.6 implementation uses five roots, no global FAB and the recessed UX-R10 period capsule.
- Calendar and Insights share the compact 30 dp visual period-navigation capsule with 48 dp touch targets, merged arrow control and visible dividers. Calendar Month/Year shows a left calendar-check shortcut only away from today; Insights shows it away from its current period. The capsule expands/collapses over about 200 ms with reduced-motion support and stationary arrows. Insights period ranges use localized abbreviated month names.
- Care kit quantity controls share inventory state; plus on unknown quantity initializes one, and status/summary updates immediately. Profile Appearance has 24 dp before its heading, 12 dp before the selector and 16 dp bottom padding above the safe area.

### D10.6.I5.G owner visual correction token map — 2026-12-24

The following values are centralized in `TogetherColors`; pages consume shared components rather than scattering component colors:

| Component role | Light | Dark | Consumer |
|---|---:|---:|---|
| Floating dock surface | `#202320` | `#303A34` | `TogetherNavigationDock` |
| Dock selected icon surface | `#C5DECB` | `#C5DECB` | `TogetherNavigationDock` |
| Dock selected icon foreground | `#202320` | `#202320` | `TogetherNavigationDock` |
| Dock inactive icon and labels | `#E4EAE4` | `#E4EAE4` | `TogetherNavigationDock` |
| Contextual primary action surface/foreground | `#C5DECB` / `#202320` | `#C5DECB` / `#202320` | `TogetherButton` primary |
| Segmented track | `#DFE8DD` | `#303630` | `TogetherSegmentedControl` |
| Selected segment surface/text | `#FFFFFF` / `#202320` | `#526353` / `#F4F4ED` | `TogetherSegmentedControl` |
| Unselected segment text | `#626860` | `#B3BCB3` | `TogetherSegmentedControl` |
| Grouped leading icon | `#527359` | `#B5CDB8` | `TogetherGroupedRow` |
| Grouped trailing chevron | `#626860` | `#B3BCB3` | `TogetherGroupedRow` |

`TogetherTheme` also sets the general `onSurfaceVariant` icon/text role to the secondary foreground token. Feature-specific success, warning, error, category, activity and light-pastel foregrounds keep their existing semantic colors. `TogetherGroupedListCard(showDividers: false)` supports airy Settings grouping without per-row cards or ordinary divider lines. `TogetherResponsiveActionHeader` measures the active title/action at current scale and emits either same-row A or full-width C; it does not truncate or shrink content. Calendar Month/Year headings now display the selected month and year together, and the accepted UX-R10 recessed capsule remains unchanged.

Safe visual evidence for this correction is in `docs/design/evidence/d10i5g/owner-review-components.svg`. It is a source-derived illustration mapped to the approved tokens, not an installed-app capture. Flutter host golden renders exercise the real shared widget composition; the test font fallback means their bitmap labels are not suitable for owner typography review. The owner must review the installed app visually while `FLAG_SECURE` remains enabled; no screenshot bypass is allowed.

This accepted component behavior is the baseline for subsequent UI work. It does not imply all future localized strings, every Material control variant, physical-device behavior, or assistive-technology combinations have been exhaustively reviewed.
