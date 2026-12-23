# D10.2 — Scenario-driven user journey analysis

**Status:** Analysis complete from current source and accepted evidence. No usability measurements or user-research findings are claimed. Cycle management is added as an owner-requested supplemental journey; the original seven scenarios remain intact.
**Inputs:** Accepted D10.1 audit; current app shell/routes and feature entry points; D0–D9 accepted behavior.
**Boundary:** Journey descriptions report observable source behavior. The owner subsequently approved DD-01–DD-13; implemented target routes are recorded in information-architecture.md. J8 Cycle remains optional and its runtime record-state evidence is separately classified in acceptance-status.md.

## Evidence conventions

- **Source-confirmed:** current callbacks, route transitions, labels, state owner, and Back/cancel wiring were inspected in Flutter source.
- **Previously accepted:** evidence is reused from its existing D0–D9 acceptance record and is not rerun here.
- **Unverified experience:** visual discoverability, user interpretation, actual tap count/time, and perceived interruption are not treated as observed facts.
- Arrows show a user-controlled transition. Back means the app’s current back callback/route pop; exact Android system-back behavior can vary by the active modal/editor and is included in D10.3 review.

## J1 — Prepare for an occasion

**Intent / expected outcome:** Save or find the occasion, then create or update an appropriate preparation plan without confusing the occasion record with the plan.

**Current paths (source-confirmed):**

    Today context → Occasions entry
    Calendar → Occasions
    Quick Actions → Add an occasion
    Today → Your plans → Planning overview
    Quick Actions → Plan a moment → plan type choice → Planning overview or Special Plan editor
    Planning overview → Plan detail → Preparation / milestones / timeline / budget

**Actions, transitions and decisions:** Choose one of several entry points; decide whether the task is an occasion or preparation plan; browse/edit occasion or choose simple/special plan; save/cancel; optionally descend through plan detail and supporting tools. Quick Action plan cancel can restore the recorded origin context. Plan and occasion records remain distinct canonical owners.

**Discoverability / return:** The same outcomes have multiple entrances. Calendar and Today provide contextual access; global Quick Actions is a shortcut. Secondary pages generally have app back callbacks; the plan type flow has a special origin-restoration path. Source does not establish whether users understand the occasion/plan distinction or notice deeper preparation tools.

**Potential cost / terminology:** The main candidate cost is deciding between two adjacent concepts and entering a multi-level Planning workspace. This is a hypothesis, not a measured burden. Preserve explicit distinction between date/occasion and work undertaken for it.

**Strengths:** Contextual Today/Calendar entry, global shortcut, distinct canonical records, simple versus special plan choice, editable plan workspace, cancellation can return to origin.

**Recommended target journey:** Start from the user’s immediate context; state the distinction between recording an occasion and planning preparation at the decision point; provide one clearly labeled next action into the relevant canonical destination; preserve origin on cancel and return to the originating collection after save. Owner review required for any consolidation or new entry point.

## J2 — Find a thoughtful activity

**Intent / expected outcome:** Browse, understand and optionally save/edit an activity idea; find reminders separately without implying a reminder was created.

**Current path:** Care → Activities segment → CareActivitiesPage → activity details → optional Open reminders → canonical Reminders page. Your Space → Activity Library opens the same activity collection with a general presentation. Activity detail is a modal; edit/delete are explicit actions. Current Care segment pushes a page and resets selection to Overview on return.

**Actions / decisions:** Choose Care’s Activities control; browse/filter/scroll; open detail; choose edit/delete/availability/reminders or dismiss; if opening reminders, manage reminder separately; Back returns to Care Overview after the Activities page.

**Discoverability / return:** The segment looks like in-page peer selection, yet source confirms a full-page route. Another Activity Library entry lives under Your Space. Whether users expect the list to remain selected or can locate reminders is unmeasured.

**Potential cost / terminology:** Repeated access through two contexts and a segment/page mismatch are confirmed structural facts; resulting confusion is a plausible hypothesis. Activity is an idea/library item, not an actual Recorded Action.

**Strengths:** One activity collection and owner; clear detail actions; explicit reminders handoff; no implicit reminder creation; planning eligibility can be edited without changing the library’s conceptual owner.

**Recommended target journey:** Make the transition type clear at the Activities control, preserve an obvious return to Care and keep saved activity ideas separate from logged actions and reminders. Evaluate one primary library entry with contextual cross-links, without duplicating activity data.

## J3 — Discover shared time

**Intent / expected outcome:** Understand known working hours, unavailable dates, commitments and explicitly shared partner rules; distinguish free/busy/uncertain without inference.

