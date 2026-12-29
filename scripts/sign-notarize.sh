#!/bin/sh
# Sign a release binary with Developer ID and notarize it with Apple's notary service.
# Usage: scripts/sign-notarize.sh path/to/plugscan
# Requires: a "Developer ID Application" identity in the login keychain and a stored
# notarytool profile (default: plugscan-notary; override with NOTARY_PROFILE).
# Override the signing identity with SIGN_IDENTITY if needed.
set -eu

bin=${1:?usage: scripts/sign-notarize.sh path/to/binary}
[ -f "$bin" ] || { echo "no such file: $bin" >&2; exit 1; }

identity=${SIGN_IDENTITY:-"Developer ID Application: The Sound Den LLC (73ZFR54WK2)"}
profile=${NOTARY_PROFILE:-plugscan-notary}

codesign --force --options runtime --timestamp --sign "$identity" "$bin"
codesign --verify --strict --verbose=2 "$bin"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
archive="$tmp/$(basename "$bin").zip"
ditto -c -k --keepParent "$bin" "$archive"

xcrun notarytool submit "$archive" --keychain-profile "$profile" --wait
