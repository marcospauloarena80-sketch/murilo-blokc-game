#!/usr/bin/env python3
"""Gera data/campanha/ginasio_<tipo>.json dos 16 ginásios da jornada (ADR-061).

Mesmo formato "salas" do Ginásio Pedra (PlantaGinasio), com a circulação do
Ginásio Normal (referência estrutural aprovada): praça -> fachada -> recepção
(loja, enfermeira, recepcionista) -> portão -> 1ª sala de desafio -> portão ->
2ª sala -> portão -> vestiário/antessala -> arena do líder (palco de batalha)
-> parede do fundo com o mural da insígnia. 41 x 70 blocos, pé-direito 9
(o do Normal), passagens de 5 (as do Normal). Sem "origem": o prédio fica no
fundo da zona do tipo, que depende da semente (Zonas.origem_ginasio).

Nomes de líder e treinadores vêm de data/campanha/ginasios.json (nada é
inventado aqui; líder sem nome confirmado vira "Líder do Ginásio <Tipo>").
Determinístico: rodar de novo produz os mesmos arquivos.
Uso (de game/): python3 tools/campanha/gerar_ginasios_jornada.py
"""
import json
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(AQUI, "..", ".."))

NOMES = {
    "water": "Água", "electric": "Elétrico", "fire": "Fogo", "grass": "Planta",
    "flying": "Voador", "ice": "Gelo", "bug": "Inseto", "ground": "Terrestre",
    "psychic": "Psíquico", "ghost": "Fantasma", "dragon": "Dragão", "dark": "Sombrio",
    "fairy": "Fada", "fighting": "Lutador", "poison": "Venenoso", "steel": "Metal",
}

LARGURA = 41
PROFUNDIDADE = 70
MEIO = (LARGURA - 1) // 2
PORTA = [MEIO - 2, MEIO + 2]

BASE = {"cerca": 30, "portao": 30}

# paleta: piso, parede, coluna, telhado, janela, jardim, sebe, flor, tocha, agua,
# campo, minerio, cristal, chao_caverna, mural_escuro, mural_claro, mural_prata,
# tronco, folhas, enfeite
P = {
    "water": [32, 31, 35, 14, 24, 1, 5, 17, 37, 16, 6, 43, 14, 6, 43, 35, 14, 4, 5, 43],
    "electric": [78, 33, 78, 33, 42, 1, 5, 17, 79, 16, 6, 79, 46, 78, 36, 79, 46, 78, 79, 79],
    "fire": [71, 33, 71, 45, 42, 6, 71, 44, 37, 72, 6, 72, 15, 71, 34, 72, 15, 38, 71, 72],
    "grass": [23, 38, 13, 24, 24, 1, 5, 44, 37, 16, 1, 5, 12, 2, 38, 5, 44, 13, 5, 5],
    "flying": [32, 35, 32, 24, 24, 1, 5, 17, 37, 16, 1, 84, 84, 32, 33, 35, 84, 4, 84, 84],
    "ice": [14, 73, 14, 73, 24, 73, 14, 17, 37, 14, 73, 14, 14, 73, 14, 35, 24, 38, 73, 14],
    "bug": [23, 38, 4, 5, 24, 1, 5, 18, 37, 16, 2, 15, 15, 2, 38, 15, 5, 4, 5, 15],
    "ground": [6, 76, 31, 76, 42, 6, 76, 15, 37, 6, 6, 15, 15, 6, 2, 76, 15, 4, 76, 76],
    "psychic": [77, 77, 35, 24, 24, 1, 5, 44, 37, 16, 1, 81, 81, 77, 81, 77, 80, 38, 5, 81],
    "ghost": [82, 33, 82, 33, 24, 74, 74, 18, 37, 16, 74, 81, 81, 82, 36, 81, 35, 38, 74, 82],
    "dragon": [33, 31, 81, 33, 42, 3, 81, 15, 37, 16, 6, 81, 12, 3, 81, 12, 34, 4, 5, 81],
    "dark": [38, 36, 33, 36, 42, 74, 74, 18, 37, 16, 74, 10, 81, 2, 36, 33, 81, 38, 74, 33],
    "fairy": [35, 32, 80, 24, 24, 1, 5, 44, 37, 16, 1, 80, 80, 32, 80, 35, 12, 4, 5, 80],
    "fighting": [83, 23, 38, 45, 24, 2, 5, 17, 37, 16, 83, 3, 34, 2, 34, 35, 36, 38, 5, 38],
    "poison": [33, 33, 75, 33, 24, 75, 74, 18, 37, 75, 75, 75, 81, 75, 75, 81, 35, 38, 74, 75],
    "steel": [78, 31, 78, 78, 24, 3, 78, 11, 37, 16, 3, 11, 12, 3, 36, 78, 35, 78, 78, 78],
}
CHAVES = ["piso", "parede", "coluna", "telhado", "janela", "jardim", "sebe", "flor", "tocha",
          "agua", "campo", "minerio", "cristal", "chao_caverna", "mural_escuro", "mural_claro",
          "mural_prata", "tronco", "folhas", "enfeite"]

