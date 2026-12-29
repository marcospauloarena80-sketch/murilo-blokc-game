"""Espécies e formas: monta as entradas do catálogo a partir do Cobblemon
(stats, tipos, golpes, evoluções, spawns, montaria), PokeAPI (geração, cor,
formato, categoria) e pokemon.com/br (nome oficial), preservando campo a campo
as 214 entradas curadas (só acrescenta campos novos)."""

import json
import re
from pathlib import Path
from collections import Counter

from .fontes import Fontes
from .golpes import resolver_golpe

## ---------------------------------------------------------------- tabelas

CRESCIMENTO = {
    "fast": "rapido",
    "medium_fast": "medio_rapido",
    "medium_slow": "medio_lento",
    "slow": "lento",
    "erratic": "rapido",  ## 600 000 XP no nível 100: mais perto de "rápido" (800 000)
    "fluctuating": "lento",  ## 1 640 000 XP no nível 100: mais perto de "lento" (1 250 000)
}
FORMATO = {
    "ball": "cubo", "legs": "cubo",
    "quadruped": "achatado", "fish": "achatado", "armor": "achatado", "bug-wings": "achatado",
    "upright": "alto", "humanoid": "alto", "blob": "alto", "arms": "alto", "wings": "alto",
    "heads": "alto", "squiggle": "alto", "tentacles": "alto",
}
COR = {
    "black": "#3a3a4a", "blue": "#4a90c8", "brown": "#a08860", "gray": "#808890",
    "green": "#70c050", "pink": "#f0b0c0", "purple": "#8a5ab0", "red": "#d04030",
    "white": "#f0f0f0", "yellow": "#f8d030",
}
REGIONAIS = {"alolan": "alola", "galarian": "galar", "hisuian": "hisui", "paldean": "paldea"}
NOME_REGIAO = {"alola": "Alola", "galar": "Galar", "hisui": "Hisui", "paldea": "Paldea"}
## Nomes de forma em PT-BR (consolidação 2, H-002). Só o texto exibido muda: a
## chave da forma (campo "forma") continua vindo do nome em inglês. Nomes
## próprios (Therian, Zen, Ultra, Eternamax, Terastal, Ash, Pa'u, Sensu) ficam.
## Os tipos usam os nomes da tabela de tipos do jogo (steel = Metal).
FORMA_PTBR = {
    "Rainy": "Chuvosa", "Snowy": "Nevada", "Sunny": "Ensolarada", "Primal": "Primitiva",
    "Attack": "Ataque", "Defense": "Defesa", "Speed": "Velocidade", "Sandy": "Areia",
    "Trash": "Lixo", "Fan": "Ventilador", "Frost": "Geladeira", "Heat": "Calor",
    "Mow": "Cortador", "Wash": "Lavagem", "Origin": "Origem", "Sky": "Céu",
    "Bug": "Inseto", "Dark": "Sombrio", "Dragon": "Dragão", "Electric": "Elétrico",
    "Fairy": "Fada", "Fighting": "Lutador", "Fire": "Fogo", "Flying": "Voador",
    "Ghost": "Fantasma", "Grass": "Planta", "Ground": "Terrestre", "Ice": "Gelo",
    "Poison": "Venenoso", "Psychic": "Psíquico", "Rock": "Pedra", "Steel": "Metal",
    "Water": "Água", "Black": "Negro", "White": "Branco", "Pirouette": "Pirueta",
    "Eternal": "Eterna", "Blade": "Lâmina", "Large": "Grande", "Small": "Pequeno",
    "Complete": "Completo", "Unbound": "Liberto", "Pom-Pom": "Pompom",
    "Dusk": "Crepúsculo", "Midnight": "Meia-Noite", "School": "Cardume", "Meteor": "Meteoro",
    "Dawn-Wings": "Asas do Amanhecer", "Dusk-Mane": "Juba do Crepúsculo", "Low-Key": "Discreto",
    "Noice-Face": "Cara Sem Gelo", "Crowned": "Coroado", "Rapid-Strike": "Golpe Rápido",
    "Shadow": "Sombra", "Bloodmoon": "Lua de Sangue", "Hero": "Herói", "Roaming": "Andarilho",
    "Cornerstone": "Pedra Angular", "Cornerstone-Tera": "Pedra Angular Tera",
    "Hearthflame": "Chama da Lareira", "Hearthflame-Tera": "Chama da Lareira Tera",
    "Wellspring": "Nascente", "Wellspring-Tera": "Nascente Tera", "Stellar": "Estelar",
    "Aqua": "Água", "Blaze": "Chamas", "Combat": "Combate",
}


