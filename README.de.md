# kdrive-appimage-updater

🇬🇧 [English version](README.md)

Ein-Klick-Updater für die [Infomaniak kDrive](https://www.infomaniak.com/de/anwendungen/kdrive-herunterladen)-AppImage unter Linux.

Fügt den Menüeintrag **kDrive aktualisieren** hinzu. Er öffnet dein Standard-Terminal und erledigt ohne Rückfragen:

1. fragt `https://www.infomaniak.com/drive/latest` nach der neuesten Linux-Version,
2. lädt sie herunter (nur wenn neuer als die installierte),
3. beendet das laufende kDrive,
4. entfernt die alte AppImage samt Menüeintrag und integriert die neue,
5. lässt `~/.local/share/applications/kDrive.desktop` und `~/.config/autostart/kDrive.desktop` auf die neue Datei zeigen,
6. startet das neue kDrive.

Skript und Menüeintrag sprechen Deutsch oder Englisch, je nach Systemsprache.

## Voraussetzungen

- kDrive-AppImage in `~/Applications`, verwaltet von [AppImageLauncher](https://github.com/TheAssassin/AppImageLauncher) (`ail-cli`)
- `curl`, `jq`, eine Desktop-Umgebung mit Standard-Terminal (KDE, GNOME, …)

## Installation

```sh
git clone https://github.com/ZanderHammer/kdrive-appimage-updater
cd kdrive-appimage-updater
./install.sh
```

Oder `kdrive-update` im Terminal ausführen.

## Lizenz

[CC0 1.0](LICENSE)
