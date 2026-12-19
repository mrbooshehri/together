# User Journey Map — M0

**Checkpoint:** `7d03534`. “Working” below means current session-scoped behavior unless stated otherwise. Session-only flows are cleared when the process/session is recreated and do not imply production persistence.

## Journey overview

| Journey | Entry point | Current state | Main missing transition |
|---|---|---|---|
| Get started | App launch → Today | Today shell opens; no onboarding | No progressive setup, privacy explanation, or gradual capture path. |
| Understand partner | Care → Her Preferences | Capture/edit likes, dislikes, boundaries and expiry in session | No general “important details” record or durable storage; no change/archive discovery outside Care. |
| Record observations/details | Care preferences; optionally message private note | Some explicit notes supported | No general structured detail-capture workflow; no search spanning preferences/messages/ideas. |
| Save an idea | Profile → Gift ideas; Quick Actions → Save an idea | Saved Ideas CRUD and filters in session | No explicit convert-to-plan action because Planning UI is absent. |
| Write/manage personal messages | Profile → Message Treasury; Quick Actions → Write a message | Write/edit, draft, search, details, archive, manual sent marker, copy/share | No durable storage; no scheduled delivery; no Today/Planning contextual return path beyond reminder configuration. |
| Create reminders | Message Details → Reminders | Configured message reminders, session-only | No general reminder definition manager, notifications, permission/delivery/background execution. |
| Plan everyday activity | Activity Library → Quick Log | Reusable definition, explicit action capture/history work | No plan object/workspace, scheduling, follow-through link, or Today action list. |
| Organize occasion | Calendar or message-reminder occasion selector | Canonical Occasion model can be referenced if an occasion exists | No occasion creation/management UI; normal mode may have no selectable occasion. |
| Create/manage goals | Insights → Manage goals | Goal CRUD and derived action progress in session | No durable storage or broader goal reflection history. |
| Record actual action | Quick Actions → Log a gesture | Explicit action creation/correction/deletion in session | No durable history; cannot capture via Agenda completion (correctly not conflated). |
| Review history/insights | Profile → History; Insights tab | Effective actions and analytics from explicit session records | Normal process restart empties session; coverage is limited to supplied records. |
| Manage availability/working hours | Profile → Working hours | Placeholder | No rule/exception/commitment UI. |
| Manage app/privacy settings | Profile → Preferences or Settings & privacy | Both placeholders; Appearance works from Profile sheet | Duplicate/unclear entry points; no app-wide privacy/data controls. |
| Daily planning/context | Today; Calendar; Agenda | Today empty state; Calendar navigable; Agenda temporary/date-based | No shared production schedule query, plans, delivered reminders or saved-context aggregation. |

## Detailed journeys

### A. Getting started and gradual capture

**Trigger:** First launch. **Intent:** Understand Together and start only with information the user chooses to record. **Entry:** Today shell. **Current steps:** app launches → Today displays a neutral empty state → Profile sheet exposes library/settings entries. **Screens/data:** Today, Profile; no user onboarding/profile data model is required for launch. **State:** partial. **Failure/empty:** Today is empty; Preferences/Settings routes are placeholders. **Completion:** no guided setup completion exists. **Recommendation:** defer mandatory onboarding; when separately designed, allow skip and introduce one capture area at a time.

### B. Understand partner preferences and changing boundaries

**Trigger:** User learns something or wants to revise an outdated preference. **Intent:** remember explicit likes/dislikes/boundaries and applicability/expiry. **Entry:** Care → Her Preferences (also from Care Overview). **Steps:** open Care → Preferences → add/edit category/type/context/note/expiry → inspect active/expired/history → edit/delete. **Data:** shared PartnerPreference canonical model; normal UI projection/session owner is CareApplicationSession; repository provider is gated. **Status:** implemented in memory. **Failure/empty:** normal mode begins empty; repository typed failures leave form values. **Completion:** updated preference is visible in session. **Gap:** no app-wide detail record or durable retention while gate closed. Never infer preferences.

### C. Record meaningful details/observations

