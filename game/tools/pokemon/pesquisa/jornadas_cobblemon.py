"""Fonte 2 — https://www.jornadascobblemon.com.br/pokedex (Next.js, dados no cliente).

Playwright (Chromium headless já instalado): abre o índice, clica nas regiões e em "Formas
especiais", rola a página, abre uma AMOSTRA de páginas de espécie e percorre as abas.
Os dados estáticos (listas por região/cor/tipo, formas, nomes de tipo PT-BR) vêm embutidos
nos chunks JS (_next/static/chunks) carregados pela própria página — extraídos de JSON.parse('…').
Nada de imagens é salvo. Uso: python3.11 jornadas_cobblemon.py
Variável CHROMIUM opcional (caminho do executável headless).
"""
import collections, json, os, re, sys, time
sys.path.insert(0, os.path.dirname(__file__))
import comum
from playwright.sync_api import sync_playwright

BASE = "https://www.jornadascobblemon.com.br"
CHROMIUM = os.environ.get("CHROMIUM", os.path.expanduser(
    "~/Library/Caches/ms-playwright/chromium_headless_shell-1248/chrome-headless-shell-mac-arm64/chrome-headless-shell"))
AMOSTRA = ["bulbasaur", "pikachu", "chikorita", "treecko", "turtwig", "snivy", "chespin", "rowlet", "grookey", "sprigatito"]
ABAS = ["VISÃO GERAL", "ESTATÍSTICAS", "EVOLUÇÃO", "MOVIMENTOS", "APARIÇÕES"]


def blobs_dos_chunks(urls):
    out = {}
    for u in sorted(set(urls)):
        st, c = comum.get(u)
        if st != 200:
            continue
        s = c.decode("utf-8", "ignore")
        for k, m in enumerate(re.finditer(r"JSON\.parse\('(.*?)'\)", s, re.S)):
            try:
                out[f"{u.rsplit('/', 1)[1]}#{k}"] = json.loads(m.group(1).replace("\\'", "'"))
            except Exception:
                pass
        m = re.search(r'"NOME_TIPO",0,(\{[^}]*\})', s)
        if m:
            out["NOME_TIPO"] = json.loads(re.sub(r"(\w+):", r'"\1":', m.group(1)))
    return out


def mensagens_i18n(h):
    """Extrai o objeto "messages" (next-intl, locale pt) do payload RSC (self.__next_f.push)."""
    for m in re.finditer(r'self\.__next_f\.push\(\[1,"(.*?)"\]\)', h, re.S):
        try:
            txt = json.loads('"' + m.group(1) + '"')
        except Exception:
            continue
        i = txt.find('"messages":')
        if i < 0:
            continue
        dec, j = json.JSONDecoder(), txt.find("{", i)
        try:
            return dec.raw_decode(txt[j:])[0]
        except Exception:
            continue
    return {}


