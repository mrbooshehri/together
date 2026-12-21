# SEC-008 Evidence Review Guide

## Scope and status

Use this guide to review the recorded dependency-integrity results without changing project resolution or retrying unavailable services. The artifact-by-artifact report is [`evidence.csv`](./evidence.csv); decisions and shortest remaining actions are in [`research.md`](./research.md).

## Read-only checks already performed

From the repository root:

```sh
flutter --version
cd apps/mobile/android
./gradlew --offline :app:dependencies --configuration debugRuntimeClasspath
```

These establish the local Flutter SDK revision and exact currently resolved Android runtime dependency graph from the existing Gradle cache. The report records direct byte comparisons made against official Maven Central for the cached files listed there. No application tests, build, install, dependency refresh, or C1/C2 lifecycle workflow is required for this documentation and provenance deliverable.

## Independent source checks

- Pub: the official metadata response for `drift 2.35.4` matched the lock hash, but the official archive request timed out; do not treat that metadata/checksum as an exact-byte comparison or retry the endpoint in this deliverable.
- Maven Central: 62 cached files across 29 current runtime modules plus the Kotlin Gradle Plugin `2.4.0` files were directly fetched once from the official repository and byte-compared.
- Google Maven: the one recorded `androidx.biometric:biometric:1.1.0` AAR request returned HTTP 404. No alternate source or mirror was tried.
- Native inputs: preserve accepted SQLCipher/OpenSSL detached-signature evidence; do not rerun or replace those inputs.
- Wrapper: a Gradle distribution signature was obtained, but verification could not proceed after the Gradle-documented keyserver request timed out. Do not retry without a newly available official key source.

## Acceptance boundary

SEC-008 remains **OPEN** until all mandatory in-scope artifacts have sufficiently independent evidence. No residual risk is accepted here. Production persistence and notifications remain disabled, and the C2 deliverable stops without opening either gate.
