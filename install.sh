#!/usr/bin/env sh
# Installs or updates kilop (the 8sync command) for the current Linux user:
#   curl -fsSL https://8syncdev.com/kilop/install.sh | sh
set -eu
DIR="${HOME}/.local/bin"
BIN="${DIR}/8sync"
TMP="${BIN}.tmp.$$"
URL="https://staging-8syncdev-gate-e852.encr.app/billing/kilop/download/linux"
mkdir -p "$DIR"
trap 'rm -f "$TMP"' EXIT
trap 'exit 1' HUP INT TERM

echo "Downloading kilop (8sync) for Linux x86_64..."
curl -fsSL "$URL" -o "$TMP"
chmod +x "$TMP"
# Only a file that runs replaces the installed one.
"$TMP" --version
mv -f "$TMP" "$BIN"
echo "Installed kilop (8sync) to $BIN. Ensure $DIR is in PATH, then run: 8sync hq ui"
