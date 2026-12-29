#!/usr/bin/env python3
"""Presets de exportação dos pacotes de modelos Pokémon (D3), de forma aditiva.

- preset "Web": exclude_filter ganha "assets/models/pokemon/g*/*" (os modelos g<N> saem do pck principal;
  assets/models/pokemon/principal/ continua dentro);
- presets "Pokemon G1".."Pokemon G9" (plataforma Web, export_filter="resources") com export_files = os .glb de
  assets/models/pokemon/g<N>/ — criados se faltarem, atualizados se já existirem.
Nunca apaga nem reordena presets existentes. Uso (a partir de game/): python3 tools/pokemon/gerar_presets.py
"""
import os
import re
import sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CFG = os.path.join(RAIZ, "export_presets.cfg")
MODELOS = os.path.join(RAIZ, "assets", "models", "pokemon")
FILTRO = "assets/models/pokemon/g*/*"


def secoes(texto):
    """Lista de (cabeçalho, corpo) preservando a ordem."""
    partes = re.split(r"(?m)^(\[[^\]]+\])\s*$", texto)
    r = []
    if partes[0].strip():
        r.append(("", partes[0]))
    for i in range(1, len(partes), 2):
        r.append((partes[i], partes[i + 1]))
    return r


def valor(corpo, chave):
    m = re.search(r'(?m)^%s=(.*)$' % re.escape(chave), corpo)
    return m.group(1) if m else None


def trocar(corpo, chave, novo):
    if valor(corpo, chave) is None:
        return corpo.rstrip("\n") + "\n%s=%s\n\n" % (chave, novo)
    return re.sub(r'(?m)^%s=.*$' % re.escape(chave), lambda _m: "%s=%s" % (chave, novo), corpo, count=1)


def glbs(geracao):
    base = os.path.join(MODELOS, "g%d" % geracao)
    r = []
    for raiz, _d, arqs in os.walk(base):
        for a in arqs:
            if a.endswith(".glb"):
                r.append("res://" + os.path.relpath(os.path.join(raiz, a), RAIZ).replace(os.sep, "/"))
    return sorted(r)


def main():
    texto = open(CFG, encoding="utf-8").read()
    sec = secoes(texto)
    por_nome = {}
    for i, (cab, corpo) in enumerate(sec):
        m = re.match(r"\[preset\.(\d+)\]$", cab)
        if m:
            por_nome[(valor(corpo, "name") or "").strip('"')] = (int(m.group(1)), i)
    if "Web" not in por_nome:
        sys.exit("preset Web não encontrado")
    web_idx, web_i = por_nome["Web"]
    corpo = sec[web_i][1]
    exc = (valor(corpo, "exclude_filter") or '""').strip('"')
    if FILTRO not in exc:
        exc = (exc + ", " if exc else "") + FILTRO
        sec[web_i] = (sec[web_i][0], trocar(corpo, "exclude_filter", '"%s"' % exc))
    opcoes_web = next(c for h, c in sec if h == "[preset.%d.options]" % web_idx)
    proximo = max(n for n, _ in por_nome.values()) + 1
    resumo = []
    for g in range(1, 10):
        nome = "Pokemon G%d" % g
        lista = glbs(g)
        arquivos = "PackedStringArray(%s)" % ", ".join('"%s"' % a for a in lista)
        if nome in por_nome:
            _n, i = por_nome[nome]
            sec[i] = (sec[i][0], trocar(sec[i][1], "export_files", arquivos))
        else:
            corpo_novo = (
                '\n\nname="%s"\nplatform="Web"\nrunnable=false\nadvanced_options=false\ndedicated_server=false\n'
                'custom_features=""\nexport_filter="resources"\nexport_files=%s\ninclude_filter=""\n'
                'exclude_filter=""\nexport_path="../build/web/pokemon_g%d.pck"\nencryption_include_filters=""\n'
                'encryption_exclude_filters=""\nencrypt_pck=false\nencrypt_directory=false\nscript_export_mode=2\n\n'
                % (nome, arquivos, g)
            )
            sec.append(("[preset.%d]" % proximo, corpo_novo))
            sec.append(("[preset.%d.options]" % proximo, opcoes_web))
            proximo += 1
        resumo.append("%s: %d glb" % (nome, len(lista)))
    saida = "".join((cab + corpo) if cab else corpo for cab, corpo in sec)
    open(CFG, "w", encoding="utf-8").write(saida)
    print("\n".join(resumo))


if __name__ == "__main__":
    main()
