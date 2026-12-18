#!/bin/sh
# Builds Famulus-<version>-linux-<arch>.AppImage from the Flutter release bundle.
# Usage: build-appimage.sh <version> [out-dir]. Run from the repository root after `flutter build linux --release`.
# The AppImage carries the app; GTK 3 and libsecret come from the system, as on any desktop.
set -eu
VERSION=$1
OUT=${2:-dist}
ARCH=$(uname -m)
case "$ARCH" in x86_64) FLUTTER_ARCH=x64 ;; aarch64) FLUTTER_ARCH=arm64 ;; *) echo "unsupported arch $ARCH" >&2; exit 1 ;; esac
BUNDLE=build/linux/$FLUTTER_ARCH/release/bundle
[ -x "$BUNDLE/famulus" ] || { echo "no release bundle in $BUNDLE: run flutter build linux --release" >&2; exit 1; }
TOOL_VERSION=${APPIMAGETOOL_VERSION:-1.9.0}

APPDIR=build/appimage/Famulus.AppDir
rm -rf build/appimage && mkdir -p "$APPDIR" "$OUT"
cp -r "$BUNDLE"/. "$APPDIR"/
cp linux/packaging/com.duckpage.famulus.desktop "$APPDIR"/
cp linux/packaging/famulus.png "$APPDIR"/com.duckpage.famulus.png
ln -s com.duckpage.famulus.png "$APPDIR"/.DirIcon
mkdir -p "$APPDIR"/usr/share/metainfo
sed -e "s/@VERSION@/$VERSION/" -e "s/@DATE@/$(date -u +%F)/" linux/packaging/com.duckpage.famulus.metainfo.xml \
  > "$APPDIR"/usr/share/metainfo/com.duckpage.famulus.appdata.xml
cat > "$APPDIR"/AppRun <<'RUN'
#!/bin/sh
HERE=$(dirname "$(readlink -f "$0")")
exec "$HERE/famulus" "$@"
RUN
chmod +x "$APPDIR"/AppRun

TOOL=build/appimage/appimagetool
curl -fsSL -o "$TOOL" "https://github.com/AppImage/appimagetool/releases/download/$TOOL_VERSION/appimagetool-$ARCH.AppImage"
chmod +x "$TOOL"
# No FUSE on CI runners: the tool runs extracted.
ARCH=$ARCH VERSION=$VERSION "$TOOL" --appimage-extract-and-run "$APPDIR" "$OUT/Famulus-$VERSION-linux-$ARCH.AppImage"
echo "$OUT/Famulus-$VERSION-linux-$ARCH.AppImage"
