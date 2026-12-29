extends GutTest
## F-036 (Consolidação 2): os 17 ginásios monumentais e o portal temático no
## MUNDO REAL (sem MundoTeste). Normal fica como está (referência protegida);
## o Pedra monumental substitui o pequeno do vale/zona 2 (decisão C10). Em cada
## uma das 18 zonas: ginásio certo na origem certa da faixa nova, líder
## alcançável a pé com os portões abertos (e atrás deles com eles fechados),
## nenhum NPC fora de sala, portal no muro sem tocar o prédio nem o vão do
## portão.

const SEMENTES: Array[int] = [1234, 20261108]
const PASTA_MONUMENTAL: String = "res://data/campanha/monumentais/ginasio_%s.json"
## Intermediários que só se alcançam com a plataforma móvel do percurso (M2:
## elevador, barco, esteira), que a busca a pé não conhece; os testes de tema
## de cada tipo provam o caminho com a plataforma.
const SO_COM_PLATAFORMA: Dictionary = {
	"flying": "flying_clara", "dragon": "dragon_renata", "steel": "steel_vera"
}
const TIPOS_NOVOS: Array[String] = [
	"rock",
	"water",
	"electric",
	"fire",
	"grass",
	"flying",
	"ice",
	"bug",
	"ground",
	"psychic",
	"ghost",
	"dragon",
	"dark",
	"fairy",
	"fighting",
	"poison",
	"steel",
]


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	MundoTeste.definir("")
	Zonas.usar_geometria(0)
	PlantaGinasio.limpar_caches()


func after_each() -> void:
	Zonas.fixar_semente(-1)
	Zonas.usar_geometria(0)
	MundoTeste.definir("")
	PlantaGinasio.limpar_caches()
	GameState.reiniciar_para_novo_jogo()


func _usar(semente: int) -> void:
	GameState.seed_atual = semente
	GameState.campanha.iniciar(Campanha.FACIL, semente)
	PlantaGinasio.limpar_caches()


func _json(caminho: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(caminho))


func _perto(alcance: Dictionary, pos: Array, altura: int) -> bool:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				if alcance.has(Vector3i(int(pos[0]) + dx, altura + dy, int(pos[1]) + dz)):
					return true
	return false


func test_implantado_no_mundo_real_e_o_normal_nao_muda() -> void:
	assert_true(Zonas.monumental_implantado())
	assert_eq(
		JSON.stringify(PlantaGinasio.config("normal")),
		JSON.stringify(_json(PlantaGinasio.PASTA % "normal")),
		"Normal continua o JSON protegido"
	)
	assert_false(PlantaGinasio.e_monumental("normal"))
	for tipo: String in TIPOS_NOVOS:
		var c := PlantaGinasio.config(tipo)
		var mono := _json(PASTA_MONUMENTAL % tipo)
		assert_eq(Vector2i(int(c["largura"]), int(c["profundidade"])), Vector2i(119, 182), tipo)
		assert_eq((c["ambientes"] as Array).size(), (mono["ambientes"] as Array).size(), tipo)
		assert_false(c.has("mundo_teste"), "%s não é do mundo de teste" % tipo)
		assert_true(c.has("npcs") and c.has("laboratorio"), "%s: NPCs e laboratório" % tipo)
		for a: Dictionary in c["ambientes"]:
			assert_ne(String(a["tipo"]), "portal_zona", "%s: portal não fica na planta" % tipo)


func test_o_mundo_de_teste_e_a_geometria_antiga_nao_implantam() -> void:
	MundoTeste.definir("fire")
	assert_false(Zonas.monumental_implantado(), "mundo de teste")
	assert_eq(PlantaGinasio.tamanho("water"), Vector2i(41, 70), "molde antigo na zona")
	MundoTeste.definir("")
	assert_true(Zonas.monumental_implantado())
	Zonas.usar_geometria(2)
	assert_false(Zonas.monumental_implantado(), "geometria antiga")
	assert_eq(PlantaGinasio.tamanho("water"), Vector2i(41, 70))
	assert_eq(PlantaGinasio.tamanho("rock"), Vector2i(27, 36), "Pedra pequeno")
	Zonas.usar_geometria(0)
	assert_eq(PlantaGinasio.tamanho("rock"), Vector2i(119, 182), "Pedra monumental volta")


