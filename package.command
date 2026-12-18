#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"
VERSION=0.1.5
[[ $(uname -s) == Darwin ]] || { echo '需要 macOS'; exit 1; }
xcrun --find swiftc >/dev/null
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/stage/PhotoCount.app"
OUT="$ROOT/dist"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$OUT"
cp Info.plist "$APP/Contents/Info.plist"
for ARCH in x86_64 arm64; do
  echo "编译 $ARCH ..."
  xcrun swiftc -O -target "$ARCH-apple-macos13.0" PhotoCount.swift -framework Carbon -framework AppKit -framework Photos -framework ServiceManagement -o "$WORK/PhotoCount-$ARCH"
done
xcrun lipo -create "$WORK/PhotoCount-x86_64" "$WORK/PhotoCount-arm64" -output "$APP/Contents/MacOS/PhotoCount"
xcrun lipo "$APP/Contents/MacOS/PhotoCount" -verify_arch x86_64 arm64
iconutil -c icns AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
codesign --verify --strict --verbose=2 "$APP"
echo '制作 APP ZIP ...'
ditto -c -k --sequesterRsrc --keepParent "$APP" "$WORK/PhotoCount-v$VERSION.zip"
ln -s /Applications "$WORK/stage/Applications"
echo '制作 DMG ...'
hdiutil create -volname "PhotoCount $VERSION" -srcfolder "$WORK/stage" -format UDZO -ov "$WORK/PhotoCount-v$VERSION.dmg"
hdiutil verify "$WORK/PhotoCount-v$VERSION.dmg"
mv -f "$WORK/PhotoCount-v$VERSION.zip" "$WORK/PhotoCount-v$VERSION.dmg" "$OUT/"
(cd "$OUT" && shasum -a 256 "PhotoCount-v$VERSION.zip" "PhotoCount-v$VERSION.dmg" > SHA256SUMS.txt)
echo "打包完成：$OUT"
open "$OUT"
