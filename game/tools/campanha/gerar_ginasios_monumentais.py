#!/usr/bin/env python3
"""Ginásios monumentais: traçado do Ginásio Normal + tema do tipo (Consolidação 2, F-009).

Lê:
  data/campanha/ginasio_normal.json      traçado aprovado (ambientes, medidas, portões, baús)
  data/campanha/temas/<tipo>.json        tema do tipo (chave "tema" vai para o ginásio)
  data/campanha/ginasio_<tipo>.json      ginásio da jornada em uso: nomes, falas, arenas,
                                         itens dos baús e modelos aprovados (nada é inventado)
Escreve SÓ em data/campanha/monumentais/ginasio_<tipo>.json. Os ginásios que o jogo usa
(data/campanha/ginasio_<tipo>.json) não são tocados e o mundo não muda (R2.3).

O Ginásio Normal é a referência protegida: o gerador RECUSA o tipo "normal" e qualquer
saída fora de data/campanha/monumentais/.

Papéis -> lugares do traçado do Normal:
  recepcionista -> normal_recepcao (Recepção), modelo corpo_lia
  enfermeira    -> normal_enfermeira (Centro Pokémon, cura), modelo corpo_dora
  vendedor      -> normal_vendedor (Loja), modelo corpo_bento
  treinador 1   -> normal_theo (corredor);  treinador 2 -> normal_marina (percurso)
  líder         -> normal_andre (arena monumental)
  laboratório   -> bancada no Centro Pokémon (chave "laboratorio", F-007), modelo corpo_lina
Modelo aprovado que o ginásio da jornada já tem (ex.: o trio do Pedra) tem prioridade.
G-001: os treinadores usam corpo_rafael (1º) e corpo_marina (2º). O líder NÃO ganha modelo
novo (marcador indefinido pelo dono, C7): sem "modelo" na jornada, fica a caixa.
Ajustes do traçado pelo tema (F0a parte 3, pedidos dos pilotos): a chave
"ajustes_ambientes" do arquivo do tema (ou, por compatibilidade, de dentro de "tema")
vai para os ambientes do JSON gerado: {"<tipo de ambiente>": {chave: valor}} mescla
as chaves (valor null REMOVE a chave, ex.: "moveis" e "piscinas" do percurso M3) e
"novos": [{"antes_de": tipo, "ambiente": {...}}] insere um ambiente antes do primeiro
desse tipo (ex.: "retorno_percurso", a 2ª etapa do M1). Ids de "perigo" saem inteiros.
Os lugares de Rafael e Helena ficam sem treinador; os portões deles abrem com a vitória
sobre o treinador 2 (o 4º portão vira baú-chave em F-006, M4).

Uso (de game/):
  python3 tools/campanha/gerar_ginasios_monumentais.py               # os 17
  python3 tools/campanha/gerar_ginasios_monumentais.py fire grass    # só esses
  python3 tools/campanha/gerar_ginasios_monumentais.py --esqueletos [--pranchas DIR]
      cria os temas-esqueleto que faltam (não sobrescreve tema existente); com
      --pranchas lê a paleta inicial das pranchas (precisa do Pillow).
Determinístico: rodar de novo produz os mesmos arquivos.
"""
import copy
import json
import os
import re
import sys
import unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(AQUI, "..", ".."))
CAMPANHA = os.path.join(GAME, "data", "campanha")
PASTA_TEMAS = os.path.join(CAMPANHA, "temas")
PASTA_SAIDA = os.path.join(CAMPANHA, "monumentais")
PASTA_BLOCOS = os.path.join(GAME, "data", "blocks")
REFERENCIA = "normal"

TIPOS = [
    "rock", "water", "electric", "fire", "grass", "flying", "ice", "bug", "ground",
    "psychic", "ghost", "dragon", "dark", "fairy", "fighting", "poison", "steel",
]

NOMES = {
    "rock": "Pedra", "water": "Água", "electric": "Elétrico", "fire": "Fogo", "grass": "Planta",
    "flying": "Voador", "ice": "Gelo", "bug": "Inseto", "ground": "Terrestre",
    "psychic": "Psíquico", "ghost": "Fantasma", "dragon": "Dragão", "dark": "Sombrio",
    "fairy": "Fada", "fighting": "Lutador", "poison": "Venenoso", "steel": "Metal",
}

