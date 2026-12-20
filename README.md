# Larchcast

Larchcast is a free, open-source macOS launcher forked from [Tinycast](https://github.com/abue-ammar/tinycast) v0.22.0. It is a native SwiftUI and AppKit app: fast, lightweight, with no telemetry, and it keeps the Raycast extension runtime working.

**Based on Tinycast by Abue Ammar. Larchcast modifications by Alexander Willner and contributors. Licensed under AGPL-3.0-or-later.**

This fork is distributed outside the Mac App Store. There is no Mac App Store target, no StoreKit and no in-app purchase or payment code.

- Website and docs: <https://larchcast.netcee.de>
- Source, issues and discussions: <https://github.com/AlexanderWillner/larchcast>
- Support: <https://larchcast.netcee.de/support> and [`SUPPORT.md`](SUPPORT.md)
- Privacy: [`PRIVACY.md`](PRIVACY.md)
- Email: <info@netcee.de>

## What the fork changes

- New identity: product name, source tree, module, targets, tests, bundle IDs (`de.netcee.larchcast.app`, `.app.beta`, `.app.dev`), URL schemes (`larchcast`, `larchcast-dev`) and config paths (`~/.config/larchcast`). The Raycast URL schemes and runtime stay.
- Tinycast, Raycast, Alfred and Pipcast data stays where it is; nothing is changed or deleted. `Larchcast/Platform/LegacyDataLocations.swift` lists the read-only source locations. Automatic first-launch migration brings over Tinycast, Raycast, Alfred, Pipcast and legacy backup data; a Raycast export or built extensions can still be imported under Backup or Extensions in Settings. macOS permissions and Keychain items must be granted once in Larchcast because they cannot cross bundle IDs.
- Services that depended on the upstream author's servers are off until the fork owns them: currency conversion and crypto rates, the flight tracker, and iCloud sync/CloudKit. Weather stays on MET Norway with Larchcast's own User-Agent and MET Norway credit (CC BY 4.0).
- Links and release metadata point to the fork's own `larchcast.netcee.de` site, GitHub repository and release feed. The upstream provisioning profiles and upstream website are not part of this repository.
- Original Larchcast artwork replaces all upstream product art: the 1024 master app icon (Icon Composer bundle, `.iconset`/`.icns`, dark and tinted renditions), the one-colour menu-bar template, Settings window-mode previews and documentation/site images. Sources, palette, channels and generation are in [`docs/brand.md`](docs/brand.md); `./Scripts/gen-brand-assets.sh` regenerates them locally and `./Scripts/preflight.sh` checks brand assets, notices and the bilingual static site in [`website/`](website/README.md).

## Install

Install steps, requirements and release channels are in [`docs/INSTALL.md`](docs/INSTALL.md). Signed releases
and the Homebrew tap (`larchcast` and `larchcast@beta`) are planned in the release part and are not
published yet; the source build below is the current path. There is no Mac App Store version,
StoreKit or in-app purchase.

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

## Migration and compatibility

Larchcast never deletes Tinycast, Raycast, Alfred or Pipcast data. On first launch it discovers
those sources, shows one summary and imports what you confirm; **Settings → General → Re-run
migration** repeats it later. See [`docs/MIGRATION.md`](docs/MIGRATION.md) for the sources, merge
rules, conflicts, Keychain and permission limits, and manual import options. Raycast extension
support and its known gaps are in [`docs/COMPATIBILITY.md`](docs/COMPATIBILITY.md).

## Contributing and governance

Larchcast is open to everyone: anyone may open an issue, start a discussion or open a pull request,
with no vouch, no approved-issue gate, no auto-close and no ban on AI co-authors. Contributions use the
Developer Certificate of Origin (DCO) sign-off and are licensed inbound as outbound under
AGPL-3.0-or-later; there is no CLA. AI help is disclosed in the pull request. Read
[`CONTRIBUTING.md`](CONTRIBUTING.md), [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md),
[`SECURITY.md`](SECURITY.md), [`SUPPORT.md`](SUPPORT.md), [`MAINTAINERS.md`](MAINTAINERS.md) and
[`docs/GOVERNANCE.md`](docs/GOVERNANCE.md). Upstream attribution and ported PR credit are in
[`docs/PROVENANCE.md`](docs/PROVENANCE.md).

## Notices and license

- [LICENSE](LICENSE): GNU Affero General Public License v3.0 or later, with the upstream copyright preserved.
- [NOTICE.md](NOTICE.md): third-party notices, including MET Norway weather data (CC BY 4.0) and bundled assets.
- [MODIFICATIONS.md](MODIFICATIONS.md): changes made in this fork, as required by the AGPL.

The AGPL files are bundled with the app and are not removed from source distributions. Upstream
maintainers do not control this fork and do not endorse it. More docs: [install](docs/INSTALL.md),
[migration](docs/MIGRATION.md), [compatibility](docs/COMPATIBILITY.md), [governance](docs/GOVERNANCE.md),
[release](docs/release.md), [privacy](PRIVACY.md), [support](SUPPORT.md), [provenance](docs/PROVENANCE.md).

---

Copyright (C) 2026 Alexander Willner and contributors. Based on Tinycast, Copyright (C) 2026 Abue Ammar. AGPL-3.0-or-later.
