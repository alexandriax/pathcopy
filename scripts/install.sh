#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
APP_NAME="Pathcopy"
APP_DIRECTORY="$HOME/Applications"
CLI_DIRECTORY="$HOME/.local/bin"
INSTALL_CLI=1

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Build and install Pathcopy for the current user.

Options:
  --name NAME              App and Dock display name (default: Pathcopy)
  --app-directory PATH     App destination (default: ~/Applications)
  --cli-directory PATH     Command destination (default: ~/.local/bin)
  --no-cli                 Do not install the terminal command
  -h, --help               Show this help
EOF
}

fail() {
  printf 'install: %s\n' "$1" >&2
  exit 1
}

while (( $# > 0 )); do
  case "$1" in
    --name)
      (( $# >= 2 )) || fail "--name requires a value"
      APP_NAME="$2"
      shift 2
      ;;
    --app-directory)
      (( $# >= 2 )) || fail "--app-directory requires a value"
      APP_DIRECTORY="$2"
      shift 2
      ;;
    --cli-directory)
      (( $# >= 2 )) || fail "--cli-directory requires a value"
      CLI_DIRECTORY="$2"
      shift 2
      ;;
    --no-cli)
      INSTALL_CLI=0
      shift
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

mkdir -p "$APP_DIRECTORY"
"$SCRIPT_DIR/build-app.sh" \
  --name "$APP_NAME" \
  --output "$APP_DIRECTORY/$APP_NAME.app"

printf 'Installed app: %s\n' "$APP_DIRECTORY/$APP_NAME.app"

if (( INSTALL_CLI )); then
  mkdir -p "$CLI_DIRECTORY"
  install -m 0755 "$REPO_ROOT/bin/pathcopy" "$CLI_DIRECTORY/pathcopy"
  printf 'Installed command: %s\n' "$CLI_DIRECTORY/pathcopy"
fi

printf '\nDrag %s.app to the Applications side of the Dock.\n' "$APP_NAME"
