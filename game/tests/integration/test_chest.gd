extends GutTest
## Ver docs/01-GDD.md (baú) e docs/07-DECISOES.md ADR-018 — baú persistido no
## mundo, aberto via "interagir" (E), transferência bidirecional com a mochila.

const ChestScreenScene := preload("res://ui/chest_screen/chest_screen.tscn")
const PlayerScene := preload("res://entities/player/player.tscn")


func before_each() -> void:
	GameState.baus = {}
	GameState.inventario_mochila = InventoryModel.new(24)


func after_each() -> void:
	GameState.baus = {}


func test_interagir_com_bau_emite_chest_requested_com_chave_certa() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 44
	add_child_autofree(cm)
	## Geração de chunk é time-sliced (ADR-026) — precisa existir antes de
	## dar set_block na posição de teste.
	while cm.tem_chunks_pendentes():
		cm._process(0.0)

	var pos := Vector3i(7, 40, 7)
	cm.set_block(pos, 8)  # id do baú

	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	var recebido: Array = [""]
	var callback := func(chave: String) -> void: recebido[0] = chave
	EventBus.chest_requested.connect(callback)

	player._processar_interacao(pos)

	EventBus.chest_requested.disconnect(callback)
	assert_eq(recebido[0], GameState.chave_posicao(pos))


func test_abrir_pausa_o_jogo_e_mostra_a_tela() -> void:
	GameState.mudar_estado(GameState.State.PLAYING)
	var tela := ChestScreenScene.instantiate() as ChestScreen
	add_child_autofree(tela)

	tela._abrir("1,2,3")

	assert_true(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PAUSED)


func test_fechar_despausa_o_jogo_e_esconde_a_tela() -> void:
	var tela := ChestScreenScene.instantiate() as ChestScreen
	add_child_autofree(tela)
	tela._abrir("1,2,3")

	tela._fechar()

	assert_false(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func test_clicar_slot_do_bau_move_stack_pra_mochila() -> void:
	var chave := "4,5,6"
	GameState.obter_bau(chave).adicionar("pedra", 3)
	var tela := ChestScreenScene.instantiate() as ChestScreen
	add_child_autofree(tela)
	tela._abrir(chave)

	tela._ao_clicar_bau(0)

	assert_eq(GameState.inventario_mochila.contar("pedra"), 3)
	assert_true(GameState.obter_bau(chave).slot_vazio(0))


func test_clicar_slot_da_mochila_move_stack_pro_bau() -> void:
	var chave := "7,8,9"
	GameState.inventario_mochila.adicionar("tronco", 2)
	var tela := ChestScreenScene.instantiate() as ChestScreen
	add_child_autofree(tela)
	tela._abrir(chave)

	tela._ao_clicar_mochila(0)

	assert_eq(GameState.obter_bau(chave).contar("tronco"), 2)
	assert_true(GameState.inventario_mochila.slot_vazio(0))


func test_clicar_slot_vazio_nao_faz_nada() -> void:
	var chave := "10,11,12"
	var tela := ChestScreenScene.instantiate() as ChestScreen
	add_child_autofree(tela)
	tela._abrir(chave)

	tela._ao_clicar_bau(0)
	tela._ao_clicar_mochila(0)

	assert_true(GameState.obter_bau(chave).slot_vazio(0))
	assert_true(GameState.inventario_mochila.slot_vazio(0))


func _abrir_em(tamanho: Vector2i) -> ChestScreen:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	var tela := ChestScreenScene.instantiate() as ChestScreen
	janela.add_child(tela)
	GameState.mudar_estado(GameState.State.PLAYING)
	tela._abrir("1,2,3")
	await get_tree().process_frame
	await get_tree().process_frame
	return tela


## Auditoria do Ginásio Normal GN-02/GN-03 (05/nov/2026): o painel tinha 520×520
## fixos. No celular deitado o Fechar ficava abaixo da tela (jogador preso) e em
## pé o painel saía cortado dos lados.
func test_no_celular_bau_mochila_e_fechar_cabem_na_tela() -> void:
	for tamanho: Vector2i in [Vector2i(412, 915), Vector2i(915, 412), Vector2i(863, 360)]:
		var tela: ChestScreen = await _abrir_em(tamanho)
		var area := Rect2(Vector2.ZERO, tamanho)
		var painel: Control = tela.get_node("Control/Painel")
		assert_true(area.encloses(painel.get_global_rect()), "painel cabe em %s" % tamanho)
		assert_true(
			area.encloses(tela._botao_fechar.get_global_rect()), "Fechar visível em %s" % tamanho
		)
		for botao: Button in [tela._botoes_bau[23], tela._botoes_mochila[23]]:
			assert_true(
				area.encloses(botao.get_global_rect()), "último slot visível em %s" % tamanho
			)
		var fim_grades := maxf(
			tela._grid_bau.get_global_rect().end.y, tela._grid_mochila.get_global_rect().end.y
		)
		assert_lt(
			tela._botao_fechar.get_global_rect().position.y - fim_grades,
			40.0,
			"painel sem sobra embaixo em %s" % tamanho
		)
		tela._fechar()
		tela.get_parent().free()


func test_em_tela_bem_pequena_o_fechar_continua_a_vista() -> void:
	for tamanho: Vector2i in [Vector2i(667, 375), Vector2i(360, 640)]:
		var tela: ChestScreen = await _abrir_em(tamanho)
		var area := Rect2(Vector2.ZERO, tamanho)
		var painel: Control = tela.get_node("Control/Painel")
		assert_true(area.encloses(painel.get_global_rect()), "painel cabe em %s" % tamanho)
		assert_true(
			area.encloses(tela._botao_fechar.get_global_rect()), "Fechar visível em %s" % tamanho
		)
		tela._fechar()
		tela.get_parent().free()


func test_no_desktop_o_bau_continua_igual() -> void:
	var tela: ChestScreen = await _abrir_em(Vector2i(1920, 1080))
	var painel: Control = tela.get_node("Control/Painel")
	assert_eq(painel.size.x, 520.0, "largura do desktop")
	assert_eq(tela._grid_bau.columns, 6)
	assert_eq(tela._grid_mochila.columns, 6)
	assert_lt(
		tela._grid_bau.get_global_rect().end.y,
		tela._grid_mochila.get_global_rect().position.y,
		"baú em cima da mochila"
	)
	tela._fechar()
	tela.get_parent().free()
