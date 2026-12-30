#!/bin/sh
# Sign a release binary with Developer ID and notarize it with Apple's notary service.
# Usage: scripts/sign-notarize.sh path/to/plugscan
# Requires: a "Developer ID Application" identity in a keychain and a stored notarytool
# profile (default: plugscan-notary; override with NOTARY_PROFILE).
# Override the signing identity with SIGN_IDENTITY (required when more than one
# Developer ID Application identity is installed).
set -eu

bin=${1:?usage: scripts/sign-notarize.sh path/to/binary}
[ -f "$bin" ] || { echo "no such file: $bin" >&2; exit 1; }

identity=${SIGN_IDENTITY:-}
if [ -z "$identity" ]; then
  matches=$(security find-identity -v -p codesigning \
    | sed -n 's/^[[:space:]]*[0-9]*) [0-9A-F]* "\(Developer ID Application: .*\)"$/\1/p' \
    | sort -u)
  count=$(printf '%s\n' "$matches" | grep -c . || true)
  if [ "$count" -ne 1 ]; then
    echo "found $count Developer ID Application identities; set SIGN_IDENTITY to one of:" >&2
    printf '%s\n' "$matches" >&2
    exit 1
  fi
  identity=$matches
fi
profile=${NOTARY_PROFILE:-plugscan-notary}

echo "Signing with: $identity"
codesign --force --options runtime --timestamp --sign "$identity" "$bin"
codesign --verify --strict --verbose=2 "$bin"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
archive="$tmp/$(basename "$bin").zip"
ditto -c -k --keepParent "$bin" "$archive"

xcrun notarytool submit "$archive" --keychain-profile "$profile" --wait
