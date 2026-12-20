#!/bin/bash
# Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later.
# Regenerates every Larchcast raster brand asset from Brand/source. No network access.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

for tool in rsvg-convert magick iconutil; do
    command -v "$tool" >/dev/null || {
        echo "Missing required tool: $tool" >&2
        exit 1
    }
done

ICTOOL="${ICTOOL:-/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool}"
[ -x "$ICTOOL" ] || {
    echo "Missing Icon Composer command-line tool: $ICTOOL" >&2
    exit 1
}

tmp="$(mktemp -d "${TMPDIR:-/tmp}/larchcast-brand.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

mkdir -p Brand/app-icon/larchcast.iconset Brand/menu-bar website/assets docs/images
mkdir -p Larchcast/larchcast.icon/Assets
mkdir -p Larchcast/Assets.xcassets/MenuBarIcon.imageset
mkdir -p Larchcast/Assets.xcassets/WindowModeCompact.imageset
mkdir -p Larchcast/Assets.xcassets/WindowModeExpanded.imageset

render_png() {
    local source="$1" size="$2" output="$3"
    rsvg-convert -w "$size" -h "$size" "$source" -o "$tmp/render.png"
    magick "$tmp/render.png" -alpha off "PNG24:$output"
}

render_rgba_png() {
    local source="$1" size="$2" output="$3"
    rsvg-convert -w "$size" -h "$size" "$source" -o "$tmp/render.png"
    magick "$tmp/render.png" -define png:color-type=6 "PNG32:$output"
}

# App icon master and iconset: square, opaque background, no baked corner mask.
render_png Brand/source/larchcast-icon.svg 1024 Brand/app-icon/larchcast-icon-1024.png
iconset=(
    "16 icon_16x16.png"
    "32 icon_16x16@2x.png"
    "32 icon_32x32.png"
    "64 icon_32x32@2x.png"
    "128 icon_128x128.png"
    "256 icon_128x128@2x.png"
    "256 icon_256x256.png"
    "512 icon_256x256@2x.png"
    "512 icon_512x512.png"
    "1024 icon_512x512@2x.png"
)
for entry in "${iconset[@]}"; do
    size="${entry%% *}"
    name="${entry#* }"
    render_png Brand/source/larchcast-icon.svg "$size" "Brand/app-icon/larchcast.iconset/$name"
done
iconutil -c icns Brand/app-icon/larchcast.iconset -o Brand/app-icon/Larchcast.icns

# The app's macOS 26 Icon Composer bundle takes the same full-bleed icon source.
cp Brand/source/larchcast-icon.svg Larchcast/larchcast.icon/Assets/larchcast-icon.svg

# Website icon comes from the rounded favicon below; Icon Composer exports stay for dark and tinted.
"$ICTOOL" Larchcast/larchcast.icon --export-image --output-file "$tmp/icon-dark.png" \
    --platform macOS --rendition Dark --width 1024 --height 1024 --scale 1
"$ICTOOL" Larchcast/larchcast.icon --export-image --output-file "$tmp/icon-tinted.png" \
    --platform macOS --rendition TintedDark --width 1024 --height 1024 --scale 1
cp "$tmp/icon-dark.png" Brand/app-icon/larchcast-icon-dark-1024.png
cp "$tmp/icon-tinted.png" Brand/app-icon/larchcast-icon-tinted-1024.png

# Menu-bar template mark: template SVG for the asset catalog and raster proofs.
cp Brand/source/larchcast-menubar.svg Larchcast/Assets.xcassets/MenuBarIcon.imageset/larchcast-menubar.svg
cp Brand/source/larchcast-menubar.svg Brand/menu-bar/larchcast-menubar.svg
rsvg-convert -w 18 -h 18 Brand/source/larchcast-menubar.svg -o Brand/menu-bar/larchcast-menubar-18.png
rsvg-convert -w 36 -h 36 Brand/source/larchcast-menubar.svg -o Brand/menu-bar/larchcast-menubar-36.png

# Web mark, favicons and Apple touch icon.
cp Brand/source/larchcast-mark.svg website/assets/mark.svg
cp Brand/source/larchcast-favicon.svg website/favicon.svg
render_rgba_png Brand/source/larchcast-favicon.svg 512 website/assets/app-icon.png
render_rgba_png Brand/source/larchcast-favicon.svg 16 website/favicon-16x16.png
render_rgba_png Brand/source/larchcast-favicon.svg 32 website/favicon-32x32.png
render_rgba_png Brand/source/larchcast-favicon.svg 180 website/apple-touch-icon.png
render_rgba_png Brand/source/larchcast-favicon.svg 512 docs/images/icon.png
render_rgba_png Brand/source/larchcast-favicon.svg 16 "$tmp/ico16.png"
render_rgba_png Brand/source/larchcast-favicon.svg 32 "$tmp/ico32.png"
render_rgba_png Brand/source/larchcast-favicon.svg 48 "$tmp/ico48.png"
magick "$tmp/ico16.png" "$tmp/ico32.png" "$tmp/ico48.png" website/favicon.ico

# Open Graph social cards for German and English pages.
for lang in de en; do
    rsvg-convert -w 1200 -h 630 "Brand/source/og-$lang.svg" -o "$tmp/og-$lang.png"
    if [ "$lang" = "de" ]; then
        magick "$tmp/og-de.png" -alpha off "PNG24:website/og.png"
    else
        magick "$tmp/og-en.png" -alpha off "PNG24:website/og-en.png"
    fi
done

# Original schematic previews for the two palette window modes in Settings and on the website.
cp Brand/source/window-mode-compact.svg website/assets/palette-compact.svg
cp Brand/source/window-mode-expanded.svg website/assets/palette-expanded.svg
for mode in compact expanded; do
    rsvg-convert -w 540 -h 320 "Brand/source/window-mode-$mode.svg" -o "$tmp/window-$mode.png"
done
magick "$tmp/window-compact.png" -alpha off -quality 88 \
    Larchcast/Assets.xcassets/WindowModeCompact.imageset/compact.jpg
magick "$tmp/window-expanded.png" -alpha off -quality 88 \
    Larchcast/Assets.xcassets/WindowModeExpanded.imageset/expanded.jpg

echo "Generated Larchcast brand assets from Brand/source."
