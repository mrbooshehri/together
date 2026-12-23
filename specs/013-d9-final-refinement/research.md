# D9 Research Decisions

## Decision: Reuse the managed app and host suites

**Rationale:** Repository instructions require the normal visible `scripts/flutter-dev` session and forbid integration runners against the owner emulator. Host Flutter tests can verify state and navigation without touching installed data; runtime workflows use installed app UI and read-only ADB inspection.

**Alternatives considered:** `integration_test` runner on the existing emulator is prohibited because it can remove Together and reset preferences. Emulator reset or reinstall is prohibited.

## Decision: Make app test setup match the workflow under test

**Rationale:** Root-app tests that need a returning-user page must pass through the real optional lock when shown and the approved onboarding completion action when shown. Standalone page tests have no app-shell lock or onboarding owner and should not tap controls they do not mount. Security tests remain explicit.

**Alternatives considered:** Disabling the application lock or changing production defaults in tests would mask the security boundary and is rejected.

## Decision: Treat appearance overlays according to supported interaction lifetime

Theme checks must cover the visible page and overlays in both supported themes. If an open route does not react to theme updates while another route would be needed to change Settings appearance, test the documented interaction contract rather than inventing live modal retheming. Correct a product defect only when an approved requirement or reproducible normal workflow requires it.

## Decision: Keep release-mode build separate from release approval

Build debug and release-mode artifacts using Flutter's supported process. Do not publicly distribute them or claim production signing/security acceptance. Install only artifacts with a compatible signature using an in-place update after confirming the target package and owner state.