**Current path:** Your Space → Availability. User navigates its sections to personal working rules, manually shared partner rules, exceptions, dates and commitments; edits/deletes supported rules in their owner surface. The page returns to Your Space.

**Actions / decisions:** Choose the section/type, create/edit/delete a rule or commitment, enter dates/times, decide whether partner-shared information was explicitly provided, interpret availability status. No partner availability is generated.

**Discoverability / return:** Availability is in a retained secondary context rather than a permanent dock destination. D5 accepted work establishes supported workflows but not that users can predict their placement or the confidence semantics at first glance.

**Potential cost / terminology:** Free, busy, known and uncertain need stable explanatory cues. Risk is conflating missing information with free time. This is a semantics/design consistency risk, not evidence that current calculations are wrong.

**Strengths:** Explicit entry only; personal and manually shared rules; known commitments and exceptions; uncertainty can be represented; edits remain with canonical Availability ownership.

**Recommended target journey:** Start with a concise state explanation, let users inspect the source of each known/busy interval, label shared rules as user-entered, and preserve uncertainty when inputs are incomplete. Planning may consume only approved availability projections and must not invent partner data.

## J4 — Remember personal information

**Intent / expected outcome:** Add or find a user-authored personal detail and understand that it is stored in About her, with privacy controls respected.

**Current paths:** Quick Actions → Remember something opens the preference editor; save reports the canonical About her destination. Your Space → About her → category → collection/editor provides browsing and management. Care has contextual entry points for relevant personal data.

**Actions / decisions:** Choose quick capture or category-first browsing; select a category/type; enter/edit; save or cancel; return to prior context. Category collections/details are secondary pages and forms/details use modal/page patterns according to complexity.

**Discoverability / return:** Quick capture is direct but begins with a default category; category-first route offers broader context. The exact return behavior differs by entry route. Whether About her language is clear to all users is not established by source.

**Potential cost / terminology:** Multiple entry paths can help capture speed while obscuring the common owner. Confirmed duplication of access paths; comprehension cost is a hypothesis.

**Strengths:** One canonical preference owner, explicit user authorship, category organization, direct quick capture, privacy controls and safe cancel behavior.

**Recommended target journey:** Keep fast capture and full collection browsing, but consistently identify the destination as About her and return to origin on cancel/save when the source task remains relevant. Preserve Cycle data’s independent consent and removal boundaries.

## J5 — Set a reminder

**Intent / expected outcome:** Create the reminder appropriate to an occasion/general task or a specific authored message, later find/edit/cancel it, and understand delivery state.

**Current paths:**

    Calendar → General Reminders
    Quick Actions → General Reminders
    Care entry → General Reminders
    Message Treasury → Message detail → Message-linked reminder editor

**Actions / decisions:** Choose general versus message-linked based on context; enter date/time and reminder content; save/edit/pause/resume/cancel/delete as applicable; distinguish configured reminder from scheduled delivery. Message reminders do not copy message body into reminder or automatically send it.

**Discoverability / return:** General reminders are reached through Calendar, Quick Actions and Care. Message-linked reminders are attached to a message’s details and separately owned. Product/source intentionally preserve two semantic owners. D5 accepted message-linked lifecycle; production delivery remains gated.

**Potential cost / terminology:** Several general entrances and separate message-specific management can make scope unclear. This is an IA clarity question, not a reason to merge repositories or imply delivery is active.

**Strengths:** Contextual message association, separate canonical records, user-authored content, explicit lifecycle controls, private notification content, no automatic sending, production notification gate disclosed.

**Recommended target journey:** Present “general reminder” and “remind me about this message” distinctly at creation; consistently state where each is managed and whether delivery is configured/available. A shared index may be considered only if it preserves ownership and is owner-approved.

## J6 — Organize plans

**Intent / expected outcome:** Create or find a plan, make preparation steps, and navigate timeline/budget/milestones without losing context.

**Current paths:** Today → Your plans or Quick Actions → Plan a moment → plan type. Calendar may open occasions/plans context. Planning overview leads to plan details and nested task/preparation, milestones, timeline and budget. Simple and Special Plan editors differ in presentation.

**Actions / decisions:** Decide new versus existing plan; select type; enter/edit fields; save/cancel; open details; choose a supporting workspace; return through nested routes. Quick Action cancellation may restore source tab/context.

**Discoverability / return:** Planning is a retained secondary context; screen routes maintain a stack separate from four permanent destination navigators. Some detail pages surface profile/Your Space. Whether the distinction between overview and workspace tools is apparent is unmeasured.

