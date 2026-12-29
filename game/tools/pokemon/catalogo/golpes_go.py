"""Classificação dos golpes no estilo Pokémon GO (consolidação 08/nov/2026).

Mesma regra de AttackDef.regra_go (core/battle/attack_def.gd); ver o comentário
de lá. Acrescenta categoria_go, energia, duracao e recarga a cada golpe.
Uso direto (a partir de game/): python3 tools/pokemon/catalogo/golpes_go.py
"""
import json
from pathlib import Path


def regra_go(categoria: str, poder: int, efeito: str, chance: int = 0) -> dict:
    r = {"categoria_go": "super", "energia": 30, "duracao": 1, "recarga": 0}
    # Recuo garantido (Fake Out) como rápido travaria o oponente todo turno.
    recuo_garantido = "recuo" in efeito and chance >= 100
    if categoria == "status":
        return r
    if "dano_nivel" in efeito:
        r["energia"] = 40
        return r
    if poder <= 60 and not recuo_garantido:
        r["categoria_go"] = "rapido"
        r["energia"] = 12 if poder <= 25 else (10 if poder <= 45 else 8)
        return r
    r["energia"] = 35 if poder <= 80 else (50 if poder <= 100 else (65 if poder <= 120 else 80))
    r["recarga"] = 1 if poder >= 150 else 0
    return r


def classificar(golpes: dict) -> dict:
    for g in golpes.values():
        g.update(regra_go(g["categoria"], int(g["poder"]), g.get("efeito", ""), int(g.get("chance", 0))))
    return golpes


if __name__ == "__main__":
    caminho = Path(__file__).resolve().parents[3] / "data/pokemon/golpes.json"
    dados = classificar(json.loads(caminho.read_text()))
    caminho.write_text(json.dumps(dados, ensure_ascii=False, indent=1) + "\n")
    print("golpes classificados:", len(dados))
