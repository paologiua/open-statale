#!/bin/bash
# Draws the app icon and writes it in every size each platform needs.
# Change the drawing here, then run: tool/generate_icons.sh
# Needs rsvg-convert and magick (brew install librsvg imagemagick).
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Colours of AppColors: hero blues, onHero and the highlight orange.
defs="<defs>
  <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='#0A2F63'/>
  <stop offset='.55' stop-color='#123F99'/><stop offset='1' stop-color='#2160E8'/></linearGradient>
  <radialGradient id='glow' cx='.3' cy='.2' r='.9'><stop offset='0' stop-color='#fff' stop-opacity='.18'/>
  <stop offset='.6' stop-color='#fff' stop-opacity='0'/></radialGradient>
  <linearGradient id='ring' x1='0' y1='1' x2='1' y2='0'><stop offset='0' stop-color='#FFFFFF'/>
  <stop offset='1' stop-color='#9DBDF5'/></linearGradient>
  <linearGradient id='orange' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='#FDBA74'/>
  <stop offset='1' stop-color='#EA580C'/></linearGradient>
  <filter id='sh' x='-30%' y='-30%' width='160%' height='170%'><feGaussianBlur in='SourceAlpha' stdDeviation='22'/>
  <feOffset dy='26'/><feComponentTransfer><feFuncA type='linear' slope='.35'/></feComponentTransfer>
  <feMerge><feMergeNode/><feMergeNode in='SourceGraphic'/></feMerge></filter>
  <filter id='dsh' x='-50%' y='-50%' width='200%' height='200%'><feGaussianBlur in='SourceAlpha' stdDeviation='12'/>
  <feOffset dy='12'/><feComponentTransfer><feFuncA type='linear' slope='.35'/></feComponentTransfer>
  <feMerge><feMergeNode/><feMergeNode in='SourceGraphic'/></feMerge></filter></defs>"

# An open ring like the app's CFU progress ring, with an orange milestone in the gap.
ring='M741.4 528A230 230 0 1 1 496 282.6'
mark() {
  echo "<circle cx='512' cy='512' r='230' fill='none' stroke='#fff' stroke-opacity='.1' stroke-width='128'/>
    <g filter='url(#sh)'><path d='$ring' fill='none' stroke='url(#ring)' stroke-width='128'
    stroke-linecap='round'/></g>
    <g filter='url(#dsh)'><circle cx='669' cy='344' r='72' fill='url(#orange)'/>
    <circle cx='647' cy='319' r='23' fill='#fff' opacity='.35'/></g>"
}
# Android themed icons use only the shape: one flat colour, no track or shading.
flat="<path d='$ring' fill='none' stroke='#fff' stroke-width='128' stroke-linecap='round'/>
  <circle cx='669' cy='344' r='72' fill='#fff'/>"
background="<rect width='1024' height='1024' fill='url(#bg)'/>
  <rect width='1024' height='1024' fill='url(#glow)'/>"
small() { # <content>: inside the area no Android mask cuts
  echo "<g transform='translate(512 512) scale(.7) translate(-512 -512)'>$1</g>"
}
svg() { # <name> <content>
  echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1024 1024'>$defs$2</svg>" \
    > "$tmp/$1.svg"
}
svg full "$background$(mark)"
svg background "$background"
svg foreground "$(small "$(mark)")"
svg monochrome "$(small "$flat")"
svg maskable "$background<g transform='translate(512 512) scale(.9) translate(-512 -512)'>$(mark)</g>"
svg rounded "<clipPath id='r'><rect width='1024' height='1024' rx='230'/></clipPath>
  <g clip-path='url(#r)'>$background$(mark)</g>"
# macOS icons have a margin around the rounded square.
svg mac "<clipPath id='r'><rect width='1024' height='1024' rx='230'/></clipPath>
  <g transform='translate(100 100) scale(.8047)'><g clip-path='url(#r)'>$background$(mark)</g></g>"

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
