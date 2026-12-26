# D10 Acceptance Status

**Date:** 2026-12-26
**D10 milestone:** Established; in progress  
**Active package:** D10 owner visual correction pass R01–R18 — implemented and host-verified except the explicitly blocked R03 fuzzy timezone index; current-source emulator route/hierarchy checks are partial; owner visual acceptance and D10.7 remain open
**D10.1 status:** Accepted foundation at source/document and read-only emulator evidence boundary
**D10.2 status:** Owner accepted at checkpoint 7d1926a
**D10.3 status:** Owner accepted at checkpoint 7d1926a; no model selected
**D10.4 status:** Owner accepted at checkpoint 7d1926a; no design selected
**D10.5 status:** Owner-approved; DD-01–DD-13 and the UX constitution are normative
**D10.6.A status:** Implemented and focused/runtime verified
**D10.6.B status:** Implemented and focused/runtime verified
**D10.6.C status:** Implemented, focused-tested and runtime-verified at checkpoint `547997e`
**D10.6.D status:** Implemented; focused tests and root/secondary runtime paths pass; Cycle-record runtime states remain unverified
**D10.6.E status:** Implemented and focused-tested; grouped navigation and Settings entry observed at runtime; full path traversal is deferred to D10.7
**D10.6.F status:** Implemented, focused-tested and runtime-verified for Today → Agenda, Planning and Activity History/Insights navigation
**D10.6.G status:** Implemented, focused-tested and runtime-verified at focused boundary
**D10.6.H status:** H1 inventory accepted. H2 six modal families and H-M15 root confirmation dialog approved by owner. H3 implementation and focused verification complete; owner accepts the H3 modal visual experience. Installed-app runtime interaction evidence remains distinct and outstanding under D10.7.
**D10.6.I1 status:** Owner accepted at documentation/source-review boundary, checkpoint `549e87b`
**D10.6.I2–I4 status:** Owner-approved architecture, shared visual/interaction and global calendar/date decisions; implementation authorized through I5.A–G
**D10.6.I5 status:** A–F complete at focused/runtime boundaries; G1–G5 implementation and current-source automated/runtime checks are complete at their bounded scopes. Owner visual acceptance remains pending; D10.7 remains open.
**Baseline:** accepted D0–D9 checkpoint `6a9d69b`

## D10 residual UI/UX corrections R01–R19 — 2026-12-27

| Correction | Result | Evidence / boundary |
|---|---|---|
| R01 — conditional picker Today | **Implemented, host verified** | Shared date picker visibility follows draft civil day plus displayed active-calendar month. Tests cover current/current hidden and away state visible; Today remains draft-only and respects bounds. Full caller runtime exercise remains part of D10.7. |
| R02 — shared time picker | **Implemented, host verified** | Shared wheel/Exact mode reflects one draft value, removes redundant summary, retains non-five-minute exact precision until deliberate wheel input, and keeps the final returned selection current. Focused time-control tests pass; live wheel profiling was not done in this package. |
| R03 — working hours and timezone search | **Implemented with documented coverage limits** | Equal weekday geometry, subject-aware editor semantics, device-zone prefill policy and offline fuzzy search are implemented. The bundled 34,313-row GeoNames-derived index maps only to the 600 validated IDs/aliases in the app IANA database. Search tests cover English/Persian queries, aliases and typos. Country-level localized alias completeness and device/release profiling remain unverified; see `tools/timezone_index/README.md`. |
| R04 — Public holidays | **Implemented, host verified** | The page uses forward-looking local-civil projections, clips ongoing periods without mutating source records, groups by active-calendar start month, and keeps qualifications/source/coverage in a disclosure. |
| R05 — unavailable-day cards | **Implemented, focused host verified** | Cards use rose date-led surfaces and the shared active-calendar short-month formatter; the redundant Unavailable label is removed and empty creation remains singular. |
| R06 — known commitment editor | **Implemented, focused host verified** | Date, Start, End and timezone are editable in one draft sheet. Nested picker return preserves other values; Save is the only commit. Fuzzy timezone selection remains bounded by R03. |
| R07 — known commitment cards | **Implemented, focused host verified** | Cream date-led records display the persisted date, actual time range and timezone without inventing a title or changing timezone interpretation. |
| R08 — destructive confirmations | **Implemented, focused host verified** | Commitment, unavailable-day and personal/shared working-hours deletion use the shared centered confirmation. Cancel preserves records; only explicit confirmation dispatches deletion. |
| R09 — direct action logging | **Implemented, focused host verified** | A one-time title/category action can be recorded without a reusable Activity entry; library saving is an explicit unchecked option; selecting an existing definition retains its identity. Existing action correction/history and aggregate owners remain. Production persistence stays gated; no production transaction claim is made for separate session repositories. |
| R10 — Action history hierarchy | **Implemented, focused host verified** | Stable canonical page title, contextual populated action, single empty-state action and effective latest-version/date grouping are retained. The permanently repeated latest-version explanation was removed. |
| R11 — action detail/correction | **Implemented, focused host verified** | Date/time/zone information and expandable correction history use existing canonical versions and destructive confirmation. Correction and deletion tests remain green. |
| R12 — Planning list/cards | **Implemented, focused host verified** | Shared Plan record surfaces preserve actual title, category/type, date and lifecycle; empty/populated tabs, filtering and canonical navigation tests pass. |
| R13 — plan creation | **Implemented, focused host verified** | Simple and Special remain dedicated pages with their shared field/footer structure and the accepted type-selection sheet. Existing optional preparation and special fields remain. |
| R14 — plan detail | **Implemented, focused host verified** | Simple/Special dates use the shared neutral surface; Preparation is canonical; special destinations remain grouped and Inspiration stays reachable there. Duplicate “What you can do next” content found during regression was removed; link/unlink regression passes through the destination. |
| R15 — preparation progress | **Implemented, focused host verified** | Zero-task state avoids 0/0 and percentage; meaningful progress is shown once, task breakdown expands to expose zero/nonzero statuses, and attention appears only for actual records. Existing progress calculation and plan lifecycle remain separate. |
| R16 — Goals list | **Implemented, focused host verified** | Active/Completed remain compact filters distinct from Plans/Goals peer navigation; existing paused membership and progress calculations remain canonical. |
| R17 — goal editor | **Implemented, focused host verified** | Creation/edit use the shared form and bounded increment/decrement plus numeric input. Existing period, category, validation and dirty-state behavior are retained. |
| R18 — goal details | **Implemented, focused host verified** | Actual goal title/status, reporting-period progress, grouped configuration and state-valid actions remain under Planning. Progress never auto-completes a goal. |
| R19 — global interactions and contextual menus | **Implemented, host verified; partial runtime** | Shared semantic pressed/focus/hover overlay tokens clip to component shape. Record operation menus share one rounded anchored popup, with icons, safe destructive ordering and accessible triggers. Host coverage verifies representative shape/selection/lifecycle/menu behavior; emulator hierarchy/taps opened the schedule and goal menus. Pixel and TalkBack acceptance remain pending. |
| Full automation | **Pass** | Final `flutter test --no-pub`: **1,064 passed / 0 failed**. `flutter analyze --no-pub`: no issues. Maintained-source format check: **279 files / 0 changed**. `git diff --check`: clean. Normal debug APK built at `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`; Gradle reported the existing Kotlin Gradle Plugin migration warning and verified/reused the pinned SQLCipher inputs. |
| Current-source runtime | **Partial interaction/hierarchy evidence** | Current managed app interactions opened the Public holidays disclosure, My schedule contextual menu and editor (then Cancel), and existing goal contextual menu (then Back). Package remained installed and Android window remained secure. No records, preferences or permissions were intentionally changed. No installed pixel evidence or complete R01–R19 workflow run is claimed. Implementation commit `dd83d4f` was pushed to the existing feature branch. |
| Owner visual acceptance / D10.7 | **Pending** | The owner has not accepted this correction pass. Cycle runtime states, TalkBack and integrated D10.7 acceptance remain open. `FLAG_SECURE` stays enabled; production persistence and normal notification delivery gates remain closed. |

**Remaining timezone boundary:** the 2,621,988-byte compressed offline index covers 34,313 retained location records and maps them to validated application IANA identifiers, but does not claim all cities worldwide or complete localized alternate-name coverage. The deterministic host test measured 368 ms index load and 38.328 ms first city query; device/release initialization, memory and latency profiling remain open. No runtime network, GPS/location permission or remote lookup was added. Attribution and snapshot/checksum details are recorded with the generator.

## D10.6.I5 — Today Dashboard Refinement and Typography Foundation

| Criterion | Result | Evidence |
|---|---|---|
| DM Sans is bundled as the primary Latin face with real 400/500/600/700 weights; Persian/Arabic-script fallback is local and licensed | **Pass** | Pinned upstream commits, original OFL files, generation method and SHA-256 values are recorded in [`docs/design/font-provenance.md`](../../docs/design/font-provenance.md). Font manifest tests verify all registered faces and Persian/Arabic/numeral coverage. No runtime font fetch. |
| Semantic typography roles are centralized and accessibility scaling/RTL are preserved | **Pass (host)** | TogetherTypography and TogetherTheme cover brand, display/page/section/card/record/body/supporting/metadata/action/navigation roles. Responsive tests include 320/360/393/430/600 dp, 1×/2× scale, Persian and mixed-script content. |
| Today scheduled records use time-led cards and Looking ahead reuses the canonical Calendar event card | **Pass (host/runtime navigation)** | Actual Today route widget tests cover all-day and timed/range tiles, date and metadata geometry, responsive widths and navigation. The installed Today surface and Calendar/Agenda routes were observed through real Android taps and accessibility hierarchy; the owner session had no scheduled records, so populated cards were verified with synthetic host fixtures. |
| Little moments groups actual recent Recorded Actions by their original local date using a content-height timeline | **Pass (host)** | Tests cover multiple actions on one date, multiple date groups, long titles, semantic dates and timeline layout. Grouping uses `originalLocalDate`; no timestamps or records are rewritten. Synthetic light/dark gallery fixtures were rendered and inspected. |
| Approved Today reminder design and five-root dock behavior are retained; pressed state is clipped to the stadium destination target | **Pass (host/runtime navigation)** | Dock interaction tests cover press/cancel/completed tap, persistent selected appearance, stadium clipping, accessible state and navigation. The live dock and primary roots were checked using safe ADB taps. |
| Full regression, analysis, maintained-source formatting, diff check and normal debug APK build | **Pass** | Final full suite: **1,047 passed / 0 failed**. `flutter analyze` clean; maintained `lib`/`test` format check **276 files / 0 changed**; `git diff --check` clean; normal `together` debug APK build succeeded. |
| Managed app and integrated runtime | **Pass at interaction/hierarchy boundary** | `scripts/flutter-dev restart` completed in 1.871 s. Actual ADB navigation checked Today → Calendar Month/Year surface → Today → Agenda and Back, plus Plans/Goals, Care tabs, Insights periods and return to Today. Process/package stayed `dev.together.together`; no records, preferences or permissions were changed. Recent managed logs have no Flutter exception/fatal output after restart. |
| Installed-app typography/pixel acceptance | **Pending** | `FLAG_SECURE` remains enabled, so no installed screenshot or pixel claim is made. Host synthetic light/dark renders load the bundled DM Sans/Vazirmatn fonts plus the app's Material and package-qualified Lucide icon fonts; updated Today, Calendar, Agenda, holiday and Reminders boards were inspected before the final **1,047-pass** suite. They do not substitute for owner visual acceptance. D10.7 remains open for its existing owner visual, TalkBack and Cycle runtime requirements. |

No D10.7 closure, H2–H3 reopening, D11 work, production persistence activation or normal notification delivery activation occurred.

## D10.6.I5.G5 — Secondary pages and shared component refinement — 2026-12-26

| Criterion | Result | Evidence |
|---|---|---|
| Weekly Agenda keeps localized complete date range beside the intrinsic recessed navigator at normal widths and stacks only when constrained | **Pass (host/runtime)** | Shared active-calendar formatter covers cross-month/year ranges and locale patterns. Agenda tests cover 320/360/393/430/600 dp at 1×/2× text, selected-weekday navigation and full accessibility range. Runtime hierarchy showed `Dec 28, 2026 – Jan 3, 2027`, Next week, Previous week and conditional Go to today. |
| Shared compact/normal/full-width action geometry and Availability heading consistency | **Pass (host/runtime)** | Action tests assert compact and minimum 48 dp full-width geometry and responsive promotion. Availability tests and runtime hierarchy show one Her shared schedule heading and reachable actions. |
| Public holiday groups reflect existing periods, active calendar, independent expansion and a single qualification surface | **Pass (host/runtime)** | Synthetic tests cover monthly grouping, no boundary duplication, independent multiple expansion and expanded semantics. Runtime expanded March 2026 and observed the existing four-consecutive-day range and one disclaimer. No holiday data or coverage was changed. |
| Shared category filter styling and reminder ownership, creation and permission/delivery distinction | **Pass (host/runtime)** | Shared filter tests check sage selected surface, theme-aware text and semantics. Reminder tests cover All/General/Messages, one Add reminder entry, general/occasion options and unavailable prerequisites. Notification status tests distinguish granted Android permission from inactive gated delivery. Runtime selected Messages/General and opened/dismissed the creation choice without creating records. |
| Calendar settings convergence and source-sheet lifecycle | **Pass (host/runtime)** | Tests retain canonical route, staged selection, read-only disclosure, discovery permission boundary and Done behavior. Runtime opened settings through Schedule and opened/dismissed Calendar sources without requesting permission or changing selections. |
| Date-system selector latency investigation | **Source-reviewed; runtime profiling unverified** | Selection state updates synchronously and preference writes remain serialized; no artificial delay was added. The managed target is a debug session without profile-mode frame timing. Managed logs include missed frames during IME inset animations, not a measured date-system switch, so no release-quality smoothness claim is made. |
| Compact date tiles and Calendar indicators | **Pass (host tests)** | Event-card tests assert one-line active-calendar month abbreviation, centered date tile and full-date semantics. Calendar marker test retains internal clearance. |
| Deterministic host visual evidence | **Pass with limitation** | Actual feature-widget synthetic gallery goldens cover Agenda, expanded holidays, Reminders and Calendar settings in light/dark. Older D10 I5 and G4 goldens were updated only after comparison showed their source renders intentionally changed. Flutter test-font fallback makes glyphs unsuitable for typography acceptance. No installed-app screenshot was captured. |
| Full Flutter regression | **Pass** | `flutter test`: **1,031 passed / 0 failed**. |
| Flutter analysis, maintained-source formatting and diff check | **Pass** | `flutter analyze`: no issues; `dart format --output=none --set-exit-if-changed lib test`: **274 files, 0 changed**; `git diff --check`: clean. |
| Debug APK build | **Pass** | `flutter build apk --debug --flavor together` succeeded at `apps/mobile/build/app/outputs/flutter-apk/app-together-debug.apk`. Gradle emitted non-blocking Kotlin Gradle Plugin migration and SDK XML version warnings; pinned SQLCipher source signatures and generated-library manifest were verified before reuse. |
| Owner visual acceptance | **Pending** | No installed-app pixel acceptance is claimed. D10.7 remains open for Cycle sensitive runtime states, TalkBack and integrated acceptance. Production gates remain closed. |

