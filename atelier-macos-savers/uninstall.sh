#!/usr/bin/env bash
set -euo pipefail

DEST="${HOME:?HOME 未设置}/Library/Screen Savers"
SAVERS=(
  "BraunHorology"
  "PoeticMatrix"
  "VoxelDaylight"
  "NixieTube"
  "SplitFlapBoard"
  "LoFiPixelWindow"
  "ChineseHorology"
  "FlyingToasters"
  "ChronoFlip"
  "LuminTypo"
  "MacintoshAtelier"
  "SilkAurora"
)

for NAME in "${SAVERS[@]}"; do
  if [[ -d "$DEST/${NAME}.saver" ]]; then
    rm -rf "${DEST:?}/${NAME}.saver"
    echo "Removed: $DEST/${NAME}.saver"
  fi
done

killall legacyScreenSaver 2>/dev/null || true
killall ScreenSaverEngine 2>/dev/null || true
echo "卸载完成。"