**Trigger:** User wants to remember information that is not a preference. **Intent:** capture explicit context without guessing. **Entry:** no dedicated entry. **Current related screens:** preference notes, personal message notes, Saved Ideas notes. **Status:** incomplete. **Gap:** no canonical “important detail/observation” workflow; don’t force all personal context into preference fields.

### D. Save an idea and later act on it

**Trigger:** User thinks of a possible gift/activity/message. **Intent:** retain the idea. **Entry:** Profile → Gift ideas or Quick Actions → Save an idea. **Steps:** collection → choose Gift/Activity/Message/Other → title/notes → save → search/filter/details/edit/delete. **Data/state:** SavedIdea and SavedIdeaSession under ApplicationSessions, Riverpod query/command boundary; gated repository exists. **Status:** complete in session. **Failure/empty:** clear empty/no-result states; failed saves retain drafts. **Completion:** item appears in collection. **Missing next step:** explicit user-selected “plan this idea” handoff; automatic conversion remains disallowed.

### E. Write and manage personal messages

**Trigger:** User wants to express affection, gratitude, encouragement or memory. **Intent:** write authentic text in their own words. **Entry:** Profile → Message Treasury or Quick Actions → Write a message. **Steps:** select category → write optional title/body/private note/occasion → save as Saved or Draft → search/filter → details → edit/copy/share/archive/delete/manual sent mark. **Data/state:** PersonalMessage, custom category, MessageTreasurySession and message commands; session-only. **Status:** implemented at E2 scope. **Failure/empty:** empty collection and form/error states; no generated text. **Completion:** user’s own message saved or drafted. **Gaps:** no durable repository/schema; reminder action is configured but not delivered; no automatic sending.

### F. Create and manage reminders

**Trigger:** User wants a later prompt. **Entry:** Message Details → Add reminder; Quick Actions → Create Reminder currently placeholder. **Current steps:** choose specific date or real existing occasion + offset + local time → save/edit/pause/resume/cancel; archive/deletion decisions are explicit. **State:** message-specific configuration works in session. **General reminder path:** absent; models and gated repo/provider exist. **Failure/empty:** invalid/past scheduling rejected; no actual notification is delivered. **Completion:** configured record exists, not delivered. **Gap:** define general reminder UI, Android permission/delivery/background behavior and failure handling separately; no message content in notification payload.

### G. Everyday thoughtfulness and following through

**Trigger:** User wants to do something helpful or affectionate. **Intent:** reuse an activity definition, explicitly plan it, later record what actually happened. **Current entry:** Activity Library (Profile) → create/edit reusable activity; Quick Actions → Quick Log → select definition → log occurrence → History/Insights. **Works:** definition/history distinction, explicit action logging, correction, derived Insights. **Missing:** convert definition to a plan/schedule; Today does not surface user-saved context or plans. Generic Today/demo suggestions are not personal commitments. **Completion:** recorded only after the user deliberately logs it.

### H. Plan meaningful moments and occasions

**Trigger:** User decides an idea/activity should become an intention. **Intent:** create a dated or undated Simple Plan or Special Plan, with optional tasks/milestones/budget. **Entry:** Today Quick Actions → Plan a Moment currently placeholder; Calendar does not create Together-owned plans. **Canonical support:** MomentPlan, PlanStep, dependency, Occasion and repository/session contracts. **Status:** no UI. **Missing:** create/list/detail/edit/lifecycle and occasion management. **Completion:** no current user-facing completion path. Never convert ideas/suggestions automatically.

### I. Availability and working hours

**Trigger:** User schedules around own or voluntarily shared partner commitments. **Intent:** represent known busy/free/uncertain without inference. **Entry:** Profile → Working Hours currently placeholder. **Canonical support:** availability rule/exception/commitment models/repo. **Status:** no UI. **Missing:** ownership/provenance input forms and clear uncertainty state. Partner availability must remain an estimate, never guaranteed.

### J. Create and manage goals

**Trigger:** User chooses a personal habit target. **Entry:** Insights → Manage goals. **Steps:** create/edit/activate/pause/complete/reopen/delete → view progress and eligible actions. **Data:** PersonalGoalSession/provider/repository; progress derived from effective actions at/after goal creation. **Status:** functional session workflow. **Gaps:** session-only records and progress limited to currently available history. No synthetic actions are created.

