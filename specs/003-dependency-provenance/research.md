# SEC-008 Artifact Provenance Findings

**Baseline**: `18acf7f`  
**Reviewed**: 2026-12-21  
**Inventory**: `evidence.csv` (exact versions and artifact-by-artifact disposition)

## Findings

### Pub

`apps/mobile/pubspec.lock` contains 101 hosted packages with exact versions and SHA-256 values and labels `https://pub.dev`; `.dart_tool/package_config.json` resolves their local source trees beneath `.pub-cache/hosted/pub.dev`. The Pub archive hash files in the local cache are not independent provenance. The official pub.dev version metadata request for `drift 2.35.4` returned version `2.35.4` and `archive_sha256` equal to the lock value `3eafa443c385724806a8648129583b4b140b7472f3feb6d1f321bdcf0fc853d4`, but the one direct request for its official archive timed out while reading bytes. No exact Pub archive was byte-compared. All 101 hosted entries are therefore **UNRESOLVED**. Do not retry the archive endpoint in this deliverable. Shortest next action: when that official archive route is available, fetch each exact locked archive once and compare it with its lock hash and cached package tree.

The repository path package `lucide_icons_flutter` is project-owned and tracked in this repository; it is not an external publisher artifact. Eight Pub SDK entries inherit Flutter SDK provenance and are listed separately.

### Maven

The current offline Gradle runtime graph resolves 108 exact module coordinates. A one-pass direct fetch from official Maven Central byte-matched every cached file for 29 runtime modules (62 JAR/AAR/POM/Gradle-module files); the Kotlin Gradle Plugin `2.4.0`'s JAR, `.module`, and POM also matched direct official Maven Central bytes. Exact file hashes are recorded in `evidence.csv`. This establishes byte identity to the official repository response; it does not claim publisher PGP signatures.

The current runtime graph also contains 75 AndroidX coordinates from Google Maven and four Flutter engine coordinates. Their exact versions and cached files are in `evidence.csv`, all **UNRESOLVED** because no exact upstream byte comparison or independent authenticated checksum was established. The single direct Google Maven request for `androidx.biometric:biometric:1.1.0` at its expected AAR path returned HTTP 404. No retry or alternate mirror was attempted. Shortest next action: obtain the exact Google Maven artifact bytes through the approved official repository route and compare each artifact used by the build with the Gradle cache.

`settings.gradle.kts` currently selects Android Gradle Plugin `9.1.0` and Kotlin Android plugin `2.4.0`. Earlier SEC-008 text naming AGP `8.11.1` does not match the baseline project configuration. The Kotlin plugin root files are verified; the AGP `9.1.0` artifact, both plugin marker artifacts, and the complete AGP/Kotlin build-tool transitive graphs remain **UNRESOLVED**. No Gradle lockfile or dependency-verification metadata is checked in, and the offline application runtime report does not include the settings-plugin dependency closure. The evidence table records each exact direct plugin coordinate and this precise graph limitation; it does not invent transitive versions.

### Gradle and Flutter build tools

The wrapper pins `gradle-9.3.1-all.zip`, but has no `distributionSha256Sum`. The official distribution `.asc` was obtained. The official Gradle keys page documents primary fingerprint `EA96F38569C044AAEF7FCF732887F479B0B9771A`; an official-page extraction attempt did not yield a key block, and the Gradle-documented keyserver request timed out once. The cached 9.3.1 distribution signature could not be verified and remains **UNRESOLVED**. Shortest next action: obtain the Gradle key block from its official keys page (or verify the official Gradle key material independently), confirm its fingerprint, and verify the already retrieved signature against the cached distribution and wrapper JAR.

Flutter `3.47.7` is a clean local Git checkout at `abaf9c523780a608bd46686fd5e53740a07077f8`, with origin `https://github.com/flutter/flutter.git`. The official Flutter Linux stable release manifest lists the same exact version and commit. The Flutter SDK source checkout is **PASS** for source revision identity. Flutter engine/runtime build artifacts remain **UNRESOLVED**: their independent exact-byte provenance was not established. The NDK `28.2.13676358` (r28c) is pinned in the build config and manifest and has local `source.properties`, but the installed NDK package bytes were not authenticated against an official package; it remains **UNRESOLVED**.

