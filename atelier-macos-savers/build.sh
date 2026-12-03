#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "错误：本地编译 .saver 需要在 macOS 上运行。"
  echo "提示：直接把本仓库上传到 GitHub，内置的 GitHub Actions (macos-latest) 会自动为你编好全部 8 款通用二进制 .saver 安装包。"
  exit 1
fi

SDK="$(xcrun --sdk macosx --show-sdk-path)"
DEPLOY="13.0"
SAVERS=("BraunHorology" "PoeticMatrix" "VoxelDaylight" "NixieTube" "SplitFlapBoard" "LoFiPixelWindow" "ChineseHorology" "FlyingToasters")

mkdir -p build
rm -rf build/*.saver

for NAME in "${SAVERS[@]}"; do
  echo "==> Building ${NAME}.saver (Universal: arm64 + x86_64)..."
  BUNDLE="build/${NAME}.saver"
  rm -rf "$BUNDLE"
  mkdir -p "$BUNDLE/Contents/MacOS"
  cp "Savers/${NAME}/Info.plist" "$BUNDLE/Contents/Info.plist"

  COMMON=(
    -sdk "$SDK"
    -swift-version 5
    -framework ScreenSaver
    -framework Cocoa
    -framework QuartzCore
    -emit-library
    -Xlinker -bundle
    -module-name "$NAME"
    -O
  )

  swiftc -target "arm64-apple-macos${DEPLOY}" "${COMMON[@]}" \
    -o "$BUNDLE/Contents/MacOS/arm64.bin" \
    Shared/AtelierCore.swift "Savers/${NAME}/${NAME}View.swift"

  swiftc -target "x86_64-apple-macos${DEPLOY}" "${COMMON[@]}" \
    -o "$BUNDLE/Contents/MacOS/x86_64.bin" \
    Shared/AtelierCore.swift "Savers/${NAME}/${NAME}View.swift"

  lipo -create \
    "$BUNDLE/Contents/MacOS/arm64.bin" \
    "$BUNDLE/Contents/MacOS/x86_64.bin" \
    -output "$BUNDLE/Contents/MacOS/${NAME}"

  rm -f "$BUNDLE/Contents/MacOS/arm64.bin" "$BUNDLE/Contents/MacOS/x86_64.bin"
  codesign --force --sign - --timestamp=none "$BUNDLE"
  echo "    Built: $BUNDLE"
done

echo ""
echo "全部 8 款屏保已编译完成，输出目录：./build/"
