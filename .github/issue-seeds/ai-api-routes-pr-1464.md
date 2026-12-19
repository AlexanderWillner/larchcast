---
title: "Port AI.ask, AI.Model and canAccess on user AI routes"
labels: ["runtime", "compatibility", "ported"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1464 by @gricials112 (closed, unmerged)
- Plan part: 9 (runtime compatibility wave)

## Work

Implement `AI.ask`, `AI.Model` and `canAccess(AI)` against the user's configured Settings → AI
routes. Keep API keys in the Keychain and never send a key to an upstream server. Add fixtures that
fail without each API and document the remaining unsupported cases.

## Done when

The three APIs pass their fixtures and tests, the port credits @gricials112 and links the source PR,
and the compatibility documentation is updated from a measured run.
