# Design approvals

## D10.6.I2–I4 — approved product architecture and interaction direction (2026-12-24)

The latest owner approval supersedes conflicting earlier D10.5 navigation and interaction decisions. Normative direction: five permanent destinations (Today, Calendar, Plans, Care, Insights); roots-only genuine floating dock with five equal accessible slots, no opaque full-width dock panel and enough reserved scroll end clearance; no global FAB or permanent action menu; contextual creation keeps all existing canonical workflows discoverable. Calendar has a Schedule action and dedicated grouped Schedule workspace. Plans uses true Plans/Goals peer tabs; Care uses true Overview/Care Kit/Activities peer tabs. Cycle remains a dedicated private Care workspace with direct global Settings access to the existing settings owner. Your Space stays secondary; Settings becomes a compact grouped index with dedicated focused settings pages.

Gregorian/Jalali is one global Settings → Calendar preference and applies consistently to user-visible dates, including Cycle and Insights. It must not rewrite canonical dates, recurrence anchors, scheduled occurrence times or event instants. UX-R10 has an approved recessed period-control capsule: its fill equals the app canvas semantic background token within the containing card, with no raised surface, prominent border, elevation or shadow. Apply to compatible Calendar Month/Year, Insights period and date-picker navigators. Dedicated synthetic light/dark comparison and owner visual acceptance are required. The normative contract is `UX_CONSTITUTION.md`; I5 packages A–G implement it. The release/security boundary and D11 proposal are unchanged.

## Settings → Data management — approved backup/restore behavior (2026-12-20)

The owner approved portable encrypted backups protected by a user-defined passphrase; fully offline operation; and replacement-based restore only after validation and explicit confirmation. The Settings destination reuses Together's existing Settings hierarchy, card and button styles, modal presentation and application lock; no separate navigation system or design language is introduced. Data management explains the included and excluded record domains, warns that forgotten passphrases cannot be recovered, and discloses that an older backup may restore records deleted after it was created. Restore preview summarizes only supported domain names and schema version, then asks before replacement. Cycle records restore concealed with tracking and estimates off. Production persistence remains closed, so user actions stay disabled until required security gates pass.

## SEC-020 — application access privacy (Option A approved 2026-12-20)

The owner approved application-wide protection using Android system authentication: strong biometric authentication with Android device PIN, pattern or password fallback. Together requires authentication on cold launch, conceals personal content on backgrounding, relocks after 60 seconds of inactivity or a device-lock event, and provides a manual Lock now action. A dedicated Together lock screen and Privacy controls are required; there is no bypass setting. Android recent-app previews must not expose application content. This approval authorizes implementation within the existing native Android integration and dependencies; it does not change SQLCipher, Android Keystore or production persistence gates. Runtime evidence remains separately required, and physical-device security evidence cannot be inferred from emulator results.

Later scoped approvals and implementation notes supersede earlier “pending” or placeholder status text for the same feature. The Phase 3.4.4 entry below records the current Cycle completion boundary.

## R0 — approved redesign architecture and presentation direction (not implemented)

The owner approved the R0–R8 redesign program as a target separate from current screens. **Historical note:** the later D10.6.I2–I4 owner approval supersedes this four-destination target for current I5 work with five permanent destinations. Earlier accepted implementation evidence remains preserved. See the current [`UX_CONSTITUTION.md`](./UX_CONSTITUTION.md) and Spec Kit feature 014 for the normative map.

The approved visual direction keeps the existing palette as a starting point and specifies pastel editorial surfaces, adaptive pages/sheets/dialogs, shared fields and footers, one-principal-action details, accessible controls, soft-red destructive/error states and a sage-charcoal dark theme with retained pastels. This R0 record did not finalize typography, icon family or tokens. Later scoped approvals supersede those open points. No screen redesign or application behavior is approved for implementation by this R0 record; R0 itself is documentation-only, and R1–R8 require their scoped implementation reviews.

The owner explicitly approved the shared design system concept and authorized Phase 1 implementation on 2026-11-29. This approval does not extend to the illustrative showcase preview or any production feature screen. For each production page or significant new component, define requirements, review an interactive concept outside the repository, refine and obtain explicit approval, then await a dedicated implementation prompt. Preserve approved designs.

## R1.1 — Visual Foundation Tokens (accepted)

