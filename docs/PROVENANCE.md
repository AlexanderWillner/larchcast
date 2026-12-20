# Provenance and attribution

Larchcast is a modified version of **Tinycast** by Abue Ammar.

## Upstream

- Source: <https://github.com/abue-ammar/tinycast>
- Base: tag `v0.22.0`, commit `9b36e135d26c1a3c446012e0ca9d372408fa0c94`
- License: GNU Affero General Public License v3.0 or later (`AGPL-3.0-or-later`)
- Fork copyright: **Copyright (C) 2026 Alexander Willner**
- Modification date of this fork base: 2026-12-19

The upstream copyright and licence are preserved in [`LICENSE`](../LICENSE). Third-party material
and notices are in [`NOTICE.md`](../NOTICE.md). Changed areas and the changed-file list per release
are in [`MODIFICATIONS.md`](../MODIFICATIONS.md), as required by the AGPL. Upstream names and links
appear only for attribution, migration and provenance; Larchcast implies no endorsement by Tinycast
or Raycast and reuses no upstream logos or artwork.

Releases publish `<Name>-<version>-source.tar.gz` (Larchcast source) next to the binary, and the
tag stays public. The AGPL notices (`LICENSE`, `NOTICE.md`, `MODIFICATIONS.md`) are bundled in the
app and are not removed from source distributions.

## Contribution licensing (inbound = outbound)

- Larchcast contributions are licensed under **AGPL-3.0-or-later**, the same terms as the project.
- Every commit must carry a **Developer Certificate of Origin** sign-off (`Signed-off-by`, added by
  `git commit -s`). See [`CONTRIBUTING.md`](../CONTRIBUTING.md).
- Larchcast has **no CLA**. Upstream's
  [`CONTRIBUTOR_LICENSE_AND_FEEDBACK_AGREEMENT.md`](../CONTRIBUTOR_LICENSE_AND_FEEDBACK_AGREEMENT.md)
  is kept in history for attribution and is marked not applicable to Larchcast. Upstream PRs that
  came under that agreement were submitted under AGPL-3.0-or-later-compatible terms; see the credit
  rules below.

## Ported PRs and work queue credit

The work queue comes from `mSarheed/pipcast` issue #55, PRs #53 and #58, the captain's branches and
the upstream Tinycast PRs listed there. All upstream Tinycast PRs below were checked on
2026-12-19 and are **closed and unmerged** upstream. Port from patches or branches with credit;
never merge upstream `main`.