func test_origem_certa_nas_18_zonas() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		assert_eq(PlantaGinasio.origem("normal"), Vector2i(5, 85), "Normal no vale")
		for tipo: String in TIPOS_NOVOS:
			var zona := Zonas.zona_do_tipo(tipo)
			assert_gte(zona, 2, tipo)
			var o := PlantaGinasio.origem(tipo)
			assert_eq(o, Zonas.origem_monumental(zona), "%s zona %d" % [tipo, zona])
			var faixa := Zonas.faixa_nova(zona)
			assert_eq(o.y, faixa.x + 16, "%s 16 ao sul do muro norte" % tipo)
			assert_lt(o.y + 181 + 8, Zonas.z_costura(zona) + 1, "%s cabe até a costura" % tipo)
			var area := PlantaGinasio.area_com_margem(tipo)
			assert_gte(area.position.y, faixa.x, "%s: rampa dentro da zona" % tipo)
			assert_lte(area.end.y, Zonas.z_costura(zona), "%s: rampa antes da costura" % tipo)
		assert_eq(PlantaGinasio.origem("rock"), Vector2i(5, -240), "Pedra substitui o pequeno")


func test_lider_alcancavel_a_pe_e_atras_dos_portoes() -> void:
	_usar(SEMENTES[0])
	var tipos: Array[String] = ["normal"]
	tipos.append_array(TIPOS_NOVOS)
	for tipo: String in tipos:
		var c := PlantaGinasio.config(tipo)
		var abertos: Array = []
		for portao: Dictionary in PlantaGinasio.portoes(tipo):
			abertos.append(portao["abre"])
		var todos := PlantaGinasio.alcancaveis(tipo, abertos)
		var fechado := PlantaGinasio.alcancaveis(tipo, [])
		var lider := 0
		for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, tipo):
			var altura := int(cfg.get("altura", 0))
			if SO_COM_PLATAFORMA.get(tipo, "") != String(cfg["id"]):
				assert_true(_perto(todos, cfg["pos"], altura), "%s alcançável" % cfg["id"])
			if String(cfg.get("arena", "")) == "ginasio_" + tipo:
				lider += 1
				assert_false(_perto(fechado, cfg["pos"], altura), "%s atrás dos portões" % tipo)
			if bool(cfg.get("cura", false)) or bool(cfg.get("laboratorio", false)):
				assert_true(_perto(fechado, cfg["pos"], altura), "%s sem portão" % cfg["id"])
		assert_eq(lider, 1, "%s tem um líder" % tipo)
		assert_ne(PlantaGinasio.lugar_da_enfermeira(tipo), Vector3i(-1, -1, -1), tipo)


func test_nenhum_npc_fora_de_sala() -> void:
	_usar(SEMENTES[0])
	for tipo: String in TIPOS_NOVOS:
		var c := PlantaGinasio.config(tipo)
		var chao: Dictionary = {}
		for b: Dictionary in PlantaGinasio.blocos(tipo):
			chao[b["pos"]] = int(b["id"])
		for cfg: Dictionary in GinasioFisico.npcs_da_planta(c, tipo):
			var x := int(cfg["pos"][0])
			var z := int(cfg["pos"][1])
			var altura := int(cfg.get("altura", 0))
			var em_sala := false
			for a: Dictionary in c["ambientes"]:
				if GinasioMonumental.ret(a).has_point(Vector2i(x, z)):
					em_sala = true
			assert_true(em_sala, "%s dentro de um ambiente" % cfg["id"])
			assert_true(chao.has(Vector3i(x, altura, z)), "%s sobre piso" % cfg["id"])
			assert_false(chao.has(Vector3i(x, altura + 1, z)), "%s livre (1)" % cfg["id"])
			assert_false(chao.has(Vector3i(x, altura + 2, z)), "%s livre (2)" % cfg["id"])
			assert_between(x, 0, 118, "%s dentro do prédio (x)" % cfg["id"])
			assert_between(z, 0, 181, "%s dentro do prédio (z)" % cfg["id"])


