"""Extrai dados estruturados do wikitext baixado por wiki_baixar.py.

Saídas (docs/pesquisa/wiki/):
  itens_wiki.json     — todos os itens nomeados em infoboxes da wiki (ns0), com
                        categorias, descrição curta (EN), obtenção, receitas, efeito.
  bolas_wiki.json     — 33 Poké Balls + Ancient: multiplicador/condição, receita, cores.
  formas_unicas.json  — todas as linhas de todas as seções de Pokémon/Unique Forms.
  receitas_wiki.json  — todas as interfaces de receita (crafting/cooking/brewing/...).
Uso: python3.11 wiki_extrair.py
"""
import json, re, sys, unicodedata, collections
sys.path.insert(0, __import__("os").path.dirname(__file__))
import comum
from wikitexto import predefinicoes, parametros, itemslot, limpar, secoes, tabelas, frases


def norm(s):
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()
    s = s.replace("_", " ")
    return re.sub(r"\s+", " ", s).strip()


PAGINAS = json.loads((comum.CACHE / "wiki_paginas_completas.json").read_text())
POR_TITULO = {p["titulo"]: p for p in PAGINAS}
CONTEUDO = [p for p in PAGINAS if not p["redirecionamento"]]
REDIR = {}
for p in PAGINAS:
    if p["redirecionamento"]:
        m = re.search(r"#REDIRECT\s*\[\[([^\]]+)\]\]", p.get("wikitext", ""), re.I)
        if m:
            alvo, _, ancora = m.group(1).partition("#")
            REDIR[p["titulo"]] = (alvo.strip().replace("_", " "), ancora.strip())

CHAVES_NAO_SLOT = {"output", "shapeless", "title", "link", "fuel", "num", "name", "description", "tooltip"}


# ---------- receitas ----------
def extrair_receitas():
    rec = []
    for p in CONTEUDO:
        wt = p["wikitext"]
        nomes = {n for n, *_ in predefinicoes(wt) if n.endswith("Interface")}
        todas = predefinicoes(wt, nomes | {"CraftingInterface", "CookingInterface", "BrewingInterface",
                                          "SmithingInterface", "SmeltingInterface", "FurnaceInterface",
                                          "StonecutterInterface", "FletchingInterface"})
        for nome, bruto, ini, _ in todas:
            par = parametros(bruto)
            if "output" not in par:
                continue
            saidas, qtd = itemslot(par["output"])
            entradas = {k: itemslot(v)[0] for k, v in par.items() if k not in CHAVES_NAO_SLOT and "{{ItemSlot" in v}
            n = max(1, len(saidas))
            for i in range(n):
                ent = {}
                for slot, lst in entradas.items():
                    if not lst:
                        continue
                    ent[slot] = lst[i] if len(lst) == n and n > 1 else ("; ".join(lst) if len(lst) > 1 else lst[0])
                rec.append({"tipo": nome.replace("Interface", "").lower(), "pagina": p["titulo"],
                            "saida": saidas[i] if saidas else "", "quantidade": qtd,
                            "sem_forma": par.get("shapeless", "").lower() == "true", "entradas": ent})
    return rec


RECEITAS = extrair_receitas()
REC_POR_SAIDA = collections.defaultdict(list)
for r in RECEITAS:
    REC_POR_SAIDA[norm(r["saida"])].append(r)
USOS_POR_ENTRADA = collections.defaultdict(set)
for r in RECEITAS:
    for v in r["entradas"].values():
        for x in v.split("; "):
            USOS_POR_ENTRADA[norm(x)].add(r["saida"])


# ---------- nomes de itens a partir das infoboxes ----------
def nomes_infobox():
    achados = []  # (nome, pagina, pos, predefinicao)
    for p in CONTEUDO:
        wt = p["wikitext"]
        for nome, bruto, ini, _ in predefinicoes(wt, None) + predefinicoes(wt, {"InfoboxItem"}):
            if not (nome.startswith("Infobox") or nome.lower().startswith("berry_infobox")):
                continue
            if nome in ("InfoboxVersion", "InfoboxStructure"):
                continue
            par = parametros(bruto)
            tips = [(k, v) for k, v in par.items() if re.fullmatch(r"itemtooltip\d*", k) and v]
            if not tips and par.get("title"):
                tips = [("title", par["title"])]
            for _, v in tips:
                achados.append((limpar(v), p["titulo"], ini, nome))
    return achados


def secao_em(pagina, pos):
    """Seção mais interna que contém pos."""
    melhor = None
    for n, tit, ini, fim in secoes(pagina["wikitext"]):
        if ini <= pos < fim and (melhor is None or n > melhor[0]):
            melhor = (n, tit, ini, fim)
    return melhor


