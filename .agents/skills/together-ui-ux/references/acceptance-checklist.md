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

- [ ] Root dock has exactly five equal-width hit regions in one row. The rounded selected surface covers icon plus label; icon is 27 dp selected and 22 dp unselected. Selection does not shift slot geometry.
- [ ] Selection completes in 300 ms with ease-out cubic, starts without an initial-render transition, and on interruption continues from the current rendered location. Reduced-motion mode sets the selection transition to zero duration.
- [ ] Test selected, intermediate, retargeted and completed indicator rectangles plus selected semantics; labels/hit targets remain stable.
- [ ] At intermediate selection frames, outgoing and incoming icon foregrounds are between their semantic selected/unselected endpoints; do not use endpoint-to-endpoint instantaneous color changes or fade-only selection.
- [ ] Dock's capsule height is 72–76 dp at normal text scale when all labels fit on one line; its outer inset is 6 dp, all five slot widths match within 0.5 dp, and selected background has at least 8 dp visible clearance from the outer capsule. At compact widths/large text, measure and allow content-driven growth rather than clipping or shrinking labels.
- [ ] Calendar Month/Year selector is outside and immediately above the shared calendar card. At each tested width, the reserved card body accommodates six Month rows and four compact Year rows. Year normal-scale tiles are 60–64 dp when measured full month labels fit; any growth is tied to actual text metrics. Month/Year mode changes leave card, filter and Coming up bounds within 0.5 dp.
- [ ] Calendar filter chips use intrinsic widths, start-aligned Wrap, and share a row whenever their measured widths plus 8 dp gaps fit. At least the first two chips share a row at 320 dp normal scale; no horizontal scroll view or forced per-chip full-width sizing is present.
- [ ] Every `TogetherEmptyState` with an icon places it in the same heading row as its title. Icon and title centers differ vertically by no more than 2 dp; supporting copy starts below the row; action follows copy. No icon is added where the card has no semantic need for one.
- [ ] Selection inventory covers the dock, Calendar Month/Year, Planning Plans/Goals, Planning Active/Completed, Care Overview/Care Kit/Activities, Insights periods, Appearance, global calendar-system selection, date/time selectors and message-reminder schedule method. Tests prove intermediate movement and stable indicator element across Planning/Care tab updates. Multi-select filters, checkboxes and option-card pickers are documented as exclusions.
- [ ] Card comparisons use equivalent parent width and exactly one 24 dp gutter. Standard card content inset is 16–20 dp; related standalone cards use the parent-owned 12 dp gap.
- [ ] Empty-state action is at least 48 dp high, intrinsically sized when content fits, and aligned to the card content edge within 0.5 dp. It fills only when measured label/icon/padding exceeds available width.
- [ ] Verify these layouts at 320, 360, 393, 430 and 600 dp, at 1× and 2× text, in light and dark themes. No horizontal overflow, clipped meaningful text or forced font shrink is present.
- [ ] Today, Calendar and Agenda use the shared injected local clock. Fake-clock tests cover midnight rollover, resume, historical-selection preservation, Calendar/Agenda return and active-calendar month/year boundaries.

## Measurable layout checks

- [ ] On phone layouts, each page applies one 24 dp horizontal gutter. Embedded Care/Planning content does not add a second horizontal gutter; equivalent card edges align within 0.5 dp.
- [ ] Standard card content begins 20 dp inside its card. Empty-state actions align with that content edge within 0.5 dp.
- [ ] Empty-state primary actions are at least 48 dp high. At normal text scale, their width is intrinsic when measured label + icon + button padding fits the card content width; otherwise they fill exactly the available card content width within 0.5 dp.
- [ ] Responsive empty-action geometry is checked at 320, 360, 393, 430 and 600 dp and at 1x and 2x text scale. Tests inspect card and button rectangles, not only widget presence; no horizontal overflow or clipped labels is present.
- [ ] A period heading uses one row when measured title width + 12 dp gap + 144 dp navigator slot fits the card's inner width. Otherwise it stacks with at least 8 dp vertical separation. Tests inspect title and navigator rectangles and assert they do not overlap.
- [ ] Period navigation controls retain independent 48 by 48 dp targets and the accepted recessed capsule; responsive layout does not change date selection or navigation semantics.
- [ ] Calendar Month and Year use the same one card, header and `TogetherPeriodNavigator`. Measure the card, filter group and Coming up heading before/after switching; their top/left/width/height differ by no more than 0.5 dp. The reserved body fits six Month weeks and four Year rows at each tested width/text scale.
- [ ] Year is a three-column/four-row grid; all 12 complete localized month names are visible without ellipsis or clipping. Empty months have no zero-count text or placeholder; populated months show matching category markers and the current month remains highlighted.
- [ ] Tapping a Year month selects its corresponding Month view without opening Agenda. Gregorian/Jalali period navigation and selection preservation remain correct.
- [ ] The six Calendar filter chips wrap naturally (no horizontal scroller), maintain at least 48 dp hit targets, and all non-All categories keep a colored dot plus accessible label. The same choice filters Month markers, Year markers and Coming up, persists across view/period changes, and All restores every allowed category.
- [ ] No redundant standalone Calendar legend remains. Verify Month/Year panel and external content positions at 320/360/393/430/600 dp, normal/2× text, light/dark, five/six-week months and reduced motion.
- [ ] Gregorian and Jalali event dots are wholly inside their date-cell bounds, including selected sage cells. Cell/date-number bounds differ by no more than 0.5 dp between empty and populated categories; every available category marker fits without overflow.
- [ ] The Agenda weekly card uses the same Monday-first local-civil weekday columns as Calendar and Cycle. Previous/next move exactly seven days while preserving weekday, historical selection remains deliberate, and Today/resume/midnight behavior uses the shared application clock.
- [ ] Shared navigator geometry and accessibility are verified on Calendar Month/Year, Agenda week, Cycle month and Insights periods: 48 dp targets, distinct labels, correct one-period movement and conditional current-period action. Period capsules resolve exactly to the canvas token in light/dark.
- [ ] Agenda all-day records have one section heading and one standard record surface per event; no nested card or repeated “All day” text. Timed records retain chronological order and actual time. Singular and plural count labels match the count.
- [ ] Rounded shared interaction surfaces clip pressed/focus/hover feedback to their visible rounded bounds in light/dark. Verify focus remains visible and the target remains at least 48 dp; do not rely on disabling ripple/feedback.
- [ ] Weekly Agenda and Cycle month transitions preserve cell geometry and respond immediately when reduced motion is enabled; no cell indicator or selected treatment escapes its date cell.
