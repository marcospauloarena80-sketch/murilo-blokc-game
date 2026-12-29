"""Cruza as fontes já extraídas (sem rede) e grava docs/pesquisa/cruzamento.json.
Uso: python3.11 cruzamento.py  (rodar depois dos demais scripts)
"""
import collections, json, os, re, sys, unicodedata
sys.path.insert(0, os.path.dirname(__file__))
import comum

S = comum.SAIDA


def ler(rel):
    p = S / rel
    if not p.exists():
        return None
    if rel.endswith(".jsonl"):
        return [json.loads(l) for l in p.read_text().splitlines() if l.strip()]
    return json.loads(p.read_text())


def n(s):
    s = unicodedata.normalize("NFKD", s or "").encode("ascii", "ignore").decode().lower()
    s = s.replace("♀", "f").replace("♂", "m")
    return re.sub(r"[^a-z0-9]", "", s)


def main():
    cob = ler("cobblemon_mod/especies.jsonl")
    cont = ler("cobblemon_mod/contagens.json")
    itens_lang = ler("cobblemon_mod/itens_lang_en_us.json")
    pkc = ler("pokemon_com/pokedex_kalos_br.json")
    ptk = ler("poketools/tracker_especies.json")
    ctl = ler("cobblemon_tools/lista_api.json")
    jc = ler("jornadas_ptbr.json")
    wit = ler("wiki/itens_wiki.json")
    wbo = ler("wiki/bolas_wiki.json")
    wfu = ler("wiki/formas_unicas.json")
    out = {"data": comum.DATA_ACESSO, "contagens": {}, "divergencias": {}}
    C = {e["num"]: e for e in cob}
    out["contagens"]["cobblemon_mod"] = {k: cont[k] for k in ("especies_json", "implementadas", "nao_implementadas",
                                                               "formas_total", "especies_com_formas", "itens_lang_en_us")}
    out["contagens"]["pokemon_com"] = {"entradas": len(pkc)}
    out["contagens"]["poketools"] = {"celulas": len(ptk), "implementadas": sum(e["implementado"] for e in ptk)}
    base_ct = [x for x in ctl if x["form"] == "normal"]
    out["contagens"]["cobblemon_tools"] = {"entradas_api": len(ctl), "especies_base": len(base_ct),
                                           "modeladas_base": sum(x["modelado"] for x in base_ct),
                                           "formas_nao_normal": len(ctl) - len(base_ct),
                                           "formas_nao_normal_modeladas": sum(x["modelado"] for x in ctl if x["form"] != "normal")}
    if jc:
        out["contagens"]["jornadascobblemon"] = {"especies": len(jc["especies"]), "formas_especiais": len(jc.get("formas_especiais") or [])}
    out["contagens"]["wiki"] = {"itens_infobox": wit["total"], "itens_por_tipo": wit["por_tipo"], "bolas": wbo["total"],
                                "bolas_modernas": wbo["modernas"], "bolas_ancestrais": wbo["ancestrais"],
                                "formas_unicas_linhas": wfu["total_linhas"],
                                "formas_unicas_por_secao": {s["secao"]: s["total_linhas"] for s in wfu["secoes"]}}
    D = out["divergencias"]
    # 1. implementado: Cobblemon x poketools
    P = {e["num"]: e for e in ptk}
    D["implementado_cobblemon_vs_poketools"] = [{"num": k, "cobblemon": C[k]["implementado"], "poketools": P[k]["implementado"]}
                                                for k in sorted(C) if k in P and C[k]["implementado"] != P[k]["implementado"]]
    # 2. implementado Cobblemon x "modelled" cobblemon.tools (formas base)
    T = {x["national_dex"]: x for x in base_ct}
    d2 = [{"num": k, "nome": C[k]["nome"], "cobblemon_implementado": C[k]["implementado"], "cobblemon_tools_modelado": T[k]["modelado"]}
          for k in sorted(C) if k in T and C[k]["implementado"] != T[k]["modelado"]]
    D["implementado_cobblemon_vs_modelado_cobblemon_tools"] = {"total": len(d2), "lista": d2}
    # 3. nomes
    fontes_nome = {"pokemon_com": {x["id"]: x["name"] for x in pkc}, "poketools": {e["num"]: e["nome"] for e in ptk},
                   "cobblemon_tools": {x["national_dex"]: x["display_name"] for x in base_ct}}
    if jc:
        fontes_nome["jornadascobblemon"] = {x["id"]: x["nome"] for x in jc["especies"]}
    nomes = []
    for k in sorted(C):
        ref = n(C[k]["nome"])
        dif = {f: m[k] for f, m in fontes_nome.items() if k in m and n(m[k]) != ref}
        if dif:
            nomes.append({"num": k, "cobblemon": C[k]["nome"], **dif})
    D["nomes_normalizados_diferentes"] = {"total": len(nomes), "lista": nomes}
    # 4. tipos
    tp = {"pokemon_com": {x["id"]: x["type"] for x in pkc}, "poketools": {e["num"]: e["tipos"] for e in ptk},
          "cobblemon_tools": {x["national_dex"]: x["types"] for x in base_ct}}
    if jc:
        tp["jornadascobblemon"] = {x["id"]: x["tipos"] for x in jc["especies"] if x["tipos"]}
    tipos = []
    for k in sorted(C):
        ref = sorted(t.lower() for t in C[k]["tipos"])
        dif = {f: m[k] for f, m in tp.items() if k in m and sorted(t.lower() for t in m[k]) != ref}
        if dif:
            tipos.append({"num": k, "nome": C[k]["nome"], "cobblemon": C[k]["tipos"], **dif})
    D["tipos_diferentes"] = {"total": len(tipos), "lista": tipos}
    # 5. geração
    pasta_ger = {"generation1": 1, "generation2": 2, "generation3": 3, "generation4": 4, "generation5": 5, "generation6": 6,
                 "generation7": 7, "generation7b": 7, "generation8": 8, "generation8a": 8, "generation9": 9}
    ger = [{"num": k, "nome": C[k]["nome"], "pasta_cobblemon": C[k]["pasta_geracao"], "cobblemon_tools": T[k]["generation"]}
           for k in sorted(C) if k in T and pasta_ger[C[k]["pasta_geracao"]] != T[k]["generation"]]
    D["geracao_pasta_cobblemon_vs_cobblemon_tools"] = {"total": len(ger), "lista": ger}
    # 6. formas
    formas_cob = collections.Counter()
    for e in cob:
        for f in e["formas"]:
            formas_cob[(f["nome"] or "").lower()] += 1
    mega_cob = sum(v for k, v in formas_cob.items() if "mega" in k)
    gmax_cob = sum(v for k, v in formas_cob.items() if "gmax" in k)
    ct_forms = collections.Counter(x["form"] for x in ctl if x["form"] != "normal")
    jc_tag = collections.Counter(f["tag"] for f in (jc or {}).get("formas_especiais") or [])
    D["formas"] = {
        "cobblemon_formas_total": cont["formas_total"], "cobblemon_mega": mega_cob, "cobblemon_gmax": gmax_cob,
        "cobblemon_tools_formas_nao_normal": sum(ct_forms.values()),
        "cobblemon_tools_mega": sum(v for k, v in ct_forms.items() if k.startswith("mega")),
        "cobblemon_tools_gmax": ct_forms.get("gmax", 0),
        "jornadas_mega": jc_tag.get("mega", 0), "jornadas_gmax": jc_tag.get("gmax", 0),
        "wiki_formas_unicas_linhas_visuais": wfu["total_linhas"],
        "nota": "Cobblemon conta formas declaradas nos species JSON (inclui regionais, mega, gmax, gênero, cosméticas); "
                "cobblemon.tools expõe 1 entrada por forma com página; Jornadas lista só Mega+Gmax; wiki Unique Forms são "
                "variantes puramente visuais (aspects), não formas de espécie.",
    }
    # 7. itens: lang Cobblemon x wiki
    lang_n = {n(v): (k, v) for k, v in itens_lang.items()}
    wiki_n = {n(i["titulo"]): i for i in wit["itens"]}
    so_lang = sorted(v for k, (_, v) in lang_n.items() if k not in wiki_n)
    so_wiki = sorted(i["titulo"] for k, i in wiki_n.items() if k not in lang_n and i["tipo"] != "bloco")
    D["itens_lang_vs_wiki"] = {"lang_total": len(itens_lang), "wiki_total": wit["total"],
                               "em_ambos": len(set(lang_n) & set(wiki_n)),
                               "so_no_lang": {"total": len(so_lang), "lista": so_lang},
                               "so_na_wiki_exceto_blocos": {"total": len(so_wiki), "lista": so_wiki}}
    nao_bola = {"iron_ball", "light_ball", "smoke_ball"}  # held items com sufixo _ball
    bolas_lang = sorted(v for k, v in itens_lang.items() if k.endswith("_ball") and k not in nao_bola)
    bolas_wiki = {n(b["nome"]) for b in wbo["bolas"]}
    D["bolas_lang_vs_wiki"] = {"lang_sufixo_ball_excluindo_held": len(bolas_lang), "held_items_com_sufixo_ball": sorted(nao_bola), "wiki": wbo["total"],
                               "so_no_lang": [b for b in bolas_lang if n(b) not in bolas_wiki],
                               "so_na_wiki": sorted(b["nome"] for b in wbo["bolas"] if n(b["nome"]) not in {n(x) for x in bolas_lang}),
                               "wiki_texto_diz": "48 variations (Usage › Catching Pokémon) — a página lista 33 + 16 = 49 seções; "
                                                 "Strange Ball não tem item de inventário"}
    # 8. pokemon.com rótulos de fraqueza com idioma misturado
    fraq = sorted({w for x in pkc for w in x["weakness"]})
    D["pokemon_com_fraquezas_idioma_misto"] = fraq
    comum.salvar("cruzamento.json", out)
    print(json.dumps({k: (v if not isinstance(v, dict) or "lista" not in v else v["total"]) for k, v in D.items()}, ensure_ascii=False, default=str)[:3000])


if __name__ == "__main__":
    main()
