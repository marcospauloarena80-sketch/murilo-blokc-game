#!/usr/bin/env python3
"""Testes do gerador de ginásios monumentais (F-009). Uso (de game/):
python3 -m unittest tools/campanha/test_gerar_ginasios_monumentais.py
"""
import hashlib
import io
import json
import os
import sys
import unittest
from contextlib import redirect_stderr

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gerar_ginasios_monumentais as g  # noqa: E402

NORMAL = os.path.join(g.CAMPANHA, "ginasio_normal.json")
SHA_NORMAL = "88686841fc0d68adab58cf94aa6dee01994b56ac3fef2cecd473b4a5c7f07d6a"


def sha(caminho):
    with open(caminho, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


class TestRecusaONormal(unittest.TestCase):
    def test_recusa_o_tipo_normal(self):
        with self.assertRaises(g.Recusa):
            g.conferir_tipo("normal")
        with redirect_stderr(io.StringIO()):
            self.assertEqual(g.main(["normal"]), 2)
        self.assertEqual(sha(NORMAL), SHA_NORMAL)

    def test_recusa_escrever_fora_da_pasta_de_saida(self):
        with self.assertRaises(g.Recusa):
            g.escrever(NORMAL, {})
        with self.assertRaises(g.Recusa):
            g.escrever(os.path.join(g.CAMPANHA, "ginasio_fire.json"), {})
        with self.assertRaises(g.Recusa):
            g.escrever(os.path.join(g.PASTA_SAIDA, "ginasio_normal.json"), {})
        self.assertEqual(sha(NORMAL), SHA_NORMAL)

    def test_tipo_desconhecido(self):
        with self.assertRaises(g.Recusa):
            g.conferir_tipo("sombra")


class TestGeracao(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.normal = g.ler(NORMAL)

    def _gerar(self, tipo):
        tema = g.ler(os.path.join(g.PASTA_TEMAS, "%s.json" % tipo))
        jornada = g.ler(os.path.join(g.CAMPANHA, "ginasio_%s.json" % tipo))
        return g.gerar(tipo, self.normal, tema, jornada), jornada

    def test_dezessete_temas_esqueleto(self):
        self.assertEqual(len(g.TIPOS), 17)
        for tipo in g.TIPOS:
            t = g.ler(os.path.join(g.PASTA_TEMAS, "%s.json" % tipo))
            self.assertEqual(t["tipo"], tipo)
            self.assertIn("tema", t)
            self.assertEqual(t["tema"]["tipo"], tipo)
            sem = tipo in ("ice", "bug", "ground")
            self.assertEqual(t["sem_referencia"], sem, tipo)
            if not sem:
                self.assertGreater(len(t["paleta_prancha"]), 0, tipo)
                self.assertGreater(len(t["blocos_sugeridos"]), 0, tipo)

    def test_traçado_do_normal_e_dados_da_jornada(self):
        for tipo in g.TIPOS:
            c, jornada = self._gerar(tipo)
            self.assertEqual(c["tipo"], tipo)
            self.assertNotIn("origem", c)
            self.assertEqual(c["largura"], self.normal["largura"])
            self.assertEqual(c["profundidade"], self.normal["profundidade"])
            tema = g.ler(os.path.join(g.PASTA_TEMAS, "%s.json" % tipo))
            novos = {n["ambiente"]["tipo"] for n in g.ajustes_do_tema(tema).get("novos", [])}
            self.assertEqual(
                [(a["tipo"], a["x"], a["z"]) for a in c["ambientes"] if a["tipo"] not in novos],
                [(a["tipo"], a["x"], a["z"]) for a in self.normal["ambientes"]],
            )
            ids_jornada = {n["id"] for n in jornada["npcs"]}
            self.assertEqual({n["id"] for n in c["npcs"]}, ids_jornada, tipo)
            arenas = {n.get("arena") for n in jornada["npcs"] if n.get("arena")}
            for p in c["portoes"]:
                self.assertIn(p["abre"], arenas, tipo)
            batalhas = [a["batalha"]["arena"] for a in c["ambientes"] if "batalha" in a]
            self.assertEqual(batalhas, ["ginasio_%s" % tipo])
            self.assertFalse(any(b["id"].startswith("normal_") for b in c["baus"]))
            self.assertIn("laboratorio", c)
            self.assertEqual(c["tema"]["tipo"], tipo)
            self.assertNotIn("Normal", json.dumps(c["placas"], ensure_ascii=False))

    def test_modelos_aprovados_por_papel(self):
        for tipo in g.TIPOS:
            c, jornada = self._gerar(tipo)
            por_id = {n["id"]: n for n in jornada["npcs"]}
            for n in c["npcs"]:
                if por_id[n["id"]].get("modelo"):
                    self.assertEqual(n["modelo"], por_id[n["id"]]["modelo"])
                elif n.get("cura"):
                    self.assertEqual(n["modelo"], g.MODELO_PAPEL["enfermeira"])
                elif n.get("loja"):
                    self.assertEqual(n["modelo"], g.MODELO_PAPEL["vendedor"])
                elif not n.get("arena"):
                    self.assertEqual(n["modelo"], g.MODELO_PAPEL["recepcao"])
            self.assertEqual(c["laboratorio"]["modelo"], g.MODELO_PAPEL["laboratorio"])

    def test_g001_treinadores_com_modelo_e_lider_sem_modelo_novo(self):
        for tipo in g.TIPOS:
            c, jornada = self._gerar(tipo)
            por_id = {n["id"]: n for n in jornada["npcs"]}
            treinadores = [n for n in c["npcs"] if n.get("arena") and n["arena"] != "ginasio_" + tipo]
            self.assertEqual(len(treinadores), 2, tipo)
            for n, papel in zip(treinadores, ["treinador1", "treinador2"]):
                esperado = por_id[n["id"]].get("modelo") or g.MODELO_PAPEL[papel]
                self.assertEqual(n["modelo"], esperado, tipo)
            lider = [n for n in c["npcs"] if n.get("arena") == "ginasio_" + tipo][0]
            self.assertEqual(lider.get("modelo"), por_id[lider["id"]].get("modelo"), tipo)

    def test_saidas_gravadas_iguais_ao_gerador(self):
        for tipo in g.TIPOS:
            c, _ = self._gerar(tipo)
            gravado = g.ler(os.path.join(g.PASTA_SAIDA, "ginasio_%s.json" % tipo))
            self.assertEqual(gravado, c, tipo)
        self.assertFalse(os.path.exists(os.path.join(g.PASTA_SAIDA, "ginasio_normal.json")))



class TestAjustesDosAmbientes(unittest.TestCase):
    """Parte 3 do F0a (pedidos dos pilotos): o tema ajusta os ambientes do traçado
    no próprio JSON gerado (M1 do Fogo; M3 da Planta sem plataformas móveis)."""

    @classmethod
    def setUpClass(cls):
        cls.normal = g.ler(NORMAL)

    def _gerar(self, tipo):
        tema = g.ler(os.path.join(g.PASTA_TEMAS, "%s.json" % tipo))
        jornada = g.ler(os.path.join(g.CAMPANHA, "ginasio_%s.json" % tipo))
        return g.gerar(tipo, self.normal, tema, jornada)

    def _ambiente(self, c, tipo):
        return [a for a in c["ambientes"] if a["tipo"] == tipo]

    def test_aplicar_ajustes_mescla_remove_e_insere(self):
        ambientes = [
            {"tipo": "hall", "x": [0, 1], "z": [0, 1]},
            {"tipo": "percurso", "x": [2, 3], "z": [0, 1], "moveis": [1], "piscinas": [2], "a": 1},
        ]
        ajustes = {
            "_leia": "ignorado",
            "percurso": {"moveis": None, "piscinas": None, "b": {"perigo": [72.0, 103]}},
            "novos": [{"antes_de": "percurso", "ambiente": {"tipo": "extra", "x": [0, 0], "z": [0, 0]}}],
        }
        saida = g.aplicar_ajustes(ambientes, ajustes)
        self.assertEqual([a["tipo"] for a in saida], ["hall", "extra", "percurso"])
        p = saida[2]
        self.assertNotIn("moveis", p)
        self.assertNotIn("piscinas", p)
        self.assertEqual(p["a"], 1)
        self.assertEqual(p["b"]["perigo"], [72, 103])
        self.assertTrue(all(isinstance(i, int) for i in p["b"]["perigo"]))
        ## idempotente: aplicar de novo não duplica o ambiente novo
        self.assertEqual([a["tipo"] for a in g.aplicar_ajustes(saida, ajustes)], ["hall", "extra", "percurso"])

    def test_m1_do_fogo_vai_para_o_json_gerado(self):
        c = self._gerar("fire")
        self.assertNotIn("ajustes_ambientes", c["tema"])
        tipos = [a["tipo"] for a in c["ambientes"]]
        self.assertLess(tipos.index("retorno_percurso"), tipos.index("percurso"))
        com_retorno = [a for a in c["ambientes"] if "piso_de_retorno" in a]
        self.assertEqual(len(com_retorno), 2)
        for a in com_retorno:
            self.assertIn(72, a["piso_de_retorno"]["perigo"])
            self.assertIn(103, a["piso_de_retorno"]["perigo"])

    def test_m3_da_planta_sem_plataformas_moveis(self):
        c = self._gerar("grass")
        (percurso,) = self._ambiente(c, "percurso")
        self.assertNotIn("moveis", percurso)
        self.assertNotIn("piscinas", percurso)
        ## o Normal lido continua com as dele (o gerador trabalha numa cópia)
        (normal,) = self._ambiente(self.normal, "percurso")
        self.assertIn("moveis", normal)
        self.assertIn("piscinas", normal)
        self.assertEqual(sha(NORMAL), SHA_NORMAL)


if __name__ == "__main__":
    unittest.main()
