#!/usr/bin/env python3
"""Gera o catálogo dos itens do Cobblemon no jogo (W5, plano D10).

Fonte da lista: lang/en_us.json do Cobblemon 99e7233 (492 chaves
`item.cobblemon.<id>`); efeitos conferidos em docs/pesquisa/wiki/itens_wiki.json
(wiki.cobblemon.com, CC BY 4.0, 08/11/2026). Nomes e descrições em PT-BR são
adaptação/texto próprios. Cada item do lang termina em um de três destinos:
  - já existe no jogo (bolas, pedras, itens de evolução, poções, Fruta Frambo):
    só mapeado, nenhum arquivo novo;
  - novo: entra em data/items/<id>.tres, no ItemRegistry e no IconesItens;
  - excluído, com motivo (veículos, plantio, Pokédex, pesca, MTs...).
Ícones: pixel art própria desenhada por código a partir do campo `icone`
(tools/pokemon/pixelart/desenho_itens.gd); nenhuma textura do Cobblemon é usada.

Saída: data/pokemon/itens_cobblemon.json, data/items/<id>.tres dos novos e os
blocos gerados entre marcadores em core/inventory/item_registry.gd e
core/inventory/icones_itens.gd.
Uso (a partir de game/): python3 tools/pokemon/gerar_itens.py [--verificar]
"""
import json
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
LANG = RAIZ.parents[1] / "fontes_pokemon_recon/cobblemon_src/common/src/main/resources/assets/cobblemon/lang/en_us.json"
SEM_EFEITO = "Efeito ainda não implementado nesta versão."

STATS = {"hp": "Vida", "atk": "Ataque", "def": "Defesa", "spa": "Ataque Especial", "spd": "Defesa Especial", "spe": "Velocidade"}
COR_STAT = {"hp": "f2a03a", "atk": "e0483c", "def": "3f6fe0", "spa": "35c8d8", "spd": "f07ab4", "spe": "4fd06a", "": "eeeeee"}
TIPOS = {  # id cobblemon -> (slug, nome PT-BR, cor)
    "normal": ("normal", "Normal", "a8a878"), "fire": ("fogo", "Fogo", "f08030"), "water": ("agua", "Água", "6890f0"),
    "grass": ("planta", "Planta", "78c850"), "electric": ("eletrico", "Elétrico", "f8d030"), "ice": ("gelo", "Gelo", "98d8d8"),
    "fighting": ("lutador", "Lutador", "c03028"), "poison": ("venenoso", "Venenoso", "a040a0"), "ground": ("terrestre", "Terrestre", "e0c068"),
    "flying": ("voador", "Voador", "a890f0"), "psychic": ("psiquico", "Psíquico", "f85888"), "bug": ("inseto", "Inseto", "a8b820"),
    "rock": ("pedra", "Pedra", "b8a038"), "ghost": ("fantasma", "Fantasma", "705898"), "dragon": ("dragao", "Dragão", "7038f8"),
    "dark": ("sombrio", "Sombrio", "705848"), "steel": ("aco", "Metal", "b8b8d0"), "fairy": ("fada", "Fada", "ee99ac"),
}
VENDA_RARIDADE = {"comum": 10, "incomum": 40, "raro": 120, "lendario": 400}

# ------------------------------------------------------------------ mapeados

MAPEADOS = {  # cobblemon -> id já existente no jogo (bolas vêm de bolas.json)
    "fire_stone": "pedra_fogo", "thunder_stone": "pedra_trovao", "ice_stone": "pedra_gelo",
    "moon_stone": "pedra_lunar", "dawn_stone": "pedra_alvorecer", "dusk_stone": "pedra_crepusculo",
    "shiny_stone": "pedra_brilho", "malicious_armor": "armadura_maldita", "razor_claw": "garra_afiada",
    "upgrade": "melhoria", "prism_scale": "escama_prisma", "electirizer": "eletrizador",
    "metal_coat": "casaco_metal", "protector": "protetor", "dragon_scale": "escama_dragao",
    "razz_berry": "fruta_frambo", "potion": "pocao_cura", "super_potion": "pocao_maior",
}

EXCLUIDOS = {}
for _c in ("apricorn_boat", "apricorn_chest_boat", "saccharine_boat", "saccharine_chest_boat"):
    EXCLUIDOS[_c] = "veículo (barco) do Minecraft; o jogo não tem barcos"
for _c in ("black", "blue", "green", "pink", "red", "white", "yellow"):
    EXCLUIDOS[f"{_c}_apricorn_seed"] = "muda de árvore de apricorn: plantio exige blocos de árvore no mundo (worldgen), fora desta frente"
    EXCLUIDOS[f"pokedex_{_c}"] = "o jogo já tem Pokédex própria (Caderno); as 7 cores do Cobblemon são só cosméticas"
EXCLUIDOS["saccharine_sapling"] = "muda de árvore sacarina: plantio exige blocos no mundo (worldgen)"
EXCLUIDOS["vivichoke_seeds"] = "semente de cultivo: plantio exige bloco de plantação novo (worldgen)"
for _c in ("mulch_base", "coarse_mulch", "growth_mulch", "humid_mulch", "loamy_mulch", "peat_mulch", "rich_mulch", "sandy_mulch", "surprise_mulch"):
    EXCLUIDOS[_c] = "adubo de árvore de fruta (berry tree); o jogo não tem árvores de fruta plantáveis"
EXCLUIDOS["npc_editor"] = "ferramenta de administrador para editar NPCs; não é item de jogo"
EXCLUIDOS["automaton_armor_trim_smithing_template"] = "molde da mesa de ferraria do Minecraft; o jogo não tem ferraria"
EXCLUIDOS["pokerod_smithing_template"] = "molde da mesa de ferraria do Minecraft; o jogo não tem ferraria"
EXCLUIDOS["poke_rod"] = "vara de pesca; o jogo não tem pesca"
EXCLUIDOS["poke_bait"] = "isca da vara de pesca; o jogo não tem pesca"
EXCLUIDOS["technical_machine"] = "MT: o jogo não tem sistema de máquinas técnicas (golpes vêm por nível)"
EXCLUIDOS["blank_tm"] = "MT vazia: o jogo não tem sistema de máquinas técnicas"
EXCLUIDOS["poke_puff"] = "nome dinâmico ('%s Poke Puff') feito por culinária; o jogo não tem culinária"

# ------------------------------------------------------------------ novos

NOVOS = []


def novo(cid, iid, nome, cat, desc, *, rar="comum", nivel=0, origem="bau", preco=None, impl=False,
         efeito=None, icone=None, stack=64):
    texto = desc if impl else f"{desc} {SEM_EFEITO}"
    NOVOS.append({
        "cobblemon_id": cid, "id": iid, "nome": nome, "categoria": cat, "descricao": texto,
        "raridade": rar, "nivel_liberacao": nivel, "origem": origem, "preco": preco,
        "valor_venda": preco // 2 if preco else VENDA_RARIDADE[rar],
        "efeito_implementado": impl, "efeito": efeito or {}, "icone": icone or {}, "stack": stack,
    })


def ic(forma, *cores, **extra):
    d = {"forma": forma, "cores": list(cores)}
    d.update(extra)
    return d


