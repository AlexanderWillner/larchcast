<!-- Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later. -->
# Larchcast website

Static German and English site for <https://larchcast.netcee.de>. Hand-written HTML and CSS with
no build step, no framework, no npm dependencies and no external runtime requests.

## Layout

- German is the default at `/` with these pages: `features/`, `install/`, `compatibility/`, `docs/`,
  `changelog/`, `support/`, `contributing/`, `datenschutz/`, `impressum/`.
- English mirrors them under `/en/` (`privacy/` and `imprint/` are the English legal slugs).
- `404.html` is bilingual and served for unknown paths.
- `assets/` holds the stylesheet, two progressive-enhancement scripts (theme choice and copy
  buttons), the gradient mark, the rounded app icon and the two original palette schematics.
  `favicon.ico`, `favicon.svg`, `favicon-16x16.png`, `favicon-32x32.png`, `apple-touch-icon.png`,
  `og.png` and `og-en.png` sit at the root.
- `_headers` sets a self-only Content Security Policy, security headers and cache rules.
  `_redirects` redirects `/de` and `/de/*` to the German root and enforces the trailing slash for
  `/support` and `/changelog` in both languages.
- `robots.txt`, `sitemap.xml` and per-page canonical, `hreflang`, Open Graph and Twitter tags are
  generated into the committed HTML; the site deploys exactly as checked in.
- Brand sources and regeneration are documented in [`docs/brand.md`](../docs/brand.md).

## Preview

```sh
python3 -m http.server 8000 --directory website
# open http://localhost:8000/ and http://localhost:8000/en/
```

## Checks

```sh
python3 website/scripts/check_site.py
./Scripts/preflight.sh
```

`check_site.py` verifies every local link, fragment, image and stylesheet, canonical/alternate URLs,
Open Graph required fields, sitemap parity, the self-only CSP, no inline styles or scripts, no
external fonts/CDNs/cookies/trackers, one `h1`, skip links, image `alt`/dimensions, the current
copyright year, the required page topics, the renderable mark trunk and parallel boughs, the
Tinycast fork wording and links to Tinycast, Raycast and Alfred, and the absence of store
references, fork-version wording and the old icon caption. `preflight.sh`
additionally checks branding, all brand assets, notices and the copyright year.

After editing HTML/CSS, check the site in a browser at 390, 768 and 1440 px in light and dark mode,
with keyboard navigation and with reduced motion. The header language switch, theme button and
footer links must stay reachable without a pointer.

## Cloudflare Pages (Direct Upload)

The site is ready for a Cloudflare Pages project using **Direct Upload**, not a Git-connected build.
The project configuration is empty build command and output directory `website` (or upload the
contents of `website/` directly). No credentials or account IDs live in this repository.

```sh
# Run by whoever owns the Cloudflare account, after the project exists:
wrangler pages deploy website --project-name larchcast --branch main
```

For the subdomain step, connect `larchcast.netcee.de` to the Pages project and point a `CNAME`
record at `<project>.pages.dev`; keep the existing `*.netcee.de` wildcard `A` record. Details for
the netcee.de zone and account access are in the fork plan and netcee.de operations notes. The
first deploy should be verified in the browser (HTTPS certificate, `/en/`, 404 page, headers,
favicons and Open Graph image) once the captain connects the subdomain.

No store metadata, store pages, pricing or store links belong on this site. The fork has no store
target, no purchase framework and no payments.
