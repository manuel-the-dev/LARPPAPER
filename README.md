<p align="center"><img src="docs/icon.png" width="128" alt="App-Icon von LARPPAPER"></p>

<h1 align="center">LARPPAPER</h1>

<p align="center">Spielt Wallpapers aus dem Steam Workshop von Wallpaper Engine auf dem Mac.</p>

> LARPPAPER ist ein Fork von [WallpaperMachine](https://github.com/MMFoundation/WallpaperMachine)
> von MMFoundation. Es gehört nicht zu WallpaperMachine, Wallpaper Engine oder Valve.
>
> *LARPPAPER is an unofficial fork of WallpaperMachine that plays Wallpaper Engine wallpapers
> on macOS. It is not affiliated with WallpaperMachine, Wallpaper Engine or Valve.*

## Laden und installieren

Du brauchst einen Mac mit Apple-Chip (M1 oder neuer). Welche macOS-Version die fertige App
verlangt, steht beim jeweiligen [Release](https://github.com/manuel-the-dev/LARPPAPER/releases).

1. Lade die `.dmg`-Datei vom [neuesten Release](https://github.com/manuel-the-dev/LARPPAPER/releases/latest).
2. Öffne sie und ziehe LARPPAPER in den Ordner „Programme“.
3. Starte die App. macOS blockiert den ersten Start, weil sie nicht von Apple beglaubigt ist.
   Öffne dann „Systemeinstellungen“ → „Datenschutz & Sicherheit“ und klicke auf „Dennoch öffnen“.

Neue Versionen musst du selbst laden, automatische Updates sind abgeschaltet.

## Was du brauchst

- **Ohne Anmeldung:** den ganzen Workshop durchsuchen, eigene Videos und Bilder verwenden.
- **Mit einem Steam-Account, der Wallpaper Engine besitzt:** Wallpapers aus dem Workshop laden.
  Szenen brauchen zusätzlich die gemeinsamen Ressourcen aus deinem Wallpaper Engine.

Dein Passwort geht nur an Steam.

## Funktionen

- Workshop mit Vorschau, Suche, Filtern und Sortierung; geladen wird erst beim Klick
- Steam-Abos und Favoriten nach der Anmeldung
- Szenen-, Video- und Web-Wallpapers, auch getrennt für mehrere Bildschirme
- Playlists, Zeitpläne und Tastaturkurzbefehle
- Reaktion auf Ton und Maus, falls das Wallpaper sie unterstützt
- Pause, solange Fenster den Schreibtisch verdecken; Verhalten bei Batteriebetrieb wählbar
- Fenster mit Liquid Glass ab macOS 26, auf Wunsch deckend; System, Hell oder Dunkel
- Oberfläche auf Deutsch, Englisch, Chinesisch, Japanisch, Koreanisch und Portugiesisch

## Was nicht oder nur teilweise geht

- Nicht jedes Wallpaper läuft. Kann eine Szene nicht gezeichnet werden, nennt die App den Grund.
- Wallpapers vom Typ „Application“ sind Windows-Programme und laufen nicht.
- Animierter Sperrbildschirm und Bildschirmschoner sind experimentell.
- Macs mit Intel-Chip werden nicht unterstützt.

## Selbst bauen

Voraussetzungen und Einzelheiten stehen in [docs/build.md](docs/build.md).

```sh
python3 scripts/build.py --configuration Release
python3 scripts/package.py --configuration Release
```

Was anders ist als im Original, steht in [AENDERUNGEN.md](AENDERUNGEN.md). Die technische
Dokumentation unter [docs/](docs/README.md) stammt vom Original und nennt teils noch dessen Namen.

## Herkunft und Lizenz

Fast der gesamte Code stammt von [MMFoundation](https://github.com/MMFoundation) und den
Mitwirkenden an WallpaperMachine. Wer ihre Arbeit unterstützen möchte, kann das über ihr
[Open Collective](https://opencollective.com/mmfoundation) tun.

LARPPAPER steht wie das Original unter der GNU General Public License, nur Version 3
([LICENSE](LICENSE)). Herkunft und Lizenzen aller Bestandteile stehen in
[LICENSING.md](LICENSING.md). Workshop-Wallpapers gehören ihren Urhebern und sind nicht enthalten.
