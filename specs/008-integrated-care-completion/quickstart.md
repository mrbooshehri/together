# Quickstart: Integrated Care Completion

## Safe host checks

From `apps/mobile`, run focused tests for Care Overview, Care Kit, Care Activities, Care preferences, Cycle consent, and Reminders. Never pass the owner emulator to any test runner. Existing accepted Cycle and inventory evidence may be reused when the exact criterion is already covered.

## Installed app workflow

1. Reuse the visible emulator and managed `scripts/flutter-dev` session. Confirm Together is installed. Preserve the existing lock/calendar preferences and do not clear app data.
2. Open Care → Care Kit. Add or edit a synthetic inventory item with an explicit minimum, quantity, and expiry. Return to Care Overview and verify the summary reflects the same item. Distinguish an uncounted quantity from zero and inspect threshold/expiry labels.
3. Open About Her from Care Overview and save one synthetic, explicitly authored preference with a known Care context and expiry. Open Care → Activities, select a matching activity, and inspect its detail for the preference and neutral context copy. Confirm nonmatching/expired content is not presented as applicable. Reuse accepted Cycle consent/concealment tests; do not expose hidden Cycle context.
4. Open Care reminders from Care Overview. Create one synthetic general reminder, edit it and disable or delete it through the existing canonical manager. Verify its saved state and visible “Delivery not scheduled” wording. Do not request notification permission or expect delivery.
5. Review managed Flutter logs for runtime errors. Do not capture a screenshot or disable `FLAG_SECURE`.

## Expected boundary

Normal personal-data persistence and notification delivery remain disabled. The workflow is session-only. Do not uninstall Together, clear app data, reset the emulator, use unsafe test runners, or modify owner preferences during cleanup.
