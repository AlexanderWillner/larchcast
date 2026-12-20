# Larchcast modifications

Larchcast is a modified version of **Tinycast** by Abue Ammar. The upstream source is
<https://github.com/abue-ammar/tinycast>, tag `v0.22.0`, commit
`9b36e135d26c1a3c446012e0ca9d372408fa0c94`. The upstream copyright and AGPL-3.0-or-later licence are
preserved in [LICENSE](LICENSE); third-party notices are in [NOTICE.md](NOTICE.md).

**Fork modifications Copyright (C) 2026 Alexander Willner.**
**Modification date: 2026-12-20.**

Changes are listed newest first. Upstream names and links appear only for attribution and migration.
The complete path list relative to `v0.22.0` is at the end of this file.

## Automatic first-launch migration

- Added automatic migration from Tinycast, Raycast, Alfred, Pipcast and legacy backups.
  `MigrationDiscovery` finds read-only sources from `LegacyDataLocations`;
  `MigrationLiveReader` reads live settings, plists, snippets, notes, learning, quicklinks, clipboard
  and extensions, copying SQLite databases into a temporary workspace first; `RaycastMigrationReader`
  reads the newest encrypted `.rayconfig` and extension/script folders; `AlfredMigrationReader` reads
  Alfred preference packages; `BackupMigrationReader` reads `.larchcast` and legacy format archives.
  `MigrationMerger` merges field by field and reports conflicts. `MigrationApplier` applies the plan,
  gates executable commands, extensions and capability switches behind one confirmation, preserves
  quicklink identifiers and aliases, remaps snippet and quicklink hotkeys, and reports Keychain and
  permission items that cannot cross bundle ids. A marker in Application Support makes the automatic
  run happen once; **Settings → General → Re-run migration** repeats it.
- Added `Larchcast/Features/Migration/Model/` (`MigrationTypes`, `MigrationMerger`,
  `MigrationLiveSettings`, `AlfredImport`, `AlfredSnippetImport`, `AlfredQuicklinkImport`,
  `AlfredWorkflowImport`), `Larchcast/Features/Migration/Service/` (`MigrationDiscovery`,
  `MigrationLiveReader`, `MigrationSourceReaders`, `MigrationApplier`, `MigrationCoordinator`,
  `AlfredPreferencesReader`, `AlfredHotkeyImport`) and `Larchcast/Features/Migration/UI/`
  (`MigrationView`, `MigrationWindowController`). Wired onboarding, startup, General settings and
  Settings actions to the coordinator.
- Extended backup hotkey coverage with dictation, quick actions, Apple Shortcuts, snippets and
  extension commands so imported bindings stay dormant until their targets exist. Added staged,
  untouched-checked extension store and command metadata adoption to the extension services, and
  extension-data adoption over the same extension channel selected by the extension code.
- Ported the Alfred reader, snippet template conversion, quicklink mapping, workflow conversion and
  chord mapping from `AlexanderWillner/tinycast` `feat/alfred-import` (`a38dfd5`, credit
  @AlexanderWillner), and the extension store staging, untouched checks and channel adoption model
  from `AlexanderWillner/pipcast` `feat/tinycast-switch` (`9154061`, credit @AlexanderWillner).
  Adapted paths, names, app types and tests to Larchcast and added `docs/features/alfred-import.md`.
- Added `Tests/LarchcastTests/Migration/MigrationTests.swift` covering discovery, live Tinycast and
  Pipcast reading, Raycast passphrase and in-process container fixtures, Alfred package reading,
  format 1 backup archives, conflict reporting, marker one-shot behavior, Keychain hints without
  secret reads, source preservation and extension data adoption. Updated `docs/MIGRATION.md`,
  `README.md`, `PRIVACY.md`, `docs/INSTALL.md` and the in-app migration notice; updated
  `Localizable.xcstrings` for all eight languages.

## Feature queue ports and verification

- Ported snippet tags and tag filtering from upstream Tinycast PR #1538 by @Risengan: tag model,
  markdown frontmatter, store inventory and matching, editor chips and suggestions, palette filter
  menu, backup coverage, tests, localization and feature docs.
- Ported Open Graph link previews from upstream PR #1331 by @anwarulislam: metadata parser,
  ephemeral-session fetch and bounded disk/memory cache, thumbnail and preview stage, clipboard
  info rows and copy actions, local stub network tests, privacy disclosure in the policy and website
  and feature docs. Website icons stay not planned.
- Ported DigUp content matches from upstream PR #1525 by @Livvux after confirming the MIT licence
  and privacy posture: query mapping, helper discovery, filtering, cancellation and tests; Larchcast
  still builds no content index.
- Ported Homebrew upgrade relaunch from upstream PR #1534 by @Mr-Sunglasses: bundle identity policy,
  folder replacement monitor, descendant scanner, coordinator relaunch and tests.
- Ported the settings search scope from the captain's `feat/settings-search-scope` branch: `?`
  launcher scope, screen, tests and docs; number-row chords stay on Favorites and pins only.
- Ported background command HUDs from upstream PR #1486 by @gricials112 with a settled-feedback
  rule: explicit HUDs and settled toasts surface, animated toasts and menu ticks stay silent.
- Ported the Ask AI dictation destination from the captain's `feat/voice-to-ai` branch; rejected
  the branch's localhost MCP server, built-in tools and bearer auth with reasons in
  `docs/PORTING.md`.
