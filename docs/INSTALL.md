# Install Larchcast

Larchcast is a free, open-source macOS launcher for Apple silicon Macs, distributed outside the Mac
App Store. There is no App Store target, no StoreKit, no in-app purchase and no payment code.

## Requirements

- An Apple silicon Mac (arm64) running macOS 26 or later.
- For source builds: Xcode 27, [XcodeGen](https://github.com/yonaskolb/XcodeGen), and for lint
  `swiftlint` (`brew install swiftlint`). Node is needed only for generated data and some local checks.
- Network access is not required to run the app. Weather, AI providers, MCP servers, Raycast
  extensions and update checks reach the network only when you enable or use them.

## Install from a release

The fork's own signed, notarized releases and Homebrew tap are set up by the release pipeline; no
Homebrew cask has been published yet. When the first beta is published, the intended install paths
are:

```sh
# Stable
brew tap AlexanderWillner/larchcast
brew install --cask larchcast

# Beta (side by side with stable)
brew install --cask larchcast@beta
```

Direct downloads (signed and notarized DMG, updater ZIP, signature and AGPL source archive) will be
published on the fork's GitHub Releases page:
<https://github.com/AlexanderWillner/larchcast/releases>.

Casks declare `auto_updates true`: the app updates itself from its own GitHub release feed, and
Homebrew does not fight or roll back that update. The Dev channel (`de.netcee.larchcast.app.dev`)
never updates itself.

## Build from source

This is the working install path until the release pipeline and cask are published.

```sh
git clone https://github.com/AlexanderWillner/larchcast.git
cd larchcast
./Scripts/check-branding.sh
xcodegen generate
xcodebuild -project Larchcast.xcodeproj -scheme Larchcast -configuration Debug \
  -derivedDataPath build/DerivedData build
```

The Debug build produces `Larchcast Dev.app` with bundle id `de.netcee.larchcast.app.dev`. It is
self-signed with `Larchcast Self-Signed`; do the one-time signing setup in
[`docs/signing.md`](signing.md) §1 so macOS keeps your permissions across rebuilds. Open
`Larchcast.xcodeproj` and press ⌘R if you prefer the IDE.

## First launch

- macOS asks for each permission (Accessibility, Input Monitoring, Screen Recording, Microphone,
  Camera, Contacts, Calendars, Reminders, Full Disk Access, Automation) only when a feature needs
  it. Grant it once for Larchcast; permissions cannot be copied from Tinycast or another launcher
  because they belong to the bundle id.
- Keychain items (AI keys, MCP secrets, OAuth tokens) must be entered once in Larchcast for the
  same reason.
- The login item is registered again for Larchcast.
- Existing Tinycast, Raycast, Alfred and Pipcast data is only read. On first launch Larchcast offers
  to bring it over; you can repeat this from **Settings → General → Re-run migration**, or import a
  Raycast export under **Settings → Backup** and built Raycast extensions under **Settings →
  Extensions**. See [`docs/MIGRATION.md`](MIGRATION.md).

## Update and uninstall

- Releases update from the fork's own GitHub Releases feed (`AlexanderWillner/larchcast`), checking
  about every 12 hours and installing at quit or relaunch. Settings → General can turn the automatic
  check off; manual checks stay available.
- Uninstall an app and its leftovers from the launcher with ⌘K → **Uninstall Application**; the
  feature moves files to the Trash. To remove Larchcast itself, move the app to the Trash and remove
  the paths listed in [`PRIVACY.md`](../PRIVACY.md#your-choices-and-deletion). Original Tinycast,
  Raycast, Alfred and Pipcast data is never touched.

## Troubleshooting

- **Build tool errors:** check `xcode-select -p` and prefix with
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` when the Command Line Tools are selected.
- **Signing:** see [`docs/signing.md`](signing.md). Releases are signed with a Developer ID and
  notarized; local builds are not notarized.
- **Updates fail closed:** no release key ships until the fork adds its own public key, and the Dev
  channel never updates. That is expected, not a bug.
- More help: [`SUPPORT.md`](../SUPPORT.md).
