# Compatibility

Larchcast keeps Tinycast's JavaScriptCore Raycast extension runtime and the extension host under
`Larchcast/Features/Extensions/` (80 source files) with `Scripts/raycast-runtime/` (28 files). Keeping
Raycast extensions working is the main reason this fork exists. This page records what is measured,
what is targeted, and what is not supported.

## Measurement status

No compatibility matrix has been measured inside this repository yet. The compatibility harness is a
separate approved part: it pins a corpus of 37 open-source extensions with exact commit SHAs and 147
view commands, runs it against a disposable app profile, and writes `compat/results.json` and this
page. **Never publish a compatibility number that a run did not measure.**

The upstream audit recorded the baseline that the first harness run must reproduce:

| Measure | Baseline to reproduce | Target after the runtime fixes |
| ------- | --------------------- | ------------------------------ |
| Extensions open and render | 32 / 37 | 34 / 37 |
| View commands render | 114 / 147 | at least 125 / 147 |

The target follows the planned TCP `net` shim, notes nested-numbering fix and the `got`/MCP wave.
Until the harness runs, treat both rows as the recorded plan, not as measurements of this build.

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
| L4 Compatibility corpus | Pinned 37 extensions and 147 view commands on a disposable profile | Schedule and runtime/corpus changes |

Every runtime fix adds a fixture that fails without it. The matrix is measured again after every
compatibility wave; see [`docs/testing.md`](testing.md) for the suite and
[`docs/PROVENANCE.md`](PROVENANCE.md) for the ports feeding the target.

## Reporting a compatibility problem

Use the compatibility report issue form with the extension name, version, source and the command
that failed. A report does not need prior approval, and an unsupported API listed above is not a
bug unless the extension worked before or the docs claim support. Current evidence and gaps are
reported plainly; an unsupported extension stays documented here until a measured run shows it
working.
