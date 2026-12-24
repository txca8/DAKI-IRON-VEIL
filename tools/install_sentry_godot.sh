#!/usr/bin/env bash
# Install the official, pinned Sentry Godot addon without committing vendor binaries.
set -euo pipefail
ROOT="${1:-.}"
ROOT="$(cd "$ROOT" && pwd)"
VERSION="2.6.1"
SHA256="13054d7980b72d4a3feb116c6afcc9034a78323b74f4b46b9bd5f578cb81b6a8"
URL="https://github.com/getsentry/sentry-godot/releases/download/$VERSION/sentry-godot-$VERSION%2B0806611.zip"
TARGET="$ROOT/addons/sentry"
if [[ -f "$TARGET/README.md" && -d "$TARGET/bin" ]]; then
  echo "Sentry Godot SDK $VERSION is already installed."
  exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
ARCHIVE="$TMP/sentry-godot.zip"
curl --fail --location --retry 3 --silent --show-error "$URL" -o "$ARCHIVE"
echo "$SHA256  $ARCHIVE" | sha256sum --check --status || {
  echo "Sentry Godot SDK archive checksum mismatch" >&2
  exit 1
}
mkdir -p "$ROOT/addons"
unzip -q "$ARCHIVE" 'addons/sentry/*' -d "$ROOT"
test -f "$TARGET/README.md"
test -d "$TARGET/bin"
echo "Installed official Sentry Godot SDK $VERSION."
