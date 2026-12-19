---
title: "Relaunch when Homebrew upgrades the app (PR #1534)"
labels: ["ported", "enhancement", "release"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1534 by @Mr-Sunglasses (closed, unmerged)
- Plan part: 8 (feature queue)

## Work

Port the relaunch when Homebrew upgrades the app from inside itself, with tests for the Homebrew
path and the normal quit path. Keep casks `auto_updates true` and do not break the updater's own
trust checks. Credit @Mr-Sunglasses and link the source PR.

## Done when

The Homebrew upgrade path relaunches the new copy and a test fails without the change;
`docs/features/updates.md` is updated.
