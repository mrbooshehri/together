# D10.6.I2 — Product ecosystem and information architecture concepts

**Status:** Concept comparison for owner decision. No architecture selected or implemented.
**Baseline:** `549e87b`; CAP-001–CAP-048, UX-R01–UX-R20 and J1–J8 are authoritative inputs.

> **Owner decision update (2026-12-24):** The owner subsequently approved Concept C with the exact five roots Today, Calendar, Plans, Care and Insights, plus the implementation requirements in the current request. This decision supersedes the former recommendation to keep A and all other unselected alternatives below. The alternatives remain historical analysis, not active options. I2 and I3/I4 decisions are now recorded as accepted in the feature 014 acceptance matrix; I5 implementation is authorized only within the approved A–G sequence and constraints.

## Decision frame

This compares three realistic mobile shells against user intent and existing journeys. It is not a repeated screen inventory. All architectures preserve the same canonical owners, accepted capabilities, local entry points, global date preference direction, Cycle privacy lifecycle, floating dock with reserved scroll space, and the four global Quick Actions unless a later owner decision explicitly changes a navigation location. Date rendering/conversion behavior remains I4; detailed component appearance remains I3.

Three things must not be conflated:

1. **Permanent destinations** are the top-level orientation and navigation choices.
2. **Feature ownership** remains with canonical domain/session/repository owners listed in I1.
3. **Contextual entries** are shortcuts into an owner’s workflow; they do not create another data owner.

## Three product maps

### Concept A — Keep the accepted four roots; strengthen Planning

```text
Today ── day / Agenda / upcoming / recent actions ──┐
Calendar ── dates / Agenda / occasions / reminders / sources ─┤
Care ── overview / kit / activities / preferences / optional Cycle ┤
Insights ── action reflection / goals / reports / history ─────┘

Secondary contexts: Planning workspace · Your Space · Settings
Global floating dock (roots only): Today | Calendar | Care | Insights
Global FAB at roots: Log action · Create reminder · Plan a moment · Remember
Planning entry: Today “Your plans”, Quick Action “Plan a moment”, contextual occasion/Care links
Calendar preference and Cycle settings: global Settings deep links + existing local owners
```

This treats Planning as a strong, named secondary workspace rather than forcing it into one root. It minimizes disruption to accepted DD-01/04 and existing return-state contracts. The cost is that “Plan” is not a persistent dock label and goals remain subject to a placement decision.

### Concept B — Today, Plan, Care, Reflect; Calendar inside Plan

```text
Today ── today’s schedule / Agenda / upcoming / recent actions
Plan ── Calendar / occasions / reminders / Availability / Planning workspaces
Care ── overview / kit / activities / preferences / optional Cycle
Reflect ── Insights / Activity History / Personal Goals / Reports

Secondary context: Your Space · Settings
Global floating dock (roots only): Today | Plan | Care | Reflect
Global FAB at roots: Log action · Create reminder · Plan a moment · Remember
```

This makes intention labels explicit and gives planning a persistent entry. It raises a material naming/expectation question: calendar browsing and date management are not always planning, and recurring appointments, general reminders, source projection, and shared-time discovery may feel nested under the wrong intent. Existing “Calendar” as a root would need a new route and state contract; accepted Calendar routes/entry labels must remain discoverable.

### Concept C — Five roots: Today, Calendar, Plans, Care, Insights

```text
Today | Calendar | Plans | Care | Insights

Floating five-destination dock with reserved bottom space
Global FAB at roots: Log action · Create reminder · Plan a moment · Remember
Your Space remains a secondary context; goal/history/report ownership remains a decision
```

This makes Plans one-tap discoverable and keeps Calendar’s identity intact. The dock has five same-level choices at narrow widths, increasing label/icon crowding and reducing content width/height. Insights and Plans also create a boundary question for Goals and reports. The FAB remains a second plan entry; local creation stays available in each destination.

## Comparative evaluation