func test_portal_no_muro_sem_tocar_predio_nem_portao() -> void:
	for semente: int in SEMENTES:
		_usar(semente)
		var faixa: Array = Zonas.divisa()["portao_x"]
		for n in range(1, PortalZona.ULTIMO_MURO + 1):
			assert_true(PortalZona.tem_no_muro(n), "muro %d tem portal" % n)
			assert_eq(PortalZona.tipo_do_muro(n), Zonas.tipo_da_zona(n + 1))
			var area := PortalZona.area_no_muro(n)
			var z_muro := Zonas.z_da_divisa(n)
			assert_true(area.has_point(Vector2i(63, z_muro)), "muro %d: portal sobre o muro" % n)
			assert_eq(area.position.x + 5, int(faixa[0]), "vão sobre o portão do muro %d" % n)
			var pecas := PortalZona.blocos_do_muro(n)
			assert_gt(pecas.size(), 100, "portal %d tem peças" % n)
			var grande := area.grow(PortalZona.FOLGA_PECAS)
			for tipo: String in PlantaGinasio.FISICOS:
				var o := PlantaGinasio.origem(tipo)
				var predio := Rect2i(o, PlantaGinasio.tamanho(tipo))
				assert_false(predio.intersects(grande), "portal %d longe do prédio %s" % [n, tipo])
				assert_false(
					PlantaGinasio.area_com_margem(tipo).intersects(area),
					"portal %d fora da rampa de %s" % [n, tipo]
				)
			var vao := Zonas.celulas_portao(0, n)
			for celula: Vector3i in vao:
				assert_false(pecas.has(celula), "vão do portão %d livre" % n)
			var emblema := 0
			for p: Vector3i in pecas:
				if p.y == 8 and p.z != z_muro:
					emblema += 1
				assert_true(
					grande.has_point(Vector2i(p.x, p.z)), "peça do portal %d na área: %s" % [n, p]
				)
			assert_gt(emblema, 0, "emblema do portal %d" % n)


func test_portal_gerado_no_mundo() -> void:
	## Três muros em três zonas: as peças do portal nos chunks gerados e o
	## portão do mundo intacto (fechado) no vão.
	_usar(SEMENTES[0])
	var gerador := WorldGenerator.new(SEMENTES[0])
	var nivel := gerador.nivel_do_vilarejo()
	for n: int in [1, 5, 17]:
		var pecas := PortalZona.blocos_do_muro(n)
		var z_muro := Zonas.z_da_divisa(n)
		var cfg := Zonas.divisa_n(n)
		var conferidos := 0
		var portoes := 0
		for cx in range(3, 5):
			for cz in range(floori(float(z_muro) / 16.0) - 1, floori(float(z_muro) / 16.0) + 2):
				var chunk := gerador.gerar_chunk(cx, cz)
				for p: Vector3i in pecas:
					var lx := p.x - cx * ChunkData.SIZE_H
					var lz := p.z - cz * ChunkData.SIZE_H
					if lx < 0 or lx >= ChunkData.SIZE_H or lz < 0 or lz >= ChunkData.SIZE_H:
						continue
					assert_eq(chunk.get_block(lx, nivel + p.y, lz), int(pecas[p]), "peça %s" % [p])
					conferidos += 1
				var lz_muro := z_muro - cz * ChunkData.SIZE_H
				if lz_muro < 0 or lz_muro >= ChunkData.SIZE_H:
					continue
				for x in range(61, 66):
					var lx := x - cx * ChunkData.SIZE_H
					if lx < 0 or lx >= ChunkData.SIZE_H:
						continue
					for y in range(1, 5):
						assert_eq(
							chunk.get_block(lx, nivel + y, lz_muro),
							int(cfg["bloco_portao"]),
							"portão %d fechado no vão (%d,%d)" % [n, x, y]
						)
						portoes += 1
		assert_eq(conferidos, pecas.size(), "muro %d: todas as peças nos chunks" % n)
		assert_eq(portoes, 20, "muro %d: 5 x 4 células do vão" % n)


func test_save_real_nao_perde_nada_e_so_toca_o_portal_do_vale() -> void:
	## Recorte do save real (só posições): a migração mantém as 450 edições e os
	## 13 baús; o que cai na guarita do portal vai para o relatório. Os prédios
	## monumentais ficam na faixa nova, que o mundo antigo não tinha.
	var d: Dictionary = _json("res://tests/fixtures/save_f015_mundo.json")
	var r := MigracaoSave.v2_para_v3(d)
	assert_true(r["ok"], str(r["erros"]))
	assert_eq(int(r["perdas"]), 0)
	var novo: Dictionary = r["dados"]
	assert_gte(
		(novo["delta_blocos"] as Dictionary).size(), (d["delta_blocos"] as Dictionary).size()
	)
	assert_eq((novo["baus"] as Dictionary).size(), (d["baus"] as Dictionary).size())
	var rel: Dictionary = r["relatorio_predios"]
	assert_eq((rel["portais_baus"] as Array).size(), 0, "nenhum baú sob portal")
	var vale := PortalZona.area_no_muro(1).grow(PortalZona.FOLGA_PECAS)
	assert_gt((rel["portais_edicoes"] as Array).size(), 0, "as aberturas do portão do vale")
	for chave: String in rel["portais_edicoes"]:
		var p: Vector3i = MigracaoSave.chave_para_posicao(chave)
		assert_true(vale.has_point(Vector2i(p.x, p.z)), "só o portal do vale: %s" % chave)