### K. Record actual actions, correct, review

**Trigger:** An activity actually occurred. **Entry:** global Quick Actions → Log a gesture; Profile → History. **Steps:** select a definition → choose actual date/time and note → save → History → details → correction (append version) or confirmed chain deletion → Insights/Goals update from effective record. **Data:** RecordedActionSession/provider/repository. **Status:** functional session flow. **Gap:** not durable; Agenda completion is intentionally a separate temporary UI state.

### L. Application maintenance and privacy

**Trigger:** User wants to update appearance, silence prompts or control data. **Entry:** Profile sheet. **Current:** Appearance System/Light/Dark persists via non-sensitive SharedPreferences; Cycle has its own consent, concealment and deletion operations. **Missing:** global privacy/data management, backup/export, account-free recovery explanation, notification preferences, reminder suspension, user availability UI. **Settings/Preferences:** generic placeholders. **Recommendation:** one Settings destination with separate app-preference and privacy/data sections; keep Care → Her Preferences separate and avoid a second appearance store.

### M. Occasional inspiration and guidance

**Trigger:** User opens Today or asks for ideas. **Current:** normal Today has a neutral empty state; deterministic sample gestures are behind demo configuration. **Missing:** user-data-aware contextual opportunities and curated content controls (dismiss/postpone/disable). **Guardrails:** suggestions must be occasional, explicitly grounded in saved data where context is claimed, non-intrusive, and must not imply a commitment or failure.

## Product information architecture proposal

## R0 redesign journey overlay (approved target; not implemented)

The detailed journey rows above describe the inspected M0 implementation and its then-known gaps. This approved R0 overlay records where the same user intents belong in the target experience; it does not claim that target destinations or transitions exist. See `docs/design/SCREEN_INVENTORY.md` for screen-level statuses and `docs/architecture/NAVIGATION_AUDIT.md` for stack ownership and Back behavior.

| Journey | Target entry and route | Current implementation at R0 baseline | Target completion / dependencies |
|---|---|---|---|
| Getting started and gradual capture | Fresh launch → Today; optional capture through Quick Actions or Your Space | Today shell exists; no onboarding or guided capture | R0 target starts a fresh browsing session on Today; onboarding remains unimplemented and requires its own approved scope |
| Understand partner / record details | Your Space → About her; Favorites, Likes & dislikes, Interests & wishes, Personal details, Boundaries | Care → Her Preferences is implemented in session; no general personal-details workflow | Reuse canonical preference owner after model compatibility review; archive/expiry semantics remain explicit |
| Save and retrieve ideas | Your Space → Saved Ideas; explicit user action can later lead to Planning | Saved Ideas collection works session-only through Profile | Preserve separate Idea and Plan records; conversion must be explicit and is not included in the shell redesign |
| Write and retrieve messages | Your Space → Message Treasury; Today contextual entry only when appropriate; Quick Action → Write a message | Authored-message collection/editor/details and configured message reminders exist in session | User-authored content only; sending remains external/manual; message reminders remain separate from message state |
| Everyday gestures and actual follow-through | Care → Activities for reusable definitions; Quick Action → Log a gesture for an action that happened | Shared Activity Library and explicit Recorded Action capture/history exist | Planning an intention and logging an action remain distinct; no completion-to-action conversion |
| Create reminders and manage occasions | Quick Action → Create a reminder; Calendar → dedicated Reminders and Occasions; message details retain linked-message reminders | Message-specific reminder configuration exists; general reminder and occasion management UI are absent | Reuse scheduling owner; delivery, native Calendar, and available occasion creation depend on separate scoped work |
| Plan meaningful moments | Today permanent Your plans or Quick Action → Plan a moment → retained Planning context | Planning Overview, Simple/Special creation, workspace, milestones, Timeline and Budget exist | Reuse canonical PlanningRepository; no idea, suggestion or activity silently becomes a plan |
| Availability and working hours | Your Space → Availability; shared Calendar Sources owns holiday sources | Canonical availability/source contracts exist; normal user Availability UI and offline holiday datasets are absent | Preserve uncertainty; decide holiday data source, license, country coverage and update model before dataset work |
| Goals, history and reflection | Insights → goals, canonical action history and reports | Insights/Goals/history use session-backed data; Reports presents current and same-period-last-month action counts and category totals from effective canonical actions. Export remains gated. | Reuse effective Recorded Actions and existing calculators; distinguish unavailable from zero; never score relationship quality |
| Daily planning and contextual opportunities | Today combines Your day, A little thought, Looking ahead, Your plans and Little moments | Today shell exists; no assembled production schedule query; neutral/demonstration states remain | Requires shared scheduling projection and explicit saved information; suggestions stay occasional, non-pressuring and deterministic |
| App maintenance and privacy | Your Space → Settings: Personalization, Notifications, Calendar, Privacy & security, Data management, About Together | Appearance works via its single non-sensitive controller; generic Settings/Preferences are placeholders; Cycle owns consent | Consolidate settings UI without a general settings repository; security, data control and notification capabilities remain separately gated |

