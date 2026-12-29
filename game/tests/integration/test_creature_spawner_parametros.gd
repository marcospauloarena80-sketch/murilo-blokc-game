extends GutTest
## Consolidação 2, D-002: spawner parametrizado (intervalo, raios, máximo por
## espécie, distância mínima, preenchimento inicial). O padrão é o valor de hoje
## (constantes); os valores finais dependem da aprovação do dono (D-004).

var _cm: ChunkManager


func before_each() -> void:
	GameState.quest_atual_id = ""
	GameState.ciclo_dia_noite_seg = GameState.DURACAO_CICLO_SEG * 0.1  # meio do dia


func after_each() -> void:
	GameState.mudar_estado(GameState.State.MENU)


func _mundo(semente: int) -> void:
	_cm = ChunkManager.new()
	_cm.world_seed = semente
	add_child_autofree(_cm)
	while _cm.tem_chunks_pendentes():
		_cm._process(0.0)
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	jogador.global_position = Vector3(64, 45, 64)


func _spawner() -> CreatureSpawner:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	return spawner


func _criatura_falsa(pos: Vector3) -> Node3D:
	var falsa := Node3D.new()
	falsa.add_to_group("creature")
	add_child_autofree(falsa)
	falsa.global_position = pos
	return falsa


func test_padrao_sao_os_valores_de_hoje() -> void:
	var s := _spawner()
	assert_eq(s.intervalo_seg, CreatureSpawner.INTERVALO_SPAWN_SEG)
	assert_eq(s.max_criaturas, CreatureSpawner.MAX_CRIATURAS)
	assert_eq(s.max_animais, CreatureSpawner.MAX_ANIMAIS)
	assert_eq(s.raio_min, CreatureSpawner.RAIO_SPAWN_MIN)
	assert_eq(s.raio_max, CreatureSpawner.RAIO_SPAWN_MAX)
	assert_eq(s.raio_despawn, CreatureSpawner.RAIO_DESPAWN)
	assert_eq(s.max_por_especie, 2, "D-004: 2 da mesma espécie")
	assert_eq(s.distancia_minima, 6.0, "D-004: 6 de distância mínima")
	assert_eq(s.preenchimento_inicial, 0)
	assert_eq(CreatureSpawner.INTERVALO_SPAWN_SEG, 6.0)
	assert_eq(CreatureSpawner.MAX_CRIATURAS, 14)
	assert_eq(CreatureSpawner.MAX_ANIMAIS, 6)
	assert_eq(CreatureSpawner.RAIO_SPAWN_MIN, 10.0)
	assert_eq(CreatureSpawner.RAIO_SPAWN_MAX, 24.0)
	assert_eq(CreatureSpawner.RAIO_DESPAWN, 48.0)


func test_aplicar_e_restaurar_parametros() -> void:
	var s := _spawner()
	s.aplicar_parametros({"max_criaturas": 14, "intervalo_seg": 5.0, "chave_inexistente": 1})
	assert_eq(s.max_criaturas, 14)
	assert_eq(s.intervalo_seg, 5.0)
	assert_eq(s.parametros()["max_criaturas"], 14)
	assert_false(s.parametros().has("chave_inexistente"))
	s.restaurar_padrao()
	assert_eq(s.max_criaturas, CreatureSpawner.MAX_CRIATURAS)
	assert_eq(s.intervalo_seg, CreatureSpawner.INTERVALO_SPAWN_SEG)


func test_intervalo_parametrizado_dispara_a_tentativa() -> void:
	var s := _spawner()
	GameState.mudar_estado(GameState.State.PLAYING)
	s._process(1.0)
	assert_almost_eq(s._tempo_desde_spawn, 1.0, 0.001, "padrão (6 s): ainda não tentou")
	s.intervalo_seg = 1.5
	s.fracao_preenchimento = 0.0
	s._process(1.0)
	assert_eq(s._tempo_desde_spawn, 0.0, "com 1,5 s a tentativa sai e o relógio zera")


func test_limite_parametrizado() -> void:
	_mundo(60)
	var s := _spawner()
	s.max_criaturas = 2
	s.max_animais = 0
	for i in range(2):
		_criatura_falsa(Vector3(0, -50, i))
	s._tentar_spawnar()
	assert_eq(s.get_child_count(), 0)
	assert_eq(s.ultimo_motivo_sem_spawn, "limite de criaturas")


func test_raios_parametrizados() -> void:
	_mundo(61)
	var s := _spawner()
	s.raio_min = 12.0
	s.raio_max = 12.0
	s.max_animais = 0
	for _i in range(40):
		s._tentar_spawnar()
		if s.get_child_count() >= 3:
			break
	assert_gt(s.get_child_count(), 0, "deveria nascer ao menos uma")
	for filho: Node in s.get_children():
		var p := (filho as Node3D).global_position
		var d := Vector2(p.x, p.z).distance_to(Vector2(64, 64))
		assert_between(d, 10.5, 13.5, "nasce a 12 blocos (mais o arredondamento do bloco)")


func test_maximo_por_especie() -> void:
	_mundo(62)
	var s := _spawner()
	s.max_por_especie = 1
	s.max_animais = 0
	s.max_criaturas = 30
	for _i in range(80):
		s._tentar_spawnar()
	var vistas: Dictionary = {}
	for filho: Node in s.get_children():
		var id := (filho as Creature).especie.especie_id
		assert_false(vistas.has(id), "%s repetido com máximo 1 por espécie" % id)
		vistas[id] = true
	assert_gt(vistas.size(), 1)


func test_distancia_minima_entre_selvagens() -> void:
	_mundo(63)
	var s := _spawner()
	s.max_animais = 0
	s.distancia_minima = 1000.0
	_criatura_falsa(Vector3(64, 30, 64))
	for _i in range(20):
		s._tentar_spawnar()
	assert_eq(s.get_child_count(), 0)
	assert_string_contains(s.ultimo_motivo_sem_spawn, "perto de outro selvagem")


func test_preenchimento_inicial() -> void:
	_mundo(64)
	var sem := _spawner()
	sem.fracao_preenchimento = 0.0
	GameState.mudar_estado(GameState.State.PLAYING)
	sem._process(0.0)
	assert_eq(sem.get_child_count(), 0, "padrão: nada no primeiro quadro")
	sem.queue_free()
	var com := _spawner()
	com.max_animais = 0
	com.preenchimento_inicial = 30
	com._process(0.0)
	assert_gt(com.get_child_count(), 0, "preenche no primeiro quadro jogando")
	var n := com.get_child_count()
	com._process(0.0)
	assert_eq(com.get_child_count(), n, "o preenchimento acontece uma vez só")
