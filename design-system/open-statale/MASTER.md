# openStatale — Design System Master (v2, brand blue)

> Generated with the `ui-ux-pro-max` skill (`--design-system "university student app navy brand modern
> professional friendly"`, variance 6, motion 5, density 5) and adapted to a Flutter mobile app.
> The first, orange "clay" direction is kept in git history (branch `ui-redesign`).
>
> **Page overrides:** before building a page, check `design-system/open-statale/pages/<page>.md`; if it exists,
> its rules override this file.
>
> **Source of truth in code:** `lib/design_system/tokens/`. Keep this file and the tokens in step.

## Personality

Playful but professional: unimia navy as the brand, "trust blue + orange CTA" from the skill, a bento layout
with one blue hero surface per page, frosted glass only on that hero. Personality comes from the hero
gradient, geometric decoration, the progress ring and a touch of orange for grades; the rest stays calm.

## Colour tokens (`AppColors`)

| Token | Light | Dark | Use |
|---|---|---|---|
| background | `#F4F7FB` | `#0B1220` | Page |
| card | `#FFFFFF` | `#131C2E` | Surfaces, login panel |
| foreground / heading | `#0F1B2D` | `#EAF0FA` | Text, titles |
| mutedForeground | `#52607A` | `#9AA8C2` | Secondary text |
| border | `#E3E9F2` | `#22304A` | Hairlines on cards |
| primary / onPrimary | `#0B3D7A` / `#FFFFFF` | `#7DA8F5` / `#0B1220` | unimia navy: buttons, selection |
| primarySoft / onPrimarySoft | `#E6EEFA` / `#0B3D7A` | `#1B2A47` / `#93C5FD` | Secondary buttons |
| accent | `#2563EB` | `#60A5FA` | Links, progress |
| highlight / onHighlight | `#EA580C` / `#0F1B2D` | `#FB923C` / `#0B1220` | Grades, milestones — sparingly |
| heroStart → heroEnd | `#0B3D7A` → `#1D4ED8` | `#12305F` → `#1E3A8A` | Hero gradient |
| onHero / onHeroMuted | `#FFFFFF` / `#C7D7F2` | same | Text on the hero |
| tints | blue, sky, amber, emerald, violet | deep variants | Stat tiles, icon tiles, badges |

All pairs verified: text ≥ 4.5:1, icons ≥ 3:1 (lowest: dark text on orange 4.86:1).

## Typography (`AppTypography`)

Outfit (500–700) for display, titles and numbers; Work Sans (400–700) for everything you read. Bundled in
`assets/fonts/` (OFL).

| Style | Font | Size / line height |
|---|---|---|
| displayLarge | Outfit 700, −0.5 | 32 / 1.15 |
| headline | Outfit 600, −0.3 | 24 / 1.2 |
| title | Outfit 600 | 20 / 1.25 |
| metric | Outfit 600, −0.5 | 30 / 1.05 |
| subtitle | Work Sans 600 | 17 / 1.35 |
| body / bodyStrong | Work Sans 400 / 600 | 16 / 1.5 |
| bodySmall | Work Sans 400 | 14 / 1.45 |
| label / caption | Work Sans 600 (+0.2) / 500 | 13 |

## Surfaces

- **Card**: white, 1px `border`, cool soft elevation (y 6, blur 20, 6%), radius 20.
- **Tinted tile**: pastel fill, no border, no shadow.
- **Hero** (`AppCard.hero`, login header, Home band, splash): gradient + `GeometricBackdrop` (translucent rings,
  dot grid — turn the dots off when content sits top-right). One per page.
- **Glass** (`AppGlass`): blur 15, white 14%, white 20% border; only on the hero, with white text.
- **Bento** (`BentoRow`): tiles of flex 1–3 with equal height, 12px gaps.

## Motion (`AppMotion`)

Press: scale 0.98 in 150ms, release with a light `easeOutBack`. Entrances: fade + small lift, 320ms
`easeOutCubic`, 60ms stagger. Progress ring fills in 900ms. Reduced motion: no scale, no entrance, ring and
skeletons static.

## Screens

- **Login**: blue hero (~42% of the height, shrinks to the logo with the keyboard open) with white logo and
  greeting; a card-coloured panel with 28px top corners overlaps it by 24px and holds title, labelled fields,
  full-width primary button and a privacy hint. White status bar icons.
- **Home**: blue band under the status bar with greeting and two glass tiles (average, CFU ring); below, a bento
  row (exams, last grade with orange badge) and shortcuts.
- **Career**: hero card with the big CFU ring, then a 2×2 bento of tinted stats and the transcript, study plan and
  statistics shortcuts.
- **Statistics**: one white card per chart. One `accent` series on hairline `border` gridlines, grey
  (`mutedForeground`) for context; text never takes the series colour. The selected point's details sit above the
  chart, not in a tooltip under the finger.
- **Profile**: digital student card (hero) with avatar, degree and glass fields for student number, year and
  academic year; then grouped tiles and logout.

## Icons, architecture, anti-patterns

- Remix Icons only via `AppIcons` (`_line` default, `_fill` for the selected tab), forui icons mapped too.
- `design_system/primitives` wrap forui; `components` are cross-flow compositions; `features/<flow>/widgets`
  hold flow-only widgets. Features never import forui or Material directly.
- Avoid: more than one hero per page, glass on light surfaces, orange as a second primary, emoji as icons,
  invented data, placeholder-only labels, motion that ignores reduced motion.

## Pre-delivery checklist

- [ ] Light and dark: text 4.5:1, icons 3:1
- [ ] Touch targets ≥ 44
- [ ] Safe areas and status bar icon colour right on blue and light screens
- [ ] Loading = skeleton, error = retry, empty = friendly message
- [ ] Reduced motion respected
- [ ] Text scale 1.3 without overflow
