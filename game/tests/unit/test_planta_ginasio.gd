extends GutTest
## Plantas dos ginásios físicos (ADR-043, ADR-044): blocos dentro do terreno,
## NPCs e baús em lugar livre, tudo alcançável a pé da entrada com os portões
## abertos (pulo de 1 bloco, 2 blocos de altura livre, cerca não se pula) e,
## com os portões fechados, nada além do primeiro portão fechado.

const CERCA_ID: int = 30
const ALCANCE: float = 5.5

var _mapas: Dictionary = {}  ## tipo -> {Vector3i: id}, portões abertos


func before_all() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var mapa: Dictionary = {}
		for bloco: Dictionary in PlantaGinasio.blocos(tipo):
			mapa[bloco["pos"]] = bloco["id"]
		_mapas[tipo] = mapa


func _com_portoes(tipo: String, fechados: bool) -> Dictionary:
	var mapa: Dictionary = (_mapas[tipo] as Dictionary).duplicate()
	for portao: Dictionary in PlantaGinasio.portoes(tipo):
		for celula: Vector3i in portao["celulas"]:
			if fechados:
				mapa[celula] = PlantaGinasio.id_portao(tipo)
			else:
				mapa.erase(celula)
	return mapa


func _id(mapa: Dictionary, x: int, y: int, z: int) -> int:
	return int(mapa.get(Vector3i(x, y, z), 0))


func _bloqueia(mapa: Dictionary, x: int, y: int, z: int) -> bool:
	var id := _id(mapa, x, y, z)
	return id != 0 and BlockRegistry.e_solido(id)


func _da_pra_ficar(mapa: Dictionary, x: int, s: int, z: int) -> bool:
	var chao := _id(mapa, x, s, z)
	if chao == 0 or chao == CERCA_ID or not BlockRegistry.e_solido(chao):
		return false
	return not _bloqueia(mapa, x, s + 1, z) and not _bloqueia(mapa, x, s + 2, z)


## Posições (x, s, z) onde o jogador pisa, alcançáveis a partir do pátio.
func _alcancaveis(tipo: String, mapa: Dictionary) -> Dictionary:
	var porta: Array = PlantaGinasio.config(tipo)["porta"]
	var inicio := Vector3i(int(porta[0]), 0, 0)
	var tamanho := PlantaGinasio.tamanho(tipo)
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
				if ns == p.y + 1 and _bloqueia(mapa, p.x, p.y + 3, p.z):
					continue  ## sem espaço pra pular
				if ns < p.y and _bloqueia(mapa, nx, ns + 3, nz) and ns < p.y - 1:
					break
				if _da_pra_ficar(mapa, nx, ns, nz):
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


func test_os_dois_ginasios_sao_fisicos() -> void:
	assert_has(PlantaGinasio.FISICOS, "normal")
	assert_has(PlantaGinasio.FISICOS, "rock")


func test_blocos_dentro_do_terreno() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var tamanho := PlantaGinasio.tamanho(tipo)
		var fora := 0
		for pos: Vector3i in _mapas[tipo]:
			if pos.x < 0 or pos.z < 0 or pos.x >= tamanho.x or pos.z >= tamanho.y or pos.y < 0:
				fora += 1
		assert_eq(fora, 0, tipo)
		assert_gt((_mapas[tipo] as Dictionary).size(), 1000, "%s: prédio de verdade" % tipo)


func test_npcs_em_lugar_livre_e_com_chao() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var mapa := _com_portoes(tipo, false)
		for cfg: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
			var pos: Array = cfg["pos"]
			var altura := int(cfg.get("altura", 0))
			assert_true(
				_da_pra_ficar(mapa, int(pos[0]), altura, int(pos[1])),
				"%s tem chão e espaço" % cfg["id"]
			)


