# UI/UX acceptance checklist

- [ ] Active Spec Kit requirements and owner-approved decisions identified; scope stays bounded.
- [ ] Existing shared components and semantic tokens reused; no local style duplicate added.
- [ ] Light and dark themes reviewed for semantic contrast and correct icon/text foregrounds.
- [ ] Representative compact/wide sizes, increased text scale, long content and RTL-sensitive layout checked.
- [ ] Keyboard-visible form fields/actions are reachable; input survives validation and cancellation as specified.
- [ ] Empty, populated, filtered-empty, unavailable, concealed, disabled and error states are truthful where applicable.
- [ ] Tap targets, semantic labels, selection/disabled state and focus order are meaningful.
- [ ] Back, modal dismissal, save/cancel, dirty state and return-to-origin verified.
- [ ] Content is not obscured by dock, FAB, insets, keyboard, modal or action footer.
- [ ] Functional tests, analysis, formatting and required runtime checks pass; no meaningful assertion weakened.
- [ ] Visual evidence is labeled accurately (host-rendered, runtime-observed, screenshot, owner-accepted).
- [ ] `FLAG_SECURE`, synthetic-data boundary, security gates and owner preferences are preserved.
- [ ] Outstanding owner decisions and verification gaps are recorded; no unapproved redesign or feature is claimed accepted.

## Selection and card geometry

- [ ] Root dock has exactly five equal-width hit regions in one row (slot-width difference ≤0.5 dp). At normal text scale target 64–68 dp height, 24 dp selected and 21–22 dp unselected icons, 11–12 sp labels and 5–6 dp icon/label gap. Labels and touch targets retain fixed alignment when selection changes.
- [ ] Selection completes in 300 ms with ease-out cubic, starts without an initial-render transition, and on interruption continues from the current rendered location. Reduced-motion mode sets the selection transition to zero duration.
- [ ] Test selected, intermediate, retargeted and completed indicator rectangles plus selected semantics; labels/hit targets remain stable.
- [ ] At intermediate selection frames, outgoing and incoming icon foregrounds are between their semantic selected/unselected endpoints; do not use endpoint-to-endpoint instantaneous color changes or fade-only selection.
- [ ] Dock's full-slot selection surface has the same height as the dock and width as one destination within 0.5 dp. At Today and Insights it reaches the matching outer dock edge within 0.5 dp and uses the matching outer capsule corner radius; interior slots use the continuous rounded segment treatment. Every animation frame stays clipped inside the capsule. Selection tests inspect start, intermediate, interrupted, reversed and settled geometry. The former 72–76 dp inset oval and 27 dp selected icon requirements are superseded.
- [ ] Calendar Month/Year selector is full available width, outside and immediately above the shared card; left/right edges match the card within 0.5 dp and segment widths differ by ≤0.5 dp. At normal comfortable width, the shared body is approximately 260–280 dp, five-week rows spread through it, six-week rows compact into it, and four Year rows fill it. Month/Year changes leave card, filter and Coming up bounds within 0.5 dp at the same period/viewport/scale. Increase height only for measured text needs.
- [ ] Calendar filters use an equal-width/equal-height 3×2 grid when measured content fits at normal comfortable widths; compact/localized/increased-scale layouts reflow to two columns. Normal visual chip height is 40–42 dp, interactive target ≥48 dp, and gaps are 8 dp. All six labels remain visible, dots remain visible for non-All categories, and selected uses sage/dark ink in both themes. No horizontal scroller or one-chip-per-row stack is present.
- [ ] Every `TogetherEmptyState` with an icon places it in the same heading row as its title. Icon and title centers differ vertically by no more than 2 dp; supporting copy starts below the row; action follows copy. No icon is added where the card has no semantic need for one.
- [ ] The actual Today “Nothing scheduled for today” card uses the shared horizontal icon/title row; widget-family evidence alone does not satisfy this route check.
- [ ] Selection inventory covers the dock, Calendar Month/Year, Planning Plans/Goals, Planning Active/Completed, Care Overview/Care Kit/Activities, Insights periods, Appearance, global calendar-system selection, date/time selectors and message-reminder schedule method. Tests prove intermediate movement and stable indicator element across Planning/Care tab updates. Multi-select filters, checkboxes and option-card pickers are documented as exclusions.
- [ ] Card comparisons use equivalent parent width and exactly one 24 dp gutter. Standard card content inset is 16–20 dp; related standalone cards use the parent-owned 12 dp gap.
- [ ] Empty-state action is at least 48 dp high, intrinsically sized when content fits, and aligned to the card content edge within 0.5 dp. It fills only when measured label/icon/padding exceeds available width.
- [ ] Verify these layouts at 320, 360, 393, 430 and 600 dp, at 1× and 2× text, in light and dark themes. No horizontal overflow, clipped meaningful text or forced font shrink is present.
- [ ] Regression tests measure dock selected-surface-to-slot coverage (including both outer ends), icon/label centerlines, selector/card edge alignment, Calendar body and tile rectangles, filter columns and equal pill geometry at 320/360/393/430/600 dp, 1×/2× and light/dark.
- [ ] Today, Calendar and Agenda use the shared injected local clock. Fake-clock tests cover midnight rollover, resume, historical-selection preservation, Calendar/Agenda return and active-calendar month/year boundaries.

