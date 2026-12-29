"""Fonte 1 — https://cobblemon.tools/pokedex/ (HTML renderizado no servidor).

1. Índice /pokedex/ (grade com filtro "Modelled" ligado por padrão) + sitemaps.
2. Lista completa via o mesmo endpoint que o filtro da página usa (POST /api/v1/pokedex/search),
   variando implemented=true/false e form=all/normal.
3. AMOSTRA de páginas de espécie (/pokedex/pokemon/<slug>): 60 páginas — formas base espalhadas
   pelas 9 gerações + formas regionais/mega/gmax + não modeladas. Registrado como amostra.
4. Páginas de item que a amostra expõe (/pokedex/items/<id>): tenta cada id distinto visto nos drops.
Imagens (sprite.png, .gltf) NÃO são baixadas. Uso: python3.11 cobblemon_tools.py
"""
import collections, html, json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
import comum

BASE = "https://cobblemon.tools"
FILTRO = {"species": "", "types": ["all"], "generations": ["all"], "ev_yields": ["all"], "riding": "all"}


def limpo(s):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", s))).strip()


def especie(url):
    st, c = comum.get(BASE + url)
    if st != 200:
        return {"url": url, "status": st}
    h = c.decode("utf-8", "ignore")
    bloco = lambda cls: (re.search(r'class="poke-info-block %s">(.*?)</div>\s*</div>' % cls, h, re.S) or [None, ""])[1]
    hab = re.findall(r'class="info-chip info-chip-link( info-chip-hidden)?"\s*href="[^"]*"\s*>\s*([^<]+?)\s*(?:<span>|</a>)', bloco("poke-info-block-abilities"), re.S)
    evs = [limpo(x) for x in re.findall(r'<p class="info-chip">(.*?)</p>', bloco("poke-info-block-evs"), re.S)]
    drops = [{"item_id": i, "nome": limpo(n), "chance": ch, "quantidade": q} for i, n, ch, q in re.findall(
        r'src="/pokedex/items/([^/"]+)/sprite\.png".*?<p>(.*?)</p>.*?Chance:\s*([^<]+)</span>\s*<span>Quantity:\s*([^<]+)</span>', h, re.S)]
    stats = dict(zip(re.findall(r'class="stat-label">([^<]+)<', h), map(int, re.findall(r'class="stat-value">(\d+)<', h))))
    spawns = []
    for sc in re.findall(r'<div class="spawn-condition"[^>]*>(.*?)</section>|<div class="spawn-condition"[^>]*>(.*?)(?=<div class="spawn-condition"|</section>)', h, re.S):
        sc = sc[0] or sc[1]
        cards = {limpo(t): [limpo(p) for p in re.findall(r'<p class="spawn-detail">(.*?)</p>', corpo, re.S)]
                 for t, corpo in re.findall(r'<div class="spawn-card">\s*<h3>(.*?)</h3>(.*?)</div>', sc, re.S)}
        spawns.append(cards)
    golpes = {}
    for tab in ("levelup", "tm", "egg", "tutor"):
        m = re.search(r'<div id="%s" class="tabcontent">(.*?)(?=<div id="(?:levelup|tm|egg|tutor)" class="tabcontent">|</section>)' % tab, h, re.S)
        golpes[tab] = len(re.findall(r"<tr", m.group(1))) - 1 if m else 0
    desc = re.search(r'<meta name="description" content="Cobblemon Pokédex Entry - see moves, abilities, EV yields, and more\. (.*?)"', h, re.S)
    return {
        "url": url, "status": st,
        "titulo": limpo((re.search(r"<title>(.*?)</title>", h, re.S) or [None, ""])[1]),
        "ndex": (re.findall(r"#(\d{4})", limpo(h[h.find("<body"):h.find("<body") + 20000])) or [""])[0],
        "tipos": [limpo(t) for t in re.findall(r'class="pkm-type[^"]*"[^>]*>(.*?)</p>', h, re.S)][:2],
        "habilidades": [{"nome": n.strip(), "oculta": bool(o)} for o, n in hab],
        "ev_yield": evs, "drops": drops, "stats": stats,
        "spawn_opcoes_declaradas": (re.findall(r"(\d+) spawn options", h) or [None])[0],
        "spawns": spawns, "golpes_por_metodo": {k: max(v, 0) for k, v in golpes.items()},
        "modelo_3d_url": (re.findall(r'data-model-url="([^"]+)"', h) or [""])[0],
        "descricao_chars": len(desc.group(1)) if desc else 0,
    }