The owner approved the R1.1 visual foundation specification: exact light/dark foundation colors, preserved signature colors and gradients, independent semantic foreground/background pairs, platform system sans-serif typography hierarchy, spacing and radius scales, and the debug-only foundation showcase. Focused tests, analysis and visible-emulator runtime verification were completed; the user accepted R1.1 at checkpoint `d76ac5d0fd69dcbecac0fe03873745045e565f70`. R1.1 did not approve feature-page redesign, navigation, persistence changes or R1.2 implementation.

## R1.2 — Cards, Buttons and Iconography (implementation authorized)

The owner approved the shared Featured, Standard, Compact record and Inline supporting cards; Primary, Contextual primary, Secondary, Exceptional emphasis, Destructive and Tertiary buttons; 48dp icon-button targets with soft circular treatment; compact anchored overflow menus; and Lucide as the icon family. Ordinary Save buttons are sage, superseding the earlier charcoal Save treatment; charcoal remains for exceptional emphasis. The implementation is limited to shared components and the debug showcase. It does not authorize feature-page migration, navigation changes, domain/persistence changes or R1.3. See `DESIGN_SYSTEM.md` for exact component rules and vendored Lucide source/license records.

### R1.2 revision — Swipe-to-Reveal Actions (approved; implementation ready for visual acceptance)

The owner rejected the desktop-style record overflow presentation and approved a shared mobile-first slidable card. Common record actions reveal beneath a translating, unchanged-width foreground card on one configured horizontal direction. The continuous semantic-pastel tray is clipped with the original rounded card composition. Actions adapt to width/text scale, retain named accessibility actions when not visibly exposed, and never execute on a full swipe. One card may be open per collection; reverse swipe, vertical scroll, outside tap, navigation/removal and Android Back dismiss safely. An explicitly dismissible collection hint is allowed.

Automatic direction follows reading direction (left in LTR, right in RTL); explicit physical Swipe left and Swipe right override it. The shared preference/configuration interface is in-memory only in R1.2; durable storage is deferred to Your Space → Settings → Personalization → Swipe actions. Record details retain alternative access to actions. Complex/workspace actions use bottom action sheets, lightweight selectors may keep anchored menus, details remain content-first, and destructive actions require confirmation. This approval does not authorize application-wide feature migration or Settings redesign. The earlier anchored record-action showcase is superseded; existing anchored menu APIs and non-record selector uses remain supported. Dark neutral icon buttons gain a discernible outline/fill, and destructive menu/icon text uses accessible dark-theme error foregrounds without changing light appearance.

The owner explicitly approved Phase 2 Option A — separate quick action — on 2026-11-29. This covers the application shell and navigation, not the individual feature pages.

The owner initially approved Year View Concept A — individual miniature calendars — for Phase 3.2. This was superseded by the annual overview below.

The owner superseded miniature-calendar Concept A with the minimalistic “The year ahead” annual overview. It is the implemented annual mode included in the Stage 2 accepted Calendar.


The owner approved compact event-details Concept B and purpose-based modal dismissal: event details and daily schedules use X and a drag handle; calendar sources use Done and a drag handle; quick actions use a drag handle; create/edit forms use Cancel and Save; confirmation dialogs use Cancel and Confirm. Close styling is neutral, modal heights are content-driven, repeated information and redundant dismissal actions are avoided, and accessible labels, safe areas, system back, and unsaved form data are preserved. The existing quick-actions X remains pending separate scoped work.


The owner approved the Phase 3.3 Daily Agenda design and dedicated implementation prompt. It is entered from Today and Calendar, groups activities by local time and keeps completion temporary and reversible. It is implemented and included in Stage 2 closure. Production scheduling, native calendar integration, persistence and reminder engines remain deferred.


The owner approved Phase 3.3 Agenda refinements: a two-line date header with compact Today control, a rolling seven-day strip, a compact activity and completion summary with progress ring, top-aligned activity controls, and system-preferred 12/24-hour time presentation. The Calendar entry date anchors the strip when outside the current rolling window. Existing Agenda sections, navigation, event details, and temporary completion behavior remain unchanged. These refinements are included in the Stage 2 accepted Agenda.


The owner approved Phase 3.4.1 Care Overview: upcoming, confirmed ongoing, everyday and optional-tracking states; visual concealment of cycle information; temporary reversible completion; and links to Care kit and Preferences destinations. Synthetic fixtures are restricted to debug demo use. Production health data, prediction, persistence and automated reminders remain deferred. Later phases implemented Care kit, Preferences and Cycle consent flows.

Approved Care refinements include a unified segmented selector, an optional-tracking information action, shared completion progress, meaningful pastel activity icons, and a welcoming unconfigured care kit summary. These retain temporary completion and the approved Care destinations.

