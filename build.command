#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
DEST="$HOME/Applications/PhotoCount.app"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/PhotoCount.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$HOME/Applications"
cp Info.plist "$APP/Contents/Info.plist"
xcrun swiftc -O -target "$(uname -m)-apple-macos13.0" PhotoCount.swift -framework AppKit -framework Photos -framework ServiceManagement -o "$APP/Contents/MacOS/PhotoCount"
iconutil -c icns AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
# Stop only PhotoCount, after successful build.
pkill -x PhotoCount || true
if [[ -e "$DEST" ]]; then
  BACKUP="$HOME/Applications/PhotoCount-backup-$(date +%Y%m%d-%H%M%S).app"
  mv "$DEST" "$BACKUP"
  echo "旧版本备份：$BACKUP"
fi
ditto "$APP" "$DEST"
open "$DEST"
echo "安装完成：$DEST"
