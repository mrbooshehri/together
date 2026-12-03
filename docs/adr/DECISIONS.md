# Initial decisions

Accepted: Flutter with native extensions where needed; offline-first with no backend or AI; deterministic explainable decision logic; local manual development and validation; design-first incremental UI; analytics describes recorded user behavior only.

Proposed: native read-only calendar integration, encrypted local persistence with platform-protected keys, rolling bounded notification scheduling, discreet notification content and localization separating calendar recurrence from display.

Still deferred: encryption library selection beyond the Stage 3.1 candidate order, backup and recovery details, final name and language, product license, Android release minimum policy, reminder defaults and KPI targets. Visual tokens, typography and shell navigation were initially deferred, then approved and implemented in Stage 1/2 as documented in `docs/design/DESIGN_SYSTEM.md` and `docs/design/DESIGN_APPROVALS.md`.

Rejected: cloud synchronization without an explicit decision, tracking, automated external actions and remote CI/deployment infrastructure.

## Stage 2.2 architecture principles — approved, implementation pending

These ten architecture decisions are approved as direction, not as authorization to migrate the application or to select unverified technologies:

1. **Shared application state and repositories:** application-level state and repository contracts should be shared rather than owned independently by each screen; current feature sessions remain in memory until migrated.
2. **One general activity library:** use one reusable activity-definition library, with contextual Care views rather than a competing Care-only activity-definition system.
3. **Definitions and history are distinct:** reusable activity definitions are not historical action records; logging an action is an explicit separate behavior.
4. **Partner preferences are shared:** preference data is a shared domain capability, with contextual presentation rather than duplicate preference stores.
5. **One scheduling query service:** scheduling queries should be shared across Today, Calendar and Agenda instead of duplicating schedule assembly.
6. **Analytics are derived:** analytics are calculated from explicit recorded actions and known outcomes; do not persist derived metrics without a justified need, and distinguish missing from zero.
7. **Sensitive local data is encrypted:** personal information is intended for an encrypted local database with a reviewed key lifecycle before production use.
8. **Migrate incrementally:** move existing features to shared state and repositories in stages, with verification at each boundary.
9. **Preserve the accepted UI and shell:** data-layer work must retain the approved application shell, navigation and accepted screen designs unless separately approved.
10. **Defer advanced Insights:** additional Insights pages and advanced analytics remain deferred while production data foundations are prioritized.

## Stage 3.1 technology decisions — approved

1. **Riverpod:** use `flutter_riverpod` with manually declared providers; do not add Riverpod code generation for the current scope.
2. **Drift:** conditionally approved for relational persistence, pending successful encryption and native compatibility verification.
3. **Encryption candidate:** evaluate SQLCipher first; retain SQLite3MultipleCiphers as the alternative. The engine is not yet selected for production.
4. **Database key:** use a cryptographically random database key protected by Android platform secure storage, subject to the Stage 3.4 proof and recovery tests.
5. **Appearance:** persist only non-sensitive appearance settings separately through `shared_preferences`.
6. **Backups:** disable automatic backups of personal data. A separately approved backup design would be required to change this.
7. **Key portability:** use device-bound encryption keys; do not silently migrate them to another device.
8. **Application access:** biometric application access control is a separate future control, not a feature supplied by database encryption or secure key storage.
9. **Deletion and recovery:** require explicit personal-data deletion and non-destructive recovery; missing or inaccessible keys must never trigger database deletion or reset.
10. **Delivery:** implement incrementally behind security gates; sensitive personal data cannot be persisted before the encryption, key lifecycle, backup and deletion gates pass.

The product is now **Android-only**. Flutter remains the application framework, with Kotlin for future Android-specific integrations. The existing iOS scaffold is retained but inactive and is not part of active development, release requirements or verification gates.

Riverpod and separate appearance storage are approved for Stage 3.2. Drift, SQLCipher/SQLite3MultipleCiphers and Android secure key storage remain gated by Stage 3.4 verification; encrypted persistence and secure key management are not implemented.

## Stage 3.2 — application state and appearance (implemented)

`flutter_riverpod` 3.5.0 and `shared_preferences` 2.5.6 resolved from the official pub.dev registry without authentication. Riverpod code generation was not added. `ProviderScope` now owns the application provider graph; the shell reads one `ApplicationSessions` instance containing the existing Agenda, Care, Cycle, inventory, preference, activity and goal session owners, the shared demo configuration/clock and the optional Insights demo fixture. The shell publishes session mutations by advancing a provider revision while retaining the same session objects. Page-local filters, selection, scroll, form and animation state remain widget-owned.

Only the non-sensitive appearance mode is stored through `SharedPreferencesAsync`. Missing or invalid values and read failures fall back to System; theme changes apply immediately, and write failures do not roll back the active theme or escape to the UI. Personal sessions, demo records, cycle consent and all other sensitive data remain memory-only. Android-specific platform plugin native-library alignment still requires later 16KB page-size verification.

Drift, SQLCipher/SQLite3MultipleCiphers and Android secure key storage remain gated by Stage 3.4 verification; encrypted persistence and secure key management are not implemented. `CareActivitySession` is not a general activity repository; Care preferences are not exposed through a shared preferences repository; Today/Calendar/Agenda do not use one production scheduling query service; and Insights has no production action logger/source. These remain Stage 3 integration goals, not delivered capabilities.
