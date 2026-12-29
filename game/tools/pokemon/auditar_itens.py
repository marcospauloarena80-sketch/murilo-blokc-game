#!/usr/bin/env python3
"""Auditoria dos itens (consolidação 08/nov/2026, frente MOTOR).

Lê data/items/*.tres e as tabelas de tools/pokemon/gerar_itens.py e escreve
docs/qa/consolidacao/itens_auditoria.csv com: id, categoria, funcao,
efeito_esperado, status (funcional | implementado agora | incompatível | sem
sistema) e motivo. "funcional" = já tinha efeito antes desta frente;
"implementado agora" = ganhou efeito nesta frente (efeito_implementado=true).
Uso (a partir de game/): python3 tools/pokemon/auditar_itens.py
"""
import csv
import importlib.util
import json
import re
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
SAIDA = RAIZ.parent / "docs/qa/consolidacao/itens_auditoria.csv"

spec = importlib.util.spec_from_file_location("gerar_itens", RAIZ / "tools/pokemon/gerar_itens.py")
G = importlib.util.module_from_spec(spec)
spec.loader.exec_module(G)

# Itens Cobblemon que já tinham efeito antes desta frente (regras antigas do gerador).
ANTES = set()
for c, *_resto, ef, _niv in G.BERRIES:
    if ef is not None and c not in G.TREINO_BERRY:
        ANTES.add(f"fruta_{c}")
ANTES |= {r[1] for r in G.REMEDIOS}
ANTES |= {f"doce_xp_{s}" for s in ("xs", "s", "m", "l", "xl")} | {"doce_raro"}
ANTES |= {c[1] for c in G.COMIDAS}
ANTES |= {e[1] for e in G.EVOLUCAO if e[1] in G.USADOS_NO_CATALOGO}

INCOMPATIVEL = {  # prefixo/id -> motivo (o design do jogo contradiz o efeito)
    "doce_": "potencial (IV) é fixo para todos os Pokémon no jogo (ADR-040)",
    "mais_pp": "PP máximo é fixo; no estilo GO o rápido e o super não gastam PP",
    "pp_maximo": "PP máximo é fixo; no estilo GO o rápido e o super não gastam PP",
    "capsula_habilidade": "habilidades não agem em batalha neste jogo",
    "adesivo_habilidade": "habilidades não agem em batalha neste jogo",
    "escudo_habilidade": "habilidades não agem em batalha neste jogo",
    "casca_muda": "trocar de Pokémon já é sempre livre neste jogo",
}


def ler_tres(caminho: Path) -> dict:
    dados = {}
    for linha in caminho.read_text().splitlines():
        m = re.match(r'^(\w+) = (.*)$', linha)
        if m:
            v = m.group(2)
            dados[m.group(1)] = v[1:-1] if v.startswith('"') else v
    return dados


def funcao(d: dict) -> str:
    if d.get("troca_golpe"):
        return f"disco de troca de golpe ({d['troca_golpe']})"
    if d.get("efeito_batalha"):
        return f"item de batalha ({d['efeito_batalha']})"
    if d.get("natureza"):
        return f"menta (natureza {d['natureza']})"
    if d.get("treino_stat") or d.get("treino_zerar") == "true":
        return f"treino {d.get('treino_stat', 'zerar')} {d.get('treino_pontos', '')}".strip()
    partes = []
    if d.get("eh_remedio") == "true":
        partes.append("uso no Pokémon")
    if d.get("efeito_segurado"):
        partes.append(f"segurado ({d['efeito_segurado']})")
    if d.get("eh_comida") == "true":
        partes.append("comida")
    if d.get("eh_evolutivo") == "true":
        partes.append("evolução")
    if d.get("eh_bola") == "true":
        partes.append("Poké Bola")
    if d.get("eh_pocao") == "true" or d.get("eh_pocao_evolucao") == "true":
        partes.append("poção")
    if d.get("eh_ferramenta") == "true" or d.get("eh_arma") == "true":
        partes.append("ferramenta/arma")
    if d.get("bloco_id", "0") != "0":
        partes.append("bloco")
    return " + ".join(partes) or "material/coleção"


