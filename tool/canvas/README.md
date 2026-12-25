# Design canvas

Draws the boards of the design canvas from the widgets of the app: every
screen in the light and dark theme, and the gallery of components.

```sh
tool/canvas/export.sh [live canvas.json]
```

Needs Flutter and Python 3.9 or later. The first run also downloads a few Python
packages and a headless Chromium. The student and all the data are invented and
nothing contacts the university.

The app itself is never changed: the script works on a copy of it. All the
output is in `build/canvas`:

- `project/`: the boards (`.dc.html`) and `canvas.json`, to upload to the canvas.
  Pass the `canvas.json` that is on the canvas now, to keep the settings that the
  script doesn't write. It places every board again: boards that were moved or
  added by hand on the canvas are lost from it.
- `out/`: the pictures drawn by Flutter; `shots/`: the same boards in a browser.

At the end it prints how much the two differ. A board over 5% needs a look.

## When the app changes

- **A screen looks different**: run the script again.
- **A new screen or state**: add a scene in `scenes/` and its name in
  `pages.json`, which holds pages, sections and order. The rules that link the
  boards in Play are in `build.py`.
- **A new component**: add it to `scenes/components_test.dart`.
- **A token or an icon**: the boards in `boards/` are written by hand.
  `check_tokens.py` stops the script and says what is missing from them.

## How it works

1. `patch_app.py` prepares the copy: the clock stands at Monday 11 January 2027,
   09:00, and the PDF viewer, which tests can't draw, has a stand-in.
2. The scenes run as widget tests. `scenes/capture.dart` paints each page on a
   canvas that records boxes, texts, icons and pictures.
3. `convert.py` turns the recording into HTML with flex layouts, real texts and
   inline icons, so that the layers can be edited. Its pictures are assets of the
   canvas: a new drawing has to be uploaded there and its id added to `IMG`.
4. `build.py` adds the links, pages and sections; `check.py` compares.
