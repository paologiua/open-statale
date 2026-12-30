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
| background / card | `#FFFFFF` / `#FFFFFF` | `#151317` / `#1F1C23` | Page, surfaces |
| foreground / mutedForeground | `#222222` / `#6A6A6A` | `#F3F0F7` / `#A9A3B3` | Text, secondary text |
| border / muted | `#EBEBEB` / `#F4F2F7` | `#332F3A` / `#2A2630` | Hairlines, skeletons |
| primary / onPrimary | `#6D3FD1` / `#FFFFFF` | `#B79BFA` / `#1D1033` | Buttons, selection, progress, charts |
| primaryText | `#6D3FD1` | `#B79BFA` | Violet text and small icons |
| primarySoft / onPrimarySoft | `#ECE4FF` / `#5529B3` | `#35284F` / `#D9C9FF` | Secondary buttons, progress track |
| hero | `#FFD95E` | `#E9C351` | Illustrated bands: Home, login, splash |
| mintStrong | `#4DBD9C` | `#62C9A9` | The full mint, for marks in charts |
| artMint / artPeach / artLilac / artSky | `#BFE3DA` / `#FFD2C2` / `#E9E0FF` / `#CFE3FF` | `#9CC8BD` / `#E8B5A3` / `#C3B2EA` / `#A9C6EC` | Behind the drawings; the bands of Career, Lessons, Profile and Libraries |
| ink | `#222222` | `#222222` | Text on `hero` and on the art surfaces |
| violet (tint) | `#ECE4FF` / `#5529B3` | `#35284F` / `#D9C9FF` | Default, grades |
| mint (tint) | `#D6EFE8` / `#1C5A4B` | `#1E3B34` / `#A6DDCE` | Done, open |
| peach (tint) | `#FFE4DA` / `#8A3A1E` | `#452A21` / `#FFC2AD` | Variety |
| sun (tint) | `#FFF0C2` / `#6B4E00` | `#40340F` / `#FFDF85` | To do, warnings |
| sky (tint) | `#DDEBFF` / `#1F4B8C` | `#1D304D` / `#AFCEFF` | Variety |

All text pairs are ≥ 4.5:1. `hero` and the art surfaces stay light in the dark theme too, because the drawings
have black lines and see-through bodies: always put `ink` on them, never `foreground`. The tints
turn dark instead: `foreground` on them, also as the band of a `SubjectPage`.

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
| bodySmall | 400 | 14 / 1.4, second line of every row |
| label / caption | 600 / 500 | 13 |

Names from the university systems come all in capitals or all in small letters: never show them as they are. Use
`features/shared/text_case.dart`: `courseTitle` for subjects (sentence case, "Basi di dati"), `personName`, `placeName`,
`degreePath`, else `sentenceCase`. Text that already mixes the two only gets its accents.

## Surfaces

- **`AppCard`**: flat, 1px `border`, radius 20; or a pastel `tint` without border.
- **`SheetCard`** and **`StubCard`**: what the student should do first, on top of Home (`TodoCards`), as wide as the page and 148 tall:
  the exam results or the fees, whichever is due first; a result only to read comes after the fees. Results are a sheet with a folded corner and the grade in 68 on the left, fees a ticket on its side
  with the amount in 50 and a stub to tear. The sheet is violet to accept, sky when new, peach with the two-tone arrow to try again
  when failed; more results are a second sheet below it, one card for all. When the portal doesn't show the fees the ticket is torn
  (`StubCard.torn`): the stub has come off and hangs a little.
- **`MoreRow`**: the other of the two, below that card and without a frame. The words are on the left, so that no colour is under
  the colour of the card, then its card in miniature: a small ticket (`MiniTicket`) or a sheet, or two (`MiniSheet`). Two results
  have a line each; of more, the first and how many are left. A long name is cut, never its grade. With large text there are only
  the words.
- **`ExamCards`**: a pastel card with a drawing for each exam, to swipe. The badge on it, always
  of the card's colour, says how long until the exam; for those open to registration how long is left to register ("Ancora 17 giorni"). It has a filled violet bell for the exams the student asked to be told about. Those come first and bring the section above the lessons of today.