## D10.6 — Calendar, Agenda, Cycle and interaction refinements — current package

| Criterion | Result | Evidence |
|---|---|---|
| Calendar category markers remain inside selected/unselected date cells without shifting the day number | **Pass (host geometry)** | `calendar_month_indicators_test.dart` checks cell bounds with and without all event categories and containment within the selected sage cell. Jalali cell markers are also rendered inside the cell surface. |
| Rounded custom press/focus feedback is subtle and shape-clipped | **Pass (host component)** | `interaction_feedback_test.dart` checks semantic state colors, clipped Material shape and 48 dp target across light/dark shared filter, card and contextual-action surfaces. Flutter's `InkWell` is inherently contained; the matching Material clip prevents splash from escaping the visual radius. |
| Agenda is a navigable weekly calendar with stable weekday selection and current-day behavior | **Pass (host widget)** | `agenda_test.dart` covers Monday-first weeks, exact seven-day movement, selected weekday retention, Gregorian week/year boundary, Jalali range and conditional Today. Responsive compact/large-text cases pass. |
| Agenda all-day/timed presentation and count wording are clear | **Pass (host widget)** | All-day records use a single section heading and standard record cards without repeated labels; count strings are singular/plural. Existing chronological time assertions remain. |
| Cycle navigator uses active-calendar one-month navigation and shares weekday alignment | **Pass (host widget/domain)** | Cycle tests cover Dey/Azar month movement, current shortcut, selected/today outlines, and compact/dark/large-text layout. `calendarWeekStart`/`calendarWeekdayOffset` are shared by Calendar, Agenda and Cycle. The reported Dey 4 weekday mismatch was not reproducible from the current source; shared offset logic and deterministic Friday-column tests now cover the common rule. |
| Gregorian/Jalali arithmetic, historical selection, current date, reduced motion and security boundaries | **Pass (host regression)** | Existing fake-clock/date-boundary tests and new Agenda/Cycle cases pass. No stored dates, clock settings, user data, permissions, `FLAG_SECURE` or production gate changed. |
| Installed-app runtime interaction | **Pending / blocked by existing managed-session access boundary** | Host tests are not runtime acceptance. A current-source hot reload/restart or emulator interaction must be performed safely through the managed session; no current-source installed-app taps or pixels are claimed here. |
| Owner visual acceptance | **Pending** | No screenshot or pixel evidence was generated; `FLAG_SECURE` remains enabled. D10.7 remains open for its existing Cycle runtime states, TalkBack and owner visual requirements. |

**Final package verification:** Full Flutter host suite **1,000 passed / 0 failed**; `flutter analyze` clean; maintained-source `dart format --output=none --set-exit-if-changed lib test` checked **270 files / 0 changes**; `git diff --check` clean; normal `together` debug APK build succeeded at `apps/mobile/build/app/outputs/flutter-apk/app-together-debug.apk`. The debug build re-used native libraries only after pinned source-signature verification. No build was installed.

**Current-source runtime boundary:** **Blocked.** `cua.getState()` reports no apps and no browsers because the browser-access host is unavailable. The active DTD managed Flutter app is still connected, but its hot-reload endpoint returned `s1.reloadSources: (-32603)`; the managed `scripts/flutter-dev logs` history reports const `TogetherCard` and `TogetherSegmentOption` fields cannot be removed by hot reload and recommends hot restart. A hot restart or in-place reinstall would stop the live session while production persistence is gated, risking session-only records. Neither was performed. ADB was used read-only to confirm `emulator-5554` and that `dev.together.together` remains installed. No current-source UI interaction, pixel check or screenshot is claimed. To unblock runtime acceptance, the managed session must become safely restartable after any session-only work is preserved; D10.7 stays open meanwhile.

## D10.6.I5.G — Unified Calendar Month/Year and category filters — 2026-12-25

| Criterion | Result | Evidence |
|---|---|---|
| Month and Year use one shared card with stable surrounding geometry | **Pass (host geometry)** | `calendar_unified_view_test.dart` compares the shared card, reserved body, filter and Coming up bounds before and after switching modes. The body reserves enough space for six Month rows and four Year rows; only its content transitions. |
| Year is a responsive 3×4 grid with full names and meaningful event markers | **Pass (host widget)** | Gregorian and Jalali tests cover complete localized names, all 12 months, no zero counts or placeholder text, event-category markers and selected/current emphasis. Width/scale matrix: 320/360/393/430/600 dp, 1×/2×, light/dark. |
| Selecting a Year month opens that Month view | **Pass** | Route test verifies the selected month is opened without invoking Agenda navigation. |
| One wrapping filter row set provides category selection and event-color meaning | **Pass (host widget)** | Tests verify six semantic chips, dots for all five non-All categories, natural wrapping without horizontal scroll, accessible selection, and no separate legend. |
| Filters consistently affect Month, Year and Coming up and survive view/period changes | **Pass** | Shared filtered projection is used for all three; synthetic category tests verify each projection, All restoration, and persistence across Month/Year and period navigation. Stored records are not modified. |
| Gregorian/Jalali date arithmetic and existing date synchronization remain intact | **Pass (host regression)** | Full existing Calendar date, boundary, source, filter, Agenda and current-date tests pass. No canonical dates or date arithmetic were changed in this refinement. |
| Full regression | **Pass** | `flutter test --reporter=compact`: **985 passed, 0 failed**. |
| Analysis, maintained-source format, diff check and debug build | **Pass** | `flutter analyze`: no issues; `dart format --output=none --set-exit-if-changed lib test`: 266 files, 0 changed; `git diff --check`: clean; normal `flutter build apk --debug --flavor together` succeeded. |
| Current-source runtime interaction | **Blocked** | Managed hot reload was rejected: const `TogetherCard` fields were removed and Flutter recommends hot restart. Restart/reinstall was avoided to preserve possible session-only state. The installed app therefore remains on its prior loaded code; no current-source taps or pixels are claimed. |
| Owner visual acceptance | **Pending** | Host geometry and rendered-widget coverage are supporting evidence only. No screenshot was captured; `FLAG_SECURE` and all owner state remain unchanged. D10.7 stays open. |

## D10.6.I5.G2 — Integrated visual and motion corrections — 2026-12-25

| Criterion | Result | Evidence |
|---|---|---|
| Month/Year selector is outside the shared Calendar card | **Pass (host geometry)** | `calendar_unified_view_test.dart` checks the selector is above and not a descendant of the shared card. Card, filters and Coming up bounds remain stable through mode change. |
| Year uses compact content-driven tiles and full names | **Pass (host geometry, Android runtime pending)** | Normal-scale tile bounds are 60–72 dp across 320–600 dp in host tests; 320 dp test font metrics cause conservative line wrapping. Runtime text metrics will be checked against the 60–64 dp design target where labels fit. At 2×, tile height grows with measured labels without overflow. |
| Calendar category filters use intrinsic start-aligned wrapping | **Pass (host geometry)** | Supported-width tests verify chips share rows, keep semantic color dots and labels, and have no horizontal-scroll ancestor. Filtering projection is unchanged. |
| Dock remains one floating, equal-slot row with a contained whole-item selected surface | **Pass (host geometry)** | Tests inspect the moving surface bounds, outer margins, equal hit-region widths and intermediate animation frames. At 600 dp the capsule is 72–76 dp; host 11 sp Ahem metrics require content-driven wrapping at narrower widths, where height grows rather than shrinking labels. |
| All mutually exclusive peer selections use shared traveling motion with stable state | **Pass (host regression)** | Full source inventory and exclusions: [`selection-motion-inventory.md`](selection-motion-inventory.md). Planning/Care parent remounts were fixed; intermediate movement, interpolated icon foregrounds, interruption/reversal and element lifetime are asserted. Filters, checkboxes, multi-selects and option-card pickers remain non-segment controls. |
| Informational/empty card headings align optional icon with title | **Pass (host component)** | `TogetherEmptyState` puts icon and title in one row and description/action below. Saved Ideas keeps its cream tonal icon while aligning it beside the title. Component geometry test checks centerline alignment. |
| Focused host regressions | **Pass** | Calendar, year grid, traveling selection, Planning, Care, shared components, reminder projection and shell tests pass. Added intermediate icon-color assertions, selected-indicator geometry, interrupted retargeting and visible-row tap assertions. |
| Full regression, analysis, formatting and debug build | **Pass** | Full suite: **1,004 passed, 0 failed**. `flutter analyze`: no issues. Maintained-source format check: **270 files, 0 changed**. `git diff --check`: clean. Normal `together` debug APK built at `apps/mobile/build/app/outputs/flutter-apk/app-together-debug.apk`. |
| Current-source emulator interaction | **Pass (navigation/accessibility state)** | Managed `scripts/flutter-dev restart` logged a successful hot restart. On `emulator-5554`, actual taps and Android accessibility hierarchy verified the five roots, Plans → Goals, Care Overview/Activities, Calendar Month/Year selection, and Reminders/All filter selection; the app was left on Today. `dev.together.together` remained installed and managed logs had no Flutter exception/fatal match. Accessibility taps verify state and reachability, not rendered pixels or in-flight animation frames. |
| Owner visual acceptance | **Pending** | No owner review of these corrections yet. D10.7 remains open for its existing runtime, TalkBack and integrated visual requirements. |

## D10.6.I5.G3 — Final Calendar, Navigation and Component Polish — 2026-12-26

| Criterion | Result | Evidence |
|---|---|---|
| Root dock has five stable equal destinations and a full-slot traveling surface | **Pass (host geometry)** | `traveling_selection_test.dart` checks the 64–68 dp normal-scale dock, slot-equal selection width, top/bottom containment, both outer endpoint treatments, stable destination bounds, midpoint travel, interruption and reduced motion. |
| Calendar Month/Year selector fills the card's available content width | **Pass (host geometry)** | `calendar_unified_view_test.dart` compares selector and card left/right geometry at standard viewport; control remains outside the shared card. |
| Month and Year share a compact content-balanced body | **Pass (host geometry)** | A five-week and six-week month occupy the same body; four Year rows fill that body. At comfortable width it is 260–280 dp, with measured adaptive growth where full labels or accessibility text require it. Filter and Coming up bounds remain stable. |
| Six Calendar categories have balanced responsive geometry and accessible selection | **Pass (host geometry)** | Three equal columns by two rows at 360/393/430/600 dp; two columns by three rows at 320 dp. Equal accessible targets, semantic dots, sage selected surface, All selection, filter projection and no horizontal scrolling are asserted. |
| Today empty schedule uses the horizontal icon/title card pattern | **Pass (feature route widget geometry)** | `today_suggestions_test.dart` builds the actual Today page with an empty synthetic schedule and asserts the calendar icon/title share a vertically aligned heading row; supporting text remains below. |
| Full regression, analysis, maintained-source format and debug build | **Pass** | Full Flutter suite **1,008 passed / 0 failed**; `flutter analyze` clean; maintained-source `dart format --output=none --set-exit-if-changed apps/mobile/lib apps/mobile/test` checked 270 files / 0 changes; `git diff --check` clean; normal `flutter build apk --debug --flavor together` succeeded. |
| Current-source installed-app navigation and Calendar interaction | **Pass (runtime interaction only)** | Authorized `scripts/flutter-dev restart` loaded current source into the existing managed `emulator-5554` session. ADB taps selected all five roots; Calendar Month/Year selection and reversal updated accessible selected states; the actual filter grid exposed three equal same-row choices (All/Occasions/Plans), a Plans tap changed selected semantics, and All was restored; Calendar → Schedule exposed exactly Occasions, Reminders, Availability and Calendar sources; Android Back returned to Calendar with Year selection preserved; Month and Today were selected afterward. The app package path was identical before/after, no install/clear/uninstall occurred, and READ_CALENDAR/POST_NOTIFICATIONS remained granted. Recent managed logs contain no FlutterError/Unhandled/Exception match. Accessibility/tap evidence does not establish installed pixel appearance or animation smoothness. |
| Owner visual acceptance | **Pending** | Host geometry and accessible state do not establish installed-app pixel or in-flight animation acceptance. No screenshot was taken and `FLAG_SECURE` remains enabled. D10.7 remains open for owner visual review, Cycle runtime, TalkBack and integrated acceptance. |

## Latest owner-approved D10.6.I2–I4 amendment — normative

The current owner approval supersedes conflicting D10.5/DD-01–DD-13 navigation and interaction decisions. Normative architecture: five permanent roots Today, Calendar, Plans, Care, Insights; five equal accessible floating dock slots without an opaque full-width dock panel; no global FAB/action menu; contextual creation replaces it without removing capabilities. Calendar → Schedule is a dedicated secondary workspace with Scheduled moments (Occasions, unified Reminders) and Time management (Availability, Calendar sources). Plans has true in-place Plans/Goals tabs; Care has true Overview/Care Kit/Activities tabs. Cycle remains a dedicated focused Care workspace with direct Settings access to the existing Cycle settings owner.

Settings is a compact grouped index: Appearance, Calendar, Notifications, Cycle settings, Privacy & security, Data management, About Together. Gregorian/Jalali is a global Settings → Calendar preference applied consistently to user-facing dates, including Cycle and Insights. Presentation conversion never rewrites canonical dates, recurrence anchors, scheduled occurrence times or event instants. UX-R09 is scoped to the actual consistency/calendar experience; no redundant navigator or Reports redesign.

UX-R10's approved recessed capsule uses the semantic app canvas/background token as its exact fill inside the parent card, without raised surface, prominent border, elevation or shadow. Use for compatible Calendar Month/Year, Insights period and date-picker navigators. UX-R10 requires dedicated synthetic light/dark visual comparisons plus owner visual acceptance. Exact detailed contracts are in `docs/design/UX_CONSTITUTION.md` and `docs/design/DESIGN_SYSTEM.md`. D0–D9 and unaffected D10.6.A–G/H1 acceptance remains preserved as historical evidence; implementation/regression acceptance for affected shell and flows is in I5.

## D10.6.I5.G — Insights goal placement and unified period control

| Criterion | Result | Evidence |
|---|---|---|
| Empty Goals do not create a setup section or isolated navigation action in Insights | **Pass** | Widget test supplies an available management callback while the session has zero goals and verifies no card, “View goals” action or callback invocation. |
| Goal aggregate remains data-backed and management stays under Planning → Goals | **Pass** | Existing aggregate calculation/correction/deletion tests remain; populated summary shows aggregate-only information and contextual navigation. |
| Period selector, concise selected-period label and recessed navigator share one semantic card | **Pass** | Widget geometry test asserts the selector and navigator are descendants of the same card. |
| Selected-period labels avoid duplicate date headings | **Pass** | Gregorian same-year week uses a date range and year on separate lines; cross-year week retains both endpoint years; Jalali fixture verifies `30 Azar – 6 Dey` and `1405`. |
| Responsive label/navigator geometry and accessible controls | **Pass** | Existing geometry matrix covers 320/360/393/430/600 dp, 1×/1.5×/2× text and light/dark. Label bounds are checked against the 144 dp navigator slot; navigator targets remain 48 dp. |
| Full regression | **Pass** | `flutter test`: 960 passed, zero failed. |
| Analysis and maintained-source format | **Pass** | `flutter analyze`: no issues. `dart format --output=none --set-exit-if-changed apps/mobile/lib apps/mobile/test`: 260 files, zero changes. |
| Diff and debug APK | **Pass** | `git diff --check` clean. `flutter build apk --debug --flavor together` succeeded. The repository-wide formatter separately reports an existing format difference in the vendored file marked automatically generated at `packages/lucide_icons_flutter/lib/lucide_icons.dart`; it was left unchanged. |
| Managed runtime check | **Partial** | DTD hot reload succeeded and reported no runtime errors. Computer-use inventory exposes no emulator window; DTD Flutter driver is not enabled, so affected installed-app routes were not manually tapped or pixel-inspected. No secure screenshot was attempted. |
| Owner visual acceptance | **Pending** | Host geometry and tests are not installed-app pixel acceptance. Stop here for owner review. |