# (sala 1, sala 2, nomes, pátio, fachada)
SALAS = {
    "water": (("lago", None, "Lagoa"), ("escalada", None, "Cascata"), "patio", "fachada"),
    "electric": (("salao_colunas", "maquinas", "Usina"), ("obstaculos", None, "Circuito"), "patio", "fachada"),
    "fire": (("caverna", None, "Câmara de Magma"), ("lago", None, "Ponte da Lava"), "patio_rochoso", "fachada_arco"),
    "grass": (("bosque", None, "Estufa"), ("escalada", None, "Copa das Árvores"), "patio", "fachada"),
    "flying": (("obstaculos", None, "Plataformas"), ("escalada", None, "Mirante dos Ventos"), "patio", "fachada"),
    "ice": (("lago", None, "Lago Congelado"), ("caverna", None, "Gruta de Gelo"), "patio", "fachada_arco"),
    "bug": (("bosque", None, "Bosque Coberto"), ("caverna", None, "Toca"), "patio", "fachada"),
    "ground": (("caverna", None, "Escavação"), ("escalada", None, "Barranco"), "patio_rochoso", "fachada_arco"),
    "psychic": (("salao_colunas", "colunas", "Salão das Colunas"), ("lago", None, "Espelho d'Água"), "patio", "fachada"),
    "ghost": (("salao_colunas", "colunas", "Galeria Sombria"), ("caverna", None, "Cripta"), "patio_rochoso", "fachada_arco"),
    "dragon": (("caverna", None, "Caverna de Cristal"), ("escalada", None, "Ninho"), "patio_rochoso", "fachada_arco"),
    "dark": (("bosque", None, "Mata Escura"), ("salao_colunas", "colunas", "Salão da Lua"), "patio", "fachada"),
    "fairy": (("bosque", None, "Jardim Encantado"), ("lago", None, "Fonte das Fadas"), "patio", "fachada"),
    "fighting": (("obstaculos", None, "Pista de Treino"), ("salao_colunas", "maquinas", "Dojo"), "patio", "fachada"),
    "poison": (("lago", None, "Brejo"), ("bosque", None, "Mata do Pântano"), "patio", "fachada"),
    "steel": (("salao_colunas", "maquinas", "Fundição"), ("escalada", None, "Torre de Aço"), "patio_rochoso", "fachada_arco"),
}

DESCRICAO = {
    "water": "Aqui se vence fluindo como a água.",
    "electric": "Aqui se vence com velocidade e energia.",
    "fire": "Aqui se vence com coragem e calor.",
    "grass": "Aqui se vence crescendo com paciência.",
    "flying": "Aqui se vence com leveza e equilíbrio.",
    "ice": "Aqui se vence com calma e firmeza no gelo.",
    "bug": "Aqui se vence com trabalho em equipe.",
    "ground": "Aqui se vence com os pés no chão.",
    "psychic": "Aqui se vence com concentração.",
    "ghost": "Aqui se vence sem ter medo do escuro.",
    "dragon": "Aqui se vence com força e respeito.",
    "dark": "Aqui se vence com esperteza.",
    "fairy": "Aqui se vence com alegria e amizade.",
    "fighting": "Aqui se vence com treino e disciplina.",
    "poison": "Aqui se vence com cuidado a cada passo.",
    "steel": "Aqui se vence com resistência.",
}

