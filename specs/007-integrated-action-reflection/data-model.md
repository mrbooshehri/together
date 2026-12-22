# Existing Data Model: Integrated Action Reflection

This deliverable introduces no entity, field, repository, or migration. The existing canonical entities below define the acceptance invariants.

## Activity Definition

- Stable activity ID, user-authored name/category/contexts, definition lifecycle and creation/modification instants.
- Owned by the existing Activity Library session/repository boundary.
- Editing or deleting a definition does not rewrite a previously recorded activity snapshot.

## Recorded Action and Correction History

- Stable action ID, activity-definition reference when available, original local date/time-zone provenance, recorded instant, origin, immutable activity snapshot, and optional user-entered action note.
- A correction appends a version linked to the prior version. Effective history exposes one current action per chain while retaining its prior versions.
- Explicit deletion removes the whole correction chain. It does not infer a replacement action or remove unrelated actions.

## Personal Goal and Derived Progress

- Stable goal ID, title, target count, cadence, optional category, status, and creation instant.
- Progress is derived from effective actions eligible for the goal's own time window and creation boundary. Paused goals are not reported as measured progress.
- No stored counter or generated action exists; changes to effective action history recalculate dependent progress.

## Reflection Projections

- Today, History, Goals, Insights, and Reports present derived views of the canonical sessions.
- Available empty history is measured zero. Loading, error, or unavailable history is not zero.
- Suggestions, plans, Agenda completion and generic demo fixtures are not Recorded Actions.
