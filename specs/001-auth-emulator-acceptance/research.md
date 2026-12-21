# Research: Authentication Emulator Acceptance

## Decisions

- Reuse the existing application lock and Android authentication implementation. Inspection confirms a stored 30-second option, a timer reset on user activity, background concealment independent of the lock, and `FLAG_SECURE` set by the Android activity.
- Retain existing widget/fake-clock evidence for timeout boundaries, authentication state changes, canceled authentication, and lock-off concealment. Do not change those tests or implementation without a reproduced defect.
- Use the already connected API 36 x86_64 / 16 KB emulator and installed app. Preserve application data; only a process restart may be used for persistence readback.
- Do not capture or expose private content. Secure-window protection is not disabled; if it blocks screenshots, record behavior and state through permitted runtime evidence.
- Physical-device authentication, biometric success/failure, and Keystore behavior remain deferred under SEC-020 and SEC-012.

## Alternatives Considered

- Reimplement or redesign authentication: rejected because the feature already exists and passed focused tests.
- Use a new integration-test harness or add dependencies: rejected because existing tests and the installed runtime are sufficient for this bounded verification.
- Clear app data or reinstall to establish a clean state: prohibited by the deliverable and unnecessary.
- Disable secure-window protection for screenshots: prohibited and unnecessary.

No unresolved technical decision or external research is required.