def forma_ptbr(nome: str) -> str:
    return FORMA_PTBR.get(nome, nome)
LABELS_FORA_DA_NATUREZA = {"legendary", "mythical", "ultra_beast", "paradox", "restricted"}
## Biomas do Cobblemon → 6 habitats do jogo (ordem = prioridade).
HABITAT_POR_PALAVRA = [
    ("picos_gelados", ("frozen", "snowy", "tundra", "glacial", "freezing", "peak", "cold", "icy")),
    ("caverna", ("deep_dark", "dripstone", "cave", "nether", "is_end", "lush")),
    ("deserto_de_ambar", ("desert", "arid", "badlands", "volcanic", "thermal", "mesa")),
    ("colinas_de_pedra", ("hills", "mountain", "plateau", "highlands", "sky", "windswept", "stony")),
    ("floresta_cubica", (
        "forest", "jungle", "taiga", "swamp", "bamboo", "cherry", "mushroom", "magical",
        "spooky", "skyroot", "bumblezone", "tropical", "mud", "floral_meadow", "howling",
    )),
    ("campos_dourados", (
        "plains", "grassland", "meadow", "sunflower", "savanna", "temperate", "shrubland",
        "overworld", "beach", "coast", "ocean", "river", "freshwater", "island", "pollinated",
        "floral", "aether", "crystal",
    )),
]
HABITAT_POR_TIPO = {
    "grass": "floresta_cubica", "bug": "floresta_cubica", "poison": "floresta_cubica",
    "rock": "colinas_de_pedra", "ground": "colinas_de_pedra", "steel": "colinas_de_pedra",
    "fighting": "colinas_de_pedra", "fire": "deserto_de_ambar", "ice": "picos_gelados",
    "ghost": "caverna", "dark": "caverna", "dragon": "caverna",
}
RARIDADE_BUCKET = {"common": "comum", "uncommon": "incomum", "rare": "rara", "ultra-rare": "rara"}
MONTARIA = {"LAND": "terra", "AIR": "ar", "LIQUID": "agua"}
## Itens Cobblemon → id de item do jogo (só vale se data/items/<id>.tres existir).
ITEM_DO_JOGO = {
    "fire_stone": "pedra_fogo", "thunder_stone": "pedra_trovao", "ice_stone": "pedra_gelo",
    "moon_stone": "pedra_lunar", "dawn_stone": "pedra_alvorecer", "dusk_stone": "pedra_crepusculo",
    "shiny_stone": "pedra_brilho", "water_stone": "pedra_agua", "leaf_stone": "pedra_folha",
    "sun_stone": "pedra_sol", "malicious_armor": "armadura_maldita",
    "auspicious_armor": "armadura_auspiciosa", "razor_claw": "garra_afiada",
    "metal_coat": "casaco_metal", "electirizer": "eletrizador", "dragon_scale": "escama_dragao",
    "prism_scale": "escama_prisma", "upgrade": "melhoria", "protector": "protetor",
}
## Itens de evolução cadastrados pela W5 (tools/pokemon/gerar_itens.py): Cobblemon id -> id do jogo.
_ITENS_W5 = Path(__file__).resolve().parents[3] / "data/pokemon/itens_cobblemon.json"
if _ITENS_W5.exists():
    for _it in json.loads(_ITENS_W5.read_text())["itens"]:
        if _it.get("categoria") == "Evolução":
            ITEM_DO_JOGO.setdefault(_it["cobblemon_id"], _it["id"])
