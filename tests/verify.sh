#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
VERIFY_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pathcopy-verify.XXXXXX")"
APP_PATH="$VERIFY_DIR/Pathcopy.app"

cleanup() {
  rm -rf "$VERIFY_DIR"
}
trap cleanup EXIT

"$REPO_ROOT/scripts/build-app.sh" \
  --name Pathcopy \
  --output "$APP_PATH"

PLIST="$APP_PATH/Contents/Info.plist"
PLIST_BUDDY="/usr/libexec/PlistBuddy"
EXPECTED_VERSION="$(cat "$REPO_ROOT/VERSION")"

[[ -x "$REPO_ROOT/bin/pathcopy" ]]
[[ -f "$APP_PATH/Contents/Resources/AppIcon.icns" ]]
[[ "$("$PLIST_BUDDY" -c "Print :CFBundleIdentifier" "$PLIST")" == \
  "com.github.alexandriax.pathcopy" ]]
[[ "$("$PLIST_BUDDY" -c "Print :CFBundleIconFile" "$PLIST")" == \
  "AppIcon" ]]
[[ "$("$PLIST_BUDDY" -c "Print :CFBundleShortVersionString" "$PLIST")" == \
  "$EXPECTED_VERSION" ]]
[[ "$("$PLIST_BUDDY" -c "Print :CFBundleDocumentTypes:0:CFBundleTypeExtensions:0" "$PLIST")" == \
  "*" ]]

codesign --verify --deep --strict "$APP_PATH"
osadecompile "$APP_PATH" | grep -q "on open droppedItems"
sips -g hasAlpha "$REPO_ROOT/assets/pathcopy-icon.png" | grep -q "yes"

printf 'Verified Pathcopy app bundle, icon, drop handler, and signature.\n'
