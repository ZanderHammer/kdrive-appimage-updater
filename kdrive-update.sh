#!/usr/bin/env bash
# Update the Infomaniak kDrive AppImage managed by AppImageLauncher.
set -euo pipefail

API=https://www.infomaniak.com/drive/latest
APPDIR="$HOME/Applications"
ENTRIES=("$HOME/.local/share/applications/kDrive.desktop" "$HOME/.config/autostart/kDrive.desktop")

# German if the locale is German, English otherwise.
lang=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}
say() { if [[ $lang == de* ]]; then echo "$1"; else echo "$2"; fi; }
# Visible countdown so it is clear the window closes by itself.
close_in() {
    echo
    for ((i = $1; i > 0; i--)); do
        printf '\r%s' "$(say "Fenster schließt automatisch in $i s ..." "Window closes automatically in $i s ...")   "
        sleep 1
    done
    echo
}

trap 'echo; say "FEHLER: Update abgebrochen (Zeile $LINENO)." "ERROR: update aborted (line $LINENO)."; close_in 15' ERR

say "==> Suche nach neuer kDrive-Version ..." "==> Checking for a new kDrive version ..."
json=$(curl -fsSL "$API")
remote=$(jq -r '."linux-amd64".version' <<<"$json")
url=$(jq -r '."linux-amd64".downloadurl' <<<"$json")
[[ $remote =~ ^[0-9.]+$ && $url == https://* ]] || { say "Unerwartete Antwort von $API" "Unexpected response from $API"; false; }

shopt -s nullglob
olds=("$APPDIR"/kDrive-*-amd64*.AppImage)
old=${olds[0]:-}
current=$(basename "${old:-kDrive-none-}" | cut -d- -f2)
say "    installiert: $current   verfügbar: $remote" "    installed: $current   available: $remote"

if [[ $current == "$remote" ]]; then
    say "==> kDrive ist aktuell, nichts zu tun." "==> kDrive is up to date, nothing to do."
    close_in 5
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
say "==> Lade $url" "==> Downloading $url"
curl -f --progress-bar -o "$tmp/kDrive.AppImage" "$url"
[[ $(head -c4 "$tmp/kDrive.AppImage") == $'\x7fELF' ]] || { say "Download ist kein AppImage" "Download is not an AppImage"; false; }
chmod +x "$tmp/kDrive.AppImage"

if [[ -n $old ]] && pgrep -f "$old" >/dev/null; then
    say "==> Beende altes kDrive ..." "==> Quitting old kDrive ..."
    pkill -TERM -f "$old" || true
    for _ in {1..30}; do pgrep -f "$old" >/dev/null || break; sleep 1; done
    pkill -KILL -f "$old" || true
fi

for o in "${olds[@]}"; do
    say "==> Entferne $(basename "$o")" "==> Removing $(basename "$o")"
    ail-cli unintegrate "$o" || true
    rm -f "$o"
done

new="$APPDIR/kDrive-$remote-amd64.AppImage"
mv "$tmp/kDrive.AppImage" "$new"
say "==> Integriere $(basename "$new")" "==> Integrating $(basename "$new")"
ail-cli integrate "$new" || true
# AppImageLauncher may rename the file (appends a hash), so look it up again.
news=("$APPDIR"/kDrive-"$remote"-amd64*.AppImage)
new=${news[0]}

for e in "${ENTRIES[@]}"; do
    [[ -n $old && -f $e ]] && sed -i "s|$old|$new|g" "$e"
done
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

say "==> Starte neues kDrive" "==> Starting new kDrive"
setsid -f "$new" >/dev/null 2>&1
sleep 3
if pgrep -f "$new" >/dev/null; then
    say "    läuft." "    running."
else
    say "    WARNUNG: kDrive scheint nicht zu laufen." "    WARNING: kDrive does not seem to be running."
fi

say "==> Fertig: kDrive $remote installiert." "==> Done: kDrive $remote installed."
close_in 5
