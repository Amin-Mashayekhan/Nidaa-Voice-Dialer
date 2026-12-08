# 0001 — Flutter on four platforms instead of native Android only

**Status:** accepted (2026-12-08)

## Context

The plan (`docs/history/voice-dialer-plan.md`) chose native Kotlin for
Android only. The owner then asked for a Flutter app for Android, web,
Linux and macOS, built to be maintainable and scalable, in English, Arabic
and Persian.

## Decision

- One Flutter code base in a pub workspace with three packages: a pure-Dart
  core, a Flutter library with interfaces and fakes, and a thin runner with
  the platform glue (the same shape as the sibling project "Device Activity
  Auditor", so both are maintained the same way).
- Android keeps everything the plan needed from native code — address book,
  speech recogniser, `placeCall` with SIM choice, emergency check — behind a
  method channel in a few small Kotlin classes, without third-party plugins.
- Web and desktop cannot read an address book or place calls, so they open
  a `.vcf` file and hand numbers to `tel:` links. The capability table
  (`docs/platforms.md`) is the contract.

## Consequences

- The plan's privacy rules, call flow, matcher bars and tests are kept and
  now hold on every platform; the rules are checked in Dart tests that run
  without a device.
- The plan's Robolectric and emulator tests are replaced by fakes-based
  tests in `dialer_lib`; what fakes cannot show (real SIMs, real
  microphones) stays on the manual checklist.
- Plugins with native code are avoided on purpose: fewer supply-chain and
  permission surprises, and the Android manifest stays exactly as written.
