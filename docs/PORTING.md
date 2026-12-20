# Porting decisions and verification

This file records the Part 8 feature-queue decisions and what was verified against the Larchcast
base (`v0.22.0`). Upstream PRs and branches were read from patches or cached branches; none was
merged. Credits are also in [PROVENANCE.md](PROVENANCE.md).

## Snippet tags and tag filtering

**Decision:** ported from [abue-ammar/tinycast#1538](https://github.com/abue-ammar/tinycast/pull/1538)
by [@Risengan](https://github.com/Risengan).

- `SnippetTag` stores a trimmed name and one of seven label colours. Identity is the
  Unicode-precomposed, lowercased name, so `Work` and `  work ` are one tag; `unique` and
  `proposed` dedupe and pick an unused colour deterministically.
- Snippet markdown frontmatter gains an optional `tags` JSON array of `{name, color}` objects.
  Files without it load with no tags, so existing snippets need no migration. Malformed tags fail
  parse with the source path, like every other invalid frontmatter value.
- `SnippetsStore` builds the tag inventory from enabled snippets. The browser filter matches any
  selected tag; the editor adds chips, suggestions and a pending name, and both the palette header
  and `⌘P` menu expose the filter.
- Backups carry the markdown bytes, so tags travel in the snippets category. Backup coverage is
  pinned by `backupArchivePreservesSnippetTagsAndExistingUntaggedFiles`.
- The upstream tag tests were adapted to Swift Testing; storage, filtering, editor suggestions,
  frontmatter round-trip and backup are covered in `SnippetsTests`.
- `docs/features/snippets.md` documents the tag invariant, frontmatter shape and filter controls.

## Open Graph previews

**Decision:** ported from [abue-ammar/tinycast#1331](https://github.com/abue-ammar/tinycast/pull/1331)
by [@anwarulislam](https://github.com/anwarulislam). Website icons remain not planned.

- `LinkMetadataParser` is Foundation-only: it recognises direct image URLs, prefers Open Graph
  fields over Twitter and HTML fallbacks, decodes entities, resolves relative URLs and ignores
  script, comment and `javascript:` content.
- `LinkOGImageStore` is injectable and owned per instance in production by `LinkOGImageStore.shared`.
  It fetches only through its own ephemeral `URLSession` with `urlCache = nil`, caches metadata in
  memory and under `Caches/<bundle-id>/LinkOGImages/`, keeps decoded bitmaps in a bounded
  `ThumbnailCache`, and drops preview-tier bitmaps on palette dismissal. A second store pointed at
  the same directory reads the disk cache without a request.
- `ClipboardView` shows link thumbnails, a preview stage and title/description rows.
  `LinkPreviewStage` and `ClipboardInfoSection` load into `@State` snapshots before rendering, and
  `ClipboardCoordinator` adds Copy Title and Copy Description.
- `LinkOGImageStoreTests` drives a loopback Node stub (`Fixtures/Clipboard/og-stub.js`) and checks
  the rendered metadata and image, the request counts through memory and disk cache, direct-image
  and metadata-only pages, the 404 path, `urlCache == nil` and preview purge. `LinkMetadataTests`
  covers parser edge cases and `ClipboardItem.webURL`.
- `docs/features/clipboard.md` records the fetch and cache invariant, and `PRIVACY.md` and the website
  privacy page disclose the on-demand page and image request and its cache.
- Favicons for links stay in [not-planned.md](not-planned.md): their host privacy and extra request
  cost are not worth it when the Open Graph image already previews the page.

## DigUp content matches

**Decision:** ported from [abue-ammar/tinycast#1525](https://github.com/abue-ammar/tinycast/pull/1525)
by [@Livvux](https://github.com/Livvux), after a dependency audit.

- **Audit:** [DigUp](https://github.com/ARahim3/DigUp) (bundle `com.abdurrahim.DigUp`) is a public,
  non-archived macOS search app under the MIT licence. Its source adds no copyleft obligation to
  Larchcast, and Larchcast bundles no DigUp code: it only locates an installed copy's
  `Contents/Helpers/digup` through Launch Services. The licence and the lack of archived status
  were checked at the repository above on 2026-12-20.
- Larchcast still creates no content index, history or query cache. Filenames come from the existing
  Spotlight index; contents come only from DigUp's own index and its exclusions.
- A typed, non-empty query starts the helper after filename rows publish. The filter maps onto
  DigUp's kinds; Folders and Archives start no process. Results are capped at 40 helper hits and
  20 appended rows, hidden and ignored paths are dropped, only regular files survive, and
  cancellation terminates the helper. Absence or a failed run yields no rows and no error.
- `FileSearchTests` covers filter mapping and JSON parsing; `FileSearchSessionTests` covers appending
  beneath filename rows without duplicates, dropping stale content matches and cancellation.
  `docs/features/file-search.md` gained the content-match invariant and section.

## x-led currency codes

**Decision:** verified already present in the base; no code change.

The base already has the tokenizer rule that leaves an `x`-led word alone when `CalcCurrency.byName`
names it (and keeps `xor` as the operator), plus the adapted currency tests for `400K xof in €`,
`400k XOF to €`, `10 xof x 2`, `100 xrp to usd` and `-100 xrp`. Currency conversion stays disabled
in this fork (`ForkFeatures.currencyConversionEnabled = false`), and the tests assert the
cache-only conversion output where the offline path applies. Credit to
[@Bionik6](https://github.com/Bionik6) for
[abue-ammar/tinycast#1429](https://github.com/abue-ammar/tinycast/pull/1429).

## Homebrew upgrade relaunch

**Decision:** ported from
[abue-ammar/tinycast#1534](https://github.com/abue-ammar/tinycast/pull/1534) by
[@Mr-Sunglasses](https://github.com/Mr-Sunglasses).

- `BundleReplacementPolicy` compares the running bundle identity (bundle ID, version, build) with
  the installed copy. It keeps running when nothing changed or our own installer is mid-swap, waits
  while a Homebrew process is a descendant or a readiness blocker exists, and only then relaunches.
- `BundleReplacementMonitor` watches the bundle's folder, not the bundle inode, debouncing Homebrew's
  move-out/move-in rename pair. `DescendantProcessScanner` reports live child executable paths so a
  running `brew` upgrade is never quit mid-install.
- `UpdateCoordinator.installedCopyChanged()` re-asks readiness, checks the copy's signature seal
  before launching, and relaunches through the existing `relaunch()` path. `AppCore` starts the
  monitor only on the self-updating channel.
- `UpdatesTests` cover the Homebrew path, wait states, identity mismatch, own-install suppression
  and the normal quit path. `docs/features/updates.md` describes the monitor. No updater trust
  check was weakened; cask `auto_updates` declarations are untouched.

## Dictation start and stop sounds

**Decision:** verified already present in the base; no code change.

`AppSettings.dictationPlaysSounds` exists, `DictationSettingsView` exposes Play sounds,
`DictationCoordinator` gates `DictationCueRunner` on it, and `DictationFieldTests` cover on and off.
The setting is translated in every catalog language. Credit to
[@kruteev](https://github.com/kruteev) for
[abue-ammar/tinycast#1668](https://github.com/abue-ammar/tinycast/pull/1668).

## Clipboard number slots

**Decision:** verified compliant with [not-planned.md](not-planned.md); no net change.

Number shortcuts belong to Favorites in the launcher and to pinned Clipboard entries only. The
Clipboard store and screen keep `pinnedItem(at:in:filter:)` / `activatePinned(at:)`, count only
visible pins, and show digits only beside them; the documentation still says so. The settings
search scope likewise does not bind number-row chords to its rows. Credit to the captain's
`AlexanderWillner/pipcast` branch `feat/palette-number-slots` (`0a14712`) for the reference
implementation.

## Settings search scope

**Decision:** ported from the captain's `AlexanderWillner/pipcast` branch
`feat/settings-search-scope` (`e76e955`, authored in `mSarheed/pipcast`).

- `SettingsSearchCatalog.scopeResults(for:limit:)` makes a bare `?` list every pane once and `?text`
  search rows and panes through the normal ranking.
- `SettingsSearchScreen` is a `PaletteScreen` for the launcher's `?` scope. Enter opens Settings on
  the chosen tab and row; Escape, history and footer behavior stay with the palette because the
  mode remains launcher.
- `RootPaletteView` routes a leading `?` query to the screen when the mode is launcher. Settings
  anchors and rows stay claimed; `Scripts/check-settings-search.js` passes.
- `SettingsHistoryTests.scopeBareQueryBrowsesPanes` and `scopeSearchFindsRows` cover pane browse
  and row search. Credit to the captain and branch author.

## Scheduled background command HUD

**Decision:** ported with a narrow feedback rule from
[abue-ammar/tinycast#1486](https://github.com/abue-ammar/tinycast/pull/1486) by
[@gricials112](https://github.com/gricials112).

- A scheduled or background `no-view` launch previously dropped every feedback call. The chosen
  rule: explicit `showHUD` shows the HUD, and a settled `showToast` or `updateToast` falls back to
  one HUD with `title — message`. An animated toast stays silent until it settles, so progress
  nobody is watching never fires on a timer. Menu-bar refresh ticks stay fully silent.
- `ExtensionRefreshPolicy.backgroundHUD` is the pure decision; `ExtensionHostBridge` routes
  background feedback through it and returns a toast id for `showToast`, so a later style update
  can surface. `ExtensionMenuBarHost` allows HUDs only for background `no-view` commands.
- HUDs never open the palette or a dialog, so an update or HUD does not interrupt the user's
  current task. `ExtensionRefreshTests` covers the HUD text, animated suppression, empty payloads
  and non-feedback calls. `docs/features/extensions.md` records the rule.

## Voice to Quick AI, localhost MCP and bearer auth

Branch `AlexanderWillner/tinycast` `feat/voice-to-ai` (`850deda`, `8359f76`, `f0c9efc`) was
reviewed piece by piece.

**Ported:** the **Ask AI** dictation destination. `DictationDestination.askAI` sends the finished
transcript to Quick AI through `AppCore`'s existing `quickAICoordinator.ask` closure; it never
pastes or copies. It is shown and accepted only while `settings.aiEnabled` is on, and otherwise
refused with "Turn on AI to dictate questions". No new endpoint, credential or background process
is added, so the user's existing AI settings and consent govern the data. Tests:
`askAIDestinationSendsTranscriptToQuickAIWithoutPastingOrCopying` and
`askAIDestinationRefusesWhenAIIsDisabled` in `DictationFieldTests`. Credit to
[@AlexanderWillner](https://github.com/AlexanderWillner).

**Rejected:** the localhost MCP server (`TinycastMCPServer`, port 4932), the built-in
`TinycastTools` (`launcher_search` and `launcher_run`) and Basic/bearer auth for Codex URL servers.

- The server added a new long-lived TCP listener to the app, reachable by any local process. Its
  plaintext loopback HTTP carried Basic auth (base64 of username and password) or the same password
  as a bearer token. That password had to be generated, stored and also copied into client launch
  configuration, creating a new credential surface with no TLS story.
- The built-in tools let a model run launcher entries (apps, quicklinks, window commands, Apple
  Shortcuts and extension commands). The branch granted them with one chat-wide `Allow This Chat`
  grant rather than the existing per-call ask for untrusted tools; after that grant, the model
  could invoke actions repeatedly without the user confirming each run, despite the tool
  description promising confirmation.
- The branch prevented backups from enabling the tool flag, which was good, but the architecture
  still conflicts with the project's own rules: MCP is off by default, untrusted servers ask per
  call, and new listening sockets and credentials need a concrete user need. None of the rejected
  pieces is required for voice-to-AI, which reuses the app's existing AI path. The branch remains
  unmerged upstream and available if a future task designs a safer transport with per-call consent
  and scoped tokens.

## Already present or checked branches

| Item | Result |
| ---- | ------ |
| [abue-ammar/tinycast#1660](https://github.com/abue-ammar/tinycast/pull/1660) — AI custom headers (@yidingww) | Present in the base: `AIRequestHeaders`, connection editor storage and `AIProviderTests+Catalog` cover replacement, validation and empty headers. No change. |
| [abue-ammar/tinycast#1396](https://github.com/abue-ammar/tinycast/pull/1396) — extension store (@domainus) | Present in the base: `ExtensionStorePanel`, `ExtensionStoreResponse` and `ExtensionStoreClient`; the store remains the unofficial endpoint and is credited in `PROVENANCE.md`. No change. |
| [abue-ammar/tinycast#1255](https://github.com/abue-ammar/tinycast/pull/1255) — iCloud Sync (@abue-ammar) | Present but disabled in the fork: `ForkFeatures.cloudSyncEnabled = false`, no iCloud entitlement, no iCloud settings pane. No change. |
| `AlexanderWillner/tinycast` `fix/issue-1389` — fstat read fix | Present in the base: `ExtensionNodeShims` probes with `O_NONBLOCK`, classifies with `fstat`, and `ExtensionHostBridge` shares `targetURL(for:)`. No change. |
| `AlexanderWillner/tinycast` `feat/dictation-live-insertion` | Present in the base and covered by the existing dictation suites. No change. |
| `AlexanderWillner/pipcast` `fix/palette-memory-retention` | Ported the closure change from `b8f8fc4`: `ExtensionShortcutKeys` resolves the active extension command at fire time instead of capturing the render's screen snapshot. `docs/features/palette.md` notes the retention rule. |
| `AlexanderWillner/tinycast` `rfc/address-row-by-digit` | Not ported and not in the queue. It gives every visible row a bare `⌘`-digit and moves favorites and pins to `⌥⌘`, which contradicts [not-planned.md](not-planned.md). |
