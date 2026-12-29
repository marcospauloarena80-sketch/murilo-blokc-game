#!/usr/bin/env bash
# Build Web único (Consolidação 2, A-008/C-002/C-004): import -> presets -> export -> pacotes ->
# manifesto dos pacotes (todo GLB do catálogo dentro do .pck certo; pacotes.json com sha256) -> verificação.
# Uso (a partir de game/): tools/build_web.sh [pasta_saida=../build/web_local]
# Saída fixa e fora de pastas temporárias. Grava MANIFESTO.sha256, pacotes.json, manifesto_glb.csv
# e build.log na saída.
set -euo pipefail
cd "$(dirname "$0")/.."
SAIDA="${1:-../build/web_local}"
GODOT="${GODOT:-godot}"
mkdir -p "$SAIDA"
SAIDA="$(cd "$SAIDA" && pwd)"
LOG="$SAIDA/build.log"
: > "$LOG"

passo() { echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }

passo "1/6 import"
"$GODOT" --headless --path . --import >> "$LOG" 2>&1 || true

passo "2/6 presets dos pacotes"
python3 tools/pokemon/gerar_presets.py >> "$LOG" 2>&1

passo "3/6 export Web"
"$GODOT" --headless --path . --export-release "Web" "$SAIDA/index.html" >> "$LOG" 2>&1
[ -s "$SAIDA/index.pck" ] || { passo "ERRO: index.pck ausente"; exit 1; }

passo "4/6 pacotes por geração"
GODOT="$GODOT" tools/pokemon/gerar_pacotes.sh "$SAIDA" | tee -a "$LOG"

passo "5/6 manifesto dos pacotes (GLB -> .pck real) e pacotes.json"
python3 tools/pokemon/manifesto_pacotes.py --build "$SAIDA" --csv "$SAIDA/manifesto_glb.csv" \
	| tee -a "$LOG" || { passo "ERRO: GLB fora do pacote (ver manifesto_glb.csv)"; exit 1; }
python3 tools/pokemon/manifesto_pacotes.py --pacotes-json "$SAIDA" | tee -a "$LOG"

passo "6/6 verificação"
faltam=0
for f in index.html index.js index.wasm index.pck pacotes.json pokemon_g{1..9}.pck; do
	[ -s "$SAIDA/$f" ] || { passo "FALTA $f"; faltam=1; }
done
(cd "$SAIDA" && find . -maxdepth 1 -type f ! -name build.log ! -name MANIFESTO.sha256 -print0 \
	| LC_ALL=C sort -z | xargs -0 shasum -a 256) > "$SAIDA/MANIFESTO.sha256"
[ "$faltam" = 0 ] || exit 1
passo "OK $(du -sh "$SAIDA" | cut -f1) em $SAIDA"
