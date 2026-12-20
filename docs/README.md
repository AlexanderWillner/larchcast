# Larchcast documentation

Start with [`AGENTS.md`](../AGENTS.md) at the repo root. It is the short version, and it links here for
anything that needs more than a line.

Each document below has one job and one trigger: the change that obliges you to edit it. A document that
contradicts the code is a defect, so fix it in the commit that made it wrong.

| Document                           | Covers                                                                                                  | Edit it when                                    |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------- |
| [architecture.md](architecture.md) | How the app is wired: the layers, who owns what, the windows, the Observation model, the folder tree    | a layer boundary, an owner, or the tree changes |
| [standards.md](standards.md)       | How code here is written: posture, naming, style, concurrency, performance budgets, comments            | a convention changes, or a check is added       |
| [testing.md](testing.md)           | How to verify a change: the definition of done, the test suite, purity checks, budgets, the manual sweep | a suite moves, or a budget changes             |
| [development.md](development.md)   | The local loop: setup, build, dev channel, editor, format/lint, generated data                          | the local toolchain changes                     |
| [install.md](INSTALL.md)           | How a user installs Larchcast: requirements, release and Homebrew paths, source build, first launch  | an install path changes                          |
| [migration.md](MIGRATION.md)       | Automatic and manual migration from Tinycast, Raycast, Alfred and Pipcast; merge rules and limits       | migration sources or behavior change             |
| [compatibility.md](COMPATIBILITY.md) | Raycast extension compatibility: measured matrix status, targets, known unsupported APIs, test layers | a compatibility wave or measurement changes      |
| [governance.md](GOVERNANCE.md)     | Open participation rules, review and merge policy, roles, decisions, repository settings and work queue | a governance or repository rule changes          |
| [release.md](release.md)           | How a build reaches a user: packaging, PR review, releases, the Homebrew casks                          | the pipeline changes                            |
| [provenance.md](PROVENANCE.md)     | Upstream attribution, AGPL notices, ported PR authors and credit, captain branches and porting rules    | a port or credit changes                         |
| [porting.md](PORTING.md)           | Feature-queue decisions: what was ported, verified or rejected, with reasons and checks              | a queue item is ported, verified or rejected    |
| [signing.md](signing.md)           | The local self-signed identity, the release Developer ID and notary secrets                             | the signing setup changes                       |
| [ui.md](ui.md)                     | The design system: tokens, panel chrome, row grammar, glass, dialogs and HUDs                           | a token or a presentation rule changes          |
| [brand.md](brand.md)               | Original Larchcast mark, icon channels, palette, sources, generation and website brand assets           | icon, brand asset, palette or generation changes |

## Features

One document per feature, covering its invariants and internals. A few span more than one source
folder: `palette.md` covers `Larchcast/Palette/`, `backup.md` covers two. Every one of them **must**
open with an `## Invariants` section; read it before changing anything in that area.

[palette](features/palette.md) ·
[launcher](features/launcher.md) ·
[widgets](features/widgets.md) ·
[AI providers and chat](features/ai.md) ·
[quick actions](features/quick-actions.md) ·
[clipboard](features/clipboard.md) ·
[calculator](features/calculator.md) ·
[calendar](features/calendar.md) ·
[camera](features/camera.md) ·
[emoji](features/emoji.md) ·
[dictionary](features/dictionary.md) ·
[file search](features/file-search.md) ·
[menu search](features/menu-search.md) ·
[notes](features/notes.md) ·
[snippets](features/snippets.md) ·
[quicklinks](features/quicklinks.md) ·
[Apple Shortcuts](features/apple-shortcuts.md) ·
[hotkeys](features/hotkeys.md) ·
[deeplinks](features/deeplinks.md) ·
[navigation](features/navigation.md) ·
[window management](features/window-management.md) ·
[window layouts](features/window-layouts.md) ·
[rooms](features/window-rooms.md) ·
[custom commands](features/custom-commands.md) ·
[uninstall](features/uninstall.md) ·
[backup](features/backup.md) ·
[settings file](features/settings-file.md) ·
[iCloud sync](features/icloud-sync.md) ·
[Raycast import](features/raycast-import.md) ·
[Raycast extensions](features/extensions.md) ·
[updates](features/updates.md) ·
[support](features/support.md)

## Contributing and community

[`CONTRIBUTING.md`](../CONTRIBUTING.md) covers the DCO sign-off, AGPL-3.0-or-later inbound terms, tests
and AI help disclosure. [`CODE_OF_CONDUCT.md`](../CODE_OF_CONDUCT.md) is Contributor Covenant 2.1.
[`SECURITY.md`](../SECURITY.md) covers private vulnerability reports; [`SUPPORT.md`](../SUPPORT.md)
lists the support channels and [`MAINTAINERS.md`](../MAINTAINERS.md) lists the maintainers.
[`PRIVACY.md`](../PRIVACY.md) describes what the app stores and which network features contact which
services.
