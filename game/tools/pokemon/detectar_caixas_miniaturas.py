#!/usr/bin/env python3
"""Conta as células "caixa" das folhas de miniaturas da Pokédex (Consolidação 2, C-006).

A caixa (espécie sem .glb na hora de gerar a folha) é um prisma de cor chapada com dois olhos:
quase não tem variação de cor e preenche o retângulo envolvente quase todo. Critério por célula
(64x64), calibrado na folha g7 rotulada à mão (29 caixas, 0 falsos): pixels opacos >= 200,
preenchimento do retângulo envolvente >= 0,74 e as 4 cores mais comuns cobrem >= 55 % dos
pixels opacos (modelo de verdade, mesmo "quadrado" como Komala, fica abaixo de 40 %). Uso (a partir de game/):
  python3 tools/pokemon/detectar_caixas_miniaturas.py [pasta=assets/pokedex] [--lista]
Saída: contagem por folha; com --lista, os números/slugs das células-caixa.
"""
import json
import os
import sys
from collections import Counter

from PIL import Image

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
LADO = 64
COLUNAS = 16


def numeros_por_geracao():
    """{geração: [números da Pokédex em ordem]} igual a IndicePokedex.numeros_da_geracao."""
    r = {}
    for g in range(1, 10):
        dados = json.load(open(os.path.join(RAIZ, "data", "pokemon", "especies_g%d.json" % g)))
        base = {}
        for slug, d in dados.items():
            if d.get("especie_base", slug) == slug:
                base.setdefault(int(d["num"]), slug)
        for slug, d in dados.items():
            base.setdefault(int(d["num"]), slug)
        r[g] = sorted(base.items())
    return r


def eh_caixa(celula):
    px = list(celula.getdata())
    opacos = [p[:3] for p in px if p[3] >= 128]
    if len(opacos) < 200:
        return False
    caixa = celula.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox()
    if not caixa:
        return False
    area = (caixa[2] - caixa[0]) * (caixa[3] - caixa[1])
    top4 = sum(n for _c, n in Counter(opacos).most_common(4))
    return len(opacos) / area >= 0.74 and top4 / len(opacos) >= 0.55


def celulas(caminho, n):
    im = Image.open(caminho).convert("RGBA")
    for i in range(n):
        x, y = (i % COLUNAS) * LADO, (i // COLUNAS) * LADO
        yield i, im.crop((x, y, x + LADO, y + LADO))


def main():
    pasta = os.path.join(RAIZ, "assets", "pokedex")
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if args:
        pasta = args[0]
    lista = "--lista" in sys.argv
    total = 0
    por_g = numeros_por_geracao()
    for g in range(1, 10):
        nums = por_g[g]
        folha = os.path.join(pasta, "miniaturas_g%d.png" % g)
        achadas = [nums[i] for i, c in celulas(folha, len(nums)) if eh_caixa(c)]
        total += len(achadas)
        print("g%d: %3d células, %3d caixas" % (g, len(nums), len(achadas)))
        if lista and achadas:
            print("   " + " ".join("%d:%s" % (n, s) for n, s in achadas))
    formas = os.path.join(pasta, "miniaturas_formas.png")
    indice = os.path.join(pasta, "miniaturas_formas.json")
    if os.path.exists(formas) and os.path.exists(indice):
        slugs = json.load(open(indice))["celulas"]
        ordem = sorted(slugs, key=lambda s: slugs[s])
        achadas = [ordem[i] for i, c in celulas(formas, len(ordem)) if eh_caixa(c)]
        total += len(achadas)
        print("formas: %3d células, %3d caixas" % (len(ordem), len(achadas)))
        if lista and achadas:
            print("   " + " ".join(achadas))
    print("TOTAL caixas: %d" % total)


if __name__ == "__main__":
    main()
