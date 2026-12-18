#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
APP="$PWD/PhotoCount.app"
mkdir -p "$APP/Contents/MacOS"
cp Info.plist "$APP/Contents/Info.plist"
xcrun swiftc -O -target "$(uname -m)-apple-macos13.0" PhotoCount.swift -framework AppKit -framework Photos -o "$APP/Contents/MacOS/PhotoCount"
codesign --force --sign - "$APP"
open "$APP"
