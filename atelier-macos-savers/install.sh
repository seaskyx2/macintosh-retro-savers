#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ ! -d build ]] || [[ -z "$(ls -A build/*.saver 2>/dev/null || true)" ]]; then
  echo "未检测到已编译的 .saver，先执行 ./build.sh ..."
  ./build.sh
fi

DEST="$HOME/Library/Screen Savers"
mkdir -p "$DEST"

for SAVER in build/*.saver; do
  NAME="$(basename "$SAVER")"
  echo "==> Installing $NAME -> $DEST/"
  rm -rf "$DEST/$NAME"
  cp -R "$SAVER" "$DEST/$NAME"
  xattr -dr com.apple.quarantine "$DEST/$NAME" 2>/dev/null || true
done

killall legacyScreenSaver 2>/dev/null || true
killall ScreenSaverEngine 2>/dev/null || true

echo ""
echo "安装完成！打开「系统设置 → 屏幕保护程序 → 其他」即可选用全部 6 款 Atelier 屏保。"
