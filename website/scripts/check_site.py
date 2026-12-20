#!/usr/bin/env python3
# Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later.
"""Read-only link, SEO, accessibility and local-asset check for the English website/."""
from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
SITE = "https://www.larchcast.app"
CURRENT_YEAR = "2026"
FORK_LINKS = (
    "https://tinycast.dev",
    "https://www.raycast.com",
    "https://www.alfredapp.com",
)
PAGES = {
    "home": "/",
    "features": "/features/",
    "install": "/install/",
    "compatibility": "/compatibility/",
    "docs": "/docs/",
    "changelog": "/changelog/",
    "support": "/support/",
    "contributing": "/contributing/",
    "privacy": "/privacy/",
    "imprint": "/imprint/",
}
REQUIRED_FILES = (
    "index.html", "404.html", "robots.txt", "sitemap.xml", "_headers",
    "_redirects", "favicon.ico", "favicon.svg", "favicon-16x16.png",
    "favicon-32x32.png", "apple-touch-icon.png", "og-en.png",
    "assets/site.css", "assets/site.js", "assets/theme-init.js",
    "assets/mark.svg", "assets/app-icon.png",
    "assets/palette-compact.svg", "assets/palette-expanded.svg",
)
REQUIRED_REDIRECTS = (
    "/de / 301",
    "/de/* /:splat 301",
    "/en / 301",
    "/en/* /:splat 301",
    "/datenschutz /privacy/ 301",
    "/datenschutz/* /privacy/ 301",
    "/impressum /imprint/ 301",
    "/impressum/* /imprint/ 301",
)

errors: list[str] = []
passes = 0


def check(condition: bool, message: str) -> None:
    global passes
    if condition:
        passes += 1
    else:
        errors.append(message)


def page_file(key: str) -> Path:
    path = PAGES[key].lstrip("/")
    return ROOT / path / "index.html" if path else ROOT / "index.html"


def url_to_file(path: str) -> Path | None:
    """Map a site-relative URL path to a file in website/."""
    clean = unquote(path)
    if not clean.startswith("/"):
        return None
    rel = clean.lstrip("/")
    if rel == "":
        return ROOT / "index.html"
    candidate = ROOT / rel
    if rel.endswith("/"):
        candidate = candidate / "index.html"
    return candidate


class PageParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.ids: set[str] = set()
        self.links: list[tuple[str, str, str]] = []  # tag, attr, value
        self.meta: list[dict[str, str]] = []
        self.links_meta: list[dict[str, str]] = []
        self.scripts: list[dict[str, str]] = []
        self.images: list[dict[str, str]] = []
        self.headings: list[tuple[int, str]] = []
        self.tags: list[str] = []
        self.inline_styles = 0
        self.script_without_src = 0
        self.html_lang = ""
        self.main_ids: list[str] = []
        self.has_skip = False
        self.title = ""
        self._in_title = False
        self._in_script = False
        self._heading_level: int | None = None
        self._heading_text: list[str] = []
        self._text: list[str] = []
        self._all_text: list[str] = []
        self._in_main = False

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        data = {k: (v or "") for k, v in attrs}
        self.tags.append(tag)
        if data.get("id"):
            self.ids.add(data["id"])
        if "style" in data:
            self.inline_styles += 1
        if tag == "html":
            self.html_lang = data.get("lang", "")
        elif tag == "title":
            self._in_title = True
        elif tag == "meta":
            self.meta.append(data)
        elif tag == "link":
            self.links_meta.append(data)
        elif tag == "script":
            self.scripts.append(data)
            if not data.get("src"):
                self.script_without_src += 1
            self._in_script = True
        elif tag == "style":
            self._in_script = True
        elif tag == "img":
            self.images.append(data)
            self.links.append((tag, "src", data.get("src", "")))
        elif tag in ("a", "link") and data.get("href"):
            self.links.append((tag, "href", data["href"]))
        elif tag == "main":
            self._in_main = True
            if data.get("id"):
                self.main_ids.append(data["id"])
        if tag in ("h1", "h2", "h3", "h4", "h5", "h6"):
            self._heading_level = int(tag[1])
            self._heading_text = []
        if tag == "a" and "skip-link" in data.get("class", "").split():
            self.has_skip = True

    def handle_endtag(self, tag: str) -> None:
        if tag == "title":
            self._in_title = False
        elif tag in ("script", "style"):
            self._in_script = False
        elif tag == "main":
            self._in_main = False
        if tag in ("h1", "h2", "h3", "h4", "h5", "h6") and self._heading_level:
            text = " ".join("".join(self._heading_text).split())
            self.headings.append((self._heading_level, text))
            self._heading_level = None
            self._heading_text = []

    def handle_data(self, data: str) -> None:
        if self._in_title:
            self.title += data
        if not self._in_script:
            self._all_text.append(data)
        if self._heading_level is not None:
            self._heading_text.append(data)
        if self._in_main:
            self._text.append(data)

    @property
    def main_text(self) -> str:
        return " ".join("".join(self._text).split())

    @property
    def visible_text(self) -> str:
        return " ".join("".join(self._all_text).split())