# --- berries ---------------------------------------------------------------
# cid, nome, forma, cor, cor2, folha, padrão, efeito, nível
CURA_TERCO = {"cura_fracao": 0.333}
BERRIES = [
    ("cheri", "Cheri", "dupla", "d8283a", "ff8a8a", "3f8f2a", "", {"cura_status": "paralisado"}, 0),
    ("chesto", "Chesto", "redonda", "5a4ab8", "9a8ae8", "3f8f2a", "pontos", {"cura_status": "dormindo"}, 0),
    ("pecha", "Pecha", "coracao", "f48ab0", "ffd0e0", "5fae3c", "", {"cura_status": "envenenado"}, 0),
    ("rawst", "Rawst", "folhosa", "3fb08a", "a8f0c8", "2a7a3a", "", {"cura_status": "queimado"}, 0),
    ("aspear", "Aspear", "pera", "f2d02e", "fff3a0", "5fae3c", "pontos", {"cura_status": "congelado"}, 0),
    ("leppa", "Leppa", "redonda", "e0582a", "ffb070", "3f8f2a", "manchas", {"restaura_pp": 10}, 1),
    ("oran", "Oran", "redonda", "3a6ee8", "9ac0ff", "3f8f2a", "pontos", {"cura_pontos": 10}, 0),
    ("persim", "Persim", "gota", "f08a5a", "ffd0a0", "5fae3c", "", None, 2),
    ("lum", "Lum", "redonda", "5ab83a", "b0f080", "2a7a3a", "pontos", {"cura_status": "todos"}, 4),
    ("sitrus", "Sitrus", "redonda", "f2c02e", "fff0a0", "3f8f2a", "listras", {"cura_fracao": 0.25}, 2),
    ("figy", "Figy", "pimenta", "e0302a", "ff9080", "3f8f2a", "", CURA_TERCO, 3),
    ("wiki", "Wiki", "espinhosa", "8a4ad8", "c8a0ff", "3f8f2a", "", CURA_TERCO, 3),
    ("mago", "Mago", "alongada", "f070a0", "ffc0d8", "5fae3c", "", CURA_TERCO, 3),
    ("aguav", "Aguav", "sino", "4ab84a", "b0f0a0", "2a7a3a", "listras", CURA_TERCO, 3),
    ("iapapa", "Iapapa", "oval", "f2a02e", "ffe080", "5fae3c", "listras", CURA_TERCO, 3),
    ("bluk", "Bluk", "alongada", "6a4ac8", "f4f4ff", "3f8f2a", "ponta", None, 1),
    ("nanab", "Nanab", "alongada", "f07aa8", "f8e060", "3f8f2a", "ponta", None, 1),
    ("wepear", "Wepear", "pera", "8ad048", "e8ffb0", "3f8f2a", "", None, 1),
    ("pinap", "Pinap", "coroa", "f2c83a", "fff0a0", "3f9f2a", "xadrez", None, 1),
    ("pomeg", "Pomeg", "redonda", "c8202e", "ff8090", "c8202e", "coroinha", None, 5),
    ("kelpsy", "Kelpsy", "folhosa", "3a7ae0", "a0d0ff", "2a6a8a", "", None, 5),
    ("qualot", "Qualot", "cacho", "f2c02e", "fff0b0", "5fae3c", "", None, 5),
    ("hondew", "Hondew", "redonda", "5ac83a", "d0ff90", "3f8f2a", "listras", None, 5),
    ("grepa", "Grepa", "espinhosa", "f2d84a", "fff8c0", "5fae3c", "", None, 5),
    ("tamato", "Tamato", "espinhosa", "e0302a", "ff9a80", "3f8f2a", "", None, 5),
    ("cornn", "Cornn", "espiga", "7a4ab8", "c8a0f0", "5fae3c", "", None, 2),
    ("magost", "Magost", "redonda", "f08aa8", "ffe0ec", "5fae3c", "listras", None, 2),
    ("rabuta", "Rabuta", "espinhosa", "8ac83a", "e0ff9a", "3f8f2a", "pelos", None, 2),
    ("nomel", "Nomel", "oval", "f8e04a", "fffbc0", "5fae3c", "", None, 2),
    ("spelon", "Spelon", "espinhosa", "f04a3a", "ffb0a0", "3f8f2a", "", None, 2),
    ("pamtre", "Pamtre", "cacho", "b05ad8", "f0c8ff", "5fae3c", "", None, 2),
    ("watmel", "Watmel", "cabaca", "f07ab0", "5ab83a", "3f8f2a", "listras", None, 2),
    ("durin", "Durin", "espinhosa", "5aa83a", "c0f080", "2a7a3a", "", None, 2),
    ("belue", "Belue", "redonda", "3a2a5a", "8a7ac8", "3f8f2a", "brilho", None, 2),
    ("occa", "Occa", "pimenta", "f05a2a", "ffd04a", "3f8f2a", "", None, 6),
    ("passho", "Passho", "gota", "3a8ae8", "b0e0ff", "3f8f2a", "", None, 6),
    ("wacan", "Wacan", "raio", "f8d030", "fff8c0", "3f8f2a", "", None, 6),
    ("rindo", "Rindo", "folhosa", "4ab84a", "c0f0a0", "2a7a3a", "", None, 6),
    ("yache", "Yache", "estrela", "8ad8f0", "f0ffff", "3f8f8a", "", None, 6),
    ("chople", "Chople", "pimenta", "f0702a", "ffe0a0", "3f8f2a", "", None, 6),
    ("kebia", "Kebia", "oval", "4a9a4a", "a050c0", "3f8f2a", "pontos", None, 6),
    ("shuca", "Shuca", "castanha", "c8903a", "f0d090", "6a4a1a", "", None, 6),
    ("coba", "Coba", "sino", "8ac8f0", "f0faff", "3f8f8a", "", None, 6),
    ("payapa", "Payapa", "redonda", "a050d8", "f0c0ff", "5fae3c", "listras", None, 6),
    ("tanga", "Tanga", "folhosa", "8ac83a", "f0ff9a", "3f8f2a", "", None, 6),
    ("charti", "Charti", "pera", "d8a83a", "f8e0a0", "5fae3c", "pontos", None, 6),
    ("kasib", "Kasib", "gota", "a898c8", "f0e8ff", "6a5a8a", "", None, 6),
    ("haban", "Haban", "coracao", "d8303a", "ff9aa0", "3f8f2a", "", None, 6),
    ("colbur", "Colbur", "redonda", "6a3a8a", "b08ad0", "3f8f2a", "pelos", None, 6),
    ("babiri", "Babiri", "espinhosa", "4a9a7a", "b0e0d0", "2a6a5a", "", None, 6),
    ("chilan", "Chilan", "oval", "f0e0a0", "fffbe8", "8a9a3a", "", None, 6),
    ("roseli", "Roseli", "flor", "f080b0", "ffe0f0", "3f8f2a", "", None, 6),
    ("liechi", "Liechi", "redonda", "f05a8a", "ffffff", "3f8f2a", "onda", None, 10),
    ("ganlon", "Ganlon", "redonda", "4a3a8a", "f0d04a", "3f8f2a", "onda", None, 10),
    ("salac", "Salac", "pera", "5ac83a", "e0ffb0", "3f8f2a", "listras", None, 10),
    ("petaya", "Petaya", "pimenta", "f0508a", "ffe060", "3f8f2a", "escamas", None, 10),
    ("apicot", "Apicot", "redonda", "3a6ad8", "a0c0ff", "3f8f2a", "espiral", None, 10),
    ("lansat", "Lansat", "redonda", "e0302a", "ffb0a0", "2a7a3a", "coroinha", None, 12),
    ("starf", "Starf", "estrela", "4ac85a", "e0ffd0", "2a7a3a", "", None, 12),
    ("enigma", "Enigma", "estrela", "3a2a4a", "5ac85a", "3f8f2a", "pontos", None, 12),
    ("micle", "Micle", "gota", "4ab84a", "f0f08a", "2a7a3a", "", None, 10),
    ("custap", "Custap", "redonda", "f05a6a", "ffd0d0", "3f8f2a", "brilho", None, 10),
    ("jaboca", "Jaboca", "espinhosa", "f0c83a", "fff0b0", "5fae3c", "", None, 8),
    ("rowap", "Rowap", "redonda", "5a9ae8", "e0f0ff", "3f8f2a", "pontos", None, 8),
    ("kee", "Kee", "oval", "f0d84a", "8ac83a", "5fae3c", "manchas", None, 8),
    ("maranga", "Maranga", "alongada", "3a5ad8", "8ac8ff", "3f8f2a", "listras", None, 8),
    ("hopo", "Hopo", "pera", "b8d84a", "f8ffc0", "5fae3c", "pontos", {"restaura_pp": 10}, 3),
    ("eggant", "Eggant", "oval", "8a4ab8", "f4f4f4", "3f8f2a", "ponta", None, 4),
    ("touga", "Touga", "redonda", "d8303a", "ffa0a0", "3f8f2a", "pelos", None, 6),
]
DESC_BERRY = {
    "cheri": "Cura a paralisia de um Pokémon.", "chesto": "Acorda um Pokémon que está dormindo.",
    "pecha": "Cura o envenenamento de um Pokémon.", "rawst": "Cura a queimadura de um Pokémon.",
    "aspear": "Descongela um Pokémon congelado.", "leppa": "Devolve 10 PP ao golpe que mais precisa.",
    "oran": "Recupera 10 de vida de um Pokémon.", "lum": "Cura qualquer problema de status de um Pokémon.",
    "sitrus": "Recupera 1/4 da vida máxima de um Pokémon.", "hopo": "Devolve 10 PP ao golpe que mais precisa.",
    "persim": "No Cobblemon cura a confusão (o jogo ainda não tem confusão).",
    "touga": "No Cobblemon cura a confusão (o jogo ainda não tem confusão).",
    "eggant": "No Cobblemon cura a paixão em batalha.",
}
# Consolidação 08/nov/2026 (frente MOTOR): frutas seguradas agem sozinhas em
# batalha (ItensSegurados, core/battle/itens_segurados.gd) e frutas de treino.
RESISTE = {"occa": "fire", "passho": "water", "wacan": "electric", "rindo": "grass", "yache": "ice",
           "chople": "fighting", "kebia": "poison", "shuca": "ground", "coba": "flying", "payapa": "psychic",
           "tanga": "bug", "charti": "rock", "kasib": "ghost", "haban": "dragon", "colbur": "dark",
           "babiri": "steel", "chilan": "normal", "roseli": "fairy"}
APERTO_STAT = {"liechi": "atk", "ganlon": "def", "salac": "spe", "petaya": "spa", "apicot": "spd"}
TREINO_BERRY = {"pomeg": "hp", "kelpsy": "atk", "qualot": "def", "hondew": "spa", "grepa": "spd", "tamato": "spe"}
SEGURA_BERRY = {
    "cheri": "fruta_status:paralisado", "chesto": "fruta_status:dormindo", "pecha": "fruta_status:envenenado",
    "rawst": "fruta_status:queimado", "aspear": "fruta_status:congelado", "lum": "fruta_status:todos",
    "persim": "fruta_confusao", "touga": "fruta_confusao", "oran": "fruta_cura_pontos:10:0.5",
    "sitrus": "fruta_cura:0.25:0.5", "leppa": "fruta_pp", "starf": "fruta_aperto:aleatorio",
    "lansat": "fruta_critico", "micle": "fruta_precisao", "custap": "fruta_primeiro",
    "jaboca": "fruta_revida:fisico", "rowap": "fruta_revida:especial",
    "kee": "fruta_defesa:fisico:def", "maranga": "fruta_defesa:especial:spd", "enigma": "fruta_enigma",
}
for _c in ("figy", "wiki", "mago", "aguav", "iapapa"):
    SEGURA_BERRY[_c] = "fruta_cura:0.333:0.25"
for _c, _t in RESISTE.items():
    SEGURA_BERRY[_c] = f"fruta_resiste:{_t}"
for _c, _s in APERTO_STAT.items():
    SEGURA_BERRY[_c] = f"fruta_aperto:{_s}"
SEGURA_TXT = {
    "fruta_status": "Segurada, cura sozinha esse problema em batalha.",
    "fruta_confusao": "Segurada, cura sozinha a confusão em batalha.",
    "fruta_cura_pontos": "Segurada, é comida sozinha quando a vida cai à metade.",
    "fruta_cura": "Segurada, é comida sozinha quando a vida fica baixa.",
    "fruta_pp": "Segurada, devolve 10 PP ao golpe que zerar (golpes com PP).",
}
for c, n, forma, cor, cor2, folha, padrao, ef, niv in BERRIES:
    desc = DESC_BERRY.get(c)
    if desc is None and ef == CURA_TERCO:
        desc = "Recupera 1/3 da vida máxima de um Pokémon."
    segura = SEGURA_BERRY.get(c, "")
    if c in TREINO_BERRY:
        ef = {"treino_stat": TREINO_BERRY[c], "treino_pontos": -10, "amizade_delta": 5}
        desc = (f"Diminui em 10 o treino de {STATS[TREINO_BERRY[c]]} de um Pokémon e aumenta a amizade."
                " Pode ser comida (recupera 2 de fome).")
    if c in ("persim", "touga"):
        desc = "Segurada, cura sozinha a confusão em batalha. Pode ser comida (recupera 2 de fome)."
    impl = ef is not None or segura != ""
    efeito = {"eh_comida": True, "restaura_fome": 2, "eh_remedio": ef is not None}
    efeito.update(ef or {})
    if segura:
        efeito["efeito_segurado"] = segura
        extra = SEGURA_TXT.get(segura.split(":")[0])
        if desc is not None and extra and extra not in desc:
            desc = f"{desc} {extra}"
        elif ef == CURA_TERCO:
            desc = f"{desc} Segurada, é comida sozinha quando a vida fica abaixo de 1/4."
    if desc is None and segura:
        if c in RESISTE:
            nome_t = TIPOS[RESISTE[c]][1]
            desc = (f"Segurada: corta à metade o primeiro golpe {'de' if c == 'chilan' else 'super efetivo de'} "
                    f"tipo {nome_t} que o Pokémon levar (a fruta é gasta).")
        elif c in APERTO_STAT:
            desc = f"Segurada: sobe 1 nível de {STATS[APERTO_STAT[c]]} quando a vida fica abaixo de 1/4."
        else:
            desc = {
                "starf": "Segurada: sobe muito (2 níveis) um atributo ao acaso quando a vida fica abaixo de 1/4.",
                "lansat": "Segurada: aumenta muito a chance de acerto crítico quando a vida fica abaixo de 1/4.",
                "micle": "Segurada: o próximo golpe fica 20% mais preciso quando a vida fica abaixo de 1/4.",
                "custap": "Segurada: faz o Pokémon agir primeiro no turno seguinte quando a vida fica abaixo de 1/4.",
                "jaboca": "Segurada: fere em 1/8 da vida quem acertar o dono com golpe físico.",
                "rowap": "Segurada: fere em 1/8 da vida quem acertar o dono com golpe especial.",
                "kee": "Segurada: sobe a Defesa ao levar um golpe físico.",
                "maranga": "Segurada: sobe a Defesa Especial ao levar um golpe especial.",
                "enigma": "Segurada: recupera 1/4 da vida ao levar um golpe super efetivo.",
            }[c]
        desc += " Pode ser comida (recupera 2 de fome)."
    if desc is None:
        resist = {"occa": "fire", "passho": "water", "wacan": "electric", "rindo": "grass", "yache": "ice",
                  "chople": "fighting", "kebia": "poison", "shuca": "ground", "coba": "flying", "payapa": "psychic",
                  "tanga": "bug", "charti": "rock", "kasib": "ghost", "haban": "dragon", "colbur": "dark",
                  "babiri": "steel", "chilan": "normal", "roseli": "fairy"}
        aperto = {"liechi": "sobe o Ataque", "ganlon": "sobe a Defesa", "salac": "sobe a Velocidade",
                  "petaya": "sobe o Ataque Especial", "apicot": "sobe a Defesa Especial",
                  "lansat": "aumenta a chance de acerto crítico", "starf": "sobe muito um atributo ao acaso",
                  "micle": "melhora a precisão do próximo golpe", "custap": "faz agir primeiro"}
        ev = {"pomeg": "hp", "kelpsy": "atk", "qualot": "def", "hondew": "spa", "grepa": "spd", "tamato": "spe"}
        if False and c in resist:
            desc = f"No Cobblemon, segurada, reduz à metade um golpe super efetivo do tipo {TIPOS[resist[c]][1]}."
        elif c in aperto:
            desc = f"No Cobblemon, segurada, {aperto[c]} quando a vida fica abaixo de 1/4."
        elif False and c in ev:
            desc = f"No Cobblemon diminui o treino de {STATS[ev[c]]} e aumenta a amizade."
        elif c in ("jaboca", "rowap"):
            desc = "No Cobblemon, segurada, fere quem acertar o dono com um golpe " + ("físico." if c == "jaboca" else "especial.")
        elif c in ("kee", "maranga"):
            desc = "No Cobblemon, segurada, sobe a " + ("Defesa" if c == "kee" else "Defesa Especial") + " ao ser atingida."
        elif c == "enigma":
            desc = "No Cobblemon, segurada, recupera vida ao levar um golpe super efetivo."
        else:
            desc = "Fruta de sabor forte, usada na culinária e nas mutações de frutas do Cobblemon."
        desc += " Pode ser comida (recupera 2 de fome)."
    rar = "comum" if niv <= 3 else ("incomum" if niv <= 8 else "raro")
    preco = {"oran": 20, "pecha": 30, "cheri": 30, "chesto": 30, "rawst": 30, "aspear": 30, "sitrus": 60, "leppa": 80, "lum": 120}.get(c)
    novo(f"{c}_berry", f"fruta_{c}", f"Fruta {n}", "Berries", desc, rar=rar, nivel=niv,
         origem="loja" if preco else "drop", preco=preco, impl=impl, efeito=efeito,
         icone=ic("berry", cor, cor2, folha=folha, v=forma, padrao=padrao), stack=32)

