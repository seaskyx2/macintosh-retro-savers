#!/usr/bin/env bash
set -euo pipefail

DEST="$HOME/Library/Screen Savers"
SAVERS=("ChronoFlip" "LuminTypo" "BraunHorology" "PoeticMatrix" "MacintoshAtelier" "SilkAurora")

for NAME in "${SAVERS[@]}"; do
  if [[ -d "$DEST/${NAME}.saver" ]]; then
    rm -rf "$DEST/${NAME}.saver"
    echo "Removed: $DEST/${NAME}.saver"
  fi
done

killall legacyScreenSaver 2>/dev/null || true
echo "卸载完成。"