def parse_html(path: Path) -> PageParser:
    parser = PageParser()
    parser.feed(path.read_text(encoding="utf-8"))
    return parser


def main() -> int:
    for required in REQUIRED_FILES:
        check((ROOT / required).is_file(), f"missing required site file: {required}")
    for removed in ("en", "datenschutz", "impressum"):
        check(not (ROOT / removed).exists(), f"legacy directory still exists: {removed}/")

    pages: list[Path] = []
    for key in PAGES:
        path = page_file(key)
        check(path.is_file(), f"missing page: {path.relative_to(ROOT)}")
        if path.is_file():
            pages.append(path)
    pages.append(ROOT / "404.html")

    parsed: dict[Path, PageParser] = {}
    descriptions: dict[str, list[str]] = {}
    titles: dict[str, list[str]] = {}
    for path in pages:
        rel = path.relative_to(ROOT).as_posix()
        p = parse_html(path)
        parsed[path] = p
        is_404 = rel == "404.html"
        check(p.html_lang == "en", f"{rel}: html lang is {p.html_lang!r}, expected 'en'")
        check(bool(p.title.strip()), f"{rel}: missing title")
        check(len(p.main_ids) == 1 and p.main_ids[0] == "main", f"{rel}: main needs id=main once")
        check(p.has_skip, f"{rel}: missing skip link")
        h1s = [h for h in p.headings if h[0] == 1]
        check(len(h1s) == 1, f"{rel}: expected exactly one h1, found {len(h1s)}")
        check(p.inline_styles == 0, f"{rel}: inline style attribute found (CSP style-src 'self')")
        check(p.script_without_src == 0, f"{rel}: inline script found (CSP script-src 'self')")
        check("iframe" not in p.tags, f"{rel}: iframe found")
        check("form" not in p.tags, f"{rel}: form found")
        raw = path.read_text(encoding="utf-8")
        check(CURRENT_YEAR in raw, f"{rel}: current copyright year {CURRENT_YEAR} not in content")
        check("2025" not in raw and "© 2024" not in raw, f"{rel}: stale copyright year found")
        check(not re.search(r"app\s*store|storekit", raw, re.I), f"{rel}: store reference found")
        check(not re.search(r"fork (von|of) Tinycast v?\d", raw, re.I),
              f"{rel}: fork wording still carries a Tinycast version")
        check("Original-App-Icon" not in raw and "Original app icon" not in raw,
              f"{rel}: unexplained Original-Icon caption found")
        if rel not in ("compatibility/index.html", "changelog/index.html"):
            check("v0.22.0" not in raw, f"{rel}: Tinycast version in fork branding")
        check("an alternative primarily to" in raw, f"{rel}: missing Tinycast alternative wording")
        all_hrefs = [v for tag, attr, v in p.links if tag == "a" and attr == "href"]
        for url in FORK_LINKS:
            check(url in all_hrefs, f"{rel}: missing lineage link {url}")
        check("app launcher for macos – like raycast or alfred" in raw.lower(),
              f"{rel}: missing app launcher comparison to Raycast and Alfred")
        check("open for user contributions" in raw.lower(),
              f"{rel}: missing open user contributions wording")
        check("hreflang" not in raw, f"{rel}: language alternate markup remains")
        check('class="lang-switch"' not in raw, f"{rel}: language switch remains")
        check('href="/en' not in raw and 'href="/de' not in raw, f"{rel}: legacy language link remains")
        check("Netcee" not in raw, f"{rel}: Netcee brand mention remains in HTML")
        check("larchcast.netcee.de" not in raw, f"{rel}: old site URL remains")
        visible = p.visible_text.lower()
        check("netcee.de" not in visible, f"{rel}: Netcee domain remains in visible text")
        check("info@netcee.de" not in visible, f"{rel}: Netcee email remains in visible text")

        metas = {m.get("name") or m.get("property"): m.get("content", "") for m in p.meta}
        check(bool(metas.get("description")), f"{rel}: missing meta description")
        desc = metas.get("description", "")
        titles.setdefault(p.title.strip(), []).append(rel)
        descriptions.setdefault(desc, []).append(rel)

        if not is_404:
            canonical_links = [m.get("href", "") for m in p.links_meta if m.get("rel") == "canonical"]
            check(len(canonical_links) == 1, f"{rel}: expected one canonical, got {len(canonical_links)}")
            expected_path = None
            for key, path_value in PAGES.items():
                if page_file(key) == path:
                    expected_path = path_value
                    break
            expected_canonical = SITE + (expected_path or "/")
            check(canonical_links == [expected_canonical], f"{rel}: canonical {canonical_links} != {expected_canonical}")
            for link in canonical_links:
                check(not link.endswith(".html") and "index.html" not in link, f"{rel}: canonical contains .html: {link}")
            check(not any(m.get("rel") == "alternate" and m.get("hreflang") for m in p.links_meta),
                  f"{rel}: hreflang alternate link remains")
            check(metas.get("og:url") == expected_canonical, f"{rel}: og:url wrong")
            check(metas.get("og:image") == f"{SITE}/og-en.png", f"{rel}: og:image wrong: {metas.get('og:image')}")
            check(metas.get("og:locale") == "en_US", f"{rel}: og:locale wrong")
            check("og:locale:alternate" not in metas, f"{rel}: og:locale:alternate remains")
            check(metas.get("og:type") == "website", f"{rel}: og:type missing/wrong")
            check(bool(metas.get("og:title")), f"{rel}: og:title missing")
            check(bool(metas.get("og:description")), f"{rel}: og:description missing")
            check(metas.get("og:image:width") == "1200" and metas.get("og:image:height") == "630", f"{rel}: og:image size wrong")
            check(bool(metas.get("og:image:alt")), f"{rel}: og:image:alt missing")
            check(metas.get("twitter:card") == "summary_large_image", f"{rel}: twitter:card missing")
            check(metas.get("twitter:image") == f"{SITE}/og-en.png", f"{rel}: twitter:image wrong")
            central = "https://netcee.de/privacy"
            check(central in all_hrefs, f"{rel}: missing central privacy link {central}")
            check("mailto:info@netcee.de" in all_hrefs, f"{rel}: missing contact email link")
            check("/privacy/" in all_hrefs, f"{rel}: missing local privacy link")
            check("/imprint/" in all_hrefs, f"{rel}: missing local imprint link")
            check("http://" not in raw, f"{rel}: insecure http:// URL in page")
        else:
            check(metas.get("robots") == "noindex", "404.html: missing noindex")
            check("https://netcee.de/privacy" in all_hrefs, "404.html: missing central privacy link")
            check("mailto:info@netcee.de" in all_hrefs, "404.html: missing contact email link")
            check("/privacy/" in all_hrefs and "/imprint/" in all_hrefs, "404.html: missing local legal links")

        for img in p.images:
            check("alt" in img, f"{rel}: img without alt: {img.get('src')}")
            check(bool(img.get("width")) and bool(img.get("height")), f"{rel}: img without dimensions: {img.get('src')}")
            check(not img.get("src", "").startswith("http"), f"{rel}: remote image: {img.get('src')}")

        for script in p.scripts:
            src = script.get("src", "")
            if src:
                check(src.startswith("/"), f"{rel}: non-local script: {src}")
        for m in p.links_meta:
            if m.get("rel") == "stylesheet":
                href = m.get("href", "")
                check(href.startswith("/"), f"{rel}: non-local stylesheet: {href}")

        for tag, attr, value in p.links:
            if not value or value.startswith(("mailto:", "tel:", "data:")):
                continue
            split = urlsplit(value)
            if split.scheme in ("http", "https"):
                check(value.startswith("https://") or value.startswith(SITE),
                      f"{rel}: insecure external link {value}")
                if value.startswith(SITE):
                    target = url_to_file(split.path)
                    check(target is not None and target.is_file(), f"{rel}: broken internal absolute link {value}")
                continue
            if value.startswith("#"):
                check(value[1:] in p.ids, f"{rel}: missing local fragment {value}")
                continue
            check(value.startswith("/"), f"{rel}: internal link must be root-relative: {value}")
            if value.startswith("/"):
                check(".html" not in split.path, f"{rel}: internal link uses .html: {value}")
                target = url_to_file(split.path)
                check(target is not None and target.is_file(), f"{rel}: broken internal link {value}")
                if split.fragment and target and target.is_file():
                    target_parser = parsed.get(target) or parse_html(target)
                    check(split.fragment in target_parser.ids, f"{rel}: missing fragment #{split.fragment} in {value}")

    for title, rels in titles.items():
        check(len(rels) == 1, f"duplicate title {title!r} in {rels}")
    for desc, rels in descriptions.items():
        if desc:
            check(len(rels) == 1, f"duplicate meta description in {rels}")

    sitemap_text = (ROOT / "sitemap.xml").read_text(encoding="utf-8")
    check("hreflang" not in sitemap_text, "sitemap still contains hreflang alternates")
    sitemap = ET.parse(ROOT / "sitemap.xml").getroot()
    ns = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    locs = [url.findtext("sm:loc", default="", namespaces=ns) for url in sitemap.findall("sm:url", ns)]
    expected_locs = [SITE + path for path in PAGES.values()]
    check(len(locs) == len(set(locs)), "sitemap: duplicate loc")
    check(set(locs) == set(expected_locs), f"sitemap URLs differ: extra={set(locs)-set(expected_locs)}, missing={set(expected_locs)-set(locs)}")

    robots = (ROOT / "robots.txt").read_text(encoding="utf-8")
    check(f"Sitemap: {SITE}/sitemap.xml" in robots, "robots.txt does not name the sitemap")

    redirects = (ROOT / "_redirects").read_text(encoding="utf-8").splitlines()
    for rule in REQUIRED_REDIRECTS:
        check(rule in redirects, f"_redirects missing rule: {rule}")

    headers = (ROOT / "_headers").read_text(encoding="utf-8")
    for required in ("Content-Security-Policy:", "default-src 'self'", "script-src 'self'",
                     "X-Content-Type-Options: nosniff", "Referrer-Policy:", "frame-ancestors 'none'"):
        check(required in headers, f"_headers missing {required}")
    check("'unsafe-inline'" not in headers and "unsafe-eval" not in headers, "_headers allows unsafe inline/eval")
    check("Content-Type: application/octet-stream" not in headers, "_headers sets octet-stream")

    css = (ROOT / "assets/site.css").read_text(encoding="utf-8")
    check("@import" not in css, "site.css uses @import")
    check("@font-face" not in css, "site.css defines external or local @font-face; keep system fonts")
    check("url(http" not in css.replace(" ", ""), "site.css references a remote URL")
    check("prefers-color-scheme" in css, "site.css lacks dark mode support")
    check("prefers-reduced-motion" in css, "site.css lacks reduced motion support")
    check(css.count("{") == css.count("}"), "site.css has unbalanced braces")
    check("http://" not in (ROOT / "assets/site.js").read_text(encoding="utf-8"), "site.js has insecure http")
    check("document.cookie" not in (ROOT / "assets/site.js").read_text(encoding="utf-8"), "site.js uses cookies")
    check("fetch(" not in (ROOT / "assets/site.js").read_text(encoding="utf-8"), "site.js makes network requests")
    check("fetch(" not in (ROOT / "assets/theme-init.js").read_text(encoding="utf-8"), "theme-init.js makes network requests")

    mark_svg = (ROOT / "assets/mark.svg").read_text(encoding="utf-8")
    check('gradientUnits="userSpaceOnUse"' in mark_svg and 'stroke="url(#trunk)"' in mark_svg
          and "M512 736 L512 842" in mark_svg,
          "mark.svg trunk gradient would not render")
    boughs = re.findall(
        r'<path d="M(\d+(?:\.\d+)?) (\d+(?:\.\d+)?) L512 (\d+(?:\.\d+)?) L(\d+(?:\.\d+)?) (\d+(?:\.\d+)?)"/>',
        mark_svg,
    )
    check(len(boughs) == 3, "mark.svg should contain three bough paths")
    if len(boughs) == 3:
        slopes = []
        apexes = []
        for x1, y1, apex, x2, y2 in boughs:
            slopes.append((float(y1) - float(apex)) / (512 - float(x1)))
            slopes.append((float(y2) - float(apex)) / (float(x2) - 512))
            apexes.append(float(apex))
        check(max(slopes) - min(slopes) < 1e-6, "mark.svg boughs are not parallel")
        gaps = [round(apexes[i + 1] - apexes[i], 6) for i in range(len(apexes) - 1)]
        check(len(set(gaps)) == 1, "mark.svg bough spacing is not equal")

    keyword_expectations = {
        "install": ("Homebrew", "brew install --cask larchcast", "source"),
        "compatibility": ("32 of 37", "114 of 147", "Larchcast measurement", "pending"),
        "privacy": ("localStorage", "telemetry", "Central privacy policy"),
        "imprint": ("Alexander Willner", "DE356813929", "fork of Tinycast (tinycast.dev)", "alternative primarily to Raycast (raycast.com)", "but also to Alfred (alfredapp.com)"),
        "support": ("GitHub", "Security"),
        "contributing": ("DCO", "AGPL-3.0-or-later"),
        "docs": ("Migration", "AGPL-3.0-or-later", "Getting started", "Learn one shortcut first"),
        "changelog": ("0.1.0", "Tinycast v0.22.0"),
        "features": ("Raycast extensions", "iCloud"),
        "home": ("Under 100 MB RAM", "Move over from Raycast", "The palette in two sizes", "Also included", "fork of Tinycast (tinycast.dev)", "alternative primarily to Raycast (raycast.com)", "but also to Alfred (alfredapp.com)", "app launcher for your Mac – like Raycast or Alfred", "with Raycast extensions and open for user contributions", "as many Raycast extensions as possible", "community-driven"),
    }
    for key, words in keyword_expectations.items():
        path = page_file(key)
        p = parsed[path]
        for word in words:
            check(word in p.main_text, f"{path.relative_to(ROOT)}: expected topic text {word!r}")

    if errors:
        print(f"✗ site check failed with {len(errors)} error(s); {passes} checks passed", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1
    print(f"✓ site check passed ({passes} checks across {len(pages)} HTML pages)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