def lead(wt):
    """Texto antes do primeiro título, sem infobox."""
    m = re.search(r"^==", wt, re.M)
    corpo = wt[:m.start()] if m else wt
    return limpar(corpo)


def linha_tabela(nome_n, paginas):
    """Procura a linha de tabela que nomeia o item e devolve (pagina, celula_efeito, cabecalhos)."""
    for t in paginas:
        p = POR_TITULO.get(t)
        if not p or p["redirecionamento"]:
            continue
        for tb in tabelas(p["wikitext"]):
            for ln in tb["linhas"]:
                txts = [limpar(c) for c in ln]
                bruto_nomes = [norm(x) for x in txts]
                imgs = [norm(re.sub(r"\.png.*", "", m)) for c in ln for m in re.findall(r"ScaledImage\|([^|}]+)", c)]
                if nome_n in bruto_nomes or nome_n in imgs or any(b.startswith(nome_n + " ") for b in bruto_nomes if len(b) < len(nome_n) + 4):
                    cab = [limpar(c) for c in (tb["cabecalhos"][-1] if tb["cabecalhos"] else [])]
                    pares = [(h, x) for h, x, b in zip(cab if len(cab) == len(txts) else [""] * len(txts), txts, bruto_nomes)
                             if b != nome_n and x and not b.startswith(nome_n) and not re.fullmatch(r"[\d.,%\-– x×]+", x)]
                    if pares:
                        if len(cab) == len(txts) and len(pares) > 1:
                            return t, "; ".join(f"{h}: {x}" if h else x for h, x in pares), cab
                        return t, max((x for _, x in pares), key=len), cab
    return None


def _resumo(t):
    t = frases(t, 2, 260)
    return "" if re.fullmatch(r"[\W_]*", t) else t


def obtencao(wt, ini, fim):
    seg = wt[ini:fim]
    out = []
    for n, tit, a, b in secoes(seg):
        if norm(tit) in ("obtaining",):
            sub = seg[a:b]
            subs = [(tt, aa, bb) for nn, tt, aa, bb in secoes(sub) if nn == n + 1]
            if not subs:
                out.append({"metodo": "geral", "resumo": _resumo(limpar(sub))})
            for tt, aa, bb in subs:
                bloco = sub[aa:bb]
                item = {"metodo": tt, "resumo": _resumo(limpar(bloco))}
                dr = [l for tb in tabelas(bloco) for l in tb["linhas"]]
                if dr:
                    item["linhas_tabela"] = len(dr)
                    if norm(tt) == "drops":
                        item["drops"] = [[limpar(c) for c in l][:4] for l in dr][:60]
                out.append(item)
    return out


EFEITO_RE = re.compile(r"\b(restor|increas|boost|rais|evolv|heal|cure|halv|prevent|lower|reduc|chang|grant|allow|"
                       r"catch rate|doubl|protect|power|damage|level|EV|nature|move|stat)", re.I)


def classificar(nome, cats, pagina):
    n = nome.lower()
    regras = [("poke_ball", n.endswith(" ball") and pagina in ("Poké Ball", "Ancient Poké Ball")),
              ("berry", n.endswith(" berry")), ("mint_folha", n.endswith("mint leaf")), ("mint_semente", n.endswith("mint seed")),
              ("mint", n.endswith(" mint")), ("apricorn_semente", "apricorn seed" in n), ("apricorn", n.endswith(" apricorn")),
              ("exp_candy", n.startswith("exp. candy") or n == "rare candy"), ("vitamina", pagina == "Vitamin"),
              ("pena", n.endswith(" feather") and pagina == "Feather"), ("fossil", pagina == "Fossil"),
              ("gema_tipo", n.endswith(" gem")), ("pedra_evolucao", pagina == "Evolution Stone"),
              ("doce_alcremie", pagina == "Sweet"), ("tm", pagina in ("Technical Machine", "Faintfulness/Technical Machine")),
              ("hyper_training", pagina == "Hyper Training"), ("candy_status", n.endswith(" candy") and pagina != "Exp. Candy"),
              ("item_evolucao", "Evolution item" in cats), ("held_item", "Held item" in cats), ("remedio", "Medicine" in cats),
              ("comida", "Food" in cats or "Cooking" in cats), ("bloco", "Block" in cats or "Blocks" in cats), ("item", True)]
    return next(k for k, ok in regras if ok)