# Anexo 2, Parte 4.1 (dados): prancha e conceito lido nela. None = sem referência.
PRANCHAS = {
    "rock": ("Ginásio Pedra_ Fortaleza nas Montanhas.png",
             "Fortaleza cinza encravada na montanha, cascatas, pedreira, plataformas suspensas por correntes, cristais"),
    "grass": ("Ginásio Planta_ Projeto em Voxel.png",
              "Estufas com domos de vidro, jardins suspensos, árvores gigantes, pontes de madeira"),
    "poison": ("Guia Visual do Ginásio Venenoso.png",
               "Laboratório industrial preto/roxo, tanques verdes, caveiras, chaminés"),
    "fighting": ("Infográfico do Ginásio Lutador Laranja.png",
                 "Dojô/pagode cinza e laranja, punho, estátuas, área de sparring"),
    "fire": ("Ginásio Fogo_ Projeto Vulcânico em Minecraft.png",
             "Castelo preto/vermelho, quedas de lava, tochas, plataformas sobre lava (exterior industrial: Projeto do Ginásio Fogo em Minecraft.png)"),
    "water": ("Ginásio Água_ Arquitetura Aquática em Minecraft.png",
              "Palácio azul/branco sobre a água, cascatas, aquários, plataformas"),
    "ghost": ("Ginásio Fantasma em Arquitetura Gótica.png",
              "Catedral gótica roxa, lápides, velas, plataformas flutuantes na névoa"),
    "dark": ("Ginásio Sombrio_ Enzo em Destaque.png",
             "Castelo negro, lua crescente, cascatas de energia roxa"),
    "flying": ("Ginásio Voador_ Guia Celeste em Minecraft.png",
               "Templo branco/azul com asas gigantes sobre ilhas flutuantes"),
    "steel": ("Apresentação do Ginásio Metal Industrial.png",
              "Fortaleza industrial, engrenagens, tubos de energia azul, esteiras"),
    "dragon": ("Ginásio Dragão_ Projeto Oriental em Minecraft.png",
               "Pagodes vermelho/turquesa, estátuas de dragão, pontes"),
    "fairy": ("Ginásio Fada_ Mapa Encantado.png",
              "Castelo rosa/branco, cerejeiras, cristais, jardins flutuantes"),
    "psychic": ("Ginásio Psíquico_ Santuário Flutuante.png",
                "Templo roxo, cristais flutuantes, espiral, teletransportes"),
    "electric": ("Ginásio Elétrico_ Arena de Energia.png",
                 "Arena preta/amarela, torres de energia, plataformas luminosas"),
    "ice": (None, None),
    "bug": (None, None),
    "ground": (None, None),
}

# Anexo 2, Parte 4.4 (dados): mecânica do percurso.
MECANICA = {
    "water": "M0", "fairy": "M0",
    "grass": "M3", "bug": "M3", "ground": "M3", "rock": "M3", "ice": "M3",
    "fire": "M1", "poison": "M1", "electric": "M1", "dark": "M1", "ghost": "M1", "psychic": "M1",
    "flying": "M1+M2", "steel": "M1+M2", "dragon": "M1+M2",
    "fighting": "M4",
}

