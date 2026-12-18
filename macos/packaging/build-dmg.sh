#!/bin/sh
# Builds Famulus-<version>-macos-universal.dmg from the Flutter release build (x86_64 and arm64 in one app).
# Usage: build-dmg.sh <version> [out-dir]. Run from the repository root after `flutter build macos --release`.
# The app is signed ad hoc, not notarized: the first launch needs right-click › Open until a Developer ID signs it.
set -eu
VERSION=$1
OUT=${2:-dist}
APP=build/macos/Build/Products/Release/Famulus.app
[ -d "$APP" ] || { echo "no $APP: run flutter build macos --release" >&2; exit 1; }
ARCHS=$(lipo -archs "$APP/Contents/MacOS/Famulus")
case "$ARCHS" in *x86_64*arm64*|*arm64*x86_64*) ;; *) echo "not universal: $ARCHS" >&2; exit 1 ;; esac

STAGE=build/dmg
rm -rf "$STAGE" && mkdir -p "$STAGE" "$OUT"
cp -R "$APP" "$STAGE"/
ln -s /Applications "$STAGE"/Applications
hdiutil create -volname "Famulus $VERSION" -srcfolder "$STAGE" -ov -format UDZO "$OUT/Famulus-$VERSION-macos-universal.dmg"
echo "$OUT/Famulus-$VERSION-macos-universal.dmg"
