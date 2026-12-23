#!/usr/bin/env bash
# Builds a Release archive of LumaClock for iOS (app + widget extension + Live
# Activity) and packages it as an unsigned IPA plus a dSYMs archive.
#
# Usage:
#   scripts/package_ipa.sh
#
# Environment:
#   PREFIX             Output name prefix, default "LumaClock-<version>"
#                      (CI passes e.g. "LumaClock-nightly")
#   MARKETING_VERSION  CFBundleShortVersionString, default read from
#                      scripts/generate_xcodeproj.py
#   BUILD_NUMBER       CFBundleVersion, default 1
#   OUTPUT_DIR         Where the IPA and dSYMs zip are written, default "dist"
#   DERIVED_DIR        Scratch directory, default ".build-release"
#
# No Apple Developer account, certificate or provisioning profile is needed: the
# archive is built unsigned (CODE_SIGNING_ALLOWED=NO). Sideloading tools such as
# AltStore or Sideloadly re-sign the IPA with the user's own Apple ID on install.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ -z "${MARKETING_VERSION:-}" ]]; then
  MARKETING_VERSION="$(sed -n 's/^MARKETING_VERSION = "\(.*\)"$/\1/p' scripts/generate_xcodeproj.py | head -n 1)"
fi
if [[ -z "${MARKETING_VERSION}" ]]; then
  echo "error: could not resolve MARKETING_VERSION" >&2
  exit 1
fi
BUILD_NUMBER="${BUILD_NUMBER:-1}"
PREFIX="${PREFIX:-LumaClock-${MARKETING_VERSION}}"
OUTPUT_DIR="${OUTPUT_DIR:-dist}"
DERIVED_DIR="${DERIVED_DIR:-.build-release}"

mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
rm -rf "$DERIVED_DIR"
mkdir -p "$DERIVED_DIR"

ARCHIVE_PATH="$DERIVED_DIR/LumaClock.xcarchive"
DERIVED_DATA="$DERIVED_DIR/DerivedData"

echo "==> Archiving LumaClock ${MARKETING_VERSION} (build ${BUILD_NUMBER}) for iOS"
xcodebuild archive \
  -project LumaClock.xcodeproj \
  -scheme LumaClock \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE_PATH" \
  -derivedDataPath "$DERIVED_DATA" \
  MARKETING_VERSION="$MARKETING_VERSION" \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  -quiet

APP="$ARCHIVE_PATH/Products/Applications/LumaClock.app"
APPEX="$APP/PlugIns/LumaClockWidget.appex"

# --- Verify the archive --------------------------------------------------------

plist_value() {
  /usr/libexec/PlistBuddy -c "Print :$2" "$1/Info.plist"
}

check_bundle() {
  local bundle="$1" label="$2" version build id
  version="$(plist_value "$bundle" CFBundleShortVersionString)"
  build="$(plist_value "$bundle" CFBundleVersion)"
  id="$(plist_value "$bundle" CFBundleIdentifier)"
  if [[ "$version" != "$MARKETING_VERSION" ]]; then
    echo "error: ${label} version ${version} != ${MARKETING_VERSION}" >&2
    exit 1
  fi
  if [[ "$build" != "$BUILD_NUMBER" ]]; then
    echo "error: ${label} build ${build} != ${BUILD_NUMBER}" >&2
    exit 1
  fi
  echo "    ${label}: ${id} ${version} (${build})"
}

[[ -x "$APP/LumaClock" ]] || { echo "error: ${APP}/LumaClock is missing" >&2; exit 1; }
[[ -x "$APPEX/LumaClockWidget" ]] || { echo "error: the widget extension was not embedded in the app" >&2; exit 1; }
check_bundle "$APP" "LumaClock"
check_bundle "$APPEX" "LumaClockWidget"

for binary in "$APP/LumaClock" "$APPEX/LumaClockWidget"; do
  archs="$(lipo -archs "$binary")"
  if [[ " $archs " != *" arm64 "* ]]; then
    echo "error: $(basename "$binary") is not an arm64 device binary (${archs})" >&2
    exit 1
  fi
done

# --- Package -------------------------------------------------------------------

STAGING="$DERIVED_DIR/ipa"
mkdir -p "$STAGING/Payload"
# ditto keeps permissions, symlinks and extended attributes intact.
ditto "$APP" "$STAGING/Payload/LumaClock.app"

IPA="$OUTPUT_DIR/${PREFIX}-iOS-unsigned.ipa"
DSYM_ZIP="$OUTPUT_DIR/${PREFIX}-iOS-dSYMs.zip"
rm -f "$IPA" "$DSYM_ZIP"
(cd "$STAGING" && zip -qry -X "$IPA" Payload)
unzip -tq "$IPA" >/dev/null
ditto -c -k --sequesterRsrc --keepParent "$ARCHIVE_PATH/dSYMs" "$DSYM_ZIP"

echo "==> Packaged:"
ls -lh "$IPA" "$DSYM_ZIP"