# --- apricorns, folhas de menta e outros materiais -----------------------------
APRICORNS = [("red", "Vermelho", "d8302a"), ("yellow", "Amarelo", "f2c12e"), ("green", "Verde", "4caf50"),
             ("blue", "Azul", "3a76e8"), ("pink", "Rosa", "ff7eb6"), ("black", "Preto", "3a3a46"), ("white", "Branco", "f0f0f0")]
for c, n, cor in APRICORNS:
    novo(f"{c}_apricorn", f"apricorn_{n.lower()}", f"Apricorn {n}", "Materiais Cobblemon",
         f"Fruto de casca dura das árvores de apricorn; no Cobblemon é o material das Poké Bolas de cor {n.lower()} (receita).",
         nivel=0, origem="drop", preco=15, icone=ic("apricorn", cor))
    novo(f"aprijuice_{c}", f"suco_apricorn_{n.lower()}", f"Suco de Apricorn {n}", "Materiais Cobblemon",
         "Suco dado a Pokémon de montaria no Cobblemon para treinar os atributos de corrida.",
         rar="incomum", nivel=4, origem="bau", icone=ic("xicara", cor, "f4f4f4", v="garrafa"))
MENTA_FOLHAS = {"red": ("Vermelha", "e0483c"), "blue": ("Azul", "3f6fe0"), "cyan": ("Ciano", "35c8d8"),
                "pink": ("Rosa", "f07ab4"), "green": ("Verde", "4fd06a"), "white": ("Branca", "eeeeee")}
for c, (n, cor) in MENTA_FOLHAS.items():
    novo(f"{c}_mint_leaf", f"folha_menta_{n.lower()}", f"Folha de Menta {n}", "Materiais Cobblemon",
         "Folha colhida da plantação de menta; no Cobblemon é ingrediente das mentas de natureza.", nivel=6, origem="drop",
         icone=ic("folha_menta", cor))
for cid, iid, nome, cor, desc in [
    ("tumblestone", "pedra_rolada", "Pedra Rolada", "e8a050", "Cristal laranja que cresce em cavernas; material das Poké Bolas antigas."),
    ("black_tumblestone", "pedra_rolada_negra", "Pedra Rolada Negra", "4a4458", "Cristal escuro de cavernas; material das Poké Bolas antigas pesadas."),
    ("sky_tumblestone", "pedra_rolada_celeste", "Pedra Rolada Celeste", "6ac8f0", "Cristal azul-céu; material das Poké Bolas antigas aladas."),
]:
    novo(cid, iid, nome, "Materiais Cobblemon", desc, rar="incomum", nivel=5, origem="drop",
         icone=ic("pedra_rolada", cor))
for cid, iid, nome, forma, cores, desc in [
    ("galarica_nuts", "nozes_galarica", "Nozes Galarica", "comida", ["b07a3a", "e8c080"], "Nozes de Galar; viram o Bracelete e a Coroa Galarica."),
    ("hearty_grains", "graos_nutritivos", "Grãos Nutritivos", "comida", ["d8b048", "f8e8a0"], "Cereal de pântanos e rios usado em receitas e cozido na fogueira."),
    ("vivichoke", "vivichoque", "Vivichoque", "comida", ["5aa86a", "c0f0b0"], "Planta rara usada como tempero nutritivo na culinária."),
    ("tasty_tail", "cauda_saborosa", "Cauda Saborosa", "cauda", ["f0a0b0", "ffe0e8"], "Ponta de cauda saborosa usada como ingrediente de receitas."),
    ("medicinal_brew", "infusao_medicinal", "Infusão Medicinal", "xicara", ["6ab05a", "e0d0b0"], "Base de ervas usada para preparar remédios e itens de batalha."),
    ("bugwort", "erva_inseto", "Erva-de-Inseto", "erva", ["d8e05a", "8a9a2a"], "Erva amarga dos pântanos usada como tempero."),
]:
    v = {"galarica_nuts": "nozes", "hearty_grains": "graos", "vivichoke": "alcachofra"}.get(cid, "")
    novo(cid, iid, nome, "Materiais Cobblemon", desc, nivel=3, origem="drop", impl=False,
         icone=ic(forma, *cores, v=v))

# --- remédios --------------------------------------------------------------
REMEDIOS = [  # cid, id, nome, categoria, efeito, nível, preço, ícone, descrição
    ("hyper_potion", "hiper_pocao", "Hiper Poção", "Cura", {"cura_pontos": 120}, 4, 250, ic("spray", "f04aa0", "8a2a6a"), "Recupera 120 de vida de um Pokémon."),
    ("max_potion", "pocao_maxima", "Poção Máxima", "Cura", {"cura_fracao": 1.0}, 8, 450, ic("spray", "3a8ae8", "1f4fa8", v="max"), "Recupera toda a vida de um Pokémon."),
    ("full_restore", "restauracao_total", "Restauração Total", "Cura", {"cura_fracao": 1.0, "cura_status": "todos"}, 10, 600, ic("spray", "f2d02e", "3aa84a", v="max"), "Recupera toda a vida e cura qualquer status de um Pokémon."),
    ("remedy", "remedio_caseiro", "Remédio Caseiro", "Cura", {"cura_pontos": 20}, 0, 30, ic("embrulho", "a8c86a", "6a8a3a", v="1"), "Trouxinha de ervas amargas: recupera 20 de vida."),
    ("fine_remedy", "remedio_refinado", "Remédio Refinado", "Cura", {"cura_pontos": 60}, 3, 120, ic("embrulho", "6ab0a0", "3a7a6a", v="2"), "Trouxinha de ervas escolhidas: recupera 60 de vida."),
    ("superb_remedy", "remedio_supremo", "Remédio Supremo", "Cura", {"cura_pontos": 120}, 6, 260, ic("embrulho", "d8a0e0", "8a5aa0", v="3"), "Trouxinha das melhores ervas: recupera 120 de vida."),
    ("berry_juice", "suco_fruta", "Suco de Fruta", "Cura", {"cura_pontos": 20}, 1, 40, ic("xicara", "f2a03a", "f4f4f4", v="copo"), "Suco que recupera 20 de vida. Segurado, é bebido sozinho quando a vida cai à metade."),
    ("antidote", "antidoto", "Antídoto", "Remédios", {"cura_status": "envenenado"}, 0, 40, ic("spray", "8a4ad8", "f2c12e", v="veneno"), "Cura o envenenamento de um Pokémon."),
    ("paralyze_heal", "antiparalisia", "Antiparalisia", "Remédios", {"cura_status": "paralisado"}, 0, 40, ic("spray", "f2d02e", "8a6a1a", v="raio"), "Cura a paralisia de um Pokémon."),
    ("awakening", "despertador", "Despertador", "Remédios", {"cura_status": "dormindo"}, 0, 40, ic("spray", "3a6ee8", "f2c12e", v="sono"), "Acorda um Pokémon que está dormindo."),
    ("burn_heal", "antiqueimadura", "Antiqueimadura", "Remédios", {"cura_status": "queimado"}, 0, 40, ic("spray", "f05a2a", "f2d02e", v="fogo"), "Cura a queimadura de um Pokémon."),
    ("ice_heal", "antigelo", "Antigelo", "Remédios", {"cura_status": "congelado"}, 0, 40, ic("spray", "8ad8f0", "3a6ee8", v="gelo"), "Descongela um Pokémon congelado."),
    ("full_heal", "cura_total", "Cura Total", "Remédios", {"cura_status": "todos"}, 3, 120, ic("spray", "f2e04a", "3aa84a", v="status"), "Cura qualquer problema de status de um Pokémon."),
    ("heal_powder", "po_curativo", "Pó Curativo", "Remédios", {"cura_status": "todos", "amizade_delta": -5}, 2, 60, ic("po", "f0f0d0", "8a6a3a"), "Pó amargo que cura qualquer status, mas o Pokémon não gosta (amizade -5)."),
    ("revive", "reviver", "Reviver", "Remédios", {"revive": True, "cura_fracao": 0.5}, 3, 300, ic("reviver", "f2d02e", "fff4a0"), "Reanima um Pokémon desmaiado com metade da vida."),
    ("max_revive", "reviver_maximo", "Reviver Máximo", "Remédios", {"revive": True, "cura_fracao": 1.0}, 10, None, ic("reviver", "f2d02e", "fff4a0", v="max"), "Reanima um Pokémon desmaiado com a vida toda."),
    ("revival_herb", "erva_revitalizante", "Erva Revitalizante", "Remédios", {"revive": True, "cura_fracao": 1.0, "amizade_delta": -15}, 8, None, ic("erva", "f2d02e", "4aa84a", v="flor"), "Erva amarguíssima que reanima um Pokémon desmaiado com a vida toda (amizade -15)."),
    ("energy_root", "raiz_energetica", "Raiz Energética", "Remédios", {"cura_pontos": 120, "amizade_delta": -10}, 5, 150, ic("raiz", "d8b070", "8a6a3a"), "Raiz amarga que recupera 120 de vida (amizade -10)."),
    ("ether", "eter", "Éter", "Remédios", {"restaura_pp": 10}, 3, 150, ic("frasco_pp", "8ad0f0", "3a8ae8"), "Devolve 10 PP a um golpe."),
    ("max_ether", "eter_maximo", "Éter Máximo", "Remédios", {"restaura_pp": 999}, 7, 350, ic("frasco_pp", "f0a0e0", "a050c0"), "Devolve todos os PP de um golpe."),
    ("elixir", "elixir", "Elixir", "Remédios", {"restaura_pp": 10, "restaura_pp_todos_golpes": True}, 6, 450, ic("frasco_pp", "8ad0f0", "3a8ae8", v="duplo"), "Devolve 10 PP a todos os golpes de um Pokémon."),
    ("max_elixir", "elixir_maximo", "Elixir Máximo", "Remédios", {"restaura_pp": 999, "restaura_pp_todos_golpes": True}, 12, None, ic("frasco_pp", "f0a0e0", "a050c0", v="duplo"), "Devolve todos os PP de todos os golpes de um Pokémon."),
]
for cid, iid, nome, cat, ef, niv, preco, icone, desc in REMEDIOS:
    efeito = {"eh_remedio": True}
    efeito.update(ef)
    if iid == "suco_fruta":
        efeito["efeito_segurado"] = "fruta_cura_pontos:20:0.5"
    rar = "comum" if niv <= 3 else ("incomum" if niv <= 8 else "raro")
    novo(cid, iid, nome, cat, desc, rar=rar, nivel=niv, origem="loja" if preco else "recompensa",
         preco=preco, impl=True, efeito=efeito, icone=icone, stack=16)
for cid, iid, nome, stat in [("x_attack", "x_ataque", "X Ataque", "atk"), ("x_defence", "x_defesa", "X Defesa", "def"),
                             ("x_special_attack", "x_ataque_especial", "X Ataque Especial", "spa"),
                             ("x_special_defence", "x_defesa_especial", "X Defesa Especial", "spd"),
                             ("x_speed", "x_velocidade", "X Velocidade", "spe"), ("x_accuracy", "x_precisao", "X Precisão", "")]:
    alvo = STATS.get(stat, "Precisão")
    novo(cid, iid, nome, "Remédios", f"Em batalha, sobe um nível de {alvo} do Pokémon até ele sair de campo.",
         rar="incomum", nivel=5, origem="loja", preco=120, impl=True,
         efeito={"efeito_batalha": f"estagio:{stat or 'precisao'}:1"},
         icone=ic("spray", COR_STAT[stat] if stat else "c8c8c8", "2a2a2a", v="x"), stack=16)
novo("dire_hit", "golpe_certeiro", "Golpe Certeiro", "Remédios", "Em batalha, aumenta muito a chance de acerto crítico até o Pokémon sair de campo.",
     rar="incomum", nivel=5, origem="loja", preco=150, impl=True, efeito={"efeito_batalha": "critico"},
     icone=ic("spray", "f05a2a", "2a2a2a", v="alvo"), stack=16)
