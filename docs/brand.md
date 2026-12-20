# Larchcast brand guide

Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later.

Larchcast is an independent fork of Tinycast. Its artwork is original: no Tinycast or Raycast
logo, bolt, icon or screenshot is reused. Tinycast and Raycast are named only as factual provenance.

## Idea and mark

The name joins **larch** and **cast**. The mark is a larch spire built from three stacked boughs
and a trunk, sitting inside two faint concentric broadcast rings. All three boughs share one slope
and equal spacing between them, so the lines stay parallel from the apex to the rounded ends. Each
bough keeps its own `objectBoundingBox` gradient; the vertical trunk uses a separate
`gradientUnits="userSpaceOnUse"` gradient because a vertical line has a zero-width bounding box and
would otherwise lose its trunk in SVG renderers. It reads as a tree at large sizes, as an upward
stack at 16 px and as a one-colour tree in the menu bar. The lattice is symmetric, rounded and
geometric so it stays legible in the Dock, Spotlight, Finder and the menu bar.

The app icon uses the same mark in a light-to-violet gradient on a deep ink-violet square with a
soft radial halo and two signal rings. The square is full-bleed: the 1024 px master has an opaque
RGB background and no baked rounded corners or transparency. macOS applies its own icon mask,
and Icon Composer adds the system lighting, dark appearance and tinted appearance.

## Palette

The app UI already uses `Theme.Colors.brand` and `Theme.Colors.brandHighlight`; the icon and
website use the same family.

| Token | Hex | Use |
| --- | --- | --- |
| Ink | `#0D0B13` | dark page background, icon depth |
| Ink plum | `#241A3B` | icon background top-left |
| Deep violet | `#863BFF` | `Theme.Colors.brand`, icon gradient bottom, brand accent |
| Lilac | `#DEC9FF` | `Theme.Colors.brandHighlight`, icon gradient top, dark-theme accent |
| Paper | `#FAF9FD` | light page background |
| Light accent | `#4315A0` (links/buttons `#5B22C9`) | light-theme text and controls |
| Dark accent | `#C7A6FF` (strong `#D4B8FF`) | dark-theme text and controls |
| Success | `#176B4B` on `#E4F4EC` (`#7ADAAE` on `#112A20` dark) | available/complete status |
| Warning | `#8A4A05` on `#FDF0DD` (`#F2B75F` on `#2C2010` dark) | pre-release and restrictions |

The website palette was checked for WCAG 2.2 text contrast: ink on paper 16.8:1, muted on paper
6.2:1, light accent on paper 10.8:1, dark ink on ink 17.3:1, dark muted 8.0:1, dark accent
9.6:1. Status pairs measure 5.7:1 or higher.

## Typography

No web fonts are loaded. The website uses the operating system's UI stack
(`-apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", Helvetica, Arial,
sans-serif`) with `ui-monospace, "SF Mono", Menlo, Consolas, monospace` for code and labels.
Display headings are tight (`letter-spacing: -0.03em` to `-0.04em`); body copy is 17 px at a
1.62 line height. The social cards use Helvetica Neue / Helvetica / Arial via local
`rsvg-convert`; no font files are stored or requested.

## Sources and generation

All originals live in `Brand/source/` and are committed as SVG:

| Source | Purpose |
| --- | --- |
| `Brand/source/larchcast-icon.svg` | Full-bleed 1024 px app icon master with background, halo, rings and mark |
| `Brand/source/larchcast-mark.svg` | Transparent gradient mark for the website header and documents |
| `Brand/source/larchcast-favicon.svg` | Rounded web icon used for favicons, Apple touch icon and docs icon |
| `Brand/source/larchcast-menubar.svg` | 18 × 18 one-colour template mark for the menu bar |
| `Brand/source/og-de.svg`, `og-en.svg` | 1200 × 630 German and English Open Graph cards |
| `Brand/source/window-mode-compact.svg`, `window-mode-expanded.svg` | Original 540 × 320 palette-mode previews for Settings |

Run the single generator from the repository root:

```sh
./Scripts/gen-brand-assets.sh
```

It is local and offline. Prerequisites: macOS with `rsvg-convert` (librsvg), ImageMagick
(`magick`), `iconutil`, and Xcode 27's Icon Composer command-line tool at
`/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool`.
Set `ICTOOL` to override that path. The script writes only files inside this repository.

