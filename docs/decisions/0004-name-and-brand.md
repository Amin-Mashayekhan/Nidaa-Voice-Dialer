# 0004 — Name and brand: "Nidaa"

**Status:** accepted by the owner on 2026-12-14 (name Nidaa, application id
`app.nidaa`)

## Decision

- **Name:** Nidaa — Persian «ندا», Arabic «نداء»: "a call, a calling out".
  Short, the same idea in all three languages, easy to say to a speech
  recogniser, and not a word that describes a generic function (stores
  reject names like "Voice Dialer").
- **Tagline:** "Say a name. Make the call." / «اسم را بگو، تماس بگیر.» /
  «قل الاسم، واتصل.»
- **Mark:** a speech bubble holding five voice bars; the middle bar amber.
  Colours: indigo #4338CA, ink #1E1B4B, amber #F59E0B. Full guide:
  [docs/brand/brand-guide.md](../brand/brand-guide.md).
- One geometry source (`dialer_lib/lib/src/ui/brand.dart`) feeds both the
  in-app mark and every icon (`app/tool/make_brand_assets.dart`).
- Everything a user or the system sees carries the brand: application id
  `app.nidaa`, Kotlin package `app.nidaa`, platform channels
  `app.nidaa/{native,contacts,speech}`, `Nidaa.exe` (Windows), `nidaa`
  (Linux, lower case by custom), `Nidaa.app` (macOS).
- Dart package names stay neutral (`voice_dialer`, `voice_dialer_workspace`,
  `dialer_core`, `dialer_lib`): no user ever sees them, they describe what
  the code does, and renaming them would touch every import for nothing.
- The application id must never change after the first store upload: it is
  how stores and phones know the app, and saved settings live under it.

## Not checked

Trademark registrations, existing apps with the same name in Cafe Bazaar,
Myket, Google Play and the App Store, and domain names. "Nidaa"/«ندا» is a
common word and a common given name; a similar app name may exist. The
owner checks before the first upload; a rename is cheap now and expensive
after.