The accepted Calendar period navigator is unchanged. No Reports redesign, H2–H3 modal work, D10.7 closeout or production activation is included. Production persistence and normal notification delivery remain gated; owner preferences, permissions, data and `FLAG_SECURE` remain unchanged.

## D10.1 criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| AC-001 Current screen/navigation inventory | **Pass** | `ux-audit.md` inventories permanent roots, secondary contexts, collections, editors/details, settings, shared surfaces and route entry paths from current app shell/source. |
| AC-002 Issue fields and confidence | **Pass** | Every issue includes affected screen, behavior, evidence, principle, scenario, severity, priority, proposed direction and confirmed/hypothesis status. |
| AC-003 App-wide patterns and strengths | **Pass** | Audit sections 3–4. |
| AC-004 Seven user scenarios | **Pass** | Audit section 5 maps each requested scenario to entry points and owner/next question. |
| AC-005 Runtime/visual evidence gaps | **Pass** | Audit section 8; screenshot and full TalkBack/performance review are unavailable/not performed. |
| AC-006 No app source or user-state change | **Pass** | Change set is documentation-only. Emulator inspection used package metadata/UI hierarchy only; no navigation tap or preference/permission action. |
| AC-007 D10.2–D10.7 unstarted and approval-gated | **Pass** | Milestone plan/status records future packages as not started; D10.5 explicit owner approval is required before D10.6. |

## Milestone package status

| Package | Status | Acceptance boundary |
|---|---|---|
| D10.1 UX audit | **Complete** | Read-only, evidence-based audit published; no design selected. |
| D10.2 Scenario-driven journeys | **Owner accepted at 7d1926a; supplemental Cycle journey added** | Original seven journeys preserved; J8 Cycle management adds the owner-requested optional and sensitive domain to the journey record. |
| D10.3 IA/navigation review | **Owner accepted at 7d1926a; backlog refined** | Cycle restored in candidate Care IA; Quick Actions alternatives and grouped Your Space/Settings candidates added. No final model selected. |
| D10.4 Design-system/interaction review | **Owner accepted at 7d1926a; concepts prepared** | New specific review concepts build on accepted rules; no final design selected. |
| D10.5 Concepts and owner approval | **Accepted** | Owner explicitly approved consolidated decisions DD-01–DD-13, constitution, and implementation sequence in current authorization. |
| D10.6.A Shell, navigation and Quick Actions | **Accepted at focused runtime boundary** | See criteria below; package source/test/runtime evidence recorded in progress and handover. |
| D10.6.B Shared design-system foundations | **Accepted at component/runtime boundary** | See criteria below; grouped-row app-wide adoption continues through dependent feature packages. |
| D10.6.C Calendar and unified Reminders | **Accepted at focused runtime boundary** | Compact Calendar settings and the shared read index preserve separate reminder owners; see C criteria below. Checkpoint `547997e`. |
| D10.6.D Care and Cycle | **Implemented, partially verified** | Care hub, dedicated Care Kit and Activity Library routes, and existing Cycle privacy/ownership paths are retained. The isolated runtime Cycle-record state sequence (empty/visible/concealed/deletion) remains outstanding under T047; do not claim package acceptance yet. |
| D10.6.E Your Space and Settings | **Implemented, focused/runtime boundary** | Grouped destination cards and the four Settings group labels are in source. 143 combined shell/Care tests passed; the live app showed grouped Your Space and allowed entry to Settings without changing preferences. Full runtime traversal remains for D10.7. |
| D10.6.F Today, Planning and Insights | **Pass, focused/runtime boundary** | Day-first Today order, focused Planning collection/empty state and summary-first Insights are implemented. Five focused suites pass 80 tests; analyzer is clean. Runtime verified Today → Agenda, Planning, Activity History and Insights with the dock only on roots. No synthetic data or preferences changed. |
| D10.6.G Remaining feature experience consistency | **Pass, focused/runtime boundary** | Existing feature patterns and canonical ownership were reviewed; inconsistent two-action editor footers now use one equal-width, large-text responsive shared component. |
| D10.7 Integrated acceptance | **In progress** | Full regression, analysis, formatting, build and integrated journey verification are underway. FLAG_SECURE limits screenshot-based visual acceptance. |
| D10.6.H Modal experience review | **H1 accepted; H2 owner-approved; H3 implemented/focused-verified** | `modal-review.md` retains H-M01–H-M42 and a superseding H3 disposition for each surface. Shared root dialogs, animation-aware modal routes, typed pickers and applicable editor/confirmation migrations are implemented. Direct installed-app UI/pixel checks remain unavailable; owner visual acceptance remains pending under D10.7. |

## D10.6.H H1 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| H1-AC-001 Complete source modal inventory | **Pass** | `modal-review.md` lists production sheet, picker, dialog, editor, selection, detail and confirmation surfaces under stable IDs H-M01–H-M41, plus development-only showcase H-M42. Repeated variants are grouped by common owner/source and named explicitly. |
| H1-AC-002 Interaction and presentation comparison | **Pass, source-derived** | Presentation profiles, current-state evidence matrix and per-surface rows record purpose, route, header/content/actions, scroll/keyboard/dismissal, nested transitions, theme and accessibility evidence/unknowns. Unset geometry is not guessed. |
| H1-AC-003 Preserve accepted D10.6.B/G | **Pass** | The shared root sheet, keyboard-aware frame, overlay theme tests and responsive shared editor footer are recorded as strengths; no source reopened. |
| H1-AC-004 Comparison board accurately labels evidence | **Pass, with installed-pixel limitation** | Four temporary host-widget captures of the shared short-sheet frame/editor footer, single selection, date picker and confirmation dialog are retained in `docs/design/screenshots/d10h-modal-board/`. Test-font artifacts are disclosed. Historical references and unavailable secure-app pixels are separately labeled. |
| H1-AC-005 Findings and dispositions | **Pass** | H-ISS-01–08 distinguish source-confirmed mismatch from visual hypotheses and provide severity/priority; every H-M surface has a preserve/reuse/refine/consolidate/correct/investigate disposition. |
| H1-AC-006 Proposed reusable families and alternatives | **Pass, proposal only** | Six candidate modal families and compact-vs-context/full-page tradeoffs are documented; nothing is selected. |
| H1-AC-007 Owner boundary and runtime protection | **Pass** | H2 selection and all source changes remain unstarted; D10.7 Cycle, TalkBack and owner visual acceptance remain outstanding; no app/runtime/owner-state mutations occurred. |

## D10.6.H H1 inventory summary (historical snapshot)

H1 found **42 stable modal surface groups**, including shared selection/picker families and feature-owned variants. Four safe synthetic host-widget renderings provide a visual comparison of representative shared families. At H1, source evidence identified Calendar source confirmation as an `AlertDialog` inside a root bottom-sheet route (H-M15). H2 subsequently approved one centered root confirmation, which H3 implemented. See the H3 disposition supplement in `modal-review.md`; that section supersedes H1's proposed/then-current dispositions.

## D10.6.H2 owner approval and H3 implementation acceptance

| Criterion | Status | Evidence / limitation |
|---|---|---|
| H2-AC-001 Six modal families and H-M15 root-centered confirmation approved before implementation | **Pass, owner decision** | Approved in the current owner instruction and recorded in `decision-register.md`; complex/sustained work stays full pages. |
| H3-AC-001 Shared modal infrastructure preserves root ownership, typed results, keyboard/safe area, theme, draft and selection contracts | **Pass, source and focused tests** | `showTogetherModal<T>`, `showTogetherDialog<T>`, `showTogetherConfirmation` and the existing shared typed selectors/pickers are reused. Focused modal tests cover a single Dialog surface and typed safe/confirm result; migrated feature suites cover existing owners and workflow state. |
| H3-AC-002 Ordinary/destructive/dirty confirmations use approved hierarchy and truthful consequence copy | **Pass, source and focused tests** | Neutral safe action precedes confirmation; sage primary and semantic destructive variants use shared components. Dirty prompts are gated by feature dirty state and use the approved copy. Per-record consequences remain in call sites. |
| H3-AC-003 Every H-M01–H-M42 has an explicit migration or exception disposition | **Pass, source inventory reconciliation** | The H3 table in `modal-review.md` maps each ID exactly once to migrated, compliant/preserved, retired by I5, deliberate exception or corrected. High-consequence Data/Cycle cases and showcase fixture remain distinct. |
| H3-AC-004 Focused behavior, reduced motion, full suite, analysis, format, diff and build checks | **Pass, automated** | Modal component tests cover single surface, safe-first geometry, 48 dp actions, ordinary/destructive semantics, compact width/2× text and reduced-motion preference. Migrated-flow tests cover picker actions and dirty/dismiss behavior. Complete suite: **964 passed, 0 failed** after the reduced-motion test was added. Analyzer clean; maintained-source `dart format --output=none --set-exit-if-changed lib test`: **262 files, 0 changes**; `git diff --check` clean; normal debug APK build succeeded. |
| H3-AC-005a Owner visual acceptance | **Accepted by owner** | The owner explicitly accepts the H3 modal visual experience in the current request. This is recorded separately from installed-app runtime interaction evidence. |
| H3-AC-005b Representative installed-app interaction | **Unverified in this execution** | CUA inventory exposes no app window; the connected managed Flutter process supports hot reload but has no Flutter Driver extension. No runtime taps or pixel capture are claimed. `FLAG_SECURE` remains enabled. D10.7 still includes integrated runtime, TalkBack and Cycle states. |

**H3 result:** Shared modal behavior and applicable migrations are implemented and automated verification passes. The owner has accepted H3 modal visuals; installed-app interaction evidence remains separately unverified and D10.7 is still open. Production persistence and normal notification delivery remain gated; no emulator or owner state was changed.

## D10.6.H3 focused corrections — Schedule and Calendar date lifecycle

| Criterion | Result | Evidence |
|---|---|---|
| Schedule has one Occasions destination and retains date-prefilled occasion creation | **Pass** | App-shell test finds exactly one `schedule-occasions` destination, no duplicate Add occasion/date section, opens Occasions with the selected Calendar date, and confirms the existing creation editor receives that date. |
| Calendar uses one current local day for marker, selection, period and Today | **Pass** | Controlled-clock widget tests advance Dec 24→25, 2026 (3→4 Dey 1405), verify the followed selection/period and marker, and tap Today both before and after the rollover. |
| Historical selection, Agenda return and Agenda clock stay aligned | **Pass** | Shell test opens Agenda for a selected date, verifies its injected clock is the application clock, returns to Calendar and confirms the historical selection remains; Schedule prefill remains aligned to that selection. |
| Resume and live current-day refresh | **Pass** | Synthetic app-resume transition changes the clock date, updates the Today marker/shortcut and preserves an intentionally selected historical day. Calendar also re-arms a local-midnight timer and reads the injected local clock on widget updates. |
| Month and Year comparisons use the selected calendar | **Pass** | Both Month and Year current-period controls are tested in Gregorian and Jalali systems. The fixture confirms Jalali Dey 1405 spans Dec 2026–Jan 2027 while remaining one Jalali month/year. Initial Jalali display uses the selected calendar's period start. |
| Focused affected regression | **Pass** | Calendar current-date, Month/Year refinement and app-shell suites: **44 tests passed, zero failed**. |
| Full regression, analysis, formatting and debug build | **Pass** | Complete Flutter suite: **968 passed, zero failed**. `flutter analyze` clean. Maintained-source format check: **263 files, zero changes**. `git diff --check` clean. Normal `flutter build apk --debug --flavor together` succeeded. Repository-wide format check reports the existing generated `packages/lucide_icons_flutter/lib/lucide_icons.dart` formatting difference; generated source was not changed. |
| Installed-app runtime | **Focused route verified; pixel review unavailable** | On the existing emulator, read-only accessibility hierarchy plus actual Android UI taps verified Calendar → Agenda, Agenda Today updating 3 Dey to 4 Dey, Back to Calendar with current-day state, Calendar → Schedule and one Occasions destination. The date-prefill path is separately verified by app-shell test. No screenshot was taken because `FLAG_SECURE` remains enabled. No app data, preferences or permissions changed. |
| Out-of-scope Today root date refresh | **Deferred to D10.7 integrated date-coherence review** | After the navigation check, the Today root still rendered its previously cached 3 Dey date although emulator local date and Agenda Today were 4 Dey. `TodayPage` owns a separate cached clock value. This package was authorized for Calendar/Agenda lifecycle and Schedule routing only; no Today code was changed. |

The H3 modal owner visual acceptance above does not cover this Calendar/Schedule correction or close D10.7. D10.7 remains open for integrated runtime acceptance, TalkBack, Cycle runtime states and any remaining owner visual review. Production gates remain closed.

## D10.2 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| J2-AC-001 Seven scenarios covered | **Pass** | journeys.md contains intent/outcome, source-backed entry and route sequence, decisions/transitions, discovery/return, potential cost/terminology, strengths and target journey for J1–J7. |
| J2-AC-002 Evidence confidence is explicit | **Pass** | Source-confirmed facts are separated from hypotheses and unmeasured experience; D0–D9 evidence is reused without claiming new runtime acceptance. |
| J2-AC-003 Canonical ownership and constraints preserved | **Pass** | Journeys retain separate owners for occasions/plans, activity/action, reminder types and Availability; no automatic sending, inferred partner data or false action claim. |
| J2-AC-004 Proposed journeys are not treated as approved | **Pass** | Every target journey is clearly framed as a D10.5 proposal. |

## D10.3 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| IA-AC-001 Current and proposed maps | **Pass** | information-architecture.md records both with permanent roots, Planning and Your Space contexts, feature paths and canonical owners. |
| IA-AC-002 Dock and Quick Actions coverage | **Pass** | Source-derived current matrix and candidate matrix cover roots, secondary screens, modals, editors, settings, keyboard, Back and Android safe-area concerns. |
| IA-AC-003 Four navigation models compared | **Pass** | Persistent floating, top-level-only, context-dependent, and fixed/floating presentation options include discoverability, cost, screen use, continuity and accessibility tradeoffs. |
| IA-AC-004 Architecture and return implications | **Pass** | Navigator/state, Back, modal, keyboard, inset and owner impacts are stated. |
| IA-AC-005 No final model selected | **Pass** | A discussion recommendation is clearly labeled as a candidate; D10.5 owner decision remains required. |

