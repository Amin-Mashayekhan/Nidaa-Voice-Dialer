# Automatic releases

`.github/workflows/release.yml` publishes a GitHub release for every push to
`master` (or `main`) whose `ci` run passed. It can also be started by hand
(Actions → release → Run workflow).

## What a release holds

The file names never change, and the newest release is marked **Latest**,
so these addresses always serve the newest build:

```
https://github.com/<owner>/<repo>/releases/latest/download/<file>
```

| File | What it is |
|---|---|
| `Nidaa-android-arm64.apk` | Android, almost every phone sold since 2017 |
| `Nidaa-android-armv7.apk` | Android, older 32-bit phones |
| `Nidaa-android-x64.apk` | Android emulators and x86 tablets |
| `Nidaa-android-dial-only-arm64.apk` | Android without `CALL_PHONE` / `READ_PHONE_STATE` (every number opens in the phone app) |
| `Nidaa-android.aab` | app bundle, for stores that take one |
| `Nidaa-windows-x64.zip` | Windows 10/11; unzip and run `voice_dialer.exe` |
| `Nidaa-macos.zip` | macOS 11+, one app for Apple silicon and Intel; not signed |
| `Nidaa-linux-x64.tar.gz` | Linux x64 (GTK 3); unpack and run `Nidaa/voice_dialer` |
| `Nidaa-web.zip` | the web app for the root of any static host |
| `SHA256SUMS.txt` | checksums of the files above |

With `DEPLOY_WEB_TO_PAGES=true` the web app is also deployed to
`https://<owner>.github.io/<repo>/`, which likewise always shows the newest
build.

## Version numbers

- The version name comes from `app/pubspec.yaml` (`version: 0.1.0+1` →
  `0.1.0`). Change it there when a release deserves a new number; the
  `AppInfo.version` test keeps the app's About screen in step.
- The build number is the release workflow's run number. It only grows,
  so each Android build installs over the one before. Flutter turns it into
  the APK `versionCode`; the APKs, being split per ABI, add an offset
  (armv7 1000, arm64 2000, x64 4000), the app bundle does not. So a phone
  with a GitHub APK will not take a store build made from the app bundle
  of a similar run: give stores one kind of file (the APKs, or the bundle),
  not both. Do not rename the workflow file or its `name:`: that restarts the
  count and newer builds would no longer install over older ones.
- The tag is `v<version>-build.<number>`, e.g. `v0.1.0-build.12`.

## Setup (repository owner, once)

All in the repository on GitHub, **Settings**:

1. **Actions → General → Workflow permissions**: leave the default; the
   workflow asks for `contents: write` itself.
2. **Secrets and variables → Actions → Secrets** (Android; without them the
   release has no Android files):
   - `ANDROID_KEYSTORE_BASE64`: the upload keystore (`.jks`) as base64.
   - `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
   Fix `applicationId` before the first signed build: phones treat another
   id as another app.
3. **Variables** (optional):
   - `DEPLOY_WEB_TO_PAGES` = `true` to deploy the web app to GitHub Pages;
     then **Settings → Pages → Source: GitHub Actions**. Pages on a private
     repository needs a paid GitHub plan.
   - `WEB_BASE_HREF`: only for a custom domain (`/`); default `/<repo>/`.
   - `KEEP_BUILD_RELEASES`: e.g. `20` to keep only the newest 20 build
     releases. Empty keeps all. Releases whose tag has no `-build.` (made
     by hand) are never removed.

## Limits

- **Installed apps do not update themselves.** Only the links move to the
  new build. The Android app has no internet permission by design, so it
  cannot check for updates; stores (or installing the new file) do that.
- **Desktop builds are not signed.** macOS shows a Gatekeeper warning (first
  start: right-click → Open) until the app is signed with a Developer ID
  and notarised (paid Apple Developer account). Windows SmartScreen warns
  until the zip's exe is signed with a code-signing certificate.
- **Computers place no calls themselves**, even with a SIM or LTE modem;
  see [platforms.md](../platforms.md#known-limits).
- A newer push cancels a release still being built (`concurrency`).
- A failed platform job stops the release, so a "Latest" release always
  has every file (Android excepted while its secrets are missing).
