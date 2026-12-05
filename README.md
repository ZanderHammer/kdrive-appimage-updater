# kdrive-appimage-updater

🇩🇪 [Deutsche Version](README.de.md)

One-click updater for the [Infomaniak kDrive](https://www.infomaniak.com/de/anwendungen/kdrive-herunterladen) AppImage on Linux.

Adds a menu entry **Update kDrive** that opens your default terminal and, without any interaction:

1. asks `https://www.infomaniak.com/drive/latest` for the newest Linux version,
2. downloads it (only if newer than the installed one),
3. quits the running kDrive,
4. removes the old AppImage and its menu entry, integrates the new one,
5. points `~/.local/share/applications/kDrive.desktop` and `~/.config/autostart/kDrive.desktop` at the new file,
6. starts the new kDrive.

## Requirements

- kDrive AppImage in `~/Applications`, managed by [AppImageLauncher](https://github.com/TheAssassin/AppImageLauncher) (`ail-cli`)
- `curl`, `jq`, any desktop with a default terminal (KDE, GNOME, …)

## Install

```sh
git clone https://github.com/ZanderHammer/kdrive-appimage-updater
cd kdrive-appimage-updater
./install.sh
```

Or run `kdrive-update` from a terminal.

The script and menu entry speak German or English, depending on your system language.

## License

[CC0 1.0](LICENSE)