## Measurable layout checks

- [ ] On phone layouts, each page applies one 24 dp horizontal gutter. Embedded Care/Planning content does not add a second horizontal gutter; equivalent card edges align within 0.5 dp.
- [ ] Standard card content begins 20 dp inside its card. Empty-state actions align with that content edge within 0.5 dp.
- [ ] Empty-state primary actions are at least 48 dp high. At normal text scale, their width is intrinsic when measured label + icon + button padding fits the card content width; otherwise they fill exactly the available card content width within 0.5 dp.
- [ ] Responsive empty-action geometry is checked at 320, 360, 393, 430 and 600 dp and at 1x and 2x text scale. Tests inspect card and button rectangles, not only widget presence; no horizontal overflow or clipped labels is present.
- [ ] A period heading uses one row when measured title width + 12 dp gap + 144 dp navigator slot fits the card's inner width. Otherwise it stacks with at least 8 dp vertical separation. Tests inspect title and navigator rectangles and assert they do not overlap.
- [ ] Period navigation controls retain independent 48 by 48 dp targets and the accepted recessed capsule; responsive layout does not change date selection or navigation semantics.
- [ ] Calendar Month and Year use the same one card, header and `TogetherPeriodNavigator`. Measure the card, filter group and Coming up heading before/after switching; their top/left/width/height differ by no more than 0.5 dp. At normal scale, five- and six-week Month grids and the four-row Year grid distribute across one shared ~260–280 dp body; accessibility/localized text may increase it based on measured needs.
- [ ] Year is a three-column/four-row grid; all 12 complete localized month names are visible without ellipsis or clipping. Empty months have no zero-count text or placeholder; populated months show matching category markers and the current month remains highlighted.
- [ ] Tapping a Year month selects its corresponding Month view without opening Agenda. Gregorian/Jalali period navigation and selection preservation remain correct.
- [ ] The six Calendar filters use balanced three-column/two-row or adaptive two-column geometry (no horizontal scroller), maintain at least 48 dp hit targets, and all non-All categories keep a colored dot plus accessible label. Selected surface is sage with dark ink. The same choice filters Month markers, Year markers and Coming up, persists across view/period changes, and All restores every allowed category.
- [ ] No redundant standalone Calendar legend remains. Verify Month/Year panel and external content positions at 320/360/393/430/600 dp, normal/2× text, light/dark, five/six-week months and reduced motion.
- [ ] Gregorian and Jalali event dots are wholly inside their date-cell bounds, including selected sage cells. Cell/date-number bounds differ by no more than 0.5 dp between empty and populated categories; every available category marker fits without overflow.
- [ ] The Agenda weekly card uses the same Monday-first local-civil weekday columns as Calendar and Cycle. Previous/next move exactly seven days while preserving weekday, historical selection remains deliberate, and Today/resume/midnight behavior uses the shared application clock.
- [ ] Shared navigator geometry and accessibility are verified on Calendar Month/Year, Agenda week, Cycle month and Insights periods: 48 dp targets, distinct labels, correct one-period movement and conditional current-period action. Period capsules resolve exactly to the canvas token in light/dark.
- [ ] Agenda all-day records have one section heading and one standard record surface per event; no nested card or repeated “All day” text. Timed records retain chronological order and actual time. Singular and plural count labels match the count.
- [ ] Rounded shared interaction surfaces clip pressed/focus/hover feedback to their visible rounded bounds in light/dark. Verify focus remains visible and the target remains at least 48 dp; do not rely on disabling ripple/feedback.
- [ ] Weekly Agenda and Cycle month transitions preserve cell geometry and respond immediately when reduced motion is enabled; no cell indicator or selected treatment escapes its date cell.

