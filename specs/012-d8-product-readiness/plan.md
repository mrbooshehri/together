# Implementation Plan: D8 Product Readiness Functional Completion

**Branch**: `012-d8-product-readiness` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

Reuse accepted C1–C3 security and synthetic verification evidence. Connect the Settings Calendar status page to the existing Calendar destination, then verify D8 Settings routes and gated disclosures in focused host tests and on the already installed app.

## Technical Context

**Language/Version**: Dart / Flutter (repository-pinned toolchain)
**Primary Dependencies**: Existing Flutter, Riverpod, Android platform channels, Together design system
**Storage**: Existing non-sensitive SharedPreferences owners; canonical personal-data repository is gated
**Testing**: Focused host app-shell tests; managed hot reload and safe read-only ADB UI hierarchy on existing emulator
**Target Platform**: Android API 36 emulator
**Project Type**: Flutter mobile application
**Performance Goals**: No additional work beyond existing routes and settings state
**Constraints**: Synthetic data only; preserve D0–D7, app installation/data/permissions/owner settings; keep persistence and notification delivery disabled; no destructive runner or security bypass
**Scale/Scope**: One Settings route correction and integrated D8 closeout

## Constitution Check

- One active D8 deliverable: PASS.
- Reuse existing canonical settings and accepted C1–C3 evidence: PASS.
- No storage, retention, privacy, permission, or security policy change: PASS.
- No new dependency or settings repository: PASS.
- Focused host and installed Android verification required: PASS (see acceptance status).

## Design

The existing Calendar status page gains one action that selects the existing Calendar destination. Existing source selection, date-system storage, permissions, backup implementations, deletion commands, and production gates are unchanged. See [research.md](./research.md).