### Native crypto inputs and outputs

Existing acceptance evidence is preserved for SQLCipher `4.21.0` and OpenSSL `4.1.1`: pinned archive SHA-256, valid detached signatures, and approved primary/signing-key fingerprints. These source inputs remain **PASS**; they were not re-downloaded or reverified. The generated `libsqlcipher.so` files have local build-manifest hashes and are traced to the signed source inputs, NDK revision, compiler, flags, and `SOURCE_DATE_EPOCH`; this is same-host build traceability only. Independent build provenance or cross-machine reproducibility is not established, so generated outputs remain **UNRESOLVED** for that criterion.

## Disposition

SEC-008 remains **OPEN**. Central Maven byte identity and the specified native source signatures pass at their recorded boundaries; unresolved Pub archives, Google Maven artifacts/build plugins, Gradle distribution authentication, NDK package bytes, Flutter engine artifacts, and independent native-output provenance prevent full acceptance. This report accepts no residual risk and does not change any other gate.

## Settings-plugin graph follow-up — 2026-12-22

The actual Android build's `--info` output confirms requests for `com.android.application:9.1.0` and `org.jetbrains.kotlin.android:2.4.0`. The real project's `buildEnvironment` task reports `classpath / No dependencies`: it reports project buildscript dependencies and does not expose the settings `pluginManagement` classpath.

To enumerate exact roots without network access or repository edits, an isolated temporary Gradle build resolved the two exact plugin marker coordinates through the same declared `google()`, `mavenCentral()`, and `gradlePluginPortal()` repositories with `--offline`. Its reproducible component inventory is `settings-plugin-graph.csv`: **112 unique group/artifact/selected-version rows**, including both markers and their transitive closure. The isolated build did not alter application build files or dependency resolution.

Eight rows reuse exact coordinate/version official byte-match evidence already present in `evidence.csv`. The other **104 rows remain UNRESOLVED**: this operation resolved from the local Gradle cache and did not establish independent upstream bytes or publisher identity. The isolated classpath report is an offline reconstruction from the exact markers, not direct introspection of Gradle's internal settings-plugin classloader. The next safe action is an exact official-source byte comparison per unresolved artifact, using only approved official routes; do not retry an endpoint already recorded as failed or use a mirror. This graph follow-up changes no dependency, lock, verification policy, residual-risk acceptance, or production gate.

## Exact settings-plugin artifact follow-up — 2026-12-22

The first direct official Google Maven requests for the exact AGP `9.1.0` root POM, JAR and Gradle module URLs each returned HTTP 404. Those endpoints were not retried. The local artifacts remain unresolved; this result does not establish that the coordinate is absent from every approved source.

The exact Kotlin Gradle Plugin API `2.4.0` POM, Gradle module metadata and cached `gradle813` JAR each matched a single direct official Maven Central download. A follow-up compared all 38 locally cached POM/module/JAR files across the remaining 19 unresolved `org.jetbrains.kotlin` graph coordinates; every file matched its single direct official Maven Central response by SHA-256. Per-file hashes are recorded in `evidence.csv`. This establishes byte identity to those official repository responses only; it is not publisher-signature evidence.

For `androidx.activity:activity:1.8.1`, the first direct official Google Maven requests for its cached AAR, POM and module metadata each returned HTTP 404. Those endpoints were not retried. For the Kotlin Android plugin marker `2.4.0`, one direct Maven Central response matched the cached POM by SHA-256, while one direct Gradle Plugin Portal response differed. The differing response and both hashes are recorded; no cache corruption or tampering inference is made, and the original cache repository is not authenticated. The plugin graph now records **29 PASS and 83 UNRESOLVED** coordinates. Pub archives, Google Maven/AGP artifacts, Gradle authentication, NDK/Flutter engine and independent native-output provenance remain unresolved. SEC-008 stays OPEN. No build configuration, dependency, lockfile, verification policy, residual-risk disposition or security gate changed.