novo("guard_spec", "guarda_especial", "Guarda Especial", "Remédios", "Em batalha, impede que o oponente reduza os atributos da equipe por 5 turnos.",
     rar="incomum", nivel=5, origem="loja", preco=150, impl=True, efeito={"efeito_batalha": "guarda"},
     icone=ic("spray", "3ab8a8", "2a2a2a", v="escudo"), stack=16)
novo("moomoo_milk", "leite_moomoo", "Leite Moomoo", "Remédios", "Leite fresco e nutritivo: recupera 100 de vida de um Pokémon.",
     nivel=2, origem="loja", preco=60, impl=True, efeito={"eh_remedio": True, "cura_pontos": 100},
     icone=ic("xicara", "f8f8f8", "3a6ee8", v="garrafa"), stack=16)

# --- doces, vitaminas, penas, mochis, mentas -------------------------------------
for suf, xp, niv, preco, rar in [("xs", 100, 1, 50, "comum"), ("s", 800, 3, 150, "comum"), ("m", 3000, 6, 400, "incomum"),
                                 ("l", 10000, 10, None, "raro"), ("xl", 30000, 14, None, "raro")]:
    novo(f"exp_candy_{suf}", f"doce_xp_{suf}", f"Doce de Experiência {suf.upper()}", "Doces e Vitaminas",
         f"Dá {xp} pontos de experiência a um Pokémon. A evolução continua exigindo as 10 batalhas selvagens.",
         rar=rar, nivel=niv, origem="loja" if preco else "recompensa", preco=preco, impl=True,
         efeito={"eh_remedio": True, "xp_concedido": xp}, icone=ic("doce_xp", "f2c12e", "3a86ff", v=suf), stack=32)
novo("rare_candy", "doce_raro", "Doce Raro", "Doces e Vitaminas",
     "Sobe um nível de um Pokémon na hora. A evolução continua exigindo as 10 batalhas selvagens.",
     rar="raro", nivel=12, origem="recompensa", impl=True, efeito={"eh_remedio": True, "niveis_concedidos": 1},
     icone=ic("doce_raro", "4a7ae8", "a0c8ff"), stack=32)
for cid, iid, nome, stat, sobe in [
    ("health_candy", "doce_vida", "Doce da Vida", "hp", True), ("mighty_candy", "doce_forca", "Doce da Força", "atk", True),
    ("tough_candy", "doce_resistencia", "Doce da Resistência", "def", True), ("smart_candy", "doce_mente", "Doce da Mente", "spa", True),
    ("courage_candy", "doce_coragem", "Doce da Coragem", "spd", True), ("quick_candy", "doce_rapidez", "Doce da Rapidez", "spe", True),
    ("sickly_candy", "doce_enjoado", "Doce Enjoado", "hp", False), ("weak_candy", "doce_fraco", "Doce Fraco", "atk", False),
    ("brittle_candy", "doce_quebradico", "Doce Quebradiço", "def", False), ("numb_candy", "doce_dormente", "Doce Dormente", "spa", False),
    ("coward_candy", "doce_covarde", "Doce Covarde", "spd", False), ("slow_candy", "doce_lento", "Doce Lento", "spe", False),
]:
    novo(cid, iid, nome, "Doces e Vitaminas",
         f"{'Aumenta' if sobe else 'Diminui'} em 1 o potencial (IV) de {STATS[stat]} de um Pokémon. "
         "Sem sistema no jogo: o potencial (IV) é fixo para todos (ADR-040).",
         rar="raro", nivel=12, origem="recompensa", icone=ic("doce_treino", COR_STAT[stat], v="sobe" if sobe else "desce"), stack=32)
for cid, iid, nome, stat, preco in [("hp_up", "vitamina_vida", "Vitamina de Vida", "hp", 500), ("protein", "proteina", "Proteína", "atk", 500),
                                    ("iron", "ferro", "Ferro", "def", 500), ("calcium", "calcio", "Cálcio", "spa", 500),
                                    ("zinc", "zinco", "Zinco", "spd", 500), ("carbos", "carbos", "Carbos", "spe", 500)]:
    novo(cid, iid, nome, "Doces e Vitaminas",
         f"Vitamina que soma 10 ao treino de {STATS[stat]} (até 100 por vitaminas; cada 4 pontos de treino valem +1 no atributo no nível 100).",
         rar="incomum", nivel=6, origem="loja", preco=preco, impl=True,
         efeito={"eh_remedio": True, "treino_stat": stat, "treino_pontos": 10, "treino_teto": 100},
         icone=ic("vitamina", COR_STAT[stat], "f4f4f4"), stack=32)
novo("pp_up", "mais_pp", "Mais PP", "Doces e Vitaminas", "Aumenta o máximo de PP de um golpe. Sem sistema no jogo: o PP máximo é fixo e o ataque rápido e o super não gastam PP.",
     rar="raro", nivel=8, origem="recompensa", icone=ic("vitamina", "f2c12e", "3a86ff", v="pp"), stack=32)
novo("pp_max", "pp_maximo", "PP Máximo", "Doces e Vitaminas", "Leva o PP de um golpe ao máximo possível. Sem sistema no jogo: o PP máximo é fixo.",
     rar="raro", nivel=12, origem="recompensa", icone=ic("vitamina", "a050c0", "f2c12e", v="pp"), stack=32)
for stat, suf, n in [("hp", "vida", "da Vida"), ("atk", "musculo", "do Músculo"), ("def", "resistencia", "da Resistência"),
                     ("spa", "genio", "do Gênio"), ("spd", "esperteza", "da Esperteza"), ("spe", "veloz", "Veloz")]:
    cid = {"hp": "health", "atk": "muscle", "def": "resist", "spa": "genius", "spd": "clever", "spe": "swift"}[stat]
    novo(f"{cid}_feather", f"pena_{suf}", f"Pena {n}", "Doces e Vitaminas",
         f"Pena leve que soma 1 ao treino de {STATS[stat]} (até 252).", nivel=3, origem="drop", impl=True,
         efeito={"eh_remedio": True, "treino_stat": stat, "treino_pontos": 1},
         icone=ic("pena", COR_STAT[stat]), stack=32)
    novo(f"{cid}_mochi", f"mochi_{suf}", f"Mochi {n}", "Doces e Vitaminas",
         f"Bolinho de arroz que soma 10 ao treino de {STATS[stat]} (até 252).", rar="incomum", nivel=6, origem="bau",
         impl=True, efeito={"eh_remedio": True, "treino_stat": stat, "treino_pontos": 10},
         icone=ic("mochi", COR_STAT[stat]), stack=32)
novo("fresh_start_mochi", "mochi_recomeco", "Mochi do Recomeço", "Doces e Vitaminas", "Zera todo o treino de um Pokémon.",
     rar="raro", nivel=8, origem="bau", impl=True, efeito={"eh_remedio": True, "treino_zerar": True},
     icone=ic("mochi", "f4f4f4", v="recomeco"), stack=32)
novo("ability_capsule", "capsula_habilidade", "Cápsula de Habilidade", "Doces e Vitaminas",
     "Troca a habilidade de um Pokémon pela outra habilidade comum da espécie. Sem sistema no jogo: habilidades não agem em batalha.", rar="raro", nivel=12, origem="recompensa",
     icone=ic("capsula", "f2c12e", "e0483c"))
novo("ability_patch", "adesivo_habilidade", "Adesivo de Habilidade", "Doces e Vitaminas",
     "Troca a habilidade de um Pokémon pela habilidade oculta. Sem sistema no jogo: habilidades não agem em batalha.", rar="lendario", nivel=16, origem="recompensa",
     icone=ic("capsula", "a050c0", "f2c12e", v="adesivo"))
MENTAS = [("adamant", "firme", "Firme", "atk", "spa"), ("bold", "ousada", "Ousada", "def", "atk"), ("brave", "corajosa", "Corajosa", "atk", "spe"),
          ("calm", "calma", "Calma", "spd", "atk"), ("careful", "cuidadosa", "Cuidadosa", "spd", "spa"), ("gentle", "gentil", "Gentil", "spd", "def"),
          ("hasty", "apressada", "Apressada", "spe", "def"), ("impish", "travessa", "Travessa", "def", "spa"), ("jolly", "alegre", "Alegre", "spe", "spa"),
          ("lax", "descuidada", "Descuidada", "def", "spd"), ("lonely", "solitaria", "Solitária", "atk", "def"), ("mild", "suave", "Suave", "spa", "def"),
          ("modest", "modesta", "Modesta", "spa", "atk"), ("naive", "ingenua", "Ingênua", "spe", "spd"), ("naughty", "levada", "Levada", "atk", "spd"),
          ("quiet", "quieta", "Quieta", "spa", "spe"), ("rash", "impulsiva", "Impulsiva", "spa", "spd"), ("relaxed", "tranquila", "Tranquila", "def", "spe"),
          ("sassy", "atrevida", "Atrevida", "spd", "spe"), ("serious", "seria", "Séria", "", ""), ("timid", "timida", "Tímida", "spe", "atk")]
for cid, suf, n, sobe, desce in MENTAS:
    efeito_txt = (f"{STATS[sobe]} +10% e {STATS[desce]} -10%" if sobe else "deixa todos os atributos neutros")
    novo(f"{cid}_mint", f"menta_{suf}", f"Menta {n}", "Doces e Vitaminas",
         f"Muda o jeito (natureza) do Pokémon: {efeito_txt}.", rar="raro", nivel=9, origem="recompensa",
         impl=True, efeito={"eh_remedio": True, "natureza": suf},
         icone=ic("menta", COR_STAT[sobe], COR_STAT[desce]), stack=32)

# --- gemas de tipo ---------------------------------------------------------------
for t, (slug, nome, cor) in TIPOS.items():
    novo(f"{t}_gem", f"gema_{slug}", f"Gema de {nome}", "Coleção",
         f"Gema do tipo {nome} encontrada em cavernas e ruínas. Segurada, o primeiro golpe de {nome} sai 30% mais forte e a gema se gasta.",
         rar="incomum", nivel=7, origem="bau", impl=True, efeito={"efeito_segurado": f"gema:{t}"},
         icone=ic("gema_tipo", cor, tipo=slug))

# --- fósseis ----------------------------------------------------------------------
for cid, iid, nome, pk, v, cor in [
    ("helix_fossil", "fossil_helice", "Fóssil Hélice", "Omanyte", "helice", "c8a070"),
    ("dome_fossil", "fossil_domo", "Fóssil Domo", "Kabuto", "domo", "b89060"),
    ("old_amber_fossil", "ambar_antigo", "Âmbar Antigo", "Aerodactyl", "ambar", "f0a020"),
    ("root_fossil", "fossil_raiz", "Fóssil Raiz", "Lileep", "raiz", "c8b078"),
    ("claw_fossil", "fossil_garra", "Fóssil Garra", "Anorith", "garra", "b8a888"),
    ("skull_fossil", "fossil_cranio", "Fóssil Crânio", "Cranidos", "cranio", "a8a8b0"),
    ("armor_fossil", "fossil_armadura", "Fóssil Armadura", "Shieldon", "armadura", "a0a098"),
    ("cover_fossil", "fossil_casco", "Fóssil Casco", "Tirtouga", "casco", "88a8b8"),
    ("plume_fossil", "fossil_pluma", "Fóssil Pluma", "Archen", "pluma", "c8b898"),
    ("jaw_fossil", "fossil_mandibula", "Fóssil Mandíbula", "Tyrunt", "mandibula", "b88868"),
    ("sail_fossil", "fossil_vela", "Fóssil Vela", "Amaura", "vela", "98b8c8"),
    ("fossilized_bird", "ave_fossilizada", "Ave Fossilizada", "Dracozolt e Arctozolt", "ave", "c8b890"),
    ("fossilized_fish", "peixe_fossilizado", "Peixe Fossilizado", "Arctovish e Dracovish", "peixe", "a8b8c0"),
    ("fossilized_drake", "draco_fossilizado", "Dragão Fossilizado", "Dracovish e Dracozolt", "draco", "b8a080"),
    ("fossilized_dino", "dino_fossilizado", "Dino Fossilizado", "Arctovish e Arctozolt", "dino", "b0b8c0"),
]:
    novo(cid, iid, nome, "Coleção", f"Fóssil antigo; no Cobblemon a máquina de restauração revive {pk}.",
         rar="raro", nivel=5, origem="bau", icone=ic("fossil", cor, v=v))