func test_baus_no_lugar_certo() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var mapa: Dictionary = _mapas[tipo]
		for bau: Dictionary in PlantaGinasio.config(tipo)["baus"]:
			var pos: Array = bau["pos"]
			var y := 1 + int(bau.get("altura", 0))
			assert_eq(_id(mapa, int(pos[0]), y, int(pos[1])), PlantaGinasio.BAU_ID, bau["id"])
			assert_true(BlockRegistry.e_solido(_id(mapa, int(pos[0]), y - 1, int(pos[1]))))


func test_entrada_leva_a_todos_os_npcs_e_baus_com_portoes_abertos() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var alcancaveis := _alcancaveis(tipo, _com_portoes(tipo, false))
		for cfg: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
			var pos: Array = cfg["pos"]
			var alvo := Vector3(
				int(pos[0]) + 0.5, int(cfg.get("altura", 0)) + 2.0, int(pos[1]) + 0.5
			)
			assert_true(_perto_de_algum(alcancaveis, alvo), "%s alcançável" % cfg["id"])
		for bau: Dictionary in PlantaGinasio.config(tipo)["baus"]:
			var pos: Array = bau["pos"]
			var alvo := Vector3(
				int(pos[0]) + 0.5, 1 + int(bau.get("altura", 0)) + 0.5, int(pos[1]) + 0.5
			)
			assert_true(_perto_de_algum(alcancaveis, alvo), "baú %s alcançável" % bau["id"])


func test_portao_fechado_segura_o_jogador_na_sala() -> void:
	## Com os portões fechados ninguém passa do primeiro: o líder fica fora do
	## alcance mesmo sem quebrar nada.
	for tipo: String in PlantaGinasio.FISICOS:
		var portoes := PlantaGinasio.portoes(tipo)
		assert_false(portoes.is_empty(), "%s tem portões" % tipo)
		var primeiro := int(portoes[0]["z"])
		var alcancaveis := _alcancaveis(tipo, _com_portoes(tipo, true))
		var passou := false
		for p: Vector3i in alcancaveis:
			if p.z > primeiro:
				passou = true
		assert_false(passou, "%s: ninguém passa do portão z=%d" % [tipo, primeiro])


func test_cada_treinador_fica_antes_do_portao_que_abre() -> void:
	## O portão que a vitória de X abre fica depois de X (senão travaria).
	for tipo: String in PlantaGinasio.FISICOS:
		var z_do_npc: Dictionary = {}
		for cfg: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
			if cfg.has("arena"):
				z_do_npc[String(cfg["arena"])] = int(cfg["pos"][1])
		for portao: Dictionary in PlantaGinasio.portoes(tipo):
			var abre := String(portao["abre"])
			if abre == GinasioFisico.ABRE_GINASIO:
				continue
			assert_true(z_do_npc.has(abre), "%s: treinador %s existe" % [tipo, abre])
			assert_lt(int(z_do_npc.get(abre, 999)), int(portao["z"]), abre)


func test_teto_fecha_as_salas_por_cima() -> void:
	## Sem buraco no teto: entrar pulando de uma torre por fora não funciona.
	for tipo: String in PlantaGinasio.FISICOS:
		var c := PlantaGinasio.config(tipo)
		var mapa: Dictionary = _mapas[tipo]
		var y := int(c["altura_parede"]) + 1
		var abertos := 0
		for z in range(5, int(c["profundidade"]) - 1):
			for x in range(int(c["largura"])):
				if not _bloqueia(mapa, x, y, z):
					abertos += 1
		assert_eq(abertos, 0, "%s: teto inteiro" % tipo)


func test_ginasio_pedra_nao_e_copia_do_normal() -> void:
	var normal := PlantaGinasio.config("normal")
	var pedra := PlantaGinasio.config("rock")
	assert_ne(normal["paleta"]["parede"], pedra["paleta"]["parede"])
	var salas_normal: Array[String] = []
	for sala: Dictionary in normal["salas"]:
		salas_normal.append(String(sala["tipo"]))
	var novas := 0
	for sala: Dictionary in pedra["salas"]:
		if not salas_normal.has(String(sala["tipo"])):
			novas += 1
	assert_gte(novas, 3, "pátio, fachada e salas próprias")


