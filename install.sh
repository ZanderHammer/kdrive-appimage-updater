#!/usr/bin/env bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin/kdrive-update"
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
ln -sf "$dir/kdrive-update.sh" "$bin"
sed "s|@BIN@|$bin|" "$dir/kdrive-update.desktop" > "$HOME/.local/share/applications/kdrive-update.desktop"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
if [[ ${LANG:-} == de* ]]; then echo "Installiert: Menüeintrag 'kDrive aktualisieren'"; else echo "Installed: menu entry 'Update kDrive'"; fi
