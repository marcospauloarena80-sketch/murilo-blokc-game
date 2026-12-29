extends GutTest
## Consolidação 2, D-004 (decisão C6): valores finais do spawn. Teto 14 (10 no
## campo aberto, 8 no vilarejo), tentativa a cada 6 s, preenche 60 % do teto ao
## entrar numa área, 0 dentro do ginásio, no máximo 2 da mesma espécie (1 se
## rara) e distância mínima de 6 entre selvagens.

var _cm: ChunkManager
var _jogador: Node3D


func before_each() -> void:
	GameState.quest_atual_id = ""
	GameState.ciclo_dia_noite_seg = GameState.DURACAO_CICLO_SEG * 0.1  # meio do dia


func after_each() -> void:
	GameState.mudar_estado(GameState.State.MENU)


func _mundo(semente: int, pos: Vector3 = Vector3(64, 45, 64)) -> void:
	_cm = ChunkManager.new()
	_cm.world_seed = semente
	add_child_autofree(_cm)
	while _cm.tem_chunks_pendentes():
		_cm._process(0.0)
	_jogador = Node3D.new()
	_jogador.add_to_group("player")
	add_child_autofree(_jogador)
	_jogador.global_position = pos


func _spawner() -> CreatureSpawner:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	return spawner


func test_valores_finais_da_decisao_c6() -> void:
	var s := _spawner()
	assert_eq(s.intervalo_seg, 6.0)
	assert_eq(s.max_criaturas, 14)
	assert_eq(s.max_criaturas_campo, 10)
	assert_eq(s.max_criaturas_vilarejo, 8)
	assert_eq(s.fracao_preenchimento, 0.6)
	assert_eq(s.max_por_especie, 2)
	assert_eq(s.max_por_especie_rara, 1)
	assert_eq(s.distancia_minima, 6.0)
	assert_eq(CreatureSpawner.INTERVALO_SPAWN_SEG, 6.0)
	assert_eq(CreatureSpawner.MAX_CRIATURAS, 14)


func test_area_do_jogador() -> void:
	assert_eq(CreatureSpawner.area_de(64, 64), "vilarejo")
	assert_eq(CreatureSpawner.area_de(88, 40), "mundo")
	assert_eq(CreatureSpawner.area_de(88, 88), "interior", "terreno do Ginásio Normal")
	## Zona 3 começa em z −256 na geometria v3 (F-016); −110 virou zona 2, dentro
	## do Pedra monumental (F-036: pegada z −240..−59); −50 é a zona 2 livre.
	assert_eq(CreatureSpawner.area_de(64, -110), "interior")
	assert_eq(CreatureSpawner.area_de(64, -50), "mundo")
	assert_eq(CreatureSpawner.area_de(64, -300), "campo_aberto")
	var tipo: String = PlantaGinasio.FISICOS[0]
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	assert_eq(CreatureSpawner.area_de(o.x + t.x / 2, o.y + t.y / 2), "interior")


func test_limite_por_area() -> void:
	var s := _spawner()
	assert_eq(s.limite_da_area("vilarejo"), 8)
	assert_eq(s.limite_da_area("mundo"), 14)
	assert_eq(s.limite_da_area("campo_aberto"), 10)
	assert_eq(s.limite_da_area("interior"), 0)


func test_maximo_por_especie_comum_2_e_rara_1() -> void:
	var s := _spawner()
	var comum: CreatureDef = null
	var rara: CreatureDef = null
	for id: String in CreatureRegistry.ids_selvagens():
		var def: CreatureDef = CreatureRegistry.get_creature(id)
		if comum == null and def.raridade == "comum":
			comum = def
		if rara == null and def.raridade == "rara":
			rara = def
	assert_not_null(comum)
	assert_not_null(rara)
	var candidatas: Array[CreatureDef] = [comum, rara]
	assert_eq(s._sem_excesso_da_especie(candidatas).size(), 2)
	for def: CreatureDef in [comum, rara]:
		var c := _nova_criatura()
		c.configurar(def)
		add_child_autofree(c)
	assert_eq(s._sem_excesso_da_especie(candidatas).size(), 1, "1 de cada: a rara (máx 1) sai")
	for def: CreatureDef in [comum, rara]:
		var c := _nova_criatura()
		c.configurar(def)
		add_child_autofree(c)
	var resto := s._sem_excesso_da_especie(candidatas)
	assert_eq(resto.size(), 0, "2 de cada: comum (máx 2) e rara (máx 1) fora")


func _nova_criatura() -> Creature:
	return CreatureSpawner.CreatureScene.instantiate() as Creature


func test_nao_nasce_dentro_do_ginasio() -> void:
	var tipo: String = PlantaGinasio.FISICOS[0]
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	_mundo(70, Vector3(o.x + t.x / 2.0, 45, o.y + t.y / 2.0))
	var s := _spawner()
	GameState.mudar_estado(GameState.State.PLAYING)
	for _i in range(60):
		s._process(1.0)
	assert_eq(s.get_child_count(), 0, "0 selvagens com o jogador dentro do ginásio")
	s._tentar_spawnar()
	assert_eq(s.get_child_count(), 0)
	assert_string_contains(s.ultimo_motivo_sem_spawn, "ginásio")


func test_preenche_60_por_cento_ao_entrar_na_area() -> void:
	_mundo(71)
	var s := _spawner()
	GameState.mudar_estado(GameState.State.PLAYING)
	for _i in range(40):
		s._process(0.1)  # 4 s: antes da primeira tentativa de 6 s
	var alvo := roundi(0.6 * 8)
	assert_gte(get_tree().get_nodes_in_group("creature").size(), alvo, "vilarejo: 60 % de 8")
	assert_lte(get_tree().get_nodes_in_group("creature").size(), 8)


func test_trocar_de_area_preenche_de_novo() -> void:
	_mundo(72)
	var s := _spawner()
	GameState.mudar_estado(GameState.State.PLAYING)
	for _i in range(20):
		s._process(0.1)
	assert_eq(s.area_atual, "vilarejo")
	_jogador.global_position = Vector3(88, 45, 40)
	s._process(0.1)
	assert_eq(s.area_atual, "mundo")
	assert_gt(s._tempo_preenchimento, 0.0, "nova janela de preenchimento aberta")