# --- coleção ------------------------------------------------------------------------
for cid, iid, nome, v in [("bygone_sherd", "caco_passado", "Caco do Passado", "arco"), ("capture_sherd", "caco_captura", "Caco da Captura", "bola"),
                          ("dome_sherd", "caco_domo", "Caco do Domo", "domo"), ("helix_sherd", "caco_helice", "Caco da Hélice", "helice"),
                          ("nostalgic_sherd", "caco_nostalgico", "Caco Nostálgico", "olho"), ("suspicious_sherd", "caco_suspeito", "Caco Suspeito", "interrogacao")]:
    novo(cid, iid, nome, "Coleção", "Pedaço de cerâmica antiga com um desenho gravado, achado em ruínas. Peça de coleção.",
         rar="incomum", nivel=3, origem="bau", icone=ic("caco", "b8603a", "6a3420", v=v))
novo("relic_coin", "moeda_reliquia", "Moeda Relíquia", "Coleção", "Moeda antiga achada em ruínas; no Cobblemon é trocada com comerciantes. Peça de coleção.",
     rar="incomum", nivel=2, origem="bau", icone=ic("moeda", "e8b030", "a87612"))

# --- comida ------------------------------------------------------------------------------
COMIDAS = [  # cid, id, nome, fome, cura status?, ícone v, cores, preço, desc
    ("big_malasada", "malassada_grande", "Malassada Grande", 7, True, "rosquinha", ["d8903a", "f8e0a0"], 60, "Bolinho frito de Alola"),
    ("casteliacone", "sorvete_castelia", "Sorvete de Castelia", 5, True, "sorvete", ["f8f0e0", "d8a050"], 50, "Sorvete de casquinha famoso de Castelia"),
    ("lava_cookie", "biscoito_lava", "Biscoito de Lava", 2, True, "biscoito", ["c8502a", "f0a050"], 30, "Biscoito picante feito perto de vulcões"),
    ("jubilife_muffin", "muffin_jubilife", "Muffin de Jubilife", 8, True, "muffin", ["c87a3a", "f0d8a0"], 70, "Muffin tradicional de Jubilife"),
    ("lumiose_galette", "galette_lumiose", "Galette de Lumiose", 4, True, "galette", ["e0b060", "f8e8c0"], 50, "Panqueca crocante de Lumiose"),
    ("old_gateau", "bolo_antigo", "Bolo Antigo", 9, True, "bolo", ["6a3a2a", "f0e0c0"], 80, "Bolo de receita secreta muito antiga"),
    ("pewter_crunchies", "crocantes_pewter", "Crocantes de Pewter", 7, True, "tigela", ["c8a060", "8a5a3a"], 60, "Petisco crocante de Pewter"),
    ("rage_candy_bar", "barra_furia", "Barra Doce da Fúria", 8, True, "barra", ["8a3a2a", "f0c060"], 70, "Barra de doce forte e famosa"),
    ("shalour_sable", "biscoito_shalour", "Biscoito de Shalour", 4, True, "biscoito", ["e8c070", "fff0c0"], 50, "Biscoito amanteigado de Shalour"),
    ("smoked_tail_curry", "curry_cauda", "Curry de Cauda Defumada", 10, True, "curry", ["c8802a", "f8f0e0"], 90, "Curry caprichado com cauda defumada"),
    ("open_faced_sandwich", "sanduiche_aberto", "Sanduíche Aberto", 13, True, "sanduiche", ["e0b060", "5ab83a"], 110, "Sanduíche enorme e recheado"),
    ("candied_apple", "maca_caramelada", "Maçã Caramelada", 6, False, "maca", ["d8202e", "f0c060"], 40, "Maçã coberta de calda"),
    ("candied_berry", "frutas_cristalizadas", "Frutas Cristalizadas", 5, False, "espeto", ["f04a7a", "4a7ae8"], 35, "Espetinho de frutas açucaradas"),
    ("potato_mochi", "mochi_batata", "Mochi de Batata", 4, False, "mochi_comida", ["e8d0a0", "c8a060"], 25, "Bolinho de batata grudento"),
    ("jelly_doughnut", "rosquinha_geleia", "Rosquinha de Geleia", 4, False, "rosquinha", ["e8a060", "d8283a"], 30, "Rosquinha recheada de geleia de fruta"),
    ("ponigiri", "bolinho_arroz", "Bolinho de Arroz Poké", 4, False, "onigiri", ["f8f8f0", "2a3a2a"], 25, "Bolinho de arroz com alga"),
    ("sweet_heart", "coracao_doce", "Coração Doce", 2, False, "coracao_chocolate", ["6a3420", "f07ab4"], 30, "Chocolate em forma de coração"),
    ("cream_puff", "carolina_creme", "Carolina de Creme", 3, False, "carolina", ["e8b060", "fff8e8"], 30, "Bomba recheada de creme"),
    ("leek_and_potato_stew", "ensopado_alho_poro", "Ensopado de Alho-Poró e Batata", 8, False, "tigela", ["e8e0b0", "5ab83a"], None, "Ensopado quentinho de alho-poró e batata"),
    ("roasted_leek", "alho_poro_assado", "Alho-Poró Assado", 4, False, "alho_poro", ["c8a050", "4a8a3a"], None, "Alho-poró tostado na fogueira"),
    ("vivichoke_dip", "pasta_vivichoque", "Pasta de Vivichoque", 10, False, "tigela", ["8ac87a", "f0e8d0"], None, "Pasta cremosa de vivichoque"),
]
for cid, iid, nome, fome, status, v, cores, preco, desc in COMIDAS:
    efeito = {"eh_comida": True, "restaura_fome": fome}
    texto = f"{desc}: recupera {fome} de fome."
    if status:
        efeito["cura_status"] = "todos"
        texto += " Dado a um Pokémon, cura qualquer status."
    novo(cid, iid, nome, "Comida", texto, nivel=1 if preco else 3, origem="loja" if preco else "bau", preco=preco,
         impl=True, efeito=efeito, icone=ic("comida", *cores, v=v), stack=16)
novo("sinister_tea", "cha_sinistro", "Chá Sinistro", "Comida",
     "Chá misterioso: recupera 2 de fome. No Cobblemon guarda efeitos de poção que passam a quem bebe.",
     rar="incomum", nivel=4, origem="bau", efeito={"eh_comida": True, "restaura_fome": 2},
     icone=ic("xicara", "8a6a3a", "c8b8a0", v="cha"), stack=16)

# --- evolução --------------------------------------------------------------------------
## Ligado = algum Pokémon do catálogo evolui com o item (pedra/troca). Rodar este script de
## novo depois de gerar_catalogo.py (que lê itens_cobblemon.json via especies.py).
def _itens_usados_no_catalogo() -> set:
    import glob as _glob
    usados = set()
    for arq in _glob.glob(str(Path(__file__).resolve().parents[2] / "data/pokemon/especies_g*.json")):
        for e in json.loads(Path(arq).read_text()).values():
            usados.update(str(ev.get("valor", "")) for ev in e.get("evolucoes", []))
    return usados


USADOS_NO_CATALOGO = _itens_usados_no_catalogo()
EVOLUCAO = [
    ("water_stone", "pedra_agua", "Pedra da Água", "pedra_evo", ["3a86ff", "b0d8ff"], "agua", "Pedra de evolução de alguns Pokémon de Água (como Poliwhirl, Shellder e Eevee)."),
    ("leaf_stone", "pedra_folha", "Pedra da Folha", "pedra_evo", ["4caf50", "c0f0a0"], "folha", "Pedra de evolução de alguns Pokémon de Planta (como Gloom, Weepinbell e Exeggcute)."),
    ("sun_stone", "pedra_sol", "Pedra do Sol", "pedra_evo", ["f2861e", "ffd870"], "sol", "Pedra de evolução de Pokémon ligados ao sol (como Gloom, Sunkern e Cottonee)."),
    ("auspicious_armor", "armadura_auspiciosa", "Armadura Auspiciosa", "armadura", ["e8c040", "c83a3a"], "", "Armadura que evolui Charcadet em Armarouge."),
    ("black_augurite", "augurita_negra", "Augurita Negra", "rocha", ["3a3440", "7a7088"], "cristal", "Pedra negra que evolui Scyther em Kleavor."),
    ("chipped_pot", "bule_lascado", "Bule Lascado", "bule", ["c8b8e0", "8a6ab0"], "lascado", "Bule autêntico que evolui o Sinistea antigo em Polteageist."),
    ("cracked_pot", "bule_rachado", "Bule Rachado", "bule", ["c8b8e0", "8a6ab0"], "rachado", "Bule falsificado que evolui o Sinistea falso em Polteageist."),
    ("deep_sea_scale", "escama_abissal", "Escama Abissal", "concha", ["f07ab4", "ffd0e8"], "escama", "Escama do fundo do mar que evolui Clamperl em Gorebyss (por troca)."),
    ("deep_sea_tooth", "dente_abissal", "Dente Abissal", "presa", ["e0e0f0", "8a8ab0"], "", "Dente do fundo do mar que evolui Clamperl em Huntail (por troca)."),
    ("dubious_disc", "disco_duvidoso", "Disco Duvidoso", "disco", ["f07ab4", "6a8ae8"], "", "Disco estranho que evolui Porygon2 em Porygon-Z (por troca)."),
    ("galarica_cuff", "bracelete_galarica", "Bracelete Galarica", "pulseira", ["b07a3a", "f0c060"], "", "Bracelete de galhos que evolui o Slowpoke de Galar em Slowbro."),
    ("galarica_wreath", "coroa_galarica", "Coroa Galarica", "coroa", ["b07a3a", "f0c060"], "galhos", "Coroa de galhos que evolui o Slowpoke de Galar em Slowking."),
    ("kings_rock", "pedra_rei", "Pedra do Rei", "coroa", ["f2c12e", "d8283a"], "", "Coroa que evolui Poliwhirl e Slowpoke (por troca)."),
    ("link_cable", "cabo_conexao", "Cabo de Conexão", "cabo", ["3a3a46", "f2c12e"], "", "Cabo que faz evoluir quem evolui por troca, sem precisar trocar."),
    ("magmarizer", "magmatizador", "Magmatizador", "aparelho", ["d8402a", "f2c12e"], "fogo", "Aparelho que evolui Magmar em Magmortar (por troca)."),
    ("masterpiece_teacup", "xicara_obra_prima", "Xícara Obra-Prima", "xicara", ["5aa86a", "f2c12e"], "fina", "Xícara rara que evolui o Poltchageist artesanal em Sinistcha."),
    ("unremarkable_teacup", "xicara_comum", "Xícara Comum", "xicara", ["5aa86a", "d8d0c0"], "fina", "Xícara simples que evolui o Poltchageist falso em Sinistcha."),
    ("metal_alloy", "liga_metalica", "Liga Metálica", "lingote", ["8a96a8", "c8d0e0"], "", "Metal composto que evolui Duraludon em Archaludon."),
    ("oval_stone", "pedra_oval", "Pedra Oval", "rocha", ["f0ecd8", "c8c0a8"], "oval", "Pedra lisa que evolui Happiny em Chansey (segurada, de dia)."),
    ("peat_block", "bloco_turfa", "Bloco de Turfa", "rocha", ["6a4a2a", "4a3a1a"], "turfa", "Bloco de turfa que evolui Ursaring em Ursaluna (lua cheia)."),
    ("razor_fang", "presa_afiada", "Presa Afiada", "presa", ["f0f0f8", "a0a0b8"], "", "Presa que evolui Gligar em Gliscor (segurada, à noite)."),
    ("reaper_cloth", "pano_ceifador", "Pano Ceifador", "capa", ["3a3a50", "a0a0c0"], "pano", "Pano sombrio que evolui Dusclops em Dusknoir (por troca)."),
    ("sachet", "sache", "Sachê", "saquinho", ["f07ab4", "f2d84a"], "", "Saquinho perfumado que evolui Spritzee em Aromatisse (por troca)."),
    ("scroll_of_darkness", "pergaminho_trevas", "Pergaminho das Trevas", "pergaminho", ["e8d8b0", "3a2a3a"], "", "Pergaminho que evolui Kubfu em Urshifu (Golpe Único)."),
    ("scroll_of_waters", "pergaminho_aguas", "Pergaminho das Águas", "pergaminho", ["e8d8b0", "3a6ee8"], "", "Pergaminho que evolui Kubfu em Urshifu (Golpes Rápidos)."),
    ("shell_helmet", "elmo_concha", "Elmo de Concha", "capacete", ["c8c8d8", "6a8ab0"], "concha", "Concha que evolui Karrablast em Escavalier."),
    ("sweet_apple", "maca_doce", "Maçã Doce", "maca_evo", ["e0402a", "f2c12e"], "doce", "Maçã que evolui Applin em Appletun."),
    ("tart_apple", "maca_azeda", "Maçã Azeda", "maca_evo", ["5ab83a", "f2c12e"], "azeda", "Maçã que evolui Applin em Flapple."),
    ("syrupy_apple", "maca_xaroposa", "Maçã Xaroposa", "maca_evo", ["d8283a", "f0a030"], "xarope", "Maçã que evolui Applin em Dipplin."),
    ("whipped_dream", "sonho_chantili", "Sonho Chantili", "creme", ["fff4f8", "f07ab4"], "", "Creme doce que evolui Swirlix em Slurpuff (por troca)."),
]
SEGURA_EVOLUCAO = {"pedra_rei": "recuo10", "presa_afiada": "recuo10"}
for cid, iid, nome, forma, cores, v, desc in EVOLUCAO:
    ligada = iid in USADOS_NO_CATALOGO
    texto = desc if ligada else desc + " Ainda não está ligado a nenhuma evolução do jogo."
    efeito = {"eh_evolutivo": True}
    if iid in SEGURA_EVOLUCAO:
        efeito["efeito_segurado"] = SEGURA_EVOLUCAO[iid]
        texto += " Segurado em batalha: 10% de chance de fazer o alvo recuar."
    novo(cid, iid, nome, "Evolução", texto, rar="raro",
         nivel=2 if forma == "pedra_evo" else 8, origem="loja" if forma == "pedra_evo" else "recompensa",
         preco=400 if forma == "pedra_evo" else None, impl=ligada or iid in SEGURA_EVOLUCAO, efeito=efeito,
         icone=ic(forma, *cores, v=v), stack=16)
