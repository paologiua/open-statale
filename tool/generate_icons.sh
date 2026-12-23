#!/bin/bash
# Draws the app icon and writes it in every size each platform needs.
# Change the drawing here, then run: tool/generate_icons.sh
# Needs rsvg-convert and magick (brew install librsvg imagemagick).
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# The reader of assets/illustrations/reading.svg (Open Doodles, CC0) on the
# yellow of AppColors.hero.
yellow='#FFD95E'
drawing=$(tr '\n' ' ' < assets/illustrations/reading.svg |
  sed -E 's/^.*<svg[^>]*>//; s/<\/svg>.*$//')
# Android themed icons use only the shape: the black lines, in one flat colour.
lines=$(echo "$drawing" | sed -E 's/<path[^>]*id="Accent"[^>]*>(<\/path>)?//; s/#[0-9A-Fa-f]{6}/#FFFFFF/g')
[[ $lines != *Accent* ]] || { echo 'The accent is still in the lines' >&2; exit 1; }

crop() { # <drawing> <side>: a square of the drawing around the face and book
  local x=$((511 - $2 / 2)) y=$((192 - $2 / 2))
  echo "<svg width='1024' height='1024' viewBox='$x $y $2 $2'>$1</svg>"
}
background="<rect width='1024' height='1024' fill='$yellow'/>"
icon="$background$(crop "$drawing" 360)"
svg() { # <name> <content>
  echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1024 1024'>$2</svg>" \
    > "$tmp/$1.svg"
}
rounded() { # <content>
  echo "<clipPath id='r'><rect width='1024' height='1024' rx='230'/></clipPath>
    <g clip-path='url(#r)'>$1</g>"
}
svg full "$icon"
svg background "$background"
# Android shows the middle two thirds of these layers: the same square as above.
svg foreground "$(crop "$drawing" 540)"
svg monochrome "$(crop "$lines" 540)"
svg maskable "$background$(crop "$drawing" 400)"
svg rounded "$(rounded "$icon")"
# Closer to the face and book, for 16 and 32 pixels.
svg tiny "$(rounded "$background$(crop "$drawing" 270)")"
# macOS icons have a margin around the rounded square.
svg mac "<g transform='translate(100 100) scale(.8047)'>$(rounded "$icon")</g>"

png() { rsvg-convert -w "$2" -h "$2" "$tmp/$1.svg" -o "$3"; }
size() { magick identify -format '%w' "$1"; }

# iOS refuses icons with an alpha channel.
for f in ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png; do
  png full "$(size "$f")" "$tmp/ios.png"
  magick "$tmp/ios.png" -alpha off -strip "PNG24:$f"
done
for f in macos/Runner/Assets.xcassets/AppIcon.appiconset/*.png; do
  png mac "$(size "$f")" "$f"
done

# Android: the old square icon, and the layers of the adaptive one (API 26+).
res=android/app/src/main/res
for density in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  dir=$res/mipmap-${density%:*} px=${density#*:}
  png rounded "$px" "$dir/ic_launcher.png"
  for layer in background foreground monochrome; do
    png $layer $((px * 108 / 48)) "$dir/ic_launcher_$layer.png"
  done
done
mkdir -p $res/mipmap-anydpi-v26
cat > $res/mipmap-anydpi-v26/ic_launcher.xml <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
XML

for px in 192 512; do
  png rounded $px web/icons/Icon-$px.png
  png maskable $px web/icons/Icon-maskable-$px.png
done
png tiny 32 web/favicon.png
for px in 256 48; do png rounded $px "$tmp/win$px.png"; done
for px in 32 16; do png tiny $px "$tmp/win$px.png"; done
magick "$tmp"/win{256,48,32,16}.png windows/runner/resources/app_icon.ico