| Criterion | A — four accepted roots + Planning context | B — Today / Plan / Care / Reflect | C — five roots |
|---|---|---|---|
| Root intent clarity | Existing labels match recognizable domains; Planning entry is contextual | Strong task-language framing, but Calendar becomes a subfeature of Plan | Clear domains, with Plans promoted to peer status |
| J1 occasion preparation | Calendar → occasion; Plan entry for preparation; clear record distinction | Plan contains both date/occasion and preparation, fewer top-level transitions but broader section | Calendar records occasion, Plans handles preparation; clear separation but cross-root movement |
| J3 shared time | Availability remains secondary in Your Space with Calendar context entry | Availability sits under Plan; intent fit is plausible but can imply availability is planning input only | Availability needs a decision: Calendar, Your Space or cross-entry; no natural dock owner |
| J5 reminders | Calendar/index, direct global general editor, message context | Plan group unifies schedule but may overstate reminders as planning | Calendar/index plus direct FAB; same as A with wider dock |
| J6 organizing plans | Today/Quick Action to strong Planning workspace | Direct Plan root lowers entry depth | Direct Plans root lowers entry depth |
| J7 reflection/goals | Insights root; goals surfaced there or contextually elsewhere | Reflect groups Insights/history/goals/reports by intent | Insights and goals may be split or feel secondary to Plans |
| J8 Cycle privacy | Care stays the visible owner and dedicated top-level context | Care remains top-level; no direct conflict | Care remains top-level; five choices take more space |
| Discoverability | Familiar root names; Your Space/Cycle/Goals need strong cross-links | “Plan” is visible; Calendar substructure and “Reflect” are new terms | Plans is highly visible; more roots and additional placement decisions |
| Navigation cost | Planning commonly adds one route from Today or FAB | Plan and Reflect become one-tap roots | Plan is one tap; switching back to Calendar/Plans remains explicit |
| State and Back continuity | Best fit with current four Navigator root stacks + Planning context | Requires Calendar child-context beneath Plan and renamed persistent stacks | Requires fifth root stack and shell dock layout/selected-state changes |
| Screen space/accessibility | Four targets allow more breathing room in floating dock | Four targets; translated labels need width review | Five labels increase compact-width and large-text pressure |
| Compatibility with accepted decisions | Highest; preserves DD-01 roots, DD-04 pattern, DD-11 workspace | Material change to DD-01 and Calendar root identity | Material change to DD-01 and shell acceptance; Plan workspace promotion |
| Main tradeoff | Planning remains one step less visible | “Plan” may become an umbrella for non-planning Calendar use | Greater visibility costs space and leaves Goals/Availability context unsettled |

All three concepts retain one fixed meaning for global Quick Actions. The dock stays genuinely floating with a reserved scroll inset, is visible only at roots, and is covered by root modals. The five-root model must demonstrate readable labels, reachable targets and usable content area at compact widths and larger text before it could be selected.

## Architecture maps: all current capabilities

Notation: **P** = proposed primary destination; **C** = contextual entry; **S** = secondary context/settings. A placement is a navigation proposal only. The “owner” is unchanged from the I1 capability record; see the short owner labels in the last column. A contextual entry never creates a duplicate repository.

