#!/usr/bin/env python3
"""Manifesto GLB -> pacote (Consolidação 2, C-001/C-002/C-004), lido dos presets REAIS.

Para cada .glb de assets/models/pokemon/ (e cada .glb citado em data/pokemon/modelos.json):
- pacote_catalogo: o que modelos.json diz ("principal" ou "g1".."g9");
- pacote_preset: onde export_presets.cfg põe o arquivo ("principal" se o preset Web não o exclui,
  "g<N>" se está no export_files de "Pokemon G<N>", vazio se em nenhum);
- importado: existe <glb>.import com path= para o .scn importado (sem ele o export pula o arquivo);
- no_pck: com --build, se o .pck do pacote tem <glb>.import e o .scn ("" sem --build);
- situacao: ok | orfao (em nenhum pacote) | divergente (preset != catálogo) | nao_importado |
  fora_do_pck | sem_uso (no disco, fora do catálogo).
Uso (a partir de game/):
  python3 tools/pokemon/manifesto_pacotes.py [--build ../build/web_local] [--csv SAIDA.csv]
  python3 tools/pokemon/manifesto_pacotes.py --pacotes-json ../build/web_local
    (grava <pasta>/pacotes.json com sha256 e tamanho de cada pokemon_g<N>.pck: PacotesModelos
    só reaproveita o cache de user://pacotes/ se bater)
Sai com código 1 se houver linha com situação diferente de ok/sem_uso.
"""
import argparse
import configparser
import csv
import fnmatch
import hashlib
import json
import os
import re
import struct
import sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CFG = os.path.join(RAIZ, "export_presets.cfg")
MODELOS_JSON = os.path.join(RAIZ, "data", "pokemon", "modelos.json")
MODELOS = os.path.join(RAIZ, "assets", "models", "pokemon")
CAMPOS = [
    "glb", "slugs", "pacote_catalogo", "pacote_preset", "importado", "no_pck", "proprio", "situacao",
]


def presets():
    """{nome: {chave: valor cru}} das seções [preset.N]."""
    texto = open(CFG, encoding="utf-8").read()
    r = {}
    for m in re.finditer(r"(?ms)^\[preset\.(\d+)\]\s*$(.*?)(?=^\[|\Z)", texto):
        corpo = dict(re.findall(r'(?m)^([a-z_]+)=(.*)$', m.group(2)))
        r[corpo.get("name", "").strip('"')] = corpo
    return r


def lista_pacote(corpo):
    return re.findall(r'"res://([^"]+)"', corpo.get("export_files", ""))


def excluido(caminho, filtro):
    """Mesmo critério do export do Godot: cada padrão (separado por vírgula) com * casando '/'."""
    for padrao in [p.strip() for p in filtro.strip('"').split(",") if p.strip()]:
        if fnmatch.fnmatch(caminho.lower(), padrao.lower()):
            return True
    return False


def importado_em(glb):
    """Caminho do .scn importado (sem res://) ou "" sem .import."""
    arq = os.path.join(RAIZ, glb + ".import")
    if not os.path.exists(arq):
        return ""
    m = re.search(r'(?m)^path="res://([^"]+)"', open(arq, encoding="utf-8").read())
    return m.group(1) if m else ""


def conteudo_pck(caminho):
    """Conjunto de caminhos (sem res://) no diretório de um .pck do Godot 4 (formato 2 a 4)."""
    with open(caminho, "rb") as f:
        cab = f.read(0x70)
        magia, versao = struct.unpack("<4sI", cab[:8])
        if magia != b"GDPC":
            raise ValueError("não é .pck: " + caminho)
        if versao >= 3:
            f.seek(struct.unpack("<Q", cab[32:40])[0])
        else:
            f.seek(24 + 8 + 16 * 4)
        (n,) = struct.unpack("<I", f.read(4))
        r = set()
        for _ in range(n):
            (tam,) = struct.unpack("<I", f.read(4))
            nome = f.read(tam).rstrip(b"\0").decode("utf-8")
            f.read(16 + 16 + 4)
            r.add(nome[6:] if nome.startswith("res://") else nome)
        return r


def sha256(caminho):
    h = hashlib.sha256()
    with open(caminho, "rb") as f:
        for bloco in iter(lambda: f.read(1 << 20), b""):
            h.update(bloco)
    return h.hexdigest()


