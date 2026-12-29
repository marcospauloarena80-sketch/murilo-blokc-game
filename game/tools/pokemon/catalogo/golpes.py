"""Golpes: converte a PokeAPI (moves.csv + move_meta) para o vocabulário que o
motor de batalha entende (AttackDef.efeito, ADR-040). Golpe sem equivalente
fica com o efeito mais próximo (ou nenhum) e vai para o registro."""

from .fontes import Fontes, slug

CATEGORIAS = {"1": "status", "2": "fisico", "3": "especial"}
STATS = {2: "atk", 3: "def", 4: "spa", 5: "spd", 6: "spe", 7: "precisao", 8: "evasao"}
STATUS = {
    "paralysis": "paralisar",
    "sleep": "dormir",
    "freeze": "congelar",
    "burn": "queimar",
    "poison": "envenenar",
    "confusion": "confundir",
    "yawn": "dormir",  ## mais próximo: sono (o motor não tem sono atrasado)
}
CLIMA = {
    "sunny-day": "clima:sol",
    "rain-dance": "clima:chuva",
    "sandstorm": "clima:areia",
    "hail": "clima:neve",
    "snowscape": "clima:neve",
    "chilly-reception": "clima:neve",
}
PROTECAO = {
    "protect", "detect", "kings-shield", "spiky-shield", "baneful-bunker",
    "obstruct", "silk-trap", "burning-bulwark", "max-guard",
}
TROCA_SAIDA = {"u-turn", "volt-switch", "flip-turn", "parting-shot", "teleport", "shed-tail"}
ENVENENAR_GRAVE = {"toxic", "poison-fang", "malignant-chain"}
## Dano fixo / proporcional: o motor só conhece "dano igual ao nível".
DANO_NIVEL = {
    "seismic-toss", "night-shade", "dragon-rage", "sonic-boom", "super-fang",
    "psywave", "endeavor", "final-gambit", "natures-madness", "ruination", "guardian-of-alola",
}
PODER_VARIAVEL = 60  ## mesmo valor usado pelos curados (electro_ball, low_kick, gyro_ball)


def _efeitos(fontes: Fontes, golpe: dict, registro: list) -> tuple[str, int]:
    ident = golpe["identifier"]
    gid = int(golpe["id"])
    meta = fontes.meta_golpe.get(gid, {})
    categoria = CATEGORIAS[golpe["damage_class_id"]]
    partes: list[str] = []
    chances: list[int] = []
    perdidos: list[str] = []

    if ident in PROTECAO:
        return "protecao", 100
    if ident in CLIMA:
        return CLIMA[ident], 100
    if ident in DANO_NIVEL:
        partes.append("dano_nivel")

    ailment = fontes.ailments.get(meta.get("meta_ailment_id", "0"), "none")
    if ident in ENVENENAR_GRAVE:
        partes.append("envenenar_grave")
        chances.append(int(meta.get("ailment_chance") or 0))
    elif ailment in STATUS:
        partes.append(STATUS[ailment])
        chances.append(int(meta.get("ailment_chance") or 0))
        if ailment == "yawn":
            perdidos.append("sono atrasado → dormir")
    elif ailment not in ("none", "unknown", ""):
        perdidos.append(f"condição '{ailment}' sem equivalente")

    dreno = int(meta.get("drain") or 0)
    if dreno > 0:
        partes.append("drenar")
    elif dreno < 0:
        partes.append("dano_proprio")
    cura = int(meta.get("healing") or 0)
    if cura > 0:
        partes.append("cura")
    elif cura < 0:
        partes.append("dano_proprio")
    if int(meta.get("crit_rate") or 0) > 0:
        partes.append("critico_alto")
    max_hits = int(meta.get("max_hits") or 0)
    if max_hits == 2:
        partes.append("dois_golpes")
    elif max_hits > 2:
        partes.append("multiplos_golpes")
    flinch = int(meta.get("flinch_chance") or 0)
    if flinch > 0:
        partes.append("recuo")
        chances.append(flinch)

    meta_cat = meta.get("meta_category_id", "0")
    for stat_id, mudanca in fontes.mudancas_stat.get(gid, []):
        stat = STATS.get(stat_id)
        if stat is None:
            continue
        if meta_cat == "7" or golpe["target_id"] == "7" or (meta_cat == "2" and mudanca > 0):
            quem = "proprio"
        else:
            quem = "alvo"
        partes.append(f"{quem}:{stat}:{mudanca:+d}")
    if fontes.mudancas_stat.get(gid):
        chances.append(int(meta.get("stat_chance") or 0))

    if ident in TROCA_SAIDA:
        partes.append("troca_saida")

    vistos: list[str] = []
    for parte in partes:
        if parte not in vistos:
            vistos.append(parte)
    efeito = ";".join(vistos)
    if efeito == "":
        if meta_cat not in ("0", "") or (categoria == "status"):
            perdidos.append("efeito único sem equivalente → nenhum")
        chance = 0
    else:
        chance = max(chances) if chances and max(chances) > 0 else 100
        if golpe["effect_chance"]:
            chance = int(golpe["effect_chance"])
    if perdidos:
        registro.append((slug(ident), "; ".join(perdidos)))
    return efeito, chance


def montar_golpe(fontes: Fontes, golpe: dict, registro: list) -> dict:
    gid = int(golpe["id"])
    categoria = CATEGORIAS[golpe["damage_class_id"]]
    efeito, chance = _efeitos(fontes, golpe, registro)
    poder = int(golpe["power"] or 0)
    if categoria != "status" and poder == 0 and "dano_nivel" not in efeito:
        poder = PODER_VARIAVEL
        registro.append((slug(golpe["identifier"]), f"poder variável/fixo → {PODER_VARIAVEL}"))
    if categoria == "status":
        poder = 0
    return {
        "nome": fontes.nome_golpe_en.get(gid, golpe["identifier"]),
        "tipo": fontes.tipos[golpe["type_id"]],
        "categoria": categoria,
        "poder": poder,
        "precisao": int(golpe["accuracy"] or 0),
        "prioridade": int(golpe["priority"] or 0),
        "pp": max(1, int(golpe["pp"] or 1)),
        "efeito": efeito,
        "chance": chance,
    }


TIPOS_VALIDOS = {
    "normal", "fire", "water", "electric", "grass", "ice", "fighting", "poison", "ground",
    "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy",
}


def resolver_golpe(fontes: Fontes, id_cobblemon: str) -> dict | None:
    """Linha da PokeAPI para um id de golpe do Cobblemon, ou None."""
    golpe = fontes.golpe_por_id_cobblemon.get(id_cobblemon)
    if golpe is None or fontes.tipos.get(golpe["type_id"]) not in TIPOS_VALIDOS:
        return None
    if golpe["damage_class_id"] not in CATEGORIAS:
        return None
    return golpe
