---
title: "Import Alfred preferences and map search keywords"
labels: ["ported", "migration", "enhancement"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1372 by @AlexanderWillner (closed, unmerged)
- Branch: `AlexanderWillner/tinycast` `feat/alfred-import` (`a38dfd5`, 7 commits)
- Plan parts: 7 (automatic migration) and 8 (quicklink keyword aliases)

## Work

Port the Alfred reader and onboarding import step as one migration reader in Part 7, and the
search-keyword-to-alias mapping. Read plain plists and JSON only; never read the Keychain and never
ask for a passphrase. Use fixtures for normal, empty and corrupt Alfred preferences trees.

## Done when

Alfred shortcuts, search scope, snippets, bookmarks, searches and compatible workflows migrate
automatically or are reported as skipped; tests prove one run, idempotency and preserved originals.
Credit @AlexanderWillner and link the source PR and branch.
