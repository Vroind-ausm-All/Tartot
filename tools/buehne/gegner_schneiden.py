"""Schneidet die Gegnerboegen (3 x 3, transparent) in einzelne Figuren.

Zusammenhaengende Flaechen gehoeren zur Zelle ihres Schwerpunkts, damit
ueberstehende Teile nicht abgeschnitten werden.
  python3 tools/buehne/gegner_schneiden.py
"""
from PIL import Image
from collections import deque
import numpy as np, json, os

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
BOEGEN = {
    1: ["lachender_henker", "zahnmuenze", "kelchtrinker", "schreiende_klinge", "zwillingsschatten", "kleiner_mond", "hutmann", "augensammlerin", "blutorgel"],
    2: ["wachsbote", "mondfresser", "nadelwitwe", "uhrenwurm", "sieben_finger", "laecheln_ohne_gesicht", "gerichtsdiener", "papierpriester", "fette_ratte"],
    3: ["spiegelschwester", "muenzmaul", "henker_verkehrt", "sonnenkind", "boss_gehaengter", "boss_welt", "weltenwurm"],
}
ziel = os.path.join(ROOT, "godot-next/buehnen/gegner")
os.makedirs(ziel, exist_ok=True)
for nr, namen in BOEGEN.items():
    bild = np.array(Image.open(os.path.join(ROOT, f"assets/source/higgsfield/gegner_{nr}.webp")).convert("RGBA"))
    n = bild.shape[0]; q = 4
    maske = bild[::q, ::q, 3] > 24
    h, w = maske.shape
    zelle = np.full((h, w), -1, int)
    gesehen = np.zeros((h, w), bool)
    for y0, x0 in zip(*np.nonzero(maske)):
        if gesehen[y0, x0]: continue
        teil = []; s = deque([(y0, x0)]); gesehen[y0, x0] = True
        while s:
            y, x = s.popleft(); teil.append((y, x))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    a, b = y + dy, x + dx
                    if 0 <= a < h and 0 <= b < w and maske[a, b] and not gesehen[a, b]:
                        gesehen[a, b] = True; s.append((a, b))
        t = np.array(teil); my, mx = t.mean(0)
        zelle[t[:, 0], t[:, 1]] = int(my * 3 // h) * 3 + int(mx * 3 // w)
    for i, name in enumerate(namen):
        m = (zelle == i)
        m = np.pad(m, 1); m = m[1:-1,1:-1] | m[:-2,1:-1] | m[2:,1:-1] | m[1:-1,:-2] | m[1:-1,2:]
        voll = np.kron(m, np.ones((q, q), bool))[:n, :n]
        a = bild.copy(); a[~voll] = 0
        im = Image.fromarray(a); im = im.crop(im.getbbox())
        f = min(560 / im.height, 640 / im.width, 1.0)
        im = im.resize((round(im.width * f), round(im.height * f)), Image.LANCZOS)
        im.save(os.path.join(ziel, name + ".png"), optimize=True)
        print(name, im.size)