for cid, iid, nome, v, cores in [
    ("strawberry_sweet", "doce_morango", "Doce de Morango", "morango", ["e0303a", "fff4f8"]),
    ("love_sweet", "doce_amor", "Doce do Amor", "amor", ["f07ab4", "fff4f8"]),
    ("berry_sweet", "doce_fruta", "Doce de Fruta", "fruta", ["4a6ae8", "fff4f8"]),
    ("clover_sweet", "doce_trevo", "Doce de Trevo", "trevo", ["4caf50", "fff4f8"]),
    ("flower_sweet", "doce_flor", "Doce de Flor", "flor", ["f2c12e", "fff4f8"]),
    ("star_sweet", "doce_estrela", "Doce de Estrela", "estrela", ["f2d02e", "fff4f8"]),
    ("ribbon_sweet", "doce_laco", "Doce de Laço", "laco", ["e0483c", "fff4f8"]),
]:
    novo(cid, iid, nome, "Evolução", "Enfeite doce que, com Milcery, define a cobertura do Alcremie ao evoluir.",
         rar="raro", nivel=8, origem="recompensa", efeito={"eh_evolutivo": True},
         icone=ic("doce_alcremie", *cores, v=v), stack=16)

# --- itens segurados ---------------------------------------------------------------------
SEGURADOS = [  # cid, id, nome, forma, cores, v, efeito (texto do Cobblemon)
    ("ability_shield", "escudo_habilidade", "Escudo de Habilidade", "escudo", ["e0c040", "3a6ee8"], "", "impede que a habilidade do dono seja trocada ou anulada"),
    ("absorb_bulb", "bulbo_absorvente", "Bulbo Absorvente", "bulbo", ["4a8ae8", "a0e0ff"], "", "sobe o Ataque Especial ao levar um golpe de Água"),
    ("air_balloon", "balao", "Balão", "balao", ["e0303a", "ffa0a0"], "", "deixa o dono imune a golpes Terrestres até levar outro golpe"),
    ("assault_vest", "colete_assalto", "Colete de Assalto", "colete", ["4a5a3a", "8a9a6a"], "", "sobe a Defesa Especial, mas impede golpes de status"),
    ("binding_band", "faixa_constritora", "Faixa Constritora", "faixa", ["c83a3a", "f2c12e"], "nó", "aumenta o dano dos golpes que prendem o alvo"),
    ("black_belt", "faixa_preta", "Faixa Preta", "cinto", ["2a2a30", "6a6a74"], "faixa", "fortalece os golpes do tipo Lutador"),
    ("black_glasses", "oculos_escuros", "Óculos Escuros", "oculos", ["1e1e24", "5a5a6a"], "escuros", "fortalece os golpes do tipo Sombrio"),
    ("black_sludge", "lodo_negro", "Lodo Negro", "gosma", ["3a2a4a", "8a5ab0"], "", "cura Pokémon Venenosos aos poucos e fere os outros"),
    ("blunder_policy", "apolice_erro", "Apólice de Erro", "papel", ["f0f0e0", "e0483c"], "x", "sobe muito a Velocidade quando o dono erra um golpe"),
    ("bright_powder", "po_brilhante", "Pó Brilhante", "po", ["f8f0a0", "a0a0c0"], "brilho", "reduz a precisão dos golpes inimigos"),
    ("cell_battery", "pilha", "Pilha", "bateria", ["f2c12e", "3a3a46"], "", "sobe o Ataque ao levar um golpe Elétrico"),
    ("charcoal_stick", "bastao_carvao", "Bastão de Carvão", "carvao", ["2a2630", "f05a2a"], "", "fortalece os golpes do tipo Fogo"),
    ("choice_band", "faixa_escolha", "Faixa da Escolha", "faixa", ["f2861e", "fff0c0"], "", "sobe o Ataque, mas prende o dono a um golpe só"),
    ("choice_scarf", "cachecol_escolha", "Cachecol da Escolha", "cachecol", ["3a86ff", "b0d8ff"], "", "sobe a Velocidade, mas prende o dono a um golpe só"),
    ("choice_specs", "oculos_escolha", "Óculos da Escolha", "oculos", ["3a86ff", "e8f6ff"], "redondos", "sobe o Ataque Especial, mas prende o dono a um golpe só"),
    ("cleanse_tag", "etiqueta_purificadora", "Etiqueta Purificadora", "etiqueta", ["f8f8f0", "3aa8a8"], "", "afasta Pokémon selvagens (sem efeito em batalha)"),
    ("clear_amulet", "amuleto_claro", "Amuleto Claro", "pingente", ["b8f0ff", "e0c040"], "cristal", "impede que os atributos do dono sejam reduzidos"),
    ("covert_cloak", "capa_furtiva", "Capa Furtiva", "capa", ["5a6a8a", "a0b0c8"], "capuz", "protege dos efeitos extras dos golpes inimigos"),
    ("damp_rock", "rocha_umida", "Rocha Úmida", "rocha", ["4a7ab8", "a0d0ff"], "gotas", "faz a chuva durar 8 turnos"),
    ("destiny_knot", "no_destino", "Nó do Destino", "fita", ["e0303a", "ff9aa0"], "nó", "passa a paixão de volta para quem apaixonou o dono"),
    ("dragon_fang", "presa_dragao", "Presa de Dragão", "presa", ["f0f0e0", "7038f8"], "dragao", "fortalece os golpes do tipo Dragão"),
    ("eject_button", "botao_ejetor", "Botão Ejetor", "botao", ["e0303a", "f4f4f4"], "", "tira o dono de campo ao levar um golpe"),
    ("eject_pack", "mochila_ejetora", "Mochila Ejetora", "mochila", ["f2861e", "3a3a46"], "", "tira o dono de campo quando um atributo cai"),
    ("everstone", "pedra_eterna", "Pedra Eterna", "rocha", ["c8c8d0", "f0f0f8"], "faixa", "impede o dono de evoluir"),
    ("eviolite", "evolita", "Evolita", "cristal", ["c070f0", "f0d0ff"], "", "sobe as defesas de quem ainda pode evoluir"),
    ("exp_share", "compartilhador_xp", "Compartilhador de Experiência", "aparelho", ["3a86ff", "f2c12e"], "xp", "divide a experiência com quem não lutou"),
    ("expert_belt", "cinto_especialista", "Cinto do Especialista", "cinto", ["3a3a46", "f2c12e"], "fivela", "fortalece golpes super efetivos"),
    ("fairy_feather", "pena_fada", "Pena de Fada", "pena", ["ee99ac", "fff0f6"], "fada", "fortalece os golpes do tipo Fada"),
    ("flame_orb", "orbe_chama", "Orbe da Chama", "orbe", ["f05a2a", "ffd04a"], "chama", "queima o próprio dono"),
    ("float_stone", "pedra_flutuante", "Pedra Flutuante", "rocha", ["d8d0c0", "a89880"], "furos", "deixa o dono com metade do peso"),
    ("focus_band", "faixa_foco", "Faixa do Foco", "faixa", ["e0303a", "f4f4f4"], "", "às vezes deixa o dono de pé com 1 de vida"),
    ("focus_sash", "echarpe_foco", "Echarpe do Foco", "cachecol", ["f07ab4", "fff0f6"], "faixa", "com a vida cheia, garante sobreviver a um golpe"),
    ("grip_claw", "garra_aperto", "Garra de Aperto", "garra", ["8a96a8", "e0e8f0"], "aperto", "faz os golpes que prendem durarem mais"),
    ("hard_stone", "pedra_dura", "Pedra Dura", "rocha", ["8a7a5a", "c8b890"], "dura", "fortalece os golpes do tipo Pedra"),
    ("heat_rock", "rocha_quente", "Rocha Quente", "rocha", ["c83a1a", "ffa040"], "brasa", "faz o sol forte durar 8 turnos"),
    ("heavy_duty_boots", "botas_reforcadas", "Botas Reforçadas", "bota", ["6a4a2a", "c8a060"], "", "protege das armadilhas espalhadas no campo"),
    ("icy_rock", "rocha_gelada", "Rocha Gelada", "rocha", ["8ad8f0", "f0ffff"], "gelo", "faz a neve durar 8 turnos"),
    ("iron_ball", "esfera_ferro", "Esfera de Ferro", "orbe", ["5a6070", "a0a8b8"], "ferro", "deixa o dono lento e preso ao chão"),
    ("lagging_tail", "cauda_lenta", "Cauda Lenta", "cauda", ["f07ab4", "fff0f6"], "", "faz o dono agir por último"),
    ("leftovers", "sobras", "Sobras", "sobras", ["d8202e", "f8f0d0"], "", "recupera um pouco de vida do dono a cada turno"),
    ("life_orb", "orbe_vida", "Orbe da Vida", "orbe", ["a02a8a", "f080e0"], "vida", "fortalece os golpes, mas o dono perde vida a cada ataque"),
    ("light_ball", "esfera_luz", "Esfera de Luz", "orbe", ["f8e04a", "fffbd0"], "luz", "dobra o Ataque e o Ataque Especial de Pikachu"),
    ("light_clay", "argila_luz", "Argila Luminosa", "argila", ["d8c890", "fff8d0"], "", "faz Tela de Luz e Refletir durarem mais"),
    ("loaded_dice", "dado_viciado", "Dado Viciado", "dado", ["f4f4f4", "e0303a"], "", "faz golpes de vários acertos baterem mais vezes"),
    ("lucky_egg", "ovo_sorte", "Ovo da Sorte", "ovo", ["f8f4e8", "e0303a"], "", "aumenta a experiência que o dono ganha"),
    ("luminous_moss", "musgo_luminoso", "Musgo Luminoso", "musgo", ["5ad88a", "d0ffd8"], "", "sobe a Defesa Especial ao levar um golpe de Água"),
    ("magnet", "ima", "Ímã", "ima", ["e0303a", "c8d0e0"], "", "fortalece os golpes do tipo Elétrico"),
    ("medicinal_leek", "alho_poro_medicinal", "Alho-Poró Medicinal", "alho_poro", ["f0f0e0", "4a8a3a"], "", "aumenta muito a chance de crítico de Farfetch'd e Sirfetch'd"),
    ("mental_herb", "erva_mental", "Erva Mental", "erva", ["f07ab4", "4aa84a"], "", "livra o dono de efeitos que travam golpes (uma vez)"),
    ("metal_powder", "po_metalico", "Pó Metálico", "po", ["b8b8c8", "6a6a7a"], "metal", "sobe as defesas de Ditto"),
    ("metronome", "metronomo", "Metrônomo", "metronomo", ["c8a060", "3a3a46"], "", "fortalece golpes repetidos em seguida"),
    ("miracle_seed", "semente_milagrosa", "Semente Milagrosa", "semente", ["5ab83a", "d0ff9a"], "broto", "fortalece os golpes do tipo Planta"),
    ("mirror_herb", "erva_espelho", "Erva Espelho", "erva", ["c8d0e0", "4aa84a"], "espelho", "copia os aumentos de atributo do inimigo (uma vez)"),
    ("muscle_band", "faixa_muscular", "Faixa Muscular", "faixa", ["f2c12e", "8a6a1a"], "", "fortalece os golpes físicos"),
    ("mystic_water", "agua_mistica", "Água Mística", "pingente", ["3a86ff", "b0d8ff"], "gota", "fortalece os golpes do tipo Água"),
    ("never_melt_ice", "gelo_eterno", "Gelo Eterno", "cristal", ["8ad8f0", "f0ffff"], "gelo", "fortalece os golpes do tipo Gelo"),
    ("poison_barb", "farpa_venenosa", "Farpa Venenosa", "espinho", ["a040a0", "e0a0e0"], "", "fortalece os golpes do tipo Venenoso"),
    ("power_anklet", "tornozeleira_poder", "Tornozeleira do Poder", "peso", ["4fd06a", "3a3a46"], "anel", "dá treino extra de Velocidade, mas deixa o dono lento"),
    ("power_band", "faixa_poder", "Faixa do Poder", "peso", ["f07ab4", "3a3a46"], "faixa", "dá treino extra de Defesa Especial, mas deixa o dono lento"),
    ("power_belt", "cinto_poder", "Cinto do Poder", "peso", ["3f6fe0", "3a3a46"], "cinto", "dá treino extra de Defesa, mas deixa o dono lento"),
    ("power_bracer", "bracadeira_poder", "Braçadeira do Poder", "peso", ["e0483c", "3a3a46"], "bracadeira", "dá treino extra de Ataque, mas deixa o dono lento"),
    ("power_herb", "erva_poder", "Erva do Poder", "erva", ["f2c12e", "4aa84a"], "poder", "faz um golpe de carregar sair na hora (uma vez)"),
    ("power_lens", "lente_poder", "Lente do Poder", "peso", ["35c8d8", "3a3a46"], "lente", "dá treino extra de Ataque Especial, mas deixa o dono lento"),
    ("power_weight", "peso_poder", "Peso do Poder", "peso", ["5fbf4a", "3a3a46"], "haltere", "dá treino extra de Vida, mas deixa o dono lento"),
    ("protective_pads", "protetores_acolchoados", "Protetores Acolchoados", "luva", ["e8e0c8", "8a6a3a"], "almofada", "protege dos efeitos de contato do alvo"),
    ("punching_glove", "luva_soco", "Luva de Soco", "luva", ["e0303a", "f4f4f4"], "boxe", "fortalece socos e evita o contato com o alvo"),
    ("quick_claw", "garra_rapida", "Garra Rápida", "garra", ["f2c12e", "fff4b0"], "", "às vezes deixa o dono agir primeiro"),
    ("quick_powder", "po_rapido", "Pó Rápido", "po", ["f2c12e", "6a6a7a"], "raio", "dobra a Velocidade de Ditto"),
    ("red_card", "cartao_vermelho", "Cartão Vermelho", "etiqueta", ["e0303a", "f4f4f4"], "cartao", "expulsa de campo quem acertar o dono"),
    ("ring_target", "alvo", "Alvo", "alvo", ["e0303a", "f4f4f4"], "", "tira as imunidades de tipo do dono"),
    ("rocky_helmet", "capacete_rochoso", "Capacete Rochoso", "capacete", ["8a7a5a", "c8b890"], "pedras", "fere quem tocar no dono"),
    ("room_service", "servico_quarto", "Serviço de Quarto", "etiqueta", ["c8a040", "f4f4f4"], "bandeja", "baixa a Velocidade do dono no Espaço Distorcido"),
    ("safety_goggles", "oculos_protecao", "Óculos de Proteção", "oculos", ["3aa84a", "d0f0ff"], "protecao", "protege de pós, esporos e do clima"),
    ("scope_lens", "lente_mira", "Lente de Mira", "lente", ["e0303a", "b0e0ff"], "mira", "aumenta a chance de acerto crítico"),
    ("sharp_beak", "bico_afiado", "Bico Afiado", "bico", ["f2b030", "fff0b0"], "", "fortalece os golpes do tipo Voador"),
    ("shed_shell", "casca_muda", "Casca de Muda", "concha", ["e8e0b0", "fffbe0"], "casca", "deixa o dono sair de campo sempre"),
    ("shell_bell", "sino_concha", "Sino de Concha", "sino", ["f07ab4", "fff0f6"], "concha", "recupera vida conforme o dano causado"),
    ("silk_scarf", "lenco_seda", "Lenço de Seda", "cachecol", ["f4f4f4", "c8c8d0"], "seda", "fortalece os golpes do tipo Normal"),
    ("silver_powder", "po_prateado", "Pó Prateado", "po", ["d8d8e8", "8a8a9a"], "prata", "fortalece os golpes do tipo Inseto"),
    ("smoke_ball", "esfera_fumaca", "Esfera de Fumaça", "orbe", ["6a6a74", "c8c8d0"], "fumaca", "garante a fuga de batalhas selvagens"),
    ("smooth_rock", "rocha_lisa", "Rocha Lisa", "rocha", ["d8b878", "f8e8c0"], "lisa", "faz a tempestade de areia durar 8 turnos"),
    ("soft_sand", "areia_macia", "Areia Macia", "po", ["e0c068", "8a6a3a"], "areia", "fortalece os golpes do tipo Terrestre"),
    ("soothe_bell", "sino_calmante", "Sino Calmante", "sino", ["c8d0e0", "f2c12e"], "", "faz o dono ganhar amizade mais rápido"),
    ("spell_tag", "etiqueta_feitico", "Etiqueta de Feitiço", "etiqueta", ["f0e8d0", "705898"], "feitico", "fortalece os golpes do tipo Fantasma"),
    ("sticky_barb", "farpa_grudenta", "Farpa Grudenta", "espinho", ["5a8a3a", "c0e0a0"], "grudenta", "fere o dono a cada turno e gruda em quem encostar"),
    ("terrain_extender", "extensor_terreno", "Extensor de Terreno", "aparelho", ["8a6ae8", "f2c12e"], "terreno", "faz os terrenos durarem mais"),
    ("throat_spray", "spray_garganta", "Spray de Garganta", "spray", ["4ac8f0", "f4f4f4"], "garganta", "sobe o Ataque Especial depois de um golpe de som"),
    ("toxic_orb", "orbe_toxico", "Orbe Tóxico", "orbe", ["7a3aa0", "d080f0"], "toxico", "envenena gravemente o próprio dono"),
    ("twisted_spoon", "colher_torta", "Colher Torta", "colher", ["c8d0e0", "f85888"], "", "fortalece os golpes do tipo Psíquico"),
    ("utility_umbrella", "guarda_chuva", "Guarda-Chuva", "guarda_chuva", ["e0303a", "f2c12e"], "", "protege o dono dos efeitos de chuva e sol"),
    ("weakness_policy", "apolice_fraqueza", "Apólice de Fraqueza", "papel", ["f0f0e0", "3a86ff"], "seta", "sobe muito os ataques ao levar golpe super efetivo"),
    ("white_herb", "erva_branca", "Erva Branca", "erva", ["f4f4f4", "4aa84a"], "branca", "desfaz as quedas de atributo do dono (uma vez)"),
    ("wide_lens", "lente_ampla", "Lente Ampla", "lente", ["3a86ff", "d0f0ff"], "ampla", "aumenta a precisão do dono"),
    ("wise_glasses", "oculos_sabios", "Óculos Sábios", "oculos", ["3a3a46", "d0f0ff"], "sabios", "fortalece os golpes especiais"),
    ("zoom_lens", "lente_zoom", "Lente de Zoom", "lente", ["f2c12e", "d0f0ff"], "zoom", "aumenta a precisão quando o dono age depois"),
    ("electric_seed", "semente_eletrica", "Semente Elétrica", "semente", ["f8d030", "fff8c0"], "raio", "sobe a Defesa no Terreno Elétrico"),
    ("grassy_seed", "semente_grama", "Semente de Grama", "semente", ["5ab83a", "d0ff9a"], "grama", "sobe a Defesa no Terreno de Grama"),
    ("misty_seed", "semente_nevoa", "Semente de Névoa", "semente", ["f07ab4", "ffe0f0"], "nevoa", "sobe a Defesa Especial no Terreno de Névoa"),
    ("psychic_seed", "semente_psiquica", "Semente Psíquica", "semente", ["a050d8", "f0c8ff"], "psiquica", "sobe a Defesa Especial no Terreno Psíquico"),
]
# Consolidação 08/nov/2026 (frente MOTOR): efeito em ItensSegurados
# (core/battle/itens_segurados.gd). Valor: chave do efeito, ou (chave, texto
# honesto quando o efeito do jogo difere do original). Ausente = sem sistema;
# o motivo vai em SEGURADO_SEM_SISTEMA (e no CSV da auditoria).
TIPO_SEGURADO = {"faixa_preta": "fighting", "oculos_escuros": "dark", "bastao_carvao": "fire", "presa_dragao": "dragon",
                 "pena_fada": "fairy", "pedra_dura": "rock", "ima": "electric", "semente_milagrosa": "grass",
                 "agua_mistica": "water", "gelo_eterno": "ice", "farpa_venenosa": "poison", "colher_torta": "psychic",
                 "bico_afiado": "flying", "lenco_seda": "normal", "po_prateado": "bug", "areia_macia": "ground",
                 "etiqueta_feitico": "ghost"}