# Modelos aprovados por papel (ADR-059); o da jornada, se houver, vence.
MODELO_PAPEL = {
    "recepcao": "res://entities/characters/corpo_lia.tscn",
    "enfermeira": "res://entities/characters/corpo_dora.tscn",
    "vendedor": "res://entities/characters/corpo_bento.tscn",
    "laboratorio": "res://entities/characters/corpo_lina.tscn",
    # G-001: treinadores com os corpos GLB aprovados dos treinadores do Normal (ADR-058);
    # o Theo (voxel, ADR-057) fica de fora. Mesmo corpo em todos os ginásios, cores do JSON.
    "treinador1": "res://entities/characters/corpo_rafael.tscn",
    "treinador2": "res://entities/characters/corpo_marina.tscn",
}
# Lugar (NPC do Normal) de cada papel.
LUGAR = {
    "recepcao": "normal_recepcao",
    "enfermeira": "normal_enfermeira",
    "vendedor": "normal_vendedor",
    "treinador1": "normal_theo",
    "treinador2": "normal_marina",
    "lider": "normal_andre",
}
# Portões do Normal (pela condição) -> treinador cuja vitória abre.
PORTAO = {
    "intermediario_theo": "treinador1",
    "intermediario_marina": "treinador2",
    "intermediario_rafael_normal": "treinador2",
    "intermediario_helena": "treinador2",
}
# Bancada do Laboratório no Centro Pokémon do traçado (F-007): livre e alcançável.
LABORATORIO = {
    "pos": [85, 83],
    "altura": 2,
    "bancada": [[84, 85], [85, 85], [86, 85]],
}
# Materiais de construção candidatos às sugestões de paleta (cubos, sem luz própria).
CANDIDATOS = [3, 6, 11, 14, 15, 23, 31, 32, 33, 34, 35, 36, 38, 45, 71, 72, 73, 74, 75, 76,
              77, 78, 80, 81, 82, 83, 84]


class Recusa(Exception):
    """Pedido proibido: escrever o Normal ou fora da pasta de saída."""


def ler(caminho):
    with open(caminho, encoding="utf-8") as f:
        return json.load(f)


def escrever(caminho, dados):
    caminho = os.path.normpath(caminho)
    permitidas = (os.path.normpath(PASTA_SAIDA), os.path.normpath(PASTA_TEMAS))
    if os.path.dirname(caminho) not in permitidas:
        raise Recusa("saída fora de monumentais/ e temas/: %s" % caminho)
    if os.path.basename(caminho) == "ginasio_%s.json" % REFERENCIA:
        raise Recusa("o Ginásio Normal é a referência protegida")
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    with open(caminho, "w", encoding="utf-8") as f:
        json.dump(dados, f, ensure_ascii=False, indent="\t")
        f.write("\n")


def conferir_tipo(tipo):
    if tipo == REFERENCIA:
        raise Recusa("o gerador recusa o Ginásio Normal (referência protegida, F-001)")
    if tipo not in TIPOS:
        raise Recusa("tipo desconhecido: %s" % tipo)


def _papeis_da_jornada(jornada):
    """Papel -> NPC do ginásio da jornada (pela função, não pelo nome)."""
    papeis = {}
    treinadores = []
    for npc in jornada["npcs"]:
        arena = npc.get("arena", "")
        if arena.startswith("ginasio_"):
            papeis["lider"] = npc
        elif arena:
            treinadores.append(npc)
        elif npc.get("cura"):
            papeis["enfermeira"] = npc
        elif npc.get("loja"):
            papeis["vendedor"] = npc
        else:
            papeis["recepcao"] = npc
    for i, npc in enumerate(treinadores[:2]):
        papeis["treinador%d" % (i + 1)] = npc
    return papeis


def ajustes_do_tema(tema_arquivo):
    """Ajustes dos ambientes do tema: chave de fora; a de dentro de "tema" (F-011) vale
    enquanto o arquivo antigo existir."""
    return tema_arquivo.get("ajustes_ambientes") or tema_arquivo.get("tema", {}).get(
        "ajustes_ambientes", {}
    )


def _inteiros(valor):
    """Números inteiros do JSON (72.0 -> 72): o jogo compara ids de bloco com int."""
    if isinstance(valor, float) and valor.is_integer():
        return int(valor)
    if isinstance(valor, list):
        return [_inteiros(v) for v in valor]
    if isinstance(valor, dict):
        return {k: _inteiros(v) for k, v in valor.items()}
    return valor


def aplicar_ajustes(ambientes, ajustes):
    """Nova lista de ambientes com os ajustes do tema (idempotente)."""
    saida = copy.deepcopy(ambientes)
    for novo in ajustes.get("novos", []):
        a = _inteiros(copy.deepcopy(novo["ambiente"]))
        saida = [x for x in saida if x["tipo"] != a["tipo"]]
        i = 0
        while i < len(saida) and saida[i]["tipo"] != novo["antes_de"]:
            i += 1
        saida.insert(i, a)
    for tipo, chaves in ajustes.items():
        if tipo.startswith("_") or tipo == "novos":
            continue
        for a in saida:
            if a["tipo"] != tipo:
                continue
            for chave, valor in chaves.items():
                if valor is None:
                    a.pop(chave, None)
                else:
                    a[chave] = _inteiros(copy.deepcopy(valor))
    return saida


