# Larchcast modifications

Larchcast is a modified version of **Tinycast** by Abue Ammar. The upstream source is
<https://github.com/abue-ammar/tinycast>, tag `v0.22.0`, commit
`9b36e135d26c1a3c446012e0ca9d372408fa0c94`. The upstream copyright and AGPL-3.0-or-later licence are
preserved in [LICENSE](LICENSE); third-party notices are in [NOTICE.md](NOTICE.md).

Changes are listed newest first. Upstream names and links appear only for attribution and migration.

## Fork and identity isolation

- Renamed the product, source tree, app target, module, test target, schemes, entitlements, app
  icon and config from Tinycast to Larchcast:
  `Larchcast/`, `LarchcastApp.swift`, `Larchcast/Larchcast.entitlements`,
  `Larchcast/larchcast.icon`, `Config/Larchcast.xcconfig`, `Tests/LarchcastTests/` and the
  `Larchcast` scheme.
- Replaced bundle IDs with `de.netcee.larchcast.app` (stable), `de.netcee.larchcast.app.beta`
  (beta), `de.netcee.larchcast.app.dev` (Debug/Dev) and the `.dictation` helper suffix. Replaced URL
  schemes with `larchcast` and `larchcast-dev`; the Raycast URL schemes (`raycast`, `com.raycast`)
  and the Raycast runtime remain. Replaced the backup UTI with `de.netcee.larchcast.backup` and the
  backup extension with `.larchcast`.
- Replaced `TINYCAST_*` build settings with `LARCHCAST_*` and the `Tinycast` Xcode scheme with
  `Larchcast`. Config paths now use `~/.config/larchcast` and `~/.config/larchcast-dev`.
- Updated visible copy, Localizable.xcstrings, Info.plist strings, docs, scripts and workflows to
  Larchcast and `larchcast.netcee.de`. The fork's links are
  <https://larchcast.netcee.de>, <https://github.com/AlexanderWillner/larchcast>,
  <https://larchcast.netcee.de/support> and <info@netcee.de>. Upstream Discord, X and support
  contacts were removed.
- Kept `Larchcast/Platform/LegacyDataLocations.swift` as the read-only list of earlier data
  locations: Tinycast bundle-ID support directories, `~/.config/tinycast*`, Raycast config and
  extensions, Alfred preferences and Pipcast settings. Nothing there is deleted or modified.
- Added `Larchcast/Platform/ForkFeatures.swift` with the fork switches for services that still need
  fork-owned infrastructure.
- Deleted the upstream provisioning profiles under `Config/Profiles/` and removed the host-specific
  `Config/Local.xcconfig` guidance for the upstream Development team.

## Disabled upstream services until the fork owns them

- **CloudSync:** `ForkFeatures.cloudSyncEnabled` is `false`. `AppSettings.iCloudSyncEnabled` and
  `CloudSyncCoordinator` stay off, the iCloud Sync settings pane and tab were removed, and releases
  carry no iCloud or push entitlements, no provisioning profile and no CloudKit schema check. The
  dormant CloudSync source and `Config/CloudKit/schema.ckdb` remain for a future own container.
- **Currency conversion and crypto rates:** `ForkFeatures.currencyConversionEnabled` is `false`.
  `CurrencyRateStore` never calls the upstream currency feed or refreshes; it only loads a cached
  snapshot when conversion is enabled. The calculator's conversion engine is unchanged for a later
  own rate service.
- **Flight tracker:** `ForkFeatures.flightTrackerEnabled` is `false`. `FlightService.url(for:)`
  builds no request, `FlightService.lookup` returns `.unavailable`, the flight widget is left out of
  the gallery and its settings section and active flight lookup are gated.
- **Weather:** kept MET Norway forecasts with the fork's User-Agent
  `Larchcast/<version> https://larchcast.netcee.de` and a visible MET Norway (CC BY 4.0) credit in
  Weather settings and docs.

## Notices, release metadata and tooling

- Updated [README.md](README.md) as a fork README, [LICENSE](LICENSE) with the fork copyright and
  upstream attribution, and [NOTICE.md](NOTICE.md) with the fork notice and current paths. Added
  this file; `LICENSE`, `NOTICE.md` and `MODIFICATIONS.md` are bundled as app resources.
- Replaced the upstream Raycast-extension removal notice with fork migration guidance, including
  the first-launch copy rule, the one passphrase prompt for `.rayconfig` exports, and the note that
  macOS permissions and Keychain secrets must be granted once in Larchcast.
- Removed the upstream website directory and its workflows/upload script, the AI-coauthor workflow
  and the GitLab mirror workflow. Updated the release workflow for Larchcast's bundle IDs, cask
  names and signing identity placeholder, removed the upstream team ID, provisioning profile,
  CloudKit check, Discord announcement and website dispatch. `Scripts/release-notes.sh` no longer
  emits a Discord message.
- Updated `Scripts/verify-signature.sh` to assert the absence of an embedded profile and iCloud/push
  entitlements, and kept the hardened-runtime and timestamped Developer ID checks.
- Added `Scripts/check-branding.sh` to guard against upstream identity, removed services and
  StoreKit/App Store code creeping back in.
- No Mac App Store target, StoreKit, in-app purchase or payment code was added. The fork stays
  AGPL-3.0-or-later; corresponding source is this repository and its published source archives.
