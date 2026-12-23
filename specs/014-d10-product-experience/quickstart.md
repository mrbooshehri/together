# D10.1 Audit Validation

From the repository root:

```sh
rtk git diff --check
rtk git diff --name-only -- apps/mobile/lib apps/mobile/android
rtk scripts/flutter-dev status
rtk adb devices -l
rtk adb shell pm path dev.together.together
rtk adb shell uiautomator dump /sdcard/window.xml
```

Inspect the existing app’s UI hierarchy and package status without tapping UI controls, changing preferences/permissions, opening personal records, capturing screenshots, or changing the installed package. The screenshot restriction is required because `FLAG_SECURE` remains enabled.

Review `ux-audit.md` against current source and accepted D0–D9 records. Confirm all seven scenarios, issue fields/status, existing design strengths, owner decisions and runtime-evidence gaps are represented. Do not interpret passing widget tests as proof of UX quality.

**Stop at D10.1.** D10.2 journey analysis, D10.3 navigation proposals, D10.4 pattern reviews, D10.5 concepts, D10.6 implementation and D10.7 acceptance have not started.
