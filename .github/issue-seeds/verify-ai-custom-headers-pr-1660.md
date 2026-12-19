---
title: "Verify custom AI request headers (PR #1660)"
labels: ["ported", "enhancement"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1660 by @yidingww (closed, unmerged)
- Plan part: 8 (feature queue and verification)

## Work

Custom AI request headers are already present in v0.22.0. Verify the behavior with a focused test
(header merge, Keychain storage, excluded from backups), fix any gap found, and record the result in
`docs/PORTING.md`. Credit @yidingww if the code is patched.

## Done when

The verification is recorded with the test command and result; no silent behavior change remains.
