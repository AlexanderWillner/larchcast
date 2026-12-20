# Alfred import

Automatic migration reads an `Alfred.alfredpreferences` package: the folder Alfred keeps its whole
configuration in, reachable at **Alfred → Preferences → Advanced → Reveal in Finder** and named
`Alfred.alfredpreferences` inside `~/Library/Application Support/Alfred/` or inside the sync folder
Alfred was pointed at. Nothing is decrypted and no Keychain is read. The files are plain
`prefs.plist`s, JSON and scripts.

## Invariants

- **The newest `preferences/local/<id>` profile wins.** Alfred keeps a Mac's own settings under
  `preferences/local/<id>`, one folder per package sync, and writes the current Mac's folder last.
  The reader overlays that one profile onto the global `preferences/`, which is what Alfred itself
  resolves to. Two profiles written in the same second resolve by folder name, so a flattened copy
  of a package still imports deterministically.
- **Nothing is written to the package.** Reads use `Data(contentsOf:)` and directory listings only.
- **Snippets are rewritten into our template syntax.** Alfred writes `{date:yyyy-MM-dd}`, the engine
  reads `format=`, so the tests expand the result with the real `SnippetTemplateEngine`.
- **A folder missing a default search template is reported by name.** Alfred's built-in searches
  store only a keyword; the URL template lives inside Alfred. Skipped searches appear in the
  migration summary rather than being guessed at.
- **The reader stays platform-free.** `AlfredPreferencesReader` and the four mappers use
  Foundation only, so tests exercise them without the app running a window or engine.

## Package layout

| Path | Holds |
| --- | --- |
| `preferences/<feature>/prefs.plist` | the synced settings |
| `preferences/local/<id>/…` | one Mac's own overrides |
| `snippets/<Collection>/<name> [<uid>].json` | one snippet per file, plus the collection's `info.plist` |
| `remote/pages/pages.data`, `<uid>.data` | the web-bookmark pages and their items |
| `preferences/features/websearch/prefs.plist` | `customSites`, the searches added by the user |
| `preferences/features/websearch/<site>/prefs.plist` | one keyword per built-in search |
| `workflows/user.workflow.<uid>/info.plist` | one workflow's graph |

**Clipboard history is not in the package.** Alfred keeps it in
`~/Library/Application Support/Alfred/Clipboard History/`, so there is nothing to import. Alfred
also has no window management or favourites list in the package.

## Mapping

| Alfred | Larchcast |
| --- | --- |
| `hotkey/prefs.plist` → `default`, `features/clipboard/prefs.plist` → `hotkey` | palette chord and `CommandID.clipboardHistory` |
| `features/defaultresults/prefs.plist` → `scope` | `searchScopes`, normalized and deduplicated |
| `snippets/**/*.json` | snippets with the collection's keyword prefix and suffix applied |
| `remote/pages/*.data`, `customSites`, `features/websearch/<site>/` | quicklinks; a search keyword becomes the quicklink's alias |
| `workflows/*/info.plist` | compatible workflows as custom commands with their chord |

**A chord** is a Carbon key code plus raw `CGEventFlags`, whose bits sit eight above the Carbon ones;
`key: -1` is Alfred's unset value. A bare key needs a commanding modifier here, bar function keys.
`string` is layout-dependent and never read.

**Snippets** are one file per snippet. A collection's `info.plist` carries the keyword prefix and
suffix wrapped around every keyword typed into it; `preferences/workflows/trigger/snippet` is
Alfred's workflow snippet trigger, not a collection, and is ignored. Alfred placeholders are
translated: `{date:FORMAT}` and `{date -7d:FORMAT}` become `format=` and `offset=`, `{clipboard:2}`
becomes `offset=`, `{clipboard:uppercase}` becomes a modifier, and the four named date styles become
the system patterns they stand for. `{query}` and `{selectedText}` need no change.

**Bookmarks** are `remote.alfred.openurl` items of every page. Alfred's other page items open files,
run system commands or drive iTunes and are skipped. A bookmark with an empty label is named after
its host.

**Searches** come in two shapes. `customSites` carries its own URL. Built-in searches store only a
keyword, so `AlfredQuicklinkImport.defaultSearches` holds the known URL templates keyed by folder
name. `{query}` is rewritten to `{argument}` using the shared quicklink helper.

**Workflows** come over only when the graph is one runnable script: not disabled, exactly one keyword
or hotkey trigger, that trigger reaching exactly one Run Script node whose language is Alfred's own
bash with the script inline. Everything else is counted in the migration summary. `{query}` becomes
`"${1}"` and the command declares the argument; occurrences inside quotes are skipped. A workflow's
hotkey becomes the command's chord.

## Layout

`AlfredPreferencesReader` walks the package and returns `AlfredImport.Result`, which holds mapped
domain values only. Each feature owns its mapping: `AlfredSnippetImport`, `AlfredQuicklinkImport`,
`AlfredWorkflowImport` and `AlfredHotkeyImport`. `AlfredMigrationReader` turns that result into a
migration payload, and `MigrationApplier` merges it through the same confirmation as the other
sources. The reader was ported from the `feat/alfred-import` branch by Alexander Willner with
credit in [`docs/PROVENANCE.md`](../../docs/PROVENANCE.md).
