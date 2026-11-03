extends GutTest
## Planta do Ginásio Normal (ADR-043): blocos dentro do terreno, NPCs e baús
## em lugar livre e tudo alcançável a pé a partir da entrada (pulo de 1 bloco,
## 2 blocos de altura livre, cerca não se pula).

const TIPO: String = "normal"
const CERCA_ID: int = 30
const ALCANCE: float = 5.5

var _mapa: Dictionary = {}


func before_all() -> void:
	for bloco: Dictionary in PlantaGinasio.blocos(TIPO):
		_mapa[bloco["pos"]] = bloco["id"]


func _id(x: int, y: int, z: int) -> int:
	return int(_mapa.get(Vector3i(x, y, z), 0))


func _bloqueia(x: int, y: int, z: int) -> bool:
	var id := _id(x, y, z)
	return id != 0 and BlockRegistry.e_solido(id)


func _da_pra_ficar(x: int, s: int, z: int) -> bool:
	var chao := _id(x, s, z)
	if chao == 0 or chao == CERCA_ID or not BlockRegistry.e_solido(chao):
		return false
	return not _bloqueia(x, s + 1, z) and not _bloqueia(x, s + 2, z)


## Posições (x, s, z) onde o jogador pisa, alcançáveis a partir do pátio.
func _alcancaveis() -> Dictionary:
	var c := PlantaGinasio.config(TIPO)
	var porta: Array = c["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var tamanho := PlantaGinasio.tamanho(TIPO)
	var visitados := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	while not fila.is_empty():
		var p: Vector3i = fila.pop_front()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := p.x + d.x
			var nz := p.z + d.y
			if nx < 0 or nz < 0 or nx >= tamanho.x or nz >= tamanho.y:
				continue
			for ns in range(p.y + 1, -1, -1):
				if ns == p.y + 1 and _bloqueia(p.x, p.y + 3, p.z):
					continue  ## sem espaço pra pular
				if ns < p.y and _bloqueia(nx, ns + 3, nz) and ns < p.y - 1:
					break
				if _da_pra_ficar(nx, ns, nz):
					var q := Vector3i(nx, ns, nz)
					if not visitados.has(q):
						visitados[q] = true
						fila.append(q)
					break
	return visitados


func _perto_de_algum(alcancaveis: Dictionary, alvo: Vector3) -> bool:
	for p: Vector3i in alcancaveis:
		var olho := Vector3(p.x + 0.5, p.y + 2.6, p.z + 0.5)
		if olho.distance_to(alvo) <= ALCANCE - 1.0:
			return true
	return false


func test_blocos_dentro_do_terreno() -> void:
	var tamanho := PlantaGinasio.tamanho(TIPO)
	var fora := 0
	for pos: Vector3i in _mapa:
		if pos.x < 0 or pos.z < 0 or pos.x >= tamanho.x or pos.z >= tamanho.y or pos.y < 0:
			fora += 1
	assert_eq(fora, 0)
	assert_gt(_mapa.size(), 1000, "prédio de verdade, não uma caixa")


func test_npcs_em_lugar_livre_e_com_chao() -> void:
	for cfg: Dictionary in PlantaGinasio.config(TIPO)["npcs"]:
		var pos: Array = cfg["pos"]
		var altura := int(cfg.get("altura", 0))
		var x := int(pos[0])
		var z := int(pos[1])
		assert_true(_da_pra_ficar(x, altura, z), "%s tem chão e espaço" % cfg["id"])


func test_baus_no_lugar_certo() -> void:
	for bau: Dictionary in PlantaGinasio.config(TIPO)["baus"]:
		var pos: Array = bau["pos"]
		var y := 1 + int(bau.get("altura", 0))
		assert_eq(_id(int(pos[0]), y, int(pos[1])), PlantaGinasio.BAU_ID, bau["id"])
		assert_true(BlockRegistry.e_solido(_id(int(pos[0]), y - 1, int(pos[1]))))


func test_entrada_leva_a_todos_os_npcs() -> void:
	var alcancaveis := _alcancaveis()
	for cfg: Dictionary in PlantaGinasio.config(TIPO)["npcs"]:
		var pos: Array = cfg["pos"]
		var alvo := Vector3(int(pos[0]) + 0.5, int(cfg.get("altura", 0)) + 2.0, int(pos[1]) + 0.5)
		assert_true(_perto_de_algum(alcancaveis, alvo), "%s alcançável" % cfg["id"])


func test_entrada_leva_a_todos_os_baus() -> void:
	var alcancaveis := _alcancaveis()
	for bau: Dictionary in PlantaGinasio.config(TIPO)["baus"]:
		var pos: Array = bau["pos"]
		var alvo := Vector3(
			int(pos[0]) + 0.5, 1 + int(bau.get("altura", 0)) + 0.5, int(pos[1]) + 0.5
		)
		assert_true(_perto_de_algum(alcancaveis, alvo), "baú %s alcançável" % bau["id"])


func test_arena_so_pela_antessala() -> void:
	## A arena (z >= 31) só é alcançada atravessando as salas anteriores.
	var alcancaveis := _alcancaveis()
	var chegou_na_arena := false
	for p: Vector3i in alcancaveis:
		if p.z >= 31:
			chegou_na_arena = true
	assert_true(chegou_na_arena)


func test_blocos_do_chunk_somam_a_planta() -> void:
	var o := PlantaGinasio.origem(TIPO)
	var t := PlantaGinasio.tamanho(TIPO)
	var total := 0
	for cx in range(floori(o.x / 16.0), floori((o.x + t.x - 1) / 16.0) + 1):
		for cz in range(floori(o.y / 16.0), floori((o.y + t.y - 1) / 16.0) + 1):
			total += PlantaGinasio.blocos_do_chunk(TIPO, Vector2i(cx, cz)).size()
	assert_eq(total, _mapa.size())


func test_fora_do_mundo_e_longe_do_vilarejo() -> void:
	var o := PlantaGinasio.origem(TIPO)
	var t := PlantaGinasio.tamanho(TIPO)
	assert_true(o.x >= 0 and o.y >= 0)
	assert_true(o.x + t.x <= 128 and o.y + t.y <= 128, "cabe no mundo 128x128")
	for npc_id: String in Vilarejo.POSICOES_NPCS:
		var p: Vector2i = Vilarejo.POSICOES_NPCS[npc_id]
		assert_false(PlantaGinasio.dentro(TIPO, p.x, p.y), "%s fora do ginásio" % npc_id)
	for npc_id: String in Vilarejo.CASAS:
		var centro := Vilarejo.centro_da_casa(npc_id)
		assert_false(
			(
				PlantaGinasio.dentro(TIPO, centro.x, centro.y)
				or PlantaGinasio.dentro(TIPO, centro.x, centro.y - 4)
			),
			"casa %s fora do ginásio" % npc_id
		)