## Requisitos que só restringem (o jogo não tem gênero nem compara stats) e não mudam o método.
REQ_IGNORAVEIS = {"properties", "negate", "stat_compare", "stat_equal", "level", "friendship", "time_range"}


def _norm(texto: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", texto.lower().replace("%", "_percent")).strip("_")


def _tamanho(altura_dm: int) -> float:
    return round(min(2.0, max(0.5, 0.45 + 0.065 * altura_dm)), 1)


# ---------------------------------------------------------------- formas

def classificar_forma(base: dict, forma: dict) -> str:
    """'' = só visual (vira variante); senão a categoria da entrada própria."""
    aspectos = forma.get("aspects", [])
    if any(a in REGIONAIS for a in aspectos):
        return "regional"
    if any(a in ("mega", "mega_x", "mega_y") for a in aspectos):
        return "mega"
    if "gmax" in aspectos:
        return "gmax"
    tipos_base = (base.get("primaryType"), base.get("secondaryType"))
    tipos_forma = (forma.get("primaryType"), forma.get("secondaryType"))
    stats_diferentes = "baseStats" in forma and forma["baseStats"] != base["baseStats"]
    if tipos_forma != tipos_base or stats_diferentes:
        if forma.get("name") == "F" or "female" in aspectos:
            return "genero"
        return "batalha" if forma.get("battleOnly") else "especial"
    return ""


def chave_forma(forma: dict, categoria: str) -> str:
    aspectos = forma.get("aspects", [])
    if categoria == "regional":
        regiao = next(REGIONAIS[a] for a in aspectos if a in REGIONAIS)
        resto = _norm(forma["name"]).replace(regiao, "").strip("_")
        return regiao + ("_" + resto if resto else "")
    return _norm(forma["name"])


def nome_forma(categoria: str, forma: dict, chave: str) -> str:
    if categoria == "regional":
        regiao = chave.split("_")[0]
        return f"Forma de {NOME_REGIAO[regiao]}" + (
            f" ({forma_ptbr(forma['name'].split('-', 1)[1])})" if "-" in forma["name"] else ""
        )
    if categoria == "mega":
        return forma["name"].replace("-", " ")
    if categoria == "gmax":
        return "Gigantamax" + (
            f" ({forma_ptbr(forma['name'].rsplit('-Gmax', 1)[0])})" if forma["name"] != "Gmax" else ""
        )
    if categoria == "genero":
        return "Fêmea"
    return forma_ptbr(forma["name"])


def nome_exibido(nome_base: str, categoria: str, forma: dict, chave: str) -> str:
    if categoria == "mega":
        partes = forma["name"].split("-")
        return f"Mega {nome_base}" + (f" {partes[1]}" if len(partes) > 1 else "")
    if categoria == "regional":
        return f"{nome_base} ({NOME_REGIAO[chave.split('_')[0]]})"
    if categoria == "gmax":
        return f"{nome_base} Gigantamax"
    return f"{nome_base} ({nome_forma(categoria, forma, chave)})"


def descricao_forma(categoria: str, nome_base: str, tipos: list[str], forma_nome: str) -> str:
    if categoria == "regional":
        regiao = forma_nome.removeprefix("Forma de ")
        return f"Variante de {regiao} de {nome_base}, adaptada ao ambiente de lá."
    if categoria == "mega":
        return f"Mega Evolução de {nome_base}: forma temporária de batalha, bem mais forte."
    if categoria == "gmax":
        return f"Forma gigante de {nome_base} que só aparece por pouco tempo em batalha."
    if categoria == "genero":
        return f"Fêmea de {nome_base}, com atributos um pouco diferentes do macho."
    return f"Forma {forma_nome} de {nome_base}, com tipo ou atributos próprios."


# ---------------------------------------------------------------- spawns

def habitat_do_bioma(bioma: str) -> str:
    for habitat, palavras in HABITAT_POR_PALAVRA:
        if any(p in bioma for p in palavras):
            return habitat
    return "campos_dourados"


def indexar_spawns(fontes: Fontes) -> dict[tuple[str, str], list[dict]]:
    """(id cobblemon, chave regional ou '') → spawns."""
    indice: dict[tuple[str, str], list[dict]] = {}
    for spawn in fontes.spawns:
        partes = spawn["pokemon"].split()
        regiao = next((REGIONAIS[p] for p in partes[1:] if p in REGIONAIS), "")
        indice.setdefault((partes[0], regiao), []).append(spawn)
    return indice


def resumo_spawns(spawns: list[dict]) -> dict:
    habitats: Counter = Counter()
    noite = dia = 0.0
    buckets: Counter = Counter()
    for spawn in spawns:
        peso = float(spawn.get("weight", 1.0))
        cond = spawn.get("condition", {})
        subterraneo = int(cond.get("maxSkyLight", 15)) <= 7 or cond.get("canSeeSky") is False
        biomas = cond.get("biomes", []) or ["#cobblemon:is_overworld"]
        for bioma in biomas:
            habitats["caverna" if subterraneo else habitat_do_bioma(bioma)] += peso
        if cond.get("timeRange") == "night":
            noite += peso
        else:
            dia += peso
        buckets[spawn.get("bucket", "common")] += peso
    ordem = sorted(habitats.items(), key=lambda kv: (-kv[1], kv[0]))
    bucket = sorted(buckets.items(), key=lambda kv: (-kv[1], kv[0]))[0][0]
    return {
        "habitat": [h for h, _ in ordem[:2]],
        "periodo": "noite" if noite > dia else "dia",
        "raridade": RARIDADE_BUCKET.get(bucket, "rara"),
    }


# ---------------------------------------------------------------- montaria

def _tipo_inferido(dados: dict) -> str:
    """Montaria sem comportamento declarado (7 no Cobblemon): voa → ar; água → agua; senão terra."""
    moving = dados.get("behaviour", {}).get("moving", {})
    if moving.get("fly", {}).get("canFly"):
        return "AIR"
    if "water" in (dados.get("primaryType"), dados.get("secondaryType")):
        return "LIQUID"
    return "LAND"


def montaria(riding: dict | None, dados: dict) -> dict | None:
    if not riding:
        return None
    comportamentos = dict(riding.get("behaviours") or {})
    if not comportamentos and riding.get("behaviour"):
        chave = riding["behaviour"].get("key", "")
        tipo = chave.split(":")[-1].split("/")[0].upper()
        comportamentos = {tipo: {**riding["behaviour"], "stats": riding.get("stats", {})}}
    inferido = not comportamentos
    if inferido:
        comportamentos = {_tipo_inferido(dados): {"stats": riding.get("stats", {})}}
    tipos = [MONTARIA[k] for k in comportamentos if k in MONTARIA]
    if not tipos:
        return None
    principal = next(k for k in comportamentos if k in MONTARIA)
    velocidade = comportamentos[principal].get("stats", {}).get("SPEED", "")
    if isinstance(velocidade, dict):
        velocidade = velocidade.get("ranges", "")
    if isinstance(velocidade, str) and "-" in velocidade:
        a, b = velocidade.split("-")[:2]
        velocidade = (int(a) + int(b)) // 2
    return {
        "tipo": tipos[0],
        "tipos": tipos,
        "assentos": len(riding.get("seats", [])) or 1,
        "velocidade": int(velocidade) if isinstance(velocidade, (int, float)) else 50,
    } | ({"tipo_inferido": True} if inferido else {})


def aplicar_matriz(slug: str, m: dict | None, matriz: dict) -> dict | None:
    """D-009: tira da montaria os modos que os dois revisores recusaram (matriz de montarias,
    R2.8). Congelados (perguntas do dono) e linhas sem consenso passam intactos; nunca adiciona
    modo. Sem nenhum modo sobrando, a espécie ou forma fica sem `montaria`."""
    tirar = matriz.get("remover", {}).get(slug)
    if not m or not tirar or slug in matriz.get("congelados", {}):
        return m
    tipos = [t for t in m["tipos"] if t not in tirar]
    if not tipos:
        return None
    return {**m, "tipo": tipos[0], "tipos": tipos}
