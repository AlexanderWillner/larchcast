---
title: "Port PR #53: add a TCP client to the Raycast net shim"
labels: ["runtime", "compatibility", "ported"]
---
## Source and credit

- Source: https://github.com/mSarheed/pipcast/pull/53 by @AlexanderWillner (captain-owned)
- Branch: `AlexanderWillner:fix/extension-net-tcp-socket` (3 commits, 12 files, +1308/-21)
- Plan part: 6 (runtime port)

## Work

Port the TCP client for the Raycast extension host: `net.Socket`, `createConnection`/`connect`,
`isIP`/`isIPv4`/`isIPv6`, `SocketAddress` and `BlockList`, with the Swift `ExtensionSocketBridge`
and its session-scoped teardown. Keep `tls` refused and serving sockets out of scope. Add JS
fixtures and Swift tests that fail without the change, and update the extension docs.

## Done when

The TCP extension and notes repro pass, all 180 existing JS fixture checks stay green, and the
commit or PR credits @AlexanderWillner and links the source PR.