- No shadows on cards: only dialogs have one.
- **`AppCard.solid`**: one per page, for its most important thing.
- **`IllustratedHero`**: the yellow band, about half of the screen, with a panel (28px top corners) below it. It
  grows with the text, and shrinks to the title when the keyboard is open. `loading`, while Home waits for the name:
  it says "Ciao, ehm", and a screen reader hears "Caricamento". `appears`, when the name is there: it and the sentence come in as the
  cards do, "Ciao," stays still.
- **`BandPage`**: the frame of every page with a band. It scrolls as one until the tabs stop under the
  status bar. Where there is the way back (Profile and inner pages) only its bar stays: when the
  panel gets there it takes the bar in, and the page's title replaces the name in it. However short, the content always lets the
  panel reach the top. Through `SectionedPage` (tabs;
  the same height on every page) and `BandDetailPage` (a page about one thing: way back, line
  of context, title). `BandHeader` is only the bar, for documents.
- **`SubjectPage`**: a subject in an academic year, or a lesson with its day in place of the year, on the
  soft tint of the subject (`CourseLook`), dark in the dark theme like the cards of the lessons, with `foreground` on it. The whole name, never cut, the year to change
  and the icon in a 56px tile. It scrolls like the Profile; the bar takes the name with the year below, as one
  button.
- **`showAppChoice`**: one of a few options, in a white panel that rises from the bottom with the corners of the page
  panel (28), a section title and rows with lines like `DetailRows`; a check on the current one. Never a dialog or a
  floating menu.
- **`AppToast`**: a few words on what a tap has done, for 4 seconds (6 when it is two sentences) at the bottom of the
  page, above its footer, text and background swapped. Never the only place where something important is said.
- **`DetailRows`**: facts to read, label and value with hairlines, no card nor icons because they can't be tapped.
- **`FactPair`**: the two facts a page is opened for, in 34, or 21 on two lines when long, in one white card with a
  line between them, never on tints.
- **`TicketCard`**: ticket or receipt with a line to tear, `TicketRow` and `TicketTotal`; padding 24, rows 8 apart.
  `compact`, with padding 16, for the QR access pass: its stamp is dashed until the code is there.
- **`ExpandableGroup`**: `ExpandableSection`s in one card with hairlines.
- Two boxes next to each other never have the same colour.
- **`ValueTile`** (56px) opens a row with a grade or an icon; **`AppDuotoneTile`** with the icon of a subject.
- On a pastel tint nothing sits in a white square: the icon goes straight on the colour (`AppIcon` 28, or
  **`AppDuotoneGlyph`** 40 at the top right of a lesson and on the band of a `SubjectPage`) and the button is the solid violet one.
- Radii: 14 tiles and buttons, 20 cards, 28 panels. Page padding 24,
  24 between sections, 12 below a section title, 32 at the bottom. Rows: 12 above and below, 16 at the sides, 12
  after the icon.

## What the portal leaves out

Missing is not none. When unimia answers without the fees or the personal data, never "Nessuna tassa" or rows of "—": `PortalGap`
says it in their section, with "Riprova" (it spins, the page stays), "Segnala il problema" and, for the fees, "Vedi sul sito" first, as
some may be due. Home has a low row for the fees, below the cards. Results to accept show only if the portal lists them.

## Drawings (`AppIllustration`)

Eight drawings from Open Doodles (CC0), recoloured in violet `#A987F7`, in `assets/illustrations/`. Only on the
bands, login, splash, the paid fees and in empty and error states. They follow the situation, never the course: an exam is `meditating`
when far, `reading` within two weeks, `running` in the last two days (`examDrawing`).

The app icon is the face and book of `reading` on the light `hero` yellow, drawn by `tool/generate_icons.sh` from the
same file.

## Logo (`AppLogo`)

The name in Figtree 800: "open" violet, "Statale" in the text colour. `AppLogo.single` is all in one colour, where
violet can't be used. The app isn't official: never the university's logo or crest.

## Icons (`AppIcons`, `SubjectIcons`)

Phosphor, only through these two classes, forui's icons too: regular by default, fill for the selected tab, bold
for arrows, two-tone for subjects and large on a `SheetCard`. `courseIcon` picks a subject from the words of the name, then from the
scientific sector, else a book; `courseTint` gives each course its own stable colour.

## Motion (`AppMotion`)

