# Contributing to Larchcast

Thank you for helping Larchcast. This fork is open: anyone may open an issue, start a discussion or
open a pull request. You do not need an invitation, a vouch or an issue approved by a maintainer
before you write code.

Check existing [discussions](https://github.com/AlexanderWillner/larchcast/discussions),
[issues](https://github.com/AlexanderWillner/larchcast/issues) and
[pull requests](https://github.com/AlexanderWillner/larchcast/pulls) first, so you do not duplicate
work already in progress.

Read the [Code of Conduct](CODE_OF_CONDUCT.md) too. Read
[docs/GOVERNANCE.md](docs/GOVERNANCE.md) for how maintainers review and merge changes.

> **Don't hurry your code. Make sure it works well and is well designed. Don't worry about timing.**

## Non-negotiables

- **RAM.** Under 100 MB, always. No feature is worth going over.
- **No leaks.** Leak-test before you submit. Zero leaks, no retain cycles, memory back to baseline
  after the palette closes.
- **Design.** New UI must look like it shipped with the app: spacing, type, radii and motion from the
  existing tokens ([`docs/ui.md`](docs/ui.md)). If you genuinely need a new one, justify it in the PR.
- **No bloat.** Larchcast stays minimal on purpose: quality over quantity. A clean patch can still
  be declined if the feature is not worth its weight, but you do not need permission to propose it.
- **Never break the Non-negotiables** in [`AGENTS.md`](AGENTS.md).

## Setup

- An Apple silicon Mac with macOS 26 or later and Xcode 27. Do the one-time signing setup
  ([`docs/signing.md`](docs/signing.md) §1).
- `open Larchcast.xcodeproj` → ⌘R. Debug builds are their own channel (`Larchcast Dev.app`).
- After editing `project.yml`: `xcodegen generate`, commit the result. No SwiftPM.
- Details: [`docs/development.md`](docs/development.md). Architecture:
  [`docs/architecture.md`](docs/architecture.md). Start at [`docs/`](docs/README.md).

## Before submitting

- **Open an issue if it helps, or just open the PR.** There is no vouch, no approved-issue gate and
  no requirement that an issue exist first. Bug fixes, tests, docs, compatibility fixes and small
  features are welcome as unsolicited pull requests. If you want early feedback on a large change,
  an issue or a discussion is a good place to ask, not a permission step.
- **Sign off every commit with the Developer Certificate of Origin (DCO).** Every commit must
  include `Signed-off-by: Your Name <you@example.com>`, which `git commit -s` adds. The
  [DCO](https://developercertificate.org/) certifies that you wrote the change or have the right to
  submit it. A DCO check runs in CI once the CI gates are enabled.
- **Inbound equals outbound: AGPL-3.0-or-later.** By contributing, you license your contribution
  under the [GNU Affero General Public License v3.0 or later](LICENSE), the same license as the
  project. Larchcast does not use a CLA. The upstream Tinycast contributor agreement
  ([`CONTRIBUTOR_LICENSE_AND_FEEDBACK_AGREEMENT.md`](CONTRIBUTOR_LICENSE_AND_FEEDBACK_AGREEMENT.md))
  stays in the history for attribution only and does not apply to Larchcast.
- **Disclose AI help.** In the PR template's AI usage section, name the tool, the model and how much
  of the work it did: wrote the code, wrote the tests, helped debug, or only autocomplete. "None" is
  a valid answer. You must understand every line and be able to explain it without help from AI.
  Credit AI tools with a `Co-authored-by:` trailer if you want to; Larchcast does not ban AI
  co-authors and has no workflow that rejects them. Unchecked AI output is not welcome: read, test
  and edit everything you send.
- **Run the local checks.** Complete the [definition of done](docs/testing.md#definition-of-done)
  for your change. Bug fixes and features come with a new or updated test that fails without the
  change. Changes in `Model/`, services, stores or other engine code get new cases. Docs-only
  changes check links, commands and `git diff --check`. Brand artwork, notices or website changes
  also run `./Scripts/preflight.sh` (see [`docs/brand.md`](docs/brand.md) and
  [`website/README.md`](website/README.md)).
- **Leak-test and measure memory** when the change can hold memory. Put the numbers in the PR.
- **Actually use the app** with your change in it, on your path and the ones next to it.
- **Rebase on `main`** and keep your commits coherent. PRs merge with a squash merge, so the PR
  title becomes the commit subject on `main`.
- **Fix anything in [`docs/`](docs/) your change makes wrong.**
- **Read your own diff top to bottom before you open the PR.** Most review comments are things the
  author would have caught on a second pass.

## Pull requests

- Any fork may open a pull request. Fork PRs run the same checks and get the same review as branches
  from this repository. The advisory AI reviewer, once enabled, comments on PRs but never approves,
  merges or pushes.
- Fill in the [PR template](.github/PULL_REQUEST_TEMPLATE.md): every section, or say why it does not
  apply.
- Run `git diff --check` against the PR base. Reuse passing checks whose inputs still match. Rerun
  the checks affected by any edits or rebase.
- **Visual change → side-by-side before/after video. Mandatory.** Same window size, same actions.
  An "after"-only clip doesn't count; stills don't substitute.
- Non-visual → say what you tested.
- Include the memory numbers, idle and peak, or say why the change does not need them.
- Flag anything surprising, and any tradeoff you made on purpose.
- **One change per PR.** An unrelated change goes in its own PR. The one exception: files that
  `./Scripts/format.sh` changed with no change in behaviour. List them under "Formatting-only
  changes".
- **No auto-close.** Larchcast does not close PRs or issues automatically for age, missing
  templates, or missing links. Maintainers decide every merge, normally after one review and after
  two reviews for runtime, workflow, release and migration paths.

## Code style

Read [`AGENTS.md`](AGENTS.md) first: the posture, the Non-negotiables and the naming and comment rules
are all there, and they apply to a human contributor exactly as they do to an agent.
[`docs/standards.md`](docs/standards.md) is the full version: architecture, naming, Swift style,
concurrency and the performance budgets. [`docs/ui.md`](docs/ui.md) before any new view or restyle.
Look before "fixing" something that looks wrong; it may be deliberate.

One thing is only about contributing and is not in those docs:

- Behaviour you didn't mean to change, didn't change. Say so explicitly in the PR if it did.

## AI help

AI tools are welcome; sending work you do not understand is not. The rules in short:

- Disclose the tool, model and amount of help in the PR template's AI usage section.
- Understand and stand behind every line. Answer review comments yourself; do not paste a reviewer's
  comment into an AI tool and paste the reply back.
- Write issues, discussions and comments in your own words. AI may help with research, but a human
  reads, checks and edits the text before posting. Using a translator is fine.
- No AI-generated images, icons, videos or audio; media comes from a human or a real screen
  recording.
- Check AI findings before reporting them. A made-up bug or vulnerability report wastes time.
- `Co-authored-by:` trailers naming an AI tool are allowed. They are disclosed help, not a reason to
  reject a PR.

## Spam

No pings, bumps or issue numbers in your fork's commits. The full rules are in the
[Code of Conduct](CODE_OF_CONDUCT.md). Spam, harassment and repeated bad-faith reports are handled
under that policy.

## Bugs

macOS version, Larchcast version + channel, steps, expected vs actual. A recording beats a paragraph.
Use the [bug report form](https://github.com/AlexanderWillner/larchcast/issues/new/choose) or the
[compatibility report form](https://github.com/AlexanderWillner/larchcast/issues/new/choose) for a
Raycast extension problem.

## Security

Not in the issue tracker; see [`SECURITY.md`](SECURITY.md).

## License

[AGPL-3.0-or-later](LICENSE). Contributions are licensed under the same terms. See
[`docs/PROVENANCE.md`](docs/PROVENANCE.md) for upstream attribution and ported-work credit.
