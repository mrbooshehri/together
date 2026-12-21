# Implementation Plan: Dependency Integrity and Provenance Acceptance

**Branch**: `feat/stage-3.3-c1-domain-foundations` | **Date**: 2026-12-21 | **Spec**: [spec.md](./spec.md)

## Summary

Produce a bounded, reproducible evidence inventory for exact Pub lock entries, Android Maven artifacts used by the current build, and pinned native/toolchain inputs. Compare upstream artifacts or authenticated publisher evidence with the exact current inputs. Preserve the existing SQLCipher/OpenSSL signed-source evidence. This deliverable changes evidence records only; it does not change application code, dependency versions, repositories, mirrors, or security gates.

## Technical Context

**Language/Version**: Existing Flutter/Dart, Gradle/Kotlin, Android NDK and shell build environment.
**Primary Inputs**: `apps/mobile/pubspec.lock`, Pub cache, Gradle configuration and resolved cache, Gradle wrapper, `tools/android/build_sqlcipher_android.sh`, external SQLCipher inputs, generated native manifest, and existing SEC-008 evidence.
**Verification**: Read-only artifact inventory, trusted official upstream metadata/downloads, exact version/hash comparison, existing authenticated source-signature evidence, and targeted non-mutating build-resolution inspection. No application/runtime test is needed.
**Constraints**: Do not update dependencies; add or reconfigure no mirrors; do not rely on same-source checksums alone; do not repeatedly retry endpoints; preserve production persistence and notification gates.
**Scope**: All locked hosted Pub packages and current Android build artifacts, plus pinned source and toolchain inputs that materially contribute to native outputs. Flutter SDK source/build distribution and the host OS/tool installation are reported as provenance limitations when no independent input artifact is pinned.

## Constitution Check

- **Pass — scope**: One SEC-008 evidence deliverable; previous C1/C2 acceptance remains untouched.
- **Pass — security**: Read-only inputs, no dependency changes, no mirror or verification-policy change, no residual-risk acceptance, production persistence/notifications remain disabled.
- **Pass — evidence**: PASS requires exact identity and independent source evidence. Other artifacts remain UNRESOLVED when evidence is unavailable or only cache/mirror-local.
- **Pass — stopping point**: One bounded upstream attempt per service/artifact set, record exact blockers, update required records and stop without C3 or gate activation.

## Inventory and Evidence Method

1. Enumerate `source: hosted` Pub entries and locked hashes; separate SDK/path packages. Compare them to exact official pub.dev archive bytes, with no substitution.
2. Resolve the current Android build dependency graph from existing Gradle metadata/cache. Enumerate exact group/module/version and artifact filename/bytes. Compare against the official repository appropriate to each coordinate. Record artifacts for which no lock or independent source is available.
3. Inventory the Gradle wrapper distribution and pinned NDK version/build outputs. Preserve source archive signature/fingerprint and pinned hash evidence for SQLCipher 4.21.0 and OpenSSL 4.1.1. Compare generated library/packaged APK hashes only as local traceability, not publisher provenance or cross-machine reproducibility.
4. Record each artifact's exact version, existing acquisition source, independent evidence, and PASS/UNRESOLVED disposition. Use a compact evidence report plus rationale for any grouped artifacts.

## Dependencies and Blockers

- **Dependencies**: Existing lockfile, resolved cache/build records, network read access to approved official upstreams, and pre-existing signed SQLCipher/OpenSSL inputs.
- **Blockers**: Any exact artifact unavailable from an official upstream, any inaccessible repository or missing independent attestation, and unpinned Flutter/host toolchain provenance remain unresolved. Do not retry failed upstream requests.

## Project Structure

```text
specs/003-dependency-provenance/
├── spec.md
├── plan.md
├── research.md
├── tasks.md
└── evidence.csv

docs/development/{SECURITY_BACKLOG,DEVELOPMENT_PLAN,HANDOVER}.md
PROGRESS.md
```

**Structure Decision**: Keep evidence in the active Spec Kit feature and cross-reference it from authoritative project records. No app, dependency, lock, Gradle, mirror, native source or gate configuration changes.

## Complexity Tracking

No constitution violations or new abstractions.
