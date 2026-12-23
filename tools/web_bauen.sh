#!/bin/bash
# Baut die Browser-Fassung nach Build/Web-Artefakt (Seite aus einzelnen
# Dateien, je unter 14 MB, Motor und Daten gzip-gepackt).
#   tools/web_bauen.sh      Voraussetzung: Export-Vorlagen web_nothreads_*
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/Build/Web" "$ROOT/Build/Web-Artefakt"
godot --headless --path "$ROOT/godot-next" --export-release Web 2>&1 | grep -E "^ERROR" || true
python3 - "$ROOT" <<'P'
import sys, gzip, json, re, os, shutil, glob
R = sys.argv[1]; Q = R + "/Build/Web/"; Z = R + "/Build/Web-Artefakt/"
for f in glob.glob(Z + "*"): os.remove(f)
conf = json.loads(re.search(r"GODOT_CONFIG = (\{.*?\});", open(Q + "index.html").read()).group(1))
conf["ensureCrossOriginIsolationHeaders"] = False
teile = {}
for n in ("index.wasm", "index.pck"):
    d = gzip.compress(open(Q + n, "rb").read(), 9, mtime=0)
    dat = []
    for i in range(0, len(d), 14_000_000):
        name = f"{n.replace('.', '-')}-{i // 14_000_000}.wasm"  # .wasm: als Binaerdatei ausgeliefert
        open(Z + name, "wb").write(d[i:i + 14_000_000]); dat.append(name)
    teile[n] = {"bytes": len(d), "dateien": dat}
for f in ("index.js", "index.audio.worklet.js", "index.audio.position.worklet.js"): shutil.copy(Q + f, Z)
shutil.copy(R + "/godot-next/kunst/titel.jpg", Z)
s = open(R + "/tools/web/index.html").read()
s = s.replace("/*TEILE*/{}", json.dumps(teile)).replace("/*CONFIG*/{}", json.dumps(conf))
open(Z + "index.html", "w").write(s)
P
ls -la "$ROOT/Build/Web-Artefakt"
