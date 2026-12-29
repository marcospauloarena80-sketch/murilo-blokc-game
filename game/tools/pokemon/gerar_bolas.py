#!/usr/bin/env python3
"""Gera o catálogo das 48 Poké Bolas do Cobblemon (ADR-060, plano D9).

Fonte das regras: wiki.cobblemon.com/Poké_Ball e /Ancient_Poké_Ball (consulta
de 08/11/2026) + lang/en_us.json do Cobblemon 99e7233 (32 modernas + 16 antigas).
Nomes em PT-BR: adaptação própria (o Cobblemon não tem tradução oficial PT-BR
das bolas). Preços: derivados das três âncoras que a loja já tinha (Poké 20,
Grande 60, Ultra 150): preço = 20 + (multiplicador típico - 1) x 80, arredondado
a 10; bolas sem venda saem só em baús/recompensas. Cores e padrões descrevem a
aparência da bola (referência visual da wiki); ícone e modelo 3D são arte
própria desenhada por código (gerar_icones.gd, PokebolaVoxel).

Saída: data/pokemon/bolas.json e data/items/<id>.tres das bolas novas.
Uso (a partir de game/): python3 tools/pokemon/gerar_bolas.py [--verificar]
"""
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]

# id do jogo, id cobblemon, nome PT-BR, regra, parâmetros, cores [topo, base,
# faixa, botão, detalhe], padrão, nível de liberação (insígnias), venda?,
# origem, raridade, descrição curta.
BOLAS = [
    ("poke_bola", "poke_ball", "Poké Bola", "fixo", {"x": 1.0}, ["e3350d", "f4f4f4", "1b1b1b", "f4f4f4", "e3350d"], "liso", 0, True, "loja", "comum",
     "A bola básica de captura (1x)."),
    ("bola_citrina", "citrine_ball", "Bola Citrina", "fixo", {"x": 1.0}, ["f2c12e", "f4f4f4", "1b1b1b", "f4f4f4", "c8901a"], "liso", 1, True, "loja", "comum",
     "Bola básica amarela feita de Apricorns amarelos (1x)."),
    ("bola_verdejante", "verdant_ball", "Bola Verdejante", "fixo", {"x": 1.0}, ["4caf50", "f4f4f4", "1b1b1b", "f4f4f4", "2e7d32"], "liso", 1, True, "loja", "comum",
     "Bola básica verde feita de Apricorns verdes (1x)."),
    ("bola_celeste", "azure_ball", "Bola Celeste", "fixo", {"x": 1.0}, ["3a86ff", "f4f4f4", "1b1b1b", "f4f4f4", "1f4fa8"], "liso", 1, True, "loja", "comum",
     "Bola básica azul feita de Apricorns azuis (1x)."),
    ("bola_rosea", "roseate_ball", "Bola Rósea", "fixo", {"x": 1.0}, ["ff7eb6", "f4f4f4", "1b1b1b", "f4f4f4", "d0507f"], "liso", 1, True, "loja", "comum",
     "Bola básica rosa feita de Apricorns rosa (1x)."),
    ("bola_ardosia", "slate_ball", "Bola Ardósia", "fixo", {"x": 1.0}, ["4a4e5a", "f4f4f4", "1b1b1b", "f4f4f4", "2a2d35"], "liso", 1, True, "loja", "comum",
     "Bola básica cinza-escura feita de Apricorns pretos (1x)."),
    ("bola_premier", "premier_ball", "Bola Premier", "fixo", {"x": 1.0}, ["f4f4f4", "f4f4f4", "d0202e", "f4f4f4", "d0202e"], "faixa_vermelha", 0, False, "recompensa", "incomum",
     "Bola comemorativa branca com faixa vermelha (1x). Brinde da loja e de missões."),
    ("grande_bola", "great_ball", "Grande Bola", "fixo", {"x": 1.5}, ["2f63d3", "f4f4f4", "1b1b1b", "f4f4f4", "e3350d"], "asas", 1, True, "loja", "comum",
     "Melhor que a Poké Bola (1,5x)."),
    ("ultra_bola", "ultra_ball", "Ultra Bola", "fixo", {"x": 2.0}, ["2a2a2a", "f4f4f4", "1b1b1b", "f4f4f4", "f2c12e"], "h", 3, True, "loja", "incomum",
     "Bola de alto desempenho (2x)."),
    ("bola_safari", "safari_ball", "Bola Safári", "fora_de_batalha", {"x": 1.5}, ["7a8a3a", "e8dcae", "4a3b1c", "e8dcae", "4f5f20"], "manchas", 8, False, "bau", "raro",
     "1,5x quando lançada fora do combate (na fase de captura, depois de vencer)."),
    ("bola_veloz", "fast_ball", "Bola Veloz", "velocidade", {"x": 4.0, "min_spe": 100}, ["f4f4f4", "f4f4f4", "1b1b1b", "f4f4f4", "f2a81e"], "aletas", 5, True, "loja", "incomum",
     "4x contra Pokémon com Velocidade base 100 ou mais."),
    ("bola_nivel", "level_ball", "Bola de Nível", "nivel", {}, ["d0202e", "2a2a2a", "f2c12e", "f4f4f4", "f2c12e"], "metades", 5, True, "loja", "incomum",
     "2x a 4x conforme o maior nível da sua equipe supera o do alvo."),
    ("bola_isca", "lure_ball", "Bola Isca", "isca", {"x": 4.0}, ["2f63d3", "f4f4f4", "1b1b1b", "f4f4f4", "e3350d"], "faixas", 5, True, "loja", "incomum",
     "4x em Pokémon fisgados com vara; o jogo ainda não tem pesca, então vale 1x."),
    ("bola_pesada", "heavy_ball", "Bola Pesada", "peso", {}, ["8a96a8", "f4f4f4", "1b1b1b", "f4f4f4", "2f63d3"], "chapa", 5, True, "loja", "incomum",
     "1x a 4x conforme o peso do alvo (100 kg 1,5x; 200 kg 2,5x; 300 kg 4x)."),
    ("bola_amor", "love_ball", "Bola do Amor", "amor", {"x": 1.0}, ["ff7eb6", "f4f4f4", "1b1b1b", "f4f4f4", "ffd0e4"], "coracao", 5, True, "loja", "incomum",
     "No Cobblemon depende do gênero; o jogo não tem gênero, então vale 1x."),
    ("bola_amiga", "friend_ball", "Bola Amiga", "fixo", {"x": 1.0, "amizade_inicial": 150}, ["4caf50", "f4f4f4", "1b1b1b", "f4f4f4", "e3350d"], "folhas", 2, True, "loja", "comum",
     "1x; o Pokémon capturado já começa com amizade 150."),
    ("bola_lunar", "moon_ball", "Bola Lunar", "lua", {"x_noite": 2.5}, ["1f2f6b", "f4f4f4", "1b1b1b", "f4f4f4", "f2d84e"], "lua", 5, True, "loja", "incomum",
     "Só funciona à noite; o jogo não tem fases da lua, então à noite vale 2,5x (média de 1x a 4x)."),
    ("bola_esporte", "sport_ball", "Bola Esporte", "fixo", {"x": 1.5}, ["f2861e", "f4f4f4", "1b1b1b", "f4f4f4", "7a4a1c"], "costura", 8, False, "bau", "raro",
     "1,5x fixo."),
    ("bola_parque", "park_ball", "Bola Parque", "bioma", {"x": 2.5, "habitats": ["campos_dourados", "floresta_cubica"]}, ["f2c12e", "f4f4f4", "1b1b1b", "f4f4f4", "2f63d3"], "faixas", 8, False, "bau", "raro",
     "2,5x em campos e florestas."),
    ("bola_rede", "net_ball", "Bola Rede", "tipo", {"x": 3.0, "tipos": ["bug", "water"]}, ["2a2a2a", "f4f4f4", "1b1b1b", "f4f4f4", "3fc4c4"], "rede", 2, True, "loja", "comum",
     "3x contra Pokémon dos tipos Inseto ou Água."),
    ("bola_mergulho", "dive_ball", "Bola Mergulho", "agua", {"x": 3.5}, ["3a86ff", "f4f4f4", "1b1b1b", "f4f4f4", "b8e0ff"], "ondas", 5, True, "loja", "incomum",
     "3,5x contra Pokémon dentro d'água."),
    ("bola_ninho", "nest_ball", "Bola Ninho", "ninho", {}, ["6a8a2a", "f4f4f4", "1b1b1b", "f4f4f4", "f2c12e"], "anel", 2, True, "loja", "comum",
     "Até 4x contra Pokémon de nível baixo: (41 - nível) / 10 abaixo do nível 30."),
    ("bola_repeticao", "repeat_ball", "Bola Repetição", "repeticao", {"x": 3.5}, ["f2861e", "f4f4f4", "1b1b1b", "f4f4f4", "d0202e"], "aneis", 3, True, "loja", "incomum",
     "3,5x em espécies já capturadas na sua Pokédex."),
    ("bola_cronometro", "timer_ball", "Bola Cronômetro", "tempo", {"por_turno": 0.3, "max": 4.0}, ["f4f4f4", "f4f4f4", "1b1b1b", "f4f4f4", "d0202e"], "relogio", 3, True, "loja", "incomum",
     "Ganha cerca de 0,3x por turno da batalha, até 4x."),
    ("bola_luxo", "luxury_ball", "Bola Luxo", "fixo", {"x": 1.0, "amizade_dobrada": True}, ["2a2a2a", "f4f4f4", "1b1b1b", "f4f4f4", "f2c12e"], "faixas_douradas", 5, True, "loja", "incomum",
     "1x; o Pokémon ganha amizade duas vezes mais rápido."),
    ("bola_crepusculo", "dusk_ball", "Bola Crepúsculo", "escuro", {"x_escuro": 3.5, "x_meia_luz": 3.0}, ["1f3f2a", "f4f4f4", "1b1b1b", "f4f4f4", "f2861e"], "chamas", 3, True, "loja", "incomum",
     "3x à noite ou em caverna; 3,5x à noite dentro de caverna."),
    ("bola_cura", "heal_ball", "Bola Cura", "fixo", {"x": 1.0, "cura_total": True}, ["ff7eb6", "f4f4f4", "f4f4f4", "f4f4f4", "ffd0e4"], "cruz", 2, True, "loja", "comum",
     "1x; o Pokémon capturado sai com vida, PP e status restaurados."),
    ("bola_rapida", "quick_ball", "Bola Rápida", "primeiro_turno", {"x": 5.0}, ["3a86ff", "f4f4f4", "1b1b1b", "f4f4f4", "f2c12e"], "raios", 3, True, "loja", "incomum",
     "5x se lançada logo no primeiro turno."),
    ("bola_sonho", "dream_ball", "Bola Sonho", "dormindo", {"x": 4.0}, ["ff9ed8", "f4f4f4", "1b1b1b", "f4f4f4", "8a4fd8"], "bolhas", 8, True, "loja", "raro",
     "4x contra Pokémon dormindo."),
    ("bola_fera", "beast_ball", "Bola Fera", "fera", {"x": 5.0, "x_outros": 0.1}, ["2f63d3", "f4f4f4", "1b1b1b", "f4f4f4", "f2c12e"], "fera", 12, False, "recompensa", "raro",
     "5x contra Ultracriaturas; 0,1x contra os demais."),
    ("bola_mestra", "master_ball", "Bola Mestra", "garantida", {}, ["6a2a8a", "f4f4f4", "1b1b1b", "f4f4f4", "ff7eb6"], "m", 14, False, "recompensa", "lendario",
     "Captura garantida."),
    ("bola_preciosa", "cherish_ball", "Bola Preciosa", "fixo", {"x": 1.0}, ["c8102e", "c8102e", "1b1b1b", "f4f4f4", "7a0a1a"], "pontos", 18, False, "criativo", "lendario",
     "Bola de eventos (1x). No Cobblemon só existe no modo criativo; aqui também."),
    # Antigas (Hisui): mesma regra, visual de madeira e ferro.
    ("bola_antiga", "ancient_poke_ball", "Poké Bola Antiga", "fixo", {"x": 1.0}, ["c8402a", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Versão antiga da Poké Bola (1x)."),
    ("bola_antiga_citrina", "ancient_citrine_ball", "Bola Citrina Antiga", "fixo", {"x": 1.0}, ["e0b02a", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Versão antiga da Bola Citrina (1x)."),
    ("bola_antiga_verdejante", "ancient_verdant_ball", "Bola Verdejante Antiga", "fixo", {"x": 1.0}, ["4a9a4a", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Versão antiga da Bola Verdejante (1x)."),
    ("bola_antiga_celeste", "ancient_azure_ball", "Bola Celeste Antiga", "fixo", {"x": 1.0}, ["3a76d8", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Versão antiga da Bola Celeste (1x)."),
    ("bola_antiga_rosea", "ancient_roseate_ball", "Bola Rósea Antiga", "fixo", {"x": 1.0}, ["e870a6", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Versão antiga da Bola Rósea (1x)."),
    ("bola_antiga_ardosia", "ancient_slate_ball", "Bola Ardósia Antiga", "fixo", {"x": 1.0}, ["4a4e5a", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Versão antiga da Bola Ardósia (1x)."),
    ("bola_antiga_marfim", "ancient_ivory_ball", "Bola Marfim Antiga", "fixo", {"x": 1.0}, ["ece4cc", "8a5a32", "4a3b2a", "c9c9c9", "6a4a2a"], "madeira", 6, False, "bau", "incomum",
     "Bola antiga cor de marfim (1x)."),
    ("bola_antiga_grande", "ancient_great_ball", "Grande Bola Antiga", "fixo", {"x": 1.5}, ["2f63d3", "8a5a32", "4a3b2a", "c9c9c9", "e3350d"], "madeira", 8, False, "bau", "raro",
     "Versão antiga da Grande Bola (1,5x)."),
    ("bola_antiga_ultra", "ancient_ultra_ball", "Ultra Bola Antiga", "fixo", {"x": 2.0}, ["2a2a2a", "8a5a32", "4a3b2a", "c9c9c9", "f2c12e"], "madeira", 10, False, "bau", "raro",
     "Versão antiga da Ultra Bola (2x)."),
    ("bola_antiga_pena", "ancient_feather_ball", "Bola Pena Antiga", "fixo", {"x": 1.0}, ["f4f4f4", "8a5a32", "4a3b2a", "c9c9c9", "8ab8ff"], "aletas", 6, False, "bau", "incomum",
     "Bola antiga leve, feita para alvos que voam (1x)."),
    ("bola_antiga_asa", "ancient_wing_ball", "Bola Asa Antiga", "fixo", {"x": 1.5}, ["f4f4f4", "8a5a32", "4a3b2a", "c9c9c9", "3a86ff"], "aletas", 8, False, "bau", "raro",
     "Bola antiga com asas (1,5x)."),
    ("bola_antiga_jato", "ancient_jet_ball", "Bola Jato Antiga", "fixo", {"x": 2.0}, ["f4f4f4", "8a5a32", "4a3b2a", "c9c9c9", "1f4fa8"], "aletas", 10, False, "bau", "raro",
     "Bola antiga a jato (2x)."),
    ("bola_antiga_pesada", "ancient_heavy_ball", "Bola Pesada Antiga", "fixo", {"x": 1.0}, ["8a96a8", "8a5a32", "4a3b2a", "c9c9c9", "4a4e5a"], "chapa", 6, False, "bau", "incomum",
     "Bola antiga de ferro (1x)."),
    ("bola_antiga_chumbo", "ancient_leaden_ball", "Bola de Chumbo Antiga", "fixo", {"x": 1.5}, ["6a7080", "8a5a32", "4a3b2a", "c9c9c9", "4a4e5a"], "chapa", 8, False, "bau", "raro",
     "Bola antiga de chumbo (1,5x)."),
    ("bola_antiga_gigaton", "ancient_gigaton_ball", "Bola Gigaton Antiga", "fixo", {"x": 2.0}, ["4a4e5a", "8a5a32", "4a3b2a", "c9c9c9", "2a2d35"], "chapa", 10, False, "bau", "raro",
     "Bola antiga maciça (2x)."),
    ("bola_antiga_origem", "ancient_origin_ball", "Bola Origem Antiga", "garantida", {}, ["6a2a8a", "8a5a32", "4a3b2a", "f2c12e", "f2c12e"], "madeira", 18, False, "criativo", "lendario",
     "Equivale à Bola Mestra. No Cobblemon só existe no modo criativo; aqui também."),
]

EXISTENTES = {"poke_bola", "grande_bola", "ultra_bola", "bola_mestra"}
PRECO_FIXO = {"poke_bola": 20, "grande_bola": 60, "ultra_bola": 150}


def preco(b):
    iid, _cid, _n, regra, p, _c, _pad, _niv, vende, *_ = b
    if not vende:
        return None
    if iid in PRECO_FIXO:
        return PRECO_FIXO[iid]
    tipico = {"fixo": p.get("x", 1.0), "velocidade": 2.5, "nivel": 2.5, "isca": 1.0, "peso": 2.0,
              "amor": 1.0, "lua": 2.0, "tipo": 2.0, "agua": 2.0, "ninho": 2.0, "repeticao": 2.0,
              "tempo": 2.5, "escuro": 2.0, "primeiro_turno": 2.5, "dormindo": 2.5}.get(regra, 1.0)
    extra = 20 if p.get("amizade_inicial") or p.get("amizade_dobrada") or p.get("cura_total") else 0
    valor = 20 + (tipico - 1.0) * 80 + extra
    valor = max(valor, 25)  # nenhuma bola especial custa menos que as coloridas (25)
    return int(round(valor / 10.0) * 10) if valor > 25 else int(valor)


def catalogo():
    lista = []
    for b in BOLAS:
        iid, cid, nome, regra, params, cores, padrao, nivel, vende, origem, rar, desc = b
        lista.append({
            "id": iid, "cobblemon_id": "cobblemon:" + cid, "nome": nome, "regra": regra, "parametros": params,
            "cores": {"topo": cores[0], "base": cores[1], "faixa": cores[2], "botao": cores[3], "detalhe": cores[4]},
            "padrao": padrao, "nivel_liberacao": nivel, "preco": preco(b), "origem": origem,
            "raridade": rar, "descricao": desc, "antiga": cid.startswith("ancient_"),
        })
    return {
        "_leia": "48 Poké Bolas do Cobblemon (32 modernas + 16 antigas). Regras: wiki.cobblemon.com (08/11/2026). Nomes PT-BR adaptados. Ver tools/pokemon/gerar_bolas.py.",
        "bolas": lista,
    }


def tres(b):
    cor = b["cores"]["topo"]
    r, g, bl = (int(cor[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    desc = b["descricao"].replace('"', "'")
    return f'''[gd_resource type="Resource" script_class="ItemDef" load_steps=2 format=3]

[ext_resource type="Script" path="res://core/inventory/item_def.gd" id="1"]

[resource]
script = ExtResource("1")
id = "{b['id']}"
nome = "{b['nome']}"
stack_maximo = 64
cor = Color({r:.3f}, {g:.3f}, {bl:.3f}, 1)
bloco_id = 0
descricao = "{desc}"
raridade = "{b['raridade']}"
eh_bola = true
'''


def main():
    verificar = "--verificar" in sys.argv
    dados = catalogo()
    saidas = {RAIZ / "data/pokemon/bolas.json": json.dumps(dados, ensure_ascii=False, indent="\t") + "\n"}
    for b in dados["bolas"]:
        if b["id"] not in EXISTENTES:
            saidas[RAIZ / f"data/items/{b['id']}.tres"] = tres(b)
    divergentes = [p for p, t in saidas.items() if not p.exists() or p.read_text() != t]
    if verificar:
        print("bolas:", len(dados["bolas"]), "divergentes:", len(divergentes))
        sys.exit(1 if divergentes else 0)
    for p, t in saidas.items():
        p.write_text(t)
    print("bolas:", len(dados["bolas"]), "arquivos escritos:", len(saidas))
    print("ids novos:", [b["id"] for b in dados["bolas"] if b["id"] not in EXISTENTES])


if __name__ == "__main__":
    main()