def gravar_pacotes_json(pasta):
    pacotes = {}
    for g in range(1, 10):
        arq = os.path.join(pasta, "pokemon_g%d.pck" % g)
        if os.path.exists(arq):
            pacotes[os.path.basename(arq)] = {"sha256": sha256(arq), "tamanho": os.path.getsize(arq)}
    saida = os.path.join(pasta, "pacotes.json")
    with open(saida, "w", encoding="utf-8") as f:
        json.dump({"versao": 1, "pacotes": pacotes}, f, indent=1, sort_keys=True)
        f.write("\n")
    print("pacotes.json: %d pacotes -> %s" % (len(pacotes), saida))


def linhas(build):
    modelos = json.load(open(MODELOS_JSON, encoding="utf-8"))["modelos"]
    por_glb = {}
    for slug, d in modelos.items():
        glb = d.get("glb", "").replace("res://", "")
        e = por_glb.setdefault(glb, {"slugs": [], "pacotes": set(), "proprio": False})
        e["slugs"].append(slug)
        e["pacotes"].add(d.get("pacote", ""))
        e["proprio"] = e["proprio"] or d.get("origem") == "proprio"
    for raiz, _d, arqs in os.walk(MODELOS):
        for a in arqs:
            if a.endswith(".glb"):
                rel = os.path.relpath(os.path.join(raiz, a), RAIZ).replace(os.sep, "/")
                por_glb.setdefault(rel, {"slugs": [], "pacotes": set(), "proprio": False})
    p = presets()
    filtro_web = p["Web"].get("exclude_filter", "")
    em_pacote = {}
    for g in range(1, 10):
        for arq in lista_pacote(p.get("Pokemon G%d" % g, {})):
            em_pacote.setdefault(arq, []).append("g%d" % g)
    pcks = {}
    if build:
        pcks["principal"] = conteudo_pck(os.path.join(build, "index.pck"))
        for g in range(1, 10):
            arq = os.path.join(build, "pokemon_g%d.pck" % g)
            pcks["g%d" % g] = conteudo_pck(arq) if os.path.exists(arq) else set()
    r = []
    for glb in sorted(por_glb):
        e = por_glb[glb]
        destinos = list(em_pacote.get(glb, []))
        if not excluido(glb, filtro_web):
            destinos.insert(0, "principal")
        preset = "+".join(destinos)
        catalogo = "+".join(sorted(e["pacotes"]))
        scn = importado_em(glb)
        no_pck = ""
        if build and len(destinos) == 1:
            conteudo = pcks.get(destinos[0], set())
            no_pck = "sim" if (glb + ".import") in conteudo and scn in conteudo else "nao"
        if not e["slugs"]:
            situacao = "sem_uso" if destinos else "orfao"
        elif len(destinos) != 1:
            situacao = "orfao"
        elif preset != catalogo:
            situacao = "divergente"
        elif not scn or not os.path.exists(os.path.join(RAIZ, scn)):
            situacao = "nao_importado"
        elif no_pck == "nao":
            situacao = "fora_do_pck"
        else:
            situacao = "ok"
        r.append({
            "glb": "res://" + glb,
            "slugs": " ".join(sorted(e["slugs"])),
            "pacote_catalogo": catalogo,
            "pacote_preset": preset,
            "importado": "sim" if scn else "nao",
            "no_pck": no_pck,
            "proprio": "sim" if e["proprio"] else "nao",
            "situacao": situacao,
        })
    return r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--build", help="pasta com index.pck e pokemon_g<N>.pck para conferir")
    ap.add_argument("--csv", help="grava o manifesto neste CSV")
    ap.add_argument("--pacotes-json", help="só grava <pasta>/pacotes.json (sha256/tamanho)")
    a = ap.parse_args()
    if a.pacotes_json:
        gravar_pacotes_json(a.pacotes_json)
        return 0
    r = linhas(a.build)
    if a.csv:
        with open(a.csv, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, CAMPOS)
            w.writeheader()
            w.writerows(r)
    contagem = {}
    for linha in r:
        chave = (linha["pacote_preset"] or "-", linha["situacao"])
        contagem[chave] = contagem.get(chave, 0) + 1
    for (pacote, situacao), n in sorted(contagem.items()):
        print("%-10s %-14s %d" % (pacote, situacao, n))
    proprios = [x for x in r if x["proprio"] == "sim"]
    print("glb: %d | próprios: %d (ok %d)" % (
        len(r), len(proprios), sum(1 for x in proprios if x["situacao"] == "ok")))
    ruins = [x for x in r if x["situacao"] not in ("ok", "sem_uso")]
    for x in ruins[:40]:
        print("PROBLEMA %s %s preset=%s catalogo=%s" % (
            x["situacao"], x["glb"], x["pacote_preset"], x["pacote_catalogo"]))
    return 1 if ruins else 0


if __name__ == "__main__":
    sys.exit(main())
