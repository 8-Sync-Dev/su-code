#!/usr/bin/env sh
# KiLop OS (8sync) standalone installer for Linux x86_64 (musl).
# One-liner:
#   curl -fsSL https://get.8syncdev.com/install | sh
set -eu

DIR="${KILOP_BIN_DIR:-${HOME}/.local/bin}"
BIN="${DIR}/8sync"
TMP="${BIN}.tmp.$$"
URL="https://staging-8syncdev-gate-e852.encr.app/billing/kilop/download/linux"

mkdir -p "$DIR"

printf "\n  KiLop OS (8sync) — Linux x86_64 Installer\n"
printf "  Portal: https://get.8syncdev.com/vi/kilop\n\n"
printf "[1/3] Downloading latest 8sync binary...\n"

if ! curl -fsSL "$URL" -o "$TMP"; then
  printf "Primary redirector failed, trying GitHub Releases mirror...\n"
  FALLBACK_URL="$(curl -fsSL https://api.github.com/repos/8-Sync-Dev/kilop-releases/releases/latest \
    | grep -Eo 'https://github\.com/8-Sync-Dev/kilop-releases/releases/download/[^"]+/8sync-x86_64-unknown-linux-musl' \
    | head -n 1)"
  if [ -z "$FALLBACK_URL" ]; then
    printf "Error: could not resolve Linux binary download URL.\n" >&2
    exit 1
  fi
  curl -fsSL "$FALLBACK_URL" -o "$TMP"
fi

chmod +x "$TMP"
mv -f "$TMP" "$BIN"

printf "[2/3] Installed to %s\n" "$BIN"
case ":${PATH}:" in
  *":${DIR}:"*) ;;
  *) printf "  Note: add %s to your PATH (e.g. export PATH=\"%s:\$PATH\")\n" "$DIR" "$DIR" ;;
esac

printf "[3/3] Verifying binary...\n"
"$BIN" --version
printf "\n  Next steps:\n"
printf "    1. Start KiLop HQ UI     : 8sync hq ui\n"
printf "    2. GitHub Admin / Team   : 8sync hq license github\n"
printf "    3. Activate License Key  : 8sync hq license activate KLOP-XXXX-XXXX-XXXX-XXXX\n\n"