def gerar(tipo, normal, tema_arquivo, jornada):
    conferir_tipo(tipo)
    c = copy.deepcopy(normal)
    nome = NOMES[tipo]
    papeis = _papeis_da_jornada(jornada)
    lugares = {n["id"]: n for n in normal["npcs"]}
    c["_leia"] = (
        "Ginásio %s monumental GERADO por tools/campanha/gerar_ginasios_monumentais.py "
        "(traçado do Ginásio Normal + data/campanha/temas/%s.json; nomes, falas, arenas e "
        "baús de data/campanha/ginasio_%s.json). Não editar à mão: edite o tema e rode o "
        "gerador. Não entra no mundo enquanto a migração estiver bloqueada (R2.3)."
        % (nome, tipo, tipo)
    )
    c["tipo"] = tipo
    c.pop("origem", None)
    c["espelhar_z"] = bool(jornada.get("espelhar_z", False))
    lider = papeis["lider"]
    nome_lider = lider["nome"].replace("Líder ", "", 1)
    c["placas"] = [
        dict(normal["placas"][0], texto="Ginásio %s" % nome),
        dict(normal["placas"][1], texto="Líder: %s" % nome_lider),
    ]
    for a in c["ambientes"]:
        if "batalha" in a:
            a["batalha"]["arena"] = "ginasio_%s" % tipo
    npcs = []
    for papel in ["recepcao", "enfermeira", "vendedor", "treinador1", "treinador2", "lider"]:
        if papel not in papeis:
            continue
        origem = papeis[papel]
        lugar = lugares[LUGAR[papel]]
        npc = copy.deepcopy(origem)
        npc["pos"] = list(lugar["pos"])
        npc["altura"] = int(lugar.get("altura", 0))
        modelo = origem.get("modelo") or MODELO_PAPEL.get(papel)
        if modelo:
            npc["modelo"] = modelo
        npcs.append(npc)
    c["npcs"] = npcs
    for portao in c["portoes"]:
        papel = PORTAO[portao["abre"]]
        portao["abre"] = papeis[papel]["arena"]
    baus = jornada.get("baus", [])
    for i, bau in enumerate(c["baus"]):
        if i < len(baus):
            novo = {k: v for k, v in baus[i].items() if k not in ("pos", "altura")}
            novo["pos"] = bau["pos"]
            novo["altura"] = bau.get("altura", 0)
            c["baus"][i] = novo
        else:
            bau["id"] = "%s_%s" % (tipo, bau["id"].replace("normal_", "", 1))
    c["baus"] = [b for b in c["baus"] if not b["id"].startswith("normal_")]
    c["laboratorio"] = dict(copy.deepcopy(LABORATORIO), modelo=MODELO_PAPEL["laboratorio"])
    c["ambientes"] = aplicar_ajustes(c["ambientes"], ajustes_do_tema(tema_arquivo))
    tema = copy.deepcopy(tema_arquivo["tema"])
    tema.pop("ajustes_ambientes", None)
    tema["tipo"] = tipo
    c["tema"] = tema
    return c


def gerar_tipos(tipos):
    normal = ler(os.path.join(CAMPANHA, "ginasio_%s.json" % REFERENCIA))
    for tipo in tipos:
        conferir_tipo(tipo)
        tema = ler(os.path.join(PASTA_TEMAS, "%s.json" % tipo))
        jornada = ler(os.path.join(CAMPANHA, "ginasio_%s.json" % tipo))
        escrever(os.path.join(PASTA_SAIDA, "ginasio_%s.json" % tipo), gerar(tipo, normal, tema, jornada))
        print("monumentais/ginasio_%s.json" % tipo)


# --- temas-esqueleto -------------------------------------------------------------------