The owner approved Phase 3.4.2 Care kit as a session-only inventory within Care, with quantity and expiry shown independently, protected forms, confirmation before deletion, and no medication advice or scheduling. Normal mode starts empty; fictional demo items are debug-only. Production storage and reminders remain deferred.

Approved Care kit corrections include separate summary metrics, compact quantity controls, prioritized expiry warnings, an editorial form, and clearer cycle visualization and action alignment. The earlier Cycle details placeholder was replaced by the Phase 3.4.4 implementation below.

The owner approved Phase 3.4.3 Care preferences: session-only, explicitly shared details with contextual scope and inclusive temporary expiration. Likes may increase future suggestion relevance; dislikes may exclude unwanted suggestions; boundaries are hard constraints within their context; expired preferences must not influence suggestions. The rule engine, learning, and production persistence remain deferred.

Approved Care preferences refinements use a unified preference-type selector and an editorial details sheet with category and type pills, structured metadata, and clear edit and delete actions. These refinements are included in the Stage 2 accepted Care UI.

## Phase 3.4.4 — Cycle details and settings

The approved Cycle details and history design is implemented through Milestones A–F, with F.5 final regression and visual validation complete. It includes a dedicated secondary page with Overview and History, recorded-history calendar ranges, cycle statistics, record creation/editing/completion/details/deletion, and synchronized Cycle settings. The approved settings work includes explicit tracking consent, enable/disable confirmation, recorded-history estimates, configurable preparation windows, independent privacy concealment, and confirmed history deletion. The state and records are session-only. This milestone is complete at the approved UI and session-functionality scope; persistent health-data storage and the other production safeguards below remain deferred.

Final F.5 validation on 2026-12-01: 262 default tests passed, including 162 Cycle/Care regression tests and 22 Cycle settings tests; `flutter analyze` reported no issues; formatting verification found no changes; managed-emulator reload and fresh runtime-log review succeeded without reported Flutter exceptions. These results validate the current implementation scope and do not imply production persistence, encryption, or authentication.

## Phase 3.4.5 — Care activity library

The approved activity library and Care Overview integration are complete through Milestone F at UI and session-functionality scope. `ActivityDefinition` holds typed activity/category/context data and user-entered metadata. One `CareActivitySession`, owned by `CarePage`, backs the Overview summary and the secondary library page. The library supports category filtering, add/edit, details, pause/resume, independent duplication drafts, and confirmed deletion. Overview counts describe saved and planning-available library entries only; they do not imply eligibility or schedule activities.

Milestone F acceptance review on 2026-12-01 verified creation, editing, pause/resume, duplicate cancellation and save, delete cancellation and confirmation, Overview synchronization, empty and all-paused states, and session preservation across permanent destinations. The default suite passed 303 tests; focused activity/library/Overview tests passed 77, Care/Cycle regressions passed 126, and one debug demo-mode integration test passed. `flutter analyze` reported no issues and formatting verification found no changes. The managed emulator screenshots and runtime-log review found no visible form issue or new Flutter exception. Earlier Android `FrameTracker` input-animation warnings were present in historical keyboard logs; they were not present in the final post-reload log.

Deferred: persistent encrypted activity storage and its data lifecycle; authentication/security integration; actual planning eligibility evaluation using consent, context, personal boundaries and availability; reminder/scheduling integration; historical activity logs; and production retention/export/deletion policy. No planning engine, persistence, or scheduling is implemented.

## Phase 3.5.1 — Insights Overview (accepted scope)

Milestones A–F are complete at the analytics foundation, dashboard, chart, consistency, secondary-metric, and personal-goal summary scope. The approved editorial page presents a neutral summary, six category cards, an elapsed-data trend chart with future-bucket markers, a coverage-aware rolling consistency heatmap, denominator-explicit self-initiated/reminder ratios, and up to three goal previews. Personal goals remain session-only. Stage 3.8.B separately implements a Manage goals action and full Goals workflow within the existing visual system. Neither approval authorizes persistence or production logging.

## Stage 3.8.B — Personal Goals workflow (implemented)

The Goals concept is approved as a distinct destination linked from Insights. It includes active and completed goals, progress summaries, goal creation/editing, details, pause/resume, explicit completion/reopen, and confirmed deletion. Progress derives only from effective Recorded Actions via the existing calculator. The workflow follows the Together design language and retains app-scoped session ownership while the production persistence gate remains closed.

## Stage 3.8.B.1 — UI interaction consistency (approved and implemented)

