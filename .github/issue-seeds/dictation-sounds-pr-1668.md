---
title: "Add optional dictation start and stop sounds (PR #1668)"
labels: ["ported", "enhancement"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1668 by @kruteev (closed, unmerged)
- Plan part: 8 (feature queue)

## Work

Add the optional start and stop sound toggle for dictation. Cues play unconditionally today. Add
the preference, localize it in every language through `./Scripts/sync-strings.sh`, and test both
toggle states. Credit @kruteev and link the source PR.

## Done when

The toggle works, the strings are translated in all languages, and tests cover on/off behavior.