func test_blocos_do_chunk_somam_a_planta() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var o := PlantaGinasio.origem(tipo)
		var t := PlantaGinasio.tamanho(tipo)
		var total := 0
		for cx in range(floori(o.x / 16.0), floori((o.x + t.x - 1) / 16.0) + 1):
			for cz in range(floori(o.y / 16.0), floori((o.y + t.y - 1) / 16.0) + 1):
				for bloco: Dictionary in PlantaGinasio.blocos_do_chunk(tipo, Vector2i(cx, cz)):
					var p: Vector3i = bloco["pos"]
					assert_true(PlantaGinasio.dentro(tipo, p.x, p.z))
					total += 1
		assert_eq(total, (_mapas[tipo] as Dictionary).size(), tipo)


func test_espelhamento_vira_a_frente_para_o_vilarejo() -> void:
	## Pedra fica ao norte: a frente (z relativo 0) é o z maior do mundo.
	var o := PlantaGinasio.origem("rock")
	var t := PlantaGinasio.tamanho("rock")
	assert_eq(PlantaGinasio.coluna_no_mundo("rock", 3, 0), Vector2i(o.x + 3, o.y + t.y - 1))
	assert_eq(PlantaGinasio.coluna_relativa("rock", o.x + 3, o.y + t.y - 1), Vector2i(3, 0))
	assert_eq(
		PlantaGinasio.coluna_no_mundo("normal", 3, 0),
		PlantaGinasio.origem("normal") + Vector2i(3, 0)
	)
	assert_lt(o.y + t.y, 64, "norte do centro")


func test_fora_do_mundo_longe_do_vilarejo_e_um_do_outro() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var o := PlantaGinasio.origem(tipo)
		var t := PlantaGinasio.tamanho(tipo)
		assert_true(o.x >= 0 and o.y >= 0)
		assert_true(o.x + t.x <= 128 and o.y + t.y <= 128, "%s cabe no mundo" % tipo)
		for npc_id: String in Vilarejo.POSICOES_NPCS:
			var p: Vector2i = Vilarejo.POSICOES_NPCS[npc_id]
			for dx in range(-Vilarejo.RAIO_ARENA, Vilarejo.RAIO_ARENA + 1):
				for dz in range(-Vilarejo.RAIO_ARENA, Vilarejo.RAIO_ARENA + 1):
					assert_false(
						PlantaGinasio.dentro(tipo, p.x + dx, p.y + dz),
						"%s fora do ginásio %s" % [npc_id, tipo]
					)
		for npc_id: String in Vilarejo.CASAS:
			var centro := Vilarejo.centro_da_casa(npc_id)
			for dx in range(-4, 5):
				for dz in range(-4, 5):
					assert_false(PlantaGinasio.dentro(tipo, centro.x + dx, centro.y + dz))
	var normal_o := PlantaGinasio.origem("normal")
	var normal_t := PlantaGinasio.tamanho("normal")
	for x in range(normal_o.x, normal_o.x + normal_t.x):
		for z in range(normal_o.y, normal_o.y + normal_t.y):
			assert_false(PlantaGinasio.dentro("rock", x, z), "prédios não se sobrepõem")


func test_protecao_do_piso_para_cima_so_dentro_do_predio() -> void:
	var nivel := 31
	var o := PlantaGinasio.origem("rock")
	assert_true(PlantaGinasio.protegido(Vector3i(o.x + 2, nivel + 3, o.y + 2), nivel))
	assert_true(PlantaGinasio.protegido(Vector3i(o.x + 2, nivel, o.y + 2), nivel), "piso")
	assert_false(PlantaGinasio.protegido(Vector3i(o.x + 2, nivel - 1, o.y + 2), nivel), "terra")
	assert_false(PlantaGinasio.protegido(Vector3i(o.x - 1, nivel + 3, o.y + 2), nivel), "fora")
