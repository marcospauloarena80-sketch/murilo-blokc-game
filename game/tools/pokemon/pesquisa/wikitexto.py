"""Mini-parser de wikitext (MediaWiki) suficiente para as páginas da wiki Cobblemon."""
import re


def predefinicoes(wt, nomes=None):
    """Lista (nome, texto_bruto, inicio, fim) das predefinições {{...}} de nível superior
    ou aninhadas cujo nome está em `nomes` (None = todas de nível superior)."""
    out, pilha, i = [], [], 0
    while i < len(wt) - 1:
        par = wt[i:i + 2]
        if par == "{{":
            pilha.append(i); i += 2; continue
        if par == "}}" and pilha:
            ini = pilha.pop(); fim = i + 2
            corpo = wt[ini + 2:i]
            nome = re.split(r"[|\n]", corpo, 1)[0].strip()
            if (nomes is None and not pilha) or (nomes is not None and nome in nomes):
                out.append((nome, wt[ini:fim], ini, fim))
            i += 2; continue
        i += 1
    out.sort(key=lambda x: x[2])
    return out


def parametros(bruto):
    """Parâmetros de uma predefinição {{Nome|a=b|...}} (split no nível superior)."""
    corpo = bruto[2:-2]
    partes, nivel, atual, j = [], 0, "", 0
    while j < len(corpo):
        dois = corpo[j:j + 2]
        if dois in ("{{", "[["):
            nivel += 1; atual += dois; j += 2; continue
        if dois in ("}}", "]]"):
            nivel -= 1; atual += dois; j += 2; continue
        if corpo[j] == "|" and nivel == 0:
            partes.append(atual); atual = ""; j += 1; continue
        atual += corpo[j]; j += 1
    partes.append(atual)
    params = {}
    for k, p in enumerate(partes[1:], 1):
        if "=" in p:
            a, b = p.split("=", 1)
            params[re.sub(r"\s+", "", a.strip())] = b.strip()
        else:
            params[str(k)] = p.strip()
    return params


def itemslot(valor):
    """{{ItemSlot| item = X; Y | amount = 2}} -> (['X','Y'], amount)."""
    m = predefinicoes(valor, {"ItemSlot"})
    if not m:
        t = limpar(valor)
        return ([t] if t else []), None
    p = parametros(m[0][1])
    itens = [s.strip() for s in p.get("item", "").split(";") if s.strip()]
    return itens, p.get("amount")


def limpar(wt):
    """Wikitext -> texto simples."""
    t = re.sub(r"<!--.*?-->", "", wt, flags=re.S)
    t = re.sub(r"<ref[^>]*/>", "", t)
    t = re.sub(r"<ref[^>]*>.*?</ref>", "", t, flags=re.S)
    for _ in range(5):
        t2 = re.sub(r"\{\{[^{}]*\}\}", "", t)
        if t2 == t:
            break
        t = t2
    t = re.sub(r"\[\[(?:File|Image|Arquivo|Category):[^\]]*\]\]", "", t, flags=re.I)
    t = re.sub(r"^\{\|.*?^\|\}[ \t]*$", "", t, flags=re.M | re.S)
    t = re.sub(r"^[|!].*$", "", t, flags=re.M)
    t = re.sub(r"\[\[[^\]|]*\|([^\]]*)\]\]", r"\1", t)
    t = re.sub(r"\[\[([^\]]*)\]\]", r"\1", t)
    t = re.sub(r"\[https?://\S+ ([^\]]*)\]", r"\1", t)
    t = re.sub(r"'{2,}", "", t)
    t = re.sub(r"<[^>]+>", "", t)
    t = t.replace("&nbsp;", " ")
    return re.sub(r"[ \t]+", " ", t).strip()


def secoes(wt):
    """[(nivel, titulo, ini_conteudo, fim)] — fim = próximo título de nível <= nivel."""
    hs = [(len(m.group(1)), m.group(2).strip(), m.start(), m.end())
          for m in re.finditer(r"^(={2,6})\s*([^=\n]+?)\s*\1\s*$", wt, re.M)]
    out = []
    for k, (n, tit, ini, fimh) in enumerate(hs):
        fim = len(wt)
        for n2, _, ini2, _ in hs[k + 1:]:
            if n2 <= n:
                fim = ini2; break
        out.append((n, tit, fimh, fim))
    return out


def tabelas(wt):
    """Linhas de cada tabela {| ... |} : lista de tabelas, cada uma com cabecalhos e linhas (células brutas)."""
    out = []
    wt = re.sub(r"<!--.*?-->", "", wt, flags=re.S)
    for m in re.finditer(r"^\{\|.*?^\|\}[ \t]*$", wt, re.M | re.S):
        bloco = m.group(0)
        cab, linhas = [], []
        for linha_bruta in re.split(r"^\|-.*$", bloco, flags=re.M)[1:] if "|-" in bloco else []:
            celulas, eh_cab = [], False
            for ln in linha_bruta.split("\n"):
                ln = ln.rstrip()
                if ln.startswith("|}") or not ln:
                    continue
                if ln.startswith("!"):
                    eh_cab = True
                    celulas += [c for c in re.split(r"!!|\|\|", ln[1:])]
                elif ln.startswith("|"):
                    celulas += [c for c in re.split(r"\|\|", ln[1:])]
                elif celulas:
                    celulas[-1] += "\n" + ln
            celulas = [re.sub(r"^\s*(?:style|class|rowspan|colspan|scope)=[^|]*\|", "", c).strip() for c in celulas]
            if eh_cab:
                cab.append(celulas)
            elif celulas:
                linhas.append(celulas)
        primeira = bloco.split("\n", 1)[1] if "\n" in bloco else ""
        pre = re.split(r"^\|-", primeira, 1, flags=re.M)[0]
        cab0 = [c.strip() for ln in pre.split("\n") if ln.startswith("!") for c in re.split(r"!!", ln[1:])]
        if cab0:
            cab.insert(0, cab0)
        out.append({"ini": m.start(), "cabecalhos": cab, "linhas": linhas})
    return out


def frases(texto, n=2, maxc=300):
    texto = re.sub(r"\s+", " ", texto).strip()
    fr = re.split(r"(?<=[.!?])\s+(?=[A-Z])", texto)
    out = ""
    for f in fr[:n]:
        if len(out) + len(f) > maxc and out:
            break
        out = (out + " " + f).strip()
    return out[:maxc]
