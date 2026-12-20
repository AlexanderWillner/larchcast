# Privacy Policy

Larchcast is a free, open-source macOS launcher. It is local-first: there is no account, no telemetry,
no analytics, no advertising, no tracking and no crash-reporting service. The app does
not send your data anywhere unless you enable and use a feature that needs the network.

This policy covers the Larchcast app and its repository. The website at
<https://larchcast.netcee.de> and the netcee.de family are described at
<https://netcee.de/privacy> and <https://netcee.de/datenschutz>; the fork uses those pages as its
privacy notice.

## Data the app stores on your Mac

Larchcast stores what it needs to work locally:

- **Preferences and settings**, in macOS preferences, the optional `~/.config/larchcast/settings.json`
  mirror, and Application Support (`~/Library/Application Support/de.netcee.larchcast*`). That
  includes hotkeys, aliases, snippets, notes, quicklinks, clipboard history, calculator history, launch
  ranking, frequent emoji, AI chat history, MCP server definitions and extension data.
- **Secrets in the login Keychain**, never in settings files or backups: AI provider API keys,
  custom AI request headers, MCP server secrets, OAuth tokens, and the installed-AI environment key.
- **Caches**, in `~/Library/Caches/de.netcee.larchcast*`, for refetchable data such as staged
  updates, icon renders, link preview images and metadata, and the dormant exchange-rate cache.
- **Permissions**, granted by you in macOS System Settings: Accessibility, Input Monitoring, Screen
  Recording, Microphone, Camera, Contacts, Calendars, Reminders, Full Disk Access and Automation are
  requested only when a feature needs them. Larchcast never widens a permission on its own.

The Debug channel (`Larchcast Dev.app`, bundle id `de.netcee.larchcast.app.dev`) keeps its own
preferences, Application Support, caches, login item and permissions, separate from a release install.

## Network features

Larchcast is offline by default. A network request happens only when you use or enable one of these
features:

- **Weather**: MET Norway's location forecast API, credited under CC BY 4.0. Larchcast sends the
  coordinates or place you ask about and a `User-Agent` naming the app version and site; no account
  or API key is needed.
- **AI providers**: requests go directly from your Mac to the provider endpoint you configure, with
  the key you stored in the Keychain. Larchcast does not proxy AI requests through a netcee server.
- **MCP servers**: connections go directly to the server endpoints you add, with the credentials you
  configured.
- **Raycast extensions**: the JavaScriptCore host runs third-party extension code. Extensions can
  reach the network only after you turn extensions on and confirm that capability. Their authors'
  privacy practices apply to what they send.
- **OAuth sign-in** for AI or MCP providers you connect: the provider's own page and policies apply.
- **Updates**: Larchcast checks the GitHub Releases feed for `AlexanderWillner/larchcast` and
  downloads a release only after you ask it to update. GitHub's policies apply to that request.
- **Link previews**: when you select or hover a link in Clipboard History, Larchcast requests that
  page and its Open Graph image directly from the website to show its title, description and
  preview. The website and its image host see your IP address and the app's `User-Agent`. Results
  are cached in `~/Library/Caches/<bundle-id>/LinkOGImages/`. Previews are fetched only on demand,
  never at copy time or for the whole history; favicons are never fetched.
- **Links you open**, such as the changelog, About, support and privacy links in the app.

Disabled in this fork: iCloud sync/CloudKit and the fork-dependent currency-rate and flight-tracker
services. Their code does not contact a server while the corresponding fork switch is off. Raycast
extension store search remains an unofficial endpoint and is only contacted when you use a feature
that needs it.

## Clipboard, notes and backups

Clipboard history, notes, snippets and quicklinks stay on your Mac unless you export or back them up
yourself. Backups and `settings.json` are local files you create; the app's backup rules exclude
secrets and capability-granting switches such as snippet listening and extension execution. Backups
never carry AI keys, custom headers, MCP secrets or Keychain items.

## Migration from other apps

The first-launch migration reads Tinycast, Raycast, Alfred and Pipcast data on your Mac and copies or
adopts it into Larchcast paths. It writes nothing to the original locations. The original data stays
where it is; Larchcast does not change or delete it. Migration never reads another app's Keychain
items and never copies macOS
permission grants; those are listed for you to enter or grant once in Larchcast. See
[`docs/MIGRATION.md`](docs/MIGRATION.md).

## Sharing with third parties

Larchcast has no analytics, advertising or data-broker integration. It shares data only with the
services you configure or use above:

- GitHub, for releases, source, issues and discussions;
- MET Norway, for weather forecasts;
- the AI and MCP providers you configure;
- websites whose links you preview in Clipboard History, and their image hosts;
- Raycast extension sources and endpoints you choose.

Each service handles data under its own privacy policy.

## Your choices and deletion

You can turn features off, clear clipboard history, delete notes, snippets, quicklinks and AI chats,
and remove individual keys in Settings. To delete all Larchcast data, remove the app and these
locations (or use the app's own uninstall feature, which moves files to the Trash):

- `~/Library/Preferences/de.netcee.larchcast*.plist`
- `~/Library/Application Support/de.netcee.larchcast*`
- `~/Library/Caches/de.netcee.larchcast*`
- `~/.config/larchcast` and `~/.config/larchcast-dev`
- the Larchcast items in your login Keychain

Tinycast, Raycast, Alfred and Pipcast data is untouched.

## Changes

This policy is versioned in the repository at [`PRIVACY.md`](PRIVACY.md). Material changes are made
by pull request and noted in the release changes. Questions can go to <info@netcee.de>.

Last updated: 2026-12-20.
