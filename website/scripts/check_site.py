#!/usr/bin/env python3
# Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later.
"""Read-only link, SEO, accessibility and local-asset check for website/."""
from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
SITE = "https://larchcast.netcee.de"
CURRENT_YEAR = "2026"
LANGS = ("de", "en")
FORK_LINKS = (
    "https://tinycast.dev",
    "https://www.raycast.com",
    "https://www.alfredapp.com",
)
PAGE_KEYS = (
    "home", "features", "install", "compatibility", "docs", "changelog",
    "support", "contributing", "privacy", "imprint",
)
SLUGS = {
    "home": ("", ""),
    "features": ("features/", "features/"),
    "install": ("install/", "install/"),
    "compatibility": ("compatibility/", "compatibility/"),
    "docs": ("docs/", "docs/"),
    "changelog": ("changelog/", "changelog/"),
    "support": ("support/", "support/"),
    "contributing": ("contributing/", "contributing/"),
    "privacy": ("datenschutz/", "privacy/"),
    "imprint": ("impressum/", "imprint/"),
}
REQUIRED_FILES = (
    "index.html", "404.html", "robots.txt", "sitemap.xml", "_headers",
    "_redirects", "favicon.ico", "favicon.svg", "favicon-16x16.png",
    "favicon-32x32.png", "apple-touch-icon.png", "og.png", "og-en.png",
    "assets/site.css", "assets/site.js", "assets/theme-init.js",
    "assets/mark.svg", "assets/app-icon.png",
    "assets/palette-compact.svg", "assets/palette-expanded.svg",
)

errors: list[str] = []
passes = 0


def check(condition: bool, message: str) -> None:
    global passes
    if condition:
        passes += 1
    else:
        errors.append(message)


def page_url(lang: str, key: str) -> str:
    slug = SLUGS[key][0 if lang == "de" else 1]
    return ("/" if lang == "de" else "/en/") + slug


def page_file(lang: str, key: str) -> Path:
    return ROOT / page_url(lang, key).lstrip("/") / "index.html"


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
        self._heading_level: int | None = None
        self._heading_text: list[str] = []
        self._text: list[str] = []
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
        if self._heading_level is not None:
            self._heading_text.append(data)
        if self._in_main:
            self._text.append(data)

    @property
    def main_text(self) -> str:
        return " ".join("".join(self._text).split())


def parse_html(path: Path) -> PageParser:
    parser = PageParser()
    parser.feed(path.read_text(encoding="utf-8"))
    return parser


def canonical_url_for(path: Path) -> str:
    rel = path.relative_to(ROOT)
    if rel.name == "index.html":
        rel = rel.parent
        suffix = "/" if str(rel) != "." else "/"
        return SITE + "/" + (str(rel).replace(".", "") + suffix if str(rel) != "." else "")
    return SITE + "/" + str(rel)


