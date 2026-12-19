# Maintainers

Larchcast is maintained by at least two people. Maintainers have write access to the repository and
decide merges. Contributors do not need a maintainer's permission to open an issue, start a
discussion or open a pull request.

| Maintainer | GitHub | Focus |
| ---------- | ------ | ----- |
| Alexander Willner | [@AlexanderWillner](https://github.com/AlexanderWillner) | Lead maintainer; release signing and notarization, security reports, repository administration, website |
| Mortada Sarheed | [@mSarheed](https://github.com/mSarheed) | Co-maintainer; Raycast runtime, extension host, compatibility and migration review |

Both maintainers are listed in [`.github/CODEOWNERS`](.github/CODEOWNERS). The file is the
authoritative list of code owners for runtime, workflow, release and migration paths.

## What maintainers do

- Review pull requests and decide merges. One maintainer review is normal. **Two maintainer reviews
  are required for the Raycast runtime, extensions, workflows, release tooling and migrations.**
- Keep `main` building and tested, and run the release process in [`docs/release.md`](docs/release.md).
- Enforce the [Code of Conduct](CODE_OF_CONDUCT.md) and handle private reports under
  [`SECURITY.md`](SECURITY.md).
- Triage issues and discussions. Triage is not a gate: an unsolicited issue or PR stays open until a
  maintainer reviews it or a reason is written in the thread. There is no auto-close.
- Keep contributor credit and upstream attribution accurate in [`docs/PROVENANCE.md`](docs/PROVENANCE.md).

## Decisions

- Maintainers decide by consensus, with the lead maintainer breaking a tie if needed.
- The advisory AI reviewer comments on issues and pull requests. It never approves, merges, pushes or
  closes anything, and a maintainer makes every merge decision.
- Nobody merges their own change without review unless it is an emergency fix to a broken release;
  the merge is recorded in the open so another maintainer can review it afterwards.
- PRs are squash-merged. `main` is protected and linear; direct pushes are reserved for release
  recovery by a maintainer.
- A new maintainer is added by a pull request that names them, with agreement from both existing
  maintainers shown in the thread. A maintainer who steps down is removed by a pull request that
  keeps at least two maintainers listed.
- Changes to this file, [`docs/GOVERNANCE.md`](docs/GOVERNANCE.md) and
  [`.github/CODEOWNERS`](.github/CODEOWNERS) need both maintainers' review.
- Private matters can be sent to <info@netcee.de>.
