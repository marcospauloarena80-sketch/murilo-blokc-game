extends GutTest
## Consolidação 2, D-003: funções da sonda para o ensaio por degraus do spawn
## (parâmetros em tempo de execução, preencher até N e contar).

const Sonda := preload("res://systems/sonda_teste_web.gd")


func before_each() -> void:
	GameState.quest_atual_id = ""
	GameState.ciclo_dia_noite_seg = GameState.DURACAO_CICLO_SEG * 0.1


func _mundo() -> CreatureSpawner:
	var cm := ChunkManager.new()
	cm.world_seed = 70
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	jogador.global_position = Vector3(64, 45, 64)
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	return spawner


func test_parametros_aplicam_e_voltam_ao_padrao() -> void:
	var spawner := CreatureSpawner.new()
	add_child_autofree(spawner)
	var p := Sonda.aplicar_parametros_spawn(spawner, ['{"max_criaturas": 12, "max_animais": 0}'])
	assert_eq(int(p["max_criaturas"]), 12)
	assert_eq(spawner.max_animais, 0)
	p = Sonda.aplicar_parametros_spawn(spawner, ['{"padrao": true}'])
	assert_eq(int(p["max_criaturas"]), CreatureSpawner.MAX_CRIATURAS)
	assert_eq(spawner.max_animais, CreatureSpawner.MAX_ANIMAIS)


func test_sem_spawner_devolve_vazio() -> void:
	assert_eq(Sonda.aplicar_parametros_spawn(null, ["{}"]), {})


func test_preencher_ate_n() -> void:
	var spawner := _mundo()
	spawner.max_criaturas = 4
	spawner.max_animais = 0
	var r := Sonda.preencher_spawn(spawner, 4)
	assert_eq(int(r["criaturas"]), 4)
	assert_eq(Sonda.contar_cubelins(get_tree()), 4)
	assert_gt(int(r["tentativas"]), 3)
