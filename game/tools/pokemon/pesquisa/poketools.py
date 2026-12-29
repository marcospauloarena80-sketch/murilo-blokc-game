"""Fonte 3 — https://poketools.com/cobblemon-tracker (Next.js; grade renderizada no servidor).

As 1025 células vêm no HTML (title = "Nome · #NNN · tipos · implemented in Cobblemon|not implemented yet").
Também lê as barras por geração e uma AMOSTRA de páginas /cobblemon-pokedex/<slug> (cabeçalhos e
campos visíveis). Chunks _next/static só são listados (os dados já estão no HTML).
Uso: python3.11 poketools.py
"""
import collections, html, json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
import comum

BASE = "https://poketools.com"
AMOSTRA = ["bulbasaur", "pikachu", "raikou", "treecko", "cherrim", "snivy", "chespin", "grubbin", "grookey", "sprigatito", "irontreads"]


def texto(h):
    h = re.sub(r"<script.*?</script>|<style.*?</style>", "", h, flags=re.S)
    return re.sub(r"\n\s*\n+", "\n", html.unescape(re.sub(r"<[^>]+>", "\n", h.replace("<!-- -->", ""))))


def main():
    st, c = comum.get(BASE + "/cobblemon-tracker")
    h = c.decode("utf-8", "ignore")
    cells = re.findall(r'<a class="cell([^"]*)" title="([^"]*)" href="([^"]*)"', h)
    especies = []
    for cls, tit, href in cells:
        partes = [html.unescape(p) for p in tit.split(" · ")]
        especies.append({"nome": partes[0], "num": int(partes[1].lstrip("#")), "tipos": partes[2].split("/"),
                         "implementado": partes[-1] == "implemented in Cobblemon", "classe_on": "on" in cls.split(),
                         "url": href})
    barras = re.findall(r"Gen ([IVX]+) · ([A-Za-z]+)</?[^>]*>.*?>(\d+)<!-- --> / <!-- -->(\d+)<", h, re.S)
    txt = texto(h)
    versao = (re.findall(r"v(\d+\.\d+\.\d+)", txt) or [""])[0]
    chunks = sorted(set(re.findall(r'/_next/static/[^"]+\.js', h)))
    amostra = []
    for s in AMOSTRA:
        st2, c2 = comum.get(f"{BASE}/cobblemon-pokedex/{s}")
        h2 = c2.decode("utf-8", "ignore")
        t2 = texto(h2)
        amostra.append({"slug": s, "status": st2, "chars_texto": len(t2),
                        "cabecalhos": [html.unescape(re.sub(r"<[^>]+>", "", x)).strip() for x in re.findall(r"<h[1-3][^>]*>(.*?)</h[1-3]>", h2, re.S)][:30],
                        "menciona_implementado": bool(re.search(r"implemented in Cobblemon|not implemented", t2)),
                        "biomas_tag": len(set(re.findall(r"#?cobblemon:is_[a-z_]+", t2))),
                        "drops": "Drops" in t2 or "drops" in t2, "spawn": "Spawn" in t2 or "spawn" in t2})
    comum.salvar("poketools/tracker_especies.json", especies)
    comum.salvar("poketools/amostra_paginas.json", amostra)
    resumo = {"url": BASE + "/cobblemon-tracker", "data_acesso": comum.DATA_ACESSO, "status": st,
              "versao_cobblemon_declarada": versao, "celulas": len(especies),
              "implementadas": sum(e["implementado"] for e in especies),
              "nao_implementadas": sum(not e["implementado"] for e in especies),
              "classe_on_coerente_com_titulo": all(e["implementado"] == e["classe_on"] for e in especies),
              "barras_geracao": [{"gen": g, "regiao": r, "implementadas": int(a), "total": int(b)} for g, r, a, b in barras],
              "chunks_js_listados": len(chunks), "paginas_especie_amostradas": len(amostra),
              "amostra_status": dict(collections.Counter(a["status"] for a in amostra)), "requisicoes": comum.log()}
    comum.salvar("poketools/resumo_extracao.json", resumo)
    print(json.dumps(resumo, ensure_ascii=False))
    print(json.dumps(amostra[:2], ensure_ascii=False)[:1500])


if __name__ == "__main__":
    main()
