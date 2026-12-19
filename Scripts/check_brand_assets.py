#!/usr/bin/env python3
# Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later.
"""Read-only preflight for Larchcast brand assets, notices and year."""
from __future__ import annotations

import datetime
import hashlib
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
YEAR = str(datetime.date.today().year)
errors: list[str] = []
passes = 0

UPSTREAM_ART_HASHES = {
    "7b1cdb9dd88bcfb58a555465a5af4ba17127c1cdbc81cdf8318892454ffd64be": "upstream icon.json",
    "6f2938051d3813d228e85bdc639aa7ee8e3e63127d303ee6e6e5b6e7941a57fe": "upstream icon thunder.svg",
    "e7f0e4d4a9afa3263bc9c0a4bb92148b33888ff835f31690fcefac7b9684d398": "upstream menu-bar Contents.json",
    "3ef9c5daa765f92e77d4dbca2893b2d854a2b73bde22c6e37e72a5737f862e7b": "upstream menu-bar thunder.svg",
    "a083551061cb5be5c4b27410e7bb21ba4ce975fcf6a824e76da18881c1dc5dc4": "upstream docs icon.png",
    "ed4613da88cedaa7c3f7a9b1c0d764fee2047833a9b3b99e1b87f700635c01c2": "upstream docs screenshot.jpg",
    "70937483ce6d0ec401c7bf39683693e8d2bf0e33ce6752cb155badc5981f4042": "upstream window mode compact.jpg",
    "f3a364158639188bdee1adddb97e131acdf0f7496ff1b709c206c5eb81a01bd4": "upstream window mode expanded.jpg",
}


def check(condition: bool, message: str) -> None:
    global passes
    if condition:
        passes += 1
    else:
        errors.append(message)


def png_info(path: Path) -> tuple[int, int, int, int]:
    data = path.read_bytes()[:33]
    check(data[:8] == b"\x89PNG\r\n\x1a\n", f"{path.relative_to(ROOT)} is not a PNG")
    width, height, depth, color_type = struct.unpack(">IIBB", data[16:26])
    return width, height, depth, color_type


def jpeg_size(path: Path) -> tuple[int, int]:
    data = path.read_bytes()
    check(data[:2] == b"\xff\xd8", f"{path.relative_to(ROOT)} is not a JPEG")
    i = 2
    while i + 9 < len(data):
        if data[i] != 0xFF:
            i += 1
            continue
        marker = data[i + 1]
        if marker in (0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF):
            height, width = struct.unpack(">HH", data[i + 5:i + 9])
            return width, height
        if marker in (0xD8, 0xD9):
            i += 2
            continue
        length = struct.unpack(">H", data[i + 2:i + 4])[0]
        i += 2 + length
    return 0, 0


def check_png(rel: str, size: tuple[int, int], color_type: int | None = None) -> None:
    path = ROOT / rel
    if not path.is_file():
        check(False, f"missing brand asset: {rel}")
        return
    width, height, depth, ctype = png_info(path)
    check((width, height) == size, f"{rel}: size {width}x{height}, expected {size[0]}x{size[1]}")
    check(depth == 8, f"{rel}: PNG bit depth {depth}, expected 8")
    if color_type is not None:
        check(ctype == color_type, f"{rel}: PNG colour type {ctype}, expected {color_type}")


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


# Original app icon master and channels.
check_png("Brand/app-icon/larchcast-icon-1024.png", (1024, 1024), color_type=2)
check((ROOT / "Brand/app-icon/Larchcast.icns").read_bytes()[:4] == b"icns",
      "Brand/app-icon/Larchcast.icns is not an ICNS file")

iconset = {
    "icon_16x16.png": 16,
    "icon_16x16@2x.png": 32,
    "icon_32x32.png": 32,
    "icon_32x32@2x.png": 64,
    "icon_128x128.png": 128,
    "icon_128x128@2x.png": 256,
    "icon_256x256.png": 256,
    "icon_256x256@2x.png": 512,
    "icon_512x512.png": 512,
    "icon_512x512@2x.png": 1024,
}
for name, size in iconset.items():
    check_png(f"Brand/app-icon/larchcast.iconset/{name}", (size, size), color_type=2)

# System-styled dark and tinted renditions from Icon Composer keep transparency around the mask.
check_png("Brand/app-icon/larchcast-icon-dark-1024.png", (1024, 1024), color_type=6)
check_png("Brand/app-icon/larchcast-icon-tinted-1024.png", (1024, 1024), color_type=6)
check_png("website/assets/app-icon.png", (512, 512), color_type=6)

# Menu-bar template mark and asset catalog wiring.
menubar_source = ROOT / "Brand/source/larchcast-menubar.svg"
menubar_asset = ROOT / "Larchcast/Assets.xcassets/MenuBarIcon.imageset/larchcast-menubar.svg"
check(menubar_source.is_file() and menubar_asset.is_file(), "menu-bar SVG missing")
if menubar_source.is_file() and menubar_asset.is_file():
    check(menubar_source.read_bytes() == menubar_asset.read_bytes(), "menu-bar asset differs from Brand/source")
    svg = menubar_source.read_text(encoding="utf-8")
    check('stroke="#000000"' in svg and 'fill="none"' in svg, "menu-bar mark is not a one-colour template")
    check("<rect" not in svg, "menu-bar mark has a background; it must stay transparent")
menubar_contents = (ROOT / "Larchcast/Assets.xcassets/MenuBarIcon.imageset/Contents.json").read_text(encoding="utf-8")
check("larchcast-menubar.svg" in menubar_contents and "template-rendering-intent" in menubar_contents,
      "menu-bar asset catalog entry is not wired as a template")
