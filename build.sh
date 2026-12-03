#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: macOS is required to compile .saver bundles."
  echo "Tip: Push this repo to GitHub and let GitHub Actions (macos-latest) build all .saver bundles automatically."
  exit 1
fi

SDK="$(xcrun --sdk macosx --show-sdk-path)"
DEPLOY="13.0"
SAVERS=("MacintoshIcons" "ClassicDesktop1984" "HelloPixelScript" "MacintoshCRTClock")

mkdir -p build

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
    Shared/PixelArtKit.swift "Savers/${NAME}/${NAME}View.swift"

  swiftc -target "x86_64-apple-macos${DEPLOY}" "${COMMON[@]}" \
    -o "$BUNDLE/Contents/MacOS/x86_64.bin" \
    Shared/PixelArtKit.swift "Savers/${NAME}/${NAME}View.swift"

  lipo -create \
    "$BUNDLE/Contents/MacOS/arm64.bin" \
    "$BUNDLE/Contents/MacOS/x86_64.bin" \
    -output "$BUNDLE/Contents/MacOS/${NAME}"

  rm -f "$BUNDLE/Contents/MacOS/arm64.bin" "$BUNDLE/Contents/MacOS/x86_64.bin"

  codesign --force --sign - --timestamp=none "$BUNDLE"
  echo "    Built: $BUNDLE"
done

echo ""
echo "All 4 screensavers built successfully in ./build/"
