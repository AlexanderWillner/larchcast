---
title: "Show HUDs for scheduled background extension commands (PR #1486)"
labels: ["ported", "runtime", "enhancement"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1486 by @gricials112 (closed, unmerged)
- Plan part: 8 (design call)

## Work

Scheduled background extension commands run silently today while no-view commands show a HUD.
Make the design call, document why, and port HUDs for scheduled runs if they belong. Respect the
rule that an update or HUD never interrupts what the user is doing. Credit @gricials112 and link
the source PR.

## Done when

The design decision is recorded in docs and code, with tests for the chosen behavior.