| Capability IDs | Concept A: primary · contextual | Concept B: primary · contextual | Concept C: primary · contextual | Canonical owner retained |
|---|---|---|---|---|
| CAP-001 Today schedule | P Today · C Calendar/Plan | P Today · C Plan | P Today · C Calendar/Plans | Scheduling projection |
| CAP-002 Thoughtful suggestions | P Today · C Care Activity Library | P Today · C Care | P Today · C Care | Suggestion projection; Activity Library remains Care-owned |
| CAP-003 Looking ahead | P Today · C Calendar | P Today · C Plan | P Today · C Calendar/Plans | Scheduling projection |
| CAP-004 Your Plans entry | P Planning context · C Today | P Plan | P Plans · C Today | Scheduling |
| CAP-005 Recent recorded moments | P Today · C Insights/History | P Today · C Reflect | P Today · C Insights | Recorded Actions projection |
| CAP-006 Daily Agenda | P Calendar/Agenda · C Today | P Plan/Agenda · C Today | P Calendar/Agenda · C Today | Scheduling projection |
| CAP-007 Month/year calendar | P Calendar · C Today/Planning | P Plan/Calendar · C Today | P Calendar · C Plans | Scheduling + date preference |
| CAP-008 Global date-system preference | P Settings · C Calendar date controls | P Settings · C Plan/Calendar controls | P Settings · C Calendar controls | Global app preference; date renderers consume it |
| CAP-009 Calendar sources | P Calendar · C Plan/Agenda | P Plan/Calendar | P Calendar · C Plans | Android read-only adapter |
| CAP-010 Event details | P Calendar/Agenda · C Today/Plan | P Plan/Calendar · C Today | P Calendar/Agenda · C Plans | Scheduling or read-only provider projection |
| CAP-011 Occasions | P Calendar · C Today/Plan | P Plan/Calendar · C Today | P Calendar · C Plans | Scheduling |
| CAP-012 General reminders | P Calendar/Reminders · C FAB/Today/Plan | P Plan/Reminders · C FAB/Today | P Calendar/Reminders · C FAB/Plans | Scheduling |
| CAP-013 Message-linked reminders | P Message Treasury context · C Reminders index | P Message Treasury context · C Plan reminder index | P Message Treasury context · C Calendar reminder index | Treasury-authored message + linked MessageReminder |
| CAP-014 Unified Reminders index | P Calendar · C FAB/Treasury | P Plan · C FAB/Treasury | P Calendar · C FAB/Treasury | Read projection; separate reminder owners |
| CAP-015 Care Overview | P Care · C Today activity suggestion | P Care · C Today | P Care · C Today | Care |
| CAP-016 Care Kit | P Care → dedicated page · C Planning preparation | P Care · C Plan workspace link | P Care · C Plans workspace link | Care inventory |
| CAP-017 Preparation notes | P Care Kit · C Plan/occasion | P Care Kit · C Plan | P Care Kit · C Plans | Care preparation owner |
| CAP-018 Activity Library | P Care · C Your Space/Today | P Care · C Today | P Care · C Your Space/Today | Single Care Activity owner |
| CAP-019 Contextual preferences | P Care · C About her/activity detail | P Care · C About her | P Care · C About her/activity detail | Care preference owner |
| CAP-020 Cycle consent/overview | P Care · C Settings link | P Care · C Settings link | P Care · C Settings link | Cycle/Care |
| CAP-021 Cycle records | P Care → Cycle detail · C Cycle overview | P Care → Cycle detail · C Cycle overview | P Care → Cycle detail · C Cycle overview | Cycle |
| CAP-022 Cycle history/deletion | P Cycle detail/settings · C Care | P Cycle detail/settings · C Care | P Cycle detail/settings · C Care | Cycle; independent deletion |
| CAP-023 Planning collection | P Planning workspace · C Today/Calendar/Care | P Plan root | P Plans root · C Today/Calendar/Care | Scheduling |
| CAP-024 Simple Plan | P Plan workspace · C Plan collection | P Plan workspace | P Plans workspace | Scheduling |
| CAP-025 Special Plan | P Plan workspace · C occasion/Today | P Plan workspace · C occasion | P Plans workspace · C occasion | Scheduling |
| CAP-026 Plan tasks/readiness | P Plan workspace · C Care Kit | P Plan workspace · C Care Kit | P Plans workspace · C Care Kit | Scheduling plan task owner |
| CAP-027 Timeline/milestones | P Plan workspace | P Plan workspace | P Plans workspace | Scheduling |
| CAP-028 Budget | P Plan workspace | P Plan workspace | P Plans workspace | Scheduling |
| CAP-029 Inspiration links | P Plan workspace · C Saved Ideas | P Plan workspace · C Saved Ideas | P Plans workspace · C Saved Ideas | Scheduling link + Saved Ideas |
| CAP-030 Availability | P Your Space · C Calendar/Plan | P Plan/Availability · C Calendar | P Your Space · C Calendar/Plans | Scheduling Availability |
| CAP-031 About her | P Your Space · C Care/Quick Action | P Your Space · C Care/Quick Action | P Your Space · C Care/Quick Action | About her owner |
| CAP-032 Message Treasury | P Your Space library · C message reminder | P Your Space · C Plan/reminder context | P Your Space library · C reminder context | Message Treasury |
| CAP-033 Saved Ideas | P Your Space library · C Planning | P Your Space · C Plan | P Your Space library · C Plans | Saved Ideas |
| CAP-034 Quick Actions | P roots (four stable actions) | P roots (same actions) | P roots (same actions) | Delegates to canonical owners |
| CAP-035 Recorded Action capture | P FAB · C Today/Insights | P FAB · C Today/Reflect | P FAB · C Today/Insights | Recorded Actions |
| CAP-036 Activity History | P Insights/Your Space · C Today | P Reflect/Your Space · C Today | P Insights/Your Space · C Today | Recorded Actions |
| CAP-037 Insights | P Insights · C Today | P Reflect · C Today | P Insights · C Today | Read projection over Recorded Actions |
| CAP-038 Personal Goals | P Insights (A baseline) · C Today/Planning | P Reflect · C Plan/Today | P Insights · C Plans/Today | Personal Goals; action-derived progress |
| CAP-039 Monthly Reports | P Insights · C Reports link | P Reflect · C Insights | P Insights · C reports | Read projection; D11 not assumed |
| CAP-040 Appearance | P Settings/Your Space | P Settings/Your Space | P Settings/Your Space | App preference |
| CAP-041 Lock/privacy/security | P Settings · C lock/auth context | P Settings · C lock/auth context | P Settings · C lock/auth context | App security/session owners |
| CAP-042 Notification permission | P Settings · C general reminder editor | P Settings · C Plan reminders | P Settings · C Calendar reminders | Android permission; delivery gate separate |
| CAP-043 Calendar settings/source access | P Settings (global date) · C Calendar source controls | P Settings · C Plan/Calendar | P Settings · C Calendar | Global preference + Calendar source owner |
| CAP-044 Data management/backup | P Settings | P Settings | P Settings | Storage/security owner |
| CAP-045 About/unavailable disclosures | P Settings | P Settings | P Settings | App-level disclosures |
| CAP-046 Onboarding/authentication | P first-run/system boundary · C Settings lock | Same | Same | App security/session owners |
| CAP-047 Native Calendar Provider | P Calendar · C Agenda/Plan | P Plan/Calendar · C Agenda | P Calendar · C Agenda/Plans | Android read-only projection |
| CAP-048 Date and text presentation | P shared system behavior · S global Settings | Same | Same | Global date/localization owner |