| Source | Author | Title | Planned work | Credit and provenance |
| ------ | ------ | ----- | ------------ | --------------------- |
| [mSarheed/pipcast#53](https://github.com/mSarheed/pipcast/pull/53) | [@AlexanderWillner](https://github.com/AlexanderWillner) | fix(extensions): add a TCP client to the net shim | Part 6 (runtime port) | Captain-owned; branch `AlexanderWillner:fix/extension-net-tcp-socket`, 3 commits, 12 files, +1308/-21. Credit Alexander Willner. |
| [mSarheed/pipcast#58](https://github.com/mSarheed/pipcast/pull/58) | [@AlexanderWillner](https://github.com/AlexanderWillner) | fix(notes): restart nested ordered lists at 1 | Part 6 (runtime port) | Captain-owned; branch `AlexanderWillner:fix/notes-nested-numbering`, fixes issue #57. Credit Alexander Willner. |
| [abue-ammar/tinycast#1592](https://github.com/abue-ammar/tinycast/issues/1592) | [@twiceyuan](https://github.com/twiceyuan) | got-based extensions break on 5 Node-semantics gaps (Lark Documents repro) | Part 9 (runtime compatibility wave) | Bug report and repro credit: twiceyuan. Fixed with fixtures. |
| [abue-ammar/tinycast#1465](https://github.com/abue-ammar/tinycast/pull/1465) | [@gricials112](https://github.com/gricials112) | MCP: route by wire-name lookup, negotiate handshake, stream HTTP, fall back to HTTP+SSE, import from clipboard | Part 9 | Closed unmerged. Credit gricials112; port missing pieces with tests. |
| [abue-ammar/tinycast#1464](https://github.com/abue-ammar/tinycast/pull/1464) | [@gricials112](https://github.com/gricials112) | Implement AI.ask, AI.Model and canAccess(AI) on the user's Settings → AI routes | Part 9 | Closed unmerged. Credit gricials112; keep keys on configured routes only. |
| [abue-ammar/tinycast#1660](https://github.com/abue-ammar/tinycast/pull/1660) | [@yidingww](https://github.com/yidingww) | Add custom request headers to AI API connections | Part 8 (verify; present in v0.22.0) | Closed unmerged. Verify existing behavior and mark in `PORTING.md`; credit yidingww if patched. |
| [abue-ammar/tinycast#1534](https://github.com/abue-ammar/tinycast/pull/1534) | [@Mr-Sunglasses](https://github.com/Mr-Sunglasses) | Relaunch when Homebrew upgrades Tinycast from inside Tinycast | Part 8 | Closed unmerged. Credit Mr-Sunglasses; port with Homebrew relaunch tests. |
| [abue-ammar/tinycast#1668](https://github.com/abue-ammar/tinycast/pull/1668) | [@kruteev](https://github.com/kruteev) | Add optional start and stop sounds for Dictation | Part 8 | Closed unmerged. Credit kruteev; add the setting toggle and tests. |
| [abue-ammar/tinycast#1538](https://github.com/abue-ammar/tinycast/pull/1538) | [@Risengan](https://github.com/Risengan) | Add snippet tags and tag filtering | Part 8 | Closed unmerged. Credit Risengan; port with tests. |
| [abue-ammar/tinycast#1372](https://github.com/abue-ammar/tinycast/pull/1372) | [@AlexanderWillner](https://github.com/AlexanderWillner) | RFC: import setup from Alfred preferences | Parts 7 and 8 (Alfred reader, migration) | Closed unmerged upstream; captain's branch `feat/alfred-import` (`a38dfd5`, 7 commits) feeds Part 7. Credit Alexander Willner. |
| [abue-ammar/tinycast#1371](https://github.com/abue-ammar/tinycast/pull/1371) | [@AlexanderWillner](https://github.com/AlexanderWillner) | RFC: invoke quicklink searches by keyword | Parts 7 and 8 | Closed unmerged upstream; captain-owned. Credit Alexander Willner. |
| [abue-ammar/tinycast#1429](https://github.com/abue-ammar/tinycast/pull/1429) | [@Bionik6](https://github.com/Bionik6) | Read x-led currency codes after an amount | Part 8 | Closed unmerged. Credit Bionik6; port with tests. |
| [abue-ammar/tinycast#1331](https://github.com/abue-ammar/tinycast/pull/1331) | [@anwarulislam](https://github.com/anwarulislam) | Show Open Graph preview image, title, and description for links in clipboard history | Part 8 | Closed unmerged. Credit anwarulislam; port with tests. |
| [abue-ammar/tinycast#1525](https://github.com/abue-ammar/tinycast/pull/1525) | [@Livvux](https://github.com/Livvux) | Add DigUp content matches to Search Files | Part 8 | Closed unmerged. Credit Livvux; audit DigUp dependency and licence before porting. |
| [abue-ammar/tinycast#1486](https://github.com/abue-ammar/tinycast/pull/1486) | [@gricials112](https://github.com/gricials112) | Show HUDs from scheduled background extension commands | Part 8 (design call) | Closed unmerged. Credit gricials112; decide and document the HUD behavior. |
| [abue-ammar/tinycast#1396](https://github.com/abue-ammar/tinycast/pull/1396) | [@domainus](https://github.com/domainus) | Add a native Raycast-style extension store | Part 8 (verify) | Closed unmerged; present in v0.22.0. Credit domainus. Store search stays unofficial. |
| [abue-ammar/tinycast#1255](https://github.com/abue-ammar/tinycast/pull/1255) | [@abue-ammar](https://github.com/abue-ammar) | Add iCloud Sync | Part 8 (verify; CloudSync disabled in fork) | Closed unmerged; present in v0.22.0 with CloudSync off until an own container exists. Credit Abue Ammar. |

### Captain's branches

Branches in `AlexanderWillner/tinycast` and `AlexanderWillner/pipcast` were audited for the same work
queue. Where a port lands, the PR or commit credits the branch and its author, and
`MODIFICATIONS.md` records the changed files.

| Repository and branch | Tip | Plan mapping |
| --------------------- | --- | ------------ |
| `AlexanderWillner/tinycast` `feat/alfred-import` | `a38dfd5` | Alfred reader and import step; feeds automatic migration in Part 7 |
| `AlexanderWillner/tinycast` `feat/voice-to-ai` | `f0c9efc` | Evaluate in Part 8: localhost MCP server, voice to Quick AI, bearer auth; needs auth and privacy review |
| `AlexanderWillner/tinycast` `feat/dictation-live-insertion` | `cabb780` | Verify in Part 8; already present in v0.22.0, skip if verified, record in `PORTING.md` |
| `AlexanderWillner/tinycast` `rfc/address-row-by-digit` | `048c85d` | Not ported: conflicts with the pinned-and-favorites-only number-slot rule; recorded in `PORTING.md` |
| `AlexanderWillner/tinycast` `fix/issue-1389` | `2dbc9af` | Verify in Part 8; fstat read fix present in v0.22.0, skip if verified, record in `PORTING.md` |
| `AlexanderWillner/tinycast` `fix-homebrew-depends-on-macos` | `3209150` | Part 11 reference only (Pipcast-branded cask `depends_on` symbol form); no merge |
| `AlexanderWillner/pipcast` `feat/palette-number-slots` | `0a14712` | Part 8 |
| `AlexanderWillner/pipcast` `feat/settings-search-scope` | `e76e955` | Part 8 |
| `AlexanderWillner/pipcast` `feat/tinycast-switch` | `9154061` | Part 7 (automatic Tinycast/Pipcast migration) |
| `AlexanderWillner/pipcast` `fix/palette-memory-retention` | `8a911a6` | Verify in Part 8; closure fix from `b8f8fc4` ported and recorded in `PORTING.md` |
| `AlexanderWillner/pipcast` `docs/agents-contributing` | `1444afe` | Part 3 (this governance work): AGENTS points outside contributors at CONTRIBUTING; commit-style rule simplified |

The ready-to-create issue files for these items are in
[`.github/issue-seeds/`](../.github/issue-seeds/); `Scripts/seed-issues.sh` creates them after the
repository exists. Decisions, rejected pieces and verification for Part 8 are recorded in
[`PORTING.md`](PORTING.md).

## Porting rules

- Credit the author by GitHub handle in the PR description, the commit when appropriate, and the
  entry here. Link the source PR or issue. Never imply the author endorses Larchcast.
- Upstream PRs were closed unmerged under upstream's CLA, which grants an AGPL-3.0-or-later-compatible
  licence. **Confirm each author's permission where the provenance is unclear, or reimplement the
  change.** Do not copy code whose provenance is unclear.
- The captain owns PRs #53 and #58 on `mSarheed/pipcast` and the branches in
  `AlexanderWillner/tinycast` and `AlexanderWillner/pipcast`.
- Port from patches or branches, never merge upstream `main`. Upstream removed the JavaScriptCore
  runtime (#2143) and deletes legacy Raycast data at launch (#2144); the runtime guard rejects both.
- Every port adds tests that fail without the change and updates [`MODIFICATIONS.md`](../MODIFICATIONS.md).
- Never publish a compatibility result that a run did not measure; see
  [`docs/COMPATIBILITY.md`](COMPATIBILITY.md).

## Reports and verification

Checked on 2026-12-19: upstream `v0.22.0` at `9b36e135`; `mSarheed/pipcast` issue #55, PRs #53 and
#58; the listed upstream PRs (all closed, unmerged); the branch tips listed above. Every PR and issue
number in this document belongs to the repository linked beside it.
