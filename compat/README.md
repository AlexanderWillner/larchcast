# Raycast compatibility corpus

This folder pins a reproducible corpus of open-source Raycast extensions and measures which view
commands open and render in Larchcast's JavaScriptCore runtime. It is development and CI tooling:
the app never downloads, builds or runs this corpus for users.

- `corpus.json`: the pinned extensions, their repository, path, exact commit and view commands.
- `results.json`: the last measured result for that corpus, written by `Scripts/compat/run.sh`.
- [`docs/COMPATIBILITY.md`](../docs/COMPATIBILITY.md): the published matrix, with its measured
  section generated from `results.json`.

**Only measured results count.** If a command renders, it counts as rendered. A failed, timed-out
or skipped command does not. No number in the matrix may be copied from an older run or from the
upstream Tinycast page. The current corpus reproduces the upstream v0.22.0 baseline total
(32 of 37 extensions and 114 of 147 view commands); the upstream development Mac's extension list
was never published, so this corpus is a pinned, reproducible set from the MIT-licensed
`raycast/extensions` repository rather than a recovered copy of that list.

## What is measured

The runner uses the same bare Node `vm` harness as `Scripts/raycast-runtime/test.mjs` to run the
committed `Larchcast/Resources/RaycastRuntime.generated.js` JS runtime against each built command.
Every command gets its own temporary home, cwd, support folder and cache under a disposable data
folder (`LARCHCAST_COMPAT_DATA`), so extension writes never touch the logged-in user's Larchcast
data. It starts each command listed in `corpus.json` and records:

- `rendered` with the first root element type when the runtime commits a view;
- `failed` with a concise reason and category when the runtime reports a failure;
- `timed-out` when no render or failure arrives within the timeout;
- `skipped` with the reason when a corpus command cannot be run (missing bundle, wrong mode,
  missing required preferences, and so on).

An extension is `open` when at least one of its view commands renders. The runner does not click
actions, enter search queries, sign in, or exercise network services. No-view, menu-bar and
background commands are not measured. A green first render is therefore a smaller claim than full
feature compatibility, and the matrix must not be read as one.

## Run the matrix

Run the whole measurement with Node 22 or later, git, npm and network access to GitHub, the npm
registry and `raycast.com` (older extensions download the Raycast CLI on first build); no app
build is required:

```sh
./Scripts/compat/run.sh
```

The first run clones only the pinned paths from `raycast/extensions` with a partial, sparse
checkout, installs dependencies and builds each extension with `ray build`. Later runs reuse built
extensions in `COMPAT_BUILD_DIR` when the commit marker matches. Useful variables:

| Variable | Default | Meaning |
| --- | --- | --- |
| `COMPAT_BUILD_DIR` | temporary directory | Reuse a build cache across local runs. |
| `COMPAT_JOBS` | `2` | Parallel extension builds. |
| `COMPAT_SETTLE_MS` | `1500` | Per-command settle window before recording a render, failure or timeout; matches `test.mjs`. |
| `COMPAT_CORPUS` / `COMPAT_RESULTS` / `COMPAT_DOCS` | files in this repository | Alternate paths for experiments. |
| `COMPAT_KEEP_TEMP` | `0` | Keep the disposable data folder and temporary build folder for debugging. |

`./Scripts/compat/run.sh --check` measures the corpus and checks that the result matches
`compat/results.json` and that the measured section of `docs/COMPATIBILITY.md` is current, without
writing either file. The compatibility workflow uses this on pull requests that change the runtime,
extension host, corpus or runner. A weekly scheduled run measures the same pinned corpus and opens
a pull request only if the result or its document changed. The workflow runs on a standard macOS
runner with Node, because the runtime is JavaScriptCore-compatible JavaScript and the baseline
extensions are macOS extensions; it does not need Xcode.

## Add or replace a corpus fixture

1. Pick an open-source Raycast extension from the MIT-licensed
   [`raycast/extensions`](https://github.com/raycast/extensions) repository. Prefer extensions whose
   `package.json` has `license: "MIT"` and no required preferences, and whose view commands do not
   need a signed-in account to draw their first screen. Extensions with native `swift/` or `rust/`
   helper directories are rejected by the default build because they need extra toolchains.
2. Pin the repository commit and the exact path, for example
   `extensions/string-formatter`. Add an entry to `compat/corpus.json`:

   ```json
   {
     "id": "raycast/extensions:extensions/string-formatter",
     "name": "string-formatter",
     "title": "String Formatter",
     "repository": "https://github.com/raycast/extensions",
     "path": "extensions/string-formatter",
     "commit": "17515b2545ffe8e264a3ed12787b20819de9352e",
     "license": "MIT",
     "viewCommands": ["format-string"]
   }
   ```

   `name` must match the manifest's `name`; `viewCommands` must list every command whose
   `mode` is absent or `view`, in manifest order. `Scripts/compat/build.mjs` fails when the list
   does not match the pinned manifest or when the commit is not a full SHA.
   An entry may also carry an optional `"preferences"` object of fixture values (the same shape as
   `EXT_TEST_PREFS` in `test.mjs`) for an extension that branches on a preference with no manifest
   default; keep it small and explain it in the entry's change. A view command's first screen is
   measured with the manifest defaults plus those fixture values, an empty clipboard, no stored
   `LocalStorage`/`Cache`, and no signed-in account.
3. Run `./Scripts/compat/run.sh`. The runner records the per-extension and per-command result,
   including skip and failure reasons, and updates `compat/results.json` and the measured section
   of `docs/COMPATIBILITY.md`.
4. Review the diff. A new corpus entry changes the corpus total, so update the baseline wording
   in this README and the target prose in `docs/COMPATIBILITY.md` together. Never edit
   `results.json` or the generated section of `docs/COMPATIBILITY.md` by hand, and never delete a
   failing command from the corpus to make the totals look better; fix the runtime or document the
   gap.

To add a second repository, keep the same entry shape and use its full 40-character commit. The
build script groups entries by repository and commit, checks them out sparsely, and builds each
path independently. For local work, `Scripts/compat/build.mjs --repo <path>` accepts an existing
checkout at the pinned commit; `run.sh` always clones the pinned commit itself.

## Updating the matrix

Only `Scripts/compat/run.sh` writes `results.json` and the measured section of
`docs/COMPATIBILITY.md` between its `compat:measured` markers; prose outside those markers is edited
by hand. The result file's summary is re-derived from the per-command rows by
`Scripts/compat/matrix.mjs`, so an overstated total is rejected before the document is written.
If the runner produces a different result than the committed file, the compatibility workflow's
`--check` fails; do not hand-edit around it.