## G4 feature-path geometry

- [ ] At 320, 360, 393, 430 and 600 dp and at normal/increased text, verify actual app-shell dock geometry at first, middle and last destinations. The selected stadium exactly covers its slot using radius `min(slotWidth,dockHeight)/2`; verify indicator containment at start, intermediate and end animation frames.
- [ ] Assert dock icon-slot centers and label baselines are stable across selection; selected and inactive icons remain within their fixed slot. No label clipping or horizontally unequal slots.
- [ ] At the same Calendar viewport and scale, Month/Year selector and card edges align; card heights match within 0.5 dp. Assert actual 5- and 6-week row distributions, no phantom sixth week, and final row-to-card inset equals the intentional 20 dp bottom padding.
- [ ] Assert Year's 3×4 tiles use `rowHeight=(bodyHeight-24 dp)/4`, 8 dp row gaps, complete names, and 2D-centered empty-month text.
- [ ] Assert all six Calendar pills share equal width and target height; dot+label group center matches pill center within 0.5 dp and all labels are visible. Verify responsive two-column fallback at compact/localized/large-text constraints.
- [ ] Verify actual Today feature path at 393 dp in Gregorian and Jalali states: December renders `DEC`, Dey renders `DEY`, each one line, while semantics provide the full date.
- [ ] Inspect synthetic light/dark host comparison boards before accepting goldens. State their font and device limitations. Do not describe host boards as installed-app screenshots or pixel verification.

## G5 secondary-page geometry and behavior

- [ ] At 320, 360, 393, 430 and 600 dp, an inline contextual action measures 32–36 dp visible height; its reflowed full-width counterpart and an in-card creation action measure at least 48 dp and center icon+label as one group. No thin compact pill is expanded across a standalone row.
- [ ] Agenda's week range and navigator stay side-by-side at normal mobile widths; the label uses at most two lines, navigator remains intrinsic, and endpoint year semantics are complete for a cross-year week. Locale date order is exercised with at least one day-first locale.
- [ ] Public holiday streaks group exactly once by their start month under Gregorian and Jalali systems. Expanded month state is independent, multiple groups stay open, rows remain in one surface without nested cards, and disclosure semantics expose expanded state.
- [ ] Shared category filters have readable neutral unselected and sage selected states in both themes, preserve category dots only where meaningful, expose selected semantics, and retain their original selection behavior without traveling motion.
- [ ] Reminder tests assert one creation action, General/Occasion choices, disabled Occasion explanation with no eligible occasion, message-owner route/privacy, compact delivery-vs-permission wording, and canonical Settings → Notifications route. Granted permission does not claim delivery is active.
- [ ] Your Space → Settings contains the sole standalone Calendar settings entry. Schedule has no duplicate; contextual Calendar source access converges on the same canonical configuration and preserves staged selection/permission behavior.
- [ ] Every date-picker sheet uses the shared recessed navigator. Show Today when the draft date differs from today **or** the displayed active-calendar month differs; hide it only when both current-day conditions match. Today updates draft and period without committing; an out-of-range Today remains visible but disabled with an accessible explanation. Removing Today removes its slot/divider and keeps arrows right-aligned. Cancel/Back preserve the parent draft. Cover each picker caller and nested return.
- [ ] Public holidays exclude elapsed periods and compare local civil dates, clip an ongoing period without rewriting its source, group it once by start month, and distinguish supported empty from unsupported coverage. Region, attribution and qualifications each appear once.
- [ ] Availability's schedule cards share hierarchy/action geometry and one subject-aware editor. No partner timezone is inferred; cancel/back do not persist.
- [ ] Action history displays effective versions grouped by recorded local date and preserves detail/correction/delete behavior. Special Plan details show one Preparation section, grouped contextual destinations and one valid primary lifecycle action; cancellation remains safely confirmed in its menu.
- [ ] Calendar markers keep at least 6 dp bottom clearance inside date surfaces. Coming-up month labels remain one-line localized short names and full dates remain in semantics.
- [ ] Inspect current-source synthetic host gallery images for Agenda, Public Holidays, Reminders and Calendar settings in light/dark. State test-font limitations; do not infer Android typography/pixels. Preserve `FLAG_SECURE` and do not capture the installed app.
- [ ] Record profiling device/mode and frame timing for date-system switching if profile-capable runtime evidence is available. If emulator/profile limitations prevent measurement, explicitly report that limitation and do not claim release-quality smoothness from a debug/widget test.