MURAL = {
    "water": ["..#..", ".#o#.", "#ooo#", "#oPo#", ".###."],
    "electric": ["...##", "..#o.", ".#oP#", "..#o.", ".#o..", "##..."],
    "fire": ["#.#.#", "#o#o#", "#oPo#", ".#P#.", "..#.."],
    "grass": ["...##", "..#o#", ".#oo#", "#oP#.", "#P#..", "#...."],
    "flying": ["#....", "##...", "#o#..", "#oo##", "#ooP#", ".####"],
    "ice": ["#.#.#", ".#o#.", "#oPo#", ".#o#.", "#.#.#"],
    "bug": ["#...#", ".#o#.", "#oPo#", "#oPo#", ".#o#."],
    "ground": ["..#..", ".#o#.", "#oPo#", "#####"],
    "psychic": [".###.", "#ooo#", "#oPo#", "#ooo#", ".###."],
    "ghost": [".###.", "#ooo#", "#P#P#", "#ooo#", "#.#.#"],
    "dragon": ["#...#", "##.##", "#o#o#", ".#P#.", "..#.."],
    "dark": ["..###", ".#o..", "#oP..", ".#o..", "..###"],
    "fairy": ["..#..", "#####", ".#o#.", ".#P#.", "#...#"],
    "fighting": [".####", "#oooo", "#oPPo", "#oooo", ".###."],
    "poison": [".###.", "#oPo#", "#ooo#", ".#.#.", ".###."],
    "steel": ["#.#.#", ".###.", "##P##", ".###.", "#.#.#"],
}