def main() -> int:
    for required in REQUIRED_FILES:
        check((ROOT / required).is_file(), f"missing required site file: {required}")

    pages: list[Path] = []
    for key in PAGE_KEYS:
        for lang in LANGS:
            path = page_file(lang, key)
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
        expected_lang = "en" if rel.startswith("en/") else "de"
        check(p.html_lang == expected_lang, f"{rel}: html lang is {p.html_lang!r}, expected {expected_lang!r}")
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
        check(not re.search(r"app\s*store|storekit", raw, re.I),
              f"{rel}: store reference found")
        check(not re.search(r"fork (von|of) Tinycast v?\d", raw, re.I),
              f"{rel}: fork wording still carries a Tinycast version")
        check("Original-App-Icon" not in raw and "Original app icon" not in raw,
              f"{rel}: unexplained Original-Icon caption found")
        if rel not in ("compatibility/index.html", "en/compatibility/index.html",
                       "changelog/index.html", "en/changelog/index.html"):
            check("v0.22.0" not in raw, f"{rel}: Tinycast version in fork branding")
        lineage_phrase = "einer Alternative primär zu" if expected_lang == "de" else "an alternative primarily to"
        check(lineage_phrase in raw, f"{rel}: missing Tinycast alternative wording")
        all_hrefs = [v for tag, attr, v in p.links if tag == "a" and attr == "href"]
        for url in FORK_LINKS:
            check(url in all_hrefs, f"{rel}: missing lineage link {url}")

        metas = {m.get("name") or m.get("property"): m.get("content", "") for m in p.meta}
        check(bool(metas.get("description")), f"{rel}: missing meta description")
        desc = metas.get("description", "")
        titles.setdefault(p.title.strip(), []).append(rel)
        descriptions.setdefault(desc, []).append(rel)

        if not is_404:
            canonical_links = [m.get("href", "") for m in p.links_meta if m.get("rel") == "canonical"]
            check(len(canonical_links) == 1, f"{rel}: expected one canonical, got {len(canonical_links)}")
            expected_canonical = canonical_url_for(path)
            check(canonical_links == [expected_canonical], f"{rel}: canonical {canonical_links} != {expected_canonical}")
            for link in canonical_links:
                check(not link.endswith(".html") and "index.html" not in link, f"{rel}: canonical contains .html: {link}")

            alt_map = {}
            for m in p.links_meta:
                if m.get("rel") == "alternate" and m.get("hreflang"):
                    alt_map[m["hreflang"]] = m.get("href", "")
            # Find the page key and language from the URL.
            url_path = canonical_url_for(path).removeprefix(SITE)
            lang = "en" if url_path.startswith("/en/") else "de"
            key = None
            for candidate in PAGE_KEYS:
                if page_url(lang, candidate) == url_path:
                    key = candidate
                    break
            check(key is not None, f"{rel}: unknown page URL {url_path}")
            if key:
                de_url = SITE + page_url("de", key)
                en_url = SITE + page_url("en", key)
                check(alt_map.get("de") == de_url, f"{rel}: hreflang de wrong: {alt_map.get('de')}")
                check(alt_map.get("en") == en_url, f"{rel}: hreflang en wrong: {alt_map.get('en')}")
                check(alt_map.get("x-default") == de_url, f"{rel}: hreflang x-default wrong: {alt_map.get('x-default')}")
                check(metas.get("og:url") == expected_canonical, f"{rel}: og:url wrong")
                expected_image = "og.png" if lang == "de" else "og-en.png"
                check(metas.get("og:image") == f"{SITE}/{expected_image}", f"{rel}: og:image wrong: {metas.get('og:image')}")
                expected_locale = "de_DE" if lang == "de" else "en_US"
                check(metas.get("og:locale") == expected_locale, f"{rel}: og:locale wrong")
                check(metas.get("og:type") == "website", f"{rel}: og:type missing/wrong")
                check(bool(metas.get("og:title")), f"{rel}: og:title missing")
                check(bool(metas.get("og:description")), f"{rel}: og:description missing")
                check(metas.get("og:image:width") == "1200" and metas.get("og:image:height") == "630", f"{rel}: og:image size wrong")
                check(bool(metas.get("og:image:alt")), f"{rel}: og:image:alt missing")
                check(metas.get("twitter:card") == "summary_large_image", f"{rel}: twitter:card missing")
                check(bool(metas.get("twitter:image")), f"{rel}: twitter:image missing")
                central = "https://netcee.de/datenschutz" if lang == "de" else "https://netcee.de/privacy"
                hrefs = [v for tag, attr, v in p.links if tag == "a" and attr == "href"]
                check(central in hrefs, f"{rel}: missing central privacy link {central}")
                check("mailto:info@netcee.de" in hrefs, f"{rel}: missing contact email link")
                local_privacy = page_url(lang, "privacy")
                local_imprint = page_url(lang, "imprint")
                check(local_privacy in hrefs, f"{rel}: missing local privacy link {local_privacy}")
                check(local_imprint in hrefs, f"{rel}: missing local imprint link {local_imprint}")
                other_lang = "en" if lang == "de" else "de"
                check(page_url(other_lang, key) in hrefs, f"{rel}: missing language switch link")
                # Self-link to current page in nav is expected; link to central privacy must be https.
                check("http://" not in path.read_text(encoding="utf-8"), f"{rel}: insecure http:// URL in page")
        else:
            check(metas.get("robots") == "noindex", "404.html: missing noindex")
            hrefs = [v for tag, attr, v in p.links if tag == "a" and attr == "href"]
            check("https://netcee.de/datenschutz" in hrefs and "https://netcee.de/privacy" in hrefs, "404.html: missing central privacy links")

        # Images carry alt, width and height.
        for img in p.images:
            check("alt" in img, f"{rel}: img without alt: {img.get('src')}")
            check(bool(img.get("width")) and bool(img.get("height")), f"{rel}: img without dimensions: {img.get('src')}")
            check(not img.get("src", "").startswith("http"), f"{rel}: remote image: {img.get('src')}")

        # Scripts and stylesheets stay local.
        for script in p.scripts:
            src = script.get("src", "")
            if src:
                check(src.startswith("/"), f"{rel}: non-local script: {src}")
        for m in p.links_meta:
            if m.get("rel") == "stylesheet":
                href = m.get("href", "")
                check(href.startswith("/"), f"{rel}: non-local stylesheet: {href}")

        # Internal links and fragments.
        for tag, attr, value in p.links:
            if not value or value.startswith(("mailto:", "tel:", "data:")):
                continue
            split = urlsplit(value)
            if split.scheme in ("http", "https"):
                check(value.startswith("https://") or value == SITE + page_url(expected_lang, "home") or value.startswith(SITE),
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
            # Check that href to local paths uses trailing slash for directories.

    for title, rels in titles.items():
        check(len(rels) == 1, f"duplicate title {title!r} in {rels}")
    for desc, rels in descriptions.items():
        if desc:
            check(len(rels) == 1, f"duplicate meta description in {rels}")

    # Sitemap parity.
    sitemap = ET.parse(ROOT / "sitemap.xml").getroot()
    ns = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9", "xhtml": "http://www.w3.org/1999/xhtml"}
    locs = {}
    for url in sitemap.findall("sm:url", ns):
        loc = url.findtext("sm:loc", default="", namespaces=ns)
        check(loc not in locs, f"sitemap: duplicate loc {loc}")
        alts = {l.attrib.get("hreflang"): l.attrib.get("href") for l in url.findall("xhtml:link", ns)}
        locs[loc] = alts
    expected_locs = {SITE + page_url(lang, key) for key in PAGE_KEYS for lang in LANGS}
    check(set(locs) == expected_locs, f"sitemap URLs differ: extra={set(locs)-expected_locs}, missing={expected_locs-set(locs)}")
    for key in PAGE_KEYS:
        de_url = SITE + page_url("de", key)
        en_url = SITE + page_url("en", key)
        for loc in (de_url, en_url):
            alts = locs.get(loc, {})
            check(alts.get("de") == de_url, f"sitemap {loc}: de alternate wrong")
            check(alts.get("en") == en_url, f"sitemap {loc}: en alternate wrong")
            check(alts.get("x-default") == de_url, f"sitemap {loc}: x-default alternate wrong")

    robots = (ROOT / "robots.txt").read_text(encoding="utf-8")
    check("Sitemap: https://larchcast.netcee.de/sitemap.xml" in robots, "robots.txt does not name the sitemap")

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

    # Required page topics are present in both languages.
    keyword_expectations = {
        ("de", "install"): ("Homebrew", "brew install --cask larchcast", "Quellcode"),
        ("en", "install"): ("Homebrew", "brew install --cask larchcast", "source"),
        ("de", "compatibility"): ("32 von 37", "114 von 147", "Larchcast-Messung", "ausstehend"),
        ("en", "compatibility"): ("32 of 37", "114 of 147", "Larchcast measurement", "pending"),
        ("de", "privacy"): ("netcee.de/datenschutz", "localStorage", "Telemetrie"),
        ("en", "privacy"): ("netcee.de/privacy", "localStorage", "telemetry"),
        ("de", "imprint"): ("Alexander Willner", "DE356813929", "Fork von Tinycast (tinycast.dev)", "Alternative primär zu Raycast (raycast.com)", "aber auch zu Alfred (alfredapp.com)"),
        ("en", "imprint"): ("Alexander Willner", "DE356813929", "fork of Tinycast (tinycast.dev)", "alternative primarily to Raycast (raycast.com)", "but also to Alfred (alfredapp.com)"),
        ("de", "support"): ("GitHub", "Sicherheit"),
        ("en", "support"): ("GitHub", "Security"),
        ("de", "contributing"): ("DCO", "AGPL-3.0-or-later"),
        ("en", "contributing"): ("DCO", "AGPL-3.0-or-later"),
        ("de", "docs"): ("Migration", "AGPL-3.0-or-later"),
        ("en", "docs"): ("Migration", "AGPL-3.0-or-later"),
        ("de", "changelog"): ("0.1.0", "Tinycast v0.22.0"),
        ("en", "changelog"): ("0.1.0", "Tinycast v0.22.0"),
        ("de", "features"): ("Raycast-Erweiterungen", "iCloud"),
        ("en", "features"): ("Raycast extensions", "iCloud"),
        ("de", "home"): ("Unter 100 MB RAM", "Von Raycast umziehen", "Die Palette in zwei Größen", "Auch an Bord", "Fork von Tinycast (tinycast.dev)", "Alternative primär zu Raycast (raycast.com)", "aber auch zu Alfred (alfredapp.com)"),
        ("en", "home"): ("Under 100 MB RAM", "Move over from Raycast", "The palette in two sizes", "Also included", "fork of Tinycast (tinycast.dev)", "alternative primarily to Raycast (raycast.com)", "but also to Alfred (alfredapp.com)"),
        ("de", "docs"): ("Erste Schritte", "Ein Kürzel zuerst lernen"),
        ("en", "docs"): ("Getting started", "Learn one shortcut first"),
    }
    for (lang, key), words in keyword_expectations.items():
        path = page_file(lang, key)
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