The mapping intentionally leaves a few placements visible as alternatives instead of asserting a single winner: Goals, Availability, Activity History, and the boundary between Calendar and planning. I3/I4 and owner approval must resolve presentation and date semantics. Local creation actions remain at their canonical destinations in every concept.

## Feature relationships and placement alternatives

### Planning and Personal Goals

- **A:** keep Planning as the strong secondary workspace; retain Personal Goals under Insights with purposeful Today/Planning contextual links. Benefit: plans remain actionable workspaces while goals stay measurement/reflection constructs. Risk: goals may remain hard to discover.
- **B:** Plan and Reflect are separate roots; Goals sit in Reflect, with a contextual goal-progress cue in Plan only when relevant. Benefit: clear “do” versus “reflect” distinction. Risk: users may expect goals to be planning intentions and encounter them after entering Reflect.
- **C:** Plans becomes a root; Goals can remain in Insights or move to Plans. The former risks a split between intention and progress; the latter blends project plans with recurring personal intentions. Keep definition/progress ownership unchanged whichever location wins.

**Concept recommendation:** first prototype A’s strengthened Planning workspace with clearer contextual Goal access, then compare B’s Plan/Reflect labels against J6/J7. Do not move Goals to Planning solely because both involve intentions.

### Calendar, Occasions, Reminders and Availability

| Area | A | B | C | Preserved relationship |
|---|---|---|---|---|
| Calendar and Agenda | Permanent Calendar, selected-day Agenda; Today shortcut | Calendar is a first-class child in Plan; Agenda remains available from Today | Permanent Calendar root | Date browsing and records remain one owner regardless of route. |
| Occasions | Calendar collection; Today/Planning context links | Plan → Calendar/Occasions | Calendar collection; Plans cross-link | Occasion record remains distinct from preparation plan. |
| General reminders | Calendar index + direct global editor + contextual Today/Care links | Plan scheduling group + direct global editor | Calendar index + direct editor | General Reminder owner and lifecycle unchanged. |
| Message reminders | Authored-message context; read-only unified index link | Same owner/context; Plan may show a cross-link | Same owner/context; Calendar index | No duplicated message body, repository, or automatic sending. |
| Availability | Your Space primary; Calendar/Planning context links | Plan → Availability (alternative: Your Space) | Your Space primary; Calendar/Plans context links | Personal/manual shared rules and uncertain state remain scheduling-owned; no invented partner data. |

Discoverability alternatives for Occasions and Reminders: (1) visible named Calendar controls/compact destinations, (2) a Calendar “Planning and reminders” grouping, or (3) context entry from Today/Plan plus a unified index. A (2) visual grouping may reduce prominence but must not obscure Add occasion or general reminder creation. A shared reminder index remains a projection, never a merged owner. Availability should not be presented as a promise of free time.

