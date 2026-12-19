#!/bin/bash
# Assert a built app will notarize and can still prompt. Usage: verify-signature.sh <path-to-.app>
set -uo pipefail

APP="${1:?usage: verify-signature.sh <path-to-.app>}"
NAME="$(basename "$APP" .app)"
STATUS=0

# The hardened-runtime entitlement each usage string needs before tccd will show its prompt.
RESOURCE_ENTITLEMENTS=(
    NSAppleEventsUsageDescription=com.apple.security.automation.apple-events
    NSCameraUsageDescription=com.apple.security.device.camera
    NSMicrophoneUsageDescription=com.apple.security.device.audio-input
    NSCalendarsFullAccessUsageDescription=com.apple.security.personal-information.calendars
    NSCalendarsWriteOnlyAccessUsageDescription=com.apple.security.personal-information.calendars
    NSRemindersFullAccessUsageDescription=com.apple.security.personal-information.calendars
    NSContactsUsageDescription=com.apple.security.personal-information.addressbook
    NSLocationWhenInUseUsageDescription=com.apple.security.personal-information.location
    NSPhotoLibraryUsageDescription=com.apple.security.personal-information.photos-library
)

fail() {
    echo "✗ $1" >&2
    STATUS=1
}

ENTITLEMENTS="$(mktemp)"
trap 'rm -f "$ENTITLEMENTS"' EXIT
codesign -d --entitlements - --xml "$APP" > "$ENTITLEMENTS" 2>/dev/null

# The helper is signed by its own embed phase, which is where the runtime flag goes missing.
HELPER="$APP/Contents/Helpers/Larchcast Dictation.app"
for BIN in "$APP/Contents/MacOS/$NAME" "$APP/Contents/Helpers/ClipboardTextHelper" "$APP/Contents/Helpers/FileIndexHelper" "$HELPER/Contents/MacOS/Larchcast Dictation"; do
    INFO="$(codesign -dv --verbose=2 "$BIN" 2>&1)"
    [[ "$INFO" =~ flags=0x[0-9a-f]+\([^\)]*runtime ]] ||
        fail "${BIN##*/}: hardened runtime not enabled"
    [[ "$INFO" == *$'\nAuthority=Developer ID Application: '* && "$INFO" == *$'\nTimestamp='* ]] ||
        fail "${BIN##*/}: not signed with a timestamped Developer ID"
done

APP_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Contents/Info.plist")"
HELPER_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$HELPER/Contents/Info.plist")"
[ "$HELPER_ID" = "$APP_ID.dictation" ] || fail "Dictation helper has an incorrect bundle identifier"
HELPER_SIGNATURE="$(codesign -dv "$HELPER" 2>&1)"
grep -Fxq "Identifier=$HELPER_ID" <<< "$HELPER_SIGNATURE" ||
    fail "Dictation helper's signature and bundle identifier disagree"

codesign --verify --deep --strict "$APP" || fail "$NAME.app: the seal does not verify"

# Xcode injects it for Debug only; notarization refuses any build still carrying it.
/usr/libexec/PlistBuddy -c "Print :com.apple.security.get-task-allow" "$ENTITLEMENTS" &>/dev/null &&
    fail "$NAME.app: get-task-allow is present"

# A missing one is silent at runtime: the request resolves as denied in milliseconds, never asked.
for PAIR in "${RESOURCE_ENTITLEMENTS[@]}"; do
    USAGE="${PAIR%%=*}" ENTITLEMENT="${PAIR#*=}"
    /usr/libexec/PlistBuddy -c "Print :$USAGE" "$APP/Contents/Info.plist" &>/dev/null || continue
    [ "$(/usr/libexec/PlistBuddy -c "Print :$ENTITLEMENT" "$ENTITLEMENTS" 2>/dev/null)" = true ] ||
        fail "$NAME.app: $USAGE is declared but $ENTITLEMENT is not"
done

# CloudSync is disabled in this fork: a release carries no profile or iCloud/push entitlements.
[ ! -f "$APP/Contents/embedded.provisionprofile" ] || fail "$NAME.app: unexpected provisioning profile"
entitlement() { /usr/libexec/PlistBuddy -c "Print :$1" "$ENTITLEMENTS" 2>/dev/null; }
[ -z "$(entitlement com.apple.developer.icloud-container-identifiers)" ] ||
    fail "$NAME.app: iCloud entitlement present while CloudSync is disabled"
[ -z "$(entitlement com.apple.developer.aps-environment)" ] ||
    fail "$NAME.app: push entitlement present while CloudSync is disabled"

if [ "$STATUS" -eq 0 ]; then
    echo "✓ $NAME.app is notarizable and its prompts are entitled"
fi
exit "$STATUS"