## D10.4 acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| DS-AC-001 Shared patterns defined | **Pass** | interaction-review.md sets proposed rules for all requested visual, form, modal, state, keyboard, accessibility and localization areas. |
| DS-AC-002 Root-caused register maps UX issues | **Pass** | DS-01–DS-09 map audit issues to proposed rules and affected journeys, with priority and evidence confidence. |
| DS-AC-003 Actionable owner concepts | **Pass** | Eight concrete concept briefs include alternatives and tradeoffs; all remain unselected. |
| DS-AC-004 Identity and established behavior preserved | **Pass** | Rules retain Together’s established visual identity, offline/privacy constraints, canonical ownership, accepted D0–D9 outcomes and security gates. |
| DS-AC-005 Visual limitations disclosed | **Pass** | No screenshot/pixel review was made while FLAG_SECURE remains enabled; design rules are proposals, not pixel-verified findings. |

## D10.5 preparation and owner decision criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| C5-AC-001 Concepts are ordered by owner priority | **Pass** | design-concepts.md covers shell/Quick Actions, shared hierarchy, Calendar/Care/Cycle, Your Space/Settings, then remaining feature journeys. |
| C5-AC-002 Cycle management is represented | **Pass** | J8, candidate Care IA, Cycle states, record/history/settings flow and independent deletion are documented without weakening consent or concealment. |
| C5-AC-003 Quick Actions has real alternatives | **Pass** | Four-action candidate and capture-first, broad-four, seven-grouped and contextual alternatives are compared; none is an approved inventory. |
| C5-AC-004 Your Space and Settings grouping is actionable | **Pass** | Two Your Space grouping concepts and the four requested Settings groups are sketched with all current features/controls accounted for. |
| C5-AC-005 Owner-approved decision register is normative | **Pass** | The owner explicitly approved DD-01–DD-13, the UX constitution, sequence and additional direct-open reminder rule; D10.6 implementation is authorized. |
| C5-AC-006 Additional observations are traceable | **Pass** | DS-10–DS-12 record Cycle placement, global Quick Actions scope and grouped Your Space/Settings as owner observations, separate from D10.1 findings. |

## D10.5 owner decision acceptance

The explicit authorization in the current owner request accepts the approved decision register and UX constitution as normative. DD-01 through DD-13 and the additional direct-open rule for Quick Actions → Create reminder take precedence over older candidate concepts. This acceptance does not waive later visual review or any D0–D9 security/persistence boundary.

## D10.6.A acceptance criteria — historical before I2–I4 Concept C supersession

This table preserves the original D10.6.A execution record. Its four-root and global Quick Actions counts were superseded by the later owner-approved five-root, no-global-FAB architecture. Current shell behavior and evidence are recorded in the I5 owner-correction section below.

| Criterion | Status | Evidence / limitation |
|---|---|---|
| A-AC-001 Dock and global FAB visible only at four root destinations | **Pass** | Focused shell suite verifies route entry/back visibility; live emulator hierarchy showed Today/Calendar/Care/Insights and Quick actions at root, with the dock absent on Care Activity Library. |
| A-AC-002 Floating dock has reserved safe-area layout; hidden pages do not retain dock padding | **Pass, focused** | Shell Scaffold reserves bottomNavigationBar space; affected secondary page insets were changed to safe-area + 24 dp. Live hierarchy bounds place dock above Android system navigation. Full-screen pixel review is unavailable under FLAG_SECURE. |
| A-AC-003 Exactly four global actions; reminder opens canonical general editor | **Pass** | Widget suite checks four rows and removed shortcuts; live tap opened General reminder editor and disclosed it would not send automatically. Cancelled with Android Back; no record created. |
| A-AC-004 Removed global shortcuts remain locally reachable | **Pass** | App-shell tests tap local Add message, Add idea and Add occasion paths. |
| A-AC-005 Modal, Back, root state and origin behavior | **Pass, focused** | App-shell tests cover modal occlusion, editor save/cancel, secondary Back and origin return; live Back returned from Activity Library to Care root. |
| A-AC-006 Keyboard hides global navigation and focused controls remain usable | **Pass, focused** | On the emulator the reminder name field opened Android IME (`mInputShown=true`); the root modal resized above it and accessibility hierarchy contained no dock/FAB destinations. Android Back dismissed keyboard/editor and restored Care root/dock. |

## D10.6.B acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| B-AC-001 Common grouped navigation/settings/control/status/destructive rows exist and share spacing and semantics | **Pass, component** | `TogetherGroupedSection`, `TogetherGroupedListCard` and `TogetherGroupedRow` expose typed row variants; automated tests cover enabled/disabled actions, status content, dividers and 48 dp hit targets. Screen adoption occurs in D10.6.C–G. |
| B-AC-002 Shared collections, empty states, local creation and status use existing token-aware primitives | **Pass, retained** | Existing `TogetherCard`, `TogetherEmptyState`, `TogetherSectionHeader` and `TogetherAddButton` remain canonical. No screen-local replacement or dependency was added. |
| B-AC-003 Shared editor footer adapts to narrow width and large text | **Pass, component/runtime** | Saved Ideas uses `TogetherEditorActionFooter`; widget regression verifies action order, touch size, wrap and callbacks at 280 dp/2× text. Installed-app Add idea showed Cancel/Save; Cancel returned to the empty collection with no write. |
| B-AC-004 Short sheet content uses a shared keyboard-aware, root-modal presentation | **Pass, focused runtime** | Quick Actions now uses `TogetherSheetFrame`; existing root modal helper remains in use. Widget tests exercise viewInsets; installed emulator confirmed the frame and four actions after hot reload. |
| B-AC-005 Theme, semantics, RTL and scaling remain supported | **Pass, component** | Tests cover light/dark, RTL, 2× text, selected/disabled semantics and no layout exceptions. Full screen pixel inspection remains unavailable under FLAG_SECURE. |

## D10.6.C acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| C-AC-001 Calendar controls use one compact Month/Year selector and a secondary settings action | **Pass, focused/runtime** | Focused Calendar regression tests pass. Installed app hierarchy shows the compact Month/Year control and a Calendar settings action; settings exposes date-system choice and existing source management. Gregorian/Jalali mapping tests pass, preserving the selected canonical day. |
| C-AC-002 General and message-linked reminders are discoverable from one privacy-safe index while retaining their canonical owners | **Pass, focused/runtime** | RemindersPage reads general definitions and MessageReminder records through their separate providers with All/General/Messages filters. Message rows show no authored title/body/note and identify Message Treasury as owner. Focused test and live Messages-filter empty state verify projection behavior. |
| C-AC-003 Reminder status and timing are truthful and deterministic | **Pass, focused** | Explicit dates show configured local date/time; relative dates resolve only through the canonical occasion; missing occasions show “Timing unavailable.” Message rows state delivery is not scheduled. Stable ID tie-break and existing D5 lifecycle evidence are reused. |
| C-AC-004 Owner workflows and navigation remain intact | **Pass, focused/runtime** | General editor/actions are unchanged. Message-linked rows open Message Treasury with the canonical authored message details selected. Calendar → Reminders hides root dock/FAB and Android Back returns to Calendar with them restored. |
| C-AC-005 No duplicate repository, message content or delivery behavior is introduced | **Pass, source review** | No merged repository or occurrence-writing code was added. Index is read-only and has no notification scheduler calls. Production persistence and normal delivery gates remain closed. |
| C-AC-006 Focused regressions and scoped analysis pass | **Pass** | Reminders, shell, Calendar regression, Gregorian/Jalali and source navigator suites passed; `flutter analyze` passed. Existing focused tests cover Calendar scaling and source navigation. |

## D10.6.D acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| D-AC-001 Care is a hub with dedicated Care Kit and Activity Library destinations | **Pass, focused/runtime** | Segmented page navigation was removed. Focused Care suites passed 117 tests. On the existing emulator, Care → Care Kit and Care → Activity Library opened full pages with Back headers and no global dock; Back returned to Care. |
| D-AC-002 Contextual preferences, reminders, About her and Cycle remain discoverable through their canonical owners | **Pass, focused** | Care hub provides grouped rows for Contextual preferences, reminders and About her where their existing callbacks are available. Contextual preferences route into the canonical Activity Library and existing detail behavior. Existing Cycle overview/details/settings routes and tests remain unchanged. |
| D-AC-003 Cycle consent, concealment, retention and deletion semantics are preserved | **Pass, source and existing tests reused** | No Cycle command, state model, retention or deletion implementation changed. Previously accepted Cycle state/privacy tests were retained; this package did not repeat them. |
| D-AC-004 Integrated runtime Cycle states | **Unverified** | Disabled overview was observed. No isolated installed-session fixture was used to exercise Cycle empty/visible/concealed/history/deletion states at runtime; T047 remains open. |
| D-AC-005 Care focused suites and analysis pass | **Pass** | 117 focused Care Overview, Activity Library and Care Kit tests passed. Scoped analysis had one test-helper parameter issue, corrected; final analysis result is recorded in the package checkpoint. |

## D10.6.E acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| E-AC-001 Seven Your Space destinations are preserved and grouped | **Pass, focused** | About her, shared library (Message Treasury, Saved Ideas, Activity Library), Time and History (Availability, Activity History), and Settings are represented by grouped rows with the existing callbacks/owners. Existing app-shell tests cover each collection route and origin return. |
| E-AC-002 Settings organization uses the four approved groups and retains existing controls | **Implemented, source/test** | Personalization, Privacy & security, Notifications & calendar, and Data & information headings are present. Appearance, app lock and timeout, Lock now, notification permission, Calendar and Data management callbacks remain on existing owners. No privacy toggle or gate behavior changed. |
| E-AC-003 Focused integrated regression passes | **Pass** | Combined shell/Care suite passed 143 tests; scoped analyzer and formatting checks are clean. |
| E-AC-004 Installed app grouping and Back/return behavior | **Partial runtime** | The existing emulator showed grouped Your Space rows and entered Settings; no settings/permission value was changed. Full traversal of each destination/control and return state remains for D10.7. |

## D10.6.F acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| F-AC-001 Today presents the selected day’s actual Agenda before suggestions, then Looking ahead, Plans and recent actions | **Pass, focused/runtime** | Today now has one canonical schedule section directly after its date heading; duplicate schedule and repeated empty-attention copy were removed. Focused test checks section order from the widget tree and synthetic Agenda projection. ADB accessibility hierarchy showed the same order and the dock below scroll content. |
| F-AC-002 Today completion/suggestions remain separate from logged actions | **Pass, regression** | Existing regression verifies marking a suggestion complete creates no Recorded Action. It passed with the updated layout. No completion or action semantics changed. |
| F-AC-003 Planning uses a focused collection and keeps local creation within the collection | **Pass, focused/runtime** | Removed the large generic introduction card and redundant subtitle. The collection keeps canonical search/filter/sort and empty-state creation; populated collections get one compact local New plan action. Existing plan creation, filters, date, progress and cancel suites pass. Emulator entry/back showed Planning without the root dock and the concise empty state. |
| F-AC-004 Insights is summary-first and retains truthful metrics and secondary destinations | **Pass, focused/runtime** | Removed the duplicate tagline above the “Your thoughtfulness” summary. Period controls, calculations, unavailable/zero distinction, Goals, Activity History and Reports remain. Focused Insights tests pass; emulator showed period controls then summary and navigated to Activity History. |
| F-AC-005 Focused suite, analysis, formatting and diff checks | **Pass** | Today demo/integrity, Today suggestions, Planning overview, app shell and Insights suites passed **80 tests, 0 failures**; flutter analyze reported no issues; changed Dart files formatted and git diff --check passed. |
| F-AC-006 Installed integrated paths | **Pass, synthetic/empty runtime** | On existing emulator-5554, actual Today → Agenda → Back, Today → Planning → Back, Today → Activity History and dock → Insights transitions were exercised through taps/Android Back and accessibility hierarchy. Secondary destinations had Back and no dock; root destinations restored the dock. No records, settings or permissions were changed. |

## D10.6.G acceptance criteria

| Criterion | Status | Evidence / limitation |
|---|---|---|
| G-AC-001 Remaining feature surfaces retain approved page/collection/workspace patterns and canonical owners | **Pass, source review** | Reviewed the approved screen inventory against feature sources and D0–D9 acceptance records. Existing routes and canonical owners remain; no new navigation, repository or user capability was needed. |
| G-AC-002 Equivalent two-action editors use one shared, consistent footer | **Pass** | Simple Plan, Special Plan, Care Activity and MessageReminder editors use `TogetherEditorActionFooter`. Labels, save/cancel callbacks, dirty confirmation and validation behavior remain owner-local. |
| G-AC-003 Footer presentation preserves equal actions at normal scale and reflows at large text/narrow width | **Pass, focused** | Grouped-list widget tests assert equal-width/touch-target actions at normal scale and stacked, reachable controls at 2× text. Care, planning and reminder focused suites cover form operation. |
| G-AC-004 Empty, populated, validation, cancellation and keyboard states remain intact | **Pass, focused/retained** | Planning and Care suites verify populated/empty, validation and dirty-cancel behavior; reminder tests retain message ownership/editor entry. Shared action footer keyboard placement remains covered by the Care form regression. |
| G-AC-005 Representative installed workflow opens the revised editor and returns without writing | **Pass, runtime** | Existing emulator: Today → Your plans → New plan → Simple plan opened the real editor, showed Cancel/Save, and Cancel returned to the unchanged Planning empty state (0 plans). No record or preference changed. Screenshot/pixel review remains blocked by FLAG_SECURE and requires owner visual review under D10.7. |

## D10.6.I5.G integrated verification and owner review

| Criterion | Status | Evidence / limitation |
|---|---|---|
| I5G-AC-001 Full Flutter regression | **Pass (current total supersedes historical report)** | The then-recorded 1,063 total was not accompanied by archived raw output/run manifest and is unreconciled. The previous complete checkout run passed **958 tests**; the present complete suite passes **959 tests, 0 failures**, including one added geometry test. See the count reconciliation below; no test deletion is evidenced from `dbfd8db`. |
| I5G-AC-002 Analysis, maintained-source formatting and diff checks | **Pass** | `flutter analyze` reported no issues. `dart format --output=none --set-exit-if-changed lib test` checked **260 files, 0 changes**. `git diff --check` passes. |
| I5G-AC-003 Normal debug APK | **Pass** | `flutter build apk --debug --flavor together` built `apps/mobile/build/app/outputs/flutter-apk/app-together-debug.apk`. The pinned SQLCipher source signatures/manifest were verified and matching native libraries reused. The existing Kotlin Gradle migration warning did not block the build. |
| I5G-AC-004 Installed runtime and owner-state preservation | **Pass, safe UI/hierarchy** | Managed hot restart on the existing installed Together app exposed current Dart UI. Actual taps verified Calendar → Schedule → Android Back, Plans → Goals, Care → Care Kit → Activities, Your Space → Settings → Appearance and Settings → Calendar. A Care scroll-to-end check showed final contextual rows clear the dock; the Agenda/Plans/Care/Settings empty/populated labels were present, including one creation action per empty collection. Accessibility hierarchy confirmed five root destinations, exact Settings groups and System/Light/Dark options. The app remained installed; the observed Jalali and existing appearance choice, Calendar/notification grants, and Android `SECURE` flag were preserved. No records/preferences were changed and no installed screenshot was taken. |
| I5G-AC-005 UX-R10 safe visual comparison | **Owner accepted; implementation preserved** | The owner has inspected the installed recessed Calendar period capsule and accepted it. This correction pass does not alter it. The prior source-derived light/dark comparison remains archived as supporting evidence, not installed-app pixel evidence. |
| I5G-AC-006 UX-R01–R19 and accepted boundaries | **Pass at implementation/test/runtime evidence boundary** | The 20-item I5.F feedback traceability table below is updated with I5.G implementation/runtime evidence; installed visual judgment remains pending except UX-R10. UX-R20 remains proposed D11. No feature owner, security gate or production behavior changed. |

