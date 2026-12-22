# Implementation Plan: Local Execution Supervisor

**Branch**: `009-local-execution-supervisor` | **Date**: 2026-12-22 | **Spec**: [spec.md](./spec.md)

## Summary

Add a small Python standard-library CLI and JSON mission manifest. Simulation uses deterministic fake outcomes; real runs invoke `codex exec` with explicit workspace-write and ordinary on-request approvals. The supervisor persists task outcomes and enforces the approved run limits.

## Technical Context

**Language/Version**: Python 3.11+  
**Primary Dependencies**: Python standard library; installed Codex CLI for real runs  
**Storage**: JSON mission and run records  
**Testing**: `python3 -m unittest` with simulated executor  
**Target Platform**: Local development host  
**Project Type**: Repository development tool  
**Constraints**: No network service, application dependency, approval bypass, sandbox bypass, auto-restart, or owner emulator interaction.

## Constitution Check

- One active supervisor deliverable with explicit scope and stopping point: PASS.
- No changes to Together architecture, product behavior, privacy policy, or release boundary: PASS.
- Simulated acceptance before real Codex execution: PASS.
- Workspace-write only and no bypass flags: PASS.

## Project Structure

```text
tools/together_supervisor.py
tools/supervisor/config.json
tools/supervisor/mission.json
tools/test_together_supervisor.py
specs/009-local-execution-supervisor/{spec.md,plan.md,tasks.md}
```

The supervisor remains one small script rather than a framework or service.
