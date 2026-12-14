# Platforms

What each platform can do. Screens read `PlatformCapabilities`; anything a
platform lacks is hidden, not greyed out.

| Capability | Android | Web | Linux / macOS | Windows |
|---|---|---|---|---|
| Contacts | system address book (`READ_CONTACTS`), re-read on change | `.vcf` file, in memory, forgotten when the page closes | `.vcf` file; the **path** is remembered and re-read at start | as Linux |
| File chooser | — | browser `<input type=file>` | zenity / kdialog; AppleScript on macOS; else a typed path | PowerShell dialog |
| Speech | system `SpeechRecognizer` (opt-in notice; API 33+ checks the language first) | Web Speech API where the browser has it (opt-in) | none (typing) | none |
| Calls | `TelecomManager.placeCall` with the chosen SIM (`CALL_PHONE`); else `ACTION_DIAL` | `tel:` link | `tel:` via `xdg-open` / `open` | `tel:` via `url.dll` |
| SIM choice | yes (`READ_PHONE_STATE`); unknown → the system chooses | — | — | — |
| Emergency check | `TelephonyManager.isEmergencyNumber` + shared rules | shared rules | shared rules | shared rules |
| Run-time permissions | yes, asked at the moment of use | browser asks for the microphone | — | — |
| Saved data | files in the app's support folder | `localStorage` (`nidaa.*`) | support folder | support folder |
| Network | **none** (no INTERNET permission in release) | the page itself is downloaded; nothing is sent after | none by the app | none by the app |

## Android builds

- **Full** (default): `CALL_PHONE` and `READ_PHONE_STATE` let the app place
  the call itself and offer the SIM choice.
- **Dial only**: `DIAL_ONLY=true flutter build apk` (or `-PdialOnly=true`).
  The overlay `app/android/app/src/dialOnly/AndroidManifest.xml` removes both
  permissions; every number opens in the phone app. The app finds out at run
  time which permissions it declares, so one code base serves both.
- `minSdk` 26 (Android 8). Debug and profile builds carry INTERNET only for
  the Flutter tool.

## Known limits

- iOS is not a target (no API lets an app place a call without the dialer,
  nor read the SIMs).
- Desktop speech needs an offline engine (Vosk or sherpa-onnx) and the
  spike A1 to choose one; see [decisions/0002](decisions/0002-speech-engine.md).
- A web page cannot know whether a `tel:` link was handled.
- Desktop computers place no calls themselves, even with a SIM or LTE
  modem: Windows, macOS and Linux offer no standard voice-call API for such
  modems (most laptop modems carry data only). The `tel:` link goes to the
  app the user set up for phone links: Phone Link with an Android phone
  (Windows), an iPhone through FaceTime (macOS), KDE Connect or a SIP
  softphone (Linux).

## Release files

Every push to `master` that passes CI publishes a GitHub release with fixed
file names, so `releases/latest/download/<name>` always gives the newest
build. See [release/automatic-releases.md](release/automatic-releases.md).