### Care, Activity Library and contextual preferences

Across all shell concepts, Care remains a canonical domain and Cycle’s only primary home. Activity Library has one canonical collection and can retain both Care and Your Space entries. Contextual preferences may be entered from Care, About her or activity detail, but remain Care-owned where specified. Care Kit readiness can inform a Plan through a read/entry link without duplicating inventory.

### Your Space, About her, Message Treasury and Saved Ideas

Your Space remains a secondary “my information and collections” context in A/B/C; it is not promoted to a dock item. About her, Message Treasury, Saved Ideas, Activity Library, Availability, Activity History and Settings stay reachable. Activity Library can have the approved Care entry in parallel. Message details retain message-linked reminder creation. Saved Ideas can link into any Plan. These are contextual cross-links, not ownership mergers.

### Insights, Activity History, Goals and Reports

Insights (A/C) or Reflect (B) presents measured action-based summaries. Activity History remains the one correction/deletion workflow owner, reachable from the summary and Your Space. Goal progress remains derived from effective Recorded Actions. Monthly Reports remain within the current D7 accepted scope; no D11 feature or reporting redesign is specified here. UX-R09 month navigation investigation belongs to D10: inspect which current Insights calendar/period surface lacks navigation, compare expected month-to-month movement, and preserve the current reporting arithmetic. No Reports implementation starts.

### Global and feature-local settings

- Global **Settings** owns appearance, security, notification permission status, the Gregorian/Jalali preference, data management and About Together.
- Settings gains a direct, discoverable **Cycle settings** route while Care keeps its existing local route. That route must not reveal concealed records before the owner explicitly opens the relevant Cycle surface.
- Calendar source configuration remains Calendar-owned and read-only; global settings may link to it through Calendar context if a direct source editor is not globally appropriate.
- Cycle estimate, concealment, consent and deletion controls remain Cycle-owned, not duplicated in global Settings.
- I4 must define conversion at presentation boundaries only. Global calendar preference must not rewrite canonical stored dates, recurrence anchors, scheduled occurrence times or event instants.

## Three Care concepts

The state examples are fabricated labels and dates. They show information classes, not medical interpretation. Cycle’s optional participation and all existing consent/concealment/deletion semantics remain binding.

### Care concept 1 — Informative hub

```text
CARE
Today’s care
[Readiness summary: 2 items need attention]       [Care Kit →]

PREPARE
Care Kit                                           →
Activity Library                                  →
Contextual preferences                            →

OPTIONAL CYCLE CARE
Not enabled · your information stays private      [Cycle settings →]
```

Cycle variants:

| State | Synthetic hub/detail presentation | Interaction boundary |
|---|---|---|
| Disabled/no consent | “Cycle care is optional” + settings entry, no dates/counts | Consent choice remains explicit; no records inferred. |
| Enabled, empty | “No cycle records yet” + Open Cycle | User chooses whether to record. |
| Enabled, populated | “Cycle record available” or a user-approved safe summary + Open Cycle | Only configured visible information is shown. No recommendations. |
| Privacy concealed | “Cycle details are concealed” + explicit Reveal/Open action | No dates or detail in Today/Insights/ordinary summaries. |

Strength: gives preparation readiness and activity pathways clear intent and can make Cycle settings discoverable. Risk: a dashboard summary can become promotional or surface sensitive content; keep only meaningful user-authored readiness/status and never embellish with inferred advice.

### Care concept 2 — Consistent tabbed workspace

```text
CARE
[ Overview | Care Kit | Activities | Cycle ]
<selected peer state content>
```

Each control must switch in place; none is a disguised push route. Cycle remains optional; disabled/consent state replaces data content with a privacy-safe decision surface. Enabled/empty shows empty state; enabled/populated shows private records only in Cycle; concealed shows concealed placeholder. Care settings are a distinct route available from both the Cycle tab and global Settings. Strength: one stable Care workspace and consistent peer switching. Risk: four tabs are crowded at narrow widths/large text, Cycle looks equally mandatory, and settings/history/editor actions may overload the workspace. A three-tab Care-only set with Cycle as a clearly separate card would be a variant, but it does not fully realize a single consistent tab system.

### Care concept 3 — Hybrid hub with true peer tabs inside focused sections