Collection and management screens remain full pages. Self-contained create/edit forms and simple item details use modal bottom sheets; detailed history, analytics, and complex multi-step workflows use full pages. Destructive actions require confirmation, and unsaved form changes require discard confirmation. Shared form fields, selectors, buttons, and date pickers are reused; a new interaction pattern requires explicit design approval. The existing Create Goal and Edit Goal forms are root-level modal sheets following the Care Inventory form pattern. Goals overview and detailed progress remain pages. No other workflows were changed in this refinement.

Final acceptance on 2026-12-02: the 358-test default suite and focused Insights/domain/widget/shell suite (58 tests), analyzer, formatting, and diff checks passed. Managed emulator review covered reporting periods, historical navigation, empty/unavailable/paused/completed goal states, dark mode and 320 dp at 2× text. Runtime review found startup renderer-width-zero notices and skipped frames only; no reproducible Flutter exception or overflow was observed. Production history and reminder logging remain unavailable.

## Stage 3.8.B.2 — Recorded Action form interaction consistency (approved and implemented)

Quick Log and self-contained action correction forms use root-level modal bottom sheets with the shared `showTogetherModal` helper and the Goal/Care Inventory form pattern. Shared selectors/date fields, external labels, neutral filled inputs, scrollable content, fixed Cancel/Save actions, safe-area/keyboard handling, discard confirmation and draft retention after save failure are preserved. Action History remains a full page. The existing action detail sheet remains unchanged; correction waits for its route transition to finish before opening the form, avoiding stacked sheets. No repository, schema, persistence-gate, or action semantics changed.

## Stage 3.8.C — General Activity Library (approved and implemented)

The Profile Activity Library is a full-page collection with the secondary-page header, title “Activity library.”, subtitle “Little ways to make her feel loved.”, sage summary card, section/Add action, horizontal category filters and rounded activity cards with category/context metadata. It reuses the existing Care Activity Library implementation and presentation components. Create/edit forms and simple details use root-level `showTogetherModal` sheets; destructive deletion is confirmed and dirty forms protect drafts. General Activity Library, contextual Care Activity Library and Quick Log share the existing `ActivityRepository`/provider boundary and the single app-scoped `CareActivitySession` when the production gate is closed. No category or canonical field was added. Normal mode remains empty unless a user creates an activity; demo fixtures remain in-memory.

## Stage 3.8.C.1 — Activity form density and secondary headers (implemented)

The shared activity form uses `TogetherDropdownField` for activity classification and compact selectable filter pills for multiple contexts. The compact pills size to active text metrics, preserve 48 dp targets and wrap as needed. Edit drafts retain all definition fields. Duplicate drafts copy source values without acquiring a new identity until Save is submitted. The shared `TogetherSecondaryPageHeader` places Back and the Together wordmark in one row, with the Profile control on the right where appropriate; Activity Library, Action History, Goals and Agenda use it. Cycle details/settings retain their privacy-control header exception.

## Stage 3.8.C.2 — Canonical Activity Classification (approved and implemented)

General activity purpose uses stable codes for Communication, Romance, Quality time, Care, Surprises and Occasion preparation. Specialized Care type retains Comfort, Practical help, Preparation, Quality time and Personal gestures. The form requires a General category for new activities and shows the optional Care category only when General category is Care. The General Library displays and filters by General category; the Care Library retains specialized Care filters and context-based eligibility. Both views use the same definitions and shared form. Existing unclassified definitions remain visibly unclassified.

The approved schema-v6 migration is additive and does not infer a General classification or alter historical snapshots. Newly recorded snapshots capture the category information selected at that time. The activity planning-availability text is “Include this activity in future planning suggestions.”

## Stage 3.8.C.3 — Interaction and terminology consistency (approved and implemented)

Section-header Add controls use the compact shared button with an explicit object noun, plus icon, 32 dp normal-scale visual pill and minimum 48 dp touch geometry; page-level and empty-state actions retain their stronger presentation. Care Activity details now foreground canonical General classification and optional Care subtype before the name/status and structured details; Edit is primary, pause/resume and duplicate are secondary, and confirmed Delete is separated. Context UI says “Relevant situations” with the helper “Choose when this activity is relevant.” Existing context behavior and “Any time” exclusivity are unchanged. Goal target copy is period-specific and clarifies that the target counts recorded actions. Goal Details remains a full-page experience with distinct zero-history and unavailable-history states and recent eligible actions when available. No domain, repository, schema or persistence behavior changed.

## Stage 2.4 — shared control and interaction refinements (accepted)