- Ported the palette memory-retention closure fix from `fix/palette-memory-retention`.
- Verified already-present work without code changes: snippet dictation sounds (PR #1668),
  x-led currency parsing (PR #1429), AI custom headers (PR #1660), extension store (PR #1396),
  iCloud Sync disabled in the fork (PR #1255), `fix/issue-1389`, dictation live insertion and the
  pinned-only clipboard number-slot policy. `docs/PORTING.md` records each decision and check.

## Extension TCP client and notes numbering

- Ported the extension TCP client and `node:net` address helpers from Pipcast PR #53
  (<https://github.com/mSarheed/pipcast/pull/53>, head commit
  `d34ea2575431aa5d6135b9e65b372ce0535a748a`): added `Scripts/raycast-runtime/src/net.js`,
  `Larchcast/Features/Extensions/Service/ExtensionSocketBridge.swift`, wired `socket.*` in
  `ExtensionHostBridge` with session teardown, rebuilt `Larchcast/Resources/RaycastRuntime.generated.js`,
  added JS fixtures and Swift Testing coverage, and updated `docs/features/extensions.md`.
  `net.createServer` and `tls` still refuse; server sockets stay out of scope.
- Ported the nested ordered-list numbering fix from Pipcast PR #58
  (<https://github.com/mSarheed/pipcast/pull/58>, head commit
  `7ca727c071d0d9808c57be79e0b3dcde47b9f65d`, fixing issue #57): nested ordered lists restart at 1
  under their parent while a top-level run keeps its first number, with updated Swift Testing cases.
- Paths, names, queue labels and test harnesses were adapted to Larchcast's v0.22.0 base.

## Fork and identity isolation

- Renamed the product, source tree, app target, module, test target, schemes, entitlements, icon
  asset directory and config from Tinycast to Larchcast:
  `Larchcast/`, `LarchcastApp.swift`, `Larchcast/Larchcast.entitlements`,
  `Larchcast/larchcast.icon`, `Config/Larchcast.xcconfig`, `Tests/LarchcastTests/` and the
  `Larchcast` scheme. The original app icon, menu-bar mark and Settings previews replace the
  upstream artwork; see “Original brand and static website” below.
- Replaced bundle IDs with `de.netcee.larchcast.app` (stable), `de.netcee.larchcast.app.beta`
  (beta), `de.netcee.larchcast.app.dev` (Debug/Dev) and the `.dictation` helper suffix. Replaced URL
  schemes with `larchcast` and `larchcast-dev`; the Raycast URL schemes (`raycast`, `com.raycast`)
  and the Raycast runtime remain. Replaced the backup UTI with `de.netcee.larchcast.backup` and the
  backup extension with `.larchcast`.
- Replaced `TINYCAST_*` build settings with `LARCHCAST_*` and the `Tinycast` Xcode scheme with
  `Larchcast`. Config paths now use `~/.config/larchcast` and `~/.config/larchcast-dev`.
- Updated visible copy, Localizable.xcstrings, Info.plist strings, docs, scripts and workflows to
  Larchcast and `larchcast.netcee.de`. The fork's links are
  <https://larchcast.netcee.de>, <https://github.com/AlexanderWillner/larchcast>,
  <https://larchcast.netcee.de/support> and <info@netcee.de>. Upstream Discord, X and support
  contacts were removed.
- Kept `Larchcast/Platform/LegacyDataLocations.swift` as the read-only list of earlier data
  locations: Tinycast bundle-ID support directories, `~/.config/tinycast*`, Raycast config and
  extensions, Alfred preferences and Pipcast settings. Nothing there is deleted or modified.
- Added `Larchcast/Platform/ForkFeatures.swift` with the fork switches for services that still need
  fork-owned infrastructure.
- Deleted the upstream provisioning profiles under `Config/Profiles/` and removed the host-specific
  `Config/Local.xcconfig` guidance for the upstream Development team.

## Disabled upstream services until the fork owns them

- **CloudSync:** `ForkFeatures.cloudSyncEnabled` is `false`. `AppSettings.iCloudSyncEnabled` and
  `CloudSyncCoordinator` stay off, the iCloud Sync settings pane and tab were removed, and releases
  carry no iCloud or push entitlements, no provisioning profile and no CloudKit schema check. The
  dormant CloudSync source and `Config/CloudKit/schema.ckdb` remain for a future own container.
- **Currency conversion and crypto rates:** `ForkFeatures.currencyConversionEnabled` is `false`.
  `CurrencyRateStore` is a cache-only stub: it has no `URLSession`, no `CurrencyFeed` call, no
  refresh loop and no 24-hour schedule; its injected fetch closure is a test seam defaulting to nil.
  Currency queries report "Currency conversion is disabled." instead of blaming the network. The
  calculator's conversion engine is unchanged for a later own rate service.
- **Flight tracker:** `ForkFeatures.flightTrackerEnabled` is `false`. `FlightService.url(for:)`
  builds no request, `FlightService.lookup` returns `.unavailable`, the flight widget is left out of
  the gallery and its settings section and active flight lookup are gated.
- **Weather:** kept MET Norway forecasts with the fork's User-Agent
  `Larchcast/<version> https://larchcast.netcee.de` and a visible MET Norway (CC BY 4.0) credit in
  Weather settings and docs.

## Original brand and static website

- Designed the original Larchcast mark (three larch boughs and a trunk inside two broadcast rings)
  and the 1024 px full-bleed app icon master with opaque RGB background and no baked mask. The
  Icon Composer bundle `Larchcast/larchcast.icon/` now references `larchcast-icon.svg`; the app
  menu-bar template is `Larchcast/Assets.xcassets/MenuBarIcon.imageset/larchcast-menubar.svg` and
  `Brand/source/` holds every vector source. `Brand/app-icon/` adds the standard `.iconset`,
  `Larchcast.icns`, and dark and tinted 1024 renditions; `Brand/menu-bar/` holds raster proofs.
  `Scripts/gen-brand-assets.sh` regenerates all assets locally from `Brand/source/` and
  `docs/brand.md` records the concept, palette, typography, sources, generation and checks.
- Replaced the remaining upstream product artwork: `docs/images/icon.png` is now the original
  rounded icon, the two `WindowModeCompact`/`WindowModeExpanded` previews are original schematic
  illustrations, and the unused upstream `docs/screenshot.jpg` was deleted. Third-party provider
  icons in `Assets.xcassets/AIBrand*` and social-brand icons remain third-party marks, not upstream
  Tinycast art.
- Rebuilt `website/` as a hand-written, no-build static German/English site for
  <https://larchcast.netcee.de>: German at `/`, English at `/en/`, covering product, features,
  install and planned Homebrew casks, measured compatibility (pending Larchcast run; recorded
  upstream baseline and target labelled separately), changelog, docs, privacy, imprint, support
  and contributing, plus a bilingual 404 page. It has local system fonts, no CDNs, analytics,
  cookies or external assets, light/dark themes with a local-storage-only toggle, keyboard and
  reduced-motion support, responsive layouts at 390/768/1440 px, canonical, hreflang, Open Graph,
  sitemap, robots, self-only CSP in `_headers` and Cloudflare Pages `_redirects`.
- Added `website/favicon.*`, `apple-touch-icon.png`, `og.png`, `og-en.png`, `website/assets/mark.svg`
  and `website/assets/app-icon.png`. Added `website/scripts/check_site.py` and
  `Scripts/check_brand_assets.py` and the read-only `Scripts/preflight.sh` for branding, notices,
  brand assets, copyright year and the site; updated `Scripts/check-branding.sh` to reject any
  upstream artwork hash.
- Updated `Larchcast/Info.plist` `NSHumanReadableCopyright` to the 2026 fork notice with Tinycast
  attribution and AGPL-3.0-or-later. Documented the site’s local preview and Cloudflare Pages
  Direct Upload path in `website/README.md`; no deployment, DNS change, account action or
  credential was performed.

## Notices, release metadata and tooling

- Updated [README.md](README.md) as a fork README, [LICENSE](LICENSE) with the fork copyright and
  upstream attribution, and [NOTICE.md](NOTICE.md) with the fork notice and current paths. Added
  this file; `LICENSE`, `NOTICE.md` and `MODIFICATIONS.md` are bundled as app resources.
- Replaced the upstream Raycast-extension removal notice with fork migration guidance: manual
  import of Raycast exports (Settings > Backup) and built Raycast extensions (Settings > Extensions)
  works and a Larchcast backup can be imported; `.rayconfig` imports ask once for their passphrase, and macOS
  permissions and Keychain secrets must be granted once in Larchcast.
- Removed the upstream website directory and its workflows/upload script, the AI-coauthor workflow
  and the GitLab mirror workflow. Updated the release workflow for Larchcast's bundle IDs, cask
  names and signing identity placeholder, removed the upstream team ID, provisioning profile,
  CloudKit check, Discord announcement and website dispatch. `Scripts/release-notes.sh` no longer
  emits a Discord message.
- Updated `Scripts/verify-signature.sh` to assert the absence of an embedded profile and iCloud/push
  entitlements, and kept the hardened-runtime and timestamped Developer ID checks.
- Added `Scripts/check-branding.sh` to guard against upstream identity, removed services and
  StoreKit/App Store code creeping back in, including the generated Xcode project and update key.
- Removed the upstream Tinycast update public key from `Larchcast/Info.plist`; updates fail closed
  until the fork's own release key is added.
- Marked the upstream contributor agreement in
  `CONTRIBUTOR_LICENSE_AND_FEEDBACK_AGREEMENT.md` as not applicable to Larchcast and documented
  Developer Certificate of Origin sign-off in `CONTRIBUTING.md`.
- Restored upstream issue and discussion numbers to `abue-ammar/tinycast` for attribution, while
  links for creating new discussions stay on `AlexanderWillner/larchcast`.
- No Mac App Store target, StoreKit, in-app purchase or payment code was added. The fork stays
  AGPL-3.0-or-later; corresponding source is this repository and its published source archives.

## Open contribution governance, docs and repository setup

- Opened contributions to everyone: removed the maintainer-only issue form and the vouch-request
  discussion template, kept blank issues, issues, Discussions and PRs open to any contributor, and
  removed every vouch, approved-issue and auto-close gate. AI tools may be credited with
  `Co-authored-by:` trailers; AI help is disclosed instead of banned.
- Rewrote `CONTRIBUTING.md` for DCO sign-off, inbound = outbound AGPL-3.0-or-later (no CLA; upstream
  agreement not applicable), tests, AI help disclosure and open PRs. Replaced the project code of
  conduct with Contributor Covenant 2.1 (`CODE_OF_CONDUCT.md`), and added `SECURITY.md`,
  `SUPPORT.md`, `MAINTAINERS.md` (two maintainers), `PRIVACY.md` and `AGENTS.md` open-rule guidance.
- Added issue forms (`bug_report.yml`, `feature_request.yml`, `compatibility_report.yml`) and open
  `config.yml`, updated the PR template and discussion templates, `.github/labels.json`,
  `.github/CODEOWNERS` for runtime, workflows, release and migration paths, and
  `.github/repository-settings.json` for the open repository settings.
- Added docs: `docs/INSTALL.md`, `docs/MIGRATION.md`, `docs/COMPATIBILITY.md`, `docs/GOVERNANCE.md` and
  `docs/PROVENANCE.md`; updated `docs/README.md`, `docs/release.md`, `README.md` and `AGENTS.md`.
- Added `.github/issue-seeds/` with 25 work-queue issues from `mSarheed/pipcast` issue #55, PRs #53
  and #58, the upstream PRs and the captain's branches, plus `Scripts/seed-issues.js`.
  Recorded upstream attribution and ported PR authors, branches and credit in `docs/PROVENANCE.md`.
- Added `Scripts/check-governance.js` (local open-governance gate), `Scripts/repo-settings.js`
  (GitHub API verify/apply for settings, branch protection, labels and discussion categories) and
  `Scripts/test-fork-pr.sh` (local unsolicited-fork-PR simulation).

## Changed files from upstream v0.22.0

`git diff --name-status v0.22.0..HEAD`:

```text
A	.github/CODEOWNERS
M	.github/DISCUSSION_TEMPLATE/feature-requests-ideas.yml
M	.github/DISCUSSION_TEMPLATE/issue-triage.yml
D	.github/DISCUSSION_TEMPLATE/vouch-request.yml
M	.github/FUNDING.yml
A	.github/ISSUE_TEMPLATE/bug_report.yml
A	.github/ISSUE_TEMPLATE/compatibility_report.yml
M	.github/ISSUE_TEMPLATE/config.yml
A	.github/ISSUE_TEMPLATE/feature_request.yml
D	.github/ISSUE_TEMPLATE/issue.yml
M	.github/PULL_REQUEST_TEMPLATE.md
A	.github/issue-seeds/README.md
A	.github/issue-seeds/ai-api-routes-pr-1464.md
A	.github/issue-seeds/alfred-import-pr-1372.md
A	.github/issue-seeds/currency-country-dollar-pr-1429.md
A	.github/issue-seeds/dictation-sounds-pr-1668.md
A	.github/issue-seeds/digup-file-search-pr-1525.md
A	.github/issue-seeds/docs-agents-contributing.md
A	.github/issue-seeds/evaluate-voice-to-ai.md
A	.github/issue-seeds/got-node-semantics-gaps.md
A	.github/issue-seeds/homebrew-cask-depends-on-reference.md
A	.github/issue-seeds/mcp-fixes-pr-1465.md
A	.github/issue-seeds/open-graph-previews-pr-1331.md
A	.github/issue-seeds/palette-number-slots.md
A	.github/issue-seeds/port-homebrew-relaunch-pr-1534.md
A	.github/issue-seeds/port-pr-53-tcp-net-shim.md
A	.github/issue-seeds/port-pr-58-notes-nested-numbering.md
A	.github/issue-seeds/quicklink-keyword-pr-1371.md
A	.github/issue-seeds/scheduled-hud-pr-1486.md
A	.github/issue-seeds/settings-search-scope.md
A	.github/issue-seeds/snippet-tags-pr-1538.md
A	.github/issue-seeds/tinycast-switch-migration.md
A	.github/issue-seeds/verify-ai-custom-headers-pr-1660.md
A	.github/issue-seeds/verify-already-present-branches.md
A	.github/issue-seeds/verify-extension-store-pr-1396.md
A	.github/issue-seeds/verify-icloud-sync-pr-1255.md
A	.github/issue-seeds/verify-palette-memory-retention.md
A	.github/labels.json
A	.github/repository-settings.json
D	.github/workflows/coauthors.yml
A	.github/workflows/compatibility.yml
D	.github/workflows/gitlab-mirror.yml
M	.github/workflows/macos-fallback.yml
M	.github/workflows/release.yml
D	.github/workflows/website.yml
M	.gitignore
M	.swiftlint.yml
M	.vscode/launch.json
M	.vscode/tasks.json
M	AGENTS.md
A	Brand/app-icon/Larchcast.icns
A	Brand/app-icon/larchcast-icon-1024.png
A	Brand/app-icon/larchcast-icon-dark-1024.png
A	Brand/app-icon/larchcast-icon-tinted-1024.png
A	Brand/app-icon/larchcast.iconset/icon_128x128.png
A	Brand/app-icon/larchcast.iconset/icon_128x128@2x.png
A	Brand/app-icon/larchcast.iconset/icon_16x16.png
A	Brand/app-icon/larchcast.iconset/icon_16x16@2x.png
A	Brand/app-icon/larchcast.iconset/icon_256x256.png
A	Brand/app-icon/larchcast.iconset/icon_256x256@2x.png
A	Brand/app-icon/larchcast.iconset/icon_32x32.png
A	Brand/app-icon/larchcast.iconset/icon_32x32@2x.png
A	Brand/app-icon/larchcast.iconset/icon_512x512.png
A	Brand/app-icon/larchcast.iconset/icon_512x512@2x.png
A	Brand/menu-bar/larchcast-menubar-18.png
A	Brand/menu-bar/larchcast-menubar-36.png
A	Brand/menu-bar/larchcast-menubar.svg
A	Brand/source/larchcast-favicon.svg
A	Brand/source/larchcast-icon.svg
A	Brand/source/larchcast-mark.svg
A	Brand/source/larchcast-menubar.svg
A	Brand/source/og-de.svg
A	Brand/source/og-en.svg
A	Brand/source/window-mode-compact.svg
A	Brand/source/window-mode-expanded.svg
M	CODE_OF_CONDUCT.md
M	CONTRIBUTING.md
M	CONTRIBUTOR_LICENSE_AND_FEEDBACK_AGREEMENT.md
R100	Config/Tinycast.xcconfig	Config/Larchcast.xcconfig
D	Config/Profiles/Tinycast_Beta_Developer_ID.provisionprofile
D	Config/Profiles/Tinycast_Developer_ID.provisionprofile
M	LICENSE
A	Larchcast.xcodeproj/project.pbxproj
R100	Tinycast.xcodeproj/project.xcworkspace/contents.xcworkspacedata	Larchcast.xcodeproj/project.xcworkspace/contents.xcworkspacedata
R071	Tinycast.xcodeproj/xcshareddata/xcschemes/Tinycast.xcscheme	Larchcast.xcodeproj/xcshareddata/xcschemes/Larchcast.xcscheme
R100	Tinycast/App/AppCore+SettingsProcess.swift	Larchcast/App/AppCore+SettingsProcess.swift
R095	Tinycast/App/AppCore.swift	Larchcast/App/AppCore.swift
R100	Tinycast/App/AppDelegate.swift	Larchcast/App/AppDelegate.swift
R097	Tinycast/App/TinycastApp.swift	Larchcast/App/LarchcastApp.swift
R091	Tinycast/App/MenuBarItem.swift	Larchcast/App/MenuBarItem.swift
R100	Tinycast/App/ProcessLink+Role.swift	Larchcast/App/ProcessLink+Role.swift
R079	Tinycast/App/ProcessRole.swift	Larchcast/App/ProcessRole.swift
R100	Tinycast/App/SettingsApp.swift	Larchcast/App/SettingsApp.swift
R100	Tinycast/App/SharedStateMirror.swift	Larchcast/App/SharedStateMirror.swift
R100	Tinycast/Assets.xcassets/AIBrandClaude.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandClaude.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandClaude.imageset/claude.svg	Larchcast/Assets.xcassets/AIBrandClaude.imageset/claude.svg
R100	Tinycast/Assets.xcassets/AIBrandCursor.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandCursor.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandCursor.imageset/cursor.svg	Larchcast/Assets.xcassets/AIBrandCursor.imageset/cursor.svg
R100	Tinycast/Assets.xcassets/AIBrandDeepSeek.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandDeepSeek.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandDeepSeek.imageset/deepseek.svg	Larchcast/Assets.xcassets/AIBrandDeepSeek.imageset/deepseek.svg
R100	Tinycast/Assets.xcassets/AIBrandGemini.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandGemini.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandGemini.imageset/googlegemini.svg	Larchcast/Assets.xcassets/AIBrandGemini.imageset/googlegemini.svg
R100	Tinycast/Assets.xcassets/AIBrandGrok.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandGrok.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandGrok.imageset/grok.svg	Larchcast/Assets.xcassets/AIBrandGrok.imageset/grok.svg
R100	Tinycast/Assets.xcassets/AIBrandKimi.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandKimi.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandKimi.imageset/kimi.svg	Larchcast/Assets.xcassets/AIBrandKimi.imageset/kimi.svg
R100	Tinycast/Assets.xcassets/AIBrandMeta.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandMeta.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandMeta.imageset/meta.svg	Larchcast/Assets.xcassets/AIBrandMeta.imageset/meta.svg
R100	Tinycast/Assets.xcassets/AIBrandMiniMax.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandMiniMax.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandMiniMax.imageset/minimax.svg	Larchcast/Assets.xcassets/AIBrandMiniMax.imageset/minimax.svg
R100	Tinycast/Assets.xcassets/AIBrandMistral.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandMistral.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandMistral.imageset/mistralai.svg	Larchcast/Assets.xcassets/AIBrandMistral.imageset/mistralai.svg
R100	Tinycast/Assets.xcassets/AIBrandOpenAI.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandOpenAI.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandOpenAI.imageset/openai.svg	Larchcast/Assets.xcassets/AIBrandOpenAI.imageset/openai.svg
R100	Tinycast/Assets.xcassets/AIBrandOpenCode.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandOpenCode.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandOpenCode.imageset/opencode.svg	Larchcast/Assets.xcassets/AIBrandOpenCode.imageset/opencode.svg
R100	Tinycast/Assets.xcassets/AIBrandOpenRouter.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandOpenRouter.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandOpenRouter.imageset/openrouter.svg	Larchcast/Assets.xcassets/AIBrandOpenRouter.imageset/openrouter.svg
R100	Tinycast/Assets.xcassets/AIBrandPerplexity.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandPerplexity.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandPerplexity.imageset/perplexity.svg	Larchcast/Assets.xcassets/AIBrandPerplexity.imageset/perplexity.svg
R100	Tinycast/Assets.xcassets/AIBrandQwen.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandQwen.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandQwen.imageset/qwen.svg	Larchcast/Assets.xcassets/AIBrandQwen.imageset/qwen.svg
R100	Tinycast/Assets.xcassets/AIBrandX.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandX.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandX.imageset/x.svg	Larchcast/Assets.xcassets/AIBrandX.imageset/x.svg
R100	Tinycast/Assets.xcassets/AIBrandZAI.imageset/Contents.json	Larchcast/Assets.xcassets/AIBrandZAI.imageset/Contents.json
R100	Tinycast/Assets.xcassets/AIBrandZAI.imageset/zai.svg	Larchcast/Assets.xcassets/AIBrandZAI.imageset/zai.svg
R100	Tinycast/Assets.xcassets/BrandDiscord.imageset/Contents.json	Larchcast/Assets.xcassets/BrandDiscord.imageset/Contents.json
R100	Tinycast/Assets.xcassets/BrandDiscord.imageset/discord.svg	Larchcast/Assets.xcassets/BrandDiscord.imageset/discord.svg
R100	Tinycast/Assets.xcassets/BrandGitHub.imageset/Contents.json	Larchcast/Assets.xcassets/BrandGitHub.imageset/Contents.json
R100	Tinycast/Assets.xcassets/BrandGitHub.imageset/github.svg	Larchcast/Assets.xcassets/BrandGitHub.imageset/github.svg
R100	Tinycast/Assets.xcassets/BrandX.imageset/Contents.json	Larchcast/Assets.xcassets/BrandX.imageset/Contents.json
R100	Tinycast/Assets.xcassets/BrandX.imageset/x.svg	Larchcast/Assets.xcassets/BrandX.imageset/x.svg
R100	Tinycast/Assets.xcassets/Contents.json	Larchcast/Assets.xcassets/Contents.json
R084	Tinycast/Assets.xcassets/MenuBarIcon.imageset/Contents.json	Larchcast/Assets.xcassets/MenuBarIcon.imageset/Contents.json
A	Larchcast/Assets.xcassets/MenuBarIcon.imageset/larchcast-menubar.svg
R100	Tinycast/Assets.xcassets/WindowModeCompact.imageset/Contents.json	Larchcast/Assets.xcassets/WindowModeCompact.imageset/Contents.json
A	Larchcast/Assets.xcassets/WindowModeCompact.imageset/compact.jpg
R100	Tinycast/Assets.xcassets/WindowModeExpanded.imageset/Contents.json	Larchcast/Assets.xcassets/WindowModeExpanded.imageset/Contents.json
A	Larchcast/Assets.xcassets/WindowModeExpanded.imageset/expanded.jpg
R100	Tinycast/Assets.xcassets/bluetooth.imageset/Contents.json	Larchcast/Assets.xcassets/bluetooth.imageset/Contents.json
R100	Tinycast/Assets.xcassets/bluetooth.imageset/bluetooth.svg	Larchcast/Assets.xcassets/bluetooth.imageset/bluetooth.svg
R092	Tinycast/DesignSystem/BarButton.swift	Larchcast/DesignSystem/BarButton.swift
R100	Tinycast/DesignSystem/BrandArtwork.swift	Larchcast/DesignSystem/BrandArtwork.swift
R100	Tinycast/DesignSystem/ColorDot.swift	Larchcast/DesignSystem/ColorDot.swift
R100	Tinycast/DesignSystem/EntryIconView.swift	Larchcast/DesignSystem/EntryIconView.swift
R100	Tinycast/DesignSystem/FormFieldChrome.swift	Larchcast/DesignSystem/FormFieldChrome.swift
R100	Tinycast/DesignSystem/FormRow.swift	Larchcast/DesignSystem/FormRow.swift
R078	Tinycast/DesignSystem/FormTextArea.swift	Larchcast/DesignSystem/FormTextArea.swift
R100	Tinycast/DesignSystem/FormTextInput.swift	Larchcast/DesignSystem/FormTextInput.swift
R100	Tinycast/DesignSystem/GlassEffectView.swift	Larchcast/DesignSystem/GlassEffectView.swift
R100	Tinycast/DesignSystem/IconTile.swift	Larchcast/DesignSystem/IconTile.swift
R100	Tinycast/DesignSystem/IconTint.swift	Larchcast/DesignSystem/IconTint.swift
R100	Tinycast/DesignSystem/InlineArgumentFields.swift	Larchcast/DesignSystem/InlineArgumentFields.swift
R087	Tinycast/DesignSystem/Interaction/AnimatedPanel.swift	Larchcast/DesignSystem/Interaction/AnimatedPanel.swift
R100	Tinycast/DesignSystem/Interaction/FocusRelease.swift	Larchcast/DesignSystem/Interaction/FocusRelease.swift
R100	Tinycast/DesignSystem/Interaction/KeyboardFocus.swift	Larchcast/DesignSystem/Interaction/KeyboardFocus.swift
R100	Tinycast/DesignSystem/Interaction/Motion.swift	Larchcast/DesignSystem/Interaction/Motion.swift
R100	Tinycast/DesignSystem/Interaction/PanelTransition.swift	Larchcast/DesignSystem/Interaction/PanelTransition.swift
R100	Tinycast/DesignSystem/Interaction/RightClick.swift	Larchcast/DesignSystem/Interaction/RightClick.swift
R100	Tinycast/DesignSystem/Interaction/RowClick.swift	Larchcast/DesignSystem/Interaction/RowClick.swift
R100	Tinycast/DesignSystem/Interaction/WindowDragHandle.swift	Larchcast/DesignSystem/Interaction/WindowDragHandle.swift
R099	Tinycast/DesignSystem/InterfaceMetrics.swift	Larchcast/DesignSystem/InterfaceMetrics.swift
R100	Tinycast/DesignSystem/KeyCapChip.swift	Larchcast/DesignSystem/KeyCapChip.swift
R100	Tinycast/DesignSystem/ModalActionButtonStyle.swift	Larchcast/DesignSystem/ModalActionButtonStyle.swift
R100	Tinycast/DesignSystem/PlaceholderMenuButton.swift	Larchcast/DesignSystem/PlaceholderMenuButton.swift
R097	Tinycast/DesignSystem/PopoverMenu.swift	Larchcast/DesignSystem/PopoverMenu.swift
R100	Tinycast/DesignSystem/RedactedPlaceholder.swift	Larchcast/DesignSystem/RedactedPlaceholder.swift
R100	Tinycast/DesignSystem/RedactedText.swift	Larchcast/DesignSystem/RedactedText.swift
R100	Tinycast/DesignSystem/ResultRowSymbol.swift	Larchcast/DesignSystem/ResultRowSymbol.swift
R100	Tinycast/DesignSystem/RevealableSecureField.swift	Larchcast/DesignSystem/RevealableSecureField.swift
R100	Tinycast/DesignSystem/Scrolling/EdgeDissolve.swift	Larchcast/DesignSystem/Scrolling/EdgeDissolve.swift
R100	Tinycast/DesignSystem/Scrolling/OverflowFade.swift	Larchcast/DesignSystem/Scrolling/OverflowFade.swift
R100	Tinycast/DesignSystem/Scrolling/ScrollIntent.swift	Larchcast/DesignSystem/Scrolling/ScrollIntent.swift
R100	Tinycast/DesignSystem/Scrolling/SelectionFollowing.swift	Larchcast/DesignSystem/Scrolling/SelectionFollowing.swift
R100	Tinycast/DesignSystem/Scrolling/SelectionReveal.swift	Larchcast/DesignSystem/Scrolling/SelectionReveal.swift
R100	Tinycast/DesignSystem/Scrolling/ThinScrollbar.swift	Larchcast/DesignSystem/Scrolling/ThinScrollbar.swift
R099	Tinycast/DesignSystem/SettingsComponents.swift	Larchcast/DesignSystem/SettingsComponents.swift
R100	Tinycast/DesignSystem/SteadySegmentedPicker.swift	Larchcast/DesignSystem/SteadySegmentedPicker.swift
R100	Tinycast/DesignSystem/SymbolImage.swift	Larchcast/DesignSystem/SymbolImage.swift
R100	Tinycast/DesignSystem/SymbolPicker.swift	Larchcast/DesignSystem/SymbolPicker.swift
R099	Tinycast/DesignSystem/Theme.swift	Larchcast/DesignSystem/Theme.swift
R097	Tinycast/Features/AI/Model/AIAttachmentPolicy.swift	Larchcast/Features/AI/Model/AIAttachmentPolicy.swift
R100	Tinycast/Features/AI/Model/AIBrand.swift	Larchcast/Features/AI/Model/AIBrand.swift
R099	Tinycast/Features/AI/Model/AIConnection.swift	Larchcast/Features/AI/Model/AIConnection.swift
R100	Tinycast/Features/AI/Model/AIConnectionKeyPolicy.swift	Larchcast/Features/AI/Model/AIConnectionKeyPolicy.swift
R100	Tinycast/Features/AI/Model/AIConversationOpenPolicy.swift	Larchcast/Features/AI/Model/AIConversationOpenPolicy.swift
R100	Tinycast/Features/AI/Model/AIInstructions.swift	Larchcast/Features/AI/Model/AIInstructions.swift
R100	Tinycast/Features/AI/Model/AIModelDiscovery.swift	Larchcast/Features/AI/Model/AIModelDiscovery.swift
R074	Tinycast/Features/AI/Model/AIPreamble.swift	Larchcast/Features/AI/Model/AIPreamble.swift
R099	Tinycast/Features/AI/Model/AIProviderFailure.swift	Larchcast/Features/AI/Model/AIProviderFailure.swift
R100	Tinycast/Features/AI/Model/AIRequest.swift	Larchcast/Features/AI/Model/AIRequest.swift
R100	Tinycast/Features/AI/Model/AIRequestBody.swift	Larchcast/Features/AI/Model/AIRequestBody.swift
R100	Tinycast/Features/AI/Model/AIRequestHeaders.swift	Larchcast/Features/AI/Model/AIRequestHeaders.swift
R100	Tinycast/Features/AI/Model/AIResponsesDecoder.swift	Larchcast/Features/AI/Model/AIResponsesDecoder.swift
R100	Tinycast/Features/AI/Model/AIRetention.swift	Larchcast/Features/AI/Model/AIRetention.swift
R100	Tinycast/Features/AI/Model/AIStreamDecoder.swift	Larchcast/Features/AI/Model/AIStreamDecoder.swift
R100	Tinycast/Features/AI/Model/AIThinkTagDecoder.swift	Larchcast/Features/AI/Model/AIThinkTagDecoder.swift
R100	Tinycast/Features/AI/Model/AITool.swift	Larchcast/Features/AI/Model/AITool.swift
R100	Tinycast/Features/AI/Model/AIToolRounds.swift	Larchcast/Features/AI/Model/AIToolRounds.swift
R093	Tinycast/Features/AI/Model/AIToolServer.swift	Larchcast/Features/AI/Model/AIToolServer.swift
R100	Tinycast/Features/AI/Model/AppleIntelligence.swift	Larchcast/Features/AI/Model/AppleIntelligence.swift
R100	Tinycast/Features/AI/Model/ChatChoices.swift	Larchcast/Features/AI/Model/ChatChoices.swift
R100	Tinycast/Features/AI/Model/ChatCitations.swift	Larchcast/Features/AI/Model/ChatCitations.swift
R100	Tinycast/Features/AI/Model/ChatFind.swift	Larchcast/Features/AI/Model/ChatFind.swift
R100	Tinycast/Features/AI/Model/ChatGPTSubscription.swift	Larchcast/Features/AI/Model/ChatGPTSubscription.swift
R100	Tinycast/Features/AI/Model/ChatMessage.swift	Larchcast/Features/AI/Model/ChatMessage.swift
R094	Tinycast/Features/AI/Model/ChatPreset.swift	Larchcast/Features/AI/Model/ChatPreset.swift
R097	Tinycast/Features/AI/Model/ChatPresetStore.swift	Larchcast/Features/AI/Model/ChatPresetStore.swift
R100	Tinycast/Features/AI/Model/ChatReferences.swift	Larchcast/Features/AI/Model/ChatReferences.swift
R100	Tinycast/Features/AI/Model/ChatSession.swift	Larchcast/Features/AI/Model/ChatSession.swift
R100	Tinycast/Features/AI/Model/ChatSyncPayload.swift	Larchcast/Features/AI/Model/ChatSyncPayload.swift
R100	Tinycast/Features/AI/Model/ChatTitle.swift	Larchcast/Features/AI/Model/ChatTitle.swift
R100	Tinycast/Features/AI/Model/ChatToolScope.swift	Larchcast/Features/AI/Model/ChatToolScope.swift
R097	Tinycast/Features/AI/Model/ClaudeControlProtocol.swift	Larchcast/Features/AI/Model/ClaudeControlProtocol.swift
R092	Tinycast/Features/AI/Model/ClaudeMCPLaunch.swift	Larchcast/Features/AI/Model/ClaudeMCPLaunch.swift
R100	Tinycast/Features/AI/Model/CodexAppServerProtocol.swift	Larchcast/Features/AI/Model/CodexAppServerProtocol.swift
R094	Tinycast/Features/AI/Model/CodexMCPLaunch.swift	Larchcast/Features/AI/Model/CodexMCPLaunch.swift
R098	Tinycast/Features/AI/Model/InstalledAI.swift	Larchcast/Features/AI/Model/InstalledAI.swift
R095	Tinycast/Features/AI/Model/InstalledAILaunch.swift	Larchcast/Features/AI/Model/InstalledAILaunch.swift
R100	Tinycast/Features/AI/Model/InstalledAIStream.swift	Larchcast/Features/AI/Model/InstalledAIStream.swift
R100	Tinycast/Features/AI/Model/JSONValue.swift	Larchcast/Features/AI/Model/JSONValue.swift
R100	Tinycast/Features/AI/Model/MarkdownBlock.swift	Larchcast/Features/AI/Model/MarkdownBlock.swift
R100	Tinycast/Features/AI/Model/MarkdownMath.swift	Larchcast/Features/AI/Model/MarkdownMath.swift
R094	Tinycast/Features/AI/Model/MathFormula.swift	Larchcast/Features/AI/Model/MathFormula.swift
R100	Tinycast/Features/AI/Model/MathNode.swift	Larchcast/Features/AI/Model/MathNode.swift
R100	Tinycast/Features/AI/Model/MathSymbolCatalog.swift	Larchcast/Features/AI/Model/MathSymbolCatalog.swift
R092	Tinycast/Features/AI/Model/OpenCodeMCPLaunch.swift	Larchcast/Features/AI/Model/OpenCodeMCPLaunch.swift
R095	Tinycast/Features/AI/Model/PlanUsage+Claude.swift	Larchcast/Features/AI/Model/PlanUsage+Claude.swift
R100	Tinycast/Features/AI/Model/PlanUsage+Codex.swift	Larchcast/Features/AI/Model/PlanUsage+Codex.swift
R100	Tinycast/Features/AI/Model/PlanUsage.swift	Larchcast/Features/AI/Model/PlanUsage.swift
R100	Tinycast/Features/AI/Model/PlanUsageAlertPolicy.swift	Larchcast/Features/AI/Model/PlanUsageAlertPolicy.swift
R100	Tinycast/Features/AI/Model/PlanUsageEntry.swift	Larchcast/Features/AI/Model/PlanUsageEntry.swift
R100	Tinycast/Features/AI/Model/PlanUsageFormat.swift	Larchcast/Features/AI/Model/PlanUsageFormat.swift
R100	Tinycast/Features/AI/Model/PlanUsagePin.swift	Larchcast/Features/AI/Model/PlanUsagePin.swift
R100	Tinycast/Features/AI/Model/SyntaxGrammar.swift	Larchcast/Features/AI/Model/SyntaxGrammar.swift
R100	Tinycast/Features/AI/Model/SyntaxHighlighter.swift	Larchcast/Features/AI/Model/SyntaxHighlighter.swift
R100	Tinycast/Features/AI/Model/SyntaxStructuredLexers.swift	Larchcast/Features/AI/Model/SyntaxStructuredLexers.swift
R100	Tinycast/Features/AI/Service/AIModelDiscoveryService.swift	Larchcast/Features/AI/Service/AIModelDiscoveryService.swift
R100	Tinycast/Features/AI/Service/AIProvider.swift	Larchcast/Features/AI/Service/AIProvider.swift
R100	Tinycast/Features/AI/Service/AIProviderFactory.swift	Larchcast/Features/AI/Service/AIProviderFactory.swift
R100	Tinycast/Features/AI/Service/AIToolLoopProvider.swift	Larchcast/Features/AI/Service/AIToolLoopProvider.swift
R100	Tinycast/Features/AI/Service/AppleIntelligenceProvider.swift	Larchcast/Features/AI/Service/AppleIntelligenceProvider.swift
R100	Tinycast/Features/AI/Service/ChatGPTSubscriptionManager.swift	Larchcast/Features/AI/Service/ChatGPTSubscriptionManager.swift
R100	Tinycast/Features/AI/Service/ChatHistoryStore.swift	Larchcast/Features/AI/Service/ChatHistoryStore.swift
R100	Tinycast/Features/AI/Service/ChatPresetSyncSource.swift	Larchcast/Features/AI/Service/ChatPresetSyncSource.swift
R100	Tinycast/Features/AI/Service/ChatSyncSource.swift	Larchcast/Features/AI/Service/ChatSyncSource.swift
R097	Tinycast/Features/AI/Service/CodexAppServerClient.swift	Larchcast/Features/AI/Service/CodexAppServerClient.swift
R098	Tinycast/Features/AI/Service/CodexTurnRunner.swift	Larchcast/Features/AI/Service/CodexTurnRunner.swift
R099	Tinycast/Features/AI/Service/HTTPAIProvider.swift	Larchcast/Features/AI/Service/HTTPAIProvider.swift
R100	Tinycast/Features/AI/Service/InstalledAIEnvironmentKeychain.swift	Larchcast/Features/AI/Service/InstalledAIEnvironmentKeychain.swift
R098	Tinycast/Features/AI/Service/InstalledAIManager.swift	Larchcast/Features/AI/Service/InstalledAIManager.swift
R100	Tinycast/Features/AI/Service/InstalledAIProbe.swift	Larchcast/Features/AI/Service/InstalledAIProbe.swift
R096	Tinycast/Features/AI/Service/InstalledCLIProvider.swift	Larchcast/Features/AI/Service/InstalledCLIProvider.swift
R100	Tinycast/Features/AI/Service/OpenCodeCatalogService.swift	Larchcast/Features/AI/Service/OpenCodeCatalogService.swift
R098	Tinycast/Features/AI/Service/OpenCodeMCPBridge.swift	Larchcast/Features/AI/Service/OpenCodeMCPBridge.swift
R100	Tinycast/Features/AI/Service/OpenCodeServer.swift	Larchcast/Features/AI/Service/OpenCodeServer.swift
R100	Tinycast/Features/AI/Service/PlanUsageMonitor.swift	Larchcast/Features/AI/Service/PlanUsageMonitor.swift
R100	Tinycast/Features/AI/Settings/AIConnectionEditorPanel.swift	Larchcast/Features/AI/Settings/AIConnectionEditorPanel.swift
R100	Tinycast/Features/AI/Settings/AIModelChecklist.swift	Larchcast/Features/AI/Settings/AIModelChecklist.swift
R100	Tinycast/Features/AI/Settings/AIModelSelectionRows.swift	Larchcast/Features/AI/Settings/AIModelSelectionRows.swift
R097	Tinycast/Features/AI/Settings/AIProviderAdvancedSection.swift	Larchcast/Features/AI/Settings/AIProviderAdvancedSection.swift
R099	Tinycast/Features/AI/Settings/AIProvidersPanel.swift	Larchcast/Features/AI/Settings/AIProvidersPanel.swift
R100	Tinycast/Features/AI/Settings/AISettingsStore.swift	Larchcast/Features/AI/Settings/AISettingsStore.swift
R098	Tinycast/Features/AI/Settings/AISettingsView.swift	Larchcast/Features/AI/Settings/AISettingsView.swift
R100	Tinycast/Features/AI/Settings/ChatPresetEditorPanel.swift	Larchcast/Features/AI/Settings/ChatPresetEditorPanel.swift
R100	Tinycast/Features/AI/Settings/ChatPresetsSection.swift	Larchcast/Features/AI/Settings/ChatPresetsSection.swift
R100	Tinycast/Features/AI/Settings/SystemPromptEditor.swift	Larchcast/Features/AI/Settings/SystemPromptEditor.swift
R099	Tinycast/Features/AI/UI/AIChatCoordinator.swift	Larchcast/Features/AI/UI/AIChatCoordinator.swift
R099	Tinycast/Features/AI/UI/AIChatDetailView.swift	Larchcast/Features/AI/UI/AIChatDetailView.swift
R100	Tinycast/Features/AI/UI/AIChatSidebarView.swift	Larchcast/Features/AI/UI/AIChatSidebarView.swift
R100	Tinycast/Features/AI/UI/AIChatSplitViewController.swift	Larchcast/Features/AI/UI/AIChatSplitViewController.swift
R099	Tinycast/Features/AI/UI/AIChatState.swift	Larchcast/Features/AI/UI/AIChatState.swift
R100	Tinycast/Features/AI/UI/AIChatSurfacesState.swift	Larchcast/Features/AI/UI/AIChatSurfacesState.swift
R100	Tinycast/Features/AI/UI/AIChatWindowChrome.swift	Larchcast/Features/AI/UI/AIChatWindowChrome.swift
R100	Tinycast/Features/AI/UI/AIEmptyState.swift	Larchcast/Features/AI/UI/AIEmptyState.swift
R100	Tinycast/Features/AI/UI/AIModelMenu.swift	Larchcast/Features/AI/UI/AIModelMenu.swift
R100	Tinycast/Features/AI/UI/AIModelOption.swift	Larchcast/Features/AI/UI/AIModelOption.swift
R100	Tinycast/Features/AI/UI/AIScreen.swift	Larchcast/Features/AI/UI/AIScreen.swift
R100	Tinycast/Features/AI/UI/ChatAttachmentReader.swift	Larchcast/Features/AI/UI/ChatAttachmentReader.swift
R100	Tinycast/Features/AI/UI/ChatComposerChips.swift	Larchcast/Features/AI/UI/ChatComposerChips.swift
R098	Tinycast/Features/AI/UI/ChatComposerTextView.swift	Larchcast/Features/AI/UI/ChatComposerTextView.swift
R100	Tinycast/Features/AI/UI/ChatCopyButton.swift	Larchcast/Features/AI/UI/ChatCopyButton.swift
R100	Tinycast/Features/AI/UI/ChatFindState.swift	Larchcast/Features/AI/UI/ChatFindState.swift
R100	Tinycast/Features/AI/UI/ChatHistoryScreen.swift	Larchcast/Features/AI/UI/ChatHistoryScreen.swift
R100	Tinycast/Features/AI/UI/ChatHistoryView.swift	Larchcast/Features/AI/UI/ChatHistoryView.swift
R099	Tinycast/Features/AI/UI/ChatMarkdownRenderer.swift	Larchcast/Features/AI/UI/ChatMarkdownRenderer.swift
R100	Tinycast/Features/AI/UI/ChatMarkdownText.swift	Larchcast/Features/AI/UI/ChatMarkdownText.swift
R100	Tinycast/Features/AI/UI/ChatSuggestionChips.swift	Larchcast/Features/AI/UI/ChatSuggestionChips.swift
R100	Tinycast/Features/AI/UI/ChatTextHighlight.swift	Larchcast/Features/AI/UI/ChatTextHighlight.swift
R100	Tinycast/Features/AI/UI/ChatTranscriptView.swift	Larchcast/Features/AI/UI/ChatTranscriptView.swift
R100	Tinycast/Features/AI/UI/MarkdownCodeView.swift	Larchcast/Features/AI/UI/MarkdownCodeView.swift
R100	Tinycast/Features/AI/UI/MarkdownInline.swift	Larchcast/Features/AI/UI/MarkdownInline.swift
R100	Tinycast/Features/AI/UI/MarkdownTableView.swift	Larchcast/Features/AI/UI/MarkdownTableView.swift
R100	Tinycast/Features/AI/UI/MarkdownView.swift	Larchcast/Features/AI/UI/MarkdownView.swift
R100	Tinycast/Features/AI/UI/MathAttachmentCell.swift	Larchcast/Features/AI/UI/MathAttachmentCell.swift
R100	Tinycast/Features/AI/UI/MathBox.swift	Larchcast/Features/AI/UI/MathBox.swift
R100	Tinycast/Features/AI/UI/MathFont.swift	Larchcast/Features/AI/UI/MathFont.swift
R100	Tinycast/Features/AI/UI/MathLayoutEngine.swift	Larchcast/Features/AI/UI/MathLayoutEngine.swift
R100	Tinycast/Features/AI/UI/PlanUsageCoordinator.swift	Larchcast/Features/AI/UI/PlanUsageCoordinator.swift
R100	Tinycast/Features/AI/UI/PlanUsageGauge.swift	Larchcast/Features/AI/UI/PlanUsageGauge.swift
R100	Tinycast/Features/AI/UI/PlanUsageLevel+Tint.swift	Larchcast/Features/AI/UI/PlanUsageLevel+Tint.swift
R100	Tinycast/Features/AI/UI/PlanUsageMenuBarController.swift	Larchcast/Features/AI/UI/PlanUsageMenuBarController.swift
R100	Tinycast/Features/AI/UI/PlanUsageSection.swift	Larchcast/Features/AI/UI/PlanUsageSection.swift
R100	Tinycast/Features/AI/UI/QuickAICoordinator.swift	Larchcast/Features/AI/UI/QuickAICoordinator.swift
R095	Tinycast/Features/AppleShortcuts/Model/AppleShortcut.swift	Larchcast/Features/AppleShortcuts/Model/AppleShortcut.swift
R100	Tinycast/Features/AppleShortcuts/Service/AppleShortcutRunner.swift	Larchcast/Features/AppleShortcuts/Service/AppleShortcutRunner.swift
R100	Tinycast/Features/AppleShortcuts/Settings/AppleShortcutsSettingsView.swift	Larchcast/Features/AppleShortcuts/Settings/AppleShortcutsSettingsView.swift
R099	Tinycast/Features/AppleShortcuts/UI/AppleShortcutCoordinator.swift	Larchcast/Features/AppleShortcuts/UI/AppleShortcutCoordinator.swift
R097	Tinycast/Features/Backup/Model/BackupArchive.swift	Larchcast/Features/Backup/Model/BackupArchive.swift
R098	Tinycast/Features/Backup/Model/BackupBundle.swift	Larchcast/Features/Backup/Model/BackupBundle.swift
R100	Tinycast/Features/Backup/Model/BackupCategory.swift	Larchcast/Features/Backup/Model/BackupCategory.swift
R100	Tinycast/Features/Backup/Model/BackupClipboardItem.swift	Larchcast/Features/Backup/Model/BackupClipboardItem.swift
R100	Tinycast/Features/Backup/Model/BackupExclusion.swift	Larchcast/Features/Backup/Model/BackupExclusion.swift
R091	Tinycast/Features/Backup/Model/BackupManifest.swift	Larchcast/Features/Backup/Model/BackupManifest.swift
R100	Tinycast/Features/Backup/Model/RaycastImport.swift	Larchcast/Features/Backup/Model/RaycastImport.swift
R100	Tinycast/Features/Backup/Model/RaycastImportError.swift	Larchcast/Features/Backup/Model/RaycastImportError.swift
R095	Tinycast/Features/Backup/Model/SettingsBackup.swift	Larchcast/Features/Backup/Model/SettingsBackup.swift
R100	Tinycast/Features/Backup/Model/SettingsBackupCoverage.swift	Larchcast/Features/Backup/Model/SettingsBackupCoverage.swift
R097	Tinycast/Features/Backup/Service/BackupActions.swift	Larchcast/Features/Backup/Service/BackupActions.swift
R100	Tinycast/Features/Backup/Service/BackupApplier.swift	Larchcast/Features/Backup/Service/BackupApplier.swift
R100	Tinycast/Features/Backup/Service/BackupComposer.swift	Larchcast/Features/Backup/Service/BackupComposer.swift
R100	Tinycast/Features/Backup/Service/BackupStaging.swift	Larchcast/Features/Backup/Service/BackupStaging.swift
R100	Tinycast/Features/Backup/Service/RaycastDecoder.swift	Larchcast/Features/Backup/Service/RaycastDecoder.swift
R100	Tinycast/Features/Backup/Service/RaycastImportReader.swift	Larchcast/Features/Backup/Service/RaycastImportReader.swift
R100	Tinycast/Features/Backup/Service/Scrypt.swift	Larchcast/Features/Backup/Service/Scrypt.swift
R092	Tinycast/Features/Backup/Service/SettingsBackup+Stores.swift	Larchcast/Features/Backup/Service/SettingsBackup+Stores.swift
R100	Tinycast/Features/Backup/Settings/BackupCategorySelection.swift	Larchcast/Features/Backup/Settings/BackupCategorySelection.swift
R098	Tinycast/Features/Backup/Settings/BackupSettingsView.swift	Larchcast/Features/Backup/Settings/BackupSettingsView.swift
R100	Tinycast/Features/Backup/Settings/RaycastImportSelection.swift	Larchcast/Features/Backup/Settings/RaycastImportSelection.swift
R095	Tinycast/Features/Calculator/Model/CalcCurrency.swift	Larchcast/Features/Calculator/Model/CalcCurrency.swift
R100	Tinycast/Features/Calculator/Model/CalcDateFacts.swift	Larchcast/Features/Calculator/Model/CalcDateFacts.swift
R100	Tinycast/Features/Calculator/Model/CalcDateFormatters.swift	Larchcast/Features/Calculator/Model/CalcDateFormatters.swift
R100	Tinycast/Features/Calculator/Model/CalcDateTime.swift	Larchcast/Features/Calculator/Model/CalcDateTime.swift
R100	Tinycast/Features/Calculator/Model/CalcDimension.swift	Larchcast/Features/Calculator/Model/CalcDimension.swift
R098	Tinycast/Features/Calculator/Model/CalcEngine.swift	Larchcast/Features/Calculator/Model/CalcEngine.swift
R099	Tinycast/Features/Calculator/Model/CalcExpressionParser.swift	Larchcast/Features/Calculator/Model/CalcExpressionParser.swift
R100	Tinycast/Features/Calculator/Model/CalcFinance.swift	Larchcast/Features/Calculator/Model/CalcFinance.swift
R100	Tinycast/Features/Calculator/Model/CalcFormatter.swift	Larchcast/Features/Calculator/Model/CalcFormatter.swift
R100	Tinycast/Features/Calculator/Model/CalcGrowth.swift	Larchcast/Features/Calculator/Model/CalcGrowth.swift
R100	Tinycast/Features/Calculator/Model/CalcHolidays.swift	Larchcast/Features/Calculator/Model/CalcHolidays.swift
R100	Tinycast/Features/Calculator/Model/CalcMath.swift	Larchcast/Features/Calculator/Model/CalcMath.swift
R100	Tinycast/Features/Calculator/Model/CalcMixedUnits.swift	Larchcast/Features/Calculator/Model/CalcMixedUnits.swift
R100	Tinycast/Features/Calculator/Model/CalcNumberBase.swift	Larchcast/Features/Calculator/Model/CalcNumberBase.swift
R100	Tinycast/Features/Calculator/Model/CalcNumberForm.swift	Larchcast/Features/Calculator/Model/CalcNumberForm.swift
R100	Tinycast/Features/Calculator/Model/CalcNumberFormat.swift	Larchcast/Features/Calculator/Model/CalcNumberFormat.swift
R100	Tinycast/Features/Calculator/Model/CalcOperator.swift	Larchcast/Features/Calculator/Model/CalcOperator.swift
R100	Tinycast/Features/Calculator/Model/CalcPercent.swift	Larchcast/Features/Calculator/Model/CalcPercent.swift
R100	Tinycast/Features/Calculator/Model/CalcPitch.swift	Larchcast/Features/Calculator/Model/CalcPitch.swift
R100	Tinycast/Features/Calculator/Model/CalcPixelDensity.swift	Larchcast/Features/Calculator/Model/CalcPixelDensity.swift
R098	Tinycast/Features/Calculator/Model/CalcQuantity.swift	Larchcast/Features/Calculator/Model/CalcQuantity.swift
R100	Tinycast/Features/Calculator/Model/CalcQuestion.swift	Larchcast/Features/Calculator/Model/CalcQuestion.swift
R100	Tinycast/Features/Calculator/Model/CalcRatePhrases.swift	Larchcast/Features/Calculator/Model/CalcRatePhrases.swift
R100	Tinycast/Features/Calculator/Model/CalcRounding.swift	Larchcast/Features/Calculator/Model/CalcRounding.swift
R100	Tinycast/Features/Calculator/Model/CalcScience.swift	Larchcast/Features/Calculator/Model/CalcScience.swift
R100	Tinycast/Features/Calculator/Model/CalcSplit.swift	Larchcast/Features/Calculator/Model/CalcSplit.swift
R100	Tinycast/Features/Calculator/Model/CalcSpokenMath.swift	Larchcast/Features/Calculator/Model/CalcSpokenMath.swift
R100	Tinycast/Features/Calculator/Model/CalcStatistics.swift	Larchcast/Features/Calculator/Model/CalcStatistics.swift
R100	Tinycast/Features/Calculator/Model/CalcSubstance.swift	Larchcast/Features/Calculator/Model/CalcSubstance.swift
R100	Tinycast/Features/Calculator/Model/CalcText.swift	Larchcast/Features/Calculator/Model/CalcText.swift
R100	Tinycast/Features/Calculator/Model/CalcTimeZone.swift	Larchcast/Features/Calculator/Model/CalcTimeZone.swift
R100	Tinycast/Features/Calculator/Model/CalcTimestamp.swift	Larchcast/Features/Calculator/Model/CalcTimestamp.swift
R100	Tinycast/Features/Calculator/Model/CalcToken.swift	Larchcast/Features/Calculator/Model/CalcToken.swift
R100	Tinycast/Features/Calculator/Model/CalcTokenizer.swift	Larchcast/Features/Calculator/Model/CalcTokenizer.swift
R100	Tinycast/Features/Calculator/Model/CalcUnitCatalog.swift	Larchcast/Features/Calculator/Model/CalcUnitCatalog.swift
R100	Tinycast/Features/Calculator/Model/CalcUnitExpression.swift	Larchcast/Features/Calculator/Model/CalcUnitExpression.swift
R100	Tinycast/Features/Calculator/Model/CalcUnits.swift	Larchcast/Features/Calculator/Model/CalcUnits.swift
R100	Tinycast/Features/Calculator/Model/CalcValue.swift	Larchcast/Features/Calculator/Model/CalcValue.swift
R100	Tinycast/Features/Calculator/Model/CalcZoneSchedule.swift	Larchcast/Features/Calculator/Model/CalcZoneSchedule.swift
R100	Tinycast/Features/Calculator/Model/CountryZoneData.generated.swift	Larchcast/Features/Calculator/Model/CountryZoneData.generated.swift
R100	Tinycast/Features/Calculator/Model/CurrencyData.generated.swift	Larchcast/Features/Calculator/Model/CurrencyData.generated.swift
R100	Tinycast/Features/Calculator/Model/CurrencyFeed.swift	Larchcast/Features/Calculator/Model/CurrencyFeed.swift
R100	Tinycast/Features/Calculator/Model/UnitCategory.swift	Larchcast/Features/Calculator/Model/UnitCategory.swift
R100	Tinycast/Features/Calculator/Model/UnitDef.swift	Larchcast/Features/Calculator/Model/UnitDef.swift
R100	Tinycast/Features/Calculator/Service/CalculatorHistoryStore.swift	Larchcast/Features/Calculator/Service/CalculatorHistoryStore.swift
A	Larchcast/Features/Calculator/Service/CurrencyRateStore.swift
R100	Tinycast/Features/Calculator/Service/RegionNumberFormatMonitor.swift	Larchcast/Features/Calculator/Service/RegionNumberFormatMonitor.swift
R100	Tinycast/Features/Calculator/UI/CalculatorCardView.swift	Larchcast/Features/Calculator/UI/CalculatorCardView.swift
R100	Tinycast/Features/Calculator/UI/CalculatorCoordinator.swift	Larchcast/Features/Calculator/UI/CalculatorCoordinator.swift
R100	Tinycast/Features/Calculator/UI/CalculatorHistoryScreen.swift	Larchcast/Features/Calculator/UI/CalculatorHistoryScreen.swift
R100	Tinycast/Features/Calculator/UI/CalculatorHistoryView.swift	Larchcast/Features/Calculator/UI/CalculatorHistoryView.swift
R100	Tinycast/Features/Calendar/Model/AutoJoinPolicy.swift	Larchcast/Features/Calendar/Model/AutoJoinPolicy.swift
R100	Tinycast/Features/Calendar/Model/EventDraft.swift	Larchcast/Features/Calendar/Model/EventDraft.swift
R100	Tinycast/Features/Calendar/Model/MeetingCalendar.swift	Larchcast/Features/Calendar/Model/MeetingCalendar.swift
R100	Tinycast/Features/Calendar/Model/MeetingDay.swift	Larchcast/Features/Calendar/Model/MeetingDay.swift
R100	Tinycast/Features/Calendar/Model/MeetingDetails.swift	Larchcast/Features/Calendar/Model/MeetingDetails.swift
R100	Tinycast/Features/Calendar/Model/MeetingEvent.swift	Larchcast/Features/Calendar/Model/MeetingEvent.swift
R100	Tinycast/Features/Calendar/Model/MeetingLink.swift	Larchcast/Features/Calendar/Model/MeetingLink.swift
R092	Tinycast/Features/Calendar/Model/MeetingSpan.swift	Larchcast/Features/Calendar/Model/MeetingSpan.swift
R096	Tinycast/Features/Calendar/Model/MenuBarSummary.swift	Larchcast/Features/Calendar/Model/MenuBarSummary.swift
R100	Tinycast/Features/Calendar/Model/UpcomingWindow.swift	Larchcast/Features/Calendar/Model/UpcomingWindow.swift
R099	Tinycast/Features/Calendar/Service/CalendarStore.swift	Larchcast/Features/Calendar/Service/CalendarStore.swift
R100	Tinycast/Features/Calendar/Service/MeetingClock.swift	Larchcast/Features/Calendar/Service/MeetingClock.swift
R100	Tinycast/Features/Calendar/Service/MeetingLauncher.swift	Larchcast/Features/Calendar/Service/MeetingLauncher.swift
R098	Tinycast/Features/Calendar/Settings/CalendarSettingsView.swift	Larchcast/Features/Calendar/Settings/CalendarSettingsView.swift
R097	Tinycast/Features/Calendar/UI/CalendarCoordinator.swift	Larchcast/Features/Calendar/UI/CalendarCoordinator.swift
R100	Tinycast/Features/Calendar/UI/CalendarMenuBarItem.swift	Larchcast/Features/Calendar/UI/CalendarMenuBarItem.swift
R100	Tinycast/Features/Calendar/UI/CameraPreviewController.swift	Larchcast/Features/Calendar/UI/CameraPreviewController.swift
R100	Tinycast/Features/Calendar/UI/CameraPreviewView.swift	Larchcast/Features/Calendar/UI/CameraPreviewView.swift
R100	Tinycast/Features/Calendar/UI/EventEditorScreen.swift	Larchcast/Features/Calendar/UI/EventEditorScreen.swift
R100	Tinycast/Features/Calendar/UI/EventEditorSession.swift	Larchcast/Features/Calendar/UI/EventEditorSession.swift
R100	Tinycast/Features/Calendar/UI/EventEditorView.swift	Larchcast/Features/Calendar/UI/EventEditorView.swift
R100	Tinycast/Features/Calendar/UI/MeetingCardView.swift	Larchcast/Features/Calendar/UI/MeetingCardView.swift
R100	Tinycast/Features/Calendar/UI/MeetingDetailsScreen.swift	Larchcast/Features/Calendar/UI/MeetingDetailsScreen.swift
R100	Tinycast/Features/Calendar/UI/MeetingDetailsView.swift	Larchcast/Features/Calendar/UI/MeetingDetailsView.swift
R100	Tinycast/Features/Calendar/UI/MeetingRowParts.swift	Larchcast/Features/Calendar/UI/MeetingRowParts.swift
R098	Tinycast/Features/Calendar/UI/ScheduleScreen.swift	Larchcast/Features/Calendar/UI/ScheduleScreen.swift
R100	Tinycast/Features/Calendar/UI/ScheduleView.swift	Larchcast/Features/Calendar/UI/ScheduleView.swift
R100	Tinycast/Features/Camera/Service/CameraSession.swift	Larchcast/Features/Camera/Service/CameraSession.swift
R100	Tinycast/Features/Camera/UI/CameraButton.swift	Larchcast/Features/Camera/UI/CameraButton.swift
R100	Tinycast/Features/Camera/UI/CameraCoordinator.swift	Larchcast/Features/Camera/UI/CameraCoordinator.swift
R100	Tinycast/Features/Camera/UI/CameraPanel.swift	Larchcast/Features/Camera/UI/CameraPanel.swift
R096	Tinycast/Features/Camera/UI/CameraStage.swift	Larchcast/Features/Camera/UI/CameraStage.swift
R100	Tinycast/Features/Camera/UI/CameraView.swift	Larchcast/Features/Camera/UI/CameraView.swift
R068	Tinycast/Features/Clipboard/Model/ClipDragPayload.swift	Larchcast/Features/Clipboard/Model/ClipDragPayload.swift
R100	Tinycast/Features/Clipboard/Model/ClipboardFileKind.swift	Larchcast/Features/Clipboard/Model/ClipboardFileKind.swift
R100	Tinycast/Features/Clipboard/Model/ClipboardFilter.swift	Larchcast/Features/Clipboard/Model/ClipboardFilter.swift
R099	Tinycast/Features/Clipboard/Model/ClipboardStore.swift	Larchcast/Features/Clipboard/Model/ClipboardStore.swift
R100	Tinycast/Features/Clipboard/Model/ColorFormat.swift	Larchcast/Features/Clipboard/Model/ColorFormat.swift
R100	Tinycast/Features/Clipboard/Model/ColorSpaces.swift	Larchcast/Features/Clipboard/Model/ColorSpaces.swift
R100	Tinycast/Features/Clipboard/Model/ColorValue.swift	Larchcast/Features/Clipboard/Model/ColorValue.swift
A	Larchcast/Features/Clipboard/Model/LinkMetadataParser.swift
R100	Tinycast/Features/Clipboard/Model/PasteSequence.swift	Larchcast/Features/Clipboard/Model/PasteSequence.swift
R100	Tinycast/Features/Clipboard/Model/RaycastClipboardImport.swift	Larchcast/Features/Clipboard/Model/RaycastClipboardImport.swift
R095	Tinycast/Features/Clipboard/Service/ClipboardManager.swift	Larchcast/Features/Clipboard/Service/ClipboardManager.swift
R100	Tinycast/Features/Clipboard/Service/ClipboardSyncSource.swift	Larchcast/Features/Clipboard/Service/ClipboardSyncSource.swift
R100	Tinycast/Features/Clipboard/Service/ClipboardTextExtractor.swift	Larchcast/Features/Clipboard/Service/ClipboardTextExtractor.swift
R100	Tinycast/Features/Clipboard/Service/ClipboardTextHelper.swift	Larchcast/Features/Clipboard/Service/ClipboardTextHelper.swift
R097	Tinycast/Features/Clipboard/Service/ClipboardTextIndexer.swift	Larchcast/Features/Clipboard/Service/ClipboardTextIndexer.swift
R097	Tinycast/Features/Clipboard/Service/ClipboardTextWorker.swift	Larchcast/Features/Clipboard/Service/ClipboardTextWorker.swift
A	Larchcast/Features/Clipboard/Service/LinkOGImageStore.swift
R095	Tinycast/Features/Clipboard/Service/Paster.swift	Larchcast/Features/Clipboard/Service/Paster.swift
R100	Tinycast/Features/Clipboard/Settings/ClipboardSettingsView.swift	Larchcast/Features/Clipboard/Settings/ClipboardSettingsView.swift
R100	Tinycast/Features/Clipboard/UI/ClipDrag.swift	Larchcast/Features/Clipboard/UI/ClipDrag.swift
R086	Tinycast/Features/Clipboard/UI/ClipboardCoordinator.swift	Larchcast/Features/Clipboard/UI/ClipboardCoordinator.swift
R100	Tinycast/Features/Clipboard/UI/ClipboardEditField.swift	Larchcast/Features/Clipboard/UI/ClipboardEditField.swift
R100	Tinycast/Features/Clipboard/UI/ClipboardEditRunner.swift	Larchcast/Features/Clipboard/UI/ClipboardEditRunner.swift
R100	Tinycast/Features/Clipboard/UI/ClipboardFilterButton.swift	Larchcast/Features/Clipboard/UI/ClipboardFilterButton.swift
R095	Tinycast/Features/Clipboard/UI/ClipboardScreen.swift	Larchcast/Features/Clipboard/UI/ClipboardScreen.swift
R078	Tinycast/Features/Clipboard/UI/ClipboardView.swift	Larchcast/Features/Clipboard/UI/ClipboardView.swift
R100	Tinycast/Features/Clipboard/UI/ColorPreview.swift	Larchcast/Features/Clipboard/UI/ColorPreview.swift
R100	Tinycast/Features/Clipboard/UI/ColorSwatch.swift	Larchcast/Features/Clipboard/UI/ColorSwatch.swift
R100	Tinycast/Features/Clipboard/UI/FilePreviewStage.swift	Larchcast/Features/Clipboard/UI/FilePreviewStage.swift
A	Larchcast/Features/Clipboard/UI/LinkPreviewStage.swift
R099	Tinycast/Features/CloudSync/Model/CloudSyncStatus.swift	Larchcast/Features/CloudSync/Model/CloudSyncStatus.swift
R100	Tinycast/Features/CloudSync/Model/SyncCategory.swift	Larchcast/Features/CloudSync/Model/SyncCategory.swift
R100	Tinycast/Features/CloudSync/Model/SyncDevice.swift	Larchcast/Features/CloudSync/Model/SyncDevice.swift
R100	Tinycast/Features/CloudSync/Model/SyncEntryKey.swift	Larchcast/Features/CloudSync/Model/SyncEntryKey.swift
R094	Tinycast/Features/CloudSync/Model/SyncExclusion.swift	Larchcast/Features/CloudSync/Model/SyncExclusion.swift
R100	Tinycast/Features/CloudSync/Model/SyncFileName.swift	Larchcast/Features/CloudSync/Model/SyncFileName.swift
R100	Tinycast/Features/CloudSync/Model/SyncLedger.swift	Larchcast/Features/CloudSync/Model/SyncLedger.swift
R100	Tinycast/Features/CloudSync/Model/SyncSettingScope.swift	Larchcast/Features/CloudSync/Model/SyncSettingScope.swift
R100	Tinycast/Features/CloudSync/Model/SyncSourceID.swift	Larchcast/Features/CloudSync/Model/SyncSourceID.swift
R097	Tinycast/Features/CloudSync/Service/CloudSyncAvailability.swift	Larchcast/Features/CloudSync/Service/CloudSyncAvailability.swift
R098	Tinycast/Features/CloudSync/Service/CloudSyncRecordCodec.swift	Larchcast/Features/CloudSync/Service/CloudSyncRecordCodec.swift
R099	Tinycast/Features/CloudSync/Service/CloudSyncSession.swift	Larchcast/Features/CloudSync/Service/CloudSyncSession.swift
R097	Tinycast/Features/CloudSync/Service/CloudSyncStateStore.swift	Larchcast/Features/CloudSync/Service/CloudSyncStateStore.swift
R100	Tinycast/Features/CloudSync/Service/DeviceSyncSource.swift	Larchcast/Features/CloudSync/Service/DeviceSyncSource.swift
R100	Tinycast/Features/CloudSync/Service/RecordSyncSource.swift	Larchcast/Features/CloudSync/Service/RecordSyncSource.swift
R100	Tinycast/Features/CloudSync/Service/SyncSource.swift	Larchcast/Features/CloudSync/Service/SyncSource.swift
R096	Tinycast/Features/CloudSync/UI/CloudSyncCoordinator.swift	Larchcast/Features/CloudSync/UI/CloudSyncCoordinator.swift
R100	Tinycast/Features/CustomCommands/Model/CustomCommand.swift	Larchcast/Features/CustomCommands/Model/CustomCommand.swift
R100	Tinycast/Features/CustomCommands/Model/RaycastScriptImport.swift	Larchcast/Features/CustomCommands/Model/RaycastScriptImport.swift
R097	Tinycast/Features/CustomCommands/Service/ShellCommandRunner.swift	Larchcast/Features/CustomCommands/Service/ShellCommandRunner.swift
R100	Tinycast/Features/CustomCommands/Settings/CommandsSettingsView.swift	Larchcast/Features/CustomCommands/Settings/CommandsSettingsView.swift
R100	Tinycast/Features/CustomCommands/UI/CommandOutputPresenter.swift	Larchcast/Features/CustomCommands/UI/CommandOutputPresenter.swift
R100	Tinycast/Features/CustomCommands/UI/CommandOutputView.swift	Larchcast/Features/CustomCommands/UI/CommandOutputView.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandArgumentsAccessory.swift	Larchcast/Features/CustomCommands/UI/CustomCommandArgumentsAccessory.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandCoordinator.swift	Larchcast/Features/CustomCommands/UI/CustomCommandCoordinator.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandEditorScreen.swift	Larchcast/Features/CustomCommands/UI/CustomCommandEditorScreen.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandEditorSession.swift	Larchcast/Features/CustomCommands/UI/CustomCommandEditorSession.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandEditorView.swift	Larchcast/Features/CustomCommands/UI/CustomCommandEditorView.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandListScreen.swift	Larchcast/Features/CustomCommands/UI/CustomCommandListScreen.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandListView.swift	Larchcast/Features/CustomCommands/UI/CustomCommandListView.swift
R100	Tinycast/Features/CustomCommands/UI/CustomCommandPreview.swift	Larchcast/Features/CustomCommands/UI/CustomCommandPreview.swift
R100	Tinycast/Features/CustomCommands/UI/TerminalLogView.swift	Larchcast/Features/CustomCommands/UI/TerminalLogView.swift
R100	Tinycast/Features/DeepLinks/Model/CustomWindowSize+DeepLink.swift	Larchcast/Features/DeepLinks/Model/CustomWindowSize+DeepLink.swift
R097	Tinycast/Features/DeepLinks/Model/DeepLink.swift	Larchcast/Features/DeepLinks/Model/DeepLink.swift
R097	Tinycast/Features/DeepLinks/Model/DeepLinkConsentPolicy.swift	Larchcast/Features/DeepLinks/Model/DeepLinkConsentPolicy.swift
R100	Tinycast/Features/DeepLinks/Model/DeepLinkInput.swift	Larchcast/Features/DeepLinks/Model/DeepLinkInput.swift
R055	Tinycast/Features/DeepLinks/Model/DeepLinkSource.swift	Larchcast/Features/DeepLinks/Model/DeepLinkSource.swift
R100	Tinycast/Features/DeepLinks/Settings/AllowedDeepLinksSection.swift	Larchcast/Features/DeepLinks/Settings/AllowedDeepLinksSection.swift
R097	Tinycast/Features/DeepLinks/UI/DeepLinkCoordinator.swift	Larchcast/Features/DeepLinks/UI/DeepLinkCoordinator.swift
R100	Tinycast/Features/Dictation/Helper/DictationHelper.swift	Larchcast/Features/Dictation/Helper/DictationHelper.swift
R100	Tinycast/Features/Dictation/Helper/DictationMel.swift	Larchcast/Features/Dictation/Helper/DictationMel.swift
R100	Tinycast/Features/Dictation/Helper/DictationTensor.swift	Larchcast/Features/Dictation/Helper/DictationTensor.swift
R100	Tinycast/Features/Dictation/Helper/DictationTokenizer.swift	Larchcast/Features/Dictation/Helper/DictationTokenizer.swift
R100	Tinycast/Features/Dictation/Helper/Info.plist	Larchcast/Features/Dictation/Helper/Info.plist
R100	Tinycast/Features/Dictation/Helper/ParakeetRecognizer.swift	Larchcast/Features/Dictation/Helper/ParakeetRecognizer.swift
R100	Tinycast/Features/Dictation/Helper/QwenRecognizer.swift	Larchcast/Features/Dictation/Helper/QwenRecognizer.swift
R100	Tinycast/Features/Dictation/Model/DictationAudioChunks.swift	Larchcast/Features/Dictation/Model/DictationAudioChunks.swift
R069	Tinycast/Features/Dictation/Model/DictationDestination.swift	Larchcast/Features/Dictation/Model/DictationDestination.swift
R100	Tinycast/Features/Dictation/Model/DictationIdleRelease.swift	Larchcast/Features/Dictation/Model/DictationIdleRelease.swift
R100	Tinycast/Features/Dictation/Model/DictationLanguage.swift	Larchcast/Features/Dictation/Model/DictationLanguage.swift
R100	Tinycast/Features/Dictation/Model/DictationMode.swift	Larchcast/Features/Dictation/Model/DictationMode.swift
R100	Tinycast/Features/Dictation/Model/DictationModel.swift	Larchcast/Features/Dictation/Model/DictationModel.swift
R100	Tinycast/Features/Dictation/Model/DictationTextFormatter.swift	Larchcast/Features/Dictation/Model/DictationTextFormatter.swift
R100	Tinycast/Features/Dictation/Model/DictationVolumeSnapshot.swift	Larchcast/Features/Dictation/Model/DictationVolumeSnapshot.swift
R098	Tinycast/Features/Dictation/Service/DictationAudioDucker.swift	Larchcast/Features/Dictation/Service/DictationAudioDucker.swift
R097	Tinycast/Features/Dictation/Service/DictationCapture.swift	Larchcast/Features/Dictation/Service/DictationCapture.swift
R095	Tinycast/Features/Dictation/Service/DictationCoordinator.swift	Larchcast/Features/Dictation/Service/DictationCoordinator.swift
R100	Tinycast/Features/Dictation/Service/DictationCueRunner.swift	Larchcast/Features/Dictation/Service/DictationCueRunner.swift
R100	Tinycast/Features/Dictation/Service/DictationInsertionContext.swift	Larchcast/Features/Dictation/Service/DictationInsertionContext.swift
R100	Tinycast/Features/Dictation/Service/DictationModelDownloader.swift	Larchcast/Features/Dictation/Service/DictationModelDownloader.swift
R100	Tinycast/Features/Dictation/Service/DictationModelStore.swift	Larchcast/Features/Dictation/Service/DictationModelStore.swift
R100	Tinycast/Features/Dictation/Service/DictationSpectrum.swift	Larchcast/Features/Dictation/Service/DictationSpectrum.swift
R100	Tinycast/Features/Dictation/Service/DictationWire.swift	Larchcast/Features/Dictation/Service/DictationWire.swift
R096	Tinycast/Features/Dictation/Service/DictationWorker.swift	Larchcast/Features/Dictation/Service/DictationWorker.swift
R096	Tinycast/Features/Dictation/Settings/DictationSettingsView.swift	Larchcast/Features/Dictation/Settings/DictationSettingsView.swift
R100	Tinycast/Features/Dictation/UI/DictationPanel.swift	Larchcast/Features/Dictation/UI/DictationPanel.swift
R100	Tinycast/Features/Dictionary/Model/DictionaryEntry.swift	Larchcast/Features/Dictionary/Model/DictionaryEntry.swift
R100	Tinycast/Features/Dictionary/Model/DictionaryMarkup.swift	Larchcast/Features/Dictionary/Model/DictionaryMarkup.swift
R100	Tinycast/Features/Dictionary/Model/DictionaryScope.swift	Larchcast/Features/Dictionary/Model/DictionaryScope.swift
R100	Tinycast/Features/Dictionary/Service/DictionaryService.swift	Larchcast/Features/Dictionary/Service/DictionaryService.swift
R100	Tinycast/Features/Dictionary/Service/DictionarySession.swift	Larchcast/Features/Dictionary/Service/DictionarySession.swift
R100	Tinycast/Features/Dictionary/UI/DictionaryCoordinator.swift	Larchcast/Features/Dictionary/UI/DictionaryCoordinator.swift
R100	Tinycast/Features/Dictionary/UI/DictionaryEntryView.swift	Larchcast/Features/Dictionary/UI/DictionaryEntryView.swift
R100	Tinycast/Features/Dictionary/UI/DictionaryScreen.swift	Larchcast/Features/Dictionary/UI/DictionaryScreen.swift
R100	Tinycast/Features/Emoji/Model/EmojiCatalog.swift	Larchcast/Features/Emoji/Model/EmojiCatalog.swift
R100	Tinycast/Features/Emoji/Model/EmojiData.generated.swift	Larchcast/Features/Emoji/Model/EmojiData.generated.swift
R100	Tinycast/Features/Emoji/Model/EmojiGridGeometry.swift	Larchcast/Features/Emoji/Model/EmojiGridGeometry.swift
R100	Tinycast/Features/Emoji/Service/EmojiIndex.swift	Larchcast/Features/Emoji/Service/EmojiIndex.swift
R100	Tinycast/Features/Emoji/Service/FrequentEmojiStore.swift	Larchcast/Features/Emoji/Service/FrequentEmojiStore.swift
R100	Tinycast/Features/Emoji/Service/PinnedEmojiStore.swift	Larchcast/Features/Emoji/Service/PinnedEmojiStore.swift
R100	Tinycast/Features/Emoji/Settings/EmojiSettingsView.swift	Larchcast/Features/Emoji/Settings/EmojiSettingsView.swift
R100	Tinycast/Features/Emoji/UI/EmojiCoordinator.swift	Larchcast/Features/Emoji/UI/EmojiCoordinator.swift
R100	Tinycast/Features/Emoji/UI/EmojiGridView.swift	Larchcast/Features/Emoji/UI/EmojiGridView.swift
R100	Tinycast/Features/Emoji/UI/EmojiScreen.swift	Larchcast/Features/Emoji/UI/EmojiScreen.swift
R100	Tinycast/Features/Extensions/Model/ExtensionAppearance.swift	Larchcast/Features/Extensions/Model/ExtensionAppearance.swift
R100	Tinycast/Features/Extensions/Model/ExtensionBootConfig.swift	Larchcast/Features/Extensions/Model/ExtensionBootConfig.swift
R100	Tinycast/Features/Extensions/Model/ExtensionCommandMetadata.swift	Larchcast/Features/Extensions/Model/ExtensionCommandMetadata.swift
R100	Tinycast/Features/Extensions/Model/ExtensionDateExpression.swift	Larchcast/Features/Extensions/Model/ExtensionDateExpression.swift
R098	Tinycast/Features/Extensions/Model/ExtensionDeepLink.swift	Larchcast/Features/Extensions/Model/ExtensionDeepLink.swift
R100	Tinycast/Features/Extensions/Model/ExtensionFormField.swift	Larchcast/Features/Extensions/Model/ExtensionFormField.swift
R100	Tinycast/Features/Extensions/Model/ExtensionFormMetrics.swift	Larchcast/Features/Extensions/Model/ExtensionFormMetrics.swift
R100	Tinycast/Features/Extensions/Model/ExtensionGitHubSource.swift	Larchcast/Features/Extensions/Model/ExtensionGitHubSource.swift
R100	Tinycast/Features/Extensions/Model/ExtensionGridGeometry.swift	Larchcast/Features/Extensions/Model/ExtensionGridGeometry.swift
R100	Tinycast/Features/Extensions/Model/ExtensionGridLayout.swift	Larchcast/Features/Extensions/Model/ExtensionGridLayout.swift
R100	Tinycast/Features/Extensions/Model/ExtensionImageSize.swift	Larchcast/Features/Extensions/Model/ExtensionImageSize.swift
R100	Tinycast/Features/Extensions/Model/ExtensionLaunchError.swift	Larchcast/Features/Extensions/Model/ExtensionLaunchError.swift
R100	Tinycast/Features/Extensions/Model/ExtensionLaunchType.swift	Larchcast/Features/Extensions/Model/ExtensionLaunchType.swift
R100	Tinycast/Features/Extensions/Model/ExtensionListing.swift	Larchcast/Features/Extensions/Model/ExtensionListing.swift
R098	Tinycast/Features/Extensions/Model/ExtensionManifest.swift	Larchcast/Features/Extensions/Model/ExtensionManifest.swift
R100	Tinycast/Features/Extensions/Model/ExtensionMenuBarSnapshot.swift	Larchcast/Features/Extensions/Model/ExtensionMenuBarSnapshot.swift
R100	Tinycast/Features/Extensions/Model/ExtensionPackageManager.swift	Larchcast/Features/Extensions/Model/ExtensionPackageManager.swift
R100	Tinycast/Features/Extensions/Model/ExtensionPickerItem.swift	Larchcast/Features/Extensions/Model/ExtensionPickerItem.swift
R085	Tinycast/Features/Extensions/Model/ExtensionRefreshPolicy.swift	Larchcast/Features/Extensions/Model/ExtensionRefreshPolicy.swift
R100	Tinycast/Features/Extensions/Model/ExtensionRefreshState.swift	Larchcast/Features/Extensions/Model/ExtensionRefreshState.swift
R100	Tinycast/Features/Extensions/Model/ExtensionSearchAccessory.swift	Larchcast/Features/Extensions/Model/ExtensionSearchAccessory.swift
R100	Tinycast/Features/Extensions/Model/ExtensionSearchState.swift	Larchcast/Features/Extensions/Model/ExtensionSearchState.swift
R100	Tinycast/Features/Extensions/Model/ExtensionStoreResponse.swift	Larchcast/Features/Extensions/Model/ExtensionStoreResponse.swift
R100	Tinycast/Features/Extensions/Model/RenderNode.swift	Larchcast/Features/Extensions/Model/RenderNode.swift
R100	Tinycast/Features/Extensions/Service/ExtensionAppearanceStore.swift	Larchcast/Features/Extensions/Service/ExtensionAppearanceStore.swift
R097	Tinycast/Features/Extensions/Service/ExtensionCatalog.swift	Larchcast/Features/Extensions/Service/ExtensionCatalog.swift
R098	Tinycast/Features/Extensions/Service/ExtensionCleanup.swift	Larchcast/Features/Extensions/Service/ExtensionCleanup.swift
R067	Tinycast/Features/Extensions/Service/ExtensionCommandMetadataStore.swift	Larchcast/Features/Extensions/Service/ExtensionCommandMetadataStore.swift
R099	Tinycast/Features/Extensions/Service/ExtensionFetcher.swift	Larchcast/Features/Extensions/Service/ExtensionFetcher.swift
R095	Tinycast/Features/Extensions/Service/ExtensionHostBridge.swift	Larchcast/Features/Extensions/Service/ExtensionHostBridge.swift
R100	Tinycast/Features/Extensions/Service/ExtensionIconCache.swift	Larchcast/Features/Extensions/Service/ExtensionIconCache.swift
R100	Tinycast/Features/Extensions/Service/ExtensionInstaller.swift	Larchcast/Features/Extensions/Service/ExtensionInstaller.swift
R090	Tinycast/Features/Extensions/Service/ExtensionManager.swift	Larchcast/Features/Extensions/Service/ExtensionManager.swift
R090	Tinycast/Features/Extensions/Service/ExtensionMenuBarHost.swift	Larchcast/Features/Extensions/Service/ExtensionMenuBarHost.swift
R099	Tinycast/Features/Extensions/Service/ExtensionMenuBarManager.swift	Larchcast/Features/Extensions/Service/ExtensionMenuBarManager.swift
R100	Tinycast/Features/Extensions/Service/ExtensionNameResolver.swift	Larchcast/Features/Extensions/Service/ExtensionNameResolver.swift
R099	Tinycast/Features/Extensions/Service/ExtensionNodeShims.swift	Larchcast/Features/Extensions/Service/ExtensionNodeShims.swift
R094	Tinycast/Features/Extensions/Service/ExtensionRuntime.swift	Larchcast/Features/Extensions/Service/ExtensionRuntime.swift
R100	Tinycast/Features/Extensions/Service/ExtensionSignInSession.swift	Larchcast/Features/Extensions/Service/ExtensionSignInSession.swift
A	Larchcast/Features/Extensions/Service/ExtensionSocketBridge.swift
R087	Tinycast/Features/Extensions/Service/ExtensionStorage.swift	Larchcast/Features/Extensions/Service/ExtensionStorage.swift
R098	Tinycast/Features/Extensions/Service/ExtensionStoreClient.swift	Larchcast/Features/Extensions/Service/ExtensionStoreClient.swift
R097	Tinycast/Features/Extensions/Service/ExtensionSyncSource.swift	Larchcast/Features/Extensions/Service/ExtensionSyncSource.swift
R100	Tinycast/Features/Extensions/Service/ExtensionVersionStore.swift	Larchcast/Features/Extensions/Service/ExtensionVersionStore.swift
R100	Tinycast/Features/Extensions/Service/ExtensionWebSocketBridge.swift	Larchcast/Features/Extensions/Service/ExtensionWebSocketBridge.swift
R096	Tinycast/Features/Extensions/Service/SymbolCatalog.swift	Larchcast/Features/Extensions/Service/SymbolCatalog.swift
R100	Tinycast/Features/Extensions/Settings/ExtensionAppearancePicker.swift	Larchcast/Features/Extensions/Settings/ExtensionAppearancePicker.swift
R100	Tinycast/Features/Extensions/Settings/ExtensionGitHubPanel.swift	Larchcast/Features/Extensions/Settings/ExtensionGitHubPanel.swift
R100	Tinycast/Features/Extensions/Settings/ExtensionLibrary.swift	Larchcast/Features/Extensions/Settings/ExtensionLibrary.swift
R100	Tinycast/Features/Extensions/Settings/ExtensionSettingsEditor.swift	Larchcast/Features/Extensions/Settings/ExtensionSettingsEditor.swift
R100	Tinycast/Features/Extensions/Settings/ExtensionStorePanel.swift	Larchcast/Features/Extensions/Settings/ExtensionStorePanel.swift
R100	Tinycast/Features/Extensions/Settings/ExtensionsSettingsView.swift	Larchcast/Features/Extensions/Settings/ExtensionsSettingsView.swift
R100	Tinycast/Features/Extensions/UI/CommandArgumentsRow.swift	Larchcast/Features/Extensions/UI/CommandArgumentsRow.swift
R100	Tinycast/Features/Extensions/UI/ExtensionActionsPanel.swift	Larchcast/Features/Extensions/UI/ExtensionActionsPanel.swift
R100	Tinycast/Features/Extensions/UI/ExtensionAnimatedImage.swift	Larchcast/Features/Extensions/UI/ExtensionAnimatedImage.swift
R100	Tinycast/Features/Extensions/UI/ExtensionArgumentsAccessory.swift	Larchcast/Features/Extensions/UI/ExtensionArgumentsAccessory.swift
R100	Tinycast/Features/Extensions/UI/ExtensionCaret.swift	Larchcast/Features/Extensions/UI/ExtensionCaret.swift
R100	Tinycast/Features/Extensions/UI/ExtensionColors.swift	Larchcast/Features/Extensions/UI/ExtensionColors.swift
R099	Tinycast/Features/Extensions/UI/ExtensionCommandScreen.swift	Larchcast/Features/Extensions/UI/ExtensionCommandScreen.swift
R099	Tinycast/Features/Extensions/UI/ExtensionCommandView.swift	Larchcast/Features/Extensions/UI/ExtensionCommandView.swift
R099	Tinycast/Features/Extensions/UI/ExtensionCoordinator.swift	Larchcast/Features/Extensions/UI/ExtensionCoordinator.swift
R100	Tinycast/Features/Extensions/UI/ExtensionDateField.swift	Larchcast/Features/Extensions/UI/ExtensionDateField.swift
R100	Tinycast/Features/Extensions/UI/ExtensionDetailView.swift	Larchcast/Features/Extensions/UI/ExtensionDetailView.swift
R100	Tinycast/Features/Extensions/UI/ExtensionFieldChrome.swift	Larchcast/Features/Extensions/UI/ExtensionFieldChrome.swift
R100	Tinycast/Features/Extensions/UI/ExtensionFieldHint.swift	Larchcast/Features/Extensions/UI/ExtensionFieldHint.swift
R100	Tinycast/Features/Extensions/UI/ExtensionFormKey.swift	Larchcast/Features/Extensions/UI/ExtensionFormKey.swift
R100	Tinycast/Features/Extensions/UI/ExtensionFormView.swift	Larchcast/Features/Extensions/UI/ExtensionFormView.swift
R100	Tinycast/Features/Extensions/UI/ExtensionImage.swift	Larchcast/Features/Extensions/UI/ExtensionImage.swift
R100	Tinycast/Features/Extensions/UI/ExtensionListKey.swift	Larchcast/Features/Extensions/UI/ExtensionListKey.swift
R100	Tinycast/Features/Extensions/UI/ExtensionListPanel.swift	Larchcast/Features/Extensions/UI/ExtensionListPanel.swift
R100	Tinycast/Features/Extensions/UI/ExtensionListView.swift	Larchcast/Features/Extensions/UI/ExtensionListView.swift
R100	Tinycast/Features/Extensions/UI/ExtensionMenuBarController.swift	Larchcast/Features/Extensions/UI/ExtensionMenuBarController.swift
R100	Tinycast/Features/Extensions/UI/ExtensionMenuBarImage.swift	Larchcast/Features/Extensions/UI/ExtensionMenuBarImage.swift
R100	Tinycast/Features/Extensions/UI/ExtensionPaletteModifiers.swift	Larchcast/Features/Extensions/UI/ExtensionPaletteModifiers.swift
R100	Tinycast/Features/Extensions/UI/ExtensionPickerField.swift	Larchcast/Features/Extensions/UI/ExtensionPickerField.swift
R100	Tinycast/Features/Extensions/UI/ExtensionPickerList.swift	Larchcast/Features/Extensions/UI/ExtensionPickerList.swift
R100	Tinycast/Features/Extensions/UI/ExtensionRefreshIndicator.swift	Larchcast/Features/Extensions/UI/ExtensionRefreshIndicator.swift
R100	Tinycast/Features/Extensions/UI/ExtensionScreen.swift	Larchcast/Features/Extensions/UI/ExtensionScreen.swift
R100	Tinycast/Features/Extensions/UI/ExtensionSearchAccessoryButton.swift	Larchcast/Features/Extensions/UI/ExtensionSearchAccessoryButton.swift
R093	Tinycast/Features/Extensions/UI/ExtensionSelectionForwarder.swift	Larchcast/Features/Extensions/UI/ExtensionSelectionForwarder.swift
R080	Tinycast/Features/Extensions/UI/RaycastBackupNotice.swift	Larchcast/Features/Extensions/UI/RaycastBackupNotice.swift
R100	Tinycast/Features/FileSearch/Helper/FileIndexHelper.swift	Larchcast/Features/FileSearch/Helper/FileIndexHelper.swift
A	Larchcast/Features/FileSearch/Model/FileSearchContentQuery.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchFilter.swift	Larchcast/Features/FileSearch/Model/FileSearchFilter.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchIgnoreList.swift	Larchcast/Features/FileSearch/Model/FileSearchIgnoreList.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchPolicy.swift	Larchcast/Features/FileSearch/Model/FileSearchPolicy.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchPreviewKind.swift	Larchcast/Features/FileSearch/Model/FileSearchPreviewKind.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchQuery.swift	Larchcast/Features/FileSearch/Model/FileSearchQuery.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchResult.swift	Larchcast/Features/FileSearch/Model/FileSearchResult.swift
R100	Tinycast/Features/FileSearch/Model/FileSearchScope.swift	Larchcast/Features/FileSearch/Model/FileSearchScope.swift
R099	Tinycast/Features/FileSearch/Service/FileIndex.swift	Larchcast/Features/FileSearch/Service/FileIndex.swift
R100	Tinycast/Features/FileSearch/Service/FileIndexCrawler.swift	Larchcast/Features/FileSearch/Service/FileIndexCrawler.swift
R100	Tinycast/Features/FileSearch/Service/FileIndexSnapshot.swift	Larchcast/Features/FileSearch/Service/FileIndexSnapshot.swift
R098	Tinycast/Features/FileSearch/Service/FileIndexer.swift	Larchcast/Features/FileSearch/Service/FileIndexer.swift
A	Larchcast/Features/FileSearch/Service/FileSearchContentService.swift
R077	Tinycast/Features/FileSearch/Service/FileSearchSession.swift	Larchcast/Features/FileSearch/Service/FileSearchSession.swift
R100	Tinycast/Features/FileSearch/Service/FileSystemWatcher.swift	Larchcast/Features/FileSearch/Service/FileSystemWatcher.swift
R098	Tinycast/Features/FileSearch/Settings/FileSearchSettingsView.swift	Larchcast/Features/FileSearch/Settings/FileSearchSettingsView.swift
R098	Tinycast/Features/FileSearch/UI/FileSearchCoordinator.swift	Larchcast/Features/FileSearch/UI/FileSearchCoordinator.swift
R099	Tinycast/Features/FileSearch/UI/FileSearchList.swift	Larchcast/Features/FileSearch/UI/FileSearchList.swift
R100	Tinycast/Features/FileSearch/UI/FileSearchMediaPlayer.swift	Larchcast/Features/FileSearch/UI/FileSearchMediaPlayer.swift
R100	Tinycast/Features/FileSearch/UI/FileSearchPreview.swift	Larchcast/Features/FileSearch/UI/FileSearchPreview.swift
R099	Tinycast/Features/FileSearch/UI/FileSearchScreen.swift	Larchcast/Features/FileSearch/UI/FileSearchScreen.swift
R100	Tinycast/Features/FileSearch/UI/FileSearchSurface.swift	Larchcast/Features/FileSearch/UI/FileSearchSurface.swift
R100	Tinycast/Features/FileSearch/UI/PDFSurface.swift	Larchcast/Features/FileSearch/UI/PDFSurface.swift
R100	Tinycast/Features/FileSearch/UI/PlainTextSurface.swift	Larchcast/Features/FileSearch/UI/PlainTextSurface.swift
R100	Tinycast/Features/FileSearch/UI/QuickLookSurface.swift	Larchcast/Features/FileSearch/UI/QuickLookSurface.swift
R100	Tinycast/Features/HotKeys/Model/DoubleTapDetector.swift	Larchcast/Features/HotKeys/Model/DoubleTapDetector.swift
R100	Tinycast/Features/HotKeys/Model/DoubleTapModifier.swift	Larchcast/Features/HotKeys/Model/DoubleTapModifier.swift
R100	Tinycast/Features/HotKeys/Model/HIDKeyMapping.swift	Larchcast/Features/HotKeys/Model/HIDKeyMapping.swift
R100	Tinycast/Features/HotKeys/Model/HotKeyAction+EntryID.swift	Larchcast/Features/HotKeys/Model/HotKeyAction+EntryID.swift
R100	Tinycast/Features/HotKeys/Model/HotKeyAction.swift	Larchcast/Features/HotKeys/Model/HotKeyAction.swift
R100	Tinycast/Features/HotKeys/Model/HotKeyBinding.swift	Larchcast/Features/HotKeys/Model/HotKeyBinding.swift
R100	Tinycast/Features/HotKeys/Model/HotKeySpelling.swift	Larchcast/Features/HotKeys/Model/HotKeySpelling.swift
R100	Tinycast/Features/HotKeys/Model/HyperKey.swift	Larchcast/Features/HotKeys/Model/HyperKey.swift
R100	Tinycast/Features/HotKeys/Model/HyperKeyConflictPolicy.swift	Larchcast/Features/HotKeys/Model/HyperKeyConflictPolicy.swift
R100	Tinycast/Features/HotKeys/Model/HyperKeyDiagnostics.swift	Larchcast/Features/HotKeys/Model/HyperKeyDiagnostics.swift
R100	Tinycast/Features/HotKeys/Model/HyperKeyEngine.swift	Larchcast/Features/HotKeys/Model/HyperKeyEngine.swift
R100	Tinycast/Features/HotKeys/Model/ModifierKey.swift	Larchcast/Features/HotKeys/Model/ModifierKey.swift
R100	Tinycast/Features/HotKeys/Model/ModifierKeyDetector.swift	Larchcast/Features/HotKeys/Model/ModifierKeyDetector.swift
R100	Tinycast/Features/HotKeys/Model/PhysicalHyperKeyPress.swift	Larchcast/Features/HotKeys/Model/PhysicalHyperKeyPress.swift
R100	Tinycast/Features/HotKeys/Service/ForwardedQuickPressMonitor.swift	Larchcast/Features/HotKeys/Service/ForwardedQuickPressMonitor.swift
R098	Tinycast/Features/HotKeys/Service/HotKeyCenter.swift	Larchcast/Features/HotKeys/Service/HotKeyCenter.swift
R099	Tinycast/Features/HotKeys/Service/HotKeyManager.swift	Larchcast/Features/HotKeys/Service/HotKeyManager.swift
R098	Tinycast/Features/HotKeys/Service/HotKeySettingsFile.swift	Larchcast/Features/HotKeys/Service/HotKeySettingsFile.swift
R100	Tinycast/Features/HotKeys/Service/HyperKeyConflictScanner.swift	Larchcast/Features/HotKeys/Service/HyperKeyConflictScanner.swift
R098	Tinycast/Features/HotKeys/Service/HyperKeyManager.swift	Larchcast/Features/HotKeys/Service/HyperKeyManager.swift
R099	Tinycast/Features/HotKeys/Service/HyperKeyTap.swift	Larchcast/Features/HotKeys/Service/HyperKeyTap.swift
R100	Tinycast/Features/HotKeys/Service/KeyShortcut.swift	Larchcast/Features/HotKeys/Service/KeyShortcut.swift
R100	Tinycast/Features/HotKeys/Service/KeyboardRemapper.swift	Larchcast/Features/HotKeys/Service/KeyboardRemapper.swift
R099	Tinycast/Features/HotKeys/Service/ModifierTapMonitor.swift	Larchcast/Features/HotKeys/Service/ModifierTapMonitor.swift
R092	Tinycast/Features/HotKeys/Service/RemapInstanceLock.swift	Larchcast/Features/HotKeys/Service/RemapInstanceLock.swift
R100	Tinycast/Features/HotKeys/Service/SecureInputMonitor.swift	Larchcast/Features/HotKeys/Service/SecureInputMonitor.swift
R100	Tinycast/Features/HotKeys/Service/ShortcutCaptureSession.swift	Larchcast/Features/HotKeys/Service/ShortcutCaptureSession.swift
R100	Tinycast/Features/HotKeys/Service/SpotlightShortcut.swift	Larchcast/Features/HotKeys/Service/SpotlightShortcut.swift
R098	Tinycast/Features/HotKeys/Settings/HyperKeyDiagnosticsSection.swift	Larchcast/Features/HotKeys/Settings/HyperKeyDiagnosticsSection.swift
R097	Tinycast/Features/HotKeys/Settings/HyperKeySettingsSection.swift	Larchcast/Features/HotKeys/Settings/HyperKeySettingsSection.swift
R100	Tinycast/Features/HotKeys/UI/CalloutPlacement.swift	Larchcast/Features/HotKeys/UI/CalloutPlacement.swift
R100	Tinycast/Features/HotKeys/UI/CalloutShape.swift	Larchcast/Features/HotKeys/UI/CalloutShape.swift
R100	Tinycast/Features/HotKeys/UI/ShortcutDeepLink.swift	Larchcast/Features/HotKeys/UI/ShortcutDeepLink.swift
R100	Tinycast/Features/HotKeys/UI/ShortcutRecorder.swift	Larchcast/Features/HotKeys/UI/ShortcutRecorder.swift
R100	Tinycast/Features/HotKeys/UI/ShortcutRecorderPopover.swift	Larchcast/Features/HotKeys/UI/ShortcutRecorderPopover.swift
R097	Tinycast/Features/Launcher/Model/CommandCatalog.swift	Larchcast/Features/Launcher/Model/CommandCatalog.swift
R098	Tinycast/Features/Launcher/Model/CommandID.swift	Larchcast/Features/Launcher/Model/CommandID.swift
R100	Tinycast/Features/Launcher/Model/CompactBarSelection.swift	Larchcast/Features/Launcher/Model/CompactBarSelection.swift
R100	Tinycast/Features/Launcher/Model/EntryNaming.swift	Larchcast/Features/Launcher/Model/EntryNaming.swift
R100	Tinycast/Features/Launcher/Model/Fallback.swift	Larchcast/Features/Launcher/Model/Fallback.swift
R100	Tinycast/Features/Launcher/Model/FavoriteSlots.swift	Larchcast/Features/Launcher/Model/FavoriteSlots.swift
R100	Tinycast/Features/Launcher/Model/LauncherFileFormat.swift	Larchcast/Features/Launcher/Model/LauncherFileFormat.swift
R100	Tinycast/Features/Launcher/Model/LauncherMatch.swift	Larchcast/Features/Launcher/Model/LauncherMatch.swift
R100	Tinycast/Features/Launcher/Model/LauncherOrder.swift	Larchcast/Features/Launcher/Model/LauncherOrder.swift
R098	Tinycast/Features/Launcher/Model/LauncherRankingStore.swift	Larchcast/Features/Launcher/Model/LauncherRankingStore.swift
R098	Tinycast/Features/Launcher/Model/LauncherSuggestions.swift	Larchcast/Features/Launcher/Model/LauncherSuggestions.swift
R100	Tinycast/Features/Launcher/Model/ScriptRomanization.swift	Larchcast/Features/Launcher/Model/ScriptRomanization.swift
R100	Tinycast/Features/Launcher/Model/SearchRelevance.swift	Larchcast/Features/Launcher/Model/SearchRelevance.swift
R100	Tinycast/Features/Launcher/Model/SearchScopes.swift	Larchcast/Features/Launcher/Model/SearchScopes.swift
R100	Tinycast/Features/Launcher/Service/AliasStore.swift	Larchcast/Features/Launcher/Service/AliasStore.swift
R097	Tinycast/Features/Launcher/Service/AppIndex.swift	Larchcast/Features/Launcher/Service/AppIndex.swift
R100	Tinycast/Features/Launcher/Service/AppLauncher.swift	Larchcast/Features/Launcher/Service/AppLauncher.swift
R100	Tinycast/Features/Launcher/Service/BundleNameCache.swift	Larchcast/Features/Launcher/Service/BundleNameCache.swift
R097	Tinycast/Features/Launcher/Service/EntryShortcutSyncSource.swift	Larchcast/Features/Launcher/Service/EntryShortcutSyncSource.swift
R100	Tinycast/Features/Launcher/Service/FallbackStore.swift	Larchcast/Features/Launcher/Service/FallbackStore.swift
R100	Tinycast/Features/Launcher/Service/FavoritesStore.swift	Larchcast/Features/Launcher/Service/FavoritesStore.swift
R100	Tinycast/Features/Launcher/Service/LauncherListSyncSource.swift	Larchcast/Features/Launcher/Service/LauncherListSyncSource.swift
R100	Tinycast/Features/Launcher/Service/LauncherSettingsFile.swift	Larchcast/Features/Launcher/Service/LauncherSettingsFile.swift
R100	Tinycast/Features/Launcher/Service/RunningAppsMonitor.swift	Larchcast/Features/Launcher/Service/RunningAppsMonitor.swift
R100	Tinycast/Features/Launcher/Service/SettingsPaneScanner.swift	Larchcast/Features/Launcher/Service/SettingsPaneScanner.swift
R100	Tinycast/Features/Launcher/Service/VisibilityStore.swift	Larchcast/Features/Launcher/Service/VisibilityStore.swift
R100	Tinycast/Features/Launcher/Settings/AppPickerPopover.swift	Larchcast/Features/Launcher/Settings/AppPickerPopover.swift
R100	Tinycast/Features/Launcher/Settings/ApplicationsSettingsView.swift	Larchcast/Features/Launcher/Settings/ApplicationsSettingsView.swift
R100	Tinycast/Features/Launcher/Settings/DisabledApplicationsSection.swift	Larchcast/Features/Launcher/Settings/DisabledApplicationsSection.swift
R100	Tinycast/Features/Launcher/Settings/FallbacksSettingsView.swift	Larchcast/Features/Launcher/Settings/FallbacksSettingsView.swift
R100	Tinycast/Features/Launcher/Settings/FeatureCommandsSection.swift	Larchcast/Features/Launcher/Settings/FeatureCommandsSection.swift
R100	Tinycast/Features/Launcher/Settings/LauncherItemsSection.swift	Larchcast/Features/Launcher/Settings/LauncherItemsSection.swift
R100	Tinycast/Features/Launcher/Settings/LauncherItemsTable.swift	Larchcast/Features/Launcher/Settings/LauncherItemsTable.swift
R095	Tinycast/Features/Launcher/Settings/SearchScopesSection.swift	Larchcast/Features/Launcher/Settings/SearchScopesSection.swift
R100	Tinycast/Features/Launcher/Settings/SystemSettingsSettingsView.swift	Larchcast/Features/Launcher/Settings/SystemSettingsSettingsView.swift
R100	Tinycast/Features/Launcher/UI/AppActionsMenu.swift	Larchcast/Features/Launcher/UI/AppActionsMenu.swift
R100	Tinycast/Features/Launcher/UI/AppIconView.swift	Larchcast/Features/Launcher/UI/AppIconView.swift
R100	Tinycast/Features/Launcher/UI/ColorCard.swift	Larchcast/Features/Launcher/UI/ColorCard.swift
R100	Tinycast/Features/Launcher/UI/CompactBar.swift	Larchcast/Features/Launcher/UI/CompactBar.swift
R100	Tinycast/Features/Launcher/UI/FallbackActionsMenu.swift	Larchcast/Features/Launcher/UI/FallbackActionsMenu.swift
R100	Tinycast/Features/Launcher/UI/FallbackCoordinator.swift	Larchcast/Features/Launcher/UI/FallbackCoordinator.swift
R100	Tinycast/Features/Launcher/UI/FavoriteActions.swift	Larchcast/Features/Launcher/UI/FavoriteActions.swift
R100	Tinycast/Features/Launcher/UI/LauncherCoordinator.swift	Larchcast/Features/Launcher/UI/LauncherCoordinator.swift
R100	Tinycast/Features/Launcher/UI/LauncherList.swift	Larchcast/Features/Launcher/UI/LauncherList.swift
R100	Tinycast/Features/Launcher/UI/LauncherScreen.swift	Larchcast/Features/Launcher/UI/LauncherScreen.swift
R100	Tinycast/Features/Launcher/UI/LeadCard.swift	Larchcast/Features/Launcher/UI/LeadCard.swift
R100	Tinycast/Features/Launcher/UI/SectionHeader.swift	Larchcast/Features/Launcher/UI/SectionHeader.swift
R100	Tinycast/Features/MCP/Model/MCPComposerAddress.swift	Larchcast/Features/MCP/Model/MCPComposerAddress.swift
R099	Tinycast/Features/MCP/Model/MCPOAuth.swift	Larchcast/Features/MCP/Model/MCPOAuth.swift
R100	Tinycast/Features/MCP/Model/MCPOAuthChallenge.swift	Larchcast/Features/MCP/Model/MCPOAuthChallenge.swift
R096	Tinycast/Features/MCP/Model/MCPOAuthRequest.swift	Larchcast/Features/MCP/Model/MCPOAuthRequest.swift
R093	Tinycast/Features/MCP/Model/MCPProtocol.swift	Larchcast/Features/MCP/Model/MCPProtocol.swift
R096	Tinycast/Features/MCP/Model/MCPServer.swift	Larchcast/Features/MCP/Model/MCPServer.swift
R100	Tinycast/Features/MCP/Model/MCPTool.swift	Larchcast/Features/MCP/Model/MCPTool.swift
R100	Tinycast/Features/MCP/Model/MCPTrustPolicy.swift	Larchcast/Features/MCP/Model/MCPTrustPolicy.swift
R098	Tinycast/Features/MCP/Service/MCPHTTPTransport.swift	Larchcast/Features/MCP/Service/MCPHTTPTransport.swift
R100	Tinycast/Features/MCP/Service/MCPOAuthHTTP.swift	Larchcast/Features/MCP/Service/MCPOAuthHTTP.swift
R098	Tinycast/Features/MCP/Service/MCPOAuthListener.swift	Larchcast/Features/MCP/Service/MCPOAuthListener.swift
R100	Tinycast/Features/MCP/Service/MCPOAuthManager.swift	Larchcast/Features/MCP/Service/MCPOAuthManager.swift
R098	Tinycast/Features/MCP/Service/MCPOAuthService.swift	Larchcast/Features/MCP/Service/MCPOAuthService.swift
R100	Tinycast/Features/MCP/Service/MCPSecretStore.swift	Larchcast/Features/MCP/Service/MCPSecretStore.swift
R099	Tinycast/Features/MCP/Service/MCPServerConnection.swift	Larchcast/Features/MCP/Service/MCPServerConnection.swift
R100	Tinycast/Features/MCP/Service/MCPServerManager.swift	Larchcast/Features/MCP/Service/MCPServerManager.swift
R100	Tinycast/Features/MCP/Service/MCPServerSyncSource.swift	Larchcast/Features/MCP/Service/MCPServerSyncSource.swift
R099	Tinycast/Features/MCP/Service/MCPStdioTransport.swift	Larchcast/Features/MCP/Service/MCPStdioTransport.swift
R098	Tinycast/Features/MCP/Service/MCPTransport.swift	Larchcast/Features/MCP/Service/MCPTransport.swift
R100	Tinycast/Features/MCP/Settings/MCPServerEditor.swift	Larchcast/Features/MCP/Settings/MCPServerEditor.swift
R100	Tinycast/Features/MCP/Settings/MCPSettingsSection.swift	Larchcast/Features/MCP/Settings/MCPSettingsSection.swift
R100	Tinycast/Features/MCP/Settings/MCPSettingsStore.swift	Larchcast/Features/MCP/Settings/MCPSettingsStore.swift
R097	Tinycast/Features/MCP/UI/MCPCoordinator.swift	Larchcast/Features/MCP/UI/MCPCoordinator.swift
R100	Tinycast/Features/MenuSearch/Model/MenuSearchItem.swift	Larchcast/Features/MenuSearch/Model/MenuSearchItem.swift
R100	Tinycast/Features/MenuSearch/Model/MenuSearchQuery.swift	Larchcast/Features/MenuSearch/Model/MenuSearchQuery.swift
R100	Tinycast/Features/MenuSearch/Model/MenuSearchShortcut.swift	Larchcast/Features/MenuSearch/Model/MenuSearchShortcut.swift
R088	Tinycast/Features/MenuSearch/Model/MenuSearchTarget.swift	Larchcast/Features/MenuSearch/Model/MenuSearchTarget.swift
R100	Tinycast/Features/MenuSearch/Model/MenuSnapshotPolicy.swift	Larchcast/Features/MenuSearch/Model/MenuSnapshotPolicy.swift
R100	Tinycast/Features/MenuSearch/Model/MenuTreeNode.swift	Larchcast/Features/MenuSearch/Model/MenuTreeNode.swift
R100	Tinycast/Features/MenuSearch/Service/AXMenuAccess.swift	Larchcast/Features/MenuSearch/Service/AXMenuAccess.swift
R100	Tinycast/Features/MenuSearch/Service/MenuSearchSession.swift	Larchcast/Features/MenuSearch/Service/MenuSearchSession.swift
R100	Tinycast/Features/MenuSearch/UI/MenuSearchCoordinator.swift	Larchcast/Features/MenuSearch/UI/MenuSearchCoordinator.swift
R100	Tinycast/Features/MenuSearch/UI/MenuSearchList.swift	Larchcast/Features/MenuSearch/UI/MenuSearchList.swift
R096	Tinycast/Features/MenuSearch/UI/MenuSearchScreen.swift	Larchcast/Features/MenuSearch/UI/MenuSearchScreen.swift
A	Larchcast/Features/Migration/Model/AlfredImport.swift
A	Larchcast/Features/Migration/Model/AlfredQuicklinkImport.swift
A	Larchcast/Features/Migration/Model/AlfredSnippetImport.swift
A	Larchcast/Features/Migration/Model/AlfredWorkflowImport.swift
A	Larchcast/Features/Migration/Model/MigrationLiveSettings.swift
A	Larchcast/Features/Migration/Model/MigrationMerger.swift
A	Larchcast/Features/Migration/Model/MigrationTypes.swift
A	Larchcast/Features/Migration/Service/AlfredHotkeyImport.swift
A	Larchcast/Features/Migration/Service/AlfredPreferencesReader.swift
A	Larchcast/Features/Migration/Service/MigrationApplier.swift
A	Larchcast/Features/Migration/Service/MigrationCoordinator.swift
A	Larchcast/Features/Migration/Service/MigrationDiscovery.swift
A	Larchcast/Features/Migration/Service/MigrationLiveReader.swift
A	Larchcast/Features/Migration/Service/MigrationSourceReaders.swift
A	Larchcast/Features/Migration/UI/MigrationView.swift
A	Larchcast/Features/Migration/UI/MigrationWindowController.swift
R100	Tinycast/Features/Notes/Model/NoteDocument.swift	Larchcast/Features/Notes/Model/NoteDocument.swift
R100	Tinycast/Features/Notes/Model/NoteEditAction.swift	Larchcast/Features/Notes/Model/NoteEditAction.swift
R100	Tinycast/Features/Notes/Model/NoteEditPlan.swift	Larchcast/Features/Notes/Model/NoteEditPlan.swift
R100	Tinycast/Features/Notes/Model/NoteFormatting.swift	Larchcast/Features/Notes/Model/NoteFormatting.swift
R100	Tinycast/Features/Notes/Model/NoteInlineScanner.swift	Larchcast/Features/Notes/Model/NoteInlineScanner.swift
R100	Tinycast/Features/Notes/Model/NoteMarkdown.swift	Larchcast/Features/Notes/Model/NoteMarkdown.swift
R099	Tinycast/Features/Notes/Model/NoteMarkdownEditing.swift	Larchcast/Features/Notes/Model/NoteMarkdownEditing.swift
R100	Tinycast/Features/Notes/Model/NoteMarkdownParser.swift	Larchcast/Features/Notes/Model/NoteMarkdownParser.swift
R100	Tinycast/Features/Notes/Model/NoteRevealPolicy.swift	Larchcast/Features/Notes/Model/NoteRevealPolicy.swift
R100	Tinycast/Features/Notes/Model/NoteSearch.swift	Larchcast/Features/Notes/Model/NoteSearch.swift
R100	Tinycast/Features/Notes/Model/NoteSwitcherInteraction.swift	Larchcast/Features/Notes/Model/NoteSwitcherInteraction.swift
R100	Tinycast/Features/Notes/Model/NoteTitle.swift	Larchcast/Features/Notes/Model/NoteTitle.swift
R100	Tinycast/Features/Notes/Model/NoteWindowPlacement.swift	Larchcast/Features/Notes/Model/NoteWindowPlacement.swift
R100	Tinycast/Features/Notes/Model/NoteWordCount.swift	Larchcast/Features/Notes/Model/NoteWordCount.swift
R100	Tinycast/Features/Notes/Service/NoteSyncSource.swift	Larchcast/Features/Notes/Service/NoteSyncSource.swift
R100	Tinycast/Features/Notes/Service/NotesRepository.swift	Larchcast/Features/Notes/Service/NotesRepository.swift
R100	Tinycast/Features/Notes/Service/NotesStore.swift	Larchcast/Features/Notes/Service/NotesStore.swift
R100	Tinycast/Features/Notes/Settings/NotesSettingsView.swift	Larchcast/Features/Notes/Settings/NotesSettingsView.swift
R094	Tinycast/Features/Notes/UI/NoteBlockDecoration.swift	Larchcast/Features/Notes/UI/NoteBlockDecoration.swift
R100	Tinycast/Features/Notes/UI/NoteBlockLayoutFragment.swift	Larchcast/Features/Notes/UI/NoteBlockLayoutFragment.swift
R100	Tinycast/Features/Notes/UI/NoteCheckboxGeometry.swift	Larchcast/Features/Notes/UI/NoteCheckboxGeometry.swift
R100	Tinycast/Features/Notes/UI/NoteEditorView.swift	Larchcast/Features/Notes/UI/NoteEditorView.swift
R100	Tinycast/Features/Notes/UI/NoteFormattingBar.swift	Larchcast/Features/Notes/UI/NoteFormattingBar.swift
R100	Tinycast/Features/Notes/UI/NoteHeadingMenuView.swift	Larchcast/Features/Notes/UI/NoteHeadingMenuView.swift
R100	Tinycast/Features/Notes/UI/NoteHeadingMenuWindowController.swift	Larchcast/Features/Notes/UI/NoteHeadingMenuWindowController.swift
R100	Tinycast/Features/Notes/UI/NoteLayoutFragmentProvider.swift	Larchcast/Features/Notes/UI/NoteLayoutFragmentProvider.swift
R100	Tinycast/Features/Notes/UI/NoteMarkdownRenderer.swift	Larchcast/Features/Notes/UI/NoteMarkdownRenderer.swift
R100	Tinycast/Features/Notes/UI/NoteMarkdownStyler.swift	Larchcast/Features/Notes/UI/NoteMarkdownStyler.swift
R100	Tinycast/Features/Notes/UI/NoteMarkdownTypography.swift	Larchcast/Features/Notes/UI/NoteMarkdownTypography.swift
R100	Tinycast/Features/Notes/UI/NoteSwitcherView.swift	Larchcast/Features/Notes/UI/NoteSwitcherView.swift
R100	Tinycast/Features/Notes/UI/NoteSwitcherWindowController.swift	Larchcast/Features/Notes/UI/NoteSwitcherWindowController.swift
R100	Tinycast/Features/Notes/UI/NoteTextView.swift	Larchcast/Features/Notes/UI/NoteTextView.swift
R100	Tinycast/Features/Notes/UI/NoteTextViewEditing.swift	Larchcast/Features/Notes/UI/NoteTextViewEditing.swift
R100	Tinycast/Features/Notes/UI/NotesCoordinator.swift	Larchcast/Features/Notes/UI/NotesCoordinator.swift
R100	Tinycast/Features/Notes/UI/NotesMenuBarController.swift	Larchcast/Features/Notes/UI/NotesMenuBarController.swift
R100	Tinycast/Features/Notes/UI/NotesPanel.swift	Larchcast/Features/Notes/UI/NotesPanel.swift
R100	Tinycast/Features/Notes/UI/NotesView.swift	Larchcast/Features/Notes/UI/NotesView.swift
R100	Tinycast/Features/Notes/UI/NotesWindowController.swift	Larchcast/Features/Notes/UI/NotesWindowController.swift
R098	Tinycast/Features/Onboarding/OnboardingCoordinator.swift	Larchcast/Features/Onboarding/OnboardingCoordinator.swift
R100	Tinycast/Features/Onboarding/OnboardingFeatureCarousel.swift	Larchcast/Features/Onboarding/OnboardingFeatureCarousel.swift
R100	Tinycast/Features/Onboarding/OnboardingIntro.swift	Larchcast/Features/Onboarding/OnboardingIntro.swift
R100	Tinycast/Features/Onboarding/OnboardingKeys.swift	Larchcast/Features/Onboarding/OnboardingKeys.swift
R100	Tinycast/Features/Onboarding/OnboardingModel.swift	Larchcast/Features/Onboarding/OnboardingModel.swift
R098	Tinycast/Features/Onboarding/OnboardingSetupPages.swift	Larchcast/Features/Onboarding/OnboardingSetupPages.swift
R098	Tinycast/Features/Onboarding/OnboardingShortcutSession.swift	Larchcast/Features/Onboarding/OnboardingShortcutSession.swift
R095	Tinycast/Features/Onboarding/OnboardingShortcutView.swift	Larchcast/Features/Onboarding/OnboardingShortcutView.swift
R100	Tinycast/Features/Onboarding/OnboardingState.swift	Larchcast/Features/Onboarding/OnboardingState.swift
R099	Tinycast/Features/Onboarding/OnboardingView.swift	Larchcast/Features/Onboarding/OnboardingView.swift
R100	Tinycast/Features/QuickActions/Model/BuiltInQuickAction.swift	Larchcast/Features/QuickActions/Model/BuiltInQuickAction.swift
R092	Tinycast/Features/QuickActions/Model/CustomQuickAction.swift	Larchcast/Features/QuickActions/Model/CustomQuickAction.swift
R098	Tinycast/Features/QuickActions/Model/CustomQuickActionStore.swift	Larchcast/Features/QuickActions/Model/CustomQuickActionStore.swift
R100	Tinycast/Features/QuickActions/Model/QuickAction.swift	Larchcast/Features/QuickActions/Model/QuickAction.swift
R089	Tinycast/Features/QuickActions/Model/QuickActionFailure.swift	Larchcast/Features/QuickActions/Model/QuickActionFailure.swift
R100	Tinycast/Features/QuickActions/Model/QuickActionPrompt.swift	Larchcast/Features/QuickActions/Model/QuickActionPrompt.swift
R100	Tinycast/Features/QuickActions/Model/QuickActionSettings.swift	Larchcast/Features/QuickActions/Model/QuickActionSettings.swift
R100	Tinycast/Features/QuickActions/Model/TextDiffEngine.swift	Larchcast/Features/QuickActions/Model/TextDiffEngine.swift
R100	Tinycast/Features/QuickActions/Service/CustomQuickActionSyncSource.swift	Larchcast/Features/QuickActions/Service/CustomQuickActionSyncSource.swift
R100	Tinycast/Features/QuickActions/Service/QuickActionRunner.swift	Larchcast/Features/QuickActions/Service/QuickActionRunner.swift
R100	Tinycast/Features/QuickActions/Service/TextTranslator.swift	Larchcast/Features/QuickActions/Service/TextTranslator.swift
R096	Tinycast/Features/QuickActions/Settings/CustomQuickActionEditorPanel.swift	Larchcast/Features/QuickActions/Settings/CustomQuickActionEditorPanel.swift
R100	Tinycast/Features/QuickActions/Settings/QuickActionModelPicker.swift	Larchcast/Features/QuickActions/Settings/QuickActionModelPicker.swift
R100	Tinycast/Features/QuickActions/Settings/QuickActionSettingsStore.swift	Larchcast/Features/QuickActions/Settings/QuickActionSettingsStore.swift
R099	Tinycast/Features/QuickActions/Settings/QuickActionsSettingsView.swift	Larchcast/Features/QuickActions/Settings/QuickActionsSettingsView.swift
R098	Tinycast/Features/QuickActions/UI/QuickActionCoordinator.swift	Larchcast/Features/QuickActions/UI/QuickActionCoordinator.swift
R100	Tinycast/Features/QuickActions/UI/QuickActionPanel.swift	Larchcast/Features/QuickActions/UI/QuickActionPanel.swift
R100	Tinycast/Features/QuickActions/UI/QuickActionPanelController.swift	Larchcast/Features/QuickActions/UI/QuickActionPanelController.swift
R100	Tinycast/Features/QuickActions/UI/QuickActionPanelState.swift	Larchcast/Features/QuickActions/UI/QuickActionPanelState.swift
R100	Tinycast/Features/QuickActions/UI/QuickActionResultView.swift	Larchcast/Features/QuickActions/UI/QuickActionResultView.swift
R100	Tinycast/Features/Quicklinks/Model/Quicklink.swift	Larchcast/Features/Quicklinks/Model/Quicklink.swift
R098	Tinycast/Features/Quicklinks/Model/QuicklinkArchive.swift	Larchcast/Features/Quicklinks/Model/QuicklinkArchive.swift
R100	Tinycast/Features/Quicklinks/Model/QuicklinkDestination.swift	Larchcast/Features/Quicklinks/Model/QuicklinkDestination.swift
R099	Tinycast/Features/Quicklinks/Model/QuicklinkStore.swift	Larchcast/Features/Quicklinks/Model/QuicklinkStore.swift
R100	Tinycast/Features/Quicklinks/Model/RaycastQuicklinkImport.swift	Larchcast/Features/Quicklinks/Model/RaycastQuicklinkImport.swift
R100	Tinycast/Features/Quicklinks/Service/QuicklinkLauncher.swift	Larchcast/Features/Quicklinks/Service/QuicklinkLauncher.swift
R100	Tinycast/Features/Quicklinks/Service/QuicklinkSyncSource.swift	Larchcast/Features/Quicklinks/Service/QuicklinkSyncSource.swift
R100	Tinycast/Features/Quicklinks/Settings/QuicklinksSettingsView.swift	Larchcast/Features/Quicklinks/Settings/QuicklinksSettingsView.swift
R100	Tinycast/Features/Quicklinks/UI/QuicklinkArgumentsAccessory.swift	Larchcast/Features/Quicklinks/UI/QuicklinkArgumentsAccessory.swift
R099	Tinycast/Features/Quicklinks/UI/QuicklinkCoordinator.swift	Larchcast/Features/Quicklinks/UI/QuicklinkCoordinator.swift
R100	Tinycast/Features/Quicklinks/UI/QuicklinkEditorScreen.swift	Larchcast/Features/Quicklinks/UI/QuicklinkEditorScreen.swift
R100	Tinycast/Features/Quicklinks/UI/QuicklinkEditorSession.swift	Larchcast/Features/Quicklinks/UI/QuicklinkEditorSession.swift
R100	Tinycast/Features/Quicklinks/UI/QuicklinkEditorView.swift	Larchcast/Features/Quicklinks/UI/QuicklinkEditorView.swift
R100	Tinycast/Features/Quicklinks/UI/QuicklinkListScreen.swift	Larchcast/Features/Quicklinks/UI/QuicklinkListScreen.swift
R100	Tinycast/Features/Quicklinks/UI/QuicklinkListView.swift	Larchcast/Features/Quicklinks/UI/QuicklinkListView.swift
R089	Tinycast/Features/Settings/AppAppearance.swift	Larchcast/Features/Settings/AppAppearance.swift
R100	Tinycast/Features/Settings/AppLanguage.swift	Larchcast/Features/Settings/AppLanguage.swift
R098	Tinycast/Features/Settings/AppSettings.swift	Larchcast/Features/Settings/AppSettings.swift
R100	Tinycast/Features/Settings/AppSettingsKey.swift	Larchcast/Features/Settings/AppSettingsKey.swift
R100	Tinycast/Features/Settings/EscapeKeyBehavior.swift	Larchcast/Features/Settings/EscapeKeyBehavior.swift
R100	Tinycast/Features/Settings/FeatureSetup.swift	Larchcast/Features/Settings/FeatureSetup.swift
R100	Tinycast/Features/Settings/FeatureSetupReview.swift	Larchcast/Features/Settings/FeatureSetupReview.swift
R100	Tinycast/Features/Settings/IconStyle.swift	Larchcast/Features/Settings/IconStyle.swift
R100	Tinycast/Features/Settings/InterfaceSize.swift	Larchcast/Features/Settings/InterfaceSize.swift
R100	Tinycast/Features/Settings/Model/SettingsFileBinding.swift	Larchcast/Features/Settings/Model/SettingsFileBinding.swift
R100	Tinycast/Features/Settings/Model/SettingsFileFormat.swift	Larchcast/Features/Settings/Model/SettingsFileFormat.swift
R100	Tinycast/Features/Settings/Model/SettingsFileIdentity.swift	Larchcast/Features/Settings/Model/SettingsFileIdentity.swift
R091	Tinycast/Features/Settings/Model/SettingsFileIssue.swift	Larchcast/Features/Settings/Model/SettingsFileIssue.swift
R100	Tinycast/Features/Settings/Model/SettingsFileJSON.swift	Larchcast/Features/Settings/Model/SettingsFileJSON.swift
R100	Tinycast/Features/Settings/Model/SettingsFileKey.swift	Larchcast/Features/Settings/Model/SettingsFileKey.swift
R100	Tinycast/Features/Settings/Model/SettingsFileValue.swift	Larchcast/Features/Settings/Model/SettingsFileValue.swift
R100	Tinycast/Features/Settings/Panes/CompactShortcutsSection.swift	Larchcast/Features/Settings/Panes/CompactShortcutsSection.swift
R096	Tinycast/Features/Settings/Panes/GeneralSettingsView.swift	Larchcast/Features/Settings/Panes/GeneralSettingsView.swift
R100	Tinycast/Features/Settings/Panes/NavigationSettingsView.swift	Larchcast/Features/Settings/Panes/NavigationSettingsView.swift
R099	Tinycast/Features/Settings/Panes/PermissionsSettingsView.swift	Larchcast/Features/Settings/Panes/PermissionsSettingsView.swift
R100	Tinycast/Features/Settings/Service/MainAppLink.swift	Larchcast/Features/Settings/Service/MainAppLink.swift
R100	Tinycast/Features/Settings/Service/MainAppStatus.swift	Larchcast/Features/Settings/Service/MainAppStatus.swift
R095	Tinycast/Features/Settings/Service/SettingsAction.swift	Larchcast/Features/Settings/Service/SettingsAction.swift
R100	Tinycast/Features/Settings/Service/SettingsBindingSet.swift	Larchcast/Features/Settings/Service/SettingsBindingSet.swift
R100	Tinycast/Features/Settings/Service/SettingsFileMonitor.swift	Larchcast/Features/Settings/Service/SettingsFileMonitor.swift
R100	Tinycast/Features/Settings/Service/SettingsFileRepository.swift	Larchcast/Features/Settings/Service/SettingsFileRepository.swift
R098	Tinycast/Features/Settings/Service/SettingsProcessController.swift	Larchcast/Features/Settings/Service/SettingsProcessController.swift
R098	Tinycast/Features/Settings/Service/SettingsSyncSource.swift	Larchcast/Features/Settings/Service/SettingsSyncSource.swift
R098	Tinycast/Features/Settings/Service/SettingsWire.swift	Larchcast/Features/Settings/Service/SettingsWire.swift
R094	Tinycast/Features/Settings/SettingsAnchor.swift	Larchcast/Features/Settings/SettingsAnchor.swift
R100	Tinycast/Features/Settings/SettingsCoordinator.swift	Larchcast/Features/Settings/SettingsCoordinator.swift
R097	Tinycast/Features/Settings/SettingsDetailView.swift	Larchcast/Features/Settings/SettingsDetailView.swift
R099	Tinycast/Features/Settings/SettingsEditorPresenter.swift	Larchcast/Features/Settings/SettingsEditorPresenter.swift
R100	Tinycast/Features/Settings/SettingsFileSchema.swift	Larchcast/Features/Settings/SettingsFileSchema.swift
R100	Tinycast/Features/Settings/SettingsHistory.swift	Larchcast/Features/Settings/SettingsHistory.swift
R100	Tinycast/Features/Settings/SettingsNavigationState.swift	Larchcast/Features/Settings/SettingsNavigationState.swift
R100	Tinycast/Features/Settings/SettingsRequest.swift	Larchcast/Features/Settings/SettingsRequest.swift
R100	Tinycast/Features/Settings/SettingsRootView.swift	Larchcast/Features/Settings/SettingsRootView.swift
R100	Tinycast/Features/Settings/SettingsScrollTarget.swift	Larchcast/Features/Settings/SettingsScrollTarget.swift
R095	Tinycast/Features/Settings/SettingsSearchCatalog.swift	Larchcast/Features/Settings/SettingsSearchCatalog.swift
A	Larchcast/Features/Settings/SettingsSearchScreen.swift
R100	Tinycast/Features/Settings/SettingsSidebarView.swift	Larchcast/Features/Settings/SettingsSidebarView.swift
R093	Tinycast/Features/Settings/SettingsTab.swift	Larchcast/Features/Settings/SettingsTab.swift
R100	Tinycast/Features/Settings/SettingsWindowChrome.swift	Larchcast/Features/Settings/SettingsWindowChrome.swift
R100	Tinycast/Features/Settings/SettingsWindowController.swift	Larchcast/Features/Settings/SettingsWindowController.swift
R100	Tinycast/Features/Snippets/Model/RaycastSnippetImport.swift	Larchcast/Features/Snippets/Model/RaycastSnippetImport.swift
R093	Tinycast/Features/Snippets/Model/Snippet.swift	Larchcast/Features/Snippets/Model/Snippet.swift
R100	Tinycast/Features/Snippets/Model/SnippetKeywordPolicy.swift	Larchcast/Features/Snippets/Model/SnippetKeywordPolicy.swift
R088	Tinycast/Features/Snippets/Model/SnippetMarkdownSerializer.swift	Larchcast/Features/Snippets/Model/SnippetMarkdownSerializer.swift
R099	Tinycast/Features/Snippets/Model/SnippetRepository.swift	Larchcast/Features/Snippets/Model/SnippetRepository.swift
A	Larchcast/Features/Snippets/Model/SnippetTag.swift
R099	Tinycast/Features/Snippets/Model/SnippetTemplateEngine.swift	Larchcast/Features/Snippets/Model/SnippetTemplateEngine.swift
R097	Tinycast/Features/Snippets/Model/SnippetsStore.swift	Larchcast/Features/Snippets/Model/SnippetsStore.swift
R097	Tinycast/Features/Snippets/Service/SnippetKeywordListener.swift	Larchcast/Features/Snippets/Service/SnippetKeywordListener.swift
R100	Tinycast/Features/Snippets/Service/SnippetSyncSource.swift	Larchcast/Features/Snippets/Service/SnippetSyncSource.swift
R100	Tinycast/Features/Snippets/Settings/SnippetsSettingsView.swift	Larchcast/Features/Snippets/Settings/SnippetsSettingsView.swift
R100	Tinycast/Features/Snippets/UI/SnippetArgumentFields.swift	Larchcast/Features/Snippets/UI/SnippetArgumentFields.swift
R100	Tinycast/Features/Snippets/UI/SnippetArgumentsState.swift	Larchcast/Features/Snippets/UI/SnippetArgumentsState.swift
R096	Tinycast/Features/Snippets/UI/SnippetCoordinator.swift	Larchcast/Features/Snippets/UI/SnippetCoordinator.swift
R100	Tinycast/Features/Snippets/UI/SnippetEditorScreen.swift	Larchcast/Features/Snippets/UI/SnippetEditorScreen.swift
R059	Tinycast/Features/Snippets/UI/SnippetEditorSession.swift	Larchcast/Features/Snippets/UI/SnippetEditorSession.swift
R093	Tinycast/Features/Snippets/UI/SnippetEditorView.swift	Larchcast/Features/Snippets/UI/SnippetEditorView.swift
A	Larchcast/Features/Snippets/UI/SnippetTagChip.swift
A	Larchcast/Features/Snippets/UI/SnippetTagColor.swift
A	Larchcast/Features/Snippets/UI/SnippetTagLayout.swift
A	Larchcast/Features/Snippets/UI/SnippetTagMenu.swift
A	Larchcast/Features/Snippets/UI/SnippetTagsField.swift
R087	Tinycast/Features/Snippets/UI/SnippetsListView.swift	Larchcast/Features/Snippets/UI/SnippetsListView.swift
R097	Tinycast/Features/Snippets/UI/SnippetsScreen.swift	Larchcast/Features/Snippets/UI/SnippetsScreen.swift
R100	Tinycast/Features/Support/Model/SupportReminderSchedule.swift	Larchcast/Features/Support/Model/SupportReminderSchedule.swift
R100	Tinycast/Features/Support/Service/SupportReminderStore.swift	Larchcast/Features/Support/Service/SupportReminderStore.swift
R077	Tinycast/Features/Support/UI/SupportCoordinator.swift	Larchcast/Features/Support/UI/SupportCoordinator.swift
R092	Tinycast/Features/Support/UI/SupportWindowView.swift	Larchcast/Features/Support/UI/SupportWindowView.swift
R100	Tinycast/Features/SystemActions/Model/SystemAction.swift	Larchcast/Features/SystemActions/Model/SystemAction.swift
R100	Tinycast/Features/SystemActions/Model/VolumeLevel.swift	Larchcast/Features/SystemActions/Model/VolumeLevel.swift
R100	Tinycast/Features/SystemActions/Service/SystemActionFailure.swift	Larchcast/Features/SystemActions/Service/SystemActionFailure.swift
R100	Tinycast/Features/SystemActions/Service/SystemActionRunner+Microphone.swift	Larchcast/Features/SystemActions/Service/SystemActionRunner+Microphone.swift
R099	Tinycast/Features/SystemActions/Service/SystemActionRunner.swift	Larchcast/Features/SystemActions/Service/SystemActionRunner.swift
R100	Tinycast/Features/SystemActions/Service/VolumeState.swift	Larchcast/Features/SystemActions/Service/VolumeState.swift
R100	Tinycast/Features/SystemActions/Settings/SystemActionsSettingsView.swift	Larchcast/Features/SystemActions/Settings/SystemActionsSettingsView.swift
R100	Tinycast/Features/SystemActions/UI/SystemActionCoordinator.swift	Larchcast/Features/SystemActions/UI/SystemActionCoordinator.swift
R100	Tinycast/Features/TextInjection/Service/InProcessInjection.swift	Larchcast/Features/TextInjection/Service/InProcessInjection.swift
R100	Tinycast/Features/TextInjection/Service/InjectableTextView.swift	Larchcast/Features/TextInjection/Service/InjectableTextView.swift
R100	Tinycast/Features/TextInjection/Service/InjectionTarget.swift	Larchcast/Features/TextInjection/Service/InjectionTarget.swift
R098	Tinycast/Features/TextInjection/Service/TextInjector.swift	Larchcast/Features/TextInjection/Service/TextInjector.swift
R100	Tinycast/Features/Uninstall/Model/UninstallPlan.swift	Larchcast/Features/Uninstall/Model/UninstallPlan.swift
R097	Tinycast/Features/Uninstall/Model/UninstallProtection.swift	Larchcast/Features/Uninstall/Model/UninstallProtection.swift
R100	Tinycast/Features/Uninstall/Model/UninstallRules.swift	Larchcast/Features/Uninstall/Model/UninstallRules.swift
R100	Tinycast/Features/Uninstall/Model/UninstallSearchRoot.swift	Larchcast/Features/Uninstall/Model/UninstallSearchRoot.swift
R100	Tinycast/Features/Uninstall/Model/UninstallTarget.swift	Larchcast/Features/Uninstall/Model/UninstallTarget.swift
R100	Tinycast/Features/Uninstall/Service/UninstallRunner.swift	Larchcast/Features/Uninstall/Service/UninstallRunner.swift
R099	Tinycast/Features/Uninstall/Service/UninstallScanner.swift	Larchcast/Features/Uninstall/Service/UninstallScanner.swift
R100	Tinycast/Features/Uninstall/Service/UninstallSession.swift	Larchcast/Features/Uninstall/Service/UninstallSession.swift
R097	Tinycast/Features/Uninstall/UI/UninstallCoordinator.swift	Larchcast/Features/Uninstall/UI/UninstallCoordinator.swift
R100	Tinycast/Features/Uninstall/UI/UninstallOperation.swift	Larchcast/Features/Uninstall/UI/UninstallOperation.swift
R100	Tinycast/Features/Uninstall/UI/UninstallScreen.swift	Larchcast/Features/Uninstall/UI/UninstallScreen.swift
R100	Tinycast/Features/Uninstall/UI/UninstallView.swift	Larchcast/Features/Uninstall/UI/UninstallView.swift
R100	Tinycast/Features/Updates/Model/AppVersion.swift	Larchcast/Features/Updates/Model/AppVersion.swift
A	Larchcast/Features/Updates/Model/BundleReplacementPolicy.swift
R086	Tinycast/Features/Updates/Model/ReleaseChannel.swift	Larchcast/Features/Updates/Model/ReleaseChannel.swift
R096	Tinycast/Features/Updates/Model/ReleaseFeed.swift	Larchcast/Features/Updates/Model/ReleaseFeed.swift
R100	Tinycast/Features/Updates/Model/UpdateReadiness.swift	Larchcast/Features/Updates/Model/UpdateReadiness.swift
A	Larchcast/Features/Updates/Service/BundleReplacementMonitor.swift
R100	Tinycast/Features/Updates/Service/BundleSignature.swift	Larchcast/Features/Updates/Service/BundleSignature.swift
A	Larchcast/Features/Updates/Service/DescendantProcessScanner.swift
R091	Tinycast/Features/Updates/Service/Quarantine.swift	Larchcast/Features/Updates/Service/Quarantine.swift
R100	Tinycast/Features/Updates/Service/ToolRunner.swift	Larchcast/Features/Updates/Service/ToolRunner.swift
R098	Tinycast/Features/Updates/Service/UpdateCheckStore.swift	Larchcast/Features/Updates/Service/UpdateCheckStore.swift
R098	Tinycast/Features/Updates/Service/UpdateDownloader.swift	Larchcast/Features/Updates/Service/UpdateDownloader.swift
R091	Tinycast/Features/Updates/Service/UpdateFailure.swift	Larchcast/Features/Updates/Service/UpdateFailure.swift
R096	Tinycast/Features/Updates/Service/UpdateInstaller.swift	Larchcast/Features/Updates/Service/UpdateInstaller.swift
R086	Tinycast/Features/Updates/Service/UpdateSignature.swift	Larchcast/Features/Updates/Service/UpdateSignature.swift
R068	Tinycast/Features/Updates/UI/UpdateCoordinator.swift	Larchcast/Features/Updates/UI/UpdateCoordinator.swift
R100	Tinycast/Features/Updates/UI/UpdatePill.swift	Larchcast/Features/Updates/UI/UpdatePill.swift
R100	Tinycast/Features/Widgets/Model/FlightNumber.swift	Larchcast/Features/Widgets/Model/FlightNumber.swift
R100	Tinycast/Features/Widgets/Model/FlightPath.swift	Larchcast/Features/Widgets/Model/FlightPath.swift
R100	Tinycast/Features/Widgets/Model/FlightRoute.swift	Larchcast/Features/Widgets/Model/FlightRoute.swift
R100	Tinycast/Features/Widgets/Model/FlightSummary.swift	Larchcast/Features/Widgets/Model/FlightSummary.swift
R100	Tinycast/Features/Widgets/Model/WidgetForecast.swift	Larchcast/Features/Widgets/Model/WidgetForecast.swift
R100	Tinycast/Features/Widgets/Model/WidgetLayout.swift	Larchcast/Features/Widgets/Model/WidgetLayout.swift
R100	Tinycast/Features/Widgets/Model/WidgetMetrics.swift	Larchcast/Features/Widgets/Model/WidgetMetrics.swift
R100	Tinycast/Features/Widgets/Model/WidgetNavigation.swift	Larchcast/Features/Widgets/Model/WidgetNavigation.swift
R073	Tinycast/Features/Widgets/Service/FlightService.swift	Larchcast/Features/Widgets/Service/FlightService.swift
R100	Tinycast/Features/Widgets/Service/FlightTracker.swift	Larchcast/Features/Widgets/Service/FlightTracker.swift
R100	Tinycast/Features/Widgets/Service/MusicPreview.swift	Larchcast/Features/Widgets/Service/MusicPreview.swift
R100	Tinycast/Features/Widgets/Service/PlayerService.swift	Larchcast/Features/Widgets/Service/PlayerService.swift
R100	Tinycast/Features/Widgets/Service/SystemMediaSession.swift	Larchcast/Features/Widgets/Service/SystemMediaSession.swift
R100	Tinycast/Features/Widgets/Service/SystemMetricReader.swift	Larchcast/Features/Widgets/Service/SystemMetricReader.swift
R094	Tinycast/Features/Widgets/Service/WeatherService.swift	Larchcast/Features/Widgets/Service/WeatherService.swift
R100	Tinycast/Features/Widgets/Settings/ClockSettings.swift	Larchcast/Features/Widgets/Settings/ClockSettings.swift
R095	Tinycast/Features/Widgets/Settings/FlightSettings.swift	Larchcast/Features/Widgets/Settings/FlightSettings.swift
R100	Tinycast/Features/Widgets/Settings/WeatherCitySearch.swift	Larchcast/Features/Widgets/Settings/WeatherCitySearch.swift
R095	Tinycast/Features/Widgets/Settings/WeatherSettings.swift	Larchcast/Features/Widgets/Settings/WeatherSettings.swift
R100	Tinycast/Features/Widgets/Settings/WidgetSample.swift	Larchcast/Features/Widgets/Settings/WidgetSample.swift
R092	Tinycast/Features/Widgets/Settings/WidgetsSettingsView.swift	Larchcast/Features/Widgets/Settings/WidgetsSettingsView.swift
R100	Tinycast/Features/Widgets/UI/FlightCard.swift	Larchcast/Features/Widgets/UI/FlightCard.swift
R100	Tinycast/Features/Widgets/UI/FlightDetailsScreen.swift	Larchcast/Features/Widgets/UI/FlightDetailsScreen.swift
R100	Tinycast/Features/Widgets/UI/FlightDetailsView.swift	Larchcast/Features/Widgets/UI/FlightDetailsView.swift
R100	Tinycast/Features/Widgets/UI/FlightMap.swift	Larchcast/Features/Widgets/UI/FlightMap.swift
R100	Tinycast/Features/Widgets/UI/PlayerCard.swift	Larchcast/Features/Widgets/UI/PlayerCard.swift
R100	Tinycast/Features/Widgets/UI/ScheduleCards.swift	Larchcast/Features/Widgets/UI/ScheduleCards.swift
R100	Tinycast/Features/Widgets/UI/UsageCard.swift	Larchcast/Features/Widgets/UI/UsageCard.swift
R100	Tinycast/Features/Widgets/UI/WeatherCard.swift	Larchcast/Features/Widgets/UI/WeatherCard.swift
R100	Tinycast/Features/Widgets/UI/WidgetActions.swift	Larchcast/Features/Widgets/UI/WidgetActions.swift
R098	Tinycast/Features/Widgets/UI/WidgetCoordinator.swift	Larchcast/Features/Widgets/UI/WidgetCoordinator.swift
R100	Tinycast/Features/Widgets/UI/WidgetGraph.swift	Larchcast/Features/Widgets/UI/WidgetGraph.swift
R100	Tinycast/Features/Widgets/UI/WidgetRow.swift	Larchcast/Features/Widgets/UI/WidgetRow.swift
R100	Tinycast/Features/WindowManagement/Model/CustomWindowSize.swift	Larchcast/Features/WindowManagement/Model/CustomWindowSize.swift
R100	Tinycast/Features/WindowManagement/Model/CustomWindowSizeStore.swift	Larchcast/Features/WindowManagement/Model/CustomWindowSizeStore.swift
R100	Tinycast/Features/WindowManagement/Model/Room.swift	Larchcast/Features/WindowManagement/Model/Room.swift
R100	Tinycast/Features/WindowManagement/Model/RoomArrangement.swift	Larchcast/Features/WindowManagement/Model/RoomArrangement.swift
R100	Tinycast/Features/WindowManagement/Model/RoomGrid.swift	Larchcast/Features/WindowManagement/Model/RoomGrid.swift
R100	Tinycast/Features/WindowManagement/Model/RoomLayoutEngine.swift	Larchcast/Features/WindowManagement/Model/RoomLayoutEngine.swift
R100	Tinycast/Features/WindowManagement/Model/RoomLayoutKind.swift	Larchcast/Features/WindowManagement/Model/RoomLayoutKind.swift
R100	Tinycast/Features/WindowManagement/Model/RoomMinimumSizeStore.swift	Larchcast/Features/WindowManagement/Model/RoomMinimumSizeStore.swift
R100	Tinycast/Features/WindowManagement/Model/RoomParking.swift	Larchcast/Features/WindowManagement/Model/RoomParking.swift
R100	Tinycast/Features/WindowManagement/Model/RoomParkingLedger.swift	Larchcast/Features/WindowManagement/Model/RoomParkingLedger.swift
R100	Tinycast/Features/WindowManagement/Model/RoomPlan.swift	Larchcast/Features/WindowManagement/Model/RoomPlan.swift
R100	Tinycast/Features/WindowManagement/Model/RoomStore.swift	Larchcast/Features/WindowManagement/Model/RoomStore.swift
R100	Tinycast/Features/WindowManagement/Model/RoomWindow.swift	Larchcast/Features/WindowManagement/Model/RoomWindow.swift
R100	Tinycast/Features/WindowManagement/Model/RoomWindowMatcher.swift	Larchcast/Features/WindowManagement/Model/RoomWindowMatcher.swift
R100	Tinycast/Features/WindowManagement/Model/SpaceGesture.swift	Larchcast/Features/WindowManagement/Model/SpaceGesture.swift
R097	Tinycast/Features/WindowManagement/Model/WindowActionMemory.swift	Larchcast/Features/WindowManagement/Model/WindowActionMemory.swift
R100	Tinycast/Features/WindowManagement/Model/WindowCommand.swift	Larchcast/Features/WindowManagement/Model/WindowCommand.swift
R100	Tinycast/Features/WindowManagement/Model/WindowCycle.swift	Larchcast/Features/WindowManagement/Model/WindowCycle.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayout.swift	Larchcast/Features/WindowManagement/Model/WindowLayout.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayoutAnchor.swift	Larchcast/Features/WindowManagement/Model/WindowLayoutAnchor.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayoutDisplay.swift	Larchcast/Features/WindowManagement/Model/WindowLayoutDisplay.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayoutDraft.swift	Larchcast/Features/WindowManagement/Model/WindowLayoutDraft.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayoutGeometry.swift	Larchcast/Features/WindowManagement/Model/WindowLayoutGeometry.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayoutPlan.swift	Larchcast/Features/WindowManagement/Model/WindowLayoutPlan.swift
R100	Tinycast/Features/WindowManagement/Model/WindowLayoutStore.swift	Larchcast/Features/WindowManagement/Model/WindowLayoutStore.swift
R100	Tinycast/Features/WindowManagement/Model/WindowManagementFileFormat.swift	Larchcast/Features/WindowManagement/Model/WindowManagementFileFormat.swift
R100	Tinycast/Features/WindowManagement/Model/WindowPlacementEngine.swift	Larchcast/Features/WindowManagement/Model/WindowPlacementEngine.swift
R100	Tinycast/Features/WindowManagement/Model/WindowShortcutPreset.swift	Larchcast/Features/WindowManagement/Model/WindowShortcutPreset.swift
R100	Tinycast/Features/WindowManagement/Service/AXScreens.swift	Larchcast/Features/WindowManagement/Service/AXScreens.swift
R100	Tinycast/Features/WindowManagement/Service/AXWindowAccess.swift	Larchcast/Features/WindowManagement/Service/AXWindowAccess.swift
R100	Tinycast/Features/WindowManagement/Service/RoomRunner.swift	Larchcast/Features/WindowManagement/Service/RoomRunner.swift
R100	Tinycast/Features/WindowManagement/Service/RoomSession.swift	Larchcast/Features/WindowManagement/Service/RoomSession.swift
R100	Tinycast/Features/WindowManagement/Service/RoomWindowSweep.swift	Larchcast/Features/WindowManagement/Service/RoomWindowSweep.swift
R100	Tinycast/Features/WindowManagement/Service/SpaceSwitcher.swift	Larchcast/Features/WindowManagement/Service/SpaceSwitcher.swift
R100	Tinycast/Features/WindowManagement/Service/WindowInventory.swift	Larchcast/Features/WindowManagement/Service/WindowInventory.swift
R099	Tinycast/Features/WindowManagement/Service/WindowLayoutRunner.swift	Larchcast/Features/WindowManagement/Service/WindowLayoutRunner.swift
R100	Tinycast/Features/WindowManagement/Service/WindowManagementSettingsFile.swift	Larchcast/Features/WindowManagement/Service/WindowManagementSettingsFile.swift
R099	Tinycast/Features/WindowManagement/Service/WindowMover.swift	Larchcast/Features/WindowManagement/Service/WindowMover.swift
R100	Tinycast/Features/WindowManagement/Service/WindowTarget.swift	Larchcast/Features/WindowManagement/Service/WindowTarget.swift
R100	Tinycast/Features/WindowManagement/Settings/CustomWindowSizeEditorPanel.swift	Larchcast/Features/WindowManagement/Settings/CustomWindowSizeEditorPanel.swift
R100	Tinycast/Features/WindowManagement/Settings/CustomWindowSizesSection.swift	Larchcast/Features/WindowManagement/Settings/CustomWindowSizesSection.swift
R100	Tinycast/Features/WindowManagement/Settings/RoomsSection.swift	Larchcast/Features/WindowManagement/Settings/RoomsSection.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutArgumentField.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutArgumentField.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutDisplayTabs.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutDisplayTabs.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutEditorPanel.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutEditorPanel.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutEntryPicker.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutEntryPicker.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutInspector.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutInspector.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutNumberField.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutNumberField.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutPreview.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutPreview.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowLayoutsSection.swift	Larchcast/Features/WindowManagement/Settings/WindowLayoutsSection.swift
R100	Tinycast/Features/WindowManagement/Settings/WindowManagementSettingsView.swift	Larchcast/Features/WindowManagement/Settings/WindowManagementSettingsView.swift
R100	Tinycast/Features/WindowManagement/UI/CustomWindowSizeCoordinator.swift	Larchcast/Features/WindowManagement/UI/CustomWindowSizeCoordinator.swift
R099	Tinycast/Features/WindowManagement/UI/RoomCoordinator.swift	Larchcast/Features/WindowManagement/UI/RoomCoordinator.swift
R100	Tinycast/Features/WindowManagement/UI/RoomHUDController.swift	Larchcast/Features/WindowManagement/UI/RoomHUDController.swift
R100	Tinycast/Features/WindowManagement/UI/RoomHUDView.swift	Larchcast/Features/WindowManagement/UI/RoomHUDView.swift
R100	Tinycast/Features/WindowManagement/UI/RoomPickerList.swift	Larchcast/Features/WindowManagement/UI/RoomPickerList.swift
R100	Tinycast/Features/WindowManagement/UI/RoomPickerScreen.swift	Larchcast/Features/WindowManagement/UI/RoomPickerScreen.swift
R100	Tinycast/Features/WindowManagement/UI/RoomPreviewController.swift	Larchcast/Features/WindowManagement/UI/RoomPreviewController.swift
R100	Tinycast/Features/WindowManagement/UI/RoomPreviewView.swift	Larchcast/Features/WindowManagement/UI/RoomPreviewView.swift
R100	Tinycast/Features/WindowManagement/UI/RoomsList.swift	Larchcast/Features/WindowManagement/UI/RoomsList.swift
R100	Tinycast/Features/WindowManagement/UI/RoomsScreen.swift	Larchcast/Features/WindowManagement/UI/RoomsScreen.swift
R100	Tinycast/Features/WindowManagement/UI/WindowCommandCoordinator.swift	Larchcast/Features/WindowManagement/UI/WindowCommandCoordinator.swift
R100	Tinycast/Features/WindowManagement/UI/WindowLayoutCoordinator.swift	Larchcast/Features/WindowManagement/UI/WindowLayoutCoordinator.swift
R100	Tinycast/Features/WindowManagement/UI/WindowShortcutPresetCoordinator.swift	Larchcast/Features/WindowManagement/UI/WindowShortcutPresetCoordinator.swift
R100	Tinycast/Features/WindowSwitcher/Model/WindowSwitchEntry.swift	Larchcast/Features/WindowSwitcher/Model/WindowSwitchEntry.swift
R100	Tinycast/Features/WindowSwitcher/Model/WindowSwitchOrder.swift	Larchcast/Features/WindowSwitcher/Model/WindowSwitchOrder.swift
R100	Tinycast/Features/WindowSwitcher/Model/WindowSwitchPolicy.swift	Larchcast/Features/WindowSwitcher/Model/WindowSwitchPolicy.swift
R100	Tinycast/Features/WindowSwitcher/Model/WindowSwitchQuery.swift	Larchcast/Features/WindowSwitcher/Model/WindowSwitchQuery.swift
R100	Tinycast/Features/WindowSwitcher/Service/WindowSwitchSession.swift	Larchcast/Features/WindowSwitcher/Service/WindowSwitchSession.swift
R100	Tinycast/Features/WindowSwitcher/Service/WindowSwitchSweep.swift	Larchcast/Features/WindowSwitcher/Service/WindowSwitchSweep.swift
R100	Tinycast/Features/WindowSwitcher/Service/WindowZOrder.swift	Larchcast/Features/WindowSwitcher/Service/WindowZOrder.swift
R100	Tinycast/Features/WindowSwitcher/UI/WindowSwitchCoordinator.swift	Larchcast/Features/WindowSwitcher/UI/WindowSwitchCoordinator.swift
R100	Tinycast/Features/WindowSwitcher/UI/WindowSwitchList.swift	Larchcast/Features/WindowSwitcher/UI/WindowSwitchList.swift
R100	Tinycast/Features/WindowSwitcher/UI/WindowSwitchScreen.swift	Larchcast/Features/WindowSwitcher/UI/WindowSwitchScreen.swift
R064	Tinycast/Info.plist	Larchcast/Info.plist
R088	Tinycast/Tinycast.entitlements	Larchcast/Larchcast.entitlements
R100	Tinycast/Palette/ActionMenuSearchQuery.swift	Larchcast/Palette/ActionMenuSearchQuery.swift
R100	Tinycast/Palette/ArmedHover.swift	Larchcast/Palette/ArmedHover.swift
R098	Tinycast/Palette/CommandEscapeTap.swift	Larchcast/Palette/CommandEscapeTap.swift
R100	Tinycast/Palette/EmptyResults.swift	Larchcast/Palette/EmptyResults.swift
R100	Tinycast/Palette/HoverArming.swift	Larchcast/Palette/HoverArming.swift
R100	Tinycast/Palette/MenuPanel.swift	Larchcast/Palette/MenuPanel.swift
R098	Tinycast/Palette/PaletteCoordinator.swift	Larchcast/Palette/PaletteCoordinator.swift
R100	Tinycast/Palette/PaletteDropGuideController.swift	Larchcast/Palette/PaletteDropGuideController.swift
R100	Tinycast/Palette/PaletteDropGuideView.swift	Larchcast/Palette/PaletteDropGuideView.swift
R100	Tinycast/Palette/PaletteEnvironment.swift	Larchcast/Palette/PaletteEnvironment.swift
R100	Tinycast/Palette/PaletteEscapeAction.swift	Larchcast/Palette/PaletteEscapeAction.swift
R094	Tinycast/Palette/PaletteFilterAction.swift	Larchcast/Palette/PaletteFilterAction.swift
R100	Tinycast/Palette/PaletteMode.swift	Larchcast/Palette/PaletteMode.swift
R100	Tinycast/Palette/PalettePanel.swift	Larchcast/Palette/PalettePanel.swift
R100	Tinycast/Palette/PalettePlacement.swift	Larchcast/Palette/PalettePlacement.swift
R100	Tinycast/Palette/PaletteQuickLookController.swift	Larchcast/Palette/PaletteQuickLookController.swift
R100	Tinycast/Palette/PaletteScreen.swift	Larchcast/Palette/PaletteScreen.swift
R100	Tinycast/Palette/PaletteShortcut.swift	Larchcast/Palette/PaletteShortcut.swift
R100	Tinycast/Palette/PaletteState.swift	Larchcast/Palette/PaletteState.swift
R100	Tinycast/Palette/PaletteTabAction.swift	Larchcast/Palette/PaletteTabAction.swift
R099	Tinycast/Palette/PaletteWindowController.swift	Larchcast/Palette/PaletteWindowController.swift
R096	Tinycast/Palette/RootPaletteView.swift	Larchcast/Palette/RootPaletteView.swift
R100	Tinycast/Palette/SlotChordReveal.swift	Larchcast/Palette/SlotChordReveal.swift
R100	Tinycast/Palette/WindowReader.swift	Larchcast/Palette/WindowReader.swift
R100	Tinycast/Platform/ASCIIKeyboardLayout.swift	Larchcast/Platform/ASCIIKeyboardLayout.swift
R100	Tinycast/Platform/AccessibilityText.swift	Larchcast/Platform/AccessibilityText.swift
R100	Tinycast/Platform/ActivationPolicy.swift	Larchcast/Platform/ActivationPolicy.swift
R098	Tinycast/Platform/AppDisplayName.swift	Larchcast/Platform/AppDisplayName.swift
R079	Tinycast/Platform/AppPaths.swift	Larchcast/Platform/AppPaths.swift
A	Larchcast/Platform/AppURLScheme.swift
R100	Tinycast/Platform/Appearance.swift	Larchcast/Platform/Appearance.swift
R100	Tinycast/Platform/BundleLocalization.swift	Larchcast/Platform/BundleLocalization.swift
R100	Tinycast/Platform/CalendarAccess.swift	Larchcast/Platform/CalendarAccess.swift
R100	Tinycast/Platform/CameraAccess.swift	Larchcast/Platform/CameraAccess.swift
R099	Tinycast/Platform/CommandProbe.swift	Larchcast/Platform/CommandProbe.swift
R100	Tinycast/Platform/Compression/Zlib.swift	Larchcast/Platform/Compression/Zlib.swift
R100	Tinycast/Platform/DarwinNotificationToken.swift	Larchcast/Platform/DarwinNotificationToken.swift
R096	Tinycast/Platform/ExecutableLocator.swift	Larchcast/Platform/ExecutableLocator.swift
R088	Tinycast/Platform/ExecutablePicker.swift	Larchcast/Platform/ExecutablePicker.swift
R087	Tinycast/Platform/FolderPicker.swift	Larchcast/Platform/FolderPicker.swift
A	Larchcast/Platform/ForkFeatures.swift
R069	Tinycast/Platform/FrontmostApp.swift	Larchcast/Platform/FrontmostApp.swift
R100	Tinycast/Platform/HIDEventSystem.swift	Larchcast/Platform/HIDEventSystem.swift
R100	Tinycast/Platform/HealthTicker.swift	Larchcast/Platform/HealthTicker.swift
R100	Tinycast/Platform/Images/FileIconStamp.swift	Larchcast/Platform/Images/FileIconStamp.swift
R100	Tinycast/Platform/Images/FilePreviewThumbnail.swift	Larchcast/Platform/Images/FilePreviewThumbnail.swift
R100	Tinycast/Platform/Images/IconCache.swift	Larchcast/Platform/Images/IconCache.swift
R100	Tinycast/Platform/Images/IconStyleMonitor.swift	Larchcast/Platform/Images/IconStyleMonitor.swift
R095	Tinycast/Platform/Images/ImageDerivative.swift	Larchcast/Platform/Images/ImageDerivative.swift
R100	Tinycast/Platform/Images/ImageThumbnail.swift	Larchcast/Platform/Images/ImageThumbnail.swift
R100	Tinycast/Platform/Images/SystemIconTheme.swift	Larchcast/Platform/Images/SystemIconTheme.swift
R100	Tinycast/Platform/Images/ThumbnailCache.swift	Larchcast/Platform/Images/ThumbnailCache.swift
R100	Tinycast/Platform/InputSourceSwitcher.swift	Larchcast/Platform/InputSourceSwitcher.swift
R098	Tinycast/Platform/KeychainSecretStore.swift	Larchcast/Platform/KeychainSecretStore.swift
R083	Tinycast/Platform/LaunchAtLogin.swift	Larchcast/Platform/LaunchAtLogin.swift
R100	Tinycast/Platform/LaunchedExecutable.swift	Larchcast/Platform/LaunchedExecutable.swift
A	Larchcast/Platform/LegacyDataLocations.swift
R100	Tinycast/Platform/LocalizedResource.swift	Larchcast/Platform/LocalizedResource.swift
R100	Tinycast/Platform/Memo.swift	Larchcast/Platform/Memo.swift
R100	Tinycast/Platform/NotificationToken.swift	Larchcast/Platform/NotificationToken.swift
R100	Tinycast/Platform/PasteboardFiles.swift	Larchcast/Platform/PasteboardFiles.swift
R096	Tinycast/Platform/Permissions.swift	Larchcast/Platform/Permissions.swift
R100	Tinycast/Platform/PipeFraming.swift	Larchcast/Platform/PipeFraming.swift
R100	Tinycast/Platform/ProcessDisplayName.swift	Larchcast/Platform/ProcessDisplayName.swift
R100	Tinycast/Platform/ProcessExit.swift	Larchcast/Platform/ProcessExit.swift
R092	Tinycast/Platform/ProcessLink.swift	Larchcast/Platform/ProcessLink.swift
R100	Tinycast/Platform/PseudoTerminal.swift	Larchcast/Platform/PseudoTerminal.swift
R100	Tinycast/Platform/QuickLookPolicy.swift	Larchcast/Platform/QuickLookPolicy.swift
R100	Tinycast/Platform/RegionCurrency.swift	Larchcast/Platform/RegionCurrency.swift
R100	Tinycast/Platform/RelaunchRunner.swift	Larchcast/Platform/RelaunchRunner.swift
R100	Tinycast/Platform/ScreenTarget.swift	Larchcast/Platform/ScreenTarget.swift
R091	Tinycast/Platform/Signposts.swift	Larchcast/Platform/Signposts.swift
R073	Tinycast/Platform/SystemLanguages.swift	Larchcast/Platform/SystemLanguages.swift
R100	Tinycast/Platform/WindowLevel.swift	Larchcast/Platform/WindowLevel.swift
R100	Tinycast/Resources/EmojiKeywords/de.txt	Larchcast/Resources/EmojiKeywords/de.txt
R100	Tinycast/Resources/EmojiKeywords/es.txt	Larchcast/Resources/EmojiKeywords/es.txt
R100	Tinycast/Resources/EmojiKeywords/fr.txt	Larchcast/Resources/EmojiKeywords/fr.txt
R100	Tinycast/Resources/EmojiKeywords/ja.txt	Larchcast/Resources/EmojiKeywords/ja.txt
R100	Tinycast/Resources/EmojiKeywords/ko.txt	Larchcast/Resources/EmojiKeywords/ko.txt
R100	Tinycast/Resources/EmojiKeywords/pt.txt	Larchcast/Resources/EmojiKeywords/pt.txt
R100	Tinycast/Resources/EmojiKeywords/ru.txt	Larchcast/Resources/EmojiKeywords/ru.txt
R100	Tinycast/Resources/EmojiKeywords/zh-Hans.txt	Larchcast/Resources/EmojiKeywords/zh-Hans.txt
A	Larchcast/Resources/InfoPlist.xcstrings
R095	Tinycast/Resources/Localizable.xcstrings	Larchcast/Resources/Localizable.xcstrings
R100	Tinycast/Resources/NowPlaying.js	Larchcast/Resources/NowPlaying.js
A	Larchcast/Resources/RaycastRuntime.generated.js
R089	Tinycast/Windows/About/AboutView.swift	Larchcast/Windows/About/AboutView.swift
R100	Tinycast/Windows/AppWindowController.swift	Larchcast/Windows/AppWindowController.swift
R099	Tinycast/Windows/Dialog/DialogController.swift	Larchcast/Windows/Dialog/DialogController.swift
R100	Tinycast/Windows/Dialog/DialogPanel.swift	Larchcast/Windows/Dialog/DialogPanel.swift
R100	Tinycast/Windows/Dialog/DialogRequest.swift	Larchcast/Windows/Dialog/DialogRequest.swift
R100	Tinycast/Windows/Dialog/DialogTextField.swift	Larchcast/Windows/Dialog/DialogTextField.swift
R098	Tinycast/Windows/Dialog/DialogView.swift	Larchcast/Windows/Dialog/DialogView.swift
R100	Tinycast/Windows/Dialog/VolumeSlider.swift	Larchcast/Windows/Dialog/VolumeSlider.swift
R100	Tinycast/Windows/HUD/HUDPanel.swift	Larchcast/Windows/HUD/HUDPanel.swift
R100	Tinycast/Windows/HUD/HUDPresenter.swift	Larchcast/Windows/HUD/HUDPresenter.swift
R100	Tinycast/Windows/HUD/MessageHUDController.swift	Larchcast/Windows/HUD/MessageHUDController.swift
R100	Tinycast/Windows/HUD/MessageHUDView.swift	Larchcast/Windows/HUD/MessageHUDView.swift
R100	Tinycast/Windows/HUD/VolumeHUDController.swift	Larchcast/Windows/HUD/VolumeHUDController.swift
R100	Tinycast/Windows/HUD/VolumeHUDView.swift	Larchcast/Windows/HUD/VolumeHUDView.swift
R100	Tinycast/Windows/WindowChrome.swift	Larchcast/Windows/WindowChrome.swift
A	Larchcast/larchcast.icon/Assets/larchcast-icon.svg
R082	Tinycast/tinycast.icon/icon.json	Larchcast/larchcast.icon/icon.json
A	MAINTAINERS.md
A	MODIFICATIONS.md
M	NOTICE.md
A	PRIVACY.md
M	README.md
M	SECURITY.md
A	SUPPORT.md
M	Scripts/build-dmg.sh
A	Scripts/check-branding.sh
M	Scripts/check-cloudkit-schema.sh
A	Scripts/check-governance.js
M	Scripts/check-localizations.js
M	Scripts/check-migrations.sh
M	Scripts/check-settings-search.js
M	Scripts/check-update-path.sh
A	Scripts/check_brand_assets.py
A	Scripts/compat/build.mjs
A	Scripts/compat/matrix.mjs
A	Scripts/compat/run.mjs
A	Scripts/compat/run.sh
M	Scripts/deploy-cloudkit-schema.sh
M	Scripts/format.sh
A	Scripts/gen-brand-assets.sh
M	Scripts/gen-countries.js
M	Scripts/gen-currencies.js
M	Scripts/gen-emoji.js
A	Scripts/preflight.sh
M	Scripts/raycast-runtime/build.mjs
M	Scripts/raycast-runtime/fixtures.mjs
M	Scripts/raycast-runtime/modules-fixtures.mjs
M	Scripts/raycast-runtime/package.json
M	Scripts/raycast-runtime/src/api/components.js
M	Scripts/raycast-runtime/src/api/index.js
M	Scripts/raycast-runtime/src/api/system.js
M	Scripts/raycast-runtime/src/dgram.js
M	Scripts/raycast-runtime/src/host.js
M	Scripts/raycast-runtime/src/index.js
M	Scripts/raycast-runtime/src/modules.js
A	Scripts/raycast-runtime/src/net.js
M	Scripts/raycast-runtime/src/node-shims.js
M	Scripts/raycast-runtime/src/polyfills.js
M	Scripts/raycast-runtime/src/reconciler.js
M	Scripts/raycast-runtime/src/url.js
M	Scripts/raycast-runtime/test.mjs
M	Scripts/release-notes.sh
A	Scripts/repo-settings.js
A	Scripts/seed-issues.js
M	Scripts/sign-update.swift
M	Scripts/sync-lsp.sh
M	Scripts/sync-strings.sh
A	Scripts/test-fork-pr.sh
D	Scripts/upload-website-media.sh
M	Scripts/verify-signature.sh
R099	Tests/TinycastTests/AI/AIChatTests+Attachments.swift	Tests/LarchcastTests/AI/AIChatTests+Attachments.swift
R099	Tests/TinycastTests/AI/AIChatTests+History.swift	Tests/LarchcastTests/AI/AIChatTests+History.swift
R099	Tests/TinycastTests/AI/AIChatTests+Markdown.swift	Tests/LarchcastTests/AI/AIChatTests+Markdown.swift
R099	Tests/TinycastTests/AI/AIChatTests+Surfaces.swift	Tests/LarchcastTests/AI/AIChatTests+Surfaces.swift
R099	Tests/TinycastTests/AI/AIChatTests+ToolLoop.swift	Tests/LarchcastTests/AI/AIChatTests+ToolLoop.swift
R099	Tests/TinycastTests/AI/AIChatTests.swift	Tests/LarchcastTests/AI/AIChatTests.swift
R099	Tests/TinycastTests/AI/AIProviderTests+Catalog.swift	Tests/LarchcastTests/AI/AIProviderTests+Catalog.swift
R099	Tests/TinycastTests/AI/AIProviderTests+CodexAppServer.swift	Tests/LarchcastTests/AI/AIProviderTests+CodexAppServer.swift
R099	Tests/TinycastTests/AI/AIProviderTests+ReasoningEffort.swift	Tests/LarchcastTests/AI/AIProviderTests+ReasoningEffort.swift
R099	Tests/TinycastTests/AI/AIProviderTests+Settings.swift	Tests/LarchcastTests/AI/AIProviderTests+Settings.swift
R099	Tests/TinycastTests/AI/AIProviderTests+Streams.swift	Tests/LarchcastTests/AI/AIProviderTests+Streams.swift
R092	Tests/TinycastTests/AI/AIProviderTests+ToolServerLaunch.swift	Tests/LarchcastTests/AI/AIProviderTests+ToolServerLaunch.swift
R098	Tests/TinycastTests/AI/AIProviderTests+Tools.swift	Tests/LarchcastTests/AI/AIProviderTests+Tools.swift
R099	Tests/TinycastTests/AI/AIProviderTests.swift	Tests/LarchcastTests/AI/AIProviderTests.swift
R099	Tests/TinycastTests/AI/AIResponsesTests.swift	Tests/LarchcastTests/AI/AIResponsesTests.swift
R098	Tests/TinycastTests/AI/AppleIntelligenceTests.swift	Tests/LarchcastTests/AI/AppleIntelligenceTests.swift
R099	Tests/TinycastTests/AI/ChatMarkdownTests.swift	Tests/LarchcastTests/AI/ChatMarkdownTests.swift
R099	Tests/TinycastTests/AI/OpenCodeCatalogTests.swift	Tests/LarchcastTests/AI/OpenCodeCatalogTests.swift
R098	Tests/TinycastTests/AI/OpenCodeMCPTests.swift	Tests/LarchcastTests/AI/OpenCodeMCPTests.swift
R099	Tests/TinycastTests/AI/PlanUsageTests.swift	Tests/LarchcastTests/AI/PlanUsageTests.swift
R099	Tests/TinycastTests/AI/SyntaxHighlightTests.swift	Tests/LarchcastTests/AI/SyntaxHighlightTests.swift
R099	Tests/TinycastTests/App/SharedStateMirrorTests.swift	Tests/LarchcastTests/App/SharedStateMirrorTests.swift
R099	Tests/TinycastTests/AppleShortcuts/AppleShortcutTests.swift	Tests/LarchcastTests/AppleShortcuts/AppleShortcutTests.swift
R086	Tests/TinycastTests/Backup/BackupArchiveTests.swift	Tests/LarchcastTests/Backup/BackupArchiveTests.swift
R099	Tests/TinycastTests/Backup/RaycastTests+Clipboard.swift	Tests/LarchcastTests/Backup/RaycastTests+Clipboard.swift
R099	Tests/TinycastTests/Backup/RaycastTests.swift	Tests/LarchcastTests/Backup/RaycastTests.swift
R099	Tests/TinycastTests/Backup/SettingsBackupTests.swift	Tests/LarchcastTests/Backup/SettingsBackupTests.swift
R096	Tests/TinycastTests/Calculator/CalcTests+Currency.swift	Tests/LarchcastTests/Calculator/CalcTests+Currency.swift
R099	Tests/TinycastTests/Calculator/CalcTests+Dates.swift	Tests/LarchcastTests/Calculator/CalcTests+Dates.swift
R099	Tests/TinycastTests/Calculator/CalcTests+NumberFormat.swift	Tests/LarchcastTests/Calculator/CalcTests+NumberFormat.swift
R099	Tests/TinycastTests/Calculator/CalcTests+Phrases.swift	Tests/LarchcastTests/Calculator/CalcTests+Phrases.swift
R099	Tests/TinycastTests/Calculator/CalcTests+TimeZones.swift	Tests/LarchcastTests/Calculator/CalcTests+TimeZones.swift
R099	Tests/TinycastTests/Calculator/CalcTests+Units.swift	Tests/LarchcastTests/Calculator/CalcTests+Units.swift
R099	Tests/TinycastTests/Calculator/CalcTests+Wording.swift	Tests/LarchcastTests/Calculator/CalcTests+Wording.swift
R099	Tests/TinycastTests/Calculator/CalcTests.swift	Tests/LarchcastTests/Calculator/CalcTests.swift
R099	Tests/TinycastTests/Calendar/CalendarTests.swift	Tests/LarchcastTests/Calendar/CalendarTests.swift
R098	Tests/TinycastTests/Clipboard/ClipboardCoordinatorTests.swift	Tests/LarchcastTests/Clipboard/ClipboardCoordinatorTests.swift
R099	Tests/TinycastTests/Clipboard/ClipboardSearchTests.swift	Tests/LarchcastTests/Clipboard/ClipboardSearchTests.swift
R099	Tests/TinycastTests/Clipboard/ClipboardSyncTests.swift	Tests/LarchcastTests/Clipboard/ClipboardSyncTests.swift
R099	Tests/TinycastTests/Clipboard/ClipboardTests+Classification.swift	Tests/LarchcastTests/Clipboard/ClipboardTests+Classification.swift
R099	Tests/TinycastTests/Clipboard/ClipboardTests+Colors.swift	Tests/LarchcastTests/Clipboard/ClipboardTests+Colors.swift
R099	Tests/TinycastTests/Clipboard/ClipboardTests.swift	Tests/LarchcastTests/Clipboard/ClipboardTests.swift
R099	Tests/TinycastTests/Clipboard/ClipboardTextTests+Indexer.swift	Tests/LarchcastTests/Clipboard/ClipboardTextTests+Indexer.swift
R099	Tests/TinycastTests/Clipboard/ClipboardTextTests+Store.swift	Tests/LarchcastTests/Clipboard/ClipboardTextTests+Store.swift
R099	Tests/TinycastTests/Clipboard/ClipboardTextTests.swift	Tests/LarchcastTests/Clipboard/ClipboardTextTests.swift
R099	Tests/TinycastTests/Clipboard/ClipboardThumbnailTests.swift	Tests/LarchcastTests/Clipboard/ClipboardThumbnailTests.swift
A	Tests/LarchcastTests/Clipboard/LinkMetadataTests.swift
A	Tests/LarchcastTests/Clipboard/LinkOGImageStoreTests.swift
R099	Tests/TinycastTests/Clipboard/PasteSequenceTests.swift	Tests/LarchcastTests/Clipboard/PasteSequenceTests.swift
R098	Tests/TinycastTests/Clipboard/PasteboardTests.swift	Tests/LarchcastTests/Clipboard/PasteboardTests.swift
R099	Tests/TinycastTests/CloudSync/CloudSyncTests.swift	Tests/LarchcastTests/CloudSync/CloudSyncTests.swift
R099	Tests/TinycastTests/CustomCommands/CustomCommandListTests.swift	Tests/LarchcastTests/CustomCommands/CustomCommandListTests.swift
R097	Tests/TinycastTests/CustomCommands/CustomCommandTests+Runner.swift	Tests/LarchcastTests/CustomCommands/CustomCommandTests+Runner.swift
R099	Tests/TinycastTests/CustomCommands/CustomCommandTests+ScriptImport.swift	Tests/LarchcastTests/CustomCommands/CustomCommandTests+ScriptImport.swift
R099	Tests/TinycastTests/CustomCommands/CustomCommandTests.swift	Tests/LarchcastTests/CustomCommands/CustomCommandTests.swift
R088	Tests/TinycastTests/DeepLinks/DeepLinkTests.swift	Tests/LarchcastTests/DeepLinks/DeepLinkTests.swift
R099	Tests/TinycastTests/DesignSystem/AppearanceTests.swift	Tests/LarchcastTests/DesignSystem/AppearanceTests.swift
R099	Tests/TinycastTests/DesignSystem/FormInputTests.swift	Tests/LarchcastTests/DesignSystem/FormInputTests.swift
R099	Tests/TinycastTests/DesignSystem/InterfaceSizeTests.swift	Tests/LarchcastTests/DesignSystem/InterfaceSizeTests.swift
R097	Tests/TinycastTests/DesignSystem/KeyboardFocusTests.swift	Tests/LarchcastTests/DesignSystem/KeyboardFocusTests.swift
R098	Tests/TinycastTests/DesignSystem/RedactionTests.swift	Tests/LarchcastTests/DesignSystem/RedactionTests.swift
R098	Tests/TinycastTests/DesignSystem/ScrollRevealTests.swift	Tests/LarchcastTests/DesignSystem/ScrollRevealTests.swift
R098	Tests/TinycastTests/Dictation/DictationCueTests.swift	Tests/LarchcastTests/Dictation/DictationCueTests.swift
R091	Tests/TinycastTests/Dictation/DictationFieldTests.swift	Tests/LarchcastTests/Dictation/DictationFieldTests.swift
R098	Tests/TinycastTests/Dictation/DictationInferenceTests.swift	Tests/LarchcastTests/Dictation/DictationInferenceTests.swift
R097	Tests/TinycastTests/Dictation/DictationTests.swift	Tests/LarchcastTests/Dictation/DictationTests.swift
R099	Tests/TinycastTests/Dictation/DictationVolumeTests.swift	Tests/LarchcastTests/Dictation/DictationVolumeTests.swift
R099	Tests/TinycastTests/Dictation/DictationWorkerTests.swift	Tests/LarchcastTests/Dictation/DictationWorkerTests.swift
R099	Tests/TinycastTests/Dictionary/DictionaryTests.swift	Tests/LarchcastTests/Dictionary/DictionaryTests.swift
R099	Tests/TinycastTests/Emoji/EmojiSearchTests.swift	Tests/LarchcastTests/Emoji/EmojiSearchTests.swift
R099	Tests/TinycastTests/Emoji/EmojiTests+Grid.swift	Tests/LarchcastTests/Emoji/EmojiTests+Grid.swift
R099	Tests/TinycastTests/Emoji/EmojiTests.swift	Tests/LarchcastTests/Emoji/EmojiTests.swift
A	Tests/LarchcastTests/Extensions/ExtensionRefreshTests.swift
A	Tests/LarchcastTests/Extensions/ExtensionSocketBridgeTests.swift
R099	Tests/TinycastTests/Extensions/RaycastBackupNoticeTests.swift	Tests/LarchcastTests/Extensions/RaycastBackupNoticeTests.swift
R099	Tests/TinycastTests/FileSearch/FileIndexTests.swift	Tests/LarchcastTests/FileSearch/FileIndexTests.swift
R079	Tests/TinycastTests/FileSearch/FileSearchSessionTests.swift	Tests/LarchcastTests/FileSearch/FileSearchSessionTests.swift
R093	Tests/TinycastTests/FileSearch/FileSearchTests.swift	Tests/LarchcastTests/FileSearch/FileSearchTests.swift
R100	Tests/TinycastTests/Fixtures/AI/codex-app-server-stub.js	Tests/LarchcastTests/Fixtures/AI/codex-app-server-stub.js
R100	Tests/TinycastTests/Fixtures/AI/openai-think-tags.txt	Tests/LarchcastTests/Fixtures/AI/openai-think-tags.txt
R095	Tests/TinycastTests/Fixtures/AI/opencode-server-stub.js	Tests/LarchcastTests/Fixtures/AI/opencode-server-stub.js
R097	Tests/TinycastTests/Fixtures/AI/opencode-stub.js	Tests/LarchcastTests/Fixtures/AI/opencode-stub.js
R100	Tests/TinycastTests/Fixtures/AI/openrouter-cohere-reasoning.txt	Tests/LarchcastTests/Fixtures/AI/openrouter-cohere-reasoning.txt
R100	Tests/TinycastTests/Fixtures/AI/openrouter-gemma.txt	Tests/LarchcastTests/Fixtures/AI/openrouter-gemma.txt
R100	Tests/TinycastTests/Fixtures/AI/openrouter-nemotron-reasoning.txt	Tests/LarchcastTests/Fixtures/AI/openrouter-nemotron-reasoning.txt
R100	Tests/TinycastTests/Fixtures/AI/openrouter-plain.txt	Tests/LarchcastTests/Fixtures/AI/openrouter-plain.txt
A	Tests/LarchcastTests/Fixtures/Clipboard/og-image.png
A	Tests/LarchcastTests/Fixtures/Clipboard/og-stub.js
R100	Tests/TinycastTests/Fixtures/Clipboard/thumbnail-helper.sh	Tests/LarchcastTests/Fixtures/Clipboard/thumbnail-helper.sh
R100	Tests/TinycastTests/Fixtures/Dictation/dictation-worker-stub.js	Tests/LarchcastTests/Fixtures/Dictation/dictation-worker-stub.js
R100	Tests/TinycastTests/Fixtures/MCP/mcp-oauth-stub.js	Tests/LarchcastTests/Fixtures/MCP/mcp-oauth-stub.js
R100	Tests/TinycastTests/Fixtures/MCP/mcp-stub.js	Tests/LarchcastTests/Fixtures/MCP/mcp-stub.js
R100	Tests/TinycastTests/Fixtures/Platform/process-link-peer.js	Tests/LarchcastTests/Fixtures/Platform/process-link-peer.js
R099	Tests/TinycastTests/HotKeys/CalloutTests.swift	Tests/LarchcastTests/HotKeys/CalloutTests.swift
R099	Tests/TinycastTests/HotKeys/HotKeyDispatchTests.swift	Tests/LarchcastTests/HotKeys/HotKeyDispatchTests.swift
R099	Tests/TinycastTests/HotKeys/HotKeyTests.swift	Tests/LarchcastTests/HotKeys/HotKeyTests.swift
R099	Tests/TinycastTests/HotKeys/HyperKeyEngineTests.swift	Tests/LarchcastTests/HotKeys/HyperKeyEngineTests.swift
R099	Tests/TinycastTests/HotKeys/HyperKeyTests+Remapper.swift	Tests/LarchcastTests/HotKeys/HyperKeyTests+Remapper.swift
R099	Tests/TinycastTests/HotKeys/HyperKeyTests.swift	Tests/LarchcastTests/HotKeys/HyperKeyTests.swift
R099	Tests/TinycastTests/Launcher/AppInstallationTests.swift	Tests/LarchcastTests/Launcher/AppInstallationTests.swift
R099	Tests/TinycastTests/Launcher/CompactBarTests.swift	Tests/LarchcastTests/Launcher/CompactBarTests.swift
R099	Tests/TinycastTests/Launcher/FallbackTests.swift	Tests/LarchcastTests/Launcher/FallbackTests.swift
R096	Tests/TinycastTests/Launcher/FavoritesTests.swift	Tests/LarchcastTests/Launcher/FavoritesTests.swift
R097	Tests/TinycastTests/Launcher/FuzzTests.swift	Tests/LarchcastTests/Launcher/FuzzTests.swift
R098	Tests/TinycastTests/Launcher/LauncherFileTests.swift	Tests/LarchcastTests/Launcher/LauncherFileTests.swift
R099	Tests/TinycastTests/Launcher/LauncherSettingsFileTests.swift	Tests/LarchcastTests/Launcher/LauncherSettingsFileTests.swift
R099	Tests/TinycastTests/Launcher/RankingTests.swift	Tests/LarchcastTests/Launcher/RankingTests.swift
R099	Tests/TinycastTests/Launcher/ScopesTests.swift	Tests/LarchcastTests/Launcher/ScopesTests.swift
R099	Tests/TinycastTests/MCP/MCPOAuthTests+Listener.swift	Tests/LarchcastTests/MCP/MCPOAuthTests+Listener.swift
R099	Tests/TinycastTests/MCP/MCPOAuthTests+Network.swift	Tests/LarchcastTests/MCP/MCPOAuthTests+Network.swift
R099	Tests/TinycastTests/MCP/MCPOAuthTests.swift	Tests/LarchcastTests/MCP/MCPOAuthTests.swift
R096	Tests/TinycastTests/MCP/MCPStdioTests.swift	Tests/LarchcastTests/MCP/MCPStdioTests.swift
R098	Tests/TinycastTests/MCP/MCPTests.swift	Tests/LarchcastTests/MCP/MCPTests.swift
R099	Tests/TinycastTests/MenuSearch/MenuSearchTests.swift	Tests/LarchcastTests/MenuSearch/MenuSearchTests.swift
A	Tests/LarchcastTests/Migration/MigrationTests.swift
R099	Tests/TinycastTests/Notes/NotesEditorTests+Commands.swift	Tests/LarchcastTests/Notes/NotesEditorTests+Commands.swift
R099	Tests/TinycastTests/Notes/NotesEditorTests+Layout.swift	Tests/LarchcastTests/Notes/NotesEditorTests+Layout.swift
R099	Tests/TinycastTests/Notes/NotesEditorTests+Mouse.swift	Tests/LarchcastTests/Notes/NotesEditorTests+Mouse.swift
R099	Tests/TinycastTests/Notes/NotesEditorTests+Rendering.swift	Tests/LarchcastTests/Notes/NotesEditorTests+Rendering.swift
R099	Tests/TinycastTests/Notes/NotesEditorTests+Tasks.swift	Tests/LarchcastTests/Notes/NotesEditorTests+Tasks.swift
R099	Tests/TinycastTests/Notes/NotesEditorTests.swift	Tests/LarchcastTests/Notes/NotesEditorTests.swift
R096	Tests/TinycastTests/Notes/NotesTests+Editing.swift	Tests/LarchcastTests/Notes/NotesTests+Editing.swift
R099	Tests/TinycastTests/Notes/NotesTests+Parsing.swift	Tests/LarchcastTests/Notes/NotesTests+Parsing.swift
R099	Tests/TinycastTests/Notes/NotesTests+Reveal.swift	Tests/LarchcastTests/Notes/NotesTests+Reveal.swift
R099	Tests/TinycastTests/Notes/NotesTests+Store.swift	Tests/LarchcastTests/Notes/NotesTests+Store.swift
R097	Tests/TinycastTests/Notes/NotesTests.swift	Tests/LarchcastTests/Notes/NotesTests.swift
R097	Tests/TinycastTests/Palette/ActionMenuSearchTests.swift	Tests/LarchcastTests/Palette/ActionMenuSearchTests.swift
R099	Tests/TinycastTests/Palette/CommandEscapeTapTests.swift	Tests/LarchcastTests/Palette/CommandEscapeTapTests.swift
R099	Tests/TinycastTests/Palette/PaletteEscapeTests.swift	Tests/LarchcastTests/Palette/PaletteEscapeTests.swift
R088	Tests/TinycastTests/Palette/PaletteFilterTests.swift	Tests/LarchcastTests/Palette/PaletteFilterTests.swift
R099	Tests/TinycastTests/Palette/PaletteMenuClickTests.swift	Tests/LarchcastTests/Palette/PaletteMenuClickTests.swift
R099	Tests/TinycastTests/Palette/PaletteNavigationTests.swift	Tests/LarchcastTests/Palette/PaletteNavigationTests.swift
R099	Tests/TinycastTests/Palette/PalettePlacementTests.swift	Tests/LarchcastTests/Palette/PalettePlacementTests.swift
R099	Tests/TinycastTests/Palette/PaletteSelectionTests.swift	Tests/LarchcastTests/Palette/PaletteSelectionTests.swift
R099	Tests/TinycastTests/Palette/PaletteShortcutTests.swift	Tests/LarchcastTests/Palette/PaletteShortcutTests.swift
R099	Tests/TinycastTests/Palette/PaletteTabTests.swift	Tests/LarchcastTests/Palette/PaletteTabTests.swift
R099	Tests/TinycastTests/Platform/ASCIILayoutTests.swift	Tests/LarchcastTests/Platform/ASCIILayoutTests.swift
R099	Tests/TinycastTests/Platform/AppNameTests.swift	Tests/LarchcastTests/Platform/AppNameTests.swift
R099	Tests/TinycastTests/Platform/EntryIconTests.swift	Tests/LarchcastTests/Platform/EntryIconTests.swift
A	Tests/LarchcastTests/Platform/ForkIsolationTests.swift
R099	Tests/TinycastTests/Platform/IconCacheTests.swift	Tests/LarchcastTests/Platform/IconCacheTests.swift
R096	Tests/TinycastTests/Platform/LocalizedResourceTests.swift	Tests/LarchcastTests/Platform/LocalizedResourceTests.swift
R098	Tests/TinycastTests/Platform/PipeFramingTests.swift	Tests/LarchcastTests/Platform/PipeFramingTests.swift
R097	Tests/TinycastTests/Platform/QuickLookPolicyTests.swift	Tests/LarchcastTests/Platform/QuickLookPolicyTests.swift
R099	Tests/TinycastTests/QuickActions/QuickActionTests.swift	Tests/LarchcastTests/QuickActions/QuickActionTests.swift
R099	Tests/TinycastTests/QuickActions/TextDiffTests.swift	Tests/LarchcastTests/QuickActions/TextDiffTests.swift
R099	Tests/TinycastTests/Quicklinks/QuicklinkCoordinatorTests.swift	Tests/LarchcastTests/Quicklinks/QuicklinkCoordinatorTests.swift
R099	Tests/TinycastTests/Quicklinks/QuicklinkTests.swift	Tests/LarchcastTests/Quicklinks/QuicklinkTests.swift
R099	Tests/TinycastTests/Settings/LanguageTests.swift	Tests/LarchcastTests/Settings/LanguageTests.swift
R098	Tests/TinycastTests/Settings/SettingsFileTests.swift	Tests/LarchcastTests/Settings/SettingsFileTests.swift
R091	Tests/TinycastTests/Settings/SettingsHistoryTests.swift	Tests/LarchcastTests/Settings/SettingsHistoryTests.swift
R099	Tests/TinycastTests/Snippets/SnippetsTests+Delivery.swift	Tests/LarchcastTests/Snippets/SnippetsTests+Delivery.swift
R099	Tests/TinycastTests/Snippets/SnippetsTests+Keywords.swift	Tests/LarchcastTests/Snippets/SnippetsTests+Keywords.swift
R077	Tests/TinycastTests/Snippets/SnippetsTests+Markdown.swift	Tests/LarchcastTests/Snippets/SnippetsTests+Markdown.swift
R089	Tests/TinycastTests/Snippets/SnippetsTests+Repository.swift	Tests/LarchcastTests/Snippets/SnippetsTests+Repository.swift
R099	Tests/TinycastTests/Snippets/SnippetsTests+Templates.swift	Tests/LarchcastTests/Snippets/SnippetsTests+Templates.swift
R099	Tests/TinycastTests/Snippets/SnippetsTests+Watching.swift	Tests/LarchcastTests/Snippets/SnippetsTests+Watching.swift
R076	Tests/TinycastTests/Snippets/SnippetsTests.swift	Tests/LarchcastTests/Snippets/SnippetsTests.swift
R096	Tests/TinycastTests/Support/ClipboardIO.swift	Tests/LarchcastTests/Support/ClipboardIO.swift
R100	Tests/TinycastTests/Support/ControlledWaits.swift	Tests/LarchcastTests/Support/ControlledWaits.swift
R100	Tests/TinycastTests/Support/Fixture.swift	Tests/LarchcastTests/Support/Fixture.swift
R097	Tests/TinycastTests/Support/NodeScript.swift	Tests/LarchcastTests/Support/NodeScript.swift
R096	Tests/TinycastTests/Support/ScratchDefaults.swift	Tests/LarchcastTests/Support/ScratchDefaults.swift
R080	Tests/TinycastTests/Support/ScratchDirectory.swift	Tests/LarchcastTests/Support/ScratchDirectory.swift
R098	Tests/TinycastTests/Support/SupportTests.swift	Tests/LarchcastTests/Support/SupportTests.swift
R099	Tests/TinycastTests/SystemActions/MicrophoneMuteTests.swift	Tests/LarchcastTests/SystemActions/MicrophoneMuteTests.swift
R099	Tests/TinycastTests/SystemActions/SystemActionTests.swift	Tests/LarchcastTests/SystemActions/SystemActionTests.swift
R099	Tests/TinycastTests/SystemActions/VolumeTests.swift	Tests/LarchcastTests/SystemActions/VolumeTests.swift
R096	Tests/TinycastTests/Uninstall/UninstallCoordinatorTests.swift	Tests/LarchcastTests/Uninstall/UninstallCoordinatorTests.swift
R097	Tests/TinycastTests/Uninstall/UninstallTests.swift	Tests/LarchcastTests/Uninstall/UninstallTests.swift
R099	Tests/TinycastTests/Updates/UpdateCheckTests.swift	Tests/LarchcastTests/Updates/UpdateCheckTests.swift
R072	Tests/TinycastTests/Updates/UpdatesTests.swift	Tests/LarchcastTests/Updates/UpdatesTests.swift
R098	Tests/TinycastTests/Widgets/FlightTests.swift	Tests/LarchcastTests/Widgets/FlightTests.swift
R099	Tests/TinycastTests/Widgets/WidgetTests.swift	Tests/LarchcastTests/Widgets/WidgetTests.swift
R099	Tests/TinycastTests/WindowManagement/SpaceGestureTests.swift	Tests/LarchcastTests/WindowManagement/SpaceGestureTests.swift
R099	Tests/TinycastTests/WindowManagement/WindowCommandTests+Displays.swift	Tests/LarchcastTests/WindowManagement/WindowCommandTests+Displays.swift
R099	Tests/TinycastTests/WindowManagement/WindowCommandTests+Fuzz.swift	Tests/LarchcastTests/WindowManagement/WindowCommandTests+Fuzz.swift
R099	Tests/TinycastTests/WindowManagement/WindowCommandTests+Memory.swift	Tests/LarchcastTests/WindowManagement/WindowCommandTests+Memory.swift
R099	Tests/TinycastTests/WindowManagement/WindowCommandTests+Sizing.swift	Tests/LarchcastTests/WindowManagement/WindowCommandTests+Sizing.swift
R099	Tests/TinycastTests/WindowManagement/WindowCommandTests.swift	Tests/LarchcastTests/WindowManagement/WindowCommandTests.swift
R099	Tests/TinycastTests/WindowManagement/WindowFileTests.swift	Tests/LarchcastTests/WindowManagement/WindowFileTests.swift
R099	Tests/TinycastTests/WindowManagement/WindowLayoutTests+CustomSizes.swift	Tests/LarchcastTests/WindowManagement/WindowLayoutTests+CustomSizes.swift
R099	Tests/TinycastTests/WindowManagement/WindowLayoutTests+Plan.swift	Tests/LarchcastTests/WindowManagement/WindowLayoutTests+Plan.swift
R099	Tests/TinycastTests/WindowManagement/WindowLayoutTests+Stores.swift	Tests/LarchcastTests/WindowManagement/WindowLayoutTests+Stores.swift
R099	Tests/TinycastTests/WindowManagement/WindowLayoutTests.swift	Tests/LarchcastTests/WindowManagement/WindowLayoutTests.swift
R099	Tests/TinycastTests/WindowManagement/WindowPresetTests.swift	Tests/LarchcastTests/WindowManagement/WindowPresetTests.swift
R099	Tests/TinycastTests/WindowManagement/WindowRoomTests+Plan.swift	Tests/LarchcastTests/WindowManagement/WindowRoomTests+Plan.swift
R099	Tests/TinycastTests/WindowManagement/WindowRoomTests+Stores.swift	Tests/LarchcastTests/WindowManagement/WindowRoomTests+Stores.swift
R099	Tests/TinycastTests/WindowManagement/WindowRoomTests.swift	Tests/LarchcastTests/WindowManagement/WindowRoomTests.swift
R099	Tests/TinycastTests/WindowSwitcher/WindowSwitchTests.swift	Tests/LarchcastTests/WindowSwitcher/WindowSwitchTests.swift
D	Tinycast.xcodeproj/project.pbxproj
D	Tinycast/Assets.xcassets/MenuBarIcon.imageset/thunder.svg
D	Tinycast/Assets.xcassets/WindowModeCompact.imageset/compact.jpg
D	Tinycast/Assets.xcassets/WindowModeExpanded.imageset/expanded.jpg
D	Tinycast/Features/Calculator/Service/CurrencyRateStore.swift
D	Tinycast/Features/CloudSync/Settings/CloudSyncCategoryList.swift
D	Tinycast/Features/CloudSync/Settings/CloudSyncCategoryRow.swift
D	Tinycast/Features/CloudSync/Settings/CloudSyncDevicesSection.swift
D	Tinycast/Features/CloudSync/Settings/CloudSyncSettingsView.swift
D	Tinycast/Features/CloudSync/Settings/CloudSyncStatusLine.swift
D	Tinycast/Platform/AppURLScheme.swift
D	Tinycast/Resources/InfoPlist.xcstrings
D	Tinycast/Resources/RaycastRuntime.generated.js
D	Tinycast/TinycastCloud.entitlements
D	Tinycast/tinycast.icon/Assets/thunder.svg
A	compat/README.md
A	compat/corpus.json
A	compat/results.json
A	docs/COMPATIBILITY.md
A	docs/GOVERNANCE.md
A	docs/INSTALL.md
A	docs/MIGRATION.md
A	docs/PORTING.md
A	docs/PROVENANCE.md
M	docs/README.md
M	docs/architecture.md
A	docs/brand.md
M	docs/development.md
M	docs/features/ai.md
A	docs/features/alfred-import.md
M	docs/features/apple-shortcuts.md
M	docs/features/backup.md
M	docs/features/calculator.md
M	docs/features/calendar.md
M	docs/features/clipboard.md
M	docs/features/custom-commands.md
M	docs/features/deeplinks.md
M	docs/features/dictation.md
M	docs/features/emoji.md
M	docs/features/extensions.md
M	docs/features/file-search.md
M	docs/features/hotkeys.md
M	docs/features/icloud-sync.md
M	docs/features/launcher.md
M	docs/features/mcp.md
M	docs/features/menu-search.md
M	docs/features/notes.md
M	docs/features/palette.md
M	docs/features/quick-actions.md
M	docs/features/quicklinks.md
M	docs/features/raycast-import.md
M	docs/features/settings-file.md
M	docs/features/snippets.md
M	docs/features/support.md
M	docs/features/uninstall.md
M	docs/features/updates.md
M	docs/features/widgets.md
M	docs/features/window-layouts.md
M	docs/features/window-management.md
M	docs/images/icon.png
M	docs/migrations.md
M	docs/not-planned.md
M	docs/release.md
D	docs/screenshot.jpg
M	docs/signing.md
M	docs/standards.md
M	docs/testing.md
M	docs/ui.md
M	project.yml
D	website/.gitignore
A	website/404.html
M	website/README.md
A	website/_headers
A	website/_redirects
A	website/apple-touch-icon.png
A	website/assets/app-icon.png
A	website/assets/mark.svg
A	website/assets/palette-compact.svg
A	website/assets/palette-expanded.svg
A	website/assets/site.css
A	website/assets/site.js
A	website/assets/theme-init.js
A	website/changelog/index.html
A	website/compatibility/index.html
D	website/content/docs/ai/index.md
D	website/content/docs/ai/mcp.md
D	website/content/docs/ai/meta.json
D	website/content/docs/ai/quick-actions.md
D	website/content/docs/extensions/compatibility.md
D	website/content/docs/extensions/customising.md
D	website/content/docs/extensions/index.md
D	website/content/docs/extensions/installing.md
D	website/content/docs/extensions/meta.json
D	website/content/docs/features/apple-shortcuts.md
D	website/content/docs/features/calculator.md
D	website/content/docs/features/calendar.md
D	website/content/docs/features/camera.md
D	website/content/docs/features/clipboard.md
D	website/content/docs/features/dictation.md
D	website/content/docs/features/dictionary.md
D	website/content/docs/features/emoji.md
D	website/content/docs/features/file-search.md
D	website/content/docs/features/icloud-sync.md
D	website/content/docs/features/meta.json
D	website/content/docs/features/navigation.md
D	website/content/docs/features/notes.md
D	website/content/docs/features/rooms.md
D	website/content/docs/features/snippets.md
D	website/content/docs/features/window-layouts.md
D	website/content/docs/features/window-management.md
D	website/content/docs/index.md
D	website/content/docs/install.md
D	website/content/docs/launcher/aliases.md
D	website/content/docs/launcher/commands.md
D	website/content/docs/launcher/fallbacks.md
D	website/content/docs/launcher/favorites.md
D	website/content/docs/launcher/index.md
D	website/content/docs/launcher/meta.json
D	website/content/docs/launcher/quicklinks.md
D	website/content/docs/launcher/system-actions.md
D	website/content/docs/launcher/system-settings.md
D	website/content/docs/launcher/uninstall.md
D	website/content/docs/launcher/widgets.md
D	website/content/docs/meta.json
D	website/content/docs/palette.md
D	website/content/docs/permissions.md
D	website/content/docs/reference/backup.md
D	website/content/docs/reference/deeplinks.md
D	website/content/docs/reference/hotkeys.md
D	website/content/docs/reference/import-from-raycast.md
D	website/content/docs/reference/meta.json
D	website/content/docs/reference/settings.md
D	website/content/docs/reference/shortcuts.md
D	website/content/docs/reference/updates.md
A	website/contributing/index.html
A	website/docs/index.html
D	website/eslint.config.mjs
A	website/favicon-16x16.png
A	website/favicon-32x32.png
A	website/favicon.ico
A	website/favicon.svg
A	website/features/index.html
A	website/imprint/index.html
A	website/index.html
A	website/install/index.html
D	website/next.config.mjs
A	website/og-en.png
A	website/og.png
D	website/package-lock.json
D	website/package.json
D	website/postcss.config.mjs
A	website/privacy/index.html
D	website/public/_headers
D	website/public/activity-monitor.jpg
D	website/public/badges/trending-dark.svg
D	website/public/badges/trending-light.svg
D	website/public/badges/trymacapps.png
D	website/public/badges/usefulshelf-lime.svg
D	website/public/badges/usefulshelf.svg
D	website/public/calculator.jpg
D	website/public/clipboard-history.jpg
D	website/public/desktop.jpg
D	website/public/dictation.jpg
D	website/public/emoji-and-symbols.jpg
D	website/public/favicon.svg
D	website/public/import.png
D	website/public/notes.jpg
D	website/public/og.jpg
D	website/public/quick-actions.jpg
D	website/public/quick-ai.jpg
D	website/public/robots.txt
D	website/public/testimonials/alesmartan.webp
D	website/public/testimonials/alternativeto.webp
D	website/public/testimonials/daniellockyer.webp
D	website/public/testimonials/dingyi.webp
D	website/public/testimonials/fmontes.webp
D	website/public/testimonials/laogui.webp
D	website/public/testimonials/leodev.webp
D	website/public/testimonials/lexrus.webp
D	website/public/testimonials/maxktz.webp
D	website/public/testimonials/sindresorhus.webp
D	website/public/testimonials/tebayoso.webp
D	website/public/wallets/base-qr.svg
D	website/public/wallets/base.svg
D	website/public/wallets/bitcoin-qr.svg
D	website/public/wallets/bitcoin.svg
D	website/public/wallets/bnb-qr.svg
D	website/public/wallets/bnb.svg
D	website/public/wallets/ethereum-qr.svg
D	website/public/wallets/ethereum.svg
D	website/public/wallets/solana-qr.svg
D	website/public/wallets/solana.svg
D	website/redirect/CNAME
A	website/robots.txt
A	website/scripts/check_site.py
A	website/sitemap.xml
D	website/source.config.ts
D	website/src/app/api/search/route.ts
D	website/src/app/changelog/page.tsx
D	website/src/app/docs/[[...slug]]/page.tsx
D	website/src/app/docs/layout.tsx
D	website/src/app/layout.tsx
D	website/src/app/llms.md/docs/[...slug]/route.ts
D	website/src/app/llms.txt/route.ts
D	website/src/app/page.tsx
D	website/src/app/sitemap.ts
D	website/src/app/support/page.tsx
D	website/src/components/badges.tsx
D	website/src/components/changelog.tsx
D	website/src/components/docs-nav-buttons.tsx
D	website/src/components/docs-provider.tsx
D	website/src/components/docs-sidebar-links.tsx
D	website/src/components/feature-screen.tsx
D	website/src/components/features.tsx
D	website/src/components/footer.tsx
D	website/src/components/gallery-lightbox.tsx
D	website/src/components/gallery.tsx
D	website/src/components/hero.tsx
D	website/src/components/nav.tsx
D	website/src/components/providers.tsx
D	website/src/components/search-dialog.tsx
D	website/src/components/site-menu.tsx
D	website/src/components/support.tsx
D	website/src/components/support/checkout-panel.tsx
D	website/src/components/support/choice.ts
D	website/src/components/support/crypto-panel.tsx
D	website/src/components/support/support-flow.tsx
D	website/src/components/support/thank-you.tsx
D	website/src/components/switch.tsx
D	website/src/components/testimonial-card.tsx
D	website/src/components/testimonials-board.tsx
D	website/src/components/testimonials-fold.tsx
D	website/src/components/testimonials.tsx
D	website/src/components/ui/button.tsx
D	website/src/components/ui/command-line.tsx
D	website/src/components/ui/copy-button.tsx
D	website/src/components/ui/feature-icons.ts
D	website/src/components/ui/fumadocs-icons.tsx
D	website/src/components/ui/hash-link.tsx
D	website/src/components/ui/icon-button.ts
D	website/src/components/ui/icon-tile.tsx
D	website/src/components/ui/icon.tsx
D	website/src/components/ui/kbd.tsx
D	website/src/components/ui/link.tsx
D	website/src/components/ui/reveal-on-scroll.tsx
D	website/src/components/ui/reveal-words.tsx
D	website/src/components/ui/scroll-top.tsx
D	website/src/components/ui/section.tsx
D	website/src/components/ui/site-brand.tsx
D	website/src/components/ui/star-count.tsx
D	website/src/components/ui/theme-toggle.tsx
D	website/src/data/changelog.ts
D	website/src/data/features.ts
D	website/src/data/gallery.ts
D	website/src/data/icon-tints.ts
D	website/src/data/migration.ts
D	website/src/data/site.ts
D	website/src/data/support.ts
D	website/src/data/testimonials.ts
D	website/src/fonts/sf-pro-rounded-bold.woff2
D	website/src/fonts/sf-pro-rounded-medium.woff2
D	website/src/fonts/sf-pro-rounded-regular.woff2
D	website/src/index.css
D	website/src/lib/changelog.ts
D	website/src/lib/cn.ts
D	website/src/lib/get-llm-text.ts
D	website/src/lib/github.ts
D	website/src/lib/markdown-url.ts
D	website/src/lib/reveal.ts
D	website/src/lib/source.ts
D	website/src/lib/stars.ts
D	website/src/lib/version.ts
D	website/src/mdx-components.tsx
A	website/support/index.html
D	website/tsconfig.json
D	website/wrangler.jsonc
```
