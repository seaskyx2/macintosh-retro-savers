#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

./build.sh

DEST="${HOME:?HOME 未设置}/Library/Screen Savers"
mkdir -p "$DEST"

# Remove deprecated v1.0 bundles if present
for LEGACY in "ChronoFlip.saver" "LuminTypo.saver" "MacintoshAtelier.saver" "SilkAurora.saver"; do
  if [[ -e "${DEST}/${LEGACY}" ]]; then
    rm -rf "${DEST:?}/${LEGACY}"
  fi
done

for SAVER in build/*.saver; do
  NAME="$(basename "$SAVER")"
  echo "==> Installing $NAME -> $DEST/"
  rm -rf "${DEST:?}/$NAME"
  cp -R "$SAVER" "$DEST/$NAME"
  xattr -dr com.apple.quarantine "$DEST/$NAME" 2>/dev/null || true
done

killall legacyScreenSaver 2>/dev/null || true
killall ScreenSaverEngine 2>/dev/null || true

echo ""
echo "安装完成！打开「系统设置 → 屏幕保护程序 → 其他」即可选用全部 8 款 Atelier 屏保。"
