extends GutTest
## Plantas dos ginásios físicos (ADR-043, ADR-044): blocos dentro do terreno,
## NPCs e baús em lugar livre, tudo alcançável a pé da entrada com os portões
## abertos (pulo de 1 bloco, pulo por cima de vão de 1 ou 2, 2 blocos de altura
## livre, cerca não se pula) e,
## com os portões fechados, nada além do primeiro portão fechado.

const CERCA_ID: int = 30
const ALCANCE: float = 5.5

var _mapas: Dictionary = {}  ## tipo -> {Vector3i: id}, portões abertos


func before_all() -> void:
	## Estas provas são dos moldes antigos (um treinador por portão, 41 x 70). No
	## mundo real os 17 viraram monumentais (F-036: test_implantacao_mundo_real,
	## test_ginasios_monumentais); o molde fica como o caminho de volta (flag
	## "implantado" desligado = geometria antiga), por isso roda aqui.
	Zonas.usar_geometria(2)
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
			for q: Vector3i in _pulos(mapa, p, d, tamanho):
				if not visitados.has(q):
					visitados[q] = true
					fila.append(q)
	return visitados


## Pulo em linha reta por cima de vão de 1 coluna (até 1 acima) ou de 2 (no
## mesmo nível ou abaixo), com 3 livres sobre a partida e sobre o vão.
func _pulos(mapa: Dictionary, p: Vector3i, d: Vector2i, tamanho: Vector2i) -> Array[Vector3i]:
	var destinos: Array[Vector3i] = []
	if _bloqueia(mapa, p.x, p.y + 3, p.z):
		return destinos
	for k in range(2, 4):
		for y in range(p.y + 1, p.y + 4):
			if _bloqueia(mapa, p.x + d.x * (k - 1), y, p.z + d.y * (k - 1)):
				return destinos
		var nx := p.x + d.x * k
		var nz := p.z + d.y * k
		if nx < 0 or nz < 0 or nx >= tamanho.x or nz >= tamanho.y:
			return destinos
		if _bloqueia(mapa, nx, p.y + 3, nz):
			return destinos
		if k == 2 and _da_pra_ficar(mapa, nx, p.y + 1, nz):
			destinos.append(Vector3i(nx, p.y + 1, nz))
			continue
		if _bloqueia(mapa, nx, p.y + 1, nz) or _bloqueia(mapa, nx, p.y + 2, nz):
			continue
		for ns in range(p.y, -1, -1):
			if _da_pra_ficar(mapa, nx, ns, nz):
				destinos.append(Vector3i(nx, ns, nz))
				break
			if _bloqueia(mapa, nx, ns, nz):
				break
	return destinos


## Alcance de interação de algum ponto pisável, com linha de visão livre
## (a mira do jogo é um raio: não atravessa parede nem vidro).
func _perto_de_algum(alcancaveis: Dictionary, alvo: Vector3, mapa: Dictionary) -> bool:
	for p: Vector3i in alcancaveis:
		var olho := Vector3(p.x + 0.5, p.y + 2.6, p.z + 0.5)
		if olho.distance_to(alvo) <= ALCANCE - 1.0 and _ve(mapa, olho, alvo):
			return true
	return false


func _ve(mapa: Dictionary, olho: Vector3, alvo: Vector3) -> bool:
	var celula_alvo := Vector3i(floori(alvo.x), floori(alvo.y), floori(alvo.z))
	var passos := ceili(olho.distance_to(alvo) / 0.1)
	for k in range(1, passos):
		var q := olho.lerp(alvo, float(k) / passos)
		var c := Vector3i(floori(q.x), floori(q.y), floori(q.z))
		if c != celula_alvo and _bloqueia(mapa, c.x, c.y, c.z):
			return false
	return true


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
		var mapa := _com_portoes(tipo, false)
		var alcancaveis := _alcancaveis(tipo, mapa)
		for cfg: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
			var pos: Array = cfg["pos"]
			var alvo := Vector3(
				int(pos[0]) + 0.5, int(cfg.get("altura", 0)) + 2.0, int(pos[1]) + 0.5
			)
			assert_true(_perto_de_algum(alcancaveis, alvo, mapa), "%s alcançável" % cfg["id"])
		for bau: Dictionary in PlantaGinasio.config(tipo)["baus"]:
			var pos: Array = bau["pos"]
			var alvo := Vector3(
				int(pos[0]) + 0.5, 1 + int(bau.get("altura", 0)) + 0.5, int(pos[1]) + 0.5
			)
			assert_true(_perto_de_algum(alcancaveis, alvo, mapa), "baú %s alcançável" % bau["id"])


