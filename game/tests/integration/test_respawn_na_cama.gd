extends GutTest
## Auditoria QA-021 (04/nov/2026): a cama marca o respawn em cama + (0,5; 1,0; 0,5),
## e a origem do jogador é o centro da cápsula, 0,95 acima dos pés. Ao morrer
## ele reaparecia com metade do corpo dentro da cama e não andava nem pulava
## mais; o autosave gravava essa posição e o Continuar carregava o jogador
## preso de novo.

const MainScene := preload("res://scenes/main.tscn")
const PlayerScene := preload("res://entities/player/player.tscn")
const ID_BLOCO_CAMA: int = 7  # data/blocks/cama.tres
const POS_CAMA := Vector3i(20, 50, 56)  ## sul da divisa (zona inicial, ADR-060)
const ALTURA_DOS_PES: float = 0.95
const Y_EM_PE_NA_CAMA: float = POS_CAMA.y + 1.0 + ALTURA_DOS_PES


func before_each() -> void:
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.vida_atual = GameState.vida_maxima
	GameState.ponto_respawn = Vector3(POS_CAMA) + Vector3(0.5, 1.0, 0.5)  ## como a cama marca


func after_each() -> void:
	GameState.vida_atual = GameState.vida_maxima
	GameState.ponto_respawn = Vector3(64, 45, 64)
	GameState.veio_de_continuar = false
	GameState.mudar_estado(GameState.State.BOOT)


func _colocar_cama(cm: ChunkManager) -> void:
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	cm.set_block(POS_CAMA, ID_BLOCO_CAMA)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)


func _jogador_com_cama() -> Player:
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	_colocar_cama(cm)
	var jogador := PlayerScene.instantiate() as Player
	add_child_autofree(jogador)
	return jogador


func test_morrer_com_respawn_na_cama_reaparece_em_pe_sobre_ela() -> void:
	var main_instance := MainScene.instantiate() as Node3D
	add_child_autofree(main_instance)
	_colocar_cama(main_instance.get_node("ChunkManager"))
	var jogador: Player = main_instance._player
	GameState.vida_atual = 0

	main_instance._verificar_morte()
	await wait_physics_frames(30)

	assert_true(jogador.is_on_floor(), "em pé sobre a cama, não dentro dela")
	assert_almost_eq(jogador.global_position.y, Y_EM_PE_NA_CAMA, 0.05)


func test_cair_do_mundo_com_respawn_na_cama_reaparece_em_pe_sobre_ela() -> void:
	var jogador := _jogador_com_cama()
	jogador.global_position = Vector3(POS_CAMA.x + 0.5, -25.0, POS_CAMA.z + 0.5)
	jogador.velocity = Vector3.ZERO
	jogador.set_physics_process(true)

	await wait_physics_frames(30)

	assert_true(jogador.is_on_floor(), "em pé sobre a cama, não dentro dela")
	assert_almost_eq(jogador.global_position.y, Y_EM_PE_NA_CAMA, 0.05)


## Saves gravados com o jogador já preso também voltam a andar.
func test_continuar_com_o_jogador_salvo_dentro_da_cama_sai_de_dentro() -> void:
	var jogador := _jogador_com_cama()
	GameState.veio_de_continuar = true
	jogador.global_position = GameState.ponto_respawn

	jogador._ao_area_pronta()
	await wait_physics_frames(30)

	assert_true(jogador.is_on_floor(), "em pé sobre a cama, não dentro dela")
	assert_almost_eq(jogador.global_position.y, Y_EM_PE_NA_CAMA, 0.05)
