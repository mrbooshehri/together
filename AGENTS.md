# Agent instructions

Together is an offline-first, privacy-first Flutter application. Work only within the explicitly requested scope. Do not implement production screens without an approved external concept and a dedicated implementation prompt; preserve approved screens and navigation. Stop after the requested task.

Keep domain rules independent of Flutter, storage and platform APIs. Use synthetic data only. Never introduce a backend, AI, telemetry, advertising, tracking, automatic external communications or direct application network access without an explicit architectural decision. Do not add CI, automated release or deployment infrastructure. Never commit secrets or sensitive data.

Select dependencies only when needed, reviewing maintenance, compatibility, license, security and offline behavior. Document decisions and unresolved questions; do not silently finalize encryption, synchronization, license or visual design. Test behavior alongside implementation, use fake clocks and deterministic randomness where appropriate, and run local formatting, analysis and tests when available. Report actual results and limitations. Do not commit, publish or push without authorization.

Local checks once Flutter is configured: `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test`. Definition of done: requested scope implemented, tested, documented, privacy reviewed and limitations disclosed.

Respect calendar read-only defaults, consent and independent removal of sensitive cycle information, and do not treat unlogged actions as failures. Do not recommend medication or interpret partner health. Notifications, widgets and backups must not expose sensitive data by default. Implement and validate encryption and key lifecycle before storing real sensitive data. Keep release operations manual. Document unresolved decisions instead of inventing defaults; use synthetic data for every test and demonstration.

Reuse the approved shared design system for future screens and preserve its visual identity. The Phase 2 Option A shell and navigation are approved; production feature pages and any substantial changes to approved navigation still require individual owner approval and a dedicated prompt.

Together is Android-only. For UI implementation tasks, reuse the existing managed Flutter session and a visible existing Android emulator. Discover ADB device IDs dynamically; do not assume an emulator ID. Reuse a running emulator and session, and after each meaningful valid Dart/UI change run `scripts/flutter-dev reload` and check `scripts/flutter-dev logs`. Use restart when hot reload is insufficient and rebuild only when needed, such as for native platform changes. Capture and inspect synthetic-data screenshots when visual validation is needed. Never launch an emulator headlessly or with `-no-window`; keep its graphical window visible. If an existing AVD is headless, coordinate a safe restart before proceeding. Run one emulator at a time unless simultaneous use is necessary, verify runtime page size for native compatibility work, preserve AVD data/configuration, and never wipe, recreate or delete an AVD. Leave the last-used emulator running with its visible window. If the emulator or managed session is unavailable, report the limitation rather than claiming live verification.

For responsive UI, use the available safe-area width with symmetrical 24 dp page margins; avoid fixed phone content widths and nested horizontal padding. Let content cards and section headers fill their parent, while keeping compact controls intrinsic. Divide two-column grids equally with 12 dp gaps. Verify compact and larger widths, text scaling, and overflow without altering approved styling.

Global modal rule: application-level modal overlays must use the root navigator and cover the entire shell, including the floating navigation dock and global quick-action button. Reuse the shared modal helper for future feature sheets.

Responsive scaling rule: components with scalable text must adapt their vertical geometry at accessibility sizes. Fixed heights and aspect ratios must not produce overflow; semantic calendar columns remain seven-wide while rows grow.

Visual-density rule: responsive accessibility adaptations must preserve compact normal-scale geometry. Calendar row heights adapt to measured text needs and must not stretch to fill available space; overflow tests alone are insufficient for visual acceptance.

Standard complex UI rule: prefer a maintained, appropriately licensed component package when it satisfies Together visual, offline, and accessibility requirements. Parent collections own the default 12 dp gap between related standalone cards.

Calendar modes share one page identity and hierarchy; changing mode changes information granularity, not the surrounding structure. Parent collections own 12 dp gaps between standalone event cards.