func _com_abertos(tipo: String, abertos: Array) -> Dictionary:
	var mapa: Dictionary = (_mapas[tipo] as Dictionary).duplicate()
	for portao: Dictionary in PlantaGinasio.portoes(tipo):
		for celula: Vector3i in portao["celulas"]:
			if abertos.has(portao["abre"]):
				mapa.erase(celula)
			else:
				mapa[celula] = PlantaGinasio.id_portao(tipo)
	return mapa


func _npc_da_arena(tipo: String, arena_id: String) -> Dictionary:
	for cfg: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
		if String(cfg.get("arena", "")) == arena_id:
			return cfg
	return {}


func _alcanca_npc(alcancaveis: Dictionary, cfg: Dictionary, mapa: Dictionary) -> bool:
	var pos: Array = cfg["pos"]
	var alvo := Vector3(int(pos[0]) + 0.5, int(cfg.get("altura", 0)) + 2.0, int(pos[1]) + 0.5)
	return _perto_de_algum(alcancaveis, alvo, mapa)


func test_portao_fechado_segura_o_jogador_na_sala() -> void:
	## Com os portões fechados (e o prédio aberto) só o primeiro treinador fica
	## ao alcance: os outros e o líder não, mesmo sem quebrar nada.
	for tipo: String in PlantaGinasio.FISICOS:
		var portoes := PlantaGinasio.portoes(tipo)
		assert_false(portoes.is_empty(), "%s tem portões" % tipo)
		var mapa := _com_abertos(tipo, [GinasioFisico.ABRE_GINASIO])
		var alcancaveis := _alcancaveis(tipo, mapa)
		var lider := _npc_da_arena(tipo, "ginasio_%s" % tipo)
		assert_false(lider.is_empty(), "%s tem líder" % tipo)
		assert_false(_alcanca_npc(alcancaveis, lider, mapa), "%s: líder fora do alcance" % tipo)
		var treinadores: Array[String] = []
		for portao: Dictionary in portoes:
			if portao["abre"] != GinasioFisico.ABRE_GINASIO:
				treinadores.append(String(portao["abre"]))
		assert_true(_alcanca_npc(alcancaveis, _npc_da_arena(tipo, treinadores[0]), mapa))
		for arena_id: String in treinadores.slice(1):
			var cfg := _npc_da_arena(tipo, arena_id)
			assert_false(_alcanca_npc(alcancaveis, cfg, mapa), "%s: %s fechado" % [tipo, cfg["id"]])


func test_cada_treinador_fica_antes_do_portao_que_abre() -> void:
	## Abrindo os portões um a um, na ordem: o treinador que abre o próximo
	## portão fica ao alcance e o seguinte (ou o líder) ainda não.
	for tipo: String in PlantaGinasio.FISICOS:
		var abertos: Array = [GinasioFisico.ABRE_GINASIO]
		var ordem: Array[String] = []
		for portao: Dictionary in PlantaGinasio.portoes(tipo):
			if portao["abre"] != GinasioFisico.ABRE_GINASIO:
				ordem.append(String(portao["abre"]))
		ordem.append("ginasio_%s" % tipo)
		for i in range(ordem.size()):
			var mapa := _com_abertos(tipo, abertos)
			var alcancaveis := _alcancaveis(tipo, mapa)
			var atual := _npc_da_arena(tipo, ordem[i])
			assert_false(atual.is_empty(), "%s: treinador de %s existe" % [tipo, ordem[i]])
			assert_true(
				_alcanca_npc(alcancaveis, atual, mapa), "%s: %s alcançável" % [tipo, ordem[i]]
			)
			if i + 1 < ordem.size():
				var proximo := _npc_da_arena(tipo, ordem[i + 1])
				assert_false(
					_alcanca_npc(alcancaveis, proximo, mapa),
					"%s: %s ainda fechado" % [tipo, ordem[i + 1]]
				)
			abertos.append(ordem[i])


