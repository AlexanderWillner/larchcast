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
    'com\.abueammar' Larchcast Tests Config Scripts project.yml .github \
    ':!Larchcast/Platform/LegacyDataLocations.swift'
scan "upstream repository, domain or team identity" \
    'abue-ammar|J656U8XZ93|Md Abue Ammar|discord\.gg|hello@tinycast\.dev|https?://[^ ]*tinycast\.dev|tinycast\.dev/' \
    Larchcast Tests Config Scripts project.yml .github
scan "upstream service domain" \
    '(^|[^[:alnum:].-])tinycast\.dev([^.]|$)' \
    Larchcast Tests Config Scripts project.yml .github \
    ':!Larchcast/Platform/LegacyDataLocations.swift'
scan "misspelled fork domain" 'larchcast\.dev' Larchcast Tests Config Scripts project.yml .github
scan "upstream build setting prefix" '(^|[^A-Za-z])TINYCAST_[A-Z]' \
    Larchcast Tests Config Scripts project.yml .github
scan "upstream source or project names" \
    'Tinycast/|Tinycast\.(entitlements|icon|xcodeproj|xcconfig|xcassets)' \
    Larchcast Tests Config Scripts project.yml .github

# No Mac App Store target, StoreKit, in-app purchase or payment code.
scan "StoreKit or in-app payment references" \
    'StoreKit|SKPayment|SKProduct|SKPaymentQueue|Product\.purchase' \
    Larchcast Tests Config Scripts project.yml .github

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
