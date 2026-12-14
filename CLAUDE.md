# Working on Nidaa (voice dialer)

Read [docs/PROGRESS.md](docs/PROGRESS.md) first: it says what is verified,
what is not, and what a reviewer should look at. The original plan (Persian)
is [docs/history/voice-dialer-plan.md](docs/history/voice-dialer-plan.md);
where this code departs from it, a decision in `docs/decisions/` says why.

## Environment (this machine)

```sh
export PATH="/e/Ermile/tools/flutter/bin:$PATH" ANDROID_HOME='E:\Ermile\tools\android-sdk' JAVA_HOME='E:\Ermile\tools\jdk-17'
```

Flutter 3.47.9 (pinned in CI). Python needs `sys.stdout.reconfigure(encoding='utf-8')`
to print Persian; `-I` ignores PYTHONIOENCODING.

## Rules that must hold (most are checked by tests or CI)

- **No network on Android**: the main manifest never gets INTERNET (CI).
- **The speech service never gets contact names**: no `EXTRA_BIASING_STRINGS` (CI).
- **No call without a tap**: only `ContactTapped` leads to `PlaceCall`; the
  property test in `dialer_core/test/dialer_flow_test.dart` checks it over
  20,000 random event sequences.
- **Special numbers** (emergency, `*`/`#` codes, 3 digits or fewer) always go
  to the phone app, never a direct call (`isSpecialNumber`).
- **Contacts are never written to disk.** Saved: `settings` and `memory`
  (call counts by contact key), both with `formatVersion`; a newer or
  damaged file is set aside, never overwritten.
- **Logs and the diagnostics report hold no names, numbers, queries or paths**
  (`AppLog`, test "diagnostics").
- **Only `SystemClock` reads the clock** (test in `dialer_lib/test/rules_test.dart`).
- **Three languages**: every key in `app_en.arb` exists in `app_fa.arb` and
  `app_ar.arb` with the same placeholders; Persian uses ی ک, Arabic ي ك;
  Arabic plurals have all six forms (tests). Phone numbers are always shown
  left to right with Latin digits (`PhoneNumberText`).
- **Layouts** must not overflow in en/ar/fa at 320 px wide with text ×2
  (`screens_test.dart`).
- `AppInfo.version` equals the version in `app/pubspec.yaml` (test).

## Where things are

- Matching pipeline: `dialer_core/lib/src/text/*` (normalise, command words,
  honorifics, phonetic key, weighted distance) and `matching/*`. Tune with
  `dart run tool/tune_matcher.dart --misses`; measure with
  `tool/bench_matcher.dart` (compile it with `dart compile exe`).
- Call flow: `dialer_core/lib/src/flow/dialer_flow.dart` (pure) and
  `dialer_lib/lib/src/state/dialer_controller.dart` (runs its effects).
- Platform interfaces: `dialer_lib/lib/src/platform/services.dart`; fakes
  beside it. Real ones: `app/lib/src/platform/{android,web,desktop}` and
  `app/android/app/src/main/kotlin/.../{MainActivity,ContactsReader,SpeechSession,Calls}.kt`.
- Developer, contact and support details: `dialer_lib/lib/src/app/project_info.dart`
  (one source for the About page and the privacy notice). App id: `app.nidaa`.
- Translations: `dialer_lib/lib/l10n/app_{en,fa,ar}.arb`; run `flutter gen-l10n`
  in `packages/dialer_lib` after editing (output is committed, CI compares).

## Habits

- Format with `dart format` on source folders only. **Do not run
  `dart fix --apply`** (it has damaged files in a sibling project).
- `flutter analyze --fatal-infos` must be clean; fix infos by hand.
- Never add a dependency with native code to `dialer_lib`; platform code
  belongs in `app`.
- Never commit real contacts. Test data is invented (`seed/`, `test/support`).
- Releases are automatic (`.github/workflows/release.yml`, after a green
  `ci` on `master`). Keep its file names and its `name:` unchanged: README
  links use `releases/latest/download/<file>`, and the run number is the
  Android build number.