UX-R10 is visually accepted. The owner has not yet accepted the remaining I5 correction surfaces; see the latest correction execution below. Host tests, vector rendering and accessibility hierarchy do not replace installed-app visual acceptance.

## Latest owner visual correction execution — D10.6.I5.G (2026-12-24)

The owner accepted the UX-R10 recessed Calendar period capsule after inspecting the installed application. That acceptance is preserved; its implementation and appearance were not changed in this correction pass. The rest of I5 visual acceptance remains open until the owner reviews the corrected surfaces below.

| Correction | Status | Focused evidence |
|---|---|---|
| Floating dock presentation | **Implemented; host-rendered, focused-tested and runtime hierarchy checked** | The root dock is one rounded floating capsule with five equal targets, approved light/dark surface/icon tokens and no opaque full-width panel. Shell `SafeArea` reserves dock clearance; global FAB remains absent. Existing navigation, large-text and no-overflow tests remain. Owner visual acceptance is pending. |
| Plans/Goals and Care tabs | **Implemented; host-rendered and interaction-tested** | Both workspaces reuse `TogetherSegmentedControl` with shared rounded track and selected-surface tokens; selection stays in place and retains child workspaces. |
| Calendar Schedule and selected period title | **Implemented; focused-tested** | Schedule is a sage-filled `TogetherButton` in the shared adaptive A/C header, with the calendar-range icon. Month and year headings identify the selected calendar period directly. The accepted UX-R10 period capsule was untouched. |
| Hierarchical Settings and Appearance | **Implemented; focused-tested** | Exact General, Care, Privacy & data, and Information groups; ordinary rows have spacing without dividers. Appearance uses System/Light/Dark selectable rows with icons and selected check while retaining the existing preference provider. |
| Shared dark-mode icons | **Implemented; focused-tested** | Global `onSurfaceVariant` and grouped-row icon/chevron rendering use semantic light/dark foregrounds. Pastel category/gradient semantic colors remain unchanged. |
| Responsive actions, Care Kit, counts and section navigation | **Implemented; focused-tested** | Shared header selects only inline A or full-width C from measured title/action space. Plans and Care Kit use one contextual create action; empty Care Kit no longer repeats Add actions or introductory copy. Decorative plan count removed; Today’s Agenda/Calendar actions use explicit button affordances. |
| Safe synthetic visual comparison | **Host render and source-derived board supplied; installed pixels unavailable** | `apps/mobile/test/design_system/d10_i5_visual_review_test.dart` renders the actual shared widgets, dock, A/C action layouts, segmented control and grouped rows in light/dark themes and creates golden fixtures. Widget-test font fallback renders text as blocks, so those goldens are machine regression artifacts, not owner typography boards. `docs/design/evidence/d10i5g/owner-review-components.svg` is a readable source-derived illustration mapped to exact approved tokens. `FLAG_SECURE` stayed enabled; no app screenshot was taken. |
| Owner visual acceptance | **Pending** | Please inspect the corrected installed surfaces: root dock, Plans and Care workspace tabs, Calendar Schedule header, Settings groups and Appearance rows, in both appearances where convenient. No I5/D10.7 visual acceptance is claimed until this focused review is complete. |

Historical final verification recorded a complete suite total of **1,063 passed / 0 failed**; this count is superseded by the later verified 958-test run and current 959-test suite, and is not independently reconcilable because no raw run output or manifest was retained. The other historical analysis/build/runtime statements remain their own checkpoint evidence. Host light/dark boards include the real overlaid dock; widget-test font fallback means bitmap text is not suitable for typography sign-off. No installed-app screenshot was captured because `FLAG_SECURE` stayed enabled. Owner visual acceptance remains pending except for the already accepted UX-R10 capsule. Production persistence and normal notification delivery remain gated; D10.7 stays open for Cycle sensitive runtime states, manual TalkBack and final integrated acceptance.

## D10.7 integrated UX acceptance status

| Criterion group | Status | Evidence / limitation |
|---|---|---|
| Full Flutter regression | **Pass, current I5 suite** | Latest verified complete host suite passed **959 tests, 0 failures**, including one added geometry test beyond the prior 958 run. The earlier 1,063 figure is an unreconciled historical report; no test files were deleted from `dbfd8db` to this correction. Earlier D10 runs at 927, 941 and 945 remain historical checkpoints. |
| Analysis, Dart formatting and diff checks | **Pass, current I5 suite** | `flutter analyze` reported no issues; `dart format --output=none --set-exit-if-changed lib test` checked 260 files with 0 changes; `git diff --check` passed. |
| Debug and release-mode APK builds | **Debug pass; release evidence historical** | Current `flutter build apk --debug --flavor together` succeeded. The release-mode artifact from the prior accepted build boundary used development signing and was not installed or distributed; no new release build was required by I5.G. |
| Installed app and shell/navigation | **Pass at existing accepted and current empty-state boundaries** | Final managed reload completed (56 libraries reloaded, no exception). ADB hierarchy confirmed installed package `dev.together.together`, root dock on the returned Care root, and no dock/FAB on Planning/Settings. Actual tap flow opened Simple Plan and its equal-width Cancel/Save footer; cancel returned to Planning with 0 plans. Current runtime also opened Calendar settings, Care and grouped Your Space/Settings without changing controls. Earlier accepted A/B/C/F runtime evidence remains reusable. |
| Eight integrated journeys and Cycle runtime states | **Partial / unverified for Cycle records** | J1–J7 retain accepted D0–D9 and D10.6 test/runtime evidence, mapped below. J8’s Care-owned optional Cycle routes and privacy lifecycle remain source/test-backed, but no runtime consent/record fixture was used because that would change the owner’s Cycle setting; record/visible/concealed/history/deletion runtime states remain unverified. |
| Appearance, overlays, responsive behavior, accessibility and localization | **Implemented/tested; visual and manual assistive review unverified** | Host regressions cover light/dark themes, live overlay theme propagation, narrow/large text, keyboard, semantics, RTL and no overflow; prior root-modal/IME runtime evidence is reused. No screenshot/pixel review or manual TalkBack traversal was performed. Full visual owner acceptance is outstanding because `FLAG_SECURE` stays enabled and this execution lacks a safe visual-access channel. Persian translation is explicitly excluded. |
| D0–D9/security boundaries and closeout traceability | **Pass, except separately classified gates** | D0–D9 records remain accepted without reopening. Production persistence and normal notification delivery remain gated. Holiday licensing, SEC-008, system-backup, physical-device and release approval retain their pre-existing statuses. No settings, permission, persistent records or security controls were changed. |

## Approved decision traceability

| Decision | Implemented/retained behavior and evidence | Status |
|---|---|---|
| DD-01 | A-AC-001; only four roots render the dock; secondary route and root-modal tests plus installed route hierarchy | **Accepted / verified** |
| DD-02 | A-AC-002, B-AC-003 and responsive tests; bottom space reserved on roots, hidden-page padding removed; editor actions reflow | **Accepted / verified by hierarchy and tests; pixel review pending** |
| DD-03 / DD-03a / DD-03b | A-AC-003–004 and shell/accessibility tests; four actions; reminder directly opens canonical general editor; local message/idea/occasion actions remain | **Accepted / verified** |
| DD-04 | A–G page, collection and workspace patterns; contextual headers and no global dock outside roots | **Accepted / verified at package boundaries** |
| DD-05 | C-AC-001, Gregorian/Jalali mapping tests and Calendar settings runtime check | **Accepted / verified; owner preference unchanged** |
| DD-06 | D-AC-001–005; Care hub and dedicated Care Kit/Activity Library; Cycle stays Care-owned and optional | **Implemented; Cycle record runtime states unverified** |
| DD-07 | E-AC-001 and installed grouped Your Space hierarchy, including all seven destinations | **Accepted / verified** |
| DD-08 | E-AC-002 and installed four Settings groups; controls/gate disclosures retained, none changed | **Implemented/verified by hierarchy and source; all individual controls not traversed** |
| DD-09 | B-AC-001–005, G-AC-002–004 and grouped-list/footer tests | **Accepted / verified by tests and representative runtime** |
| DD-10 | F-AC-001–002, order/truthfulness regressions, current Today hierarchy | **Accepted / verified** |
| DD-11 | F-AC-003 and Planning lifecycle/filter/task/workspace tests plus Simple Plan runtime/cancel | **Accepted / verified at bounded routes** |
| DD-12 | F-AC-004–006 and Insights metrics/history/period tests and prior installed route evidence | **Accepted / verified at package boundary** |
| DD-13 | C-AC-002–006 and shared reminder projection tests; records remain canonical, privacy-safe and delivery-free | **Accepted / verified** |

## UX-001–UX-011 and DS-01–DS-12 traceability

| Register items | Correction or retained behavior | Evidence/status |
|---|---|---|
| UX-001 / DS-01 Calendar control hierarchy | Compact Month/Year toolbar; Calendar settings owns date-system/source controls | **Verified by tests and installed hierarchy** |
| UX-002 / DS-02 Care selector semantics | Page navigation is now explicit grouped rows in one Care hub | **Verified by focused tests and runtime** |
| UX-003 / DS-03–04 shell navigation | Five-root floating dock only at permanent roots; no global FAB; contextual creation and Back elsewhere | **Verified by shell tests and current route hierarchy; focused visual owner review pending** |
| UX-004 summary/Insights hierarchy | Removed redundant Today attention copy and repeated Insight tagline; canonical metrics and history disclosure remain | **Implemented/tested; full visual scan order awaits owner review** |
| UX-005 Calendar source discoverability | Source manager moved behind secondary Calendar settings action | **Verified in focused and runtime flow** |
| UX-006 reminder mental models / DS-05 | General and message-linked reminders share a read index with explicit type/owner while retaining separate repositories and editors | **Verified by focused tests and prior runtime evidence** |
| UX-007 localization / DS-06 | RTL readiness is preserved and tested; full Persian translation remains explicitly excluded | **RTL implemented/tested; translation deferred** |
| UX-008 Today/Your Space density / DS-07, DS-12 | Day-first Today and compact grouped Your Space/settings cards; no owner destination removed | **Verified by tests and installed hierarchy; pixel density review pending** |
| UX-009 sparse Care hierarchy | Unified Care hub exposes Overview, Care Kit, Activity Library, preferences and optional Cycle | **Structure verified; visual prominence/first-run review pending** |
| UX-010 form modes / DS-08 | Shared equal-width editor footer with accessible large-text/narrow stacking; feature-specific validation and dirty confirmation retained | **64 focused tests and installed Simple Plan cancel flow pass** |
| UX-011 accessible states / DS-09 | Shared semantics, selected/disabled states, keyboard/scaling/RTL/theme tests; root modal and IME behavior reuse accepted runtime evidence | **Automated coverage pass; manual TalkBack and pixel review unverified** |
| DS-10 Cycle information architecture | Cycle is explicitly Care-owned in accepted IA; privacy states/settings/deletion remain isolated | **IA/source/tests pass; synthetic runtime record lifecycle unverified** |
| DS-11 global actions | Four predictable global actions; Write message, Save idea, Add occasion remain local | **Shell tests and accepted runtime evidence pass** |

## Eight journey crosswalk

| Journey | Canonical route and reusable acceptance evidence | D10.7 status |
|---|---|---|
| J1 Prepare for an occasion | Calendar → Occasions → Planning/plan workspace; D5 occasion/calendar acceptance and D7 planning/task evidence; D10.6.C/F retained | **Accepted evidence reused; current runtime path not repeated** |
| J2 Find a thoughtful activity | Today/Care → canonical Activity Library → details/preparation; D6 Activity Library/Preparation evidence and D10.6.D Care hub tests | **Accepted evidence reused; routes remain available** |
| J3 Discover shared time | Calendar/Agenda plus Availability in Your Space; D5 Availability/Agenda/Calendar evidence and D10.6.E grouped navigation | **Accepted evidence reused; source/settings routes remain** |
| J4 Remember personal information | Quick Actions → Remember something and Your Space → About her; C4/D8 privacy evidence and D10.6.A/E | **Accepted evidence reused; global and local access retained** |
| J5 Set a reminder | Quick Actions → direct General editor; Calendar → unified index; authored message → MessageReminder; C3/D5 evidence and D10.6.C/G | **Accepted evidence reused; canonical owners preserved** |
| J6 Organize plans | Today → Planning collection → Simple/Special Plan workspace; D7 planning evidence and D10.6.F/G | **Current installed Simple Plan entry/cancel checked; no record written** |
| J7 Review recorded actions | Today recent moments / Insights → Activity History / Goals / Reports; C4/D7 evidence and D10.6.F | **Accepted evidence reused; correction/deletion projections remain tested** |
| J8 Manage optional Cycle care | Care → Cycle overview → consent/settings/details/history/records; D6 and existing Cycle privacy tests reused | **Runtime record, concealment, history and deletion states unverified; no owner consent/settings changed** |

## D10 closeout classifications

| Classification | D10 outcome |
|---|---|
| Approved and implemented | DD-01–DD-13; D10.6.A–G at the package boundaries above; canonical ownership and D0–D9 functionality preserved. |
| Verified | 927/927 host tests; clean analysis; maintained-source formatting and diff checks; debug and release-mode Together APK builds; representative installed root/secondary/editor/Settings hierarchy and tap/Back flows. |
| Implemented but unverified | Cycle runtime record/concealment/history/deletion sequence; manual TalkBack traversal; visual scan order and light/dark pixel-level integration. |
| Missing | No confirmed missing D10.6 implementation item. D10.7 integrated acceptance remains incomplete because required evidence above is unavailable. |
| Gated | Production persistence and normal notification delivery. SEC-008 and system-backup requirements retain mandatory status. |
| Deferred / explicitly excluded | Full Persian translation, holidays beyond approved Solar Hijri 1405 coverage, Planning eligibility, direct activity-linked scheduling, universal delete-all/retention policy, watch/widget/voice, sync and iOS. |
| Awaiting owner | Visual acceptance through an available FLAG_SECURE-safe view of the current installed app; no screenshot or security weakening was attempted. |
| Physical-device and release | Physical-device requirements and production release approval remain separately deferred/owner-reserved. The built release-mode APK uses existing development signing and was not distributed. |

## Preserved status

- D0–D9 remain accepted at the recorded boundaries. The D9 matrix and checkpoint are unchanged.
- Production persistence and normal notification delivery remain gated; this audit does not affect their status.
- SEC-008, system-backup, holiday licensing, physical-device and release requirements remain outstanding/deferred as recorded in their authoritative documents.
- D10.6.A–C include approved application changes using session/synthetic data only. The existing app was updated through the managed development session without clearing data; no owner setting, permission or security control changed. `FLAG_SECURE` remains enabled. Full screenshot-based visual acceptance is still unavailable.

## D10.6.I1 — Product capability inventory and owner feedback

