#!/usr/bin/env bash
# Gera os pacotes de modelos Pokémon por geração (D3): pokemon_g1.pck .. pokemon_g9.pck.
# Rode depois de importar os .glb (godot --headless --path . --import) e de
# python3 tools/pokemon/gerar_presets.py. Uso (a partir de game/):
#   tools/pokemon/gerar_pacotes.sh [pasta_saida=../build/web] [geracoes="1 2 3 4 5 6 7 8 9"]
# Os .pck vão ao lado do index.html: PacotesModelos baixa <pasta do index>/pokemon_g<N>.pck.
set -euo pipefail
cd "$(dirname "$0")/../.."
SAIDA="${1:-../build/web}"
GERACOES="${2:-1 2 3 4 5 6 7 8 9}"
GODOT="${GODOT:-godot}"
mkdir -p "$SAIDA"
SAIDA="$(cd "$SAIDA" && pwd)"
for g in $GERACOES; do
  "$GODOT" --headless --path . --export-pack "Pokemon G$g" "$SAIDA/pokemon_g$g.pck" >/dev/null 2>&1 || {
    echo "falhou: Pokemon G$g" >&2; exit 1; }
  printf 'pokemon_g%s.pck %s\n' "$g" "$(du -h "$SAIDA/pokemon_g$g.pck" | cut -f1)"
done
