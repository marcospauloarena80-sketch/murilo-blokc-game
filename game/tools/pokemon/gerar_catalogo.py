#!/usr/bin/env python3.11
"""Gera o catálogo Pokémon do jogo (frente W2, plano D4/D5/D6/§4.1).

Saída (idempotente, ordenada):
  game/data/pokemon/especies_g1.json … especies_g9.json  (espécies + formas)
  game/data/pokemon/formas.json                         (índice num → slugs)
  game/data/pokemon/golpes.json                         (309 curados + learnsets)
  docs/pesquisa/mapeamento_golpes.md, evolucoes_especiais.md, catalogo_contagens.md

Entradas:
  --fontes DIR  recon com cobblemon_src/ (Cobblemon 99e7233), pokeapi/*.csv e pk_br_api.json
  game/tools/pokemon/catalogo/curadas.json        214 espécies curadas (preservadas campo a campo)
  game/tools/pokemon/catalogo/montarias_matriz.json  consenso da matriz de montarias (D-009)
  game/tools/pokemon/catalogo/golpes_curados.json 309 golpes curados (preservados)
  game/tools/pokemon/catalogo/textos_ptbr.json    categoria PT-BR + descrição (adaptação própria)
  game/data/items/*.tres, game/data/campanha/ginasios.json

Uso: python3.11 gerar_catalogo.py [--fontes DIR] [--verificar]
--verificar não escreve nada e sai com código 1 se algum arquivo divergir.
"""

import argparse
import json
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from catalogo import especies as E  # noqa: E402
from catalogo.fontes import Fontes  # noqa: E402
from catalogo.golpes import montar_golpe, resolver_golpe  # noqa: E402
from catalogo.golpes_go import classificar as classificar_go  # noqa: E402

GAME = Path(__file__).resolve().parents[2]
REPO = GAME.parent
DADOS = GAME / "data/pokemon"
CATALOGO = Path(__file__).resolve().parent / "catalogo"
## Cópia permanente do reconhecimento, ao lado do repositório (fora dele).
FONTES_PADRAO = REPO.parent / "fontes_pokemon_recon"
COBBLEMON_COMMIT = "99e7233"
MAX_GOLPES_NV1 = 4  ## CreatureInstance.MAX_GOLPES
NIVEL_ESPECIAL_PADRAO = {1: 20, 2: 36}  ## estágio da origem → nível do gatilho "especial"


def _ler(caminho: Path):
    return json.loads(caminho.read_text(encoding="utf-8"))


def _json(dados) -> str:
    return json.dumps(dados, ensure_ascii=False, indent=1) + "\n"


# ======================================================================== montagem