def main():
    rede, paginas = [], []
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path=CHROMIUM)
        ctx = b.new_context(user_agent="MuriloBlocksResearch/1.0", locale="pt-BR")
        pg = ctx.new_page()
        pg.on("response", lambda r: rede.append({"url": r.url, "status": r.status,
                                                 "tipo": r.headers.get("content-type", "")[:40]}))

        status = {}

        def abrir(url):
            time.sleep(comum.PAUSA)
            r = pg.goto(url, wait_until="load", timeout=90000)
            status[url] = r.status if r else None
            pg.wait_for_timeout(5000)
            for _ in range(12):
                pg.mouse.wheel(0, 3000); pg.wait_for_timeout(300)
            return pg.inner_text("body")

        idx = abrir(BASE + "/pokedex")
        mensagens = mensagens_i18n(pg.content())
        regioes = re.findall(r"(GERAÇÃO \d+|LENDAS)\n#(\d{4})–#(\d{4})\n(\w+)\n\n(\d+) Pokémon", idx)
        paginas.append({"url": "/pokedex", "chars_texto": len(idx), "regioes": regioes,
                        "formas_especiais": re.findall(r"(\d+) formas especiais", idx)})
        # clica em cada região e em formas especiais
        for nome in [r[3] for r in regioes] + ["MEGAS & DYNAMAX"]:
            try:
                pg.goto(BASE + "/pokedex", wait_until="load", timeout=90000); pg.wait_for_timeout(3000)
                time.sleep(comum.PAUSA)
                pg.get_by_text(re.compile(r"^\s*" + re.escape(nome) + r"\s*$", re.I)).first.click(timeout=10000)
                pg.wait_for_timeout(4000)
                for _ in range(15):
                    pg.mouse.wheel(0, 4000); pg.wait_for_timeout(250)
                t = pg.inner_text("body")
                links = pg.eval_on_selector_all("a[href^='/pokedex/']", "els => els.map(e => e.getAttribute('href'))")
                filtros = pg.eval_on_selector_all("button, select, input", "els => els.map(e => (e.innerText||e.placeholder||e.name||'').trim()).filter(Boolean)")
                paginas.append({"clique": nome, "url": pg.url.replace(BASE, ""), "chars_texto": len(t),
                                "links_especie": len(set(links)), "controles": sorted(set(filtros))[:80]})
            except Exception as e:
                paginas.append({"clique": nome, "erro": str(e)[:200]})
        # amostra de espécies, percorrendo as abas
        for slug in AMOSTRA:
            t = abrir(f"{BASE}/pokedex/{slug}")
            abas = {}
            for a in ABAS:
                try:
                    pg.get_by_text(re.compile(r"^\s*" + re.escape(a) + r"\s*$", re.I)).first.click(timeout=5000); pg.wait_for_timeout(1500)
                    abas[a] = len(pg.inner_text("body"))
                except Exception as e:
                    abas[a] = f"erro: {str(e)[:80]}"
            rotulos = [r for r in re.findall(r"\n([A-ZÀ-Ú][A-Za-zÀ-ú .]+)\n", t) if len(r) <= 30]
            mensagens.update({k: v for k, v in mensagens_i18n(pg.content()).items() if k not in mensagens})
            paginas.append({"url": f"/pokedex/{slug}", "http_status": status.get(f"{BASE}/pokedex/{slug}"),
                            "erro_servidor": "Internal Server Error" in t[:200], "chars_texto": len(t), "abas_chars": abas,
                            "tipos_pt": re.findall(r"\n(Planta|Veneno|Fogo|Água|Elétrico|Normal|Inseto|Voador|Gelo|Lutador|Terrestre|Pedra|Psíquico|Fantasma|Dragão|Sombrio|Aço|Fada)\n", t)[:2],
                            "rotulos_ui": sorted(set(rotulos))[:60]})
        b.close()
    chunks = [r["url"] for r in rede if "/_next/static/chunks/" in r["url"] and r["url"].endswith(".js")]
    blobs = blobs_dos_chunks(chunks)
    traducao = [r["url"] for r in rede if "mymemory.translated.net" in r["url"]]
    dados_ext = sorted({r["url"].split("?")[0] for r in rede if r["url"].endswith(".json") or ".json?" in r["url"]})

    def achar(pred):
        return next((v for v in blobs.values() if pred(v)), None)
    nomes = achar(lambda v: isinstance(v, list) and len(v) > 1000 and isinstance(v[0], dict) and set(v[0]) == {"id", "name"})
    tipos_id = achar(lambda v: isinstance(v, dict) and len(v) > 1000 and "1" in v)
    por_regiao = achar(lambda v: isinstance(v, dict) and "kanto" in v)
    por_cor = achar(lambda v: isinstance(v, dict) and "green" in v and "red" in v)
    por_tipo = achar(lambda v: isinstance(v, dict) and "fire" in v and "water" in v and isinstance(v["fire"], list))
    formas = achar(lambda v: isinstance(v, list) and v and isinstance(v[0], dict) and "formaId" in v[0])
    tipos_nome = achar(lambda v: isinstance(v, dict) and "abomasnow-mega" in v)
    ptbr = {
        "fonte": BASE + "/pokedex", "data_acesso": comum.DATA_ACESSO,
        "observacao": "Nomes de espécie são os nomes internacionais (iguais em PT-BR). Descrições da página de espécie "
                      "são TRADUÇÃO AUTOMÁTICA em tempo real (api.mymemory.translated.net, en→pt-BR) do texto oficial em inglês: "
                      "não é fonte PT-BR oficial; útil só como referência de vocabulário.",
        "nomes_tipo_pt": blobs.get("NOME_TIPO"),
        "regioes": {k: {"total": len(v), "primeiro": v[0]["id"], "ultimo": v[-1]["id"]} for k, v in (por_regiao or {}).items()},
        "grupos_por_cor": {k: len(v) for k, v in (por_cor or {}).items()},
        "especies": [{"id": x["id"], "nome": x["name"], "tipos": (tipos_id or {}).get(str(x["id"]))} for x in (nomes or [])],
        "formas_especiais": formas,
        "mensagens_interface_pt": {k: mensagens.get(k) for k in ("PokemonTypes", "PokedexList", "PokemonDetail", "Pokedex") if mensagens.get(k)},
        "secoes_mensagens_i18n": sorted(mensagens),
        "rotulos_ui_pagina_especie": sorted({r for pgx in paginas for r in pgx.get("rotulos_ui", [])}),
    }
    comum.salvar("jornadas_ptbr.json", ptbr)
    comum.salvar("jornadascobblemon/navegacao.json", paginas)
    comum.salvar("jornadascobblemon/blobs_resumo.json", {k: {"tipo": type(v).__name__, "tamanho": len(v)} for k, v in blobs.items()})
    resumo = {
        "data_acesso": comum.DATA_ACESSO, "host_sem_www": "certificado TLS inválido (CN=*.hostgator.com.br) — usado www.",
        "paginas_abertas_playwright": len(paginas), "paginas_especie_amostradas": len(AMOSTRA),
        "chunks_js_lidos": len(set(chunks)), "blobs_json": len(blobs),
        "especies_lista": len(nomes or []), "tipos_por_id": len(tipos_id or {}), "nomes_formas_tipos": len(tipos_nome or {}),
        "formas_especiais": len(formas or []), "formas_por_tag": dict(collections.Counter(f["tag"] for f in formas or [])),
        "chamadas_traducao_automatica": len(traducao),
        "paginas_especie_erro_500": [p["url"] for p in paginas if p.get("erro_servidor") or p.get("http_status") == 500],
        "cliques_ok": sum(1 for p in paginas if "clique" in p and "erro" not in p), "dados_externos_json": dados_ext,
        "respostas_rede": len(rede), "requisicoes_diretas": comum.log(),
    }
    comum.salvar("jornadascobblemon/resumo_extracao.json", resumo)
    print(json.dumps(resumo, ensure_ascii=False)[:2500])


if __name__ == "__main__":
    main()
