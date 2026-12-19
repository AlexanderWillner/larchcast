# Larchcast

Larchcast is a free, open-source macOS launcher forked from [Tinycast](https://github.com/abue-ammar/tinycast) v0.22.0. It is a native SwiftUI and AppKit app: fast, lightweight, with no telemetry, and it keeps the Raycast extension runtime working.

**Based on Tinycast by Abue Ammar. Larchcast modifications by Alexander Willner and contributors. Licensed under AGPL-3.0-or-later.**

This fork is distributed outside the Mac App Store. There is no Mac App Store target, no StoreKit and no in-app purchase or payment code.

- Website and docs: <https://larchcast.netcee.de>
- Source, issues and discussions: <https://github.com/AlexanderWillner/larchcast>
- Support: <https://larchcast.netcee.de/support>
- Email: <info@netcee.de>

## What the fork changes

- New identity: product name, source tree, module, targets, tests, bundle IDs (`de.netcee.larchcast.app`, `.app.beta`, `.app.dev`), URL schemes (`larchcast`, `larchcast-dev`) and config paths (`~/.config/larchcast`). The Raycast URL schemes and runtime stay.
- Tinycast, Raycast, Alfred and Pipcast data stays where it is; nothing is changed or deleted. `Larchcast/Platform/LegacyDataLocations.swift` lists the read-only source locations. Automatic first-launch migration is planned and not built yet; today a Raycast export can be imported under Backup in Settings and built Raycast extensions under Extensions in Settings. macOS permissions and Keychain items must be granted once in Larchcast because they cannot cross bundle IDs.
- Services that depended on the upstream author's servers are off until the fork owns them: currency conversion and crypto rates, the flight tracker, and iCloud sync/CloudKit. Weather stays on MET Norway with Larchcast's own User-Agent and MET Norway credit (CC BY 4.0).
- Links and release metadata point to the fork's own `larchcast.netcee.de` site, GitHub repository and release feed. The upstream provisioning profiles and upstream website are not part of this repository.

## Requirements

An Apple silicon Mac running macOS 26 or later, and Xcode 27 with [XcodeGen](https://github.com/yonaskolb/XcodeGen).

## Build from source

```sh
./Scripts/check-branding.sh
xcodegen generate
xcodebuild -project Larchcast.xcodeproj -scheme Larchcast -configuration Debug \
  -derivedDataPath build/DerivedData build
```

The Debug build produces `Larchcast Dev.app` with bundle ID `de.netcee.larchcast.app.dev`. It is self-signed with `Larchcast Self-Signed` (see [docs/signing.md](docs/signing.md)); official releases, Homebrew casks and notarization are set up by the fork's own release pipeline.

## Tests and checks

```sh
./Scripts/lint.sh
xcodebuild -project Larchcast.xcodeproj -scheme Larchcast -configuration Debug \
  -derivedDataPath build/DerivedData test
```

## Migration and legacy data

Larchcast never deletes Tinycast, Raycast, Alfred or Pipcast data. `Larchcast/Platform/LegacyDataLocations.swift` lists the read-only source locations for a planned automatic first-launch migration; that migration is not built yet, and launching Larchcast copies nothing. Today you can import a Raycast export under Backup in Settings and built Raycast extensions under Extensions in Settings. The upstream Raycast-extension removal notice was replaced with this fork guidance.

## Notices and license

- [LICENSE](LICENSE): GNU Affero General Public License v3.0 or later, with the upstream copyright preserved.
- [NOTICE.md](NOTICE.md): third-party notices, including MET Norway weather data (CC BY 4.0) and bundled assets.
- [MODIFICATIONS.md](MODIFICATIONS.md): changes made in this fork, as required by the AGPL.

The AGPL files are bundled with the app and are not removed from source distributions. Contributions are welcome via issues and pull requests; upstream maintainers do not control this fork.