**Potential cost / terminology:** Multiple levels and separate editor styles may add orientation load; source confirms hierarchy, but no time/task study was performed.

**Strengths:** Plan types remain explicit; workspaces are related to one canonical plan; back paths and cancel restoration exist; details expose nested work areas.

**Recommended target journey:** Keep the plan as the persistent orientation anchor, expose the next useful preparation action in context, use consistent save/cancel/return rules, and label deeper tools by the plan they affect. Do not flatten or duplicate the canonical plan model without approval.

## J7 — Review recorded actions

**Intent / expected outcome:** Reflect on a genuinely recorded action, correct/delete it when necessary, and distinguish a quick capture from history/insights.

**Current paths:** Today surfaces recent moments; Insights aggregates history and links to goals/reports/history; Your Space → Activity History opens the canonical Recorded Actions page. Today/Agenda completion affordances retain the accepted distinction between demo feedback and actual action creation.

**Actions / decisions:** Choose quick capture, history review, correction/deletion, or aggregate insight; inspect an action; decide whether to correct/delete; return to source. Quick Log is a modal capture; full history is a secondary page; reports remain read-only.

**Discoverability / return:** Several surfaces expose the same canonical history at different levels. Which path best serves “log now” versus “review/correct” is a design question. The D0–D9 acceptance proves data consistency at its accepted scope, not journey preference.

**Potential cost / terminology:** Quick Log, Little moments, Recorded Actions, Insights, and Activity History can describe adjacent concepts. Possible terminology overlap; user comprehension was not studied.

**Strengths:** Canonical records; corrections/deletions propagate; reporting distinguishes unavailable from zero; no false recorded-action claim for unlogged completion; history and capture affordances differ.

**Recommended target journey:** Keep one explicit action capture, one complete history owner and read-only insight projections; label each by intent and make correct/delete available from the record. Never treat silence or an unlogged action as a negative outcome.

## J8 — Manage optional Cycle care (owner-requested supplemental journey)

**Intent / expected outcome:** Decide whether to use Cycle care, control consent and concealment, optionally record/edit/delete personal cycle history, and understand any estimates without implying medical advice or making participation mandatory.

**Current path (source-confirmed):** Care overview contains the Cycle card. When disabled or without consent, the card leads to Cycle settings/decision flow. With enabled consent, the card can open Cycle details/history. The card has a concealment control. Care → Cycle settings provides enable/consent decisions, estimate preferences, preparation-window settings and independent history deletion. Cycle details provide record management. Settings privacy copy points users to Care for Cycle consent, concealment and deletion.

**Actions / decisions:** Choose whether to enable/consent; optionally choose estimates/settings; add or edit a record; review history/details; conceal/reveal Cycle information; independently delete history through its explicit confirmation; return to Care. These actions must remain separate from general settings and other Care data.

**Discoverability / return:** Cycle is currently represented within the Care overview and as its own details/settings pages. A separate Cycle tab or Your Space destination would compete with its optional status and duplicate ways into sensitive information. The appropriate visibility of a minimal entry while disabled is an owner design decision; no desire for always-visible Cycle data is inferred.

**Potential cost / terminology:** The disabled/consent state, ordinary empty state and concealed state must remain distinct and understandable. Whether the current card communicates these distinctions clearly is not established by this source-only review.

**Strengths:** Optional participation; explicit consent; concealment; separate deletion; user-entered records; no inferred cycle state or partner-health interpretation; estimates can be disabled; canonical Cycle owner and Care integration.

**Recommended target journey:** Keep Cycle under Care, with a privacy-safe overview that offers an explicit settings/consent route when disabled and an explicitly concealed summary when hidden. If enabled and visible, offer a clear route to history/record management and a stable separate settings route. Explain estimates as optional and keep record deletion independent. Validate the disabled, consented, concealed, empty, populated and deletion states with approved synthetic data before implementation.

## Cross-journey target principles for D10.5

1. Make destination ownership and current context legible at transitions.
2. Keep contextual shortcuts while preserving a predictable full destination for later management.
3. Use one explicit cancellation/Back contract per interaction class and return to origin where a flow was launched contextually.
4. Distinguish records that are related but canonically separate (occasion/plan, activity/recorded action, general/message-linked reminder, personal/shared availability).
5. Communicate gated/unavailable state at the point of action without suggesting that permission or configuration activates a security-gated capability.
6. Treat all journey costs as unmeasured until safely observed with approved UX research or instrument-free task walkthroughs.
7. Treat Cycle as optional sensitive personal data: keep it in Care, honor consent and concealment, preserve independent history deletion and avoid surfacing details in global actions or unrelated summaries.
