---
title: "Show Open Graph previews in clipboard history (PR #1331)"
labels: ["ported", "enhancement"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1331 by @anwarulislam (closed, unmerged)
- Plan part: 8 (feature queue)

## Work

Port Open Graph preview images, titles and descriptions for links in clipboard history. Fetch only
through the project's private ephemeral session with no shared cache, freeze the preview snapshot
before rendering, and add network tests with local stub servers. Credit @anwarulislam and link the
source PR.

## Done when

Previews render from local stub responses, no shared URLSession cache is used, and memory stays
under budget.