SEGURADO_EFEITO = {iid: (f"tipo:{t}", f"golpes do tipo {TIPOS[t][1]} saem 20% mais fortes") for iid, t in TIPO_SEGURADO.items()}
SEGURADO_EFEITO.update({
    "bulbo_absorvente": ("absorve:water:spa", None), "balao": ("balao", None),
    "colete_assalto": ("colete_assalto", "Defesa Especial x1,5, mas não deixa usar golpe de status"),
    "lodo_negro": ("lodo_negro", "cura 1/16 da vida por turno de Pokémon Venenoso e fere os outros em 1/8"),
    "apolice_erro": ("apolice_erro", None), "po_brilhante": ("po_brilhante", "reduz em 10% a precisão dos golpes inimigos"),
    "pilha": ("absorve:electric:atk", None),
    "faixa_escolha": ("escolha:atk", "Ataque x1,5, mas prende o dono ao primeiro golpe usado"),
    "cachecol_escolha": ("escolha:spe", "Velocidade x1,5, mas prende o dono ao primeiro golpe usado"),
    "oculos_escolha": ("escolha:spa", "Ataque Especial x1,5, mas prende o dono ao primeiro golpe usado"),
    "amuleto_claro": ("amuleto_claro", "impede que o oponente reduza os atributos do dono"),
    "capa_furtiva": ("capa_furtiva", None), "rocha_umida": ("clima:chuva", None), "rocha_quente": ("clima:sol", None),
    "rocha_lisa": ("clima:areia", None), "rocha_gelada": ("clima:neve", None),
    "pedra_eterna": ("pedra_eterna", None), "evolita": ("evolita", "Defesa e Defesa Especial x1,5 de quem ainda pode evoluir"),
    "compartilhador_xp": ("compartilhador_xp", "fora de campo, ganha metade da experiência que o Pokémon em campo ganhar"),
    "cinto_especialista": ("super_efetivo", "golpes super efetivos saem 20% mais fortes"),
    "orbe_chama": ("status_proprio:queimado", None), "orbe_toxico": ("status_proprio:envenenado_grave", None),
    "faixa_foco": ("faixa_foco", "10% de chance de deixar o dono de pé com 1 de vida"),
    "echarpe_foco": ("echarpe_foco", None), "esfera_ferro": ("lento", "Velocidade pela metade e o dono fica preso ao chão (Terrestre o acerta)"),
    "cauda_lenta": ("cauda_lenta", None), "sobras": ("sobras", "recupera 1/16 da vida do dono a cada turno"),
    "orbe_vida": ("orbe_vida", "golpes 30% mais fortes, mas o dono perde 1/10 da vida a cada golpe que fere"),
    "esfera_luz": ("especie_stat:pikachu:atk,spa:2", None), "dado_viciado": ("dado_viciado", "golpes de vários acertos batem 4 ou 5 vezes"),
    "ovo_sorte": ("ovo_sorte", "o dono ganha 50% mais experiência"), "musgo_luminoso": ("absorve:water:spd", None),
    "alho_poro_medicinal": ("critico_especie:farfetchd,sirfetchd", None),
    "po_metalico": ("especie_stat:ditto:def:2", "dobra a Defesa de Ditto"),
    "metronomo": ("metronomo", "repetir o mesmo golpe o deixa 20% mais forte a cada vez (até o dobro)"),
    "faixa_muscular": ("fisico", "golpes físicos saem 10% mais fortes"), "oculos_sabios": ("especial", "golpes especiais saem 10% mais fortes"),
    "tornozeleira_poder": ("treino:spe", "Velocidade pela metade em batalha; cada vitória dá +8 de treino de Velocidade"),
    "faixa_poder": ("treino:spd", "Velocidade pela metade em batalha; cada vitória dá +8 de treino de Defesa Especial"),
    "cinto_poder": ("treino:def", "Velocidade pela metade em batalha; cada vitória dá +8 de treino de Defesa"),
    "bracadeira_poder": ("treino:atk", "Velocidade pela metade em batalha; cada vitória dá +8 de treino de Ataque"),
    "lente_poder": ("treino:spa", "Velocidade pela metade em batalha; cada vitória dá +8 de treino de Ataque Especial"),
    "peso_poder": ("treino:hp", "Velocidade pela metade em batalha; cada vitória dá +8 de treino de Vida"),
    "garra_rapida": ("garra_rapida", "20% de chance de deixar o dono agir primeiro"),
    "po_rapido": ("especie_stat:ditto:spe:2", None), "alvo": ("alvo", None),
    "capacete_rochoso": ("capacete_rochoso", "fere em 1/6 da vida quem acertar o dono com golpe físico"),
    "oculos_protecao": ("oculos_protecao", "protege o dono do dano da tempestade de areia"),
    "lente_mira": ("critico", None), "sino_concha": ("sino_concha", "recupera 1/8 do dano que o dono causa"),
    "esfera_fumaca": ("esfera_fumaca", None), "sino_calmante": ("sino_calmante", "dobra a amizade ganha ao subir de nível"),
    "farpa_grudenta": ("farpa_grudenta", "fere o dono em 1/8 da vida a cada turno"),
    "guarda_chuva": ("guarda_chuva", "sol e chuva não mudam o dano dos golpes do dono nem o que ele leva"),
    "apolice_fraqueza": ("apolice_fraqueza", None), "erva_branca": ("erva_branca", None),
    "lente_ampla": ("precisao", "aumenta em 10% a precisão do dono"), "lente_zoom": ("lente_zoom", "precisão +20% quando o dono age depois do alvo"),
})
SEGURADO_SEM_SISTEMA = {
    "escudo_habilidade": "habilidades não agem em batalha neste jogo",
    "faixa_constritora": "o motor não tem golpes que prendem o alvo",
    "garra_aperto": "o motor não tem golpes que prendem o alvo",
    "etiqueta_purificadora": "o jogo não tem sistema para afastar encontros selvagens",
    "no_destino": "o motor não tem paixão (atração) em batalha",
    "botao_ejetor": "o motor não tem troca forçada no meio do turno",
    "mochila_ejetora": "o motor não tem troca forçada no meio do turno",
    "cartao_vermelho": "o motor não tem troca forçada no meio do turno",
    "pedra_flutuante": "o motor não usa o peso dos Pokémon",
    "botas_reforcadas": "o motor não tem armadilhas espalhadas no campo",
    "argila_luz": "o motor não tem Tela de Luz nem Refletir",
    "erva_mental": "o motor não tem Provocação nem Encore",
    "erva_espelho": "copiar aumentos de atributo do oponente não existe no motor",
    "erva_poder": "o motor não tem golpes de carregar",
    "protetores_acolchoados": "o motor não marca golpes de contato",
    "luva_soco": "o motor não marca golpes de soco nem de contato",
    "servico_quarto": "o motor não tem Espaço Distorcido",
    "casca_muda": "trocar de Pokémon já é sempre livre neste jogo",
    "extensor_terreno": "o motor não tem terrenos",
    "semente_eletrica": "o motor não tem terrenos", "semente_grama": "o motor não tem terrenos",
    "semente_nevoa": "o motor não tem terrenos", "semente_psiquica": "o motor não tem terrenos",
    "spray_garganta": "o motor não marca golpes de som",
}
for cid, iid, nome, forma, cores, v, efeito_txt in SEGURADOS:
    if iid in SEGURADO_EFEITO:
        chave_ef, texto_go = SEGURADO_EFEITO[iid]
        novo(cid, iid, nome, "Itens Segurados", f"Item para o Pokémon segurar: {texto_go or efeito_txt}.",
             rar="raro", nivel=7, origem="recompensa", impl=True, efeito={"efeito_segurado": chave_ef},
             icone=ic(forma, *cores, v=v), stack=1)
    else:
        novo(cid, iid, nome, "Itens Segurados",
             f"Item para o Pokémon segurar: {efeito_txt}. Sem efeito no jogo: {SEGURADO_SEM_SISTEMA[iid]}.",
             rar="raro", nivel=7, origem="recompensa", icone=ic(forma, *cores, v=v), stack=1)


