#!/bin/sh
# Adds a bundle built here to the desktop's applications, with its icon: on Wayland a window shows the icon of the
# .desktop file named after its application id, so a bundle run as it is has none without this.
# Usage: install-local.sh [bundle-dir]. Default: the release bundle, else the debug one. Remove with --remove.
set -eu
APPS=${XDG_DATA_HOME:-$HOME/.local/share}/applications
ICONS=${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor
HERE=$(cd "$(dirname "$0")" && pwd)
if [ "${1:-}" = --remove ]; then
  rm -f "$APPS/com.duckpage.famulus.desktop" "$ICONS/256x256/apps/com.duckpage.famulus.png" "$ICONS/512x512/apps/com.duckpage.famulus.png"
  exit 0
fi
case "$(uname -m)" in x86_64) A=x64 ;; *) A=arm64 ;; esac
BUNDLE=${1:-}
[ -n "$BUNDLE" ] || for b in release debug; do [ -x "build/linux/$A/$b/bundle/famulus" ] && BUNDLE=build/linux/$A/$b/bundle && break; done
[ -n "$BUNDLE" ] && [ -x "$BUNDLE/famulus" ] || { echo "no bundle: run flutter build linux first, from the repository root" >&2; exit 1; }
BUNDLE=$(cd "$BUNDLE" && pwd)
mkdir -p "$APPS" "$ICONS/256x256/apps" "$ICONS/512x512/apps"
cp "$HERE/famulus-256.png" "$ICONS/256x256/apps/com.duckpage.famulus.png"
cp "$HERE/famulus.png" "$ICONS/512x512/apps/com.duckpage.famulus.png"
sed "s|^Exec=.*|Exec=$BUNDLE/famulus|" "$HERE/com.duckpage.famulus.desktop" > "$APPS/com.duckpage.famulus.desktop"
echo "$APPS/com.duckpage.famulus.desktop -> $BUNDLE/famulus"
