# Nidaa brand guide

## Name

**Nidaa** (Persian ندا, Arabic نداء) means "a call, a calling out". It fits
an app where you say a name aloud and a call is made.

> Not checked: trademark and domain availability for "Nidaa". The owner must
> check both before launch.

## Tagline

| Language | Tagline |
|---|---|
| English | Say a name. Make the call. |
| Persian | اسم را بگو، تماس بگیر. |
| Arabic | قل الاسم، واتصل. |

## Colours

| Name | Hex | Use |
|---|---|---|
| Nidaa indigo | `#4338CA` | The icon tile, primary colour, theme colour |
| Ink | `#1E1B4B` | Text on light backgrounds, dark surfaces |
| Signal amber | `#F59E0B` | The accent. One small thing per screen, no more |
| Paper | `#FFFFFF` | The bubble on the tile |
| Mist | `#C7D2FE` | The mark on dark backgrounds |

## The mark

- The **speech bubble** is a person saying a name.
- The **five bars** are the voice.
- The **amber middle bar** is the moment the name is caught.

The full icon is the white bubble on the indigo tile, with indigo bars and an
amber middle bar. The mark alone (bubble and bars, no tile) comes in indigo
for light backgrounds and in mist for dark ones. The tail never mirrors, not
even in right-to-left layouts.

## Clear space and minimum size

- Keep clear space around the mark equal to about one quarter of the
  bubble's width.
- Do not show the mark smaller than 16 px, or the full icon smaller than
  32 px on screen. Below that, use the tile alone.

## Do and don't

Do:

- Use the files in `brand/` as they are.
- Put the mark on indigo, ink, white or paper backgrounds.
- Use the mist version on dark backgrounds.

Don't:

- Stretch, rotate, recolour or outline the mark.
- Change the bar count, heights or the amber bar's place.
- Mirror the tail.
- Put the amber bar on an amber or yellow background.
- Add shadows or gradients.

## Files

In `brand/`:

- `icon.svg`, `icon-1024.png`, `icon-512.png`: the full icon.
- `mark.svg`: the mark alone, transparent, indigo.
- `mark-dark.svg`: the same in mist, for dark backgrounds.
- `mark-512.png`: the mark alone as a picture.
- `feature-graphic-1024x500.png`: the Play Store feature graphic (mark on
  indigo, no text).

Platform icons are generated into `app/android`, `app/web`, `app/macos`,
`app/windows` and `app/linux/runner/nidaa.png`.

## How to regenerate

The geometry and colours live in
`packages/dialer_lib/lib/src/ui/brand.dart`. The in-app mark (`BrandMark`)
and the icon generator both draw from it. After a change there, run:

```
cd app
dart run tool/make_brand_assets.dart
```

It overwrites the generated files and nothing else.
