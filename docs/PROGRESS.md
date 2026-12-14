# Progress — Nidaa 0.1.0 (2026-12-08)

Toolchain: Flutter 3.47.9 / Dart 3.13, AGP 9.1, Kotlin 2.4, JDK 17,
compile/target SDK from Flutter, `minSdk` 26.

## Verified (run on this machine, Windows 10)

| Check | Result |
|---|---|
| `flutter analyze --fatal-infos` (whole workspace) | no issues |
| `dart format --set-exit-if-changed` on all source folders | clean |
| `dialer_core`: `dart test` | 81 passed — includes the matcher acceptance test (top-1 96.9%, top-5 99.2%, "nobody" 95.2%) and the call-flow property test (20,000 random sequences, >2,000 calls, never a call without a tap, never a direct call to a special number) |
| `dialer_lib`: `flutter test` | 54 passed — controllers with fakes (start-up, permissions, file import, SIMs, busy retry, leaving the app, diagnostics privacy), translation rules, clock rule, version rule, onboarding and call flows on screen, no overflow in en/ar/fa at 320×568 with text ×2 |
| Reference data (`seed/tool/check_reference.py`) | no errors; the generator recreates the files byte for byte |
| `flutter build apk --debug` and `--release` | built; merged release manifest: READ_CONTACTS, RECORD_AUDIO, CALL_PHONE, READ_PHONE_STATE — **no INTERNET** |
| `DIAL_ONLY=true flutter build apk --debug` | built; merged manifest has **no CALL_PHONE / READ_PHONE_STATE** |
| `flutter build web --no-web-resources-cdn` | built; run in a browser: onboarding in Persian (right to left), privacy agreement, `.vcf` import (5 invented contacts), a misspelled typed name found the right contact, no console errors |
| `flutter build windows` | built (not launched) |
| Icons | generated from one geometry; 512 px icon checked by eye |

## Not verified — needs a device or the owner

- **Android at run time.** The Kotlin bridge compiles but has never run on
  a phone or emulator: permission dialogs and the "denied forever"
  heuristic, reading the address book and its change observer, the speech
  recogniser and its error codes, `placeCall` with a SIM handle, the SIM
  list and labels on API 26–29 (spike A3), `checkRecognitionSupport`.
  The manual checklist (`docs/manual-test-checklist.md`) covers these.
- **Speech quality** (spike A1, recordings M3): no audio test has been run.
  The plan's end-to-end target (90% top-5 on quiet speech) is untested.
- **Matcher speed on a phone.** Desktop AOT: 45.7 ms median for 5,000
  contacts, 394 ms for 20,000 (plan target: 100 ms for 5,000 on a phone).
- **Review tests from commit `792ef60` now pass** (2026-12-14). They had
  been committed ahead of their fixes, which left CI red. Fixed since: the
  restartable matcher isolate (`match_worker_isolate.dart`: injectable
  matcher, a request waiting on a dead isolate is sent once to the new one
  with the last address book, a failure inside a search fails only that
  search) and the 17 screen findings in `screens_review_test.dart`. Also
  fixed: missing imports in `app/lib/src/platform/desktop/desktop_services.dart`
  (every `app` build failed). Results: `flutter analyze --fatal-infos` clean,
  dialer_core 85 tests, dialer_lib 87 tests, debug APK builds as `app.nidaa`
  (channels `app.nidaa/*` checked in the dex), release Windows build gives
  `Nidaa.exe` and starts. macOS and Linux names were changed but not built
  here (no Mac or Linux machine): CI builds them.
  CI itself has still not been seen running.
- **Privacy notice order changed**: Network and Voice come first (what may
  leave the device), then Contacts, so each platform's own line is seen
  without scrolling (a review test reads only what is on screen).
- **About page** shows the developer's contact and support details from
  `packages/dialer_lib/lib/src/app/project_info.dart` (copied from the
  developer's Salaat-Aviny app at their request). Values are copied, not
  opened: there is no link opener, and the Android app has no network.
- **Linux and macOS builds** were not run here (Windows machine). CI has jobs
  for both. The repository now exists (branch `master`), but no CI run has
  been seen from this machine.
- **The release workflow** (`.github/workflows/release.yml`, see
  [release/automatic-releases.md](release/automatic-releases.md)) has never
  run. Checked here: both workflow files parse; the release-notes step was
  run with fake files; the split-per-abi APK names and the merged-manifest
  path it relies on come from a local build. Not checked: the macOS, Linux
  and Windows packaging steps, GitHub Pages deployment, pruning old releases.
- **Web speech** (Web Speech API) and the `cancel` event of the browser's
  file chooser (older browsers do not fire it: the open-file call then
  waits until another file is chosen).
- **Desktop file chooser** (zenity / kdialog / AppleScript) and `tel:`
  hand-off on Linux and macOS.
- Store texts and the privacy policy are drafts with `[OWNER: …]`
  placeholders; the in-app privacy notice also has one (contact address).
- Name and trademark/domain availability (decision 0004).

## For the next reviewer (Fable 5.2)

Places where a second look is most useful, most valuable first:

1. `app/android/.../MainActivity.kt` — permission flow: `statusOf` decides
   "denied forever" from "asked before" + `shouldShowRequestPermissionRationale`;
   one pending request at a time; `onDestroy` answers a pending request.
2. `app/android/.../SpeechSession.kt` and `app/lib/src/platform/android/android_services.dart`
   — one recogniser at a time, destroyed on every end; the Dart side
   subscribes to the speech event channel before `startListening`.
3. `app/android/.../Calls.kt` — SIM id format `component|id`; slot lookup via
   `getSubscriptionId(handle)` (API 30+) or the numeric account id.
4. `packages/dialer_lib/lib/src/state/dialer_controller.dart` — match
   coalescing (`_pendingMatch`), the busy retry timer, disposal.
5. `packages/dialer_lib/lib/src/state/address_book_controller.dart` —
   generation counter against stale loads; quiet reload on change.
6. `packages/dialer_lib/lib/src/screens/home_screen.dart` — notices shown as
   snack bars from listeners; search field cleared when the flow returns to
   Idle with no query.
7. Persian numbers in texts: plural texts show Latin digits ("5 مخاطب");
   decide whether Persian/Arabic digits are wanted there (numbers in phone
   numbers stay Latin on purpose).
8. The release APK is 50 MB because it holds three ABIs; stores that take
   app bundles or split APKs (`--split-per-abi`) give ~18 MB per phone.

Known matcher misses are listed in `docs/decisions/0003-matcher-tuning.md`.

## Departures from the plan

- Flutter on four platforms instead of native Android only — decision 0001.
- System recogniser (opt-in) before an offline engine — decision 0002.
- `READ_PHONE_NUMBERS` (plan, for SIM labels on API 26–29) is not declared:
  spike A3 decides whether it is needed.
- The plan's Robolectric / emulator tests are replaced by fakes-based Dart
  tests; real-device checks stay manual.

## Next steps

1. Owner: `docs/owner-tasks.md` (signing key and GitHub secrets, name
   check in the stores, legal placeholders).
2. Run the manual checklist on two dual-SIM phones and one single-SIM phone.
3. Spikes A1–A4 (plan, step 1); record M3 with consent.
4. Offline speech engine for desktop and as the Android default if A1 says so.
