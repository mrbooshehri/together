# SEC-002 Boundary Research

## Accepted evidence reused

The SEC-002 row in `docs/development/SECURITY_BACKLOG.md` records: JVM injected in-memory metadata failure; native AtomicFile recovery after an unfinished synced partial replacement; and emulator force-stop before bytes, after a partial write before sync, and after descriptor sync. Each restart recovered the synthetic encrypted record. These passed checks are preserved and were not repeated.

## Current implementation findings

- `AndroidDatabaseKeyVault.leaveSyntheticEnvelopeWriteAt()` supports `before-write`, `during-write` and `after-sync`. For `after-sync`, it calls `fd.sync()` and leaves the stream open for the process-restart harness. The actual force-stop occurs after sync returns.
- `AtomicFileKeyEnvelopeArtifacts.writeEnvelopeAtomically()` calls `stream.fd.sync()` followed by `atomicFile.finishWrite(stream)`. No injectable operation boundary exists between or inside those calls.
- `DatabaseKeyEnvelopeInstrumentedTest.unfinishedAtomicFileWriteRestoresPreviousCommittedEnvelope()` proves `openRead()` recovery from a closed unfinished write after sync and proves a normal complete commit. It does not interrupt descriptor sync or `finishWrite`.
- The process-restart harness can terminate at named orchestration phases; its existing operation stages are outside the body of the two requested calls.

## Decision

Do not add an exception immediately before/after either call and describe it as interruption within the operation. Do not repeat already accepted boundaries. No safe, deterministic in-operation interruption point is exposed by the current implementation or public Android `AtomicFile` API. A process kill timed around a short synchronous system call would be nondeterministic and could not establish that the call was interrupted while executing. Modifying the production path solely to insert a test pause/fault would introduce an unapproved test seam into the storage security boundary and would still test a pause or modeled failure rather than interruption in the underlying operation.

The public API documents caller-controlled start/finish/fail operations and recovery on `openRead`, but does not document an internal interruption hook: [Android `AtomicFile` reference](https://developer.android.com/reference/android/util/AtomicFile?auto_signin=false). This API review supports the limitation; it is not evidence that the underlying filesystem is power-loss durable.

## Exact unresolved boundaries and shortest next action

1. **Descriptor sync (`FileDescriptor.sync`)** — Unresolved: no deterministic mechanism currently pauses or terminates the process while the call itself is executing. Existing “after-sync” process termination is after return. Next action: provide a separately reviewed, test-only mechanism that can reliably interrupt inside the syscall boundary on the emulator, then reopen and verify prior-or-committed envelope and SQLCipher record integrity.
2. **`AtomicFile.finishWrite` commit/recovery** — Unresolved: no deterministic hook controls termination inside its internal sync/close/rename/recovery steps. Normal commit and unfinished-write recovery are already verified but do not cover interruption during this method. Next action: provide an approved deterministic platform-level fault/interruption method that exercises the actual method internally, then verify reopen state and synthetic record integrity.

Until those actions are possible, SEC-002 remains PARTIAL. No power-loss durability claim is made. Physical-device requirements are unchanged. SEC-008 remains OPEN. Production persistence and notifications remain disabled.
