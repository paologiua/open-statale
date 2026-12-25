#!/bin/bash
# Draws the boards of the design canvas from the widgets of the app.
#   tool/canvas/export.sh [live canvas.json]
# Works on a copy of the app and leaves everything in build/canvas. See README.md.
set -euo pipefail
live=${1:+$(cd "$(dirname "$1")" && pwd)/$(basename "$1")}
cd "$(dirname "$0")"
here=$PWD
root=$(cd ../.. && pwd)
work=$root/build/canvas
mkdir -p "$work"

if [ ! -x "$work/venv/bin/playwright" ]; then
  python3 -m venv "$work/venv"
  "$work/venv/bin/pip" install -q -r requirements.txt
fi
"$work/venv/bin/playwright" install --only-shell chromium
python=$work/venv/bin/python

"$python" check_tokens.py

rm -rf "$work/app" "$work/out" "$work/shots"
mkdir -p "$work/app"
rsync -a --exclude .git --exclude .dart_tool --exclude /build --exclude /tool \
  --exclude /android --exclude /ios --exclude /macos --exclude /linux \
  --exclude /windows --exclude /web "$root/" "$work/app/"
mkdir -p "$work/app/lib/canvas" "$work/app/test/canvas"
cp stand_ins/*.dart "$work/app/lib/canvas/"
cp scenes/*.dart "$work/app/test/canvas/"
"$python" patch_app.py "$work/app"
(cd "$work/app" && flutter pub get > /dev/null && flutter test --no-pub test/canvas)

"$python" build.py ${live:+"$live"}
"$python" check.py
