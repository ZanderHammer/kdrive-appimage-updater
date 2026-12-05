#!/usr/bin/env bash
# Update the Infomaniak kDrive AppImage managed by AppImageLauncher.
set -euo pipefail

API=https://www.infomaniak.com/drive/latest
APPDIR="$HOME/Applications"
ENTRIES=("$HOME/.local/share/applications/kDrive.desktop" "$HOME/.config/autostart/kDrive.desktop")

trap 'echo; echo "FEHLER: Update abgebrochen (Zeile $LINENO). Fenster schließt in 15 s."; sleep 15' ERR

echo "==> Suche nach neuer kDrive-Version ..."
json=$(curl -fsSL "$API")
remote=$(jq -r '."linux-amd64".version' <<<"$json")
url=$(jq -r '."linux-amd64".downloadurl' <<<"$json")
[[ $remote =~ ^[0-9.]+$ && $url == https://* ]] || { echo "Unerwartete Antwort von $API"; false; }

shopt -s nullglob
olds=("$APPDIR"/kDrive-*-amd64*.AppImage)
old=${olds[0]:-}
current=$(basename "${old:-kDrive-none-}" | cut -d- -f2)
echo "    installiert: ${current}   verfügbar: $remote"

if [[ $current == "$remote" ]]; then
    echo "==> kDrive ist aktuell."
    sleep 5
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "==> Lade $url"
curl -f --progress-bar -o "$tmp/kDrive.AppImage" "$url"
[[ $(head -c4 "$tmp/kDrive.AppImage") == $'\x7fELF' ]] || { echo "Download ist kein AppImage"; false; }
chmod +x "$tmp/kDrive.AppImage"

if [[ -n $old ]] && pgrep -f "$old" >/dev/null; then
    echo "==> Beende altes kDrive ..."
    pkill -TERM -f "$old" || true
    for _ in {1..30}; do pgrep -f "$old" >/dev/null || break; sleep 1; done
    pkill -KILL -f "$old" || true
fi

for o in "${olds[@]}"; do
    echo "==> Entferne $(basename "$o")"
    ail-cli unintegrate "$o" || true
    rm -f "$o"
done

new="$APPDIR/kDrive-$remote-amd64.AppImage"
mv "$tmp/kDrive.AppImage" "$new"
echo "==> Integriere $(basename "$new")"
ail-cli integrate "$new" || true
# AppImageLauncher may rename the file (appends a hash), so look it up again.
news=("$APPDIR"/kDrive-"$remote"-amd64*.AppImage)
new=${news[0]}

for e in "${ENTRIES[@]}"; do
    [[ -n $old && -f $e ]] && sed -i "s|$old|$new|g" "$e"
done
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo "==> Starte neues kDrive"
setsid -f "$new" >/dev/null 2>&1
sleep 3
pgrep -f "$new" >/dev/null && echo "    läuft." || echo "    WARNUNG: kDrive scheint nicht zu laufen."

echo "==> Fertig: kDrive $remote installiert. Fenster schließt in 5 s."
sleep 5
