# Compatibility

Larchcast keeps Tinycast's JavaScriptCore Raycast extension runtime and the extension host under
`Larchcast/Features/Extensions/` (80 source files) with `Scripts/raycast-runtime/` (28 files). Keeping
Raycast extensions working is the main reason this fork exists. This page records what is measured,
what is targeted, and what is not supported.

## Measurement status

The pinned compatibility corpus in [`compat/`](../compat/README.md) measures real open-source
extensions at exact commits against the committed runtime in a disposable data folder.
**Never publish a compatibility number that a run did not measure.**

<!-- compat:measured:start -->
**32 of 37 extensions are open and 114 of 147 view commands render.**

The pinned corpus in [`compat/corpus.json`](../compat/corpus.json) contains 37 open-source Raycast extensions at exact commits in the MIT-licensed `raycast/extensions` repository. It measures view commands only: 147 commands, of which 114 rendered, 33 failed, 0 timed out and 0 were skipped.

The upstream Tinycast v0.22.0 compatibility page recorded 32 of 37 extensions and 114 of 147 view commands for its unpublished development-Mac set. This pinned corpus reproduces those totals. Every number here comes from `compat/results.json` for this run, never from that page. No-view, menu-bar and background commands are not measured, and a rendered first screen does not test actions, search input, sign-in flows or network services.

## Measured extensions

| Extension | Commit | View commands | Rendered | Result |
| --------- | ------ | ------------- | -------- | ------ |
| AI Code Namer (`ai-code-namer`) | `17515b2545ff` | 9 | 9 | open |
| Arc (`arc`) | `17515b2545ff` | 6 | 6 | open |
| Base64 to File (`base64-to-file`) | `17515b2545ff` | 1 | 1 | open |
| Beeper Desktop (`beeper`) | `17515b2545ff` | 6 | 0 | unsupported-api |
| Bit Parser (`bit-parser`) | `17515b2545ff` | 1 | 1 | open |
| BoltAI (`boltai`) | `17515b2545ff` | 3 | 3 | open |
| ChainScope (`chainscope`) | `17515b2545ff` | 7 | 7 | open |
| Chmod Lookup (`chmod-lookup`) | `17515b2545ff` | 1 | 1 | open |
| Choose a License (`choose-a-license`) | `17515b2545ff` | 1 | 1 | open |
| Deduplicator (`deduplicator`) | `17515b2545ff` | 1 | 1 | open |
| Golden Ratio (`golden-ratio`) | `17515b2545ff` | 2 | 2 | open |
| Percentage Calculator (`percentage-calculator`) | `17515b2545ff` | 1 | 1 | open |
| Plexamp (`plexamp`) | `17515b2545ff` | 7 | 7 | open |
| QRdx (`qrdx-raycast`) | `17515b2545ff` | 5 | 5 | open |
| Ratio Calculator (`ratio-calculator`) | `17515b2545ff` | 1 | 1 | open |
| AniMe (`raycast-anime`) | `17515b2545ff` | 5 | 5 | open |
| Raycast Arcade (`raycast-arcade`) | `17515b2545ff` | 6 | 6 | open |
| Raycast Explorer (`raycast-explorer`) | `17515b2545ff` | 5 | 5 | open |
| Reading Time (`reading-time`) | `17515b2545ff` | 1 | 1 | open |
| Reassign (`reassign`) | `17515b2545ff` | 5 | 0 | javascript-error |
| Search Browser (`search-browser`) | `17515b2545ff` | 5 | 5 | open |
| SendAI (`send-ai`) | `17515b2545ff` | 13 | 0 | unsupported-api |
| Spell (`spell`) | `17515b2545ff` | 1 | 1 | open |
| String Formatter (`string-formatter`) | `17515b2545ff` | 1 | 1 | open |
| Sublime (`sublime`) | `17515b2545ff` | 6 | 0 | unsupported-api |
| Tabletop Dice Roller (`tabletop-dice-roller`) | `17515b2545ff` | 1 | 1 | open |
| Tailscale (`tailscale`) | `17515b2545ff` | 7 | 7 | open |
| Teak (`teak-raycast`) | `17515b2545ff` | 7 | 7 | open |
| Time (`time`) | `17515b2545ff` | 1 | 1 | open |
| Twelfth (`twelfth`) | `17515b2545ff` | 3 | 0 | unsupported-api |
| Unify Path Separator (`unify-path-separator`) | `17515b2545ff` | 1 | 1 | open |
| Uptime (`uptime`) | `17515b2545ff` | 1 | 1 | open |
| URL Designer (`url-designer`) | `17515b2545ff` | 1 | 1 | open |
| WIMSTA Body Calculators (`wimsta`) | `17515b2545ff` | 7 | 7 | open |
| Window Layouts (`window-layouts`) | `17515b2545ff` | 5 | 5 | open |
| Xcode (`xcode`) | `17515b2545ff` | 12 | 12 | open |
| XKCD Password Generator (`xkcd-password-generator`) | `17515b2545ff` | 1 | 1 | open |

