extends GutTest
## F-019: prédio de ginásio fora do vale (zonas 2..18, na faixa nova). O
## carregamento acompanha a zona: perto do prédio entram TODOS os chunks dele
## (mais uma margem), longe saem para um cache e voltam sem gerar de novo; a
## neblina recua dentro dele como no Normal, mas limitada ao que está carregado.

const SEMENTE: int = 2194927493

var _jogador: Node3D
var _semente_antes: int = 0


func before_each() -> void:
	_semente_antes = GameState.seed_atual
	GameState.seed_atual = SEMENTE  ## a ordem das zonas e o mundo seguem a mesma semente
	_jogador = Node3D.new()
	_jogador.add_to_group("player")
	add_child_autofree(_jogador)


func after_each() -> void:
	GameState.seed_atual = _semente_antes


func _drenar(cm: ChunkManager) -> void:
	cm._process(0.0)
	var guarda := 0
	while cm.tem_chunks_pendentes() and guarda < 4000:
		cm._process(0.0)
		guarda += 1


## Sem o vale na fila (136 chunks que não interessam aqui): só o que o
## carregamento por zona pede entra, o que mantém o teste curto.
func _novo() -> ChunkManager:
	var cm := ChunkManager.new()
	cm.world_seed = SEMENTE
	cm.orcamento_jogando_usec = 1000000
	cm.orcamento_carregando_usec = 1000000
	_jogador.position = Vector3(64, 40, 64)
	add_child_autofree(cm)
	cm._fila_geracao.clear()
	return cm


func _frente_do(tipo: String) -> Vector3:
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	return Vector3(o.x + t.x / 2.0, 40.0, o.y + t.y / 2.0)


func _chunks_da_area(tipo: String) -> Array[Vector2i]:
	var r := PlantaGinasio.area_com_margem(tipo)
	var lista: Array[Vector2i] = []
	for cx in range(
		maxi(0, floori(r.position.x / 16.0)),
		mini(ChunkManager.WORLD_CHUNKS_X, floori((r.end.x - 1) / 16.0) + 1)
	):
		for cz in range(floori(r.position.y / 16.0), floori((r.end.y - 1) / 16.0) + 1):
			lista.append(Vector2i(cx, cz))
	return lista


func test_ginasio_ativo_so_perto_do_predio_fora_do_vale() -> void:
	var tipo := Zonas.tipo_da_zona(5)
	assert_eq(ChunkManager.ginasio_ativo(_frente_do(tipo)), tipo)
	assert_eq(ChunkManager.ginasio_ativo(_frente_do("rock")), "rock")
	assert_eq(
		ChunkManager.ginasio_ativo(Vector3(64, 40, 64)), "", "o vale já está inteiro carregado"
	)
	## F-036: o monumental ocupa 182 de z (de +16 a +197 do muro); +300 fica longe.
	assert_eq(ChunkManager.ginasio_ativo(Vector3(64, 40, Zonas.z_da_divisa(5) + 300)), "", "longe")


func test_entrando_na_zona_do_predio_todos_os_chunks_dele_carregam() -> void:
	var cm := _novo()
	var tipo := "rock"
	_jogador.position = _frente_do(tipo)
	_drenar(cm)
	for coord in _chunks_da_area(tipo):
		assert_true(cm._chunks.has(coord), "chunk %s do Pedra" % coord)
	assert_lte(cm._chunks.size(), 400, "memória limitada")


func test_saindo_os_chunks_vao_para_o_cache_e_voltam_sem_gerar() -> void:
	var cm := _novo()
	_jogador.position = _frente_do("rock")
	_drenar(cm)
	var geradas := cm._geracoes
	assert_gt(geradas, 0)
	_jogador.position = Vector3(64, 40, 40)  ## de volta ao vale
	_drenar(cm)
	assert_gt(cm._cache_ginasio.size(), 0, "chunks do prédio guardados")
	assert_lte(cm._cache_ginasio.size(), ChunkManager.CACHE_GINASIO_MAX)
	var antes := cm._geracoes
	_jogador.position = _frente_do("rock")
	_drenar(cm)
	assert_gt(cm._reusos_do_cache, 0, "voltou do cache")
	assert_lt(cm._geracoes - antes, geradas / 2, "bem menos geração que da primeira vez")


func test_edicao_sobrevive_a_saida_e_ao_cache() -> void:
	var cm := _novo()
	var o := PlantaGinasio.origem("rock")
	_jogador.position = _frente_do("rock")
	_drenar(cm)
	## Fora da pegada do prédio (protegida), dentro de um chunk do cache (a
	## rampa de terreno ao norte do monumental).
	var pos := Vector3i(o.x + 40, 60, o.y - 4)
	assert_false(PlantaGinasio.dentro_de_algum(pos.x, pos.z))
	cm.set_block(pos, 7)
	assert_eq(cm.get_block(pos), 7)
	_jogador.position = Vector3(64, 40, 40)
	_drenar(cm)
	_jogador.position = _frente_do("rock")
	_drenar(cm)
	assert_eq(cm.get_block(pos), 7, "a edição voltou")


func test_neblina_recua_no_predio_da_jornada_sem_passar_do_carregado() -> void:
	var tipo := Zonas.tipo_da_zona(5)
	var dentro := Neblina.distancias_do_mundo(_frente_do(tipo))
	assert_eq(dentro, Neblina.GINASIO_JORNADA)
	assert_lt(
		Neblina.GINASIO_JORNADA.y, Neblina.GINASIO.y, "menor que a do Normal: só existe o carregado"
	)
	assert_eq(Neblina.distancias_do_mundo(Vector3(60, 40, 20)), Neblina.PADRAO, "vilarejo")
	assert_eq(
		Neblina.distancias_do_mundo(Vector3(64, 40, 200)),
		Neblina.GINASIO,
		"dentro do Normal, como antes"
	)