def cores_dos_blocos():
    cores = {}
    for nome in sorted(os.listdir(PASTA_BLOCOS)):
        if not nome.endswith(".tres"):
            continue
        with open(os.path.join(PASTA_BLOCOS, nome), encoding="utf-8") as f:
            texto = f.read()
        i = re.search(r"^id = (\d+)", texto, re.M)
        c = re.search(r"^cor = Color\(([\d.]+), ([\d.]+), ([\d.]+)", texto, re.M)
        if i and c:
            cores[int(i.group(1))] = tuple(int(round(float(x) * 255)) for x in c.groups())
    return cores


def bloco_mais_perto(hexa, cores):
    r, g, b = (int(hexa[k:k + 2], 16) for k in (1, 3, 5))
    melhor = None
    for i in CANDIDATOS:
        if i not in cores:
            continue
        cr, cg, cb = cores[i]
        d = (r - cr) ** 2 + (g - cg) ** 2 + (b - cb) ** 2
        if melhor is None or d < melhor[0]:
            melhor = (d, i)
    return melhor[1]


def paleta_da_prancha(caminho, n=8):
    """Cores dominantes da prancha, sem o fundo azul-marinho escuro dos painéis."""
    from PIL import Image  # só no --pranchas

    im = Image.open(caminho).convert("RGB")
    im.thumbnail((400, 400))
    q = im.quantize(colors=16, method=Image.Quantize.MEDIANCUT)
    pal = q.getpalette()
    total = im.size[0] * im.size[1]
    cores = []
    for cont, i in sorted(q.getcolors(), reverse=True):
        r, g, b = pal[i * 3:i * 3 + 3]
        if 0.2126 * r + 0.7152 * g + 0.0722 * b < 30:
            continue
        cores.append(["#%02x%02x%02x" % (r, g, b), round(cont / total, 3)])
    return cores[:n]


def _achar(pasta, nome):
    """Arquivo na pasta comparando nomes em NFC (o macOS pode gravar em NFD)."""
    alvo = unicodedata.normalize("NFC", nome)
    for f in sorted(os.listdir(pasta)):
        if unicodedata.normalize("NFC", f) == alvo:
            return os.path.join(pasta, f)
    return None


def esqueleto(tipo, pasta_pranchas, cores):
    arquivo, conceito = PRANCHAS[tipo]
    t = {
        "_leia": "Tema-esqueleto do Ginásio %s (F-009). A chave 'tema' vai para "
                 "monumentais/ginasio_%s.json; as outras são referência. 'materiais' começa "
                 "vazio (o ginásio sai igual ao Normal) até o agente do tipo preencher." % (NOMES[tipo], tipo),
        "tipo": tipo,
        "nome": NOMES[tipo],
        "referencia": arquivo,
        "sem_referencia": arquivo is None,
        "conceito": conceito or "sem referência: aguarda a prancha do dono",
        "mecanica": MECANICA[tipo],
        "paleta_prancha": [],
        "blocos_sugeridos": [],
        "tema": {
            "tipo": tipo,
            "materiais": {},
            "emblema": {},
            "geradores": {},
            "cenografia": "auto",
        },
    }
    if arquivo and pasta_pranchas:
        caminho = _achar(pasta_pranchas, arquivo)
        if caminho:
            t["paleta_prancha"] = paleta_da_prancha(caminho)
            vistos = []
            for hexa, _ in t["paleta_prancha"]:
                b = bloco_mais_perto(hexa, cores)
                if b not in vistos:
                    vistos.append(b)
            t["blocos_sugeridos"] = vistos
    return t


def criar_esqueletos(pasta_pranchas):
    cores = cores_dos_blocos()
    for tipo in TIPOS:
        caminho = os.path.join(PASTA_TEMAS, "%s.json" % tipo)
        if os.path.exists(caminho):
            print("temas/%s.json já existe (mantido)" % tipo)
            continue
        escrever(caminho, esqueleto(tipo, pasta_pranchas, cores))
        print("temas/%s.json" % tipo)


def main(args):
    try:
        if args and args[0] == "--esqueletos":
            pranchas = None
            if "--pranchas" in args:
                pranchas = args[args.index("--pranchas") + 1]
            criar_esqueletos(pranchas)
            return 0
        gerar_tipos(args or TIPOS)
    except Recusa as e:
        print("RECUSADO: %s" % e, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
