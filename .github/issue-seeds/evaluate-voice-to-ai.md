---
title: "Evaluate feat/voice-to-ai: voice to Quick AI, localhost MCP and bearer auth"
labels: ["ported", "runtime"]
---
## Source and credit

- Branch: `AlexanderWillner/tinycast` `feat/voice-to-ai` (`f0c9efc`, 3 commits)
- Plan part: 8 (evaluate)

## Work

The branch adds a localhost MCP server, voice to Quick AI and bearer auth for Codex URL servers.
Review auth, token storage, bind address and privacy before porting any piece. Add fixtures and
tests for whatever lands; document rejected pieces with reasons. Credit @AlexanderWillner.

## Done when

Each piece is ported with tests or explicitly rejected in `docs/PORTING.md` with its security and
privacy reasoning.
