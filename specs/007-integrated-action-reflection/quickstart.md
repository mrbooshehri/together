# Validation Quickstart

## Preconditions

- Start from the approved current Android emulator and Together checkpoint without clearing application or emulator data.
- Confirm the application lock remains off and Jalali remains selected; do not change either setting during the workflow.
- Keep `databasePersistenceGateProvider` false and notification delivery disabled. Use one synthetic app session.

## Synthetic workflow

1. Launch the normal Together shell and dismiss the existing first-run orientation if it is shown.
2. Create one synthetic Activity Library definition with a category eligible for the selected personal goal.
3. Create one goal matching that category and reporting period.
4. Use the existing explicit action capture flow to record one action for the activity.
5. Inspect Today, Activity History, Goals, Insights, and Reports. Verify the same effective canonical action appears where applicable and the goal count increases exactly once.
6. Correct the action through the existing History action. Verify the effective content/date/category, preserved action identity and prior correction history, and recomputed dependent projections.
7. Confirm deletion of the correction chain. Verify it is absent from every dependent projection and available history reports a measured zero where no other eligible action exists.
8. Verify the suggestion/plan/Agenda states did not create an action and no relationship score or judgmental copy appeared.

## Focused checks

Run the C4 workflow in the existing installed Together app through ordinary UI interaction. Do not invoke Android instrumentation against this emulator. Automated verification remains isolated on the host:

```sh
cd apps/mobile
flutter test <focused-existing-test-files>
```

Run the directly related Flutter widget/provider suites listed in `research.md` from `apps/mobile`. Use focused analysis and formatting checks for any changed Dart files. If application code changes, hot reload/restart the managed app, inspect runtime logs, then build/install only as needed for final Android acceptance.

## Expected boundary

All records are synthetic and session-only. Do not run Android test runners that may remove Together, clear the installed app's existing data, reset the AVD, enable production persistence, or request notification permissions. At completion, read back lock-off and Jalali settings. Runtime acceptance completed: lock is off and Jalali is selected. Preserve the existing `FLAG_SECURE` behavior. `flutter test integration_test/... -d <owner-emulator>` is prohibited; see root `AGENTS.md` and the incident note in `research.md`.
