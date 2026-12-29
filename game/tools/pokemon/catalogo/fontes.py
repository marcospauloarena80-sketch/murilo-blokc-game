"""Leitura das fontes brutas do catálogo (Cobblemon, PokeAPI CSV, pokemon.com/br).

Só lê e indexa; nenhuma regra de jogo mora aqui.
"""

import csv
import json
import re
from pathlib import Path


def _csv(pasta: Path, nome: str) -> list[dict]:
    with open(pasta / nome, encoding="utf-8", newline="") as arquivo:
        return list(csv.DictReader(arquivo))


def slug(identificador: str) -> str:
    return identificador.replace("-", "_")


class Fontes:
    def __init__(self, raiz: Path):
        self.raiz = raiz
        cobblemon = raiz / "cobblemon_src/common/src/main/resources/data/cobblemon"
        pokeapi = raiz / "pokeapi"

        ## Cobblemon: espécies (nome do arquivo = id interno) e spawns.
        self.cobblemon: dict[int, dict] = {}
        self.cobblemon_arquivo: dict[int, str] = {}
        for caminho in sorted((cobblemon / "species").glob("*/*.json")):
            dados = json.loads(caminho.read_text(encoding="utf-8"))
            num = int(dados["nationalPokedexNumber"])
            self.cobblemon[num] = dados
            self.cobblemon_arquivo[num] = f"{caminho.parent.name}/{caminho.name}"
        self.cobblemon_id_por_num = {
            n: Path(a).stem for n, a in self.cobblemon_arquivo.items()
        }
        self.num_por_cobblemon_id = {v: k for k, v in self.cobblemon_id_por_num.items()}
        self.spawns: list[dict] = []
        for caminho in sorted((cobblemon / "spawn_pool_world").glob("*.json")):
            dados = json.loads(caminho.read_text(encoding="utf-8"))
            for spawn in dados.get("spawns", []):
                if spawn.get("type") == "pokemon" and "pokemon" in spawn:
                    self.spawns.append(spawn)

        ## pokemon.com/br: nome oficial e número.
        self.oficial = {
            int(x["number"]): x
            for x in json.loads((raiz / "pk_br_api.json").read_text(encoding="utf-8"))
        }

        ## PokeAPI.
        self.especies = {int(r["id"]): r for r in _csv(pokeapi, "pokemon_species.csv")}
        self.slug_por_num = {n: slug(r["identifier"]) for n, r in self.especies.items()}
        self.formas_pokeapi = _csv(pokeapi, "pokemon.csv")
        self.altura_padrao = {
            int(r["species_id"]): int(r["height"])
            for r in self.formas_pokeapi
            if r["is_default"] == "1"
        }
        self.formatos = {r["id"]: r["identifier"] for r in _csv(pokeapi, "pokemon_shapes.csv")}
        self.cores = {r["id"]: r["identifier"] for r in _csv(pokeapi, "pokemon_colors.csv")}
        self.genero_en = {
            int(r["pokemon_species_id"]): r["genus"]
            for r in _csv(pokeapi, "pokemon_species_names.csv")
            if r["local_language_id"] == "9"
        }
        self.tipos = {r["id"]: r["identifier"] for r in _csv(pokeapi, "types.csv")}
        self.golpes = {int(r["id"]): r for r in _csv(pokeapi, "moves.csv")}
        self.golpe_por_identificador = {r["identifier"]: r for r in self.golpes.values()}
        ## Cobblemon escreve golpes sem separador ("vinewhip").
        self.golpe_por_id_cobblemon = {
            re.sub(r"[^a-z0-9]", "", ident): r for ident, r in self.golpe_por_identificador.items()
        }
        self.nome_golpe_en = {
            int(r["move_id"]): r["name"]
            for r in _csv(pokeapi, "move_names.csv")
            if r["local_language_id"] == "9"
        }
        self.meta_golpe = {int(r["move_id"]): r for r in _csv(pokeapi, "move_meta.csv")}
        self.mudancas_stat: dict[int, list[tuple[int, int]]] = {}
        for r in _csv(pokeapi, "move_meta_stat_changes.csv"):
            self.mudancas_stat.setdefault(int(r["move_id"]), []).append(
                (int(r["stat_id"]), int(r["change"]))
            )
        self.ailments = {r["id"]: r["identifier"] for r in _csv(pokeapi, "move_meta_ailments.csv")}
