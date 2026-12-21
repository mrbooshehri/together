# Lifecycle Verification Model

This document is a test crosswalk, not a new domain model or policy. Approved canonical rules live in `docs/adr/DECISIONS.md`, `docs/architecture/DATA_MODEL.md`, repository contracts, and the `SECURITY_BACKLOG.md` requirements cited below.

| Persistent repository area | Existing owner and records | Required deletion/retention assertion | Relationship/integrity assertion |
|---|---|---|---|
| Activity definitions | Activity repository; definitions, contexts | Definition deletion removes definition-owned contexts only | Recorded action snapshots remain complete when a referenced definition changes or is deleted |
| Recorded actions | Action repository; immutable action/correction chains | Deleting any version removes its complete correction chain, not unrelated actions | Effective/history reads remain coherent; immutable snapshots and independent plan/action references follow the approved contract |
| Partner preferences | Care repository; preference plus context rows | Deleting a preference removes its owned context rows only | Other preferences and their contexts remain; no orphan context rows |
| Cycle data and consent | Cycle repository; append-only grant/withdrawal events, settings, records | Withdrawal disables processing but retains records; history-only deletion retains consent/settings; full deletion clears records/settings/consent | Every record retains its original consent-event identity; unrelated domains remain intact; failed operations roll back consistently |
| Care inventory | Inventory repository; inventory items | Item deletion removes only the requested item | Cycle and other unrelated records remain |
| Saved ideas | Saved-idea repository; independent ideas | Item deletion removes only the requested idea | Other ideas and unrelated domains remain |
| Reminders and history | Reminder repository; definitions, occurrences, outcome revisions | Occurrence-only deletion is distinct from explicit definition-and-history deletion; correction/history retention follows the approved contract | Plan/message links and unrelated occurrences remain; no orphaned enforced relations |
| Planning and occasions | Planning repository; occasions, plans, steps, dependencies, revisions, milestones, budgets/expenses, inspiration links | Aggregate/child deletion follows ownership; action snapshots and independent history remain where specified | Step/dependency/milestone/budget constraints and retained source identifiers remain canonical; no foreign-key violations |
| Availability | Availability repository; rules, exceptions, known commitments | Each supported row deletion removes only its owned row and keeps other configuration | The configuration snapshot remains coherent after reopen |
| Calendar-source configuration | Calendar source repository; user-controlled source config only | Stored enablement/configuration is the only persistent input; external event content remains transient and unpersisted | Source identities and independent domain rows remain intact |
| Personal goals | Goal repository; goal definitions | Goal deletion removes the goal definition only | Progress remains derived from recorded actions; action rows are not deleted with a goal |
| Personal messages/categories | Message Treasury; custom categories, authored messages, status history, plan inspiration references | Explicit message deletion removes its authored record; sent/archive transitions and custom category retention follow existing command/repository rules | Existing plan inspiration references preserve their documented source identifiers; unrelated messages/plans remain |

## Accepted focused evidence to reuse

- Activity definitions and recorded-action snapshots/correction chains: `apps/mobile/integration_test/storage/activity_action_repositories_test.dart`.
- Partner preferences, Cycle consent/withdrawal/history/full deletion, inventory, and saved ideas: `apps/mobile/integration_test/storage/care_idea_repositories_test.dart`.
- Reminder history, planning, availability, and calendar-source lifecycle: `apps/mobile/integration_test/storage/scheduling_planning_repositories_test.dart`.
- Personal-goal deletion and derived progress: `apps/mobile/integration_test/storage/goals_settings_repositories_test.dart`.
- Message/category/plan-inspiration behavior: `apps/mobile/integration_test/storage/message_treasury_repository_test.dart`.
- Encrypted lifecycle failures, restart safety foundations, and namespace sidecar cleanup: `apps/mobile/integration_test/storage/sqlcipher_lifecycle_test.dart`.
- Portable backup/restore and process-interruption acceptance is already recorded in `apps/mobile/integration_test/storage/portable_backup_test.dart` and the C2/SECURITY_BACKLOG handover evidence; do not rerun it in this scope.

## Lifecycle verification entities

- **Synthetic record**: A record built with fixed synthetic identity/content for a single isolated namespace.
- **Independent sentinel**: A synthetic record in a different repository area used to detect collateral deletion or mutation.
- **Owned child**: A relation row whose lifecycle is controlled by one parent repository aggregate (for example preference contexts or plan steps).
- **Historical snapshot/reference**: Data intentionally retained after definition/record deletion under the approved contract; not necessarily a live foreign key.
- **Lifecycle phase**: Fresh seed, mutation/deletion, reopen/verify, diagnostics review, and namespace cleanup.

## Validation rules

1. Execute each repository's supported operation through its current adapter, not raw table deletion, except for explicit failure injection already used by the tests.
2. Assert expected rows and canonical references via repository reads; assert relational integrity through the database's foreign-key check after affected operations and reopen.
3. Use only synthetic identifiers and values. Log assertions compare against sentinels in test memory; they do not print the sentinel values.
4. Cleanup may remove only the test namespace and its database/key artifacts; no normal application data is a test fixture.