For all target journeys, contextual shortcuts return to their exact originating route; modal save/cancel returns to origin; browsing state is retained in-process; process restart starts on Today. These are approved navigation targets, not verified current runtime behaviors.

M1 preserves the existing four-destination dock: Today, Calendar, Care and Insights. Agenda remains a secondary child workflow: its root Back returns to Today or Calendar according to the entry point, and child pages pop to Agenda. Profile remains a sheet; Message Treasury, Saved Ideas and Settings opened from it are full-page destinations whose Back returns to Profile, while sheet dismissal returns to the originating section and route. Planning uses a separate retained non-tab stack. M1 does not redesign the information architecture.

```mermaid
flowchart TD
  Today[Today — daily overview and entry point]
  Calendar[Calendar — dated plans, occasions and external projections]
  Care[Care — shared preferences, inventory and optional Cycle]
  Insights[Insights — recorded history and derived personal goals; existing dock destination]
  Profile[Profile sheet — library links and Settings]
  Planning[Planning — dated or undated intentions and special plans; retained non-tab stack]
  Ideas[Saved Ideas — possibilities]
  Messages[Message Treasury — personally written words]
  Activities[Activity Library — reusable definitions]
  Actions[Recorded Actions — things that happened]
  Settings[Settings — app preferences and privacy controls]
  Availability[Availability — working hours and known commitments]
  Reminders[Reminders — configured prompts]

  Today --> Planning
  Agenda --> Planning
  Today --> Calendar
  Today --> Actions
  Today --> Ideas
  Today --> Messages
  Calendar --> Planning
  Planning --> Ideas
  Planning --> Messages
  Planning --> Activities
  Planning --> Availability
  Planning --> Reminders
  Profile --> Ideas
  Profile --> Messages
  Profile --> Activities
  Profile --> Actions
  Profile --> Settings
  Care --> Actions
  Insights --> Actions
  Insights --> Goals[Personal Goals]
  Settings --> Appearance[Existing appearance controller]
```

The M1-approved navigation scope preserves the existing bottom navigation—Today, Calendar, Care and Insights. Agenda remains a secondary child workflow from Today or Calendar, with parent-specific root Back behavior and child pages popping to Agenda. Profile remains sheet-based. Planning is a retained non-tab destination. This is a navigation architecture change, not an information-architecture redesign. Calendar is the dated visualization of Together-owned plans/occasions plus separately sourced external projections; it does not own plan creation by implication. Care → Her Preferences remains separate from app Settings.

## Settings decision recommendation

**M1-approved:** consolidate Profile’s generic “Preferences” and “Settings & privacy” placeholders into one Settings destination with separate App Preferences and Privacy & Data sections when implemented. Preserve the existing `AppearanceController` and `SharedPreferencesAsync` key as the single source of truth; do not add another theme store. Keep Cycle settings owned by CycleDataRepository/Care consent workflows. Working Hours belongs to Availability/Planning. M1 establishes navigation only and does not add settings functionality.

## Out of scope in the current checkpoint

No screens, routes, providers, repositories, schema, security controls or user data were changed during M0. P1 and navigation implementation require dedicated approval after this report.
