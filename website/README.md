<!-- Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later. -->
# Larchcast website

Static English site for <https://www.larchcast.app>. Hand-written HTML and CSS with no build step, no
framework, no npm dependencies and no external runtime requests.

## Layout

- English is the default at `/` with these pages: `features/`, `install/`, `compatibility/`, `docs/`,
  `changelog/`, `support/`, `contributing/`, `privacy/`, `imprint/`.
- `404.html` is English and served for unknown paths.
- `assets/` holds the stylesheet, two progressive-enhancement scripts (theme choice and copy
  buttons), the gradient mark, the rounded app icon and the two original palette schematics.
  `favicon.ico`, `favicon.svg`, `favicon-16x16.png`, `favicon-32x32.png`, `apple-touch-icon.png`,
  `og.png` and `og-en.png` sit at the root.
- `_headers` sets a self-only Content Security Policy, security headers and cache rules.
  `_redirects` sends `/de`, `/en`, `/datenschutz` and `/impressum` (with their subpaths) to the
  English canonical pages and enforces the trailing slash for `/support` and `/changelog`.
- `robots.txt`, `sitemap.xml` and per-page canonical, Open Graph and Twitter tags are generated into
  the committed HTML; the site deploys exactly as checked in.
- Brand sources and regeneration are documented in [`docs/brand.md`](../docs/brand.md).

## Preview

```sh
python3 -m http.server 8000 --directory website
# open http://localhost:8000/
```

## Checks

```sh
python3 website/scripts/check_site.py
./Scripts/preflight.sh
```

`check_site.py` verifies every local link, fragment, image and stylesheet, canonical URLs, redirect
rules, Open Graph required fields, sitemap parity, the self-only CSP, no inline styles or scripts,
no external fonts/CDNs/cookies/trackers, one `h1`, skip links, image `alt`/dimensions, the current
copyright year, the required page topics, the renderable mark trunk and parallel boughs, the
Tinycast fork wording, the app-launcher comparison to Raycast and Alfred, openness to user
contributions, links to Tinycast, Raycast and Alfred, the absence of Netcee branding and legacy
language markup, and the absence of store references, fork-version wording and the old icon caption.
`preflight.sh` additionally checks branding, all brand assets, notices and the copyright year.

After editing HTML/CSS, check the site in a browser at 390, 768 and 1440 px in light and dark mode,
with keyboard navigation and with reduced motion. The theme button and footer links must stay
reachable without a pointer.

## Cloudflare Pages (Direct Upload)

The site is ready for a Cloudflare Pages project using **Direct Upload**, not a Git-connected build.
The project configuration is empty build command and output directory `website` (or upload the
contents of `website/` directly). No credentials or account IDs live in this repository.

```sh
# Run by whoever owns the Cloudflare account, after the project exists:
wrangler pages deploy website --project-name larchcast --branch main
```

`larchcast.app` and `www.larchcast.app` serve this same Cloudflare Pages project over HTTPS. The
deployed revision must show the current English pages on both domains. Details for the Cloudflare
account access live in the fork plan and Cloudflare operations notes. Verify the deployed site in
a browser (HTTPS certificate, `/`, `/privacy/`, the legacy redirects, 404 page, headers, favicons
and Open Graph image).

No store metadata, store pages, pricing or store links belong on this site. The fork has no store
target, no purchase framework and no payments.