check_png("Brand/menu-bar/larchcast-menubar-18.png", (18, 18), color_type=6)
check_png("Brand/menu-bar/larchcast-menubar-36.png", (36, 36), color_type=6)

# App Icon Composer bundle and docs icon.
icon_source = ROOT / "Brand/source/larchcast-icon.svg"
icon_asset = ROOT / "Larchcast/larchcast.icon/Assets/larchcast-icon.svg"
check(icon_source.is_file() and icon_asset.is_file(), "app icon SVG missing")
if icon_source.is_file() and icon_asset.is_file():
    check(icon_source.read_bytes() == icon_asset.read_bytes(), "app icon bundle asset differs from Brand/source")
icon_json = (ROOT / "Larchcast/larchcast.icon/icon.json").read_text(encoding="utf-8")
check('"image-name": "larchcast-icon.svg"' in icon_json or '"image-name" : "larchcast-icon.svg"' in icon_json,
      "icon.json does not reference the original larchcast icon SVG")
check("thunder" not in icon_json.lower(), "icon.json still uses upstream thunder artwork")
check_png("docs/images/icon.png", (512, 512), color_type=6)

# Web favicons, touch icon, social cards and source copies.
check_png("website/favicon-16x16.png", (16, 16), color_type=6)
check_png("website/favicon-32x32.png", (32, 32), color_type=6)
check_png("website/apple-touch-icon.png", (180, 180), color_type=6)
check_png("website/og.png", (1200, 630), color_type=2)
check_png("website/og-en.png", (1200, 630), color_type=2)
ico = (ROOT / "website/favicon.ico").read_bytes()
check(ico[:4] == b"\x00\x00\x01\x00" and struct.unpack("<H", ico[4:6])[0] >= 2,
      "website/favicon.ico does not contain multiple icon sizes")
check((ROOT / "website/assets/mark.svg").read_bytes() == (ROOT / "Brand/source/larchcast-mark.svg").read_bytes(),
      "website mark differs from Brand/source")
check((ROOT / "website/favicon.svg").read_bytes() == (ROOT / "Brand/source/larchcast-favicon.svg").read_bytes(),
      "website favicon SVG differs from Brand/source")

# Original window-mode preview art (not upstream screenshots).
for rel in ("Larchcast/Assets.xcassets/WindowModeCompact.imageset/compact.jpg",
            "Larchcast/Assets.xcassets/WindowModeExpanded.imageset/expanded.jpg"):
    path = ROOT / rel
    if path.is_file():
        check(jpeg_size(path) == (540, 320), f"{rel}: expected 540x320 preview")
    else:
        check(False, f"missing window-mode preview: {rel}")

# No upstream product art or old filenames may remain anywhere in the tree.
skip_dirs = {".git", "build", "DerivedData", "node_modules"}
for path in ROOT.rglob("*"):
    if any(part in skip_dirs for part in path.parts):
        continue
    if not path.is_file():
        continue
    if path.name == "thunder.svg":
        check(False, f"upstream artwork filename remains: {path.relative_to(ROOT)}")
    if path.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp", ".svg", ".json"}:
        try:
            digest = sha256(path)
        except OSError:
            continue
        if digest in UPSTREAM_ART_HASHES:
            check(False, f"upstream artwork remains ({UPSTREAM_ART_HASHES[digest]}): {path.relative_to(ROOT)}")
check(not (ROOT / "docs/screenshot.jpg").exists(), "upstream docs/screenshot.jpg still exists")

# Brand guide records sources, generation, palette and channels.
guide_path = ROOT / "docs/brand.md"
check(guide_path.is_file(), "missing brand guide docs/brand.md")
if guide_path.is_file():
    guide = guide_path.read_text(encoding="utf-8")
    for phrase in ("brand/source/larchcast-icon.svg", "scripts/gen-brand-assets.sh",
                   "1024", "favicon", "open graph", "menu-bar", "dark", "tinted"):
        check(phrase in guide.lower(), f"brand guide lacks required record: {phrase}")

# Current copyright year in notices, metadata and website.
info_plist = (ROOT / "Larchcast/Info.plist").read_text(encoding="utf-8")
check(f"Copyright © {YEAR}" in info_plist, f"Info.plist copyright does not name {YEAR}")
for rel in ("LICENSE", "NOTICE.md", "MODIFICATIONS.md", "docs/brand.md", "README.md"):
    path = ROOT / rel
    if path.is_file():
        check(YEAR in path.read_text(encoding="utf-8"), f"{rel} does not name the current year {YEAR}")
for rel in ("website/assets/site.css", "website/assets/site.js", "website/assets/theme-init.js",
            "Scripts/gen-brand-assets.sh", "Scripts/check_brand_assets.py", "Scripts/preflight.sh"):
    path = ROOT / rel
    if path.is_file():
        check(YEAR in path.read_text(encoding="utf-8"), f"{rel} lacks the current copyright year {YEAR}")

# No App Store metadata or target belongs to the fork.
for forbidden in ("docs/AppStore.md", "AppStore", "fastlane", "website/app-store"):
    check(not (ROOT / forbidden).exists(), f"App Store artefact present in a non-store fork: {forbidden}")
project_text = (ROOT / "project.yml").read_text(encoding="utf-8")
check(("Store" "Kit") not in project_text, "project.yml mentions the app-store purchase framework")
check("LICENSE" in project_text and "NOTICE.md" in project_text and "MODIFICATIONS.md" in project_text,
      "project.yml no longer bundles all AGPL notice files")

if errors:
    print(f"✗ brand asset preflight failed with {len(errors)} error(s); {passes} checks passed", file=sys.stderr)
    for error in errors:
        print(f"  - {error}", file=sys.stderr)
    sys.exit(1)
print(f"✓ brand asset preflight passed ({passes} checks, year {YEAR})")