## Commands that did not render

| Extension | Command | Status | Reason |
| --------- | ------- | ------ | ------ |
| `beeper` | `chat` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `beeper` | `unread-chats` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `beeper` | `awaiting-reply` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `beeper` | `contacts` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `beeper` | `search-messages` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `beeper` | `list-accounts` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `reassign` | `agenda` | failed | `javascript-error` TypeError: (0 , en.open) is not a function |
| `reassign` | `add` | failed | `javascript-error` TypeError: (0 , gn.open) is not a function |
| `reassign` | `ask` | failed | `javascript-error` TypeError: (0 , Me.open) is not a function |
| `reassign` | `inbox` | failed | `javascript-error` TypeError: (0 , Me.open) is not a function |
| `reassign` | `search` | failed | `javascript-error` TypeError: (0 , oe.open) is not a function |
| `send-ai` | `buy-token` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `transfer-spl` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `get-wallet` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `sell-token` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `get-token-overview` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `get-trending-tokens` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `get-portfolio` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `create-dca` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `create-limit-order` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `show-limit-orders` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `show-dca-orders` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `launch-token` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `send-ai` | `transaction-history` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `sublime` | `save-link` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `sublime` | `save-file` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `sublime` | `search-library` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `sublime` | `search-collections` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `sublime` | `see-related` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `sublime` | `save-text` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `twelfth` | `today` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `twelfth` | `search-products` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
| `twelfth` | `projects` | failed | `unsupported-api` Error: "harness: no async stub for oauth.getTokens" |
<!-- compat:measured:end -->

The target after the planned runtime fixes is 34 / 37 extensions and at least 125 / 147 view
commands. A target is a goal, not a measurement: it counts only once a measured run confirms it.

## Run the matrix

```sh
./Scripts/compat/run.sh          # build the pinned corpus, measure it, update results and this page
./Scripts/compat/run.sh --check  # measure and fail when the committed result or this section changed
```

The runner builds the pinned extensions from `raycast/extensions` at the commits in
[`compat/corpus.json`](../compat/corpus.json), runs every view command in a disposable data folder
with the same Node `vm` harness as `Scripts/raycast-runtime/test.mjs`, and records each render,
failure, timeout or skip reason. It is development and CI tooling: the app never downloads, builds
or runs this corpus for users. See [`compat/README.md`](../compat/README.md) for the corpus format,
environment variables and how to add a fixture.

## Known unsupported APIs

These Raycast APIs remain unsupported or deliberately refused in the first beta:

- **AI**: `AI.ask`, `AI.Model` and `canAccess` support arrives with the compatibility wave; a key is
  never sent to an upstream server.
- **BrowserExtension**: unsupported.
- **WindowManagement**: unsupported.
- **TLS**: `tls` still refuses (an inert `TLSSocket` exists for module import compatibility).
- **Raw TCP**: a TCP client (`net.Socket`, `createConnection`, `SocketAddress`, `BlockList`) is
  planned; until it lands, `net` resolves and throws on use. Serving sockets stay out of scope.
- **Streaming HTTP**: the bridge answers a request with the whole body at once; server-sent events,
  network-level progress and backpressure are out of reach.
- **Raycast Store search**: the search endpoint is unofficial. GitHub and local install remain
  first-class paths and are never degraded to push the store.

The full API table lives in [`docs/features/extensions.md`](features/extensions.md).

## Test layers

| Layer | What it checks | When |
| ----- | -------------- | ---- |
| L1 JS fixtures | `node Scripts/raycast-runtime/fixtures.mjs`, `modules-fixtures.mjs`, `oauth-fixtures.mjs` (180 checks) | Every PR |
| L2 Swift tests | `xcodebuild test` on the `Larchcast` scheme (`LarchcastTests`) | Every PR |
| L3 Guards | Required runtime files and markers, no removal/cleanup commits (#2143, #2144), no upstream identity outside attribution, no StoreKit/App Store/payment code, branding and docs preflight | Every PR |
| L4 Compatibility corpus | Pinned 37 extensions and 147 view commands on a disposable profile | PRs touching runtime, corpus or runner; weekly schedule; manual dispatch |

Every runtime fix adds a fixture that fails without it. The matrix is measured again after every
compatibility wave; see [`docs/testing.md`](testing.md) for the suite and
[`docs/PROVENANCE.md`](PROVENANCE.md) for the ports feeding the target.

## Reporting a compatibility problem

Use the compatibility report issue form with the extension name, version, source and the command
that failed. A report does not need prior approval, and an unsupported API listed above is not a
bug unless the extension worked before or the docs claim support. Current evidence and gaps are
reported plainly; an unsupported extension stays documented here until a measured run shows it
working.