```text
CARE overview (one page)
  Care Kit readiness summary                 [Open Care Kit →]
  Activities preview                        [Open Activity Library →]
  Contextual preferences                    [Manage →]
  Optional Cycle status                     [Cycle settings/details →]

CARE KIT (focused page; no app-global dock)
  [Items | Readiness] or other true peer states only if existing requirements support them

ACTIVITY LIBRARY (focused collection; no fake tabs)
  filters/search/local Add as supported

CYCLE (focused private page; separate route and privacy lifecycle)
  overview / records / history / settings with explicit context and Back
```

Strength: the hub answers “what can I do here?” while focused work remains on dedicated pages. Risk: cross-page return and repeated overview content need restraint; do not make tab and route controls look alike. For the main Care entry, this is the most balanced concept to carry into owner visual review, with the tabbed workspace as a legitimate alternative if Care is repeatedly used as one sustained task.

## J1–J8 walkthrough across architectures

| Journey | A — four roots | B — intention roots | C — five roots |
|---|---|---|---|
| **J1 Occasion preparation** | Discover via Calendar/Today or FAB. Calendar → Occasions, then context link to Planning workspace. Separate occasion and plan decisions remain clear. Back returns to Calendar/Today; save/cancel retains origin. Risk: Planning is a secondary context. | Discover via Today or Plan. Plan → Calendar/Occasions → preparation workspace. Fewer root switches, but deciding “calendar item versus plan” inside one broad Plan context may confuse. Back follows Plan parent. | Calendar/Occasions → Plans workspace. Highest persistent discoverability; crosses roots. Return restores Calendar date and plan context. Five-root dock occupies more vertical/label area. |
| **J2 Thoughtful activity** | Today suggestion → Care Activity Library/detail; or Care root. Your Space offers same library. Back returns Care/Today origin. Preserve activity vs Recorded Action distinction. | Today → Care Activity Library. Same data/route; Plan is not needed. Clearer root names do not fix optional library entry unless local context is obvious. | Today/Care → Library. Five destinations increase root choice width, but Activity Library is not a root and stays discoverable through Care/Your Space. |
| **J3 Shared time** | Discover from Your Space Availability or Calendar context; inspect personal/manual-shared rules and known commitments. Back returns to origin. Cost: one secondary-context transition. No assumed partner data. | Plan → Availability or Calendar child. This reduces one path if user frames it as scheduling; may hide personal working-hours management under Plan. Shared/uncertain labels stay explicit. | Calendar or Your Space → Availability; Plan cross-link. Direct Plan entry versus Calendar grouping is unresolved. No free-time inference. |
| **J4 Remember personal information** | FAB direct capture or Your Space → About her → category. Save/cancel preserves origin. Care contextual link remains. | Same quick capture and Your Space path. Reflect/Plan not required. Potential ambiguity about whether remembered preferences belong in Care or Your Space; one owner, context links. | Same capture and Your Space path. Five roots do not change destination; FAB remains distinct. |
| **J5 Set a reminder** | Root FAB directly opens general reminder editor; Calendar → unified index; message detail → linked reminder. Back/cancel returns to origin. Distinguishes delivery gate and owners. | FAB same; Plan → Reminders index, message context unchanged. Benefit: scheduling grouping. Risk: reminder may seem part of a plan. | FAB same; Calendar → index; message context unchanged. Calendar remains obvious; Plan may provide contextual links. No duplicate occurrences or message sending. |
| **J6 Organize plans** | Today Your plans or FAB → Planning collection/workspace. Back/cancel restores origin; tasks/timeline/budget stay within plan. Risk: extra step to rootless Planning. | Direct Plan root → collection → workspace. Lowest route depth and strong plan identity; Calendar/date path is nested in Plan. | Direct Plans root → collection → workspace. Strong discovery; five-item dock may crowd. Context cross-links from Calendar/Care retained. |
| **J7 Review recorded actions** | Insights dashboard → history/goals/reports, or Your Space Activity History. Quick Log global. Reports are read-only; correction/deletion through owner. Risk: Goals’ position remains inside Insights. | Reflect root → summary/history/goals/reports; Your Space history shortcut. “Reflect” groups read-only and editable workflows; labels must make correction destination clear. | Insights root → summary/goals/reports, History also from Your Space. Two root labels “Plans/Insights” clarify domains but split goals placement. |
| **J8 Optional Cycle care** | Care → privacy-safe Cycle status → settings/details/history. Global Settings deep-link to Cycle settings; Back returns to Settings/Care. Concealed content never appears in general summaries. | Same Care route, independent of Plan/Reflect. Stable context. Global settings link is direct. | Same Care route. Root dock has more choices; Cycle remains within Care. Global/settings and local links preserve privacy boundaries. |