Stages 2.4.A–G.2 are implemented as the baseline for future screens. The shared segmented control adapts between horizontal and vertical layouts, retains full labels and selected-state semantics, and supports the Care-specific selection animation with reduced-motion behavior. Shared filter pills preserve each feature's filter state. Dropdowns are anchored and match their field width; date fields use the shared native accessible date picker with Together sage selection, bounded dates, and balanced Cancel/Select actions. Open overlays respond to live theme changes. The floating dock has improved dark contrast, the sage FAB remains prominent, and Calendar's merged period control keeps its capsule/divider styling.

The compact animated period navigator is shared by Calendar Month/Year and Insights. A calendar-check shortcut appears outside the current date/period and returns the view to today/current period; the arrows remain stationary and the capsule animates without a vertical jump. Insights range labels use localized abbreviated months. Care kit incrementing an unknown quantity initializes it to one and updates shared inventory state. Profile Appearance spacing is 24 dp from the Settings & privacy row to its heading, 12 dp from heading to selector, and 16 dp above the safe area.

Stage 2.4.G.2/current follow-up validation on 2026-12-02: 405 default tests passed, including 51 focused Calendar/navigator/Insights/Profile tests; analysis, formatting and whitespace checks passed; managed reload and light/dark/narrow visual checks completed. The dock adapts to two rows at 320 dp / 2× text. The 320 dp Profile sheet remained scrollable and its selector stayed above the safe area. No reproducible runtime exception was found. Stage 2.5 documentation-only closeout did not rerun tests.

## Stage 2.5 — final consolidation

Stage 2 is closed at the approved shell, UI, and current session-functionality scope. This acceptance does not imply persistent storage, production logging, encryption, key management, native Calendar integration, production reminders, or secure lifecycle behavior. Stage 3 begins with technology and security verification.

## Stage 3.8.D — Saved Ideas Concept B (approved)

The approved Saved Ideas design is category-first, with four selectable tiles (Gift, Activity, Message, Other), followed by a required title and optional personal notes. Category-specific title and note hints guide entry without adding unsupported fields. The full-page collection uses All and category filters, compact Add idea actions and simple idea cards; simple details use a sheet, and deletion requires confirmation. Create/edit use root-level protected modal sheets. Existing SavedIdea fields, identity, creation timestamps and provider/gate behavior are retained. The screen uses the existing session path while the production persistence gate remains closed; demo data is not persisted and ideas do not auto-convert to activities, reminders or plans.

## Stage 3.8.E2.A–B — Message Treasury collection and writing editor

Message Treasury is a Profile-accessible secondary page with the subtitle “Your words, kept close.” It uses search, built-in/custom category filters, Saved/Drafts/Archived status filters, compact Write a message actions and session-only message cards. Writing uses a root-level Concept A sheet with visible category tiles, optional title, multiline body, expandable private details and occasion association, preview, fixed save/draft/cancel actions and dirty-draft protection. This milestone does not add details, sharing, archive management, reminders, sending or persistence; all message content remains in one app-scoped in-memory session while the production gate is closed.

## Stage 3.8.E2.C — Message Details and lifecycle management

Message cards open a root details sheet with category/status, dates, a cream reading surface, body-only copy/share, private-note and occasion sections, explicit sent confirmation/undo, edit, archive/restore and destructive delete. Manual sent state is independent of lifecycle status and does not imply delivery or create Recorded Actions. Pending reminder behavior remains deferred to E2.D.
## Stage 3.8.E2.D — Message Reminders

Approved implementation uses a Reminders section in Message Details below Copy/Share and above private metadata. It displays the message-appropriate fixed purpose wording, active count, and compact Add reminder action. Reminder cards use a soft blue connection surface while active and neutral surfaces otherwise; management actions expand in place. The root modal editor supports a specific local date or an actual existing occasion with offsets of on the day, 1, 3, or 7 days before, required local time, resolved summary, privacy note, fixed Cancel/Save footer, and discard protection. This milestone does not implement notification delivery or scheduling infrastructure.


## R1.3 — Form controls and interactions (design approved)

The owner completed the interactive R1.3 design review on 2026-12-16. This entry restores the selected lettered-option meanings that were missing from the repository record. The selected choices below are approvals; they do not authorize feature-page migration, persistence changes, navigation redesign, or security-setting changes. R1.3.0 source inspection is complete. R1.3.1 and R1.3.2/C1 have completed scoped acceptance; R1.3.3 is authorized by its dedicated implementation specification and remains pending owner acceptance.

### Text fields

