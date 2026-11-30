#!/bin/bash
# Builds the downloadable release: dist/PlayIsPlay.app and dist/PlayIsPlay-<version>.zip
# for Apple Silicon and Intel.
#
# Optional, read from the environment or a .env file (see .env.example):
#   SIGN_IDENTITY    Developer ID Application certificate name. Unset = ad-hoc signature.
#   NOTARY_PROFILE   notarytool keychain profile. Unset = not notarised.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [ -f .env ]; then set -a; . ./.env; set +a; fi

VERSION="$(tr -d '[:space:]' < VERSION)"
DIST="$ROOT/dist"
rm -rf "$DIST"
mkdir -p "$DIST"

BINARIES=()
for ARCH in arm64 x86_64; do
  swift build -c release --triple "$ARCH-apple-macosx13.0"
  BINARIES+=("$(swift build -c release --triple "$ARCH-apple-macosx13.0" --show-bin-path)/PlayIsPlay")
done
lipo -create "${BINARIES[@]}" -output "$DIST/PlayIsPlay-universal"

SIGN_IDENTITY="${SIGN_IDENTITY:-}" "$ROOT/scripts/bundle.sh" "$DIST/PlayIsPlay-universal" "$DIST"
rm "$DIST/PlayIsPlay-universal"

ZIP="$DIST/PlayIsPlay-$VERSION.zip"
ditto -c -k --keepParent "$DIST/PlayIsPlay.app" "$ZIP"

if [ -n "${NOTARY_PROFILE:-}" ]; then
  if [ -z "${SIGN_IDENTITY:-}" ]; then echo "NOTARY_PROFILE needs SIGN_IDENTITY as well" >&2; exit 1; fi
  xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DIST/PlayIsPlay.app"
  rm "$ZIP"
  ditto -c -k --keepParent "$DIST/PlayIsPlay.app" "$ZIP"
fi

echo "Release: $ZIP"
shasum -a 256 "$ZIP"