| Criterion | Status | Evidence / limitation |
|---|---|---|
| I1-AC-001 Current-source capability coverage | **Pass, documentation/source review** | `product-capability-inventory.md` records CAP-001–CAP-048 across roots, secondary contexts, collections, editors/details, local/global actions, settings, sensitive Cycle and gated workflows. Routes were checked against app shell and feature source. |
| I1-AC-002 Required capability fields | **Pass, documentation review** | Each row states purpose, parent/entry points, surfaces/actions, related scenarios, canonical owner, status and discoverability/competing-entry notes. |
| I1-AC-003 Evidence reconciliation | **Pass, source and accepted-record review** | Current implementation facts are separated from accepted boundaries, owner reports and evidence gaps. Existing D0–D9 and D10 evidence is referenced, not reopened. |
| I1-AC-004 Owner feedback register UX-R01–UX-R20 | **Pass, documentation review** | Each owner observation has a stable ID, source evidence where available, classification and unresolved next decision. UX-R09/R11 ambiguities are called out rather than overstated. |
| I1-AC-005 Product organization questions and owner backlog | **Pass, documentation review** | Prioritized decisions cover all requested feature-group relationships and shared interaction policies; no architecture is selected. |
| I1-AC-006 Roadmap sequence and D11 status | **Pass, documentation review** | I1–I5, H2–H3, open D10.7 and proposed D11 are recorded. D11 is proposal-only and has no implementation authorization. |
| I1-AC-007 Bounded scope and preservation | **Pass, repository scope review** | Only documentation changed. D0–D9 and D10.6.A–G/H1 evidence, D10.7 open requirements and all security gates are preserved. I2/H2/D10.7/D11 were not started. |

**I1 result:** Owner-accepted at the documentation/source-reconciliation boundary. This did not accept a redesign, resolve visual judgment, change production gates or close D10.7.

## D10.6.I2 — Product ecosystem and information architecture concepts

| Criterion | Status | Evidence / limitation |
|---|---|---|
| I2-AC-001 Three architecture maps and navigation sketches | **Pass, documentation review** | `ecosystem-concepts.md` shows A/B/C root maps and four-/five-item floating dock plus FAB sketches, reserved content behavior and secondary contexts. Geometry is conceptual; no current screenshot or visual runtime claim is made. |
| I2-AC-002 All capability mappings and owner preservation | **Pass, documentation review** | CAP-001–CAP-048 are each mapped across A/B/C to primary/context destinations. Canonical domain owners are retained in each mapping. |
| I2-AC-003 Scenario-based comparison | **Pass, documentation review** | J1–J8 are walked through A/B/C with discovery, navigation, possible cost/confusion, return behavior and sensitive boundaries. No usability measurements or research claims are invented. |
| I2-AC-004 Requested feature placements | **Pass, documentation review** | Planning/Goals, Calendar/Occasions/Reminders/Availability, Care/Cycle, Your Space/libraries, Insights/history/reports and global/local settings have explicit alternatives and tradeoffs. |
| I2-AC-005 Care and Cycle alternatives | **Pass, documentation review** | Hub, tabbed and hybrid concepts include synthetic disabled/no-consent, enabled/empty, enabled/populated and concealed states. These are illustrative concepts and do not verify runtime states or change privacy behavior. |
| I2-AC-006 Established owner directions | **Pass, documentation review** | Global Gregorian/Jalali preference, consistent date presentation, no canonical date/recurrence/occurrence rewrite, conditional Agenda Today, global Cycle Settings access plus Care-local access and floating/reserved dock are normative constraints. I3/I4 remain future. |
| I2-AC-007 Prioritized decision board and recommendation | **Pass, documentation review** | The register recommends A + hybrid Care as a low-disruption refinement candidate and retains B/C/Care alternatives. No architecture is owner-selected. |
| I2-AC-008 Bounded scope and preservation | **Pass, repository scope review** | Documentation only. D0–D9 and D10.6.A–G/H1 evidence, gates and owner state are preserved. I3–I5, H2–H3, D10.7 and D11 implementation were not started. |

**I2 result:** The original comparison was complete as analysis. The owner later approved Concept C and the I2–I4 design contract in the current request; this approval supersedes the earlier unselected recommendation. No source or emulator state changed in I2. I5 is now active; H2–H3 and D10.7 remain pending; D11 remains proposal-only.

## I2–I4 owner approval and I5 activation update

The latest owner approval selects **Concept C: Today, Calendar, Plans, Care, Insights** and authorizes the exact I5.A–G implementation sequence. It selects Care Concept B with real peer tabs Overview/Care Kit/Activities, Plans/Goals true peer tabs, Calendar Schedule workspace, contextual creation with no global FAB, hierarchical Settings and the global Gregorian/Jalali behavior. The exact recessed UX-R10 period capsule contract is normative. This supersedes any previous I2 recommendation, DD-01–DD-13 rows or acceptance text that describes a four-root shell, global action menu, Care hub with pushed destinations, or old Calendar control design. Earlier accepted package evidence remains historical; I5 must regression-test all affected behavior.

| Criterion | Status | Evidence / limitation |
|---|---|---|
| I24-AC-001 Approved architecture and supersession | **Owner-approved; recorded** | Decision register, UX constitution and information-architecture target now name the five roots, removal of global FAB, true peer tabs, Schedule workspace and Settings hierarchy. Conflicting prior direction is marked superseded. |
| I24-AC-002 Package sequence | **Owner-approved; recorded** | I5.A–G tasks are explicitly tracked in dependency order. |
| I24-AC-003 Date and UX-R10 contracts | **Owner-approved; recorded** | Global preference applies to listed date surfaces without mutating canonical schedule data. Recessed capsule uses semantic app background token; light/dark visual and owner acceptance remain required in I5.G. |
| I24-AC-004 Preservation | **Pass at I5.C boundary** | D0–D9 and unaffected D10.6 evidence remain preserved; production gates, `FLAG_SECURE`, privacy and owner settings remain unchanged. I5.A–C evidence is recorded below. |

## I5 package status

| Package | Status | Acceptance boundary |
|---|---|---|
| I5.A Shell and shared foundations | **Implemented; focused and emulator verified** | Five roots/no global FAB, responsive dock, state/Back and contextual creation reachability. Focused shell/theme/responsive suites: 48 passed; analyzer clean. Runtime hierarchy and taps on emulator-5554 verified Plans root, return to Today and contextual Log an action open/cancel. |
| I5.B Plans and Care workspaces | **Implemented; focused and emulator verified** | True Plans/Goals tabs, Care Overview/Care Kit/Activities tabs with their canonical collections, and Settings access to the Cycle-owned settings page. Focused suite: 181 passed; analysis clean. Emulator taps verified empty Goals, Care Overview, Care Kit and Activities, then Your Space → Settings → Cycle settings. No owner preference was changed. |
| I5.C Calendar/Schedule/Availability | **Implemented; focused and emulator verified** | Schedule workspace, Availability and shared Calendar settings access, selected-date occasion creation, Agenda spacing/Today behavior and recessed capsule are verified. UX-R10 dedicated light/dark comparison and owner visual acceptance remain required in I5.G. |
| I5.D Your Space/Settings | **Complete at focused/runtime boundary** | Grouped Your Space plus a compact Settings index and focused Appearance, Cycle, Privacy & security, Notifications, Calendar, Data management and About Together pages. 53 focused tests passed; analyzer clean. Emulator taps verified Your Space → Settings → Calendar and Android Back; existing Jalali selection was preserved. |
| I5.E Global date integration | **Complete at focused/runtime boundary** | Existing global preference now drives user-facing dates, Jalali date entry, Cycle, Agenda and Insights periods. 244 affected-feature tests passed; analyzer and formatting checks clean. Emulator-5554 confirmed Jalali Calendar, Today, and Insights projections without changing stored preference or data. Canonical dates remain unchanged. |
| I5.F App-wide refinement/Insights | **Complete at focused/runtime boundary** | See I5.F evidence and UX-R01–UX-R20 traceability below. UX-R20 remains proposal-only; dedicated UX-R10 visual comparison and owner acceptance remain in I5.G. |
| I5.G Integrated verification/owner review | **Implementation checks pass; new correction runtime and owner visual review pending** | Latest correction pass: full suite **959 passed, 0 failed**, clean analysis, formatting and diff checks; debug build succeeded. Managed hot reload succeeded with no Dart runtime errors. Actual tap verification of this follow-up is **blocked** because CUA exposed no app window and Flutter driver extension is disabled. D10.7 remains open for Cycle runtime states, TalkBack and owner visual acceptance. |

I5 is not accepted until all package evidence exists. D10.7 remains open for its existing Cycle runtime, TalkBack and final visual acceptance. H2–H3 remains pending. D11 Reports and Reflection is proposal-only.

### D10.6.I5.F — Application-wide refinement and Insights

**Status:** Complete at the focused host-test and safe installed-runtime boundary. No new repository, product capability, security policy or owner preference was introduced.

The shared grouped-list divider now uses the existing theme border token at a reduced alpha, with light/dark component assertions. Today’s Plans icon follows the dark theme foreground on its dark tinted surface. Today’s Agenda destination action now pairs its existing clear label with a directional affordance; the installed route and Back behavior were exercised. Privacy & security disclosures were shortened while retaining session-only, production gate, mandatory protection, Android authentication and encrypted-storage truth. Insights retains the existing shared month/period navigator; a regression test proves its selected period changes and restores the consistency-calendar date range. No redundant navigator or Reports-specific behavior was added.

**Focused verification:** grouped-list, Today demo/integrity, Insights and app-shell suites passed **64 tests, 0 failures**. `flutter analyze` and maintained-source formatting are pending I5.G. The managed Flutter session hot reloaded, then hot restarted because the already-open Settings route held stale copy. Emulator-5554 hierarchy confirmed the concise disclosures; Today → View agenda → Android Back and Insights previous/next period were tapped. Insights moved from Dey 1405 to Azar 1405 and back. The root dock was restored; `dev.together.together` remained installed, Jalali stayed selected, and no preference, permission, lock value or record was changed. `FLAG_SECURE` remained enabled; no pixel or screenshot acceptance is claimed.

#### UX feedback traceability at I5.F

| Feedback | I5 disposition and evidence |
|---|---|
| UX-R01 | Five-root floating overlay, no global FAB, scroll-through layout and final-item clearance implemented. Host tests cover actual scroll-to-end geometry at 320/360/393/430/600 dp and 1×/2×; emulator hierarchy plus a Care scroll-to-end confirmed content clears the capsule. Installed pixels and owner visual judgment remain pending. |
| UX-R02 | Settings → Calendar owns the existing global date preference; I5.E verifies restore and cross-feature projection. |
| UX-R03 | Settings and neutral surfaces use theme-derived icon foregrounds; dark-theme grouped/action/overlay tests pass. Installed dark-mode pixel review remains pending with the owner. |
| UX-R04 | Ordinary grouped navigation rows are divider-free with shared row spacing; explicit dividers remain available for meaningful data layouts. Light/dark component tests pass. |
| UX-R05 | Settings supporting copy is concise while session-only persistence, production security gate, mandatory concealment/screen protection, Android authentication and encrypted-storage truth remain explicit; focused shell and installed hierarchy checks confirm the disclosures. |
| UX-R06 | Prominent Occasions/Reminders chips are removed from Calendar; the filled Schedule action opens the dedicated Schedule workspace. Runtime verified; canonical Occasions/Reminder routes remain reachable. |
| UX-R07 | Care uses true Overview/Care Kit/Activities tabs and exposes the optional Cycle entry; global Settings links to the same Cycle-owned settings workflow. Cycle sensitive-state runtime acceptance remains in D10.7. |
| UX-R08 | Insights and listed date surfaces use the global calendar scope from I5.E; Jalali period/range behavior is tested and observed. |
| UX-R09 | Existing Insights period navigator drives the consistency calendar; selected-period navigation/return and readable period labels are regression-tested, with prior runtime evidence retained. No duplicate control or Monthly Reports redesign. |
| UX-R10 | Owner accepted the installed recessed capsule. Shared component and light/dark host behavior remain accepted in I5.C; the source-derived comparison in `docs/design/evidence/d10i5-uxr10/` remains supporting evidence. This does not accept the other I5 correction surfaces. |
| UX-R11 | Agenda spacing and conditional Today control were implemented/tested in I5.C; selected-date behavior is retained. |
| UX-R12 | Shared neutral icon rendering uses semantic light/dark foregrounds across grouped rows, dock and actions; fixed pastel semantic surfaces retain their tested high-contrast ink. App-wide installed pixel review remains pending. |
| UX-R13 | Global action menu remains removed; contextual creation paths preserve Log action, reminder, plan, memory, message, idea and occasion creation under their canonical owners. Focused shell/feature tests pass. |
| UX-R14 | Today’s Agenda action has label plus directional icon; host tap test and installed route/Back verify reachability. |
| UX-R15 | Meaningful readiness/progress counts remain; decorative zero badges are removed. Tests and live empty Plan/Goal/Care states show no fabricated collection totals. |
| UX-R16 | Calendar uses “All events”; Today and comparable section actions have explicit destination labels and arrow affordance through the shared minimal action. Host tap/runtime route evidence is retained. |
| UX-R17 | Care Concept B is implemented as true Overview/Care Kit/Activities tabs with actual content and shared rounded component. Owner visual acceptance and D10.7 Cycle states remain open. |
| UX-R18 | Personal Goal management is in the Plans workspace; action-derived aggregate progress remains in Insights. I5.B and existing goal/Insights tests are reused. |
| UX-R19 | CAP-001–CAP-048 and J1–J8 map to the approved five-root architecture and contextual entry points; canonical owners remain unchanged. |
| UX-R20 | Proposed D11 Reports and Reflection only; no implementation or Reports redesign. |

**I5.F limitation:** Host tests, source inspection and accessibility hierarchy do not replace the required safe visual comparison and owner acceptance in I5.G. D10.7 Cycle runtime, full manual TalkBack and previously outstanding visual acceptance remain open as separately recorded. I5.G is active.

### D10.6.I5.G — Final corrections and visual polish — 2026-12-25

**Scope and boundary:** This package closes the owner-authorized card/action, About her, goal-boundary, keyboard, and semantic hierarchy corrections. It does not redesign the accepted floating dock, Calendar recessed capsule, sticky Care/Planning headers, segmented workspaces or minimal section actions. The normal Together app, owner preferences/data/permissions and `FLAG_SECURE` remain intact; production persistence and normal notification delivery remain gated. D10.7 is still open. Delete confirmation consolidation and the approved unified dirty-editor discard wording remain deferred to H2–H3.

**Implementation:** Globally empty creation-enabled collections use the comfortable Together primary action within the empty state. The shared `TogetherResponsiveEmptyAction` measures the label and icon at the active text scale; it remains intrinsic-width when it fits and fills the card content width only when necessary. Care Kit, Care Activities, Plans, Goals, recorded-action activity selection and Occasions use the shared treatment. About her retains its accepted one-action empty/populated pattern. Insights now omits goal setup prompts, shows aggregate active-target progress only when goals exist, and keeps individual goal management in Planning → Goals. The Insights period heading shares a row with its navigator when the measured title, 12 dp gap and 144 dp navigator slot fit; otherwise it stacks without overlap and preserves the recessed navigator and date behavior.

