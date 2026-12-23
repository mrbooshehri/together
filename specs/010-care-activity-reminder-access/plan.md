# Implementation Plan: Care Activity Reminder Access

**Branch**: `010-care-activity-reminder-access` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

Add an explicit route from Care Activity Details to the existing canonical Reminders page. Reuse the current app-shell callback; do not add a reminder relation, prefill, record mutation, storage or delivery behavior.

## Technical Context

**Language/Version**: Existing Flutter/Dart application
**Primary Dependencies**: Existing Flutter, Riverpod and Together design system; no new dependencies
**Storage**: No changes; reminder records remain owned by existing scheduling state/repositories
**Testing**: Focused host widget test and installed-app workflow on the existing Android emulator
**Target Platform**: Android
**Project Type**: Flutter mobile application
**Performance Goals**: One direct navigation action; no new computation or storage
**Constraints**: Preserve Care preparation notes, canonical reminders and production gates; do not auto-create reminders or request permission
**Scale/Scope**: Care Activity Details → existing Reminders destination

## Constitution Check

- Bounded D6 activity/reminder navigation: PASS.
- Reuse canonical Care and Scheduling owners: PASS; no entity or schema change.
- Privacy and security: PASS; no activity content copied, reminder created, permission requested or delivery activated.
- Verification: focused host coverage and normal installed-app UI, without destructive test runners.

## Research and Design

The approved Phase 3.4.5 Activity Library record says actual planning eligibility and reminder/scheduling integration were deferred. Feature 008 independently accepted Care Kit readiness, contextual preference display and user-authored Care reminders through the existing manager; it remains unchanged. Care Activity Details already shows preparation requirements. The smallest integration is a user-triggered route to that same manager, with no transfer of activity content and no record mutation.

## Project Structure

```text
apps/mobile/lib/app/app_shell.dart
apps/mobile/lib/features/care/care_page.dart
apps/mobile/lib/features/care/care_activities_page.dart
apps/mobile/lib/features/care/care_activity_details.dart
apps/mobile/test/features/care_activities_page_test.dart
apps/mobile/test/shell/app_shell_test.dart
```

**Structure Decision**: Extend existing callback navigation and detail presentation; add no repository, model or screen.

## Stop Point

Stop after the focused test and installed-app navigation pass, reminder state and owner settings remain unchanged, and acceptance records are updated. List deeper activity-linked scheduling and planning-eligibility requirements as remaining; do not start D7.