def escolher_amostra(lista):
    base = [x for x in lista if x["form"] == "normal"]
    por_ger = collections.defaultdict(list)
    for x in base:
        por_ger[x["generation"]].append(x)
    escolha = []
    for g in sorted(por_ger):  # 5 por geração, espaçadas, de modeladas
        xs = sorted([x for x in por_ger[g] if x["_impl"]], key=lambda x: x["national_dex"])
        passo = max(1, len(xs) // 5)
        escolha += xs[::passo][:5]
    formas = [x for x in lista if x["form"] != "normal" and x["_impl"]]
    for f in ("alolan", "galarian", "hisuian", "paldean", "mega", "gmax", "region-bias-hisui", "female"):
        escolha += [x for x in formas if x["form"] == f][:1]
    nao = sorted([x for x in base if not x["_impl"]], key=lambda x: x["national_dex"])
    escolha += nao[:: max(1, len(nao) // 7)][:7]
    vistos, out = set(), []
    for x in escolha:
        if x["url"] not in vistos:
            vistos.add(x["url"]); out.append(x)
    return out[:60]


def main():
    st, c = comum.get(BASE + "/pokedex/")
    h = c.decode("utf-8", "ignore")
    grade = sorted(set(re.findall(r'href="(/pokedex/pokemon/[^"]+)"', h)))
    sm = {}
    for s in ("/sitemap.xml", "/sitemaps/pokedex.xml", "/sitemaps/main.xml"):
        _, cc = comum.get(BASE + s)
        sm[s] = re.findall(r"<loc>([^<]+)</loc>", cc.decode())
    consultas = {}
    for impl in (True, False):
        for form in ("all", "normal"):
            _, d = comum.get_json(BASE + "/api/v1/pokedex/search", dict(FILTRO, implemented=impl, form=form))
            consultas[f"implemented={impl},form={form}"] = d["results"]
    lista = [dict(x, _impl=True) for x in consultas["implemented=True,form=all"]] + \
            [dict(x, _impl=False) for x in consultas["implemented=False,form=all"]]
    amostra = escolher_amostra(lista)
    paginas = [dict(especie(x["url"]), geracao=x["generation"], forma=x["form"], modelado=x["_impl"]) for x in amostra]
    ids_item = sorted({d["item_id"] for p in paginas for d in p.get("drops", [])})
    itens = []
    for i in ids_item:
        s, _ = comum.get(f"{BASE}/pokedex/items/{i}")
        itens.append({"item_id": i, "url": f"/pokedex/items/{i}", "status": s})
    lista_out = [{k: v for k, v in x.items() if k != "_impl"} | {"modelado": x["_impl"]} for x in lista]
    comum.salvar("cobblemon_tools/lista_api.json", lista_out)
    comum.salvar("cobblemon_tools/amostra_especies.json", paginas)
    comum.salvar("cobblemon_tools/paginas_itens.json", itens)
    resumo = {
        "data_acesso": comum.DATA_ACESSO,
        "indice_pokedex_links_especie": len(grade),
        "sitemaps": {k: len(v) for k, v in sm.items()},
        "api_consultas": {k: len(v) for k, v in consultas.items()},
        "especies_distintas_api": len({x["national_dex"] for x in lista}),
        "entradas_api_total": len(lista),
        "formas_por_rotulo": collections.Counter(x["form"] for x in lista).most_common(),
        "por_geracao_modeladas_base": dict(sorted(collections.Counter(x["generation"] for x in lista if x["_impl"] and x["form"] == "normal").items())),
        "por_geracao_nao_modeladas_base": dict(sorted(collections.Counter(x["generation"] for x in lista if not x["_impl"] and x["form"] == "normal").items())),
        "amostra_paginas_especie": len(paginas), "amostra_status": collections.Counter(p["status"] for p in paginas),
        "amostra_com_modelo_3d": sum(1 for p in paginas if p.get("modelo_3d_url")),
        "amostra_drops_total": sum(len(p.get("drops", [])) for p in paginas),
        "itens_distintos_nos_drops": len(ids_item), "paginas_item_status": collections.Counter(i["status"] for i in itens),
        "requisicoes": comum.log(),
    }
    comum.salvar("cobblemon_tools/resumo_extracao.json", resumo)
    print(json.dumps(resumo, ensure_ascii=False, default=str)[:2500])


if __name__ == "__main__":
    main()
