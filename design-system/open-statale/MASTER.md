# openStatale — Design System Master (v3, violet and yellow)

> The third direction, chosen from mockups inspired by Airbnb's app. The earlier blue one is in git history.
>
> **Page overrides:** before building a page, check `design-system/open-statale/pages/<page>.md`; if it exists,
> its rules override this file.
>
> **Source of truth in code:** `lib/design_system/tokens/`. Keep this file and the tokens in step.

## Personality

An app made by students for students: white pages, big heavy titles, one violet for what you can tap and a
yellow greeting with a hand-drawn person. Flat pastel surfaces, hairline borders, almost no shadows.

## Colour tokens (`AppColors`)

| Token | Light | Dark | Use |
|---|---|---|---|
| background / card | `#DDEBFF` / `#FFFFFF` | `#1D304D` / `#1F1C23` | Page, surfaces |
| foreground / mutedForeground | `#1F4B8C` / `#6A6A6A` | `#AFCEFF` / `#A9A3B3` | Text, secondary text |
| border / muted | `#EBEBEB` / `#F4F2F7` | `#332F3A` / `#2A2630` | Hairlines, skeletons |
| primary / onPrimary | `#6D3FD1` / `#FFFFFF` | `#B79BFA` / `#1D1033` | Buttons, selection, progress, charts |
| primaryText | `#6D3FD1` | `#B79BFA` | Violet text and small icons |
| primarySoft / onPrimarySoft | `#ECE4FF` / `#5529B3` | `#35284F` / `#D9C9FF` | Secondary buttons, progress track |
| feature / onFeature / onFeatureMuted | `#6D3FD1` / `#FFFFFF` / `#E9E0FF` | `#5B34B5` / `#FFFFFF` / `#E0D4FF` | The solid violet student card |
| hero | `#FFD95E` | `#E9C351` | Illustrated bands: Home, login, splash |
| mintStrong | `#4DBD9C` | `#62C9A9` | The full mint, for marks in charts |
| artMint / artPeach / artLilac | `#BFE3DA` / `#FFD2C2` / `#E9E0FF` | `#9CC8BD` / `#E8B5A3` / `#C3B2EA` | Behind the drawings; mint also the Career band |
| ink | `#222222` | `#222222` | Text on `hero` and on the art surfaces |
| violet (tint) | `#ECE4FF` / `#5529B3` | `#35284F` / `#D9C9FF` | Default, grades |
| mint (tint) | `#D6EFE8` / `#1C5A4B` | `#1E3B34` / `#A6DDCE` | Done, open |
| peach (tint) | `#FFE4DA` / `#8A3A1E` | `#452A21` / `#FFC2AD` | Variety |
| sun (tint) | `#FFF0C2` / `#6B4E00` | `#40340F` / `#FFDF85` | To do, warnings |
| sky (tint) | `#DDEBFF` / `#1F4B8C` | `#1D304D` / `#AFCEFF` | Variety |

All text pairs are ≥ 4.5:1. `hero` and the art surfaces stay light in the dark theme too, because the drawings
have black lines and see-through bodies: always put `ink` on them, never `foreground`.

## Typography (`AppTypography`)

Figtree (400–800), bundled in `assets/fonts/` (OFL).

| Style | Weight | Size / line height |
|---|---|---|
| displayLarge | 800, −2 | 50 / 1.0, greetings on the bands |
| headline | 800, −0.8 | 28 / 1.15, page titles |
| title | 700, −0.3 | 21 / 1.25, section titles |
| metric / metricLarge | 800 | 34 / 1.05, 68 / 1.0, numbers |
| subtitle | 600 | 17 / 1.35 |
| bodyLarge / bodyStrong | 400 / 600 | 16 |
| bodySmall | 400 | 14 / 1.4 |
| label / caption | 600 / 500 | 13 |

## Surfaces

- **`AppCard`**: flat, 1px `border`, radius 20; or a pastel `tint` without border.
- **`AppCard.raised`**: soft shadow, only for what waits for the student (results, fees). In dark it has a border.
- **`AppCard.solid`**: one per page, for its most important thing.
- **`IllustratedHero`**: the yellow band, about half of the screen, with a panel (28px top corners) below it. It
  grows with the text, and shrinks to the title when the keyboard is open.
- **`ValueTile`** (56px) opens a row with a grade or an icon; **`AppDuotoneTile`** with the icon of a subject.
- Radii: 14 tiles and buttons, 20 cards, 28 panels. Page padding 24.

## Drawings (`AppIllustration`)

Eight drawings from Open Doodles (CC0), recoloured in violet `#A987F7`, in `assets/illustrations/`. Only on Home,
the Career band, login, splash and in empty and error states. They follow the situation, never the course: an exam is `meditating`
when far, `reading` within two weeks, `running` in the last two days (`examDrawing`).

The app icon is the face and book of `reading` on the light `hero` yellow, drawn by `tool/generate_icons.sh` from the
same file.

## Icons (`AppIcons`, `SubjectIcons`)

Phosphor, only through these two classes, forui's icons too: regular by default, fill for the selected tab, bold
for arrows, two-tone for subjects. `courseIcon` picks a subject from the words of the name, then from the
scientific sector, else a book; `courseTint` gives each course its own stable colour.

## Motion (`AppMotion`)

Press: scale 0.98 in 150ms, release with a light `easeOutBack`. Entrances: fade + small lift, 320ms
`easeOutCubic`, 60ms stagger. Reduced motion: no scale, no entrance, static skeletons.

## Screens

- **Home**: what changes or has a deadline. Greeting with the next exam, then the sections bar: it stays
  under the status bar while the page scrolls and switches in place between Oggi, Appelli, Esiti, Avvisi and
  Laboratori. Oggi has results to accept, fees (only when due, only here), upcoming exams, today's lessons and the
  career in short. No links out of the app.
- **Career**: a mint band with `meditating`, a few words on how far the degree is (`careerTitle`) and the
  credits, as tall as the band of Home. Below, the same sticky tabs as Home (`SectionedPage`): Panoramica,
  Libretto, Piano and Esami, the exams of the degree course. Panoramica has no bordered cards: the average with
  its line and where it can go with all 30, the same average or all 18 (dashed, always called an estimate; the
  numbers on a violet tint); the grades as blocks (yellow with honours, the latest in `mintStrong` or full yellow, like its box, bars over 10
  for a grade) with the last exam below, on mint or on sun with honours; the exams still to take as cards with drawings.
- **Charts**: one `primary` series on hairline gridlines, grey for context; text never takes the series colour.
- **Profile**: solid violet student card, then grouped tiles and logout.
- **Login**: the band with greeting and unimia wordmark, the form on the panel. Dark status bar icons.

## Architecture and anti-patterns

- `design_system/primitives` wrap forui; `components` are cross-flow compositions; `features/<flow>/widgets`
  hold flow-only widgets. Features never import forui directly.
- Avoid: gradients and glass, drawings on dark surfaces or tied to a course, more than one solid card per page,
  emoji as icons, invented data, placeholder-only labels, motion that ignores reduced motion.

## Pre-delivery checklist

- [ ] Light and dark: text 4.5:1, icons 3:1
- [ ] Touch targets ≥ 44
- [ ] Safe areas and status bar icon colour right on yellow and plain screens
- [ ] Loading = skeleton, error = retry, empty = friendly message
- [ ] Reduced motion respected
- [ ] 320 points wide and text scale 1.6 without overflow
