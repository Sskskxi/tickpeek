#!/bin/bash
# Installs (or updates) Tickpeek from the latest GitHub release.
#   curl -fsSL https://raw.githubusercontent.com/Sskskxi/tickpeek/main/install.sh | bash
# Downloading with curl (not a browser) means macOS doesn't mark the app as "from the internet",
# so it opens without the "can't verify" / Open Anyway step.
set -euo pipefail

URL="https://github.com/Sskskxi/tickpeek/releases/latest/download/Tickpeek.dmg"
TMP=$(mktemp -d)
MNT="$TMP/mnt"
cleanup() {
    hdiutil detach -quiet "$MNT" 2>/dev/null || true
    rm -rf "$TMP"
}
trap cleanup EXIT

DEST=/Applications
[[ -w "$DEST" ]] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }

echo "Downloading Tickpeek…"
curl -fL --progress-bar "$URL" -o "$TMP/Tickpeek.dmg"
hdiutil attach -quiet -nobrowse -readonly -mountpoint "$MNT" "$TMP/Tickpeek.dmg"

pkill -x Tickpeek 2>/dev/null || true
pkill -x DayStack 2>/dev/null || true
# Replaces an older install under either name.
rm -rf "$DEST/DayStack.app" "$DEST/Tickpeek.app"
ditto "$MNT/Tickpeek.app" "$DEST/Tickpeek.app"
xattr -dr com.apple.quarantine "$DEST/Tickpeek.app" 2>/dev/null || true

open "$DEST/Tickpeek.app"
echo "Tickpeek is installed in $DEST and running. Look for the calendar icon in your menu bar."
