#!/bin/bash
# Guards the Larchcast fork identity: required notices, isolated identity, no upstream
# services, no profiles and no Mac App Store / StoreKit / payment code.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
STATUS=0

fail() {
    echo "✗ $1" >&2
    STATUS=1
}

files() {
    git ls-files --cached --others --exclude-standard -- "$@" 2>/dev/null |
        grep -v '^Scripts/check-branding\.sh$' || true
}

scan() {
    local label="$1" pattern="$2"
    shift 2
    local list hits
    list="$(files "$@")"
    [ -n "$list" ] || return 0
    hits="$(printf '%s\n' "$list" | xargs grep -InE "$pattern" 2>/dev/null || true)"
    if [ -n "$hits" ]; then
        fail "$label"
        printf '%s\n' "$hits" | sed 's/^/    /' >&2
    fi
}

# Required fork notice and guard files.
for required in LICENSE NOTICE.md MODIFICATIONS.md README.md \
    Larchcast/Platform/ForkFeatures.swift Larchcast/Platform/LegacyDataLocations.swift \
    Scripts/check-branding.sh; do
    [ -s "$required" ] || fail "missing required fork file: $required"
done

# AGPL files travel with the app and remain in source.
grep -q 'path: LICENSE' project.yml || fail "project.yml does not bundle LICENSE"
grep -q 'path: NOTICE.md' project.yml || fail "project.yml does not bundle NOTICE.md"
grep -q 'path: MODIFICATIONS.md' project.yml || fail "project.yml does not bundle MODIFICATIONS.md"

# No upstream identity in active code, config or automation. The legacy locations file is the
# only place allowed to name the old bundle IDs so migration can read them.
scan "upstream bundle identifier outside legacy data locations" \
    'com\.abueammar' Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj \
    ':!Larchcast/Platform/LegacyDataLocations.swift'
# Upstream issue and discussion links in docs and templates are allowed for attribution; other
# upstream repository, domain or team identity is not.
upstream_list="$(files Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj)"
if [ -n "$upstream_list" ]; then
    upstream_hits="$(printf '%s\n' "$upstream_list" | xargs grep -InE \
        'abue-ammar|J656U8XZ93|Md Abue Ammar|discord\.gg|hello@tinycast\.dev|https?://[^ ]*tinycast\.dev|tinycast\.dev/' \
        2>/dev/null | grep -Ev 'github\.com/abue-ammar/tinycast/(issues|discussions|pull)/[0-9]+' || true)"
    if [ -n "$upstream_hits" ]; then
        fail "upstream repository, domain or team identity"
        printf '%s\n' "$upstream_hits" | sed 's/^/    /' >&2
    fi
fi
scan "upstream service domain" \
    '(^|[^[:alnum:].-])tinycast\.dev([^.]|$)' \
    Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj \
    ':!Larchcast/Platform/LegacyDataLocations.swift'
scan "misspelled fork domain" 'larchcast\.dev' Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj
scan "upstream build setting prefix" '(^|[^A-Za-z])TINYCAST_[A-Z]' \
    Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj
scan "upstream source or project names" \
    'Tinycast/|Tinycast\.(entitlements|icon|xcodeproj|xcconfig|xcassets)' \
    Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj

# No Mac App Store target, StoreKit, in-app purchase or payment code.
scan "StoreKit or in-app payment references" \
    'StoreKit|SKPayment|SKProduct|SKPaymentQueue|Product\.purchase' \
    Larchcast Tests Config Scripts project.yml .github Larchcast.xcodeproj

# Provisioning profiles and CloudSync entitlements are absent until the fork owns them.
if find Config/Profiles -type f -name '*.provisionprofile' 2>/dev/null | grep -q .; then
    fail "upstream provisioning profiles are present under Config/Profiles"
fi
while IFS= read -r entitlement; do
    [ -n "$entitlement" ] || continue
    grep -qiE 'icloud|aps-environment' "$entitlement" &&
        fail "iCloud or push entitlement present while CloudSync is disabled: $entitlement"
done < <(files '*.entitlements')
[ -e Larchcast/LarchcastCloud.entitlements ] && fail "LarchcastCloud.entitlements should stay removed while CloudSync is disabled"

# The upstream Tinycast update signing key stays out of the fork; no key is bundled until the fork
# creates its own.
UPSTREAM_UPDATE_KEY='CSzrQKht5GxZW2nVLbWEunvUChqDkeFLP64xSQRWN9E='
if grep -qF "$UPSTREAM_UPDATE_KEY" Larchcast/Info.plist; then
    fail "Larchcast/Info.plist still carries the upstream Tinycast update key"
