---
title: "Use fix-homebrew-depends-on-macos as the Part 11 cask depends_on reference"
labels: ["release", "ported"]
---
## Source and credit

- Branch: `AlexanderWillner/tinycast` `fix-homebrew-depends-on-macos` (`3209150`)
- Plan part: 11 (release feed and casks)

## Work

The branch is Pipcast-branded and carries the cask `depends_on` symbol form and release-isolation
reference. Use it as reference only; do not merge it. Apply the symbol form in the fork's own tap
and casks (`larchcast` and `larchcast@beta`) when Part 11 writes the casks. Credit @AlexanderWillner.

## Done when

The fork's cask files use the `depends_on` symbol form, declare `auto_updates true`, and the
reference branch is not merged.
