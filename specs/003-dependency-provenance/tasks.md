# Tasks: Dependency Integrity and Provenance Acceptance

**Input**: Design documents from `specs/003-dependency-provenance/`.

**Prerequisites**: `plan.md`, `spec.md`, and `research.md`.

## Phase 1: Setup

- [X] T001 Reconcile the existing SEC-008 row, native SQLCipher/OpenSSL signature evidence, Pub lockfile, Android Gradle configuration, and current build inputs into a bounded artifact inventory.

## Phase 2: Foundational

- [X] T002 Record exact current Pub, Maven, Gradle wrapper, NDK, native source and generated artifact versions and acquisition sources without changing resolution configuration.

## Phase 3: User Story 1 — Verify exact locked dependency inputs (P1)

**Independent Test**: Each artifact has exact current and official upstream identity/bytes compared or is explicitly UNRESOLVED with a precise next action.

- [X] T003 Inventory all 101 locked hosted Pub artifacts and attempt one exact official archive-byte comparison; record the pub.dev archive timeout and mark every unverified package UNRESOLVED without retries.
- [X] T004 Enumerate the current 108-coordinate Gradle runtime graph; byte-compare available official Maven Central files and record Google Maven/Flutter source limitations in `specs/003-dependency-provenance/evidence.csv`.
- [X] T005 Review Gradle wrapper, NDK, Flutter, native source and generated-output evidence; preserve accepted SQLCipher/OpenSSL signature provenance and distinguish local traceability from independent publisher/build evidence in `evidence.csv` and `research.md`.
- [X] T006 Review the evidence table for exact versions, original sources, independent verification basis, and honest PASS/UNRESOLVED status; do not infer provenance from lock hashes, TLS alone, or cache contents.

## Phase 4: User Story 2 — Preserve gates and close with precise evidence (P1)

- [X] T007 Update `docs/development/SECURITY_BACKLOG.md`, `docs/development/DEVELOPMENT_PLAN.md`, `PROGRESS.md`, and `docs/development/HANDOVER.md` with the SEC-008 result and exact remaining actions.
- [X] T008 Run one bounded Spec Kit convergence review against the codebase and artifacts; append only directly required gaps if found and stop. F1 was identified and recorded as T009 below.

## Phase 5: Convergence

- [x] T009 Capture the offline AGP 9.1.0 and Kotlin Gradle Plugin 2.4.0 marker-root graph; record each exact resolved coordinate's evidence status and shortest next action in `settings-plugin-graph.csv`. The isolated graph has 112 unique coordinates: 8 reuse exact official byte-match evidence already in `evidence.csv`; 104 remain UNRESOLVED because this offline run used local cache metadata/artifacts only. The real project `--info` output confirms the same two requested marker IDs/versions, while its ordinary `buildEnvironment` task reports no settings-plugin classpath. This is graph evidence, not independent upstream provenance or proof of artifact publisher identity. SEC-008 stays OPEN.
- [ ] T010 Compare the cached AGP 9.1.0 root POM, JAR and Gradle module metadata once against the matching exact artifacts from the declared official Google Maven repository. **Blocked at the official route:** the first direct requests to `dl.google.com/dl/android/maven2/com/android/tools/build/gradle/9.1.0/gradle-9.1.0.{pom,jar,module}` each returned HTTP 404. Do not retry these endpoints or use a mirror. No file-byte comparison or publisher claim is made.
- [x] T011 Compare the cached Kotlin Gradle Plugin API 2.4.0 POM, JAR and Gradle module metadata once against exact official Maven Central artifacts. All three cached files matched one direct official download by SHA-256: POM `d241f5159733ce03a96f9cca2f6561eb6f72ce3c53cd8c39eda7eddb174b0766`; module `1094c511500b7bce8267eb6bc3f35b5731789879af9e53b1a38868cdaf5b8467`; cached `gradle813` JAR `0d7f54bbd1cc368d129894067a93c58f7a580e316797ad581f0374b1f1b532f1`. This establishes byte identity to official repository responses only, not publisher signatures. SEC-008 remains OPEN.
- [x] T012 For unresolved `org.jetbrains.kotlin` coordinates in the settings-plugin graph, compared each locally cached artifact file once with its exact official Maven Central path. All 38 cached POM/module/JAR files across 19 coordinates matched by SHA-256; per-file hashes are recorded in `evidence.csv`, and graph rows show the same status. No endpoint failed or was retried. Byte identity only; no publisher-signature claim. SEC-008 remains OPEN.
- [ ] T013 Compare the cached `androidx.activity:activity:1.8.1` AAR, POM and Gradle module metadata once with the exact official Google Maven paths. **Blocked at the official route:** the first direct requests for each exact AAR/POM/module URL returned HTTP 404. Do not retry these endpoints or use a mirror; no byte-comparison or publisher claim is made.
- [x] T014 Compared the cached `org.jetbrains.kotlin.android:org.jetbrains.kotlin.android.gradle.plugin:2.4.0` marker POM once against each of the declared official Maven Central and Gradle Plugin Portal routes. Maven Central bytes match the cache (SHA-256 `d46a8ef0c9fc163addd36f03e35d20a1597a94910564e8a6f83229e063a267d7`); the Plugin Portal response differs (SHA-256 `9a7e5188efde7a73fe803044dba82ad4596b97557300869a04def0f648675c1f`). Evidence records both. This establishes byte identity to Maven Central only; it does not prove which configured repository populated Gradle’s cache or establish publisher signatures. No URL was retried. SEC-008 remains OPEN.
- [x] T015 Compared the cached `com.google.guava:failureaccess:1.0.2` POM and JAR once against their exact official Maven Central paths. Both files matched one direct response by SHA-256: POM `19ebc6f4bdb4edbb3d07b6ee994f846b54ef295582a9b5634719ffa9f31d03b2`; JAR `8a8f81cf9b359e3f6dfa691a1e776985c061ef2f223c9b2c80753e1b458e8064`. This establishes exact response-byte identity only, not publisher signatures. SEC-008 remains OPEN.
- [ ] T016 Compare one bounded batch of at most five unresolved cached SEC-008 artifact files through exact official routes that have not already failed. Record each result/hash and source limitation, update the graph and authoritative C2 records, obtain independent review, and stop after this batch. Do not retry failed endpoints, substitute mirrors, infer publisher signatures, alter dependencies, accept residual risk, or change the production gate.

## Dependencies and stopping point

- T001 → T002 → T003/T004/T005 → T006 → T007 → T008 → T009; T010–T012 are independent official-source follow-ups. Upstream checks may run independently after the inventory is fixed, but no failed endpoint is retried.
- Stop after each exact artifact comparison or an exact route blocker. Do not reopen C1/C2 lifecycle verification, accept residual risk, or activate production persistence.
