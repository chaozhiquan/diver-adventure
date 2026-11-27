#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path)
swift build -c release --sdk "$SDK_PATH" --triple arm64-apple-ios16.0
BIN_DIR=$(swift build -c release --sdk "$SDK_PATH" --triple arm64-apple-ios16.0 --show-bin-path)

APP="build/Payload/DiverAdventure.app"
rm -rf build
mkdir -p "$APP"
cp "$BIN_DIR/DiverAdventure" "$APP/DiverAdventure"
cp Info.plist "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"
if [ -f LaunchScreen.storyboard ]; then
  xcrun ibtool --compile "$APP/LaunchScreen.storyboardc" --target-device iphone --minimum-deployment-target 16.0 LaunchScreen.storyboard
fi
for b in "$BIN_DIR"/*.bundle; do
  [ -e "$b" ] && cp -R "$b" "$APP/"
done
cd build
zip -qr ../DiverAdventure.ipa Payload
cd ..
echo "Built DiverAdventure.ipa"