Occasion and both general and occasion-linked reminder editors now share `TogetherModalScrollContent`, which constrains long forms to the available viewport and applies the keyboard inset once. The general reminder's previous subtract-insets layout was removed. Occasion and general reminder validation remains in the open form and announces the missing name; explicit Cancel is reachable alongside Save. Occasion autofocus is retained. The wrapper respects reduced-motion preference for its inset transition. The shared body-small style now uses the established supporting-text role rather than inheriting the primary foreground uniformly.

**Owner review disposition:**

| Review item | Disposition and evidence |
|---|---|
| Card width, gutters and internal rhythm | Existing shared page gutters and parent-width cards retained; this correction removes local nested editor inset arithmetic. Host responsive suite and current source cover approved widths. A safe installed pixel comparison is unavailable under `FLAG_SECURE`; owner visual review remains pending. |
| Empty-state creation sizing | Replaced the compact header treatment with the shared comfortable primary button in applicable globally empty collections. Focused feature and shell tests pass. |
| About her all subpages | Shared collection logic applies the single empty CTA/populated header action pattern across categories; search-filtered empty is preserved. Shell regression checks empty and populated states. |
| Personal Goals ownership | Insights contains aggregate progress and `View goals`; creation/management remains under Plans → Goals. App-shell regression verifies the route label and absence of an Insights `Create goal` action. |
| Occasion keyboard obstruction | Actual installed-app keyboard interaction verified: focused name field, validation, Save and Cancel stay above IME; keyboard Back hides IME, Cancel closes the sheet, and editor reopens. Existing owner occasion record was left untouched. |
| General Reminder keyboard obstruction | Actual installed-app keyboard interaction verified: Save and Cancel remain above IME; blank Save presents validation, typing retains the open keyboard, Android Back dismisses keyboard, Cancel returns to Reminders and reopen works. Synthetic text was not saved. |
| Shared modal equivalence | OccasionReminder editor now uses the same scroll/inset wrapper and exposes Cancel; host layout coverage includes a fake IME inset. No product-wide modal consolidation was performed. |
| Text hierarchy | `bodySmall` centrally resolves to Together's secondary semantic foreground; existing base palette and theme roles are unchanged. Analysis and theme regression tests pass. |
| Other icons, contrast and full-screen visual polish | Existing theme-aware shared icon mechanism and accepted semantic accents are retained. Current evidence does not establish installed pixel contrast for every screen/theme; owner review remains required. |
| Destructive confirmation consistency | **Deferred to H2–H3**, together with `Discard changes?` consolidation. Existing destructive safeguards were not removed or weakened. |

**Verification:** Full `rtk flutter test` passed **958 tests, zero failures** after the final source changes. `rtk flutter analyze` reported no issues. `dart format --output=none --set-exit-if-changed .` passed (272 Dart files, zero changed); `git diff --check` passed. Focused feature, app-shell and occasion tests passed before the final full-suite run. On emulator-5554, package `dev.together.together` remained installed and the managed Flutter session was used. Real Android IME bounds and control bounds were inspected while the keyboard was visible for Occasion and general Reminder editors. Validation, keyboard dismissal, Cancel, close and reopen were tapped. No record was committed, owner data or preferences were altered, and `FLAG_SECURE` stayed enabled. This is runtime interaction evidence, not installed-app pixel evidence.

This follow-up adds measured host-widget geometry regressions: page/card boundaries and action alignment in embedded Care and Planning, intrinsic versus full-width empty actions at 393 dp/1x and 320 dp/2x, and actual Insights title/navigator rectangle placement across 320, 360, 393, 430 and 600 dp at 1x/1.5x/2x in light and dark themes. The final changed-area run passed 197 tests, and the complete current suite passed **959 tests, 0 failures** (one additional geometry test beyond the prior 958 run).

**Test-count reconciliation:** The earlier D10 record reported 1,063, while the complete suite on the initial `dbfd8db` checkout reported 958. The difference is exactly **105**, and this repository currently has 105 `*_test.dart` files. The most plausible explanation is a counting convention that included one file/suite event per test file in addition to individual test cases; the present Flutter reporter's `+959` total counts test cases. This is not proven because no raw 1,063 output or command/run manifest was retained. Comparing `dbfd8db` to this correction shows five modified test files and no deleted test files, so test removals do not explain the gap. The follow-up adds one geometry test, yielding 959 verified current test cases. Treat 1,063 as an unreconciled historical report, with a likely counting-convention difference rather than a verified baseline.

**Runtime boundary:** Managed Flutter hot reload succeeded and the DTD runtime-error query returned no errors. The computer-use inventory returned no accessible apps/windows; DTD `flutter_driver_command get_health` returned “The flutter driver extension is not enabled.” Therefore no actual UI tap/installed visual check of the newly corrected card/action/Insights geometry was possible in this session. Runtime acceptance for these specific corrections is **BLOCKED**, not accepted. This does not undo the previous keyboard editor runtime evidence. Existing installation and preferences were not changed. Owner visual review is still separately required because `FLAG_SECURE` remains enabled.

**Limitations and acceptance:** `FLAG_SECURE` prevents safe installed-app screenshots, so cross-screen pixel appearance and owner visual acceptance remain pending. Host geometry/layout assertions are supporting evidence, not installed pixel acceptance. No screenshot bypass was used. The managed app session remains available for owner review.

**I5.G result:** The bounded implementation and verification are complete. **Owner visual acceptance is pending.** H2–H3, D10.7 integrated Cycle/TalkBack acceptance, D11 and production activation were not started.

### I5.B implementation evidence — 2026-12-24

Plans and Goals now share a true in-place two-tab Planning workspace. Each tab retains its collection state; Plan details, editing and Personal Goal lifecycle remain with their existing owners. Care now uses true in-place Overview/Care kit/Activities tabs. Care Kit and the single canonical Activity Library show their real collection UI inside their tabs, while details and editors continue through existing focused flows. Settings now links directly to the same CycleSettingsPage and CycleDataCommands used by Care; local Care entry remains available. Cycle consent, concealment, retention and deletion logic were not changed.

Focused verification: Planning, Care Overview, Care Kit, Activity Library, Cycle settings and app-shell suites passed **181 tests, 0 failures**; `flutter analyze` reported no issues. Emulator-5554 actual taps verified Plans → Goals and the empty-goal state, Care Overview/Care Kit/Activities content, Your Space → Settings → Cycle settings, and Back to Settings. The initial hot reload retained stale State fields and raised a LateInitializationError; a managed hot restart initialized the new tab controller. Existing `dev.together.together` remained installed, and no preference, permission, persistent record or security control was changed. Cycle state semantics are host-test-backed; live consent/record/delete state review remains unverified under the existing D10.7 boundary. `FLAG_SECURE` remained enabled; no screenshot or pixel claim is made.

I5.B is complete at the focused/runtime navigation and collection boundary. I5.C is active.

### I5.C implementation evidence — 2026-12-24

Calendar now has a responsive title/Schedule header action and no prominent Calendar-header shortcuts for Occasions or Reminders. The focused Schedule workspace groups Occasions and the canonical unified Reminders index under Scheduled moments, then Availability and Calendar sources under Time management. A selected date is carried into Add an occasion and becomes the editor's initial date. Schedule routes use the existing canonical owners; source settings reuse the Calendar page's existing settings/source flow. Calendar period controls and compatible date-picker controls now share `TogetherPeriodNavigator`; its capsule fill is exactly `Theme.scaffoldBackgroundColor`, with a subtle theme-aware divider and 48 dp independent arrow targets. Agenda cells have a 4 dp gutter and its Today control appears only off the current date.

Focused verification passed **125 tests, zero failures** across Agenda, app shell, Calendar period/source controls, Cycle calendar history, theme overlays and date/time controls. `flutter analyze` is clean. Tests cover Schedule open/Reminders/back, Availability and source settings, selected-date occasion editor context, shared light/dark capsule semantics, period callbacks, date-picker behavior and Agenda spacing/Today visibility. Existing emulator-5554 actual taps and accessibility hierarchy verified Calendar → Schedule, Schedule → Availability and Android Back, plus Schedule → Calendar settings; the Calendar root and five-slot dock were restored. The device remained `dev.together.together`; the managed Flutter session was restarted after stale hot-reload constructor errors and the route then rendered correctly. The existing Jalali preference was observed and left unchanged; no owner permission or persistent record was changed. `FLAG_SECURE` remained enabled; no screenshot/pixel evidence is claimed.

**UX-R10:** functionally implemented and host-test verified in light and dark themes. Dedicated visual comparison material and owner visual acceptance remain pending for I5.G; this is not pixel or visual acceptance. No production persistence or notification behavior changed. I5.C and I5.D are complete at the focused/runtime route boundary; I5.E is active next.

### I5.A implementation evidence — 2026-12-24

The root shell now has five destinations (Today, Calendar, Plans, Care, Insights), a transparent five-slot navigation control, no global FAB or action sheet, and root-owned Planning navigation. Existing root stacks are retained across destination selection; secondary navigators continue to hide the dock and Android Back returns to Today from another root. Today exposes Log an action beside its recorded-moments content; general reminder, plan, and remembered-detail creation remain in their owning Calendar, Plans, and Your Space workflows. No domain repository or command owner changed.

Focused verification: `flutter test test/shell/app_shell_test.dart test/shell/accessibility_test.dart test/shell/responsive_test.dart test/app/theme_overlay_test.dart` — **48 passed**; `flutter analyze` — **clean**; `git diff --check` — **clean**. The managed `scripts/flutter-dev` session rebuilt/installed debug in place. Its initial hot reload used stale pre-reload class state and logged transient constructor/map errors; hot restart cleared them. Emulator-5554 accessibility hierarchy and actual taps verified five labelled destinations, Plans content, Today restoration, and Log an action open/cancel. No records, preferences, permissions, installation or security settings were reset or changed. `FLAG_SECURE` was not disabled; no screenshot/pixel claim is made. I5.A is accepted at this focused/runtime boundary. I5.B is accepted at the focused/runtime boundary; I5.C is active.

### I5.D implementation evidence — 2026-12-24

Your Space uses the approved About her, Your library, Quick access and Application group labels. Settings is a compact grouped navigation index with focused pages for Appearance, Cycle settings, Privacy & security, Notifications, Calendar, Data management and About Together. Calendar controls call back into CalendarPage's existing preference/source owners; Cycle opens the existing Care-owned configuration surface. The pages preserve existing lock controls, Android permission workflow, session-only and production-gate disclosures, mandatory protection status, and data/backup availability disclosures.

Focused shell, application state, theme-overlay, grouped-list and Jalali Calendar suites passed 53 tests, 0 failures. Flutter analysis passed clean. On the existing emulator, actual taps verified Today → Your Space → Settings, the grouped Settings index, Calendar settings (Gregorian/Jalali and device calendar access), and Android Back restored Settings. The existing Jalali selection and installed package were preserved. No lock, permissions or other owner settings were changed; FLAG_SECURE remains enabled. No screenshot is claimed. I5.D is complete at its focused/runtime route boundary; I5.E is active.

### I5.E implementation evidence — 2026-12-24

The existing `together.calendar.dateSystem` key is restored before the application shell opens and exposed through one app-scoped display context. Settings → Calendar and Calendar Month/Year use the same provider; changes project into Today, Agenda, calendar/date controls, Occasions, both reminder types, Availability, Planning dates, Cycle, inventory expiry, personal records, Activity History, Goals, Insights and Reports. Selected-calendar date pickers preserve canonical Gregorian civil values. Month/year and Insights month/quarter/year boundaries use the selected calendar; week boundaries retain their existing Monday rule. The Cycle grid uses the selected calendar's day numbers/months. A shared period shortcut is invisible and out of focus/semantics on the current period and becomes actionable when navigating away.

Verification: **244 focused tests passed, zero failed** across global preference/picker, Jalali arithmetic, Calendar Month/Year, Agenda, Cycle, Insights/reports, actions, Planning, reminders, Care inventory/preferences and Availability. `flutter analyze` is clean; 43 maintained changed Dart files pass `dart format --output=none --set-exit-if-changed`; `git diff --check` passes. The emulator's pre-existing Jalali preference was preserved. After a managed hot restart, filtered accessibility hierarchy checks showed Calendar `1405`, Today `3 Dey 1405`, and Insights `1–30 Dey 1405`. No owner preference, record, permission, installation or security control changed; no screenshot was captured and `FLAG_SECURE` remains enabled. Date projection changes do not write canonical records or invoke reminder scheduling. Existing calendar/recurrence/notification evidence was reused.


### D10.6.I5.G — current-date synchronization and shared selection refinement (latest verification, 2026-12-25)

| Criterion | Result | Evidence |
|---|---|---|
| Schedule contains one Occasions destination and retains selected-date context | **Pass (host)** | `schedule_page_test.dart` verifies the exact four destination set, one Occasions route and selected date callback. |
| Today, Calendar and Agenda use a consistent local current day and preserve intentional history | **Pass (host)** | Injected-clock tests cover 3→4 Dey 1405 at Dec 24→25, Today selection, resume, date-system periods and historical Agenda return. Calendar and Agenda use active-calendar period values. |
| Shared selection motion and semantic iconography | **Pass (host)** | Centralized Lucide identifier tests; equal dock slots; 300 ms travel, intermediate/completed and interrupted selection states, reduced-motion, accessible selection and responsive widths. |
| Today reminder and card semantics | **Pass (host)** | Synthetic suggestion tests verify cream tonal card, aligned semantic icon/title, explanatory action, quiet dismissal and date-aware wording without invented records. |
| Responsive, theme and accessibility constraints | **Pass (host)** | Changed widget suite includes 320/360/393/430/600 dp, 2× text, light/dark, no-overflow and target/selection checks. Updated synthetic host light/dark component goldens are not installed-app pixel evidence. |
| Full host regression | **Pass** | Full `flutter test`: **977 passed, zero failed**. |
| Analysis, formatting and diff | **Pass** | `flutter analyze` clean; maintained-source `dart format --output=none --set-exit-if-changed lib test`: **265 files, no changes**; `git diff --check` clean. |
| Normal Together debug APK | **Pass** | `flutter build apk --debug --flavor together` built `build/app/outputs/flutter-apk/app-together-debug.apk`. Gradle emitted the existing Kotlin Gradle Plugin migration warning; build succeeded. |
| Current-source installed-app interaction | **Blocked** | The managed session is running and retained. Hot reload rejected class field changes in shared const widget types; hot restart could discard unsaved session-only state. No install or restart was done. Safe UI taps performed during this session were on the pre-change installed build and are not evidence for the new selection/date behavior. |
| Owner visual acceptance | **Pending** | No screenshot bypass was used; `FLAG_SECURE` remains enabled. Synthetic host renders are supporting evidence only. Owner review of the current installed package is still required. |

The managed emulator, app package and owner data/preferences/permissions were preserved. Production persistence and normal notification delivery remain gated. The owner-accepted H3 modal visuals and UX-R10 recessed Calendar capsule remain separately accepted and unchanged. D10.7 remains open for integrated acceptance, outstanding Cycle runtime states, TalkBack and owner visual review. H2–H3, D11 and production activation were not reopened.

## D10.6.I5.G4 — Pixel geometry and rendering corrections — 2026-12-26

