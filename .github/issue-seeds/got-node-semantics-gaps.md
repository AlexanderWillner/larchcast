---
title: "Fix five got Node-semantics gaps in the Raycast runtime"
labels: ["runtime", "compatibility", "ported"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/issues/1592 by @twiceyuan
- Plan part: 9 (runtime compatibility wave)

## Work

Fix the five gaps that break `got`-based extensions (repro: Lark Documents):

1. `EventEmitter.prependOnceListener`.
2. `ClientRequest.end` overloads with `encoding`, callback and `finish` emission.
3. `Readable.read` when paused.
4. `_pull` with `highWaterMark` zero.
5. `stream.pipeline` `instanceof` and `pipe`.

Add fixtures that fail without each fix and credit @twiceyuan in the PR.

## Done when

The `got` repro passes, the new fixtures pass, and the compatibility matrix is rerun only after a
measured run.