fi
if grep -q 'LarchcastUpdatePublicKey' Larchcast/Info.plist; then
    update_key="$(/usr/libexec/PlistBuddy -c 'Print :LarchcastUpdatePublicKey' Larchcast/Info.plist 2>/dev/null || true)"
    [ -n "$update_key" ] || fail "LarchcastUpdatePublicKey is empty"
    [ "$update_key" != "$UPSTREAM_UPDATE_KEY" ] ||
        fail "LarchcastUpdatePublicKey is the upstream Tinycast update key"
fi

# Original Larchcast artwork: upstream artwork hashes must never return, and the fork's own
# icon, menu-bar template, docs icon and Settings previews must be present.
upstream_art=(
    "7b1cdb9dd88bcfb58a555465a5af4ba17127c1cdbc81cdf8318892454ffd64be upstream icon.json"
    "6f2938051d3813d228e85bdc639aa7ee8e3e63127d303ee6e6e5b6e7941a57fe upstream icon thunder.svg"
    "e7f0e4d4a9afa3263bc9c0a4bb92148b33888ff835f31690fcefac7b9684d398 upstream menu-bar Contents.json"
    "3ef9c5daa765f92e77d4dbca2893b2d854a2b73bde22c6e37e72a5737f862e7b upstream menu-bar thunder.svg"
    "a083551061cb5be5c4b27410e7bb21ba4ce975fcf6a824e76da18881c1dc5dc4 upstream docs icon.png"
    "ed4613da88cedaa7c3f7a9b1c0d764fee2047833a9b3b99e1b87f700635c01c2 upstream docs screenshot.jpg"
    "70937483ce6d0ec401c7bf39683693e8d2bf0e33ce6752cb155badc5981f4042 upstream window mode compact.jpg"
    "f3a364158639188bdee1adddb97e131acdf0f7496ff1b709c206c5eb81a01bd4 upstream window mode expanded.jpg"
)
while IFS= read -r file; do
    [ -n "$file" ] || continue
    [ -f "$file" ] || continue
    actual="$(shasum -a 256 "$file" | awk '{print $1}')"
    for entry in "${upstream_art[@]}"; do
        expected="${entry%% *}"
        label="${entry#* }"
        if [ "$actual" = "$expected" ]; then
            fail "upstream artwork remains ($label): $file"
        fi
    done
done < <(files Larchcast docs website Brand | grep -E '\.(png|jpe?g|webp|svg|json|icns|ico)$' || true)
for required in \
    Larchcast/larchcast.icon/icon.json \
    Larchcast/larchcast.icon/Assets/larchcast-icon.svg \
    Larchcast/Assets.xcassets/MenuBarIcon.imageset/Contents.json \
    Larchcast/Assets.xcassets/MenuBarIcon.imageset/larchcast-menubar.svg \
    Larchcast/Assets.xcassets/WindowModeCompact.imageset/compact.jpg \
    Larchcast/Assets.xcassets/WindowModeExpanded.imageset/expanded.jpg \
    Brand/source/larchcast-icon.svg \
    docs/images/icon.png; do
    [ -s "$required" ] || fail "missing original Larchcast artwork: $required"
done

# Fork switches stay off until the owned services exist.
grep -q 'cloudSyncEnabled = false' Larchcast/Platform/ForkFeatures.swift ||
    fail "CloudSync switch is not off in ForkFeatures.swift"
grep -q 'currencyConversionEnabled = false' Larchcast/Platform/ForkFeatures.swift ||
    fail "currency conversion switch is not off in ForkFeatures.swift"
grep -q 'flightTrackerEnabled = false' Larchcast/Platform/ForkFeatures.swift ||
    fail "flight tracker switch is not off in ForkFeatures.swift"

# Project identity is the fork's own.
grep -q 'bundleIdPrefix: de.netcee.larchcast' project.yml || fail "project bundle prefix is not de.netcee.larchcast"
grep -q 'LARCHCAST_BUNDLE_IDENTIFIER: de.netcee.larchcast.app' project.yml ||
    fail "stable bundle identifier is not de.netcee.larchcast.app"
grep -q 'LARCHCAST_URL_SCHEME: larchcast' project.yml || fail "stable URL scheme is not larchcast"
grep -q 'LARCHCAST_URL_SCHEME: larchcast-dev' project.yml || fail "Debug URL scheme is not larchcast-dev"

# No upstream-named paths remain.
if files . | grep -qE '(^|/)(Tinycast([^/]*)|tinycast\.[^/]+)(/|$)'; then
    fail "upstream-named path still present: $(files . | grep -E '(^|/)(Tinycast([^/]*)|tinycast\.[^/]+)(/|$)' | head -5 | tr '\n' ' ')"
fi

if [ "$STATUS" -eq 0 ]; then
    echo "✓ Larchcast branding guard passed"
fi
exit "$STATUS"
