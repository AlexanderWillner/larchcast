---
title: "Invoke quicklink searches by keyword (PR #1371)"
labels: ["ported", "enhancement"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1371 by @AlexanderWillner (closed, unmerged)
- Plan parts: 7 and 8 (quicklink keyword aliases)

## Work

Port invoking quicklink searches by keyword, including aliases imported from old launchers.
Deduplicate imported quicklinks by name and body, and report conflicts instead of overwriting.
Credit @AlexanderWillner and link the source PR.

## Done when

Keyword invocation works with tests, imported aliases merge safely, and `docs/features/quicklinks.md`
is updated.