- Focused outline: Option A.
- Validation placement: inline.
- Multiline text field presentation: Option B.
- Auto-growing textarea maximum-height behavior: Option B.
- Character counter: Option A; counters appear only when a character limit is configured.
- Prefix and suffix presentation: Option A.
- Semantic icons: contextual.
- Trailing field actions: Option A.
- Clear behavior: all applicable clearable fields.
- Preserve the existing `TogetherTextField` public API and compatibility while extending it. Clear behavior must respect disabled/read-only/non-clearable states; character limits must be enforced consistently; multiline content grows only to its configured maximum and then scrolls internally.

### Keyboard and form-footer decisions — recovered option definitions

**Keyboard behavior — Option C: context-aware keyboard with explicit manual switching.**

The field selects an appropriate keyboard automatically, while allowing the user to switch when needed. Examples from the approved review:
- Email fields use an email keyboard.
- Budget and quantity fields use a numeric keyboard.
- Website fields use a URL keyboard.
- Search fields use a search-enabled keyboard/action.
- Notes and descriptions use a standard text keyboard.

This is not a single fixed keyboard for every field. The manual switch is an available user override and must not silently change or clear the entered value.

**Keyboard navigation — Option C: contextual Next/Done.**

- Use Next when another eligible field follows.
- Next moves focus to the next eligible field.
- Use Done on the final eligible field to dismiss the keyboard.
- Multiline fields may use Enter to insert a newline rather than prematurely advancing.
- Validation must not discard entered content.
- When focus advances, the next field scrolls into view and is not obscured by the keyboard or footer.

**Keyboard dismissal — Option C: combined dismissal.**

The keyboard can be dismissed by:
- Tapping outside the active field where the target is not an interactive control.
- Scrolling the form.
- Using Done on the final field.
- Android Back.

Interactive controls must still perform their own action and must not accidentally dismiss the keyboard instead of responding to the tap. Dismissing the keyboard must not discard form state.

**Form footer while keyboard is open — Option C: adaptive contextual footer.**

- With the keyboard closed, show the full footer with equal-width Cancel and Save actions.
- With the keyboard open, transition to a compact contextual action such as Done.
- Save remains accessible after keyboard dismissal.
- The transition is smooth; neither fields nor validation feedback may be covered.
- Respect safe areas and available viewport height.

### Date picker — recovered option definitions

**Date selection presentation — Option C: bottom-sheet calendar.**

The calendar opens as a bottom sheet over the existing page. It preserves the underlying form state and uses comfortable touch targets and Together pastel styling. It provides Cancel and Confirm actions. Date changes are provisional until Confirm; Cancel or Android Back discards provisional changes. Reopening the picker restores the committed date. The separate official-holiday workspace is not part of this picker approval.

For context, the reviewed presentation alternatives were: Option A, compact native calendar dialog; Option B, full-screen calendar; Option C, bottom-sheet calendar. Option C was selected.

**Calendar month navigation — Option C: arrows plus optional horizontal swipe.**

- Previous/next arrows are available.
- Horizontal month swiping is also supported.
- Month navigation must work in LTR and RTL.
- Navigating months must not accidentally change the committed selected date.
- Preserve the selected date while browsing months.

For context, Option A was arrow navigation only; Option B was swipe navigation; Option C combines arrows and optional swipe. Option C was selected.

**Date selection behavior — Option B: select, then confirm.**

- Tapping a date highlights it provisionally.
- The picker remains open.
- Confirm applies the selected date.
- Cancel and Android Back discard the provisional date.
- Reopening the picker restores the committed date.

For context, the reviewed alternatives were Option A, immediate selection and close; Option B, select then confirm; Option C, hybrid behavior. Option B was selected.

**Date picker shortcuts — Option B: standard quick shortcuts.**

Provide standard shortcuts such as Today, Tomorrow and Next week where the component context supports them. Shortcut selection remains provisional until Confirm. Shortcuts are optional per component; do not add them to every date field by default.

For context, Option A provided no shortcuts; Option B provided standard quick chips; Option C was contextual shortcuts. Option B was selected.

**Date range selection — Option B: unified date/range picker.**

Use one shared calendar interface for both endpoints:
- Select the start date, then the end date.
- Visually highlight the complete interval.
- Confirm applies the range together.
- Cancel or Android Back discards provisional range changes.
- The end date cannot precede the start date.
- Selecting a new start date resets an incompatible previously selected end date.
- Same-day ranges are allowed.
- Existing committed values remain unchanged until confirmation.
- Support RTL and LTR.

