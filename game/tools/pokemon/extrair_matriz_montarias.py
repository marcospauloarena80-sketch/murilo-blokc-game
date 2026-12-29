#!/usr/bin/env python3.11
"""D-009: extrai das duas revisões da matriz de montarias (CSV em docs/qa/consolidacao2)
só o CONSENSO dos dois revisores e grava tools/pokemon/catalogo/montarias_matriz.json,
que o gerar_catalogo.py aplica ao catálogo.

Regras (plano R2.8: nada por altura, tamanho ou tipo; cada espécie ou forma com a sua evidência):
  - concordam e a decisão é REMOVER_MODO ou NAO_MONTAVEL  -> entra em "remover"
  - MANTER não muda nada; ADICIONAR_MODO e PENDENTE nunca são aplicados
  - divergência dos revisores ou pergunta aberta ao dono -> "congelados" (valor de antes)
  - modo que ficaria sem animação no GLB aborta a extração

Uso: python3.11 extrair_matriz_montarias.py
"""

import csv
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2].parent
QA = REPO / "docs/qa/consolidacao2"
SAIDA = Path(__file__).resolve().parent / "catalogo/montarias_matriz.json"

## Perguntas em aberto de D-008_REVISAO.md ("Decisões do dono"): ficam como estão até o dono decidir.
PERGUNTAS = {
    "1": "gyarados",
    "2": "latias latios",
    "3": "lugia",
    "4": "zapdos_galar",
    "5": "claydol bronzong",
    "6": "garchomp tauros_paldea_aqua",
    "7": "exeggutor duraludon machoke mr_mime kangaskhan slaking lickilicky goodra golurk alakazam",
    "8": "honchkrow staraptor altaria fearow kilowattrel volcarona pidgeotto noctowl unfezant "
         "talonflame mandibuzz bombirdier flamigo iron_moth",
    "9": "feraligatr noctowl unfezant swanna eelektross mandibuzz kyurem talonflame avalugg dhelmise "
         "bombirdier flamigo",
}
ANIMACOES = {
    "terra": {"ground_walk", "ground_run"},
    "ar": {"air_fly", "air_glide"},
    "agua": {"water_swim", "surfacewater_swim", "watersurface_swim"},
}


def modos(texto: str) -> list[str]:
    parte = texto.split(";")[0].strip()
    return [m for m in re.split(r"\|", parte) if m in ANIMACOES]


def main() -> int:
    primeiro = {r["especie_id"]: r for r in csv.DictReader(open(QA / "matriz_montarias.csv", encoding="utf-8"))}
    segundo = {r["especie"]: r for r in csv.DictReader(open(QA / "matriz_montarias_revisao.csv", encoding="utf-8"))}
    congelados: dict[str, str] = {}
    for pergunta, slugs in PERGUNTAS.items():
        for s in slugs.split():
            congelados[s] = f"{congelados[s]}/{pergunta}" if s in congelados else pergunta
    for slug, r in segundo.items():
        proposta = r["decisao_proposta"]
        if proposta.startswith("ADICIONAR_MODO"):
            congelados.setdefault(slug, "10")
        elif r["concorda"] != "sim":
            congelados.setdefault(slug, "divergencia")
        elif proposta.startswith("PENDENTE"):
            congelados.setdefault(slug, "9")
    remover: dict[str, list[str]] = {}
    for slug, r in segundo.items():
        if slug in congelados or r["concorda"] != "sim":
            continue
        atual = modos(primeiro[slug]["montaria_atual_catalogo"])
        proposta = r["decisao_proposta"]
        if proposta.startswith("NAO_MONTAVEL"):
            novo: list[str] = []
        elif proposta.startswith("REMOVER_MODO"):
            tirar = modos(proposta.removeprefix("REMOVER_MODO").strip())
            novo = [m for m in atual if m not in tirar]
        else:
            novo = atual
        anims = set(primeiro[slug]["animacoes_glb"].split("|")[0].split())
        for m in novo:
            if not (ANIMACOES[m] & anims):
                print(f"ERRO: {slug} ficaria com {m} sem animação", file=sys.stderr)
                return 1
        tirados = [m for m in atual if m not in novo]
        if tirados:
            remover[slug] = tirados
    dados = {
        "_leia": "D-009: só o consenso dos dois revisores (docs/qa/consolidacao2/matriz_montarias*.csv). "
                 "'remover': modos retirados do catálogo; 'congelados': perguntas do dono, valor de antes. "
                 "Gerado por tools/pokemon/extrair_matriz_montarias.py.",
        "congelados": dict(sorted(congelados.items())),
        "remover": dict(sorted(remover.items())),
    }
    SAIDA.write_text(json.dumps(dados, ensure_ascii=False, indent=1, sort_keys=False) + "\n", encoding="utf-8")
    print(f"remover: {len(remover)} | congelados: {len(congelados)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
