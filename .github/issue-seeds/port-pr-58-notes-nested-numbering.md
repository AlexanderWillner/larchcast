---
title: "Port PR #58: restart nested ordered lists at 1"
labels: ["ported", "bug"]
---
## Source and credit

- Source: https://github.com/mSarheed/pipcast/pull/58 by @AlexanderWillner (captain-owned)
- Branch: `AlexanderWillner:fix/notes-nested-numbering` (1 commit), fixes issue #57
- Plan part: 6 (runtime port)

## Work

Fresh nested ordered-list counters start at 1 while a top-level run keeps its first number. Port the
1-commit fix in `NoteMarkdownEditing.renumbering(around:)`, update the notes renumbering
expectations, and add a test that fails on the old behavior.

## Done when

The notes test fails without the fix and passes with it; credit @AlexanderWillner and link the source
PR. The compatibility doc and `MODIFICATIONS.md` record the change.
