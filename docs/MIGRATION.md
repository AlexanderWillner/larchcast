# Migration from Tinycast, Raycast, Alfred and Pipcast

Larchcast keeps the Raycast runtime and is intended to adopt existing launcher data automatically on
first launch. **Automatic first-launch migration is planned in the migration part and is not built
yet.** Today Larchcast copies nothing at launch; you can import a Raycast export under
**Settings → Backup** and built Raycast extensions under **Settings → Extensions**. This page
describes the target behavior, the rules the migration must follow and what you can do today.

Larchcast never deletes, moves or modifies Tinycast, Raycast, Alfred or Pipcast data. The read-only
list of source locations lives in
[`Larchcast/Platform/LegacyDataLocations.swift`](../Larchcast/Platform/LegacyDataLocations.swift).

## Planned first-run flow

Migration runs after the welcome screen and before the app is ready:

1. Discover supported sources automatically; there is no category picker.
2. Snapshot a source that changes during migration, then copy or adopt what it finds into Larchcast
   paths.
3. Show one summary with counts and conflicts. One confirmation lets executable commands and
   capability switches pass.
4. Record the migration version, sources and results in a marker so it runs once. **Settings → General
   → Re-run migration** runs it again on demand. A failed run leaves existing Larchcast data intact
   and can be retried.

Skipped items are named in the summary, never silently dropped.

## Sources and what migrates

| Source | Where it is found | What migrates |
| ------ | ----------------- | ------------- |
| Tinycast v0.22.0 and earlier | `~/.config/tinycast/settings.json`, `~/.config/tinycast-dev/settings.json`, `~/Library/Application Support/com.abueammar.tinycast*`, newest `.tinycast` backup in Downloads, Desktop or Documents when live data is absent | Settings, hotkeys, favorites, aliases, search scope, snippets, notes, clipboard history, learning, quicklinks, custom folder paths, built extensions and per-extension data (preferences, LocalStorage, cache, accessory picks, OAuth tokens, command metadata) |
| Raycast | Built extensions in `~/.config/raycast/extensions`; newest valid `RAYCFG3` `.rayconfig` export in Downloads, Desktop or Documents; a readable configured script folder | Built extensions copy automatically. Settings, aliases, hotkeys, clipboard history, snippets, quicklinks and notes come from the export. Every Raycast export is encrypted, so the flow shows one passphrase field for that file and then imports automatically; skipped items are reported |
| Alfred | `~/Library/Application Support/Alfred/Alfred.alfredpreferences` or the sync folder named in Alfred's preferences plist | Shortcuts, search scope, snippets, bookmarks, searches, and compatible workflows as custom commands. Plain plists and JSON only; no Keychain read and no passphrase |
| Pipcast and backups | `~/.config/pipcast/settings.json`, the Pipcast support folder, the newest `.pipcast` or `.tinycast` archive found | The same categories as Tinycast; extension data is adopted the same way. A small reader registry lets another launcher be added as one unit |

## Merge rules

- Settings merge field by field.
- Snippets, notes and clipboard entries deduplicate by name and body or text.
- Imported quicklinks merge into the quicklink library.
- Conflicting hotkeys and commands are reported in the summary and are never silently overwritten.
- Capability switches (snippet listening, extensions, calendar, camera preview, quick actions, website
  icons) and executable commands are restored only after the single confirmation.

## What cannot cross bundle ids

- **macOS privacy grants** (Accessibility, Input Monitoring, Screen Recording, Microphone, Camera,
  Contacts, Calendars, Reminders, Automation) belong to a bundle id and cannot move to
  `de.netcee.larchcast.app`. The summary lists the grants to redial, and Larchcast asks when a
  feature first needs one.
- **Keychain items** (AI provider keys, custom AI headers, MCP secrets, installed AI environment)
  belong to the old signing team and cannot be read across teams. The summary lists them for a
  one-step re-entry; Larchcast never reads another app's Keychain items.
- **The login item** is re-registered for Larchcast automatically.

## Manual import today

- **Raycast export** (`Settings → Backup`): pick a `.rayconfig` file; it asks once for the passphrase.
  Originals stay untouched.
- **Built Raycast extensions** (`Settings → Extensions`): import the built extensions you want.
  Extension data is per bundle id; automatic adoption of old extension data arrives with automatic
  migration.
- **Alfred and Pipcast**: not importable by hand yet; the first-launch migration part adds them.

## Tests the migration must pass

Fixtures build Tinycast, Raycast, Alfred and Pipcast sample trees, including empty and corrupt cases.
Tests assert one automatic run, an idempotent re-run, preserved originals, reported conflicts and no
secret reads. A first-launch test runs in a disposable home folder so no real user data is touched.

Privacy details are in [`PRIVACY.md`](../PRIVACY.md).
