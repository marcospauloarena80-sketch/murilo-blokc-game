"""Fonte 7 — https://www.pokemon.com/br/pokedex

Lista completa pela API JSON pública usada pela própria página (/br/api/pokedex/kalos)
+ amostra de páginas de espécie /br/pokedex/<slug> (1 por geração + extras) para
verificar idioma das descrições, categoria e evoluções. Uso: python3.11 pokemon_com.py
"""
import collections, json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
import comum

BASE = "https://www.pokemon.com"
AMOSTRA = ["bulbasaur", "pikachu", "chikorita", "treecko", "turtwig", "snivy", "chespin", "rowlet",
           "grookey", "sprigatito", "eevee", "rotom", "meltan", "pecharunt", "wyrdeer"]


def txt(h):
    return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", h)).replace("&nbsp;", " ").strip()


def bloqueado(c):
    return b"Incapsula" in c[:3000] or b"_Incapsula_Resource" in c[:3000]


def pagina(slug, html=None):
    if html is None:
        st, c = comum.get(f"{BASE}/br/pokedex/{slug}", usar_cache=False)
        if st != 200 or bloqueado(c):
            return {"slug": slug, "status": st, "bloqueado_incapsula": bloqueado(c)}
        html = c
    st = 200
    h = html.decode("utf-8", "ignore")
    desc = [txt(m) for m in re.findall(r'<p class="version-[xy][^"]*">(.*?)</p>', h, re.S)]
    attrs = dict(zip([txt(a) for a in re.findall(r'<span class="attribute-title">(.*?)</span>', h, re.S)],
                     [txt(a) for a in re.findall(r'<span class="attribute-value">(.*?)</span>', h, re.S)]))
    evo = re.search(r'<section class="pokedex-pokemon-evolution">(.*?)</section>', h, re.S)
    evol = re.findall(r"<h3[^>]*>\s*(.*?)\s*<span", evo.group(1), re.S) if evo else []
    ingles = sum(1 for d in desc if re.search(r"\b(the|its|it|and|of)\b", d))
    return {"slug": slug, "status": st, "lang_html": (re.findall(r'<html lang="([^"]+)"', h) or [""])[0],
            "atributos": attrs, "evolucoes": [txt(e) for e in evol],
            "descricoes_n": len(desc), "descricoes_em_ingles": ingles,
            "descricao_exemplo_inicio": (desc[0][:80] + "…") if desc else ""}


def api(caminho, snapshot):
    """Tenta ao vivo; se o Imperva/Incapsula devolver o desafio anti-bot, NÃO contorna:
    registra o bloqueio e usa o instantâneo obtido na sondagem (RECON) desta mesma sessão."""
    st, c = comum.get(f"{BASE}{caminho}", usar_cache=False)
    if st == 200 and not bloqueado(c):
        return json.loads(c), {"origem": "ao_vivo", "status": st}
    snap = comum.RECON / snapshot
    info = {"origem": "instantaneo_recon", "arquivo": snapshot, "status_ao_vivo": st,
            "bloqueio": "Imperva/Incapsula (desafio anti-bot) em 08/11/2026" if bloqueado(c) else "falha"}
    return (json.loads(snap.read_text()) if snap.exists() else None), info


def main():
    br, info_br = api("/br/api/pokedex/kalos", "pk_br_api.json")
    us, info_us = api("/us/api/pokedex/kalos", "pk_us_api.json")
    if not br:
        raise SystemExit(f"API BR indisponível: {info_br}")
    lista = [{k: x.get(k) for k in ("id", "number", "name", "slug", "type", "weakness", "abilities", "height", "weight")}
             for x in br]
    lista.sort(key=lambda x: x["id"])
    nomes_us = {x["id"]: x["name"] for x in (us or [])}
    dif_nome = [{"id": x["id"], "br": x["name"], "us": nomes_us.get(x["id"])} for x in lista
                if nomes_us and nomes_us.get(x["id"]) != x["name"]]
    fraq = collections.Counter(w for x in lista for w in x["weakness"])
    amostra = [pagina(AMOSTRA[0])]  # 1 tentativa ao vivo; se bloqueada, não insiste
    if amostra[0].get("bloqueado_incapsula"):
        snap = comum.RECON / "pk_bulba.html"
        if snap.exists():
            amostra.append(pagina("bulbasaur (instantaneo_recon pk_bulba.html)", snap.read_bytes()))
    else:
        amostra += [pagina(s) for s in AMOSTRA[1:]]
    comum.salvar("pokemon_com/pokedex_kalos_br.json", lista)
    resumo = {"url_api": f"{BASE}/br/api/pokedex/kalos", "data_acesso": comum.DATA_ACESSO,
              "origem_api_br": info_br, "origem_api_us": info_us, "entradas": len(lista), "numeros_unicos": len({x['number'] for x in lista}),
              "max_id": max(x["id"] for x in lista), "entradas_api_us": len(us or []),
              "nomes_diferentes_br_vs_us": dif_nome,
              "rotulos_fraqueza_distintos": sorted(fraq), "tipos_distintos": sorted({t for x in lista for t in x["type"]}),
              "paginas_especie_amostradas": len(amostra), "amostra": amostra, "requisicoes": comum.log()}
    comum.salvar("pokemon_com/resumo_extracao.json", resumo)
    print(json.dumps({k: v for k, v in resumo.items() if k != "amostra"}, ensure_ascii=False)[:1500])
    print(json.dumps(amostra[:3], ensure_ascii=False)[:1200])


if __name__ == "__main__":
    main()