What it generates:

| Output | Size / format | Consumer |
| --- | --- | --- |
| `Brand/app-icon/larchcast-icon-1024.png` | 1024 × 1024, opaque RGB PNG, full-bleed square, no baked mask | Master for other channels |
| `Brand/app-icon/larchcast.iconset/*.png` | 16, 32, 64, 128, 256, 512, 1024 px in the ten standard macOS icon slots, opaque RGB | Legacy/channel icon set |
| `Brand/app-icon/Larchcast.icns` | ICNS built with `iconutil -c icns` | Direct-download/channel packaging |
| `Brand/app-icon/larchcast-icon-dark-1024.png` | 1024 × 1024 RGBA, Icon Composer `Dark` rendition (system mask/lighting) | Dark appearance reference and channel art |
| `Brand/app-icon/larchcast-icon-tinted-1024.png` | 1024 × 1024 RGBA, Icon Composer `TintedDark` rendition | Tinted appearance reference and channel art |
| `Brand/menu-bar/larchcast-menubar.svg` + `-18.png`, `-36.png` | 18 pt template and raster proofs | Menu-bar reference |
| `Larchcast/larchcast.icon/Assets/larchcast-icon.svg` | Copy of the icon source | App Icon Composer bundle |
| `Larchcast/Assets.xcassets/MenuBarIcon.imageset/larchcast-menubar.svg` | Copy of the template mark | App menu bar and `BrandArtwork.Mark` |
| `docs/images/icon.png` | 512 × 512 RGBA rounded icon | Documentation |
| `Larchcast/Assets.xcassets/WindowModeCompact.imageset/compact.jpg`, `WindowModeExpanded.imageset/expanded.jpg` | 540 × 320 JPEG | Settings window-mode previews |
| `website/favicon.svg`, `favicon.ico`, `favicon-16x16.png`, `favicon-32x32.png`, `apple-touch-icon.png` | SVG, multi-size ICO (16/32/48), PNG 16/32/180 | Website icons |
| `website/og.png`, `website/og-en.png` | 1200 × 630 opaque RGB PNG | German/English Open Graph and Twitter cards |
| `website/assets/mark.svg`, `website/assets/app-icon.png` | Transparent gradient mark with trunk and rings; 512 × 512 rounded icon rendered from `larchcast-favicon.svg` | Website header and hero |
| `website/assets/palette-compact.svg`, `website/assets/palette-expanded.svg` | Original 540 × 320 palette-mode schematics | Website palette preview |

`Larchcast/larchcast.icon/icon.json` names `larchcast-icon.svg` as the `larch` layer with automatic
fill, neutral shadow and translucent material. The app icon in the built bundle therefore follows
macOS 26 appearance styles (default, dark, tinted) without hand-made variants. The exported dark
and tinted images above are channel proofs from that same bundle.

## Usage

- Keep the app icon square and unmasked in master files; never bake rounded corners or a shadow
  into the 1024 master.
- Use the menu-bar file as a template image (alpha only); let macOS tint it.
- Use the gradient mark only on ink or paper backgrounds; keep clear space around it equal to one
  bough thickness. Do not stretch, rotate, outline or add the Tinycast bolt or Raycast diamond.
- Minimum sizes: app icon 16 px (iconset), menu-bar mark 18 pt, favicon 16 px. Below 24 px the
  three boughs and trunk stay visible through the thick strokes.
- Website assets stay local: no external fonts, CDNs, analytics, cookies or remote images.
- Provenance sentence wherever credit is given: “Based on Tinycast by Abue Ammar; Larchcast
  modifications by Alexander Willner and contributors; AGPL-3.0-or-later.”
- Check changes with `./Scripts/preflight.sh`; it rejects any upstream artwork hash, missing
  channels, stale copyright year or remote site resource.

## Checks and current evidence

- `ictool` exports of the bundled icon were inspected for Default, Dark and TintedDark.
- The icon sheet was inspected at 512, 256, 128, 64, 32 and 16 px; the menu-bar template at 16,
  18, 22 and 36 px.
- `Scripts/preflight.sh` validates PNG dimensions and colour types, source copies, asset catalog
  wiring, original window-mode previews, absence of upstream hashes, the current copyright year
  and the full website link/SEO/accessibility check.
- Website screenshots and interaction checks live in the task evidence, not in this repository.
