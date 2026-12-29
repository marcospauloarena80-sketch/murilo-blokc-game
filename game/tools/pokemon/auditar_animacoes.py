#!/usr/bin/env python3
"""Auditoria de animações por modelo GLB (Consolidação 2, C-012).

Lê o JSON (chunk 0) de cada .glb de assets/models/pokemon/ e classifica as animações reais:
parado (idle), andar (walk), dano (recoil/hurt) e desmaio (faint). Também confere se os nomes
que data/pokemon/modelos.json mapeia (idle/walk/dano/desmaio) existem no GLB.
Uso (a partir de game/): python3 tools/pokemon/auditar_animacoes.py [saida.csv]
"""
import csv
import json
import os
import re
import struct
import sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODELOS = os.path.join(RAIZ, "assets", "models", "pokemon")
INDICE = os.path.join(RAIZ, "data", "pokemon", "modelos.json")
## Papel -> (regex sobre o nome real, chave em modelos.json "animacoes")
PAPEIS = {
    "parado": (r"(^|_)idle", "idle"),
    "andar": (r"(^|_)(walk|run)", "walk"),
    "dano": (r"(recoil|hurt|damage|hit)", "dano"),
    "desmaio": (r"(faint|death|die)", "desmaio"),
}
CAMPOS = (
    ["glb", "slugs", "pacote", "proprio", "n_animacoes"]
    + ["tem_" + p for p in PAPEIS]
    + ["mapeado_" + p for p in PAPEIS]
    + ["locomocao_alternativa", "placeholders", "faltam", "nomes"]
)


def animacoes(glb):
    with open(glb, "rb") as f:
        magia, _versao, _tam = struct.unpack("<4sII", f.read(12))
        if magia != b"glTF":
            raise ValueError("não é GLB: " + glb)
        tam_json, tipo = struct.unpack("<II", f.read(8))
        dados = json.loads(f.read(tam_json).decode("utf-8"))
    return [a.get("name", "") for a in dados.get("animations", [])]


def main():
    saida = sys.argv[1] if len(sys.argv) > 1 else None
    modelos = json.load(open(INDICE, encoding="utf-8"))["modelos"]
    por_glb = {}
    for slug, d in modelos.items():
        por_glb.setdefault(d["glb"].replace("res://", ""), []).append((slug, d))
    linhas = []
    for raiz, _d, arqs in os.walk(MODELOS):
        for a in sorted(arqs):
            if not a.endswith(".glb"):
                continue
            rel = os.path.relpath(os.path.join(raiz, a), RAIZ).replace(os.sep, "/")
            nomes = animacoes(os.path.join(raiz, a))
            usos = por_glb.get(rel, [])
            linha = {
                "glb": "res://" + rel,
                "slugs": " ".join(sorted(s for s, _ in usos)),
                "pacote": rel.split("/")[3],
                "proprio": "sim" if any(d.get("origem") == "proprio" for _, d in usos) else "nao",
                "n_animacoes": len(nomes),
                "nomes": " ".join(nomes),
            }
            linha["locomocao_alternativa"] = " ".join(
                n for n in nomes if re.search(r"(fly|swim|glide)", n.lower()))
            linha["placeholders"] = " ".join(n for n in nomes if "placeholder" in n.lower())
            faltam = []
            for papel, (regex, chave) in PAPEIS.items():
                achados = [n for n in nomes if re.search(regex, n.lower())]
                linha["tem_" + papel] = "sim" if achados else "nao"
                mapeados = {String(d.get("animacoes", {}).get(chave, "")) for _, d in usos}
                mapeados.discard("")
                if not mapeados:
                    linha["mapeado_" + papel] = "-"
                elif all(m in nomes for m in mapeados):
                    linha["mapeado_" + papel] = "ok:" + "/".join(sorted(mapeados))
                else:
                    linha["mapeado_" + papel] = "AUSENTE:" + "/".join(sorted(mapeados))
                if not achados:
                    faltam.append(papel)
            linha["faltam"] = " ".join(faltam)
            linhas.append(linha)
    linhas.sort(key=lambda x: x["glb"])
    if saida:
        with open(saida, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, CAMPOS)
            w.writeheader()
            w.writerows(linhas)
    print("modelos: %d" % len(linhas))
    for papel in PAPEIS:
        sem = [x for x in linhas if x["tem_" + papel] == "nao"]
        sem_p = [x for x in sem if x["proprio"] == "sim"]
        print("sem %-8s %4d (próprios %d)" % (papel, len(sem), len(sem_p)))
    ausentes = [x for x in linhas if any(str(x["mapeado_" + p]).startswith("AUSENTE") for p in PAPEIS)]
    print("mapeamento de modelos.json apontando nome inexistente: %d" % len(ausentes))
    print("com animação placeholder: %d" % sum(1 for x in linhas if x["placeholders"]))
    sem_andar_alt = [x for x in linhas if x["tem_andar"] == "nao" and x["locomocao_alternativa"]]
    print("sem andar mas com voo/nado: %d" % len(sem_andar_alt))
    completos = [x for x in linhas if not x["faltam"]]
    print("com os 4 papéis: %d" % len(completos))


def String(v):  # noqa: N802 - igual ao GDScript, só para ler o mapeamento como texto
    return "" if v is None else str(v)


if __name__ == "__main__":
    main()
