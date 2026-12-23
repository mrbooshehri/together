# D9 Validation Guide

Run from `apps/mobile` on the configured Flutter toolchain:

```sh
rtk flutter test --no-pub
rtk flutter analyze --no-pub
rtk dart format --output=none --set-exit-if-changed .
```

Resolve all failures that are in D9 scope and retain a root-cause list for any blocked result. Do not execute Android `integration_test` commands on the existing emulator.

For runtime acceptance, use the existing visible API 36 emulator and the managed repository-root command `scripts/flutter-dev reload` after valid Dart changes. Verify representative Today, Calendar, Planning, Care, Insights, Your Space and Settings navigation with synthetic/session records only. Read `scripts/flutter-dev logs` for errors. Preserve the package, data, permissions, lock/appearance/calendar preferences and `FLAG_SECURE`.

Build from `apps/mobile` with the supported Pub-enabled Flutter process:

```sh
rtk flutter build apk --debug --flavor together
rtk flutter build apk --release --flavor together
```

The release-mode APK is not a production-signed release. Before any in-place install, verify package identity and signing compatibility. Preserve app data and verify the installed package and owner settings afterward. Do not publicly distribute artifacts.