## D10 owner correction pass R01–R18

- [ ] R01 date picker: exercise all four combinations of draft=today/different and displayed period=current/different; verify Today visibility, period+draft update, no commit, bounds-disabled explanation and no reserved slot.
- [ ] R02 time picker: visible wheel/Exact values and returned time agree; 09:07 remains exact through a mode round trip until a deliberate five-minute wheel selection; immediate confirmation uses the settled draft; invalid/incomplete values are not coerced.
- [ ] R03 working hours/timezone: equal-sized localized weekday targets and identical Start/End fields; new personal rules may prefill a verified device zone; partner zone requires explicit input; canonical valid saved IDs survive. Fuzzy city/country/region/alias search remains BLOCKED until a reviewed offline licensed full index or dependency is available.
- [ ] R04 public holidays: local-civil filtering includes current/upcoming and only remaining ongoing dates, omits elapsed months, does not mutate dataset records, and keeps attribution/coverage in the disclosure.
- [ ] R05/R07 date-led records: unavailable and commitment month labels remain one-line at supported sizes; records preserve actual date/time/timezone, use distinct rose/cream tones, and expose no invented title or availability state.
- [ ] R06/R08 commitment and schedule edits: date/start/end/timezone can be changed in any order in one draft; nested picker cancellation preserves the other fields; Back/Cancel do not save; deletes for commitments, unavailable days and schedules require the shared explicit confirmation.
- [ ] R09 direct action: one-time entry creates one effective action without a library item by default; optional library creation is explicit, linked action identity is retained, and corrections/history/goal/Insights eligibility stay canonical. Test rollback/retry and the closed production persistence boundary.
- [ ] R10/R11 history: one stable page title; latest effective version only grouped by original local date; details expose actual time/zone and expandable immutable version history; correct/delete use existing safeguards.
- [ ] R12/R13 plans: one shared simple/special record and creation-page structure; actual title is rendered once; category/date/status are source-backed; target date is an editable field; optional preparation remains optional; sticky footers stay keyboard/safe-area reachable.
- [ ] R14/R15 detail/progress: simple and special details share date/preparation hierarchy; Inspiration remains reachable from Plan details; zero-task state avoids 0/0 and offers a route back to task creation; one “What you can do next” section; status breakdown expands and zero attention groups are absent.
- [ ] R16/R17 goals: peer selector stays distinct from compact Active/Completed filters; stepper and direct target input enforce existing bounds and period wording; creation/edit save is sage and keyboard-safe.
- [ ] R18 goal details: actual title/status, reporting-period progress and grouped configuration only; lifecycle remains manual and state-valid; no completion is inferred from 100% progress.
- [ ] Keep host functional/geometry tests, safe installed-app hierarchy/tap evidence, protected-screen pixels and owner visual acceptance as separate evidence. Preserve `FLAG_SECURE`, stored owner state and production gates.


## Typography and Today acceptance

- [ ] `FontManifest.json` registers bundled DM Sans and Vazirmatn at 400/500/600/700, and each TTF loads from the app asset bundle. OFL files and pinned provenance/hash record are present; no runtime font request exists.
- [ ] Theme typography roles use DM Sans with Vazirmatn fallback; semantic sizes/weights and body line-height match `TogetherTypography`. Tests render Latin, Persian, Arabic-script digits and mixed runs in RTL and LTR at 320/360/393/430/600 dp and 1×/2× scale without overflow.
- [ ] Today schedule uses a minimum 64×54 dp time tile and a flexible title/category grouping, maintains the localized actual time range and existing sort/visibility/navigation/completion semantics, and creates no Recorded Action implicitly.
- [ ] Looking ahead uses the existing `CalendarEventCard`, active-calendar short-month formatter and full date semantics, with existing query and navigation unchanged.
- [ ] The actual Today journal groups canonical recent records by their existing local dates, preserves order and detail access, and draws connectors only through the actual group height. It is not described as relationship quality, progress or achievement.
- [ ] Held/cancelled dock press stays stadium-clipped and does not change the selected slot; completed tap uses the existing whole-slot indicator. Focus state remains visible.
- [ ] Host render/font tests are labeled separately from emulator interactions and owner pixel acceptance. Keep `FLAG_SECURE` enabled; do not capture a secure app screenshot.

## Planning, Occasions, Calendar detail and Reminders