class Gerador:
    def __init__(self, fontes: Fontes):
        self.f = fontes
        self.curadas = _ler(CATALOGO / "curadas.json")
        self.matriz_montarias = _ler(CATALOGO / "montarias_matriz.json")  ## D-009
        self.golpes_curados = _ler(CATALOGO / "golpes_curados.json")
        self.textos = _ler(CATALOGO / "textos_ptbr.json")
        self.itens = {p.stem for p in (GAME / "data/items").glob("*.tres")}
        self.ginasios = _ler(GAME / "data/campanha/ginasios.json")
        self.spawns = E.indexar_spawns(fontes)
        self.golpes: dict[str, dict] = dict(self.golpes_curados)
        self.reg_golpes: list[tuple[str, str]] = []
        self.reg_evo: list[tuple[str, str, str]] = []
        self.reg_golpes_ausentes: Counter = Counter()
        self.entradas: dict[str, dict] = {}
        self.meta: dict[str, dict] = {}  ## dados de apoio por slug (não vão para o JSON)
        self.formas_idx: dict[str, dict] = {}

    # ------------------------------------------------------------ golpes
    def golpe_id(self, id_cobblemon: str) -> str | None:
        linha = resolver_golpe(self.f, id_cobblemon)
        if linha is None:
            self.reg_golpes_ausentes[id_cobblemon] += 1
            return None
        gid = linha["identifier"].replace("-", "_")
        if gid not in self.golpes:
            self.golpes[gid] = montar_golpe(self.f, linha, self.reg_golpes)
        return gid

    def learnset(self, moves: list[str]) -> list[list]:
        por_golpe: dict[str, int] = {}
        for item in moves:
            prefixo, _, mid = item.partition(":")
            gid = self.golpe_id(mid)
            if gid is None or not prefixo.isdigit():
                continue
            nivel = max(1, int(prefixo))
            por_golpe[gid] = min(nivel, por_golpe.get(gid, 999))
        lista = [[n, g] for g, n in por_golpe.items()]
        lista.sort(key=lambda p: (p[0], moves_ordem(moves, p[1])))
        nv1 = [p for p in lista if p[0] == 1]
        if len(nv1) > MAX_GOLPES_NV1:
            ## Só 4 golpes cabem no nível 1: garante um de dano entre eles (ADR-040).
            dano = [p for p in nv1 if self.golpes[p[1]]["categoria"] != "status"]
            manter = (dano[-1:] + [p for p in nv1 if p not in dano[-1:]])[:MAX_GOLPES_NV1]
            lista = [p for p in lista if p[0] != 1 or p in manter]
        return lista

    # ------------------------------------------------------------ entradas
    def montar(self):
        for num in range(1, 1026):
            cob = self.f.cobblemon[num]
            base_slug = self.f.slug_por_num[num]
            self._entrada(num, base_slug, cob, cob, "base", "", None)
            for forma in cob.get("forms", []):
                categoria = E.classificar_forma(cob, forma)
                if not categoria:
                    self.meta[base_slug]["variantes"].append(
                        {"nome": forma["name"], "aspectos": forma.get("aspects", [])}
                    )
                    continue
                chave = E.chave_forma(forma, categoria)
                slug = f"{base_slug}_{chave}"
                if slug in self.entradas:
                    slug = f"{base_slug}_{chave}_{E._norm(forma['name'])}"
                dados = {k: v for k, v in cob.items() if k not in ("forms", "riding", "preEvolution")}
                dados.update(forma)
                dados["secondaryType"] = forma.get("secondaryType")
                if "evolutions" not in forma:
                    dados["evolutions"] = []
                self._entrada(num, slug, cob, dados, categoria, chave, forma)

    def _entrada(self, num, slug, cob, dados, categoria, chave, forma):
        base_slug = self.f.slug_por_num[num]
        especie = self.f.especies[num]
        nome_base = self.f.oficial[num]["name"]
        labels = set(dados.get("labels", [])) | set(cob.get("labels", []))
        aspectos = forma.get("aspects", []) if forma else []
        regiao = chave.split("_")[0] if categoria == "regional" else ""
        spawns = self.spawns.get((self.f.cobblemon_id_por_num[num], regiao), [])
        if categoria not in ("base", "regional"):
            spawns = []
        self.meta[slug] = {
            "num": num, "base": base_slug, "categoria": categoria, "labels": labels,
            "dados": dados, "forma": forma, "spawns": spawns, "variantes": [],
            "curada": slug in self.curadas,
        }
        tipos = [dados["primaryType"]] + ([dados["secondaryType"]] if dados.get("secondaryType") else [])
        forma_nome = E.nome_forma(categoria, forma, chave) if forma else ""
        if slug in self.curadas:
            e = dict(self.curadas[slug])
        else:
            st = dados["baseStats"]
            e = {
                "num": num,
                "nome": E.nome_exibido(nome_base, categoria, forma, chave) if forma else nome_base,
                "descricao": (
                    self.textos[base_slug]["descricao"] if not forma
                    else E.descricao_forma(categoria, nome_base, tipos, forma_nome)
                ),
                "tipos": tipos,
                "base": {
                    "hp": st["hp"], "atk": st["attack"], "def": st["defence"],
                    "spa": st["special_attack"], "spd": st["special_defence"], "spe": st["speed"],
                },
                "captura": int(dados["catchRate"]),
                "xp_base": int(dados["baseExperienceYield"]),
                "crescimento": E.CRESCIMENTO[dados["experienceGroup"]],
                "raridade": "",  ## preenchida em _derivados
                "evolucoes": [],  ## preenchida em _evolucoes
                "golpes": self.learnset(dados["moves"]),
                "habitat": [],
                "periodo": "dia",
                "selvagem": False,  ## liberação por zona/insígnia vem nas frentes W6/W12
                "forma": "mega" if categoria == "mega" else ("" if not forma else chave),
                "tamanho": E._tamanho(int(dados["height"])),
                "cor": E.COR[self.f.cores[especie["color_id"]]],
                "formato": E.FORMATO.get(self.f.formatos.get(especie["shape_id"], ""), "cubo"),
                "agressivo": False,
            }
        cob_id = "cobblemon:" + self.f.cobblemon_id_por_num[num] + (
            " " + " ".join(aspectos) if aspectos else ""
        )
        riding = dados.get("riding") if forma is None or "riding" in forma else None
        e.update({
            "geracao": int(especie["generation_id"]),
            "especie_base": base_slug,
            "forma_nome": forma_nome,
            "categoria": self.textos[base_slug]["categoria"],
            "habilidades": [h.removeprefix("h:") for h in dados.get("abilities", [])],
            "altura": round(int(dados["height"]) / 10, 1),
            "peso": round(int(dados["weight"]) / 10, 1),
            "cobblemon_id": cob_id,
            "cobblemon_implementado": bool(cob.get("implemented", False)),
            "modelo": "",
            "modelo_origem": "caixa",
            "ginasios": [t for t in e["tipos"] if t in self.ginasios],
        })
        m = E.aplicar_matriz(slug, E.montaria(riding, dados), self.matriz_montarias)
        if m:
            e["montaria"] = m
        self.entradas[slug] = e

    # ------------------------------------------------------------ evoluções
    def resolver_alvo(self, resultado: str) -> str | None:
        partes = resultado.split()
        num = self.f.num_por_cobblemon_id.get(partes[0])
        if num is None:
            return None
        base = self.f.slug_por_num[num]
        tokens = set(partes[1:])
        for slug, m in self.meta.items():
            if m["num"] == num and m["forma"] is not None:
                aspectos = set(m["forma"].get("aspects", []))
                if aspectos and aspectos <= tokens:
                    return slug
        return base

    def _evolucoes(self):
        def estagio_pokeapi(num):
            anterior = self.f.especies[num]["evolves_from_species_id"]
            return 1 if not anterior else 1 + estagio_pokeapi(int(anterior))

        estagio_aprox = {self.f.slug_por_num[n]: estagio_pokeapi(n) for n in self.f.especies}
        for slug, m in self.meta.items():
            if m["curada"]:
                continue
            lista = []
            for ev in m["dados"].get("evolutions", []):
                alvo = self.resolver_alvo(ev["result"])
                if alvo is None or alvo not in self.entradas:
                    self.reg_evo.append((slug, ev["result"], "alvo inexistente → omitida"))
                    continue
                evo = self._converter(slug, alvo, ev, estagio_aprox.get(m["base"], 1))
                if evo is None:
                    continue
                if self.entradas[alvo]["selvagem"]:
                    self.reg_evo.append((slug, alvo, "alvo curado é selvagem → omitida (invariante)"))
                    continue
                if evo not in lista:  ## Alcremie/Torterra: várias variantes visuais → 1 só
                    lista.append(evo)
            self.entradas[slug]["evolucoes"] = lista

    def _converter(self, origem, alvo, ev, estagio_origem):
        reqs = ev.get("requirements", [])
        variantes = {r["variant"] for r in reqs}
        nivel = next((int(r["minLevel"]) for r in reqs if r["variant"] == "level"), 0)
        especial_padrao = NIVEL_ESPECIAL_PADRAO.get(estagio_origem, 36)

        def especial(motivo):
            valor = max(2, nivel) if nivel else especial_padrao
            for r in reqs:
                if r["variant"] == "has_move" and not nivel:
                    nv = next((p[0] for p in self.entradas[origem]["golpes"]
                               if p[1].replace("_", "") == r["move"]), 0)
                    valor = max(2, nv + 1) if nv else valor
            self.reg_evo.append((origem, alvo, f"{motivo} → especial nível {valor}"))
            return {"para": alvo, "metodo": "especial", "valor": valor}

        if ev["variant"] == "item_interact":
            item = ev.get("requiredContext", "").split(":")[-1]
            jogo = E.ITEM_DO_JOGO.get(item, "")
            extras = variantes - E.REQ_IGNORAVEIS
            if jogo in self.itens and not extras:
                return {"para": alvo, "metodo": "pedra", "valor": jogo}
            motivo = f"item '{item}' inexistente no jogo" if jogo not in self.itens else (
                "item + " + ", ".join(sorted(extras)))
            return especial(motivo)
        if ev["variant"] == "trade":
            held = next((r.get("itemCondition", "") for r in reqs if r["variant"] == "held_item"), "")
            if not held:
                return {"para": alvo, "metodo": "troca", "valor": ""}
            jogo = E.ITEM_DO_JOGO.get(held.split(":")[-1], "")
            if jogo in self.itens:
                return {"para": alvo, "metodo": "troca", "valor": jogo}
            return especial(f"troca segurando '{held}' (item inexistente)")
        ## level_up
        extras = variantes - E.REQ_IGNORAVEIS
        if extras:
            return especial("gatilho " + ", ".join(sorted(extras)))
        if "friendship" in variantes:
            periodo = next((r["range"] for r in reqs if r["variant"] == "time_range"), "")
            valor = {"day": "dia", "night": "noite"}.get(periodo, "")
            return {"para": alvo, "metodo": "amizade", "valor": valor}
        if nivel:
            if "time_range" in variantes:
                self.reg_evo.append((origem, alvo, f"nível {nivel} + horário → nivel (horário ignorado)"))
            if variantes & {"properties", "stat_compare", "stat_equal", "negate"}:
                self.reg_evo.append((origem, alvo, f"nível {nivel} com restrição "
                                     f"({', '.join(sorted(variantes & {'properties', 'stat_compare', 'stat_equal', 'negate'}))}) ignorada"))
            return {"para": alvo, "metodo": "nivel", "valor": max(2, min(100, nivel))}
        return especial("subida de nível sem nível definido")

    # ------------------------------------------------------------ derivados
    def _derivados(self):
        ## pré-evolução e estágio
        pre: dict[str, str] = {}
        for slug, e in self.entradas.items():
            for ev in e["evolucoes"]:
                pre.setdefault(ev["para"], slug)
        for slug, m in self.meta.items():
            if slug in pre or m["categoria"] not in ("base", "regional"):
                continue
            texto = m["dados"].get("preEvolution")
            if texto:
                alvo = self.resolver_alvo(texto)
                if alvo and alvo in self.entradas:
                    pre[slug] = alvo
                    continue
            esp = self.f.especies[m["num"]]
            if esp["evolves_from_species_id"] and m["categoria"] == "base":
                pre[slug] = self.f.slug_por_num[int(esp["evolves_from_species_id"])]

        def estagio(slug, visto=()):
            if slug not in pre or slug in visto:
                return 1
            return 1 + estagio(pre[slug], visto + (slug,))

        lideres = set()
        for g in self.ginasios.values():
            lideres.update(g.get("equipe", []))
            for i in g.get("intermediarios", []):
                lideres.update(s for s, _ in i.get("equipe", []))

        for slug, e in self.entradas.items():
            m = self.meta[slug]
            base_estagio_slug = slug if m["categoria"] in ("base", "regional") else m["base"]
            e["estagio"] = estagio(base_estagio_slug)
            e["pre_evolucao"] = pre.get(slug, "") if m["categoria"] in ("base", "regional") else ""
            if not m["curada"]:
                resumo = E.resumo_spawns(m["spawns"]) if m["spawns"] else None
                if resumo is None and m["categoria"] not in ("base", "regional"):
                    base_e = self.entradas[m["base"]]
                    resumo = {"habitat": list(base_e["habitat"]), "periodo": base_e["periodo"],
                              "raridade": "rara"}
                if resumo is None:
                    resumo = {
                        "habitat": [E.HABITAT_POR_TIPO.get(e["tipos"][0], "campos_dourados")],
                        "periodo": "noite" if e["tipos"][0] in ("ghost", "dark") else "dia",
                        "raridade": "rara",
                    }
                    m["habitat_por_tipo"] = True
                e["habitat"] = resumo["habitat"]
                e["periodo"] = resumo["periodo"]
                e["raridade"] = resumo["raridade"]
                if "mythical" in m["labels"]:
                    e["raridade"] = "mitica"
                elif "legendary" in m["labels"]:
                    e["raridade"] = "lendaria"
            e["variantes_visuais"] = m["variantes"]
            e["selvagem_candidato"] = bool(
                m["categoria"] in ("base", "regional")
                and e["estagio"] == 1
                and not (m["labels"] & E.LABELS_FORA_DA_NATUREZA)
                and m["spawns"]
            )
            fontes = [f"cobblemon {COBBLEMON_COMMIT} species/{self.f.cobblemon_arquivo[m['num']]}",
                      "pokemon.com/br api/pokedex (nome e número)",
                      "PokeAPI csv (geração, cor, formato, categoria)"]
            if m["curada"]:
                fontes.append("curadoria do jogo (214 originais, ADR-040)")
            else:
                fontes.append("descrição: adaptação própria (PokeAPI flavor text EN)" if m["categoria"] == "base"
                              else "descrição: texto gerado para a forma")
                fontes.append(f"cobblemon {COBBLEMON_COMMIT} spawn_pool_world (habitat/período/raridade)"
                              if m["spawns"] else "habitat derivado do tipo (sem spawn no Cobblemon)")
            fontes.append("categoria: adaptação própria (genus EN)")
            e["fontes"] = fontes
        ## disponibilidade (precisa da cadeia toda)
        disponivel: dict[str, str] = {}
        ## Selvagens liberadas por zona (W6, gerar_distribuicao.py) e modelos 3D (W3/W10).
        arq_dist = DADOS / "distribuicao.json"
        dist = json.loads(arq_dist.read_text())["especies"] if arq_dist.exists() else {}
        arq_mod = DADOS / "modelos.json"
        modelos = json.loads(arq_mod.read_text())["modelos"] if arq_mod.exists() else {}
        ## Lendários/míticos conquistáveis no Desafio Lendário (frente LENDARIOS, docs/15-LENDARIOS.md).
        arq_lend = GAME / "data/campanha/lendarios.json"
        conquistaveis = ({x["especie"] for x in json.loads(arq_lend.read_text())["entradas"]}
                         if arq_lend.exists() else set())

        def disp(slug, visto=()):
            if slug in disponivel:
                return disponivel[slug]
            e = self.entradas[slug]
            lendario = e["raridade"] in ("lendaria", "mitica")
            if e["selvagem"] or slug in dist:
                r = "selvagem"
            elif lendario:
                r = "lendario" if slug in conquistaveis else ("lider" if slug in lideres else "indisponivel")
            elif slug in pre and pre[slug] not in visto and any(
                ev["para"] == slug for ev in self.entradas[pre[slug]]["evolucoes"]
            ) and disp(pre[slug], visto + (slug,)) != "indisponivel":
                r = "evolucao"
            elif slug in lideres:
                r = "lider"
            else:
                r = "indisponivel"
            disponivel[slug] = r
            return r

        for slug, e in self.entradas.items():
            e["disponibilidade"] = disp(slug)
            m3d = modelos.get(slug)
            if m3d:
                e["modelo"] = m3d["glb"]
                ## forma sem geo própria (mega/gmax…) usa o modelo da base: conta, mas fica pendente
                e["modelo_origem"] = ("cobblemon_base" if m3d.get("forma_sem_geo")
                                      else m3d.get("origem", "cobblemon"))
            pendencia = []
            if e["modelo_origem"] == "caixa":
                pendencia.append("modelo")
            elif e["modelo_origem"] == "cobblemon_base":
                pendencia.append("modelo_da_forma")
            if e["disponibilidade"] == "indisponivel":
                pendencia.append("configuracao")
            implementado = e["modelo_origem"] in ("cobblemon", "proprio") and e["disponibilidade"] != "indisponivel"
            e["status_implementacao"] = "C" if implementado else ("B" if e["cobblemon_implementado"] else "A")
            e["pendencia"] = pendencia

        ## índice de formas
        for slug, m in self.meta.items():
            chave = str(m["num"])
            item = self.formas_idx.setdefault(chave, {"base": m["base"], "formas": []})
            if m["categoria"] != "base":
                item["formas"].append({
                    "slug": slug, "categoria": m["categoria"],
                    "forma_nome": self.entradas[slug]["forma_nome"],
                })
        for slug, m in self.meta.items():
            if m["categoria"] == "base":
                self.formas_idx[str(m["num"])]["variantes_visuais"] = len(m["variantes"])

    def sem_dano_nv1(self) -> list[str]:
        lista = []
        for slug, e in self.entradas.items():
            nv1 = [g for n, g in e["golpes"] if n <= 1]
            if not any(self.golpes[g]["categoria"] != "status" for g in nv1):
                lista.append(slug)
        return sorted(lista)

    def gerar(self) -> dict[Path, str]:
        self.montar()
        self._evolucoes()
        self._derivados()
        saidas: dict[Path, str] = {}
        por_geracao: dict[int, dict] = {g: {} for g in range(1, 10)}
        ordem = sorted(self.entradas, key=lambda s: (self.meta[s]["num"], self.meta[s]["categoria"] != "base", s))
        for slug in ordem:
            por_geracao[self.entradas[slug]["geracao"]][slug] = dict(sorted(self.entradas[slug].items()))
        for g, dados in por_geracao.items():
            saidas[DADOS / f"especies_g{g}.json"] = _json(dados)
        saidas[DADOS / "formas.json"] = _json(dict(sorted(self.formas_idx.items(), key=lambda kv: int(kv[0]))))
        saidas[DADOS / "golpes.json"] = _json(dict(sorted(classificar_go(self.golpes).items())))
        saidas.update(self.documentos())
        return saidas

    # ------------------------------------------------------------ documentos
    def contagens(self) -> dict:
        cat = Counter(m["categoria"] for m in self.meta.values())
        bases = [s for s, m in self.meta.items() if m["categoria"] == "base"]
        return {
            "A_oficiais": len({m["num"] for m in self.meta.values()}),
            "B_cobblemon_implementado": sum(1 for s in bases if self.entradas[s]["cobblemon_implementado"]),
            "C_implementado_no_jogo": sum(1 for e in self.entradas.values() if e["status_implementacao"] == "C"),
            "D_pendentes": sum(1 for e in self.entradas.values() if e["pendencia"]),
            "entradas_total": len(self.entradas),
            "formas_por_categoria": dict(sorted(cat.items())),
            "variantes_visuais": sum(len(m["variantes"]) for m in self.meta.values()),
            "golpes_antes": len(self.golpes_curados),
            "golpes_depois": len(self.golpes),
            "curadas": sum(1 for m in self.meta.values() if m["curada"]),
            "selvagem_true": sum(1 for e in self.entradas.values() if e["selvagem"]),
            "selvagem_candidato": sum(1 for e in self.entradas.values() if e["selvagem_candidato"]),
            "com_montaria": sum(1 for e in self.entradas.values() if "montaria" in e),
            "montaria_bases": sum(1 for s in bases if "montaria" in self.entradas[s]),
            "disponibilidade": dict(sorted(Counter(e["disponibilidade"] for e in self.entradas.values()).items())),
            "metodos_evolucao": dict(sorted(Counter(ev["metodo"] for e in self.entradas.values() for ev in e["evolucoes"]).items())),
            "habitat_por_tipo": sum(1 for m in self.meta.values() if m.get("habitat_por_tipo")),
            "sem_golpe_de_dano_nv1": len(self.sem_dano_nv1()),
        }

    def documentos(self) -> dict[Path, str]:
        docs = REPO / "docs/pesquisa"
        c = self.contagens()
        linhas = ["# Catálogo Pokémon — contagens reais", "",
                  "Gerado por `game/tools/pokemon/gerar_catalogo.py` (não editar à mão). "
                  f"Fontes: Cobblemon `{COBBLEMON_COMMIT}`, pokemon.com/br (API pokedex), PokeAPI CSV.", "",
                  "| Medida | Valor |", "|---|---|"]
        rotulos = {
            "A_oficiais": "A — oficiais (números distintos, pokemon.com)",
            "B_cobblemon_implementado": "B — espécies `implemented` no Cobblemon",
            "C_implementado_no_jogo": "C — implementadas no jogo (modelo ≠ caixa)",
            "D_pendentes": "D — entradas com pendência",
            "entradas_total": "Entradas no catálogo (espécies + formas)",
            "variantes_visuais": "Formas só visuais (em `variantes_visuais`)",
            "golpes_antes": "Golpes antes", "golpes_depois": "Golpes depois",
            "curadas": "Espécies curadas preservadas",
            "selvagem_true": "`selvagem: true` (só as curadas)",
            "selvagem_candidato": "`selvagem_candidato: true`",
            "com_montaria": "Entradas com `montaria`",
            "montaria_bases": "Espécies-base com `montaria`",
            "habitat_por_tipo": "Novas sem spawn no Cobblemon (habitat pelo tipo)",
            "sem_golpe_de_dano_nv1": "Sem golpe de dano no nível 1 (lista aceita no teste)",
        }
        for k, rot in rotulos.items():
            linhas.append(f"| {rot} | {c[k]} |")
        linhas += ["", "## Entradas por categoria de forma", ""]
        linhas += [f"- {k}: {v}" for k, v in c["formas_por_categoria"].items()]
        linhas += ["", "## Disponibilidade", ""] + [f"- {k}: {v}" for k, v in c["disponibilidade"].items()]
        linhas += ["", "## Métodos de evolução", ""] + [f"- {k}: {v}" for k, v in c["metodos_evolucao"].items()]
        linhas += ["", "## Status de implementação (por entrada)", "",
                   "`status_implementacao` guarda a categoria mais alta alcançada: `A` só oficial, "
                   "`B` também no Cobblemon, `C` implementada no jogo. `D` (pendente) = `pendencia` não vazia "
                   "(`modelo`, `modelo_da_forma`, `configuracao`).", "",
                   "## Sem golpe de dano no nível 1", "",
                   "Ficam com Struggle do motor; o teste aceita esta lista explícita:", "",
                   ", ".join(f"`{s}`" for s in self.sem_dano_nv1()), ""]
        saidas = {docs / "catalogo_contagens.md": "\n".join(linhas)}

        g = ["# Mapeamento de golpes para o motor (ADR-040)", "",
             "Gerado por `gerar_catalogo.py`. Os 309 golpes curados ficaram intactos; os novos vêm de "
             "PokeAPI `moves.csv` + `move_meta*.csv` e entram só se aparecem em algum learnset do Cobblemon.", "",
             "Nomes: não há fonte PT-BR de nomes de golpes (PokeAPI sem `pt-br`; pokemon.com/br sem lista de golpes) → "
             "nome oficial em inglês, como os curados.", "",
             "Regras automáticas: condição → `queimar|paralisar|congelar|dormir|envenenar|confundir` "
             "(Toxic/Poison Fang/Malignant Chain → `envenenar_grave`; Yawn → `dormir`); dreno → `drenar`; "
             "recuo/cura negativa → `dano_proprio`; cura → `cura`; crítico alto → `critico_alto`; 2 acertos → "
             "`dois_golpes`; 2–5 → `multiplos_golpes`; flinch → `recuo`; mudanças de atributo → "
             "`proprio:`/`alvo:<stat>:±n`; clima → `clima:sol|chuva|areia|neve`; Protect e afins → `protecao`; "
             "U-turn/Volt Switch/Flip Turn/Parting Shot/Teleport/Shed Tail → `troca_saida`; dano fixo "
             "(Seismic Toss, Night Shade, Dragon Rage, Super Fang…) → `dano_nivel`.", "",
             "## Aproximações registradas", "", "| Golpe | Aproximação |", "|---|---|"]
        for gid, motivo in sorted(set(self.reg_golpes)):
            g.append(f"| `{gid}` | {motivo} |")
        g += ["", "## Golpes de learnset sem correspondência na PokeAPI (ignorados)", ""]
        g += [f"- `{k}` ({v} ocorrências)" for k, v in sorted(self.reg_golpes_ausentes.items())]
        saidas[docs / "mapeamento_golpes.md"] = "\n".join(g) + "\n"

        v = ["# Evoluções especiais e adaptadas", "",
             "Gerado por `gerar_catalogo.py`. Conversão Cobblemon → motor: `level_up`+nível → `nivel`; "
             "`item_interact` com item que já existe em `data/items` → `pedra`; `trade` → `troca`; "
             "`friendship` → `amizade`. Gatilhos sem equivalente (bioma, golpe conhecido, membro da equipe, "
             "clima, lua, distância, item segurado, item inexistente, derrotas, dano sofrido…) → `especial` "
             "com nível (o do requisito; sem nível: golpe exigido → nível em que aprende + 1; senão 20 "
             "para 1º estágio e 36 para 2º). As 214 curadas mantêm as evoluções originais.", "",
             "| Origem | Alvo | Decisão |", "|---|---|---|"]
        for origem, alvo, motivo in sorted(set(self.reg_evo)):
            v.append(f"| `{origem}` | `{alvo}` | {motivo} |")
        saidas[docs / "evolucoes_especiais.md"] = "\n".join(v) + "\n"
        return saidas


def moves_ordem(moves: list[str], gid: str) -> int:
    alvo = gid.replace("_", "")
    for i, item in enumerate(moves):
        if item.split(":", 1)[-1] == alvo:
            return i
    return len(moves)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--fontes", type=Path, default=FONTES_PADRAO)
    p.add_argument("--verificar", action="store_true")
    args = p.parse_args()
    gerador = Gerador(Fontes(args.fontes))
    saidas = gerador.gerar()
    divergentes = []
    for caminho, texto in saidas.items():
        atual = caminho.read_text(encoding="utf-8") if caminho.exists() else None
        if atual != texto:
            divergentes.append(caminho)
            if not args.verificar:
                caminho.parent.mkdir(parents=True, exist_ok=True)
                caminho.write_text(texto, encoding="utf-8")
    print(json.dumps(gerador.contagens(), ensure_ascii=False, indent=1))
    if args.verificar:
        for caminho in divergentes:
            print(f"DIVERGE: {caminho.relative_to(REPO)}")
        print("OK: catálogo em dia" if not divergentes else f"FALHA: {len(divergentes)} arquivo(s) divergem")
        return 1 if divergentes else 0
    print(f"escritos: {len(divergentes)} de {len(saidas)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