| Criterion | Result | Evidence |
|---|---|---|
| Full-slot dock stadium, uniform endpoint curvature and centered icon/label groups | **Implemented; focused host verified** | Actual shell widget tests measure all five indicator bounds and radius, icon slot centers and stable label baselines at compact and comfortable widths. |
| Exact Calendar visible-row body distribution, no phantom week, centered empty Year labels, shared card geometry | **Implemented; focused host verified** | Actual Calendar feature tests cover Gregorian/Jalali five/six week grids, body/row bounds and Year empty/populated content. |
| Calendar filter group centering and responsive equal pills | **Implemented; focused host verified** | Actual filter widget assertions measure dot+label group center, equal widths and target geometry, and exercise every category. |
| Today short-month badge and accessible full date | **Implemented; focused host verified** | Actual Today route tests verify Gregorian `DEC`, Jalali `DEY`, one line and full date semantics. |
| 393 dp synthetic boards in light/dark with dock positions, Calendar systems/row counts, year states and six filters | **Generated and host-inspected** | `apps/mobile/test/design_system/goldens/g4_*.png`. Host test font has block glyphs; boards support geometry and color review but are not installed typography/pixel evidence. |
| Full regression, analysis, formatting and debug build | **Pass** | Full `flutter test`: **1,018 passed / 0 failed**; `flutter analyze`: no issues; maintained-source `dart format --output=none --set-exit-if-changed lib test`: **271 files / 0 changed**; `git diff --check`: clean; normal `flutter build apk --debug --flavor together`: success. Existing Kotlin Gradle Plugin migration and SDK XML-version warnings appeared; the build completed. |
| Managed current-source installed interaction | **Pass (interaction only)** | Authorized hot restart completed. On the 1080×2400 emulator, safe ADB taps selected Plans, Care, Insights, Calendar and Today; Calendar Month and Year both rendered, and Year exposed 12 month tiles across three columns/four rows. Package path and READ_CALENDAR/POST_NOTIFICATIONS grants were unchanged. Last-100-line log review found no Flutter exception/fatal/unhandled entry; one existing HWUI EGL format warning appeared. No screenshots were captured and in-flight pixel motion was not inspected. |
| Owner visual acceptance | **Pending** | Separate owner review; `FLAG_SECURE` remains enabled. |

D10.7 remains open. Production persistence and normal notification delivery remain gated. No H2–H3, D11 or production activation work is included.

**G4 completion:** the targeted source and regression work is complete at the automated and safe runtime-interaction boundary. Synthetic host comparison boards in `apps/mobile/test/design_system/goldens/g4_*.png` were visually inspected in both themes. Their fallback glyphs appear as blocks, so they establish geometry/surface/color placement only and cannot establish Android typography or pixel fidelity. The shared I5 light board was also intentionally regenerated after inspecting its failed render and confirming that its only difference was the newly approved full-slot, uniformly rounded selection shape. Owner visual acceptance remains pending; do not close D10.7.


## D10.6.I5 — Today Dashboard and Typography Foundation (active)

| Criterion | Status | Evidence / limitation |
|---|---|---|
| DM Sans local primary font and real weights | **Implemented, focused test pass** | The Flutter font manifest registers DM Sans 400/500/600/700; all four local TTFs load. Pinned upstream source, full OFL license, generated-instance method and hashes are in `docs/design/font-provenance.md`. |
| Persian/Arabic fallback and mixed-script support | **Implemented, focused host-render pass** | Vazirmatn is locally bundled and registered at the same weights. Font cmap review and Flutter host fixtures include Persian, Arabic-script digits and mixed Latin/Persian strings in RTL/LTR; widths 320/360/393/430/600 dp and 1×/2× are covered. This is not a full language-translation acceptance. |
| Semantic typography roles | **Implemented** | `TogetherTypography` centralizes display, page, section, card, record, body, supporting, metadata and action roles; TogetherTheme applies them with DM Sans primary and Vazirmatn fallback. |
| Today schedule records | **Implemented, focused host test pass** | All-day and timed synthetic records use time-led cards; actual time range, order, existing explicit demo completion, and no-implicit-Recorded-Action behavior are covered. |
| Looking ahead | **Implemented, focused host test pass** | Today uses the existing CalendarEventCard and active-calendar short-month formatting; an actual rendered card tap is asserted to route to Calendar. Existing inclusion/query projection is unchanged. |
| Little moments journal | **Implemented, focused host test pass** | Canonical recent actions remain capped/ordered by the existing preview; groups are keyed by original local dates, actions on the same day share a group, and date-group connector sizing follows content. Empty/unavailable behavior remains. |
| Dock pressed state | **Implemented, focused host test pass** | A held/cancelled Calendar press uses StadiumBorder clipping and the semantic subtle overlay, leaves Today selected, and a completed tap invokes navigation/travel. Existing animation tests remain. |
| Full regression/analyzer/format/build | **Pending** | Run current-source full suite, Flutter analysis, maintained-source formatting, `git diff --check` and normal debug APK before completion. |
| Installed-app runtime | **Pending** | Load this revision through the authorized managed Flutter session and verify Today agenda/Looking ahead/journal plus dock press/tap without changing owner data/settings/perms. `FLAG_SECURE` blocks safe pixel capture; do not claim installed-app pixels from host fixtures. |
| Owner visual acceptance | **Pending** | Owner review is required after implementation; automated and runtime evidence do not close this boundary. D10.7 remains open. |

## D10.6.I5 — Planning, Occasions, Calendar Detail and Reminder Refinement — 2026-12-26

| Criterion | Result | Evidence |
|---|---|---|
| Calendar details use the approved short record sheet with full localized date/range, actual time/all-day data, category, source and supported notes | **Pass (host/runtime)** | `CalendarEventDetails` presents title/neutral close, category dot and label, one grouped full-date/time surface, then source/notes. Actual installed Calendar date/event navigation showed the detail sheet with the event title, category, full date/all-day state and Together source. External events remain read-only. |
| Device all-day events display their final included civil date correctly | **Pass (host)** | `DeviceCalendarEvent.inclusiveEndDate` accounts for the exclusive Android Calendar Provider all-day end. One-day all-day events omit a duplicate same-date range; multi-day tests use the last included date. Focused bridge tests cover one-day, multi-day and timed cross-day cases. |
| Empty Plans and Goals share a text-only selector and empty-card structure | **Pass (host)** | Planning's peer selector has text-only Plans/Goals labels. Both use `TogetherEmptyState` and a comfortable responsive creation action; the duplicate empty Plans heading is removed; Plans/Goals use notebook-pen/flag card meaning. Focused Planning tests measure selector-to-card spacing and empty action geometry. |
| Occasion list uses a date-led record card and does not invent recurrence | **Pass (host/runtime)** | Occasion cards use the shared active-calendar compact date tile and contextual menu, with actual stored-year/source information only. Runtime hierarchy showed the complete date and stored year for existing synthetic occasions; the model has no recurrence field, so none is inferred. |
| Effective reminder delivery status is conditional and truthful | **Pass (host/runtime)** | Compact notice requires both the existing internal gate and Android permission for delivery availability; runtime showed Android permission granted while delivery remains gated, with no misleading permission-fix action. Host tests cover denied permission with an open gate, denied permission with the closed gate, and notice removal when delivery is available. Production delivery remains gated. |
| Message Reminder ownership and filtered empty states are preserved | **Pass (host/runtime)** | All omits a redundant empty Message section; Messages retains its empty state and canonical Message Treasury route. Runtime selected Messages and saw the canonical Treasury action. Existing message-owner route/content privacy tests remain. |
| Upcoming reminder groups are deterministic and disclose exact additional occurrences | **Pass (host/runtime)** | Existing pending/scheduled projection is grouped by definition ID, target date/time and logical identity. Runtime showed one occasion group and a weekly group with `4 more occurrences`; Messages filtering did not mutate records. Host tests cover repeated titles with distinct IDs, cross-year dates, per-card expansion and deterministic ordering. No occurrence or notification is generated by disclosure. |
| Synthetic current-widget light/dark fixtures | **Pass (host visual inspection)** | `apps/mobile/test/design_system/i5_planning_reminder_gallery_test.dart` renders actual Calendar detail, reminder-definition and expanded upcoming widgets. The `i5_*` light/dark goldens were visually inspected. Updated Today and Reminders reference captures were inspected before replacing stale goldens. Host renders are not installed-app pixel evidence. |
| Full suite, analysis, maintained-source formatting, diff and debug build | **Pass** | Full `flutter test`: **1,056 passed / 0 failed**. `flutter analyze`: no issues. `dart format --output=none --set-exit-if-changed apps/mobile/lib apps/mobile/test`: **277 files / 0 changed**. `git diff --check`: clean. Normal `flutter build apk --debug --flavor together` succeeded; pinned SQLCipher source signatures/manifest were verified before reusing matching generated libraries. Non-blocking Kotlin Gradle Plugin migration warning was emitted. |
| Current-source installed-app interaction | **Pass (interaction/hierarchy only)** | Managed hot reload succeeded (`73 of 1,759 libraries`, 1.357 s). Safe Android taps traversed Calendar → Schedule → Reminders, selected Messages, returned to Schedule → Occasions, then opened an existing Calendar event detail. The app package remained installed; no record, preference or permission was changed. `FLAG_SECURE` stayed enabled; no screenshot or installed pixel claim is made. |
| Owner visual acceptance | **Pending** | Host goldens and runtime hierarchy/taps are not owner visual approval. D10.7 remains open for its existing Cycle runtime, TalkBack and integrated owner visual requirements. |

**Boundary:** this is one scoped D10.6.I5 refinement package. It does not activate production persistence or notification delivery, reopen modal consolidation, start D11, or close D10.7.

## D10 integrated UI/UX refinement — 2026-12-26

| Criterion | Result | Evidence / boundary |
|---|---|---|
| Shared date and time entry points | **Implemented; host verified** | `rg` inventory finds date selection through `showTogetherDatePicker` only, and time selection through `showTogetherTimePicker`. Today remains visible in date sheets, updates only the draft and respects bounds; exact time precision survives selection-mode changes. Focused `date_time_controls_test.dart` passes. |
| Public holidays | **Implemented; host verified** | Existing periods are projected against local civil dates, elapsed periods disappear, ongoing ranges show only remaining dates, start-month grouping avoids duplication, distinct names remain individual rows, and unsupported coverage is distinguished from no remaining periods. Source dataset is not mutated. Availability host suite and actual-widget synthetic light/dark gallery pass. |
| Availability schedules/editor | **Implemented; host verified** | Self and partner cards share hierarchy; adjustment entries navigate to existing managers. The keyboard-safe shared editor preserves explicit timezone ownership, consent wording, day selections and schedule validation. Focused Availability suite passes. |
| Action history | **Implemented; host verified** | The list groups effective latest versions by persisted original local date. Detail groups date/time/timezone, and correction history is an expandable version-count section. Existing correction/delete safeguards remain. Focused recorded-action tests pass. |
| Planning and Goals | **Implemented; host verified** | Plans and Goals stay peer tabs and canonical management home. Empty states share structure; Plan list avoids duplicate titles; plan details group special destinations while preserving task/transition routes; goal details use actual progress and existing lifecycle commands. Planning, milestone, task and goal suites pass. |
| Calendar settings ownership | **Implemented; host verified** | Settings remains the only standalone Calendar-settings entry. Schedule keeps Occasions, Reminders and Availability; contextual device-source access and read-only semantics remain. Schedule and shell tests pass. |
| Full regression and build | **Pass** | Full `flutter test --no-pub`: **1,057 passed / 0 failed**. `flutter analyze --no-pub`: no issues. Maintained-source format verification: **277 files / 0 changes**. `git diff --check`: clean. `flutter build apk --debug --flavor together`: success. |
| Managed current-source runtime | **Loaded; route acceptance pending** | Managed hot reload produced a changed-constructor `NoSuchMethodError`; authorized hot restart completed in **1.232 s**. `dev.together.together` remains installed and `dumpsys window` reports `SECURE`. This batch did not establish actual route-by-route interaction or pixel verification. Android's current hierarchy exposes no Flutter child text and no screenshot was taken. |
| Owner visual / integrated acceptance | **Pending** | Host regression and restart are not owner visual approval or runtime flow evidence. D10.7 remains open for integrated navigation, Cycle runtime states, TalkBack and owner visual review. |

Owner data, persistent preferences, permissions, installation and production gates were preserved. `FLAG_SECURE` was not changed. Production persistence and normal notification delivery remain gated; D11 was not started.

## D10 residual correction pass — 2026-12-27 (in progress)

| Criterion | Status | Evidence / remaining work |
|---|---|---|
| Actual route discrepancy investigation | **In progress** | Traced goal/correction primary actions to `TogetherButton` callers and changed black raw `FilledButton` overrides; traced current date/time and availability components. Simple-plan `pageMode` already uses a bottom-anchored page scaffold; special categories were still oversized and are being compacted. Inspiration management is still embedded in a detail-page section reached by a scroll anchor, so a separate destination has not yet been established and duplicate-entry acceptance remains open. |
| Offline fuzzy timezone search | **Implemented; focused test pending** | New generated 34,313-row local index uses GeoNames `cities15000.zip`, `countryInfo.txt`, `admin1CodesASCII.txt` and pinned TZDB 2026f, validates 600 IDs/aliases and reports zero unsupported mappings. Compressed asset: 2,621,988 bytes, SHA-256 `6d411a8c01cfa676057883f43dbd9daca72bd2847a3dedca83968ef6861b25db`. Persian Tehran, typo and IANA identifier searches pass index-level assertions; current actual-field selection test is being debugged. A complete language-tagged GeoNames alternate-name archive download was reset; country-language alias completeness remains limited and disclosed. |
| R01/R02 shared picker | **Implemented; targeted rerun** | Conditional Today source behavior is preserved and existing date tests cover visibility/draft-only use. Exact hour is padded visually. Wheel updates preserve the live selected index for unchanged columns. The AM/PM test covers an hour-scroll then period change; latest host result passed its corrected 23:25 centered-value expectation, while the combined command still had a timezone widget-test failure. |
| R04–R08 availability/holiday adjustments | **Partial source correction** | Public holiday disclosure now uses grouped Availability, Data source, Coverage and CC0 rows with transparent expanded dividers. Commitment Starts/Ends use `TogetherTimeField` and a distinct clock icon. Populated commitment card leads with actual time and keeps date range/stored timezone as supporting data. Existing destructive confirmation remains. Dedicated current-source geometry/route tests and runtime checks remain pending. |
| R09–R18 | **Not closed by this pass** | Existing domain behavior remains the baseline. Goal/correction Save buttons use shared sage action; action time tile padding and correction-history grouping were adjusted; plan card footer and special category layout were adjusted. Full R09 retries, current actual routed-widget coverage, full suite, analysis, format, build and required runtime routes remain pending. |
| R19 shared standards | **Partially implemented** | Shared semantic overlays and the rounded adaptive menu are wired into the identified record menus; docs now record shape ownership, action ordering, safe dismissal and geometry. Representative actual-component press/focus/menu tests and full caller audit remain pending. |
| Installed app / owner acceptance | **Pending** | Managed Flutter session is running, but this pass has not yet completed all required in-app route interactions or safe synthetic visual inspection. `FLAG_SECURE` must stay enabled. No owner visual acceptance is claimed. D10.7 remains open. |
