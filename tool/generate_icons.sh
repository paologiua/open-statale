#!/bin/bash
# Draws the app icon and writes it in every size each platform needs.
# Change the drawing here, then run: tool/generate_icons.sh
# Needs rsvg-convert and magick (brew install librsvg imagemagick).
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Colours of AppColors: heroStart, heroEnd, onHero and the dark highlight.
start='#0B3D7A' end='#1D4ED8' white='#FFFFFF' orange='#FB923C'

# A "U" like the app's progress ring, with the dot of the "i" as milestone.
mark() { # <dot colour>
  echo "<path d='M292 300V532a220 220 0 0 0 440 0V470' fill='none'
    stroke='$white' stroke-width='132' stroke-linecap='round'/>
    <circle cx='732' cy='290' r='76' fill='$1'/>"
}
background="<defs><linearGradient id='g' x1='0' y1='0' x2='1' y2='1'>
  <stop offset='0' stop-color='$start'/><stop offset='1' stop-color='$end'/>
  </linearGradient></defs><rect width='1024' height='1024' fill='url(#g)'/>
  <g fill='none' stroke='$white' stroke-width='62'>
  <circle cx='1044' cy='-50' r='430' opacity='.07'/>
  <circle cx='1044' cy='-50' r='266' opacity='.06'/></g>"
small() { # <dot colour>: inside the area no Android mask cuts
  echo "<g transform='translate(512 512) scale(.7) translate(-512 -516)'>$(mark "$1")</g>"
}
svg() { # <name> <content>
  echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1024 1024'>$2</svg>" \
    > "$tmp/$1.svg"
}
svg full "$background$(mark "$orange")"
svg background "$background"
svg foreground "$(small "$orange")"
svg monochrome "$(small "$white")"
svg maskable "$background<g transform='translate(512 512) scale(.9) translate(-512 -516)'>$(mark "$orange")</g>"
svg rounded "<clipPath id='r'><rect width='1024' height='1024' rx='230'/></clipPath>
  <g clip-path='url(#r)'>$background$(mark "$orange")</g>"
# macOS icons have a margin around the rounded square.
svg mac "<clipPath id='r'><rect width='1024' height='1024' rx='230'/></clipPath>
  <g transform='translate(100 100) scale(.8047)'><g clip-path='url(#r)'>$background$(mark "$orange")</g></g>"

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
png rounded 32 web/favicon.png
png rounded 256 "$tmp/win.png"
magick "$tmp/win.png" -define icon:auto-resize=256,48,32,16 \
  windows/runner/resources/app_icon.ico
