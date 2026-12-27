#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 KnobOS contributors
# SPDX-License-Identifier: Apache-2.0
#
# doc_shots.sh – Bildschirmfotos für die Doku (docs/img) mit dem Simulator im Demo-Modus.
# Demo-Daten beider Apps, kein Netz.
#
#   cmake -S firmware/sim -B firmware/sim/build -G Ninja && cmake --build firmware/sim/build
#   bash firmware/tools/doc_shots.sh          (Umgebung: SIM=anderer Simulator, PYTHON=Python mit Pillow)
#
# Ergebnis: docs/img/<sprache>/<screen>.webp, rund ausgeschnitten mit durchsichtigen Ecken (passt zum
# hellen und dunklen Design von GitHub). Die Durchläufe laufen gleichzeitig (etwa 45 s). Nach Änderungen an der Oberfläche
# neu aufnehmen und die Bilder ansehen.
set -euo pipefail
FW="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(dirname "$FW")"
SIM="${SIM:-$FW/sim/build/knobos_sim}"
PY="${PYTHON:-$ROOT/.venv/bin/python}" # braucht Pillow
[[ -x "$PY" ]] || PY=python3
"$PY" -c 'import PIL' 2>/dev/null || { echo "Pillow fehlt: PYTHON=… mit Pillow angeben" >&2; exit 1; }
[[ -x "$SIM" ]] || { echo "Simulator fehlt: $SIM (siehe oben)" >&2; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

shots() {
    local lang=$1 out="$TMP/$1"
    mkdir -p "$out"
    printf 'language=%s\ndesign=1\nbrightness=100\n' "$lang" > "$out/settings.ini"
    local s="wait 9000; shot $out/auswahl-soknob.png"
    s+="; turn 1; wait 1500; shot $out/auswahl-homeknob.png"
    s+="; turn 1; wait 1500; shot $out/auswahl-einstellungen.png"
    s+="; tap 233 215; wait 2500; shot $out/einstellungen.png"
    s+="; button; wait 2500; shot $out/uhr.png; quit"
    "$SIM" --demo --hk-demo --settings "$out/settings.ini" --do "$s" > "$out/log.txt" 2>&1 || {
        cat "$out/log.txt" >&2
        return 1
    }
}

pids=()
for lang in de en; do
    shots "$lang" & pids+=($!)
done
for p in "${pids[@]}"; do wait "$p" || { echo "Ein Durchlauf ist fehlgeschlagen" >&2; exit 1; }; done

# PNG → WebP mit rundem Ausschnitt; erst wenn alle Durchläufe fertig sind
"$PY" - "$TMP" "$ROOT/docs/img" <<'PY'
import sys
from pathlib import Path
from PIL import Image, ImageDraw
src, dst = map(Path, sys.argv[1:])
for f in sorted(src.glob("*/*.png")):
    im = Image.open(f).convert("RGB")
    big = Image.new("L", (im.width * 4, im.height * 4))
    ImageDraw.Draw(big).ellipse((4, 4, big.width - 5, big.height - 5), fill=255)
    im.putalpha(big.resize(im.size, Image.LANCZOS))
    lang, _, prefix = f.parent.name.partition("-")
    out = dst / lang / f"{prefix + '-' if prefix else ''}{f.stem}.webp"
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(out, quality=88, method=6)
PY
echo "Fertig: $ROOT/docs/img"