# ------------------------------------------------------------------ montagem


def lang_itens():
    if not LANG.exists():
        return None
    d = json.loads(LANG.read_text())
    return {k[len("item.cobblemon."):]: v for k, v in d.items() if k.startswith("item.cobblemon.") and k.count(".") == 2}


def catalogo(lang):
    bolas = json.loads((RAIZ / "data/pokemon/bolas.json").read_text())["bolas"]
    mapeados = dict(MAPEADOS)
    for b in bolas:
        mapeados[b["cobblemon_id"].split(":", 1)[1]] = b["id"]
    itens = []
    for cid, iid in sorted(mapeados.items()):
        itens.append({"cobblemon_id": cid, "id": iid, "nome_en": (lang or {}).get(cid, ""), "existente": True})
    for n in NOVOS:
        e = {"cobblemon_id": n["cobblemon_id"], "id": n["id"], "nome_en": (lang or {}).get(n["cobblemon_id"], ""), "existente": False}
        e.update({k: v for k, v in n.items() if k not in ("cobblemon_id", "id", "stack")})
        itens.append(e)
    itens.sort(key=lambda e: e["cobblemon_id"])
    excl = [{"cobblemon_id": c, "nome_en": (lang or {}).get(c, ""), "motivo": m} for c, m in sorted(EXCLUIDOS.items())]
    return {
        "_leia": ("Itens do Cobblemon (lang en_us.json 99e7233, 492 itens) no jogo: existente = mapeado para item que já havia; "
                  "os demais são novos (data/items). efeito_implementado=false: a descrição avisa. Ver tools/pokemon/gerar_itens.py."),
        "total_lang": 492,
        "itens": itens,
        "excluidos": excl,
    }


def _cor(h):
    return ", ".join(f"{int(h[i:i + 2], 16) / 255.0:.3f}" for i in (0, 2, 4))


def tres(n):
    linhas = [
        '[gd_resource type="Resource" script_class="ItemDef" load_steps=2 format=3]', "",
        '[ext_resource type="Script" path="res://core/inventory/item_def.gd" id="1"]', "",
        "[resource]", 'script = ExtResource("1")', f'id = "{n["id"]}"', f'nome = "{n["nome"]}"',
        f'stack_maximo = {n["stack"]}', f'cor = Color({_cor(n["icone"]["cores"][0])}, 1)', "bloco_id = 0",
        f'descricao = "{n["descricao"].replace(chr(34), chr(39))}"', f'raridade = "{n["raridade"]}"',
    ]
    for k, v in n["efeito"].items():
        if isinstance(v, bool):
            linhas.append(f"{k} = {'true' if v else 'false'}")
        elif isinstance(v, str):
            linhas.append(f'{k} = "{v}"')
        else:
            linhas.append(f"{k} = {v}")
    linhas += [
        f'categoria_fixa = "{n["categoria"]}"', f'nivel_liberacao = {n["nivel_liberacao"]}',
        f'valor_venda = {n["valor_venda"]}', f'origem_cobblemon = "cobblemon:{n["cobblemon_id"]}"',
        f'efeito_implementado = {"true" if n["efeito_implementado"] else "false"}',
    ]
    return "\n".join(linhas) + "\n"


INICIO = "## <gerado: tools/pokemon/gerar_itens.py>"
FIM = "## </gerado>"


def com_bloco(texto, bloco):
    if INICIO not in texto:
        raise SystemExit("marcadores do bloco gerado ausentes")
    a = texto.index(INICIO)
    b = texto.index(FIM, a)
    return texto[:a] + INICIO + "\n" + bloco + "\t" + texto[b:]


def main():
    verificar = "--verificar" in sys.argv
    lang = lang_itens()
    erros = []
    ids = [n["id"] for n in NOVOS]
    dup = {i for i in ids if ids.count(i) > 1}
    if dup:
        erros.append(f"ids duplicados: {sorted(dup)}")
    existentes = {p.stem for p in (RAIZ / "data/items").glob("*.tres")}
    gerados_antes = set()
    jp = RAIZ / "data/pokemon/itens_cobblemon.json"
    if jp.exists():
        gerados_antes = {e["id"] for e in json.loads(jp.read_text())["itens"] if not e.get("existente")}
    colide = sorted(i for i in ids if i in existentes and i not in gerados_antes)
    if colide:
        erros.append(f"ids novos colidem com itens existentes: {colide}")
    dados = catalogo(lang)
    if lang is not None:
        cobertos = {e["cobblemon_id"] for e in dados["itens"]} | set(EXCLUIDOS)
        faltam = sorted(set(lang) - cobertos)
        sobram = sorted(cobertos - set(lang))
        if faltam:
            erros.append(f"itens do lang sem destino: {faltam}")
        if sobram:
            erros.append(f"ids cobblemon inexistentes no lang: {sobram}")
        if len(lang) != dados["total_lang"]:
            erros.append(f"lang tem {len(lang)} itens, esperado {dados['total_lang']}")
    for e in dados["itens"]:
        if e["existente"] and e["id"] not in existentes:
            erros.append(f"mapeado para item inexistente: {e['cobblemon_id']} -> {e['id']}")
    if erros:
        print("\n".join(erros))
        sys.exit(1)

    saidas = {jp: json.dumps(dados, ensure_ascii=False, indent="\t") + "\n"}
    for n in NOVOS:
        saidas[RAIZ / f"data/items/{n['id']}.tres"] = tres(n)
    reg = RAIZ / "core/inventory/item_registry.gd"
    ico = RAIZ / "core/inventory/icones_itens.gd"
    saidas[reg] = com_bloco(reg.read_text(), "".join(
        f'\t"{i}": preload("res://data/items/{i}.tres"),\n' for i in ids))
    saidas[ico] = com_bloco(ico.read_text(), "".join(f'\t"{i}",\n' for i in ids))
    divergentes = [p for p, t in saidas.items() if not p.exists() or p.read_text() != t]
    impl = sum(1 for n in NOVOS if n["efeito_implementado"])
    resumo = (f"lang: {len(lang) if lang else '?'} | existentes mapeados: {sum(1 for e in dados['itens'] if e['existente'])} | "
              f"novos: {len(NOVOS)} (com efeito {impl}, sem efeito {len(NOVOS) - impl}) | excluídos: {len(EXCLUIDOS)}")
    if verificar:
        print(resumo, "| divergentes:", len(divergentes))
        for p in divergentes[:10]:
            print("  ", p.relative_to(RAIZ))
        sys.exit(1 if divergentes else 0)
    for p, t in saidas.items():
        p.write_text(t)
    print(resumo, "| arquivos escritos:", len(saidas))


if __name__ == "__main__":
    main()
