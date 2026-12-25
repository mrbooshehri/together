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

## Measurable layout checks

- [ ] On phone layouts, each page applies one 24 dp horizontal gutter. Embedded Care/Planning content does not add a second horizontal gutter; equivalent card edges align within 0.5 dp.
- [ ] Standard card content begins 20 dp inside its card. Empty-state actions align with that content edge within 0.5 dp.
- [ ] Empty-state primary actions are at least 48 dp high. At normal text scale, their width is intrinsic when measured label + icon + button padding fits the card content width; otherwise they fill exactly the available card content width within 0.5 dp.
- [ ] Responsive empty-action geometry is checked at 320, 360, 393, 430 and 600 dp and at 1x and 2x text scale. Tests inspect card and button rectangles, not only widget presence; no horizontal overflow or clipped labels is present.
- [ ] A period heading uses one row when measured title width + 12 dp gap + 144 dp navigator slot fits the card's inner width. Otherwise it stacks with at least 8 dp vertical separation. Tests inspect title and navigator rectangles and assert they do not overlap.
- [ ] Period navigation controls retain independent 48 by 48 dp targets and the accepted recessed capsule; responsive layout does not change date selection or navigation semantics.
