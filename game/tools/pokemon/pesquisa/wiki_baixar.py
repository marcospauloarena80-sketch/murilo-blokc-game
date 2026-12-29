"""Fonte 4/5/6 — wiki.cobblemon.com via api.php (MediaWiki 1.39).

Baixa: siteinfo, todas as páginas ns0 (allpages, com e sem redirecionamento),
todas as categorias e seus membros, e o wikitext de TODAS as páginas ns0 em lotes
de 50 títulos (prop=revisions|categories|templates). O wikitext completo fica só no
cache local (licença CC BY 4.0, mas não versionamos textos longos); no repo vai
o índice de páginas e os dados estruturados extraídos por wiki_extrair.py.

Uso: python3.11 wiki_baixar.py
"""
import json, sys
from urllib.parse import urlencode
sys.path.insert(0, __import__("os").path.dirname(__file__))
import comum

API = "https://wiki.cobblemon.com/api.php"


def q(**params):
    params.update(format="json", formatversion="2")
    st, d = comum.get_json(API + "?" + urlencode(params))
    if st != 200:
        raise SystemExit(f"falha {st} em {params}")
    return d


def paginado(chave_lista, **params):
    out, cont = [], {}
    while True:
        d = q(action="query", **params, **cont)
        out += d["query"][chave_lista]
        if "continue" not in d:
            return out
        cont = d["continue"]


def main():
    site = q(action="query", meta="siteinfo", siprop="general|statistics|rightsinfo")["query"]
    todas = paginado("allpages", list="allpages", apnamespace=0, aplimit=500)
    redirs = paginado("allpages", list="allpages", apnamespace=0, aplimit=500, apfilterredir="redirects")
    cats = paginado("allcategories", list="allcategories", aclimit=500, acprop="size")
    membros = {}
    for c in cats:
        nome = c["category"]
        membros[nome] = [m["title"] for m in paginado(
            "categorymembers", list="categorymembers", cmtitle="Category:" + nome, cmlimit=500)]
    titulos = [p["title"] for p in todas]
    paginas = []
    for i in range(0, len(titulos), 50):
        lote = titulos[i:i + 50]
        cont = {}
        acum = {}
        while True:  # prop=categories/templates podem paginar
            d = q(action="query", prop="revisions|categories|templates|info", rvprop="content|timestamp",
                  rvslots="main", cllimit="max", tllimit="max", titles="|".join(lote), **cont)
            for p in d["query"]["pages"]:
                a = acum.setdefault(p["title"], {"titulo": p["title"], "pageid": p.get("pageid"),
                                                 "categorias": [], "predefinicoes": []})
                if "revisions" in p:
                    r = p["revisions"][0]
                    a["wikitext"] = r["slots"]["main"]["content"]
                    a["revisao"] = r["timestamp"]
                a["redirecionamento"] = p.get("redirect", False)
                a["tamanho"] = p.get("length")
                a["categorias"] += [c["title"].removeprefix("Category:") for c in p.get("categories", [])]
                a["predefinicoes"] += [t["title"] for t in p.get("templates", [])]
            if "continue" not in d:
                break
            cont = d["continue"]
        paginas += list(acum.values())
        print(f"lote {i // 50 + 1}: {len(lote)} títulos", file=sys.stderr)
    # cache completo (com wikitext) fora do repo
    (comum.CACHE / "wiki_paginas_completas.json").write_text(json.dumps(paginas, ensure_ascii=False))
    indice = [{k: v for k, v in p.items() if k != "wikitext"} | {"chars_wikitext": len(p.get("wikitext", ""))}
              for p in paginas]
    for p in indice:
        p["predefinicoes"] = sorted(set(p["predefinicoes"]))
        p["categorias"] = sorted(set(p["categorias"]))
    comum.salvar("wiki/paginas_ns0.jsonl", indice)
    comum.salvar("wiki/categorias.json", {"categorias": cats, "membros": membros})
    comum.salvar("wiki/siteinfo.json", {
        "sitename": site["general"]["sitename"], "generator": site["general"]["generator"],
        "licenca": site["rightsinfo"], "estatisticas": site["statistics"],
        "allpages_ns0": len(todas), "redirecionamentos_ns0": len(redirs),
        "artigos_ns0_nao_redirecionamento": len(todas) - len(redirs),
        "data_acesso": comum.DATA_ACESSO, "requisicoes": comum.log()})
    print(json.dumps({"ns0": len(todas), "redirs": len(redirs), "cats": len(cats),
                      "paginas_baixadas": len(paginas), "log": comum.log()}, ensure_ascii=False))


if __name__ == "__main__":
    main()
