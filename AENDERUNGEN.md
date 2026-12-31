# Änderungen gegenüber WallpaperMachine

LARPPAPER ist ein Fork von [WallpaperMachine](https://github.com/MMFoundation/WallpaperMachine)
von MMFoundation, Stand v1.26.0 (`6ff40a38`), und steht wie das Original unter
GPL-3.0-only. Die Herkunft des Codes und alle Lizenzen stehen in [LICENSING.md](LICENSING.md).
LARPPAPER gehört nicht zu WallpaperMachine, Wallpaper Engine oder Valve.

## 30.12.2026

- Eigener Name, eigene Bundle-ID, eigener Datenordner, eigene Schlüsselbund-Einträge
  und eigenes Linkschema `larppaper://`. Die Formate für Backups und Setups bleiben gleich.
- Updates aus der Quelle des Originals sind abgeschaltet.
- Der Versand von Leistungsdaten und die tägliche Nutzerzählung sind entfernt.
- Eigenes App-Icon mit selbst gezeichneten Buchstaben (`scripts/larp_icon.py`).
- Bibliothek aufgeräumt: Ansicht, Filter und Sortierung in einer Zeile; Auswählen,
  Playlist aus Treffern und Aktualisieren im Menü „More actions“.
- Liquid Glass ist der Standard, „Solid“ bleibt in den Einstellungen wählbar.
- Eigenes Symbol in der Menüleiste und in der Titelleiste.
- Links für Fehlermeldungen, Projektseite und Teilen führen zu diesem Fork. Discord,
  OhMyShot, die Anleitungen des Originals und die Hinweisfenster für Sterne und Spenden
  sind entfernt; unter „About“ stehen weiterhin das Original, MMFoundation und ihr
  Open Collective.
- Detailspalte: Meldungen nur bei Problemen, Kompatibilität zugeklappt am Ende,
  Links im Menü mit den drei Punkten.
- Deutsche Oberfläche: alle Texte der App, der Sperrbildschirm-Erweiterung und der
  Systemabfragen sind übersetzt (Schweizer Schreibweise mit „ss“).

## 31.12.2026

- Eigene README. Die übersetzten README-Seiten des Originals und die automatische
  Unterstützerliste dazu sind entfernt.
- Installationsabbild mit eigenem Namen und deutschem Text.
- Der Download enthält keine Pfade des Mac mehr, auf dem er gebaut wurde.
