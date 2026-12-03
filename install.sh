#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ ! -d build ]] || [[ -z "$(ls -A build/*.saver 2>/dev/null || true)" ]]; then
  echo "No built .saver bundles found in ./build — running ./build.sh first..."
  ./build.sh
fi

DEST="$HOME/Library/Screen Savers"
mkdir -p "$DEST"

for SAVER in build/*.saver; do
  NAME="$(basename "$SAVER")"
  echo "==> Installing $NAME to $DEST/"
  rm -rf "$DEST/$NAME"
  cp -R "$SAVER" "$DEST/$NAME"
  xattr -dr com.apple.quarantine "$DEST/$NAME" 2>/dev/null || true
done

# Restart legacyScreenSaver so System Settings picks up fresh bundles immediately
killall legacyScreenSaver 2>/dev/null || true
killall ScreenSaverEngine 2>/dev/null || true

echo ""
echo "Installed! Open System Settings -> Screen Saver -> Other to select your new retro Macintosh screensavers."