Across all routes, Android Back first dismisses keyboard/modal, then returns one contextual route, then returns to the originating root with saved selected date/filter/scroll where already supported. Cancel never creates a record. Cycle reveal requires explicit user intent. A permission grant does not activate gated notification delivery.

## Navigation and context visibility matrix

The visibility rule is a concept, not a component selection. Baseline assumption for all three: floating dock and four-action FAB appear only on permanent roots, occupy reserved safe-area layout space, are covered by root modals, and are hidden during keyboard-focused editing.

| Screen category | A dock / FAB | B dock / FAB | C dock / FAB | Context / Back contract |
|---|---|---|---|---|
| Root destinations | Four-item floating / four actions | Four-item floating / same four actions | Five-item floating / same four actions | Preserve root selected state; labels accessible. |
| Calendar or Plan child collection | Hidden / hidden by default | Hidden / hidden; Plan child can show local calendar/add controls | Hidden / hidden | Compact parent title and Back to Calendar/Plan. |
| Planning overview/workspace | Hidden / hidden; local plan actions | Plan root, no persistent dock on details; root dock only on collection landing | Plans root, no dock on workspace details | Plan identity stays visible; Back restores collection and filters. |
| Care Kit / Activity Library | Hidden / hidden | Hidden / hidden | Hidden / hidden | Care context header and Back; library remains shared single owner. |
| Cycle detail/history/settings | Hidden / hidden | Hidden / hidden | Hidden / hidden | Cycle-specific context; no incidental exposure; Back to privacy-safe Care. |
| Your Space collection/detail | Hidden / hidden | Hidden / hidden | Hidden / hidden | Your Space context + predictable return to original root/context. |
| Global Settings / data management | Hidden / hidden | Hidden / hidden | Hidden / hidden | Back to Your Space/previous origin. Settings links deep-link to owned preference pages. |
| Editor/authentication | Hidden / hidden | Hidden / hidden | Hidden / hidden | Keyboard-safe fields/actions; save/cancel/Android Back preserve draft contract. |
| Root sheet/dialog | Covered / covered | Covered / covered | Covered / covered | Dismiss/save/cancel follows current shared modal and dirty-state contract. |
| Keyboard visible | Hidden / hidden | Hidden / hidden | Hidden / hidden | Focus, validation and footer remain scroll-reachable above IME. |

### Dock/FAB arrangement sketches

**A: four roots**

```text
[ Today ] [ Calendar ] [ Care ] [ Insights ]       (floating pill)
                                   [ + ]            (FAB, separate hit target)
```

**B: four intent roots**

```text
[ Today ] [ Plan ] [ Care ] [ Reflect ]            (same four-slot geometry)
                              [ + ]                 (FAB, same semantic actions)
```

**C: five roots**

```text
[Today] [Calendar] [Plans] [Care] [Insights]        (five slots, narrow labels)
                                          [ + ]      (requires width/large-text proof)
```

In each model, scrolling content ends above the reserved dock/FAB row rather than beneath it. The sketches intentionally do not prescribe exact corner radii, shadow, surface/tonal color, icon size or typography; those are I3 decisions. A compact, genuinely floating, non-obscuring presentation is the owner direction.

## Prioritized owner design decision register