# Nomes que aparecem em infobox mas não são itens (registrado em itens_wiki.json -> excluidos)
EXCLUIDOS = {"bulbasaur": "imagem de exemplo na infobox da página Pokédex",
             "placement for mutating (3x3)": "diagrama de plantio na página Berry Tree"}
RASCUNHO = ("Faintfulness/", "Noof/")


def itens():
    achados = nomes_infobox()
    achados.sort(key=lambda a: a[1].startswith(RASCUNHO))  # páginas de rascunho de usuário por último
    por_nome = collections.OrderedDict()
    for nome, pag, pos, pred in achados:
        if not nome or norm(nome) in EXCLUIDOS:
            continue
        k = norm(nome)
        if k not in por_nome:
            por_nome[k] = {"nome": nome, "fontes": []}
        por_nome[k]["fontes"].append({"pagina": pag, "pos": pos, "predefinicao": pred})
    # aliases (redirecionamentos)
    alias = collections.defaultdict(list)
    for t, (alvo, anc) in REDIR.items():
        alias[norm(anc or t)].append(t)
        alias[norm(t)].append(t)
    out = []
    for k, d in por_nome.items():
        nome = d["nome"]
        # casa: seção com o mesmo nome > página própria > fonte da infobox
        casa = None
        for f in d["fontes"]:
            pg = POR_TITULO[f["pagina"]]
            s = secao_em(pg, f["pos"])
            if s and norm(s[1]) == k:
                casa = (pg, s[2], s[3], "secao:" + s[1]); break
        if not casa and nome in POR_TITULO and not POR_TITULO[nome]["redirecionamento"]:
            pg = POR_TITULO[nome]; casa = (pg, 0, len(pg["wikitext"]), "pagina")
        if not casa:
            pg = POR_TITULO[d["fontes"][0]["pagina"]]; casa = (pg, 0, len(pg["wikitext"]), "pagina_grupo")
        pg, ini, fim, tipo_casa = casa
        wt = pg["wikitext"]
        seg = wt[ini:fim]
        desc = frases(lead(seg) if tipo_casa != "pagina_grupo" else lead(wt), 2, 300)
        paginas_tab = [pg["titulo"], "Held Item", "Berry", "Item"]
        lt = linha_tabela(k, paginas_tab)
        if pg["titulo"] in ("Poké Ball", "Ancient Poké Ball"):
            efeito = " ".join(f for f in re.split(r"(?<=[.])\s+", limpar(seg)) if "catch rate" in f.lower())[:400]
        elif lt:
            efeito = frases(lt[1], 2, 300)
        else:
            fr = [f for f in re.split(r"(?<=[.])\s+", lead(seg)) if EFEITO_RE.search(f)]
            efeito = frases(" ".join(fr), 2, 300) if fr else ""
        ob = obtencao(wt, ini, fim) or (obtencao(wt, 0, len(wt)) if tipo_casa != "pagina" else [])
        recs = REC_POR_SAIDA.get(k, [])
        cats = sorted(set(pg["categorias"]))
        out.append({
            "titulo": nome,
            "tipo": classificar(nome, cats, pg["titulo"]),
            "pagina_wiki": pg["titulo"] + ("#" + tipo_casa.split(":", 1)[1] if tipo_casa.startswith("secao:") else ""),
            "documentacao": tipo_casa.split(":")[0],
            "categorias": cats,
            "descricao": desc,
            "efeito": efeito,
            "efeito_fonte": ("tabela:" + lt[0]) if (lt and pg["titulo"] not in ("Poké Ball", "Ancient Poké Ball")) else ("texto" if efeito else ""),
            "obtencao": ob,
            "receitas": [{kk: vv for kk, vv in r.items() if kk != "saida"} for r in recs],
            "usado_em_receitas_de": sorted(USOS_POR_ENTRADA.get(k, set()))[:40],
            "aliases_redirecionamento": sorted(set(alias.get(k, []))),
        })
    return out


# ---------- Poké Balls ----------
CORES = ["red", "yellow", "green", "blue", "pink", "black", "white"]


