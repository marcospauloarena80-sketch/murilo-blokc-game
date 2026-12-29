extends GutTest
## W16: o Player monta pela tecla (ação "montar"), senta no assento, a câmera
## afasta, anda mais rápido que a pé, e voando não passa do Muro das Colinas
## fechado nem por cima.

const PlayerScene := preload("res://entities/player/player.tscn")
const X: int = 20
const Y_CHAO: int = 50
const PES: float = 0.95

var _equipe_antes: Array[CreatureInstance] = []
var _insignias_antes: Array[String] = []


func before_each() -> void:
	_equipe_antes = GameState.equipe_cubelins.duplicate()
	_insignias_antes = GameState.insignias_conquistadas.duplicate()
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	for acao: String in ["mover_frente", "pular", "montar", "agachar"]:
		Input.action_release(acao)
	GameState.equipe_cubelins = _equipe_antes
	GameState.insignias_conquistadas = _insignias_antes
	GameState.mudar_estado(GameState.State.BOOT)


func _mundo_com_player(z: int) -> Player:
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	for dx in range(-2, 3):
		for dz in range(-6, 3):
			cm.set_block(Vector3i(X + dx, Y_CHAO, z + dz), 3)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player.global_position = Vector3(X + 0.5, Y_CHAO + 1 + PES, z + 0.5)
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	return player


func test_tecla_montar_monta_e_desmonta() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("tauros", 30)]
	var player := _mundo_com_player(80)
	await wait_physics_frames(3)
	var braco := player.get_node("CameraPivot/SpringArm3D") as SpringArm3D
	var comprimento := braco.spring_length
	Input.action_press("montar")
	await wait_physics_frames(2)
	Input.action_release("montar")
	assert_true(player.montaria.montado)
	assert_eq(player.montaria.modo, Montaria.TERRA)
	assert_not_null(player.get_node_or_null("CorpoMontaria"), "corpo da montaria sob o jogador")
	assert_gt((player.get_node("Corpo") as Node3D).position.y, 0.0, "sentado acima")
	assert_gt(braco.spring_length, comprimento, "câmera afasta")
	Input.action_press("montar")
	await wait_physics_frames(2)
	Input.action_release("montar")
	await wait_frames(2)
	assert_false(player.montaria.montado)
	assert_null(player.get_node_or_null("CorpoMontaria"))
	assert_eq((player.get_node("Corpo") as Node3D).position.y, 0.0)


func test_montado_anda_mais_rapido_que_a_pe() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("tauros", 30)]
	var player := _mundo_com_player(80)
	await wait_physics_frames(3)
	player.montaria.montar()
	var z0 := player.global_position.z
	Input.action_press("mover_frente")
	await wait_physics_frames(20)
	Input.action_release("mover_frente")
	var andou := z0 - player.global_position.z
	assert_gt(andou, Player.VELOCIDADE * 20.0 / 60.0 * 1.05, "mais rápido que a pé")


func test_voando_nao_passa_da_divisa_fechada() -> void:
	GameState.insignias_conquistadas = ["a", "b", "c"]
	GameState.equipe_cubelins = [CreatureInstance.new("charizard", 40)]
	var z_muro := Zonas.z_divisa()
	var player := _mundo_com_player(z_muro + 4)
	await wait_physics_frames(3)
	assert_false(Zonas.divisa_aberta())
	assert_true(player.montaria.montar())
	Input.action_press("pular")
	await wait_physics_frames(60)
	assert_eq(player.montaria.modo, Montaria.AR)
	assert_gt(player.global_position.y, Y_CHAO + 5.0, "subiu")
	Input.action_press("mover_frente")
	await wait_physics_frames(90)
	assert_gte(player.global_position.z, Montaria.z_minimo(false) - 0.01, "parou na linha")
	assert_eq(Zonas.zona_de(player.global_position.x, player.global_position.z), Zonas.ZONA_INICIAL)


## Consolidação 08/nov: voando alto não desce (a queda machucaria); perto do
## chão desce. Sem montaria possível, o aviso diz o motivo com o nome.
func test_nao_desmonta_voando_alto() -> void:
	GameState.insignias_conquistadas = ["a", "b", "c"]
	GameState.equipe_cubelins = [CreatureInstance.new("charizard", 40)]
	var player := _mundo_com_player(80)
	await wait_physics_frames(3)
	assert_true(player.montaria.montar())
	Input.action_press("pular")
	await wait_physics_frames(60)
	Input.action_release("pular")
	assert_eq(player.montaria.modo, Montaria.AR)
	assert_gt(player.global_position.y, Y_CHAO + 1.0 + PES + Montaria.ALTURA_DESMONTAR_SEGURA)
	assert_false(player.montaria.alternar(), "recusa descer lá de cima")
	assert_true(player.montaria.montado)
	Input.action_press("agachar")
	await wait_physics_frames(240)
	Input.action_release("agachar")
	assert_true(player.montaria.pode_desmontar(), "pousou")
	assert_true(player.montaria.alternar())
	assert_false(player.montaria.montado)


func test_aviso_amigavel_quando_a_especie_nao_carrega() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("bulbasaur", 10)]
	var player := _mundo_com_player(80)
	await wait_physics_frames(3)
	watch_signals(EventBus)
	assert_false(player.montaria.montar())
	assert_signal_emitted_with_parameters(EventBus, "aviso", ["Bulbasaur não aguenta te carregar."])
