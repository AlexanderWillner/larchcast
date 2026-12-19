---
title: "Read x-led currency codes after an amount (PR #1429)"
labels: ["ported", "bug"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1429 by @Bionik6 (closed, unmerged)
- Plan part: 8 (feature queue)

## Work

Port reading currency codes such as `20 xEUR` after an amount. Currency conversion remains disabled
in this fork until an owned rate service exists, so the parser change must not enable network rates;
add parser tests that fail without it. Credit @Bionik6 and link the source PR.

## Done when

The parser tests pass and the disabled-conversion wording remains accurate.
