#!/usr/bin/env python3
"""Gera a distribuição dos Pokémon selvagens por zona (plano D11, §4.4, §10.3).

Entrada: data/pokemon/especies_g1..g9.json (catálogo) e data/campanha/mundo.json
(as 18 zonas na ordem padrão). Saída: data/pokemon/distribuicao.json.

Regras (documentadas em docs/14-DISTRIBUICAO-POKEMON.md):
- Só 1º estágio: entrada sem `pre_evolucao` e que não é alvo de nenhum
  `evolucoes[].para`. Lendários, míticos, ultracriaturas e paradoxos ficam de
  fora (o catálogo já os tira de `selvagem_candidato`; raridade lendaria/mitica
  também é barrada aqui).
- Universo: as curadas com `selvagem: true` + as `selvagem_candidato` + a lista
  EXTRAS_SEM_SPAWN (linhas comuns que o Cobblemon não faz nascer no mundo).
- Cada número da Pokédex (espécie-base e suas formas regionais) vai para UMA
  zona; nenhuma zona repete a espécie-base de outra. `comum_global` marca as
  neutras da zona 1 que aparecem em toda a jornada.
- Zona = tipo do ginásio. Curadas: tipo Normal → Normal (zona 1); tipo Pedra
  ou habitat principal Colinas de Pedra → Pedra (zona 2); senão o 1º tipo.
  Demais: o 1º tipo (Normal/Voador → Voador, para equilibrar).
- A ordem das zonas 3–18 é sorteada por semente na campanha. Por isso a chave
  real é `ginasio` (tipo); `zona` e `nivel_liberacao` aqui seguem a ordem
  padrão do mundo.json e servem de referência. No jogo, a zona efetiva é a
  posição do tipo em GameState.campanha.sequencia (+1) e ela abre quando o
  ginásio anterior da sequência dá a insígnia (Zonas.zona_liberada).
- Período, raridade e habitat vêm do catálogo (as 86 curadas mantêm os seus).

Uso (a partir de game/): python3 tools/pokemon/gerar_distribuicao.py [--verificar]
"""
import argparse
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
SAIDA = RAIZ / "data/pokemon/distribuicao.json"

## Primeiro estágio sem spawn no Cobblemon, mas de linha comum (não lendária,
## não ultracriatura, não paradoxo, não fóssil): entram para cobrir a linha.
EXTRAS_SEM_SPAWN = [
    "smoochum", "gulpin", "castform", "rotom", "vullaby", "oricorio",
    "oranguru", "passimian", "blipbug", "pawmi", "bombirdier",
]
RARIDADES_FORA = {"lendaria", "mitica"}


def carregar_catalogo() -> dict:
    especies = {}
    for g in range(1, 10):
        especies.update(json.loads((RAIZ / f"data/pokemon/especies_g{g}.json").read_text(encoding="utf-8")))
    return especies


def zona_curada(e: dict) -> str:
    if "normal" in e["tipos"]:
        return "normal"
    if "rock" in e["tipos"] or (e["habitat"] and e["habitat"][0] == "colinas_de_pedra"):
        return "rock"
    return e["tipos"][0]


def gerar() -> tuple[dict, dict]:
    E = carregar_catalogo()
    mundo = json.loads((RAIZ / "data/campanha/mundo.json").read_text(encoding="utf-8"))
    ordem = [z["tipo"] for z in mundo["zonas"]]
    alvos = {ev["para"] for e in E.values() for ev in e["evolucoes"]}

    def primeiro_estagio(slug: str) -> bool:
        e = E[slug]
        return slug not in alvos and not e["pre_evolucao"] and e["raridade"] not in RARIDADES_FORA

    universo = [s for s, e in E.items()
                if (e["selvagem"] or e["selvagem_candidato"] or s in EXTRAS_SEM_SPAWN) and primeiro_estagio(s)]
    fora_por_estagio = sorted(s for s, e in E.items() if e["selvagem"] and not primeiro_estagio(s))

    ## Um tipo de ginásio por número da Pokédex (base + formas regionais).
    grupos: dict[int, list[str]] = {}
    for s in universo:
        grupos.setdefault(E[s]["num"], []).append(s)
    ginasio_do_num = {}
    for num, slugs in grupos.items():
        curadas = [s for s in slugs if E[s]["selvagem"]]
        if curadas:
            ginasio_do_num[num] = zona_curada(E[curadas[0]])
        else:
            base = next((s for s in slugs if not E[s]["forma"]), slugs[0])
            tipos = E[base]["tipos"]
            ## Normal/Voador vai para os Penhascos dos Ventos: a zona Voador quase
            ## não tem espécie de 1º estágio com Voador como 1º tipo.
            ginasio_do_num[num] = "flying" if tipos == ["normal", "flying"] else tipos[0]

    especies = {}
    for s in sorted(universo, key=lambda x: (E[x]["num"], x)):
        e = E[s]
        tipo = ginasio_do_num[e["num"]]
        zona = ordem.index(tipo) + 1
        item = {
            "ginasio": tipo,
            "zona": zona,
            "nivel_liberacao": zona - 1,
            "periodo": e["periodo"],
            "raridade": e["raridade"],
            "habitat": e["habitat"],
        }
        if e["selvagem"]:
            item["curada"] = True
        if e["selvagem"] and tipo == "normal" and e["raridade"] == "comum" and "campos_dourados" in e["habitat"]:
            item["comum_global"] = True
        especies[s] = item

    ## Cobertura de linhas: espécies de 1º estágio (sem forma) do catálogo.
    bases = [s for s, e in E.items() if not e["forma"] and s not in alvos and not e["pre_evolucao"]]
    cobertas = [s for s in bases if s in especies]
    descobertas = sorted(s for s in bases if s not in especies)
    saida = {
        "_leia": (
            "Gerado por tools/pokemon/gerar_distribuicao.py (não editar à mão). Cada espécie selvagem "
            "de 1º estágio tem um ginásio (tipo) dono da sua zona. 'zona'/'nivel_liberacao' seguem a ordem "
            "padrão de data/campanha/mundo.json; no jogo a zona efetiva é a posição do tipo na sequência "
            "sorteada da campanha (+1) e abre quando o ginásio anterior dá a insígnia (Zonas.zona_liberada). "
            "'curada' = uma das 86 originais, que nascem desde o começo como antes; 'comum_global' = neutra "
            "que aparece em toda a jornada. Ver docs/14-DISTRIBUICAO-POKEMON.md."
        ),
        "ordem_padrao": ordem,
        "especies": especies,
    }
    resumo = {
        "especies": len(especies),
        "por_zona": {t: sum(1 for v in especies.values() if v["ginasio"] == t) for t in ordem},
        "linhas_cobertas": len(cobertas),
        "linhas_total": len(bases),
        "linhas_descobertas": descobertas,
        "curadas_fora_por_estagio": fora_por_estagio,
    }
    return saida, resumo


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--verificar", action="store_true", help="só compara; sai 1 se o arquivo divergir")
    args = p.parse_args()
    saida, resumo = gerar()
    texto = json.dumps(saida, ensure_ascii=False, indent="\t") + "\n"
    atual = SAIDA.read_text(encoding="utf-8") if SAIDA.exists() else None
    print(json.dumps(resumo, ensure_ascii=False, indent=1))
    if args.verificar:
        print("OK: distribuição em dia" if atual == texto else "FALHA: distribuicao.json diverge")
        return 0 if atual == texto else 1
    if atual != texto:
        SAIDA.write_text(texto, encoding="utf-8")
        print("escrito: data/pokemon/distribuicao.json")
    return 0


if __name__ == "__main__":
    sys.exit(main())
