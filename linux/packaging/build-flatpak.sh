#!/bin/sh
# Builds Famulus-<version>-linux-<arch>.flatpak from the Flutter release bundle.
# Usage: build-flatpak.sh <version> [out-dir]. Run from the repository root after `flutter build linux --release`.
# Needs flatpak. flatpak-builder comes from Flathub (org.flatpak.Builder): distribution builds are often too old for
# the GNOME runtime. The runtime and SDK are installed for the user from Flathub.
set -eu
VERSION=$1
OUT=${2:-dist}
ARCH=$(uname -m)
case "$ARCH" in x86_64) FLUTTER_ARCH=x64 ;; aarch64) FLUTTER_ARCH=arm64 ;; *) echo "unsupported arch $ARCH" >&2; exit 1 ;; esac
BUNDLE=build/linux/$FLUTTER_ARCH/release/bundle
[ -x "$BUNDLE/famulus" ] || { echo "no release bundle in $BUNDLE: run flutter build linux --release" >&2; exit 1; }
RUNTIME=$(sed -n "s/^runtime-version: '\(.*\)'/\1/p" linux/packaging/com.duckpage.famulus.yml)

SRC=build/flatpak/src
rm -rf build/flatpak && mkdir -p "$SRC" "$OUT"
cp -r "$BUNDLE" "$SRC"/bundle
cp linux/packaging/com.duckpage.famulus.yml linux/packaging/com.duckpage.famulus.desktop linux/packaging/famulus.png \
  linux/packaging/famulus-256.png "$SRC"/
sed -e "s/@VERSION@/$VERSION/" -e "s/@DATE@/$(date -u +%F)/" linux/packaging/com.duckpage.famulus.metainfo.xml \
  > "$SRC"/com.duckpage.famulus.metainfo.xml

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y --noninteractive flathub org.flatpak.Builder "org.gnome.Platform//$RUNTIME" "org.gnome.Sdk//$RUNTIME"
# In its sandbox the builder's own data folder is not the host's: point it at the user installation.
flatpak run --env=FLATPAK_USER_DIR="$HOME/.local/share/flatpak" org.flatpak.Builder --user --force-clean --disable-rofiles-fuse --repo=build/flatpak/repo \
  build/flatpak/app "$SRC"/com.duckpage.famulus.yml
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo build/flatpak/repo \
  "$OUT/Famulus-$VERSION-linux-$ARCH.flatpak" com.duckpage.famulus
echo "$OUT/Famulus-$VERSION-linux-$ARCH.flatpak"
