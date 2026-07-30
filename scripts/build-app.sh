#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
APP_NAME="Pathcopy"
OUTPUT_PATH=""

usage() {
  cat <<'EOF'
Usage: build-app.sh [--name NAME] [--output PATH]

Build the Pathcopy macOS droplet.

Options:
  --name NAME     App and Dock display name (default: Pathcopy)
  --output PATH   Destination ending in .app (default: dist/NAME.app)
  -h, --help      Show this help
EOF
}

fail() {
  printf 'build-app: %s\n' "$1" >&2
  exit 1
}

while (( $# > 0 )); do
  case "$1" in
    --name)
      (( $# >= 2 )) || fail "--name requires a value"
      APP_NAME="$2"
      shift 2
      ;;
    --output)
      (( $# >= 2 )) || fail "--output requires a value"
      OUTPUT_PATH="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      fail "unknown option: $1"
      ;;
  esac
done

case "$APP_NAME" in
  ""|*/*|*:*)
    fail "app name must be non-empty and cannot contain '/' or ':'"
    ;;
esac

if [[ -z "$OUTPUT_PATH" ]]; then
  OUTPUT_PATH="$REPO_ROOT/dist/$APP_NAME.app"
elif [[ "$OUTPUT_PATH" != /* ]]; then
  OUTPUT_PATH="$PWD/$OUTPUT_PATH"
fi

case "$OUTPUT_PATH" in
  *.app) ;;
  *) fail "output path must end in .app" ;;
esac

for command_name in osacompile sips iconutil codesign ditto; do
  command -v "$command_name" >/dev/null 2>&1 ||
    fail "required macOS command not found: $command_name"
done

[[ -f "$REPO_ROOT/src/pathcopy.applescript" ]] ||
  fail "missing src/pathcopy.applescript"
[[ -f "$REPO_ROOT/assets/pathcopy-icon.png" ]] ||
  fail "missing assets/pathcopy-icon.png"
[[ -f "$REPO_ROOT/VERSION" ]] ||
  fail "missing VERSION"

APP_VERSION="$(cat "$REPO_ROOT/VERSION")"
printf '%s\n' "$APP_VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' ||
  fail "VERSION must contain a semantic version such as 0.1.0"

BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pathcopy-build.XXXXXX")"
TEMP_APP="$BUILD_DIR/$APP_NAME.app"
ICONSET="$BUILD_DIR/AppIcon.iconset"

cleanup() {
  rm -rf "$BUILD_DIR"
}
trap cleanup EXIT

mkdir -p "$ICONSET"
osacompile -o "$TEMP_APP" "$REPO_ROOT/src/pathcopy.applescript"

make_icon() {
  local pixels="$1"
  local filename="$2"
  sips -z "$pixels" "$pixels" "$REPO_ROOT/assets/pathcopy-icon.png" \
    --out "$ICONSET/$filename" >/dev/null
}

make_icon 16 icon_16x16.png
make_icon 32 icon_16x16@2x.png
make_icon 32 icon_32x32.png
make_icon 64 icon_32x32@2x.png
make_icon 128 icon_128x128.png
make_icon 256 icon_128x128@2x.png
make_icon 256 icon_256x256.png
make_icon 512 icon_256x256@2x.png
make_icon 512 icon_512x512.png
make_icon 1024 icon_512x512@2x.png

iconutil -c icns "$ICONSET" -o "$BUILD_DIR/AppIcon.icns"
cp "$BUILD_DIR/AppIcon.icns" "$TEMP_APP/Contents/Resources/AppIcon.icns"

PLIST="$TEMP_APP/Contents/Info.plist"
PLIST_BUDDY="/usr/libexec/PlistBuddy"

set_plist_value() {
  local key="$1"
  local type="$2"
  local value="$3"

  "$PLIST_BUDDY" -c "Set :$key $value" "$PLIST" >/dev/null 2>&1 ||
    "$PLIST_BUDDY" -c "Add :$key $type $value" "$PLIST"
}

set_plist_value CFBundleName string "$APP_NAME"
set_plist_value CFBundleDisplayName string "$APP_NAME"
set_plist_value CFBundleIdentifier string "com.github.alexandriax.pathcopy"
set_plist_value CFBundleShortVersionString string "$APP_VERSION"
set_plist_value CFBundleVersion string "1"
set_plist_value CFBundleIconFile string "AppIcon"
set_plist_value LSApplicationCategoryType string "public.app-category.utilities"

"$PLIST_BUDDY" -c "Delete :CFBundleIconName" "$PLIST" >/dev/null 2>&1 || true

for privacy_key in \
  NSAppleEventsUsageDescription \
  NSAppleMusicUsageDescription \
  NSCalendarsUsageDescription \
  NSCameraUsageDescription \
  NSContactsUsageDescription \
  NSHomeKitUsageDescription \
  NSMicrophoneUsageDescription \
  NSPhotoLibraryUsageDescription \
  NSRemindersUsageDescription \
  NSSiriUsageDescription \
  NSSystemAdministrationUsageDescription; do
  "$PLIST_BUDDY" -c "Delete :$privacy_key" "$PLIST" >/dev/null 2>&1 || true
done

codesign --force --deep --sign - "$TEMP_APP" >/dev/null

mkdir -p "$(dirname "$OUTPUT_PATH")"
if [[ -e "$OUTPUT_PATH" ]]; then
  case "$OUTPUT_PATH" in
    /|.|..|"$HOME"|"$HOME/")
      fail "refusing to replace unsafe output path: $OUTPUT_PATH"
      ;;
  esac
  rm -rf "$OUTPUT_PATH"
fi

ditto "$TEMP_APP" "$OUTPUT_PATH"
touch "$OUTPUT_PATH"

printf 'Built %s\n' "$OUTPUT_PATH"