def bolas():
    out = []
    for pagina, ancestral in (("Poké Ball", False), ("Ancient Poké Ball", True)):
        wt = POR_TITULO[pagina]["wikitext"]
        for n, tit, a, b in secoes(wt):
            if n != 3 or not tit.endswith("Ball"):
                continue
            seg = wt[a:b]
            txt = limpar(seg)
            frs = re.split(r"(?<=[.])\s+", txt)
            taxa = [f for f in frs if "catch rate" in f.lower()]
            mult = sorted(set(re.findall(r"(\d+(?:\.\d+)?)\s*[×x]", " ".join(taxa))), key=float)
            recs = REC_POR_SAIDA.get(norm(tit), [])
            ingred = [v for r in recs for v in r["entradas"].values()]
            cores = sorted({c for v in ingred for c in CORES if v.lower().startswith(c + " apricorn")})
            ib = predefinicoes(seg, {"InfoboxItem"})
            imgs = [v for k, v in parametros(ib[0][1]).items() if k.startswith("image")] if ib else []
            tier = next((f for f in frs if "tier" in f.lower() or "basic" in f.lower()), "")
            out.append({
                "nome": tit, "ancestral": ancestral, "pagina_wiki": f"{pagina}#{tit}",
                "nivel_tier": frases(tier, 1, 160),
                "multiplicadores": [float(x) for x in mult],
                "condicao_captura": frases(" ".join(taxa), 4, 500),
                "efeito_extra": frases(" ".join(f for f in frs if re.search(r"upon capture|friendship|restore|heal", f, re.I)), 2, 300),
                "receita": [{kk: vv for kk, vv in r.items() if kk != "saida"} for r in recs],
                "cores_apricorn_receita": cores,
                "ingredientes": sorted(set(ingred)),
                "imagens_modelo_wiki": imgs,
                "obtencao_texto": frases(" ".join(f for f in frs if re.search(r"craft|obtain|loot|found|unobtainable", f, re.I)), 2, 300),
            })
    return out


# ---------- Unique Forms ----------
def formas_unicas():
    wt = POR_TITULO["Pokémon/Unique Forms"]["wikitext"]
    out = []
    for n, tit, a, b in secoes(wt):
        seg = wt[a:b]
        # só tabelas diretamente nesta seção (antes da próxima subseção)
        prox = re.search(r"^==", seg, re.M)
        proprio = seg[:prox.start()] if prox else seg
        tbs = tabelas(proprio)
        if not tbs:
            continue
        intro = frases(limpar(re.sub(r"^\{\|.*?^\|\}", "", proprio, flags=re.M | re.S)), 2, 400)
        linhas = []
        for tb in tbs:
            cab = [limpar(c) for c in tb["cabecalhos"][0]] if tb["cabecalhos"] else []
            for ln in tb["linhas"]:
                reg = {}
                for i, c in enumerate(ln):
                    chave = cab[i] if i < len(cab) else f"col{i}"
                    if chave in ("Form", "Shiny Form"):
                        reg[chave + " (arquivos)"] = re.findall(r"\[\[File:([^|\]]+)", c)
                    elif chave == "Description":
                        reg["Description (resumo)"] = frases(limpar(c), 2, 320)
                    else:
                        reg[chave] = limpar(c)
                linhas.append(reg)
        out.append({"secao": tit, "nivel": n, "introducao": intro, "colunas": cab, "total_linhas": len(linhas), "linhas": linhas})
    return out


def main():
    its = itens()
    bs = bolas()
    fu = formas_unicas()
    comum.salvar("wiki/receitas_wiki.json", RECEITAS)
    comum.salvar("wiki/itens_wiki.json", {
        "fonte": "https://wiki.cobblemon.com (api.php, prop=revisions)", "licenca_fonte": "CC BY 4.0",
        "data_acesso": comum.DATA_ACESSO,
        "metodo": "nomes = parâmetros itemtooltipN/title de todas as Infobox* das 357 páginas ns0 não-redirecionamento; "
                  "descrição/efeito = 1–2 frases do texto (EN) da seção/página; receitas = *Interface cujo output é o item.",
        "excluidos": EXCLUIDOS, "total": len(its), "por_tipo": dict(collections.Counter(i["tipo"] for i in its).most_common()),
        "itens": its})
    comum.salvar("wiki/bolas_wiki.json", {"total": len(bs), "modernas": sum(not b["ancestral"] for b in bs),
                                         "ancestrais": sum(b["ancestral"] for b in bs), "bolas": bs})
    comum.salvar("wiki/formas_unicas.json", {"pagina": "https://wiki.cobblemon.com/index.php/Pok%C3%A9mon/Unique_Forms",
                                            "data_acesso": comum.DATA_ACESSO, "licenca_fonte": "CC BY 4.0",
                                            "secoes": fu, "total_linhas": sum(s["total_linhas"] for s in fu)})
    print(json.dumps({"itens": len(its), "por_tipo": collections.Counter(i["tipo"] for i in its),
                      "bolas": len(bs), "formas": [(s["secao"], s["total_linhas"]) for s in fu],
                      "receitas": len(RECEITAS)}, ensure_ascii=False, default=str))


if __name__ == "__main__":
    main()
