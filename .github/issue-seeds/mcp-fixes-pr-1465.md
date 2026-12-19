---
title: "Port MCP fixes: wire-name lookup, handshake, stream HTTP and fallbacks"
labels: ["runtime", "compatibility", "ported"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1465 by @gricials112 (closed, unmerged)
- Plan part: 9 (runtime compatibility wave)

## Work

Audit what v0.22.0 already covers and port the missing pieces: route MCP servers by wire-name
lookup, negotiate the handshake, stream HTTP, fall back to HTTP+SSE, and import from clipboard.
Keep credentials in the login Keychain and never send keys to an upstream server. Add fixtures that
fail without each change.

## Done when

The missing MCP paths work with fixtures and tests, the port credits @gricials112 and links the
source PR, and `MODIFICATIONS.md` records the changed files.