# Baús: itens que já existem em data/items (recepção, sala 1, antessala, arena).
BAUS = {
    "water": ({"bola_mergulho": 2, "pocao_cura": 2}, {"bola_rede": 2, "moedas": 250}, [{"pedra_agua": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "electric": ({"bola_rapida": 2, "pocao_cura": 2}, {"grande_bola": 3, "moedas": 250}, [{"pedra_trovao": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "fire": ({"grande_bola": 2, "pocao_cura": 2}, {"bola_pesada": 2, "moedas": 250}, [{"pedra_fogo": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "grass": ({"bola_ninho": 2, "pocao_cura": 2}, {"bola_verdejante": 2, "moedas": 250}, [{"pedra_folha": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "flying": ({"bola_veloz": 2, "pocao_cura": 2}, {"grande_bola": 3, "moedas": 250}, [{"bola_celeste": 2}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "ice": ({"grande_bola": 2, "pocao_cura": 2}, {"antigelo": 2, "moedas": 250}, [{"pedra_gelo": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "bug": ({"bola_rede": 2, "pocao_cura": 2}, {"bola_isca": 2, "moedas": 250}, [{"ultra_bola": 2}, {"bola_ninho": 3}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "ground": ({"grande_bola": 2, "pocao_cura": 2}, {"bola_pesada": 2, "moedas": 250}, [{"pedra_oval": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "psychic": ({"bola_sonho": 2, "pocao_cura": 2}, {"grande_bola": 3, "moedas": 250}, [{"pedra_lunar": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "ghost": ({"bola_crepusculo": 2, "pocao_cura": 2}, {"bola_lunar": 2, "moedas": 250}, [{"pedra_crepusculo": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "dragon": ({"ultra_bola": 2, "pocao_cura": 2}, {"bola_preciosa": 1, "moedas": 300}, [{"pedra_rei": 1}, {"ultra_bola": 3}, {"pocao_maxima": 2}], {"pocao_maxima": 2, "moedas": 500, "pocao_evolucao": 2}),
    "dark": ({"bola_crepusculo": 2, "pocao_cura": 2}, {"grande_bola": 3, "moedas": 250}, [{"pedra_crepusculo": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "fairy": ({"bola_amor": 2, "pocao_cura": 2}, {"bola_amiga": 2, "moedas": 250}, [{"pedra_brilho": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "fighting": ({"bola_esporte": 2, "pocao_cura": 2}, {"grande_bola": 3, "moedas": 250}, [{"ultra_bola": 2}, {"pocao_maior": 3}, {"pocao_evolucao": 2}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "poison": ({"antidoto": 3, "pocao_cura": 2}, {"bola_rede": 2, "moedas": 250}, [{"ultra_bola": 2}, {"pocao_maior": 3}, {"bola_isca": 3}], {"pocao_maior": 2, "moedas": 450, "pocao_evolucao": 2}),
    "steel": ({"bola_pesada": 2, "pocao_cura": 2}, {"grande_bola": 3, "moedas": 250}, [{"pedra_dura": 1}, {"ultra_bola": 2}, {"pocao_maior": 3}], {"pocao_maior": 2, "moedas": 500, "pocao_evolucao": 2}),
}

PELES = ["#f1c27d", "#c68642", "#e0ac69", "#8d5524", "#ffdbac"]
CABELOS = ["#2b1a10", "#1b1b1b", "#6b4423", "#3b2a1a", "#111111"]


def _cor_camisa(tipo):
    cores = {
        "water": "#4f7fd0", "electric": "#f2c94c", "fire": "#e2552d", "grass": "#5fae4f",
        "flying": "#9fb7f0", "ice": "#9be0f0", "bug": "#9cb83a", "ground": "#d9a441",
        "psychic": "#f05a8c", "ghost": "#6c5a9e", "dragon": "#6a4fd8", "dark": "#4a3b33",
        "fairy": "#f0a0d0", "fighting": "#c0392b", "poison": "#9b4fa8", "steel": "#9aa4b2",
    }
    return cores[tipo]


def _cores(tipo, i):
    return [PELES[i % 5], CABELOS[(i * 2) % 5], _cor_camisa(tipo), "#3a3026"]


def _npc_na_sala(gerador, z0, z1):
    """Lugar do treinador na sala: na faixa livre do meio (ou no alto)."""
    zc = (z0 + z1) // 2
    if gerador == "escalada":
        return [MEIO - 7, z0 + 3], 3
    if gerador == "obstaculos":
        return [MEIO + 2, zc], 2
    if gerador == "caverna":
        return [MEIO + 2, z0 + 5], 0
    return [MEIO + 2, zc], 0


def gerar(tipo, catalogo):
    g = catalogo[tipo]
    nome_tipo = NOMES[tipo]
    lider = g.get("lider", "")
    nome_lider = ("Líder " + lider) if lider else ("Líder do Ginásio " + nome_tipo)
    eu_sou = ("Eu sou %s, líder do Ginásio %s." % (lider, nome_tipo)) if lider else (
        "Eu sou o líder do Ginásio %s." % nome_tipo)
    quem = lider if lider else "o líder"
    inter = g["intermediarios"]
    i1, i2 = inter[0], inter[1]
    (s1, e1, n1), (s2, e2, n2), patio, fachada = SALAS[tipo]
    paleta = dict(BASE)
    for chave, valor in zip(CHAVES, P[tipo]):
        paleta[chave] = valor

    salas = [
        {"tipo": patio, "z": [0, 4], "nome": "Praça"},
        {"tipo": fachada, "z": [5, 5], "nome": "Fachada"},
        {"tipo": "recepcao", "z": [6, 15], "nome": "Recepção"},
        {"tipo": "divisoria", "z": [16, 16]},
        dict({"tipo": s1, "z": [17, 28], "nome": n1}, **({"estilo": e1} if e1 else {})),
        {"tipo": "divisoria", "z": [29, 29]},
        dict({"tipo": s2, "z": [30, 41], "nome": n2}, **({"estilo": e2} if e2 else {})),
        {"tipo": "divisoria", "z": [42, 42]},
        {"tipo": "antessala", "z": [43, 47], "nome": "Vestiário"},
        {"tipo": "divisoria", "z": [48, 48]},
        {
            "tipo": "arena", "z": [49, 68], "estilo": "tema",
            "nome": "Arena de " + (lider if lider else "do líder"),
            "batalha": {"arena": "ginasio_" + tipo, "centro": [MEIO, 61], "desafiante": [MEIO, 52]},
        },
        {"tipo": "fundo", "z": [69, 69]},
    ]
    p1, a1 = _npc_na_sala(s1, 17, 28)
    p2, a2 = _npc_na_sala(s2, 30, 41)
    npc1 = {"id": i1["id"], "nome": i1["nome"], "pos": p1, "arena": "intermediario_" + i1["id"],
            "cores": _cores(tipo, 3),
            "falas": ["A sala %s é minha! Meus Pokémon conhecem cada canto daqui." % n1,
                      "Quer passar? Primeiro uma batalha."],
            "falas_vencido": ["Pode seguir. %s te espera na próxima sala." % i2["nome"]]}
    if a1:
        npc1["altura"] = a1
    npc2 = {"id": i2["id"], "nome": i2["nome"], "pos": p2, "arena": "intermediario_" + i2["id"],
            "cores": _cores(tipo, 4),
            "falas": ["Chegou até aqui! Vamos ver se sua equipe aguenta mais um desafio.",
                      "Só passa para a arena quem me vencer."],
            "falas_vencido": ["O portão da arena está aberto. %s já sabe que você chegou."
                              % (lider if lider else "O líder")]}
    if a2:
        npc2["altura"] = a2
    npcs = [
        {"id": tipo + "_recepcao", "nome": "Recepcionista", "pos": [MEIO - 6, 11],
         "cores": _cores(tipo, 0),
         "falas": ["Bem-vindo ao Ginásio %s! %s" % (nome_tipo, DESCRICAO[tipo]),
                   "Para chegar à arena, vença %s e %s, nessa ordem." % (i1["nome"], i2["nome"]),
                   "Cada portão só abre depois da vitória da sala anterior. A enfermeira ao lado cura seus Pokémon."],
         "falas_ginasio_fechado": ["Bem-vindo ao Ginásio %s! Ele é o desafio nº {posicao} da sua jornada." % nome_tipo,
                                   "O portão só abre depois que você vencer o Ginásio {anterior}. Volte quando tiver essa insígnia."]},
        {"id": tipo + "_enfermeira", "nome": "Enfermeira", "pos": [LARGURA - 11, 9], "cura": True,
         "cores": [PELES[1], "#1b1b1b", "#ffffff", "#d8d8e0"],
         "falas": ["Prontinho, seus Pokémon estão descansados. Boa sorte no Ginásio %s!" % nome_tipo]},
        {"id": tipo + "_vendedor", "nome": "Vendedor", "pos": [9, 9], "loja": True,
         "cores": _cores(tipo, 2),
         "falas": ["Bolas e poções antes do desafio? É a mesma loja do Comerciante da vila."]},
        npc1,
        npc2,
        {"id": tipo + "_lider", "nome": nome_lider, "pos": [MEIO, 66], "arena": "ginasio_" + tipo,
         "cores": _cores(tipo, 1),
         "falas": [eu_sou, "Pokémon do tipo %s têm o seu jeito de lutar. Mostre o seu!" % nome_tipo],
         "falas_bloqueado": ["A arena ainda não está aberta para você.",
                             "Vença antes %s e %s. Eu espero aqui." % (i1["nome"], i2["nome"])],
         "falas_vencido": ["Você tem a Insígnia %s. Quando quiser treinar, aceito uma revanche." % nome_tipo]},
    ]
    b_rec, b_sala, b_sorteio, b_arena = BAUS[tipo]
    baus = [
        {"id": tipo + "_recepcao", "pos": [LARGURA - 5, 13], "itens": b_rec},
        {"id": tipo + "_sala", "pos": [MEIO - 5, 28], "itens": b_sala},
        {"id": tipo + "_vestiario", "pos": [3, 45], "sorteio": b_sorteio},
        {"id": tipo + "_arena", "pos": [MEIO + 6, 67], "itens": b_arena},
    ]
    return {
        "_leia": ("Planta do Ginásio %s (ADR-061, jornada dos 18 ginásios), gerada por "
                  "tools/campanha/gerar_ginasios_jornada.py (não editar à mão). Formato 'salas' "
                  "do Ginásio Pedra com a circulação do Ginásio Normal: praça, fachada, recepção "
                  "(loja, enfermeira), duas salas de desafio com portões, vestiário e arena do "
                  "líder com palco de batalha. Sem 'origem': fica no fundo da zona do tipo "
                  "(Zonas.origem_ginasio). Líder e treinadores de data/campanha/ginasios.json."
                  % nome_tipo),
        "tipo": tipo,
        "largura": LARGURA,
        "profundidade": PROFUNDIDADE,
        "altura_parede": 9,
        "margem_terreno": 6,
        "porta": PORTA,
        "espelhar_z": True,
        "coberto": True,
        "paleta": paleta,
        "mural": MURAL[tipo],
        "salas": salas,
        "portoes": [
            {"z": 16, "abre": "ginasio"},
            {"z": 29, "abre": "intermediario_" + i1["id"]},
            {"z": 42, "abre": "intermediario_" + i2["id"]},
        ],
        "npcs": npcs,
        "baus": baus,
    }


def main():
    catalogo = json.load(open(os.path.join(GAME, "data", "campanha", "ginasios.json"), encoding="utf-8"))
    for tipo in NOMES:
        dados = gerar(tipo, catalogo)
        caminho = os.path.join(GAME, "data", "campanha", "ginasio_%s.json" % tipo)
        with open(caminho, "w", encoding="utf-8") as f:
            json.dump(dados, f, ensure_ascii=False, indent="\t")
            f.write("\n")
        print("ok", caminho)


if __name__ == "__main__":
    main()