Press: scale 0.98 in 150ms, release with a light `easeOutBack`. Entrances: fade + small lift, 320ms
`easeOutCubic`, 60ms stagger. `Appear` plays once, so it goes
around what has loaded, never around its skeleton; `StateMessage` has its own. Reduced motion: no scale, no entrance, static skeletons.

## Screens

- **Home**: what changes or has a deadline. Greeting with the next exam, then the sections bar: it stays
  under the status bar while the page scrolls and switches in place between Oggi, Appelli, Avvisi and
  Laboratori. Oggi has results to accept or published today or yesterday, fees (only when due), upcoming exams and today's lessons, or a
  message when there is nothing. Appelli is one line over time (`ExamsSection`), the farthest at the top: the
  sessions to come, in a dashed outline ("Iscrizioni dal 7 gennaio >", in grey), in a whole violet one when open to registration ("Iscriviti entro il 2 febbraio >") or in the colour of the subject when booked ("✓ Iscritto, Aula Alfa >"), never with a badge on the right; "Oggi"
  on mint; then the results with everything the portal says of them, violet when to accept. One row per exam, with how many
  sessions it has. At the end "Cerca un altro esame" opens a page (`/other-exams`), without a band (`BandHeader` with no colour), with the exams without sessions and those outside the plan;
  its search finds every exam. No links out of the app.
- **Career**: a mint band with `meditating`, a few words on how far the degree is (`careerTitle`) and the
  credits, as tall as the band of Home. Below, the same sticky tabs as Home (`SectionedPage`): Panoramica
  and Libretto. Libretto is also the study plan, as a path down to "Laurea":
  the recorded exams, latest last, on a solid line, "Sei qui" on mint with
  credits and average, then the courses still to pass in a dashed outline
  (`AppOutline`). Panoramica has no bordered cards: the average with
  its line and where it can go with all 30, the same average or all 18 (dashed, always called an estimate; the
  numbers on a violet tint); the grades as blocks (yellow with honours, the latest in `mintStrong` or full yellow, like its box, bars over 10
  for a grade) with the last exam below, on mint or on sun with honours.
- **Charts**: one `primary` series on hairline gridlines, grey for context; text never takes the series colour.
- **Lessons**: a peach band with how the day stands, then Giorno (hours at the side, the room in large, the free
  time between two lessons), Settimana and Corsi. A lesson opens as a `SubjectPage` in the
  colour of its card, without tabs: start and room as `FactPair`, notes, then rows that do something (online,
  course, calendar, map, mail) and the details. Yellow only to say it is cancelled.
- **Course**: a `SubjectPage` in the colour and with the icon of the row or card it was opened from, else
  `courseTint` of the name and the book. Panoramica (links out, teachers, details), Programma and, when there are
  any, Obiettivi. Below the band only white, greys and violet icons.
- **Libraries**: a sky band with the next seat, then Prenotazioni (the next booking as a violet ticket, the
  others, the QR access pass as a ticket, Minerva and BiblioHELP, the past ones) and Sale. The QR code is black on white in dark too.
  In a room, free access is plain text with violet links, then the pass; booking and closed rooms have a tinted card.
- **Profile**: a lilac band with the name, then Panoramica (student number to copy, mailbox, card, help, theme, lock, logout),
  Dati, Tasse (the receipt of what is due, the count on its tab) and Servizi. `/fees` opens it at Tasse.
- **Splash**: the native screen is the yellow with the drawing of the icon; in the app the drawing grows and the
  logo comes in, then the page slides up. It stays a second even when the
  check is instant, or nobody would see it; the spinner shows only after that.
- **Login**: the band with greeting and logo, the form on the panel. Dark status bar icons. For now only students: the
  field takes the name and shows `@studenti.unimi.it` as fixed text (below the field with large text); another domain is an error on the field.
- **Lock** (`LockGate`): the splash, still, over the whole app, without a button: only if Face ID fails "Tocca per sbloccare" (a tap
  anywhere) and "Accedi con la password" come in. Only with
  "Resta connesso": at every start and after 5 minutes away. On by default with biometrics, off from the profile.
- **Signature** (`MadeWithLove`): "Made with (heart) by Paolo Giua", muted, last on the login and in the profile's Panoramica. Opens GitHub.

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
- [ ] 320 points wide and text scale 1.6 without overflow (`context.largeText` stacks what is side by side)
