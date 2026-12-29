"""Referência base: clone esparso do Cobblemon (GitLab cable-mc/cobblemon, main 99e7233).

Recalcula as contagens (espécies, implementadas, formas, itens em lang/en_us.json) e grava
um índice compacto em docs/pesquisa/cobblemon_mod/. Uso:
  RECON=<scratchpad>/recon python3.11 cobblemon_local.py
"""
import collections, glob, json, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
import comum

SRC = comum.RECON / "cobblemon_src"
RES = SRC / "common/src/main/resources"


def main():
    commit = subprocess.run(["git", "-C", str(SRC), "log", "-1", "--format=%H|%cd"], capture_output=True, text=True).stdout.strip()
    esp = []
    for f in sorted(glob.glob(str(RES / "data/cobblemon/species/*/*.json"))):
        d = json.load(open(f))
        formas = d.get("forms", []) or []
        esp.append({
            "num": d["nationalPokedexNumber"], "nome": d["name"], "arquivo": os.path.relpath(f, RES),
            "pasta_geracao": f.split("/")[-2], "implementado": bool(d.get("implemented", False)),
            "tipos": [t for t in (d.get("primaryType"), d.get("secondaryType")) if t],
            "labels": d.get("labels", []),
            "formas": [{"nome": fm.get("name"), "aspects": fm.get("aspects", []),
                        "tipos": [t for t in (fm.get("primaryType"), fm.get("secondaryType")) if t],
                        "labels": fm.get("labels", [])} for fm in formas],
        })
    esp.sort(key=lambda e: e["num"])
    lang = json.load(open(RES / "assets/cobblemon/lang/en_us.json"))
    itens = {k.split(".", 2)[2]: v for k, v in lang.items() if re.fullmatch(r"item\.cobblemon\.[a-z0-9_]+", k)}
    cat = collections.Counter()
    for k in itens:
        for suf in ("berry", "ball", "mint", "candy", "gem", "stone", "apricorn", "fossil", "seed", "feather",
                    "sweet", "memory", "drive", "plate", "potion", "mochi", "aprijuice"):
            if k.endswith("_" + suf) or k == suf or k.startswith(suf + "_"):
                cat[suf] += 1; break
        else:
            cat["outros"] += 1
    formas_cont = collections.Counter()
    for e in esp:
        for fm in e["formas"]:
            n = (fm["nome"] or "").lower()
            chave = next((x for x in ("mega", "gmax", "galar", "alola", "hisui", "paldea") if x in n), n)
            formas_cont[chave] += 1
    resumo = {
        "repositorio": "https://gitlab.com/cable-mc/cobblemon", "commit": commit, "data_acesso": comum.DATA_ACESSO,
        "especies_json": len(esp), "implementadas": sum(e["implementado"] for e in esp),
        "nao_implementadas": sum(not e["implementado"] for e in esp),
        "formas_total": sum(len(e["formas"]) for e in esp),
        "especies_com_formas": sum(1 for e in esp if e["formas"]),
        "formas_por_tipo_top": formas_cont.most_common(15),
        "implementadas_por_pasta": dict(collections.Counter(e["pasta_geracao"] for e in esp if e["implementado"])),
        "especies_por_pasta": dict(collections.Counter(e["pasta_geracao"] for e in esp)),
        "itens_lang_en_us": len(itens), "itens_por_sufixo": cat.most_common(),
        "chaves_item_lang_total": sum(1 for k in lang if k.startswith("item.cobblemon.")),
    }
    comum.salvar("cobblemon_mod/especies.jsonl", esp)
    comum.salvar("cobblemon_mod/itens_lang_en_us.json", itens)
    comum.salvar("cobblemon_mod/contagens.json", resumo)
    print(json.dumps(resumo, ensure_ascii=False))


if __name__ == "__main__":
    main()
