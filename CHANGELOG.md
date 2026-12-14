# Changelog

All notable changes. Versions follow semantic versioning; `versionCode`
in `app/pubspec.yaml` (`+N`) only goes up.

## Unreleased

- Every push to `master` that passes CI publishes a GitHub release with
  Android (APKs, dial-only APK, app bundle), Windows, macOS, Linux and web
  files under fixed names; `releases/latest/download/<file>` always gives
  the newest build. Optional deployment of the web app to GitHub Pages.
- The build number now comes from the release run number (Android
  `versionCode`); the version name still comes from `app/pubspec.yaml`.
- CI runs on `master` (and `main`).
- Application id `app.nidaa` (Android, macOS, Linux); Kotlin package
  `app.nidaa`. MIT licence.
- Names users see follow the brand: `Nidaa.exe` on Windows, `nidaa` on
  Linux, `Nidaa.app` on macOS (test host fixed to match). Android platform
  channels are `app.nidaa/{native,contacts,speech}`.
- About: the developer's contact details, ways to support the project and
  to contribute (each value can be copied). The privacy notice names the
  contact address and tells each platform about itself (no network on a
  computer, no speech where there is none).
- Fixes from review: the matcher isolate restarts after a crash and a
  failure in one search fails that search only; a screen reader can press
  the microphone; speaking clears typed text; two quick taps ask for the
  microphone once; a double tap in the introduction cannot agree to the
  notice; the search field rests during the call steps; settings say when
  no speech service exists and do not show "not allowed" before a
  permission is known; an unreadable typed path gives a message; the star
  and the stop icon reach 3:1 contrast; larger text gets a wider column;
  the font licence is bundled; import messages are whole sentences.
- About، مشخصات تماس سازنده، راه‌های حمایت مالی و مشارکت را نشان می‌دهد. شناسهٔ اپ `app.nidaa` شد و ایرادهای بازبینی رفع شد.
- هر push به `master` که CI آن سبز شود، ریلیزی در GitHub با فایل‌های اندروید، ویندوز، مک، لینوکس و وب منتشر می‌کند؛ لینک‌های `releases/latest/download` همیشه تازه‌ترین نسخه را می‌دهند.

## 0.1.0 — 2026-12-08 (first preview, not published)

### English

- Say or type a name in Persian, Arabic or Latin letters; the right contact
  is found despite spelling variants, honorifics and command words.
- Tap a name to call. Several numbers: choose one. Several SIMs (Android):
  choose one. Emergency and service numbers always open in the phone app.
- Android: reads the phone's contacts; the system speech service, only
  after you turn it on. No internet permission. A "dial only" build without
  the call permission.
- Web, Linux, macOS: open a contacts file (.vcf); calls go to your phone-link
  app. Speech in browsers that have it.
- English, Persian and Arabic screens, right to left where needed; light and
  dark themes; large-text and screen-reader friendly.

### فارسی

- نام را به فارسی، عربی یا لاتین بگویید یا تایپ کنید؛ مخاطب درست با وجود املاهای مختلف، عنوان‌هایی مثل «آقای» و «دکتر» و جمله‌هایی مثل «زنگ بزن به …» پیدا می‌شود.
- با لمس نام تماس بگیرید. چند شماره: یکی را انتخاب کنید. چند سیم‌کارت (اندروید): یکی را انتخاب کنید. شماره‌های اضطراری و خدماتی همیشه در برنامهٔ تلفن باز می‌شوند.
- اندروید: مخاطبان گوشی را می‌خواند؛ سرویس گفتار سیستم فقط بعد از روشن کردن شما. بدون دسترسی اینترنت. نسخهٔ «فقط شماره‌گیر» بدون مجوز تماس.
- وب، لینوکس، macOS: پروندهٔ مخاطبان (vcf.) را باز کنید؛ تماس به برنامهٔ اتصال تلفن شما می‌رود.
- صفحه‌ها به انگلیسی، فارسی و عربی، راست‌به‌چپ در جای لازم؛ پوستهٔ روشن و تیره؛ مناسب متن درشت و صفحه‌خوان.
