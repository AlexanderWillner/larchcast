---
title: "Verify Pipcast palette memory retention fix against v0.22.0"
labels: ["ported", "runtime"]
---
## Source and credit

- Branch: `AlexanderWillner/pipcast` `fix/palette-memory-retention` (`8a911a6`)
- Plan part: 8 (verify)

## Work

The palette retention behavior is already refactored in v0.22.0. Verify with the existing leak and
memory checks, skip the branch if nothing remains, and record the evidence in `docs/PORTING.md`.
Credit @AlexanderWillner if a gap is found and patched.

## Done when

The verification is recorded with measurements and no duplicate refactor is merged.