For context, Option A was single-date only; Option B was a unified date/range picker; Option C was a dedicated range picker. Option B was selected.

### Time picker — recovered option definitions

**Time selection — Option B: coordinated scrollable wheels.**

Use three coordinated scrollable wheels for hours, minutes and AM/PM in 12-hour mode. Wheels snap smoothly to valid values. Selection is provisional until Confirm. Cancel or Android Back restores the previously committed time.

**Time interval selection — Option B: unified start/end interface.**

Use one interface to select both start and end times. Each endpoint has its own value and uses the same approved wheel interaction. The end time cannot precede the start time unless the user explicitly configures an interval crossing midnight. Changes remain provisional; Cancel restores the previously committed interval.

**Time formatting — Option C: device regional default with a Together override.**

- Use the device's regional 12/24-hour preference by default.
- Support both 12-hour and 24-hour formats.
- Allow a Together-level override where the app's approved settings expose it.
- Apply formatting consistently across time fields, intervals and event times.
- Changing presentation format must preserve the underlying selected time.
- In 24-hour presentation, do not show an AM/PM wheel; in 12-hour presentation, include it.

**Time precision — Option C: five-minute increments with precise entry.**

- Five-minute increments are the default wheel step.
- Provide exact-time entry for minute-level precision (for example, 09:32).
- Switching between wheel and exact-entry modes preserves the selected time.
- The configured time-format preference applies to both modes.
- Validate exact entries and keep wheel and text-entry values synchronized.

The selected Option B time-wheel and interval behaviors above are the recovered approved semantics. The original unselected alternative descriptions for these two time decisions were not recovered and are intentionally not reconstructed.

### R1.3.2-C1 — Date and time consistency corrections

The owner approved these screenshot-driven corrections while R1.3.2 remains pending acceptance:

- Date-range selection uses a continuous soft-blue band through adjacent dates and week rows, with sage circular start/end markers. The band reaches each endpoint center and respects same-day ranges, RTL/LTR, month boundaries and dark appearance.
- Single-time and interval selection share one coordinated wheel with a continuous rounded selection band. Precision uses the shared segmented control with a soft track, sage selected state and the labels “5 min” and “Exact.”
- Exact entry separates numeric hour/minute fields from AM/PM selection. Twelve-hour mode uses an accessible AM/PM segmented control; 24-hour mode omits it. Exact minutes are preserved across precision changes; an unrepresentable five-minute conversion is rejected with feedback rather than rounded.
- Interval selection uses explicit Start time and End time tiles as its endpoint selectors. Provisional values and missing endpoints are shown clearly, Apply remains unavailable until valid, cancellation preserves the committed interval, and overnight behavior remains explicitly configured.
- Date/time fields share geometry and retain a consistent trailing-action slot when an optional clear action appears. Picker sheets size to content within the safe viewport, scroll as needed and keep actions accessible with the keyboard open.

These corrections preserve existing public APIs, provisional confirmation and validation behavior. They do not authorize feature-page migration, persistence changes, schema changes, Jalali conversion or R1.3.3 work.

### Selection controls

**Single selection:** Option D, adaptive selection list, with contextual hybrid presentation (Option C).
- Short lists use compact chips.
- Medium lists use lightweight rows.
- Long lists use searchable bottom sheets.
- Adaptation considers available space, label length, accessibility settings and context, not item count alone.
- Searchable lists use contextual discovery: search, recently used items when relevant, and browse-all with logical or alphabetical grouping.
- Selection sheets use adaptive height and a sticky bottom Apply action. Apply commits provisional changes; Cancel and Android Back discard them.

**Multi-selection:** adaptive multi-selection, Option C.
- Short categorical selections use chips.
- Structured lists use lightweight checkbox rows.
- Long lists use searchable multi-selection sheets.
- Inline selection applies immediately; dedicated sheets use provisional selection and Apply/Cancel.
- Selected-item presentation is adaptive: individual removable chips for a few items, compact summary for many.
- Searchable discovery follows the single-selection pattern.

**Checkboxes:** supporting-description presentation, Option B. Independent checkboxes are the default; grouped behavior is contextual (Option C), with Select all only where useful and support for unchecked, partially selected and fully selected states.

**Switches:** traditional switch with external label, Option A. Confirmation is contextual (Option C): routine settings update immediately; permission-related and consequential changes receive appropriate explanation or confirmation; destructive operations use dedicated confirmation workflows.

**Segmented controls:** soft connected segments, Option A. Use for small mutually exclusive choice sets only.