def categoria(d: dict) -> str:
    if d.get("categoria_fixa"):
        return d["categoria_fixa"]
    for chave, nome in (("eh_bola", "Poké Bolas"), ("eh_pocao", "Cura"), ("eh_evolutivo", "Evolução"),
                        ("eh_ferramenta", "Ferramentas"), ("eh_arma", "Ferramentas"), ("eh_comida", "Comida")):
        if d.get(chave) == "true":
            return nome
    return "Blocos" if d.get("bloco_id", "0") != "0" else "Materiais"


def motivo_sem_efeito(iid: str, desc: str) -> tuple:
    if "Alcremie" in desc:
        return "sem sistema", "Alcremie e suas coberturas não estão no jogo"
    for chave, motivo in INCOMPATIVEL.items():
        if iid == chave or (chave.endswith("_") and iid.startswith(chave)):
            return "incompatível", motivo
    if iid in G.SEGURADO_SEM_SISTEMA:
        return "sem sistema", G.SEGURADO_SEM_SISTEMA[iid]
    if iid.startswith("fossil_") or "fossilizad" in iid or iid == "ambar_antigo":
        return "sem sistema", "não há máquina de restauração de fósseis"
    if iid.startswith("caco_") or iid == "moeda_reliquia":
        return "sem sistema", "peça de coleção: não há troca com comerciantes nem arqueologia"
    if iid.startswith(("apricorn_", "suco_apricorn", "folha_menta", "pedra_rolada")) or iid in (
            "nozes_galarica", "graos_nutritivos", "vivichoque", "cauda_saborosa", "infusao_medicinal", "erva_inseto"):
        return "sem sistema", "material de receita do Cobblemon sem receita equivalente no jogo"
    if iid.startswith("fruta_"):
        return "sem sistema", "fruta de culinária/Pokébloco (ou paixão), sistemas que o jogo não tem; serve como comida"
    if iid == "cha_sinistro":
        return "sem sistema", "funciona como comida; guardar efeitos de poção não existe no jogo"
    if "Ainda não está ligado" in desc:
        return "sem sistema", "nenhuma espécie do catálogo evolui com este item"
    return "sem sistema", "sem sistema correspondente no jogo"


def main():
    linhas = []
    for caminho in sorted((RAIZ / "data/items").glob("*.tres")):
        d = ler_tres(caminho)
        iid = d.get("id", caminho.stem)
        desc = d.get("descricao", "")
        impl = d.get("efeito_implementado", "true") == "true"
        cobblemon = "origem_cobblemon" in d
        if not impl:
            status, motivo = motivo_sem_efeito(iid, desc)
        elif not cobblemon and iid not in ("disco_golpe_rapido", "disco_super_golpe"):
            novo = "efeito_segurado" in d
            status = "funcional"
            motivo = "item base do jogo" + ("; efeito segurado implementado agora" if novo else "")
        elif iid in ANTES:
            status = "funcional"
            motivo = "já tinha efeito" + ("; efeito segurado implementado agora" if "efeito_segurado" in d else "")
        else:
            status, motivo = "implementado agora", "efeito novo da frente MOTOR (testes em tests/unit/test_itens_*.gd)"
        linhas.append([iid, categoria(d), funcao(d), desc.replace(G.SEM_EFEITO, "").strip(), status, motivo])
    jp = json.loads((RAIZ / "data/pokemon/itens_cobblemon.json").read_text())
    for e in jp["excluidos"]:
        linhas.append([f"cobblemon:{e['cobblemon_id']}", "(fora do jogo)", "-", e.get("nome_en", ""), "sem sistema", e["motivo"]])
    SAIDA.parent.mkdir(parents=True, exist_ok=True)
    with SAIDA.open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["id", "categoria", "funcao", "efeito_esperado", "status", "motivo"])
        w.writerows(linhas)
    from collections import Counter
    print(SAIDA, len(linhas), dict(Counter(r[4] for r in linhas)))


if __name__ == "__main__":
    main()
