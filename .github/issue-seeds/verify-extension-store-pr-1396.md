---
title: "Verify native Raycast-style extension store (PR #1396)"
labels: ["ported", "compatibility"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1396 by @domainus (closed, unmerged)
- Plan part: 8 (verification)

## Work

The extension store is present in v0.22.0. Verify its behavior and record the result in
`docs/PORTING.md`. Keep GitHub and local extension install first-class; the Raycast Store search
endpoint stays unofficial and must never be required for a feature. Credit @domainus.

## Done when

Verification is recorded with its test or manual evidence; no claim implies the store endpoint is
official.