### Sliders and filters

**Sliders:** Option C, slider with prominent numeric value and plus/minus adjustment. Update behavior is contextual (Option C): standalone preferences update immediately; form values remain unsaved until Save. Precision is Option C: configured increments plus exact numeric override, with valid range enforcement and synchronized controls.

**Filter chips:** soft filled chips, Option A. Selected chips use soft pastel fill; unselected chips use neutral surfaces; multiple filters are supported and unnecessary checkmarks are avoided.

**Filter organization:** contextual presentation, Option C. Frequently used filters remain in a horizontal scrolling row; less common filters open in a dedicated advanced-filter workspace.

**Advanced filters:** adaptive filter workspace, Option C, with searchable discovery, relevant grouped/expandable sections, reusable controls, Reset all and sticky Show results.

**Filter application:** contextual, Option C. Inline filters update immediately; advanced-filter changes remain provisional until Show results. Cancel and Android Back discard provisional changes.

### Form architecture, validation and state

**Form organization:** contextual hybrid, Option C. Essential fields remain visible; secondary sections expand as needed.

**Section expansion:** contextual expansion, Option C. Essential sections remain open; secondary sections expand independently; multiple secondary sections may remain open. Collapsing never clears values.

**Cross-section validation:** guided recovery, Option C. Save validates the entire form, shows an error summary grouped by section, and lets the user open the relevant section and focus the invalid field. Field-level messages remain inline. Entered values are preserved.

**Form-state preservation:** contextual, Option C. Temporary navigation preserves in-memory form values, expanded sections and scroll position. Persistent draft storage is deferred and is not authorized by this approval.

**Unsaved changes:** contextual safeguards, Option C. Android Back and explicit Cancel request confirmation before discarding dirty form state. Switching sections or opening a picker does not. Keep editing preserves changes; Discard clears the unfinished form.

**Form footer:** contextual footer, Option C. Save is the primary sage action and Cancel is quieter. The footer adapts to keyboard visibility, safe areas and screen size without obscuring fields or validation. Save remains reachable after keyboard dismissal.

**Save feedback:** contextual, Option C. Show progress in the Save action, prevent duplicate submissions, show lightweight success feedback, and preserve the form with retry on failure.

### Empty, loading, error and accessibility behavior

- Empty/no-results behavior: contextual recovery, Option C. Distinguish genuinely empty collections from search/filter no-results and offer relevant recovery actions.
- Loading behavior: contextual, Option C. Avoid indicators for quick operations; use inline progress for search and skeletons for long retrieval when appropriate.
- Error behavior: contextual recovery, Option C. Preserve selections and entered data, explain the problem and provide retry.
- Accessibility: context-aware, Option C. Semantic labels/roles, screen-reader announcements, comfortable touch targets, visible focus, RTL/LTR, system text scaling, reduced motion and appropriate haptics. Color, sound or vibration must never be the sole state signal.

### Design-system governance and implementation boundaries

**Governance:** Option C — design-system governance.
- One shared token and component foundation.
- Approved contextual variants only.
- Feature-specific exceptions require documented justification, token reuse, accessibility compliance and regression coverage.
- No feature-specific duplicate implementation of an existing shared component.

R1.3 extends the existing shared foundation and preserves existing public APIs where feasible. It does not authorize feature-page migration, production persistence, schema changes, security-setting changes, authentication changes, backend redesign, or unrelated navigation changes. Component-local state, form-unsaved state, provisional selector state and committed application state remain separate.

### Record integrity

This entry records the recovered selected-option semantics from the original R1.3 interactive review. Where an unselected alternative's exact wording was recoverable, it is included only as context. Where it was not recoverable, it is explicitly left unspecified rather than inferred. The consolidated R1.3 implementation specification remains the source for full component requirements and acceptance criteria.

R1.3.0 architecture inventory is complete as source inspection only. R1.3.1 Shared Text Field Foundation and R1.3.2 Shared Date and Time Controls (including C1 consistency corrections) have completed their scoped acceptance. R1.3.3 Adaptive Selection Infrastructure is approved by the dedicated implementation specification. This authorization is limited to shared selection components, tests, showcase and documentation; production feature-page migration, persistence, datasets and navigation changes remain excluded.

For R1.3.3, the dedicated approved implementation specification clarifies contextual sheet actions: single selection confirms with Cancel / Select, while multi-selection confirms with Cancel / Apply (optionally including the selected count). This is the contextual realization of the general sticky Apply footer; it does not change provisional selection, cancellation or Back semantics.
