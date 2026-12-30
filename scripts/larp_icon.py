#!/usr/bin/env python3
"""Zeichnet das App-Icon von LARPPAPER: „LARP“ über „PAPER“ in eigenen, sehr fetten Buchstaben.

    python3 scripts/larp_icon.py                 # App-Icon, Dock-Varianten und Menüleiste
    python3 scripts/larp_icon.py --preview DIR   # nur Vorschaubilder nach DIR

Die Buchstaben sind hier als Geometrie beschrieben, es steckt keine Schriftdatei darin.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import shutil
import tempfile

from brand import add_dock_margins, dock_icon, export_dock_tile, ictool
from lib.paths import ROOT

APP_ICON = ROOT / "App/Resources/AppIcon.icon"
CANVAS = 1024
WIDTH = 760  # Breite beider Zeilen
ROWS = (("LARP", 420), ("PAPER", 300))
GAP = 26  # zwischen Buchstaben und Zeilen
ROT, PAPIER, TINTE = "#D8371F", "#F7F3EA", "#141414"


def n(value: float) -> str:
    return f"{value:.2f}".rstrip("0").rstrip(".")


def box(x: float, y: float, w: float, h: float, tl=0.0, tr=0.0, br=0.0, bl=0.0) -> str:
    """Rechteck mit einzelnen Eckradien."""
    def arc(r: float, dx: float, dy: float) -> str:
        return f"a{n(r)} {n(r)} 0 0 1 {n(dx)} {n(dy)}" if r else ""
    return (f"M{n(x + tl)} {n(y)}H{n(x + w - tr)}{arc(tr, tr, tr)}V{n(y + h - br)}{arc(br, -br, br)}"
            f"H{n(x + bl)}{arc(bl, -bl, -bl)}V{n(y + tl)}{arc(tl, tl, -tl)}Z")


def poly(x: float, y: float, points) -> str:
    return "M" + "L".join(f"{n(x + px)} {n(y + py)}" for px, py in points) + "Z"


def letter(name: str, x: float, y: float, w: float, h: float) -> str:
    """Pfad eines Buchstabens; Innenräume entstehen durch die Even-odd-Regel."""
    s = w * 0.37          # Stamm
    slot = w - 2 * s      # schmaler Innenraum
    r = w * 0.34          # äussere Rundung
    ri = slot / 2         # innere Rundung
    bar = h * 0.19        # Querbalken
    if name == "L":
        return poly(x, y, [(0, 0), (s, 0), (s, h - bar), (w, h - bar), (w, h), (0, h)])
    if name == "E":
        mid = (h - bar) / 2
        return poly(x, y, [(0, 0), (w, 0), (w, bar), (s, bar), (s, mid), (w * 0.9, mid), (w * 0.9, mid + bar),
                           (s, mid + bar), (s, h - bar), (w, h - bar), (w, h), (0, h)])
    if name == "A":
        top, cross = h * 0.17, h * 0.56
        return (box(x, y, w, h, tl=r, tr=r)
                + box(x + s, y + top, slot, cross - top, tl=ri, tr=ri)
                + box(x + s, y + cross + bar * 0.8, slot, h - cross - bar * 0.8))
    bowl = h * 0.6
    counter = box(x + s, y + h * 0.17, slot, bowl - h * 0.34, tr=ri, br=ri)
    if name == "P":
        # Schale mit Stamm als ein Umriss, damit keine Flächen überlappen.
        return (f"M{n(x)} {n(y)}H{n(x + w - r)}a{n(r)} {n(r)} 0 0 1 {n(r)} {n(r)}V{n(y + bowl - r)}"
                f"a{n(r)} {n(r)} 0 0 1 {n(-r)} {n(r)}H{n(x + s)}V{n(y + h)}H{n(x)}Z" + counter)
    if name == "R":
        k = w * 0.13      # Kerbe zwischen Schale und Bein
        return (f"M{n(x)} {n(y)}H{n(x + w - r)}a{n(r)} {n(r)} 0 0 1 {n(r)} {n(r)}V{n(y + bowl - r * 0.75)}"
                f"L{n(x + w - k)} {n(y + bowl - k * 0.6)}L{n(x + w)} {n(y + bowl + r * 0.45)}V{n(y + h)}"
                f"H{n(x + w - s)}V{n(y + bowl + bar * 0.05)}H{n(x + s)}V{n(y + h)}H{n(x)}Z" + counter)
    raise ValueError(name)


def wordmark() -> str:
    x0 = (CANVAS - WIDTH) / 2
    y = (CANVAS - sum(h for _, h in ROWS) - GAP) / 2
    paths = []
    for word, height in ROWS:
        w = (WIDTH - GAP * (len(word) - 1)) / len(word)
        paths += [letter(c, x0 + i * (w + GAP), y, w, height) for i, c in enumerate(word)]
        y += height + GAP
    return "".join(paths)


def svg() -> str:
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {CANVAS} {CANVAS}">'
            f'<path fill="#000" fill-rule="evenodd" d="{wordmark()}"/></svg>\n')


def tray_svg() -> str:
    """Menüleiste: ein kleines Bild mit Hügel, daneben winzig „LARP“; einfarbig als Vorlage."""
    frame = box(0.5, 2, 17, 13, 3, 3, 3, 3) + box(2, 3.5, 14, 10, 1.6, 1.6, 1.6, 1.6)
    hill = "M3 12.5V10.6L6.6 7.4L9.4 10L11.8 8.1L15 10.8V12.5Z"
    w, gap = 3.9, 0.7
    word = "".join(letter(c, 20 + i * (w + gap), 4, w, 9) for i, c in enumerate("LARP"))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="38" height="17" viewBox="0 0 38 17">'
            f'<path fill-rule="evenodd" d="{frame}"/><path d="{hill}"/>'
            f'<path fill-rule="evenodd" d="{word}"/></svg>\n')


def write_tray() -> None:
    folder = ROOT / "App/Resources/Assets.xcassets/TrayIcon.imageset"
    for old in folder.glob("*.png"):
        old.unlink()
    (folder / "TrayIcon.svg").write_text(tray_svg())
    document = {
        "images": [{"filename": "TrayIcon.svg", "idiom": "mac"}],
        "info": {"author": "xcode", "version": 1},
        "properties": {"preserves-vector-representation": True, "template-rendering-intent": "template"},
    }
    (folder / "Contents.json").write_text(json.dumps(document, indent=2) + "\n")


def solid(color: str) -> dict:
    return {"solid": "srgb:" + ",".join(n(int(color[i:i + 2], 16) / 255) for i in (1, 3, 5)) + ",1"}


def write_document(path: Path, light: tuple[str, str], dark: tuple[str, str] | None = None) -> Path:
    """Schreibt ein Icon-Composer-Dokument; die Paare sind (Hintergrund, Schrift)."""
    def fills(index: int) -> list[dict]:
        values = [{"value": solid(light[index])}]
        return values + ([{"appearance": "dark", "value": solid(dark[index])}] if dark else [])
    shutil.rmtree(path / "Assets", ignore_errors=True)
    (path / "Assets").mkdir(parents=True)
    (path / "Assets/larppaper.svg").write_text(svg())
    document = {
        "fill-specializations": fills(0),
        "groups": [{
            "layers": [{"image-name": "larppaper.svg", "name": "LARPPAPER", "glass": False,
                        "fill-specializations": fills(1)}],
            "lighting": "individual", "shadow": {"kind": "neutral", "opacity": 0}, "specular": False,
            "translucency": {"enabled": False, "value": 0},
        }],
        "supported-platforms": {"squares": ["macOS"]},
    }
    (path / "icon.json").write_text(json.dumps(document, indent=2) + "\n")
    return path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--preview", type=Path, metavar="DIR")
    args = parser.parse_args()
    if not args.preview:
        write_tray()
    with tempfile.TemporaryDirectory() as folder:
        work = Path(folder)
        app = write_document(work / "App.icon" if args.preview else APP_ICON, (ROT, PAPIER), (TINTE, PAPIER))
        tiles = {
            "day": (app, "Default"), "night": (app, "Dark"),
            "minimal": (write_document(work / "Minimal.icon", (PAPIER, TINTE)), "Default"),
            "halloween": (write_document(work / "Halloween.icon", (TINTE, "#E8791C")), "Default"),
            "christmas": (write_document(work / "Christmas.icon", ("#1F5B3A", PAPIER)), "Default"),
        }
        pairs = []
        for name, (source, rendition) in tiles.items():
            target = args.preview / f"{name}.png" if args.preview else dock_icon(name)
            pairs.extend(export_dock_tile(ictool(), source, rendition, work / f"{name}.png", target))
        add_dock_margins(pairs)
    for path in pairs[1::2]:
        print(path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