- [ ] Empty Plans and Goals use the same full-width text-only peer selector, same selector-to-card spacing (≤0.5 dp difference), one horizontal semantic icon/title empty card, supporting copy and one normal intrinsic-width creation button (≥48 dp). Plans says “No plans yet.” with notebook-pen card icon; Goals says “No goals yet.” with flag card icon. Goal selector labels contain no icons; populated management stays under Planning → Goals.
- [ ] Occasion cards use one leading 54×60 dp active-calendar short-month/day tile at normal scale, 16–20 dp card padding, 12 dp tile/content gap, flexible title/metadata and the current menu. Long Gregorian/Jalali month abbreviations remain one line. Recurrence/year wording matches stored record capability and never implies a calculated next occurrence.
- [ ] Calendar detail actual feature route uses title/neutral close, category dot+label beneath, one grouped full-date/date-range and time/all-day surface, secondary source, and only supported notes/actions. No nested compact date tile or category pill. Gregorian/Jalali long dates, one-day all-day, timed range and multiday event information remain distinct and accessible.
- [ ] Android Calendar Provider all-day end dates normalize exclusive DTEND to the final included civil date. A one-day event shows one date, not a same-date range; a multiday event shows its correct final included date without mutating its source event.
- [ ] Conditional reminder status is present iff effective delivery is unavailable (existing internal gate AND actual Android permission). With gate closed, it truthfully names that boundary and does not present Android Settings as a workaround; with gate open and permission denied, canonical Notifications settings is actionable; once both allow delivery, notice and its spacing disappear.
- [ ] Definition cards expose one card per actual canonical definition, readable recurrence/timing where configured, quiet enabled state and existing menu. No raw strategy codes or per-record delivery failure copy. MessageReminder stays linked to its authored-message owner without exposing message content.
- [ ] In All, an empty MessageReminder projection has no redundant Message section. Messages filter has a useful empty state and opens canonical Message Treasury. A fully empty reminder collection has one creation empty state and does not repeat the same absence again under Coming up.
- [ ] Upcoming reminder preview groups by reminder ID even when titles match; unresolved targets are omitted; deterministic chronological ordering is asserted; one card shows the next date and recurrence; additional occurrence count is exact; a single occurrence has no disclosure. Initially show three groups, then View all/Show less updates in place and preserves occurrence data. Expanded rows remain within their card, expose expanded semantics and respect reduced motion. “Expected” is never presented as a delivered/scheduled notification while delivery is gated.
- [ ] Test these feature paths with synthetic empty, populated, repeated-title, weekly and cross-year occurrences under light/dark, 320/360/393/430/600 dp and normal/increased text. Separate host geometry/visual evidence, runtime interaction evidence and owner visual acceptance; preserve `FLAG_SECURE` and all gates.

## D10 residual acceptance — R01–R19

- [ ] Inspect each actual routed implementation, not just a component demo. Record route → widget → shared component and identify theme/caller overrides before claiming correction.
- [ ] Date picker Today is hidden only when both current-day conditions match; visible path changes draft/period only; Cancel/Back does not commit; bounds and active calendar remain correct.
- [ ] Time wheel centered indices, selected typography, AM/PM and Exact inputs agree with the value returned, including after interrupted/rapid scrolling and mode changes. Preserve non-five-minute precision.
- [ ] Timezone search is offline; use the pinned generated GeoNames/IANA index, canonical IDs, deterministic ranking, Persian city aliases and no unsupported UTC fallback. Record index size, source checksums and measured cold/warm search timing.
- [ ] Contextual menus use rounded adaptive geometry, target/row minima, semantic ordering and correct caller eligibility. Dismissal leaves records unchanged; Delete invokes the shared confirmation.
- [ ] Test actual primary form routes: enabled Save uses sage, disabled Save stays disabled; category controls and page actions match their approved geometry; both plan creation routes keep sticky keyboard-safe footers.
- [ ] Unavailable-day and commitment cards preserve date/time/timezone hierarchy and current domain meaning. Working-hours rules remain distinct and weekday controls keep visible gaps and equal dimensions.
- [ ] Holiday disclosure is collapsed by default, structured when open, and preserves actual source/license/coverage; holiday month contents remain individually readable.
- [ ] Confirm R09 standalone and linked action paths, retry behavior, correction lineage and goal/Insights eligibility without changing production persistence.
- [ ] Run host geometry tests at 320/360/393/430/600 dp, normal/increased text, light/dark, RTL where applicable and reduced motion. Then separately report actual installed-app interactions and owner pixel acceptance; tests/build/hot reload are not visual acceptance.