func test_teto_fecha_as_salas_por_cima() -> void:
	## Sem buraco no teto: todo lugar que só se alcança passando por portão tem
	## bloco por cima — entrar pulando de uma torre construída por fora não dá.
	for tipo: String in PlantaGinasio.FISICOS:
		var mapa: Dictionary = _mapas[tipo]
		var todos: Array = [GinasioFisico.ABRE_GINASIO]
		for portao: Dictionary in PlantaGinasio.portoes(tipo):
			todos.append(portao["abre"])
		var livre := _alcancaveis(tipo, _com_abertos(tipo, []))
		var abertos := 0
		for p: Vector3i in _alcancaveis(tipo, _com_abertos(tipo, todos)):
			if livre.has(p):
				continue
			var coberto := false
			for y in range(p.y + 3, 40):
				if _bloqueia(mapa, p.x, y, p.z):
					coberto = true
					break
			if not coberto:
				abertos += 1
		assert_eq(abertos, 0, "%s: teto inteiro" % tipo)


func test_ginasio_pedra_nao_e_copia_do_normal() -> void:
	var normal := PlantaGinasio.config("normal")
	var pedra := PlantaGinasio.config("rock")
	var parede_normal: int = (normal["paleta"] as Dictionary).get(
		"parede", GinasioMonumental.TIJOLO
	)
	assert_ne(parede_normal, int(pedra["paleta"]["parede"]))
	var salas_normal: Array[String] = []
	for sala: Dictionary in normal.get("salas", []) + normal.get("ambientes", []):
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
		## Jornada (ADR-061): o mundo segue ao norte de z 0 até o muro do fim.
		assert_true(o.x >= 0 and o.y >= Zonas.z_minimo(), "%s dentro do mundo" % tipo)
		var lado := ChunkData.SIZE_H
		assert_true(
			(
				o.x + t.x <= ChunkManager.WORLD_CHUNKS_X * lado
				and o.y + t.y <= ChunkManager.WORLD_CHUNKS_Z * lado
			),
			"%s cabe no mundo" % tipo
		)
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


## Auditoria QA-013: quem perde no ginásio volta para o lado da enfermeira, num
## lugar onde dá para ficar e que se alcança da porta sem abrir portão.
func test_lugar_da_enfermeira_fica_ao_lado_dela() -> void:
	for tipo: String in PlantaGinasio.FISICOS:
		var enfermeira: Dictionary = {}
		for cfg: Dictionary in PlantaGinasio.config(tipo)["npcs"]:
			if bool(cfg.get("cura", false)):
				enfermeira = cfg
		assert_false(enfermeira.is_empty(), "%s tem enfermeira" % tipo)
		var p: Array = enfermeira["pos"]
		var alvo := Vector3i(int(p[0]), int(enfermeira.get("altura", 0)), int(p[1]))

		var lugar := PlantaGinasio.lugar_da_enfermeira(tipo)

		assert_ne(lugar, alvo, "%s: não em cima dela" % tipo)
		assert_lte(Vector3(lugar - alvo).length(), 1.5, "%s: ao lado dela" % tipo)
		assert_true(PlantaGinasio.alcancaveis(tipo, []).has(lugar), "%s: alcançável" % tipo)


func after_all() -> void:
	Zonas.usar_geometria(0)
