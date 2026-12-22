# Research: Integrated Care Completion

## Baseline and evidence

- Baseline is `7757103`, following accepted C4 action-reflection work. Owner's emulator protection in `AGENTS.md` is binding.
- `care_page.dart` watches the canonical session inventory and preference providers. It computes the Overview readiness with the same `InventorySummary` passed into `CareKit`.
- `care_inventory.dart` and the existing Care Kit/Overview tests cover unknown quantity versus zero, threshold readiness, expiry windows and a single-item review count.
- Care Activity details receive `preferencesForCareActivity` results. Existing tests cover explicit context matching, expiry and Cycle visibility gating. Existing Cycle consent tests cover explicit consent, concealment, withdrawal, history deletion and full Cycle deletion; do not repeat already accepted scenarios unless this workflow exposes a defect.
- **Verified integration defect:** Creating a synthetic user-authored About Her “Likes & dislikes” preference with explicit `Everyday care` context, then opening a matching Care activity, did not show the preference card. Both branches of `carePreferenceItemsProvider` filtered all `about.*` categories before the existing context matcher could apply.
- **Bounded correction:** Feed explicitly contextual About Her favorites, likes/dislikes, interests/wishes and boundaries into Care's existing preference projection; keep `about.details` excluded from activity details. Existing explicit-context matching, expiry and Cycle consent/concealment checks continue to decide visibility. No new store or broad personal-details exposure is introduced.
- Care Overview's `care-reminders-entry` callback routes to `openReminders()`, the existing canonical `RemindersPage`; creation/edit tests exercise the shared scheduling definitions and the UI explicitly says delivery is not scheduled. C3 notification implementation acceptance remains gated; actual normal-mode delivery must remain off.

## Decisions

- Reuse current inventory, preference, activity, Cycle and reminder paths. A Care reminder means a reminder explicitly authored by the user after entering the canonical reminder manager from Care Overview; do not add a Care-only reminder type or collection.
- Verify only remaining integrated cross-screen behavior using the installed app and safe host tests.
- Do not use Android integration test commands on the owner emulator. The C4 runner incident removed the app package and local preference state; root `AGENTS.md` now prohibits unsafe runners. Do not uninstall, clear app data, or reset the AVD.
- Avoid screenshots while `FLAG_SECURE` is active. Use normal visible emulator interaction and semantic UI readback.
- No third-party library, service, network permission, persistence gate change, or notification delivery change is justified.

## Acceptance status

The provider/projection correction did not resolve the original route. The confirmed root cause was that `openActivityLibrary()` in `app_shell.dart` constructed `CareActivitiesPage` without `personalDataSession`; the Care → Activities route supplied it. Both routes use the same app-owned Care session and canonical preference source. The generic route now receives that same session and listens to the existing preference/Cycle state. A red/green app-shell regression saves a preference through the About her UI and verifies matching details through both navigation routes. The existing matcher test passes for unrelated context, expired preference and Cycle-specific context while eligibility is absent. The normal installed-app flow also showed the preference through both routes. Synthetic preference and activity records were deleted through Together UI. Feature 008 is accepted at its bounded synthetic workflow scope.

## Open questions

None. The user specified reuse, boundaries, expected workflow and stopping point.