| Priority / ID | Decision | Evidence and concrete options | Recommendation / tradeoff |
|---|---|---|---|
| **P1 / I2-DD-01** | Select permanent root architecture A, B or C | Compare J1–J8; A preserves four-root accepted architecture, B reframes Calendar as Plan, C adds Plan as fifth root. | **Recommend A as the first concept to refine**, because it preserves accepted DD-01 and the recognizable Calendar/Care/Insights identities while strengthening Planning entry and routes. B and C remain real alternatives if owner values intent-first labels or one-tap Plans enough to justify IA/shell changes. No selection is made. |
| **P1 / I2-DD-02** | Define Planning’s visibility/strength | A secondary workspace, B root Plan, C root Plans. | Under A, make “Your plans” and Plan a moment prominent, retain contextual links, and preserve workspace state. Under B/C it gains direct root visibility at cost of dock or Calendar identity. |
| **P1 / I2-DD-03** | Choose a Care model | Informative hub, consistent tabs, or hybrid (above). | **Recommend hybrid for concept review**: informative privacy-safe hub and dedicated focused destinations. Tabbed model remains alternative if owner prefers in-place peer switching; four tabs risk compact/large-text crowding and giving optional Cycle false parity. |
| **P1 / I2-DD-04** | Confirm Cycle route/summary contract | Keep Cycle under Care; add global Settings deep link; local Care link remains. Choose minimal disabled/empty/populated/concealed hub wording and permitted summary detail. | **Recommend a privacy-safe, informative status card with state-specific action**, plus same-owner Cycle settings from Settings. Concealment must suppress dates and values in every unrelated surface. Existing state/privacy semantics stay unchanged. |
| **P2 / I2-DD-05** | Place Personal Goals and expose from other journeys | A/C under Insights plus contextual Today/Plan links; B under Reflect plus Plan link; alternate Plans placement. | **Recommend Insights/Reflect as primary**, since measured progress derives from recorded actions; add contextual Plan/Today access only if the owner accepts. Avoid making a goal look like a plan task. |
| **P2 / I2-DD-06** | Group Calendar, Occasions, Reminders and Availability | Keep Calendar cluster (A/C); put all schedule tools under Plan (B); or calendar + plan cross-links. | **Recommend Calendar as primary owner context** for dates, occasions, and general reminders in A/C. Keep Availability in Your Space with Calendar/Plan contextual routes; B may place scheduling entry under Plan. Preserve reminder owner distinctions. |
| **P2 / I2-DD-07** | Decide Your Space’s role and library grouping | Preserve secondary Your Space with grouped About her, Library, Time/History and Settings; or distribute contextual entries more heavily. | **Recommend keep Your Space as the management home** and retain contextual shortcuts; avoid turning it into another root or moving canonical ownership. |
| **P2 / I2-DD-08** | Place Insights, Activity History and Reports | Insights root or Reflect root; Activity History in Your Space and/or the reflection destination; keep current Reports in D7 scope. | **Recommend one reflection destination for summaries/goals/reports with history linked as the correction owner.** Do not redesign Reports or presume D11. |
| **P2 / I2-DD-09** | Resolve UX-R09 month navigation | Investigate consistency calendar, Insights reporting period, and Monthly Reports separately. | **Recommend a source-and-behavior review during I3/I4**: dashboard period navigator already exists; Reports page is fixed to current month. Avoid adding duplicate month controls until target surface is identified. |
| **P3 / I2-DD-10** | Set context visibility/return policy for chosen shell | Dock/FAB on roots only; hide on focused routes and root modals; retain origin/date/filter/scroll state. | **Recommend preserve approved N1 roots-only policy** for A/B/C and make parent/context title explicit. A five-root variant needs compact-width proof. |
| **P3 / I2-DD-11** | Establish where global date preference is accessed | Settings is primary; Calendar date selector may remain as a link/shortcut to the same owner. | This is an established direction, not a choice to re-open. I4 defines presentation conversion only; do not alter canonical dates, recurrence anchors or scheduled occurrences. |
| **P3 / I2-DD-12** | Sequence D11 Reports and Reflection | D7 Reports remain accepted; a separate D11 is only a proposal. | Do not start D11 or redesign Reports here. Owner may later authorize discovery and design as a separate milestone. |

## Historical recommendation summary (superseded by owner approval)

The earlier recommendation to carry A + hybrid Care for further review was superseded by the owner's explicit approval of Concept C and Care Concept B. It remains here only as the historical outcome of the I2 comparison.

## Constraints and traceability

- Each concept maps all CAP-001–CAP-048 and preserves current canonical owners. Entry point multiplicity does not imply data duplication.
- UX-R02/R08 global date scope and UX-R11 Today-button behavior are established owner directions. I4 owns exact date conversion semantics; this document does not change arithmetic or data.
- UX-R07/R17 Care concerns are addressed through three alternatives and all six Cycle states. Cycle privacy state/runtime evidence remains open in D10.7.
- UX-R09 is investigated, not assumed: dashboard period navigation exists; the Reports view currently uses the current month only.
- Existing privacy, security, consent, notification-delivery and production-persistence gates remain unchanged. No source, emulator, owner preference or permission changes are included.
- H1 remains complete. H2–H3, I3–I5 and D10.7 remain pending. D11 Reports and Reflection remains proposed only.
