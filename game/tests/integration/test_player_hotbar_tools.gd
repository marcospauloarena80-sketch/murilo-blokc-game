extends GutTest
## Ver docs/07-DECISOES.md (MB-020, F4) — ferramentas afetam velocidade de quebra
## e colocar bloco usa o item selecionado na hotbar real (não mais o seletor
## numérico temporário do F2).

const PlayerScene := preload("res://entities/player/player.tscn")


func before_each() -> void:
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.hotbar_selecionado = 0


func test_sem_ferramenta_multiplicador_e_1() -> void:
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	assert_eq(player._multiplicador_ferramenta_atual(), 1.0)


func test_com_picareta_de_pedra_selecionada_multiplicador_e_3_5() -> void:
	GameState.inventario_hotbar.adicionar("picareta_pedra", 1)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	assert_eq(player._multiplicador_ferramenta_atual(), 3.5)


func test_item_nao_ferramenta_selecionado_multiplicador_e_1() -> void:
	GameState.inventario_hotbar.adicionar("tabua", 5)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	assert_eq(player._multiplicador_ferramenta_atual(), 1.0)


func test_colocar_bloco_consome_item_placeavel_da_hotbar() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	## Geração de chunk é time-sliced (ADR-026) — precisa existir antes de
	## colocar bloco na posição de teste.
	while cm.tem_chunks_pendentes():
		cm._process(0.0)

	GameState.inventario_hotbar.adicionar("pedra", 5)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	player._tentar_colocar_bloco(Vector3i(3, 40, 3))

	assert_eq(cm.get_block(Vector3i(3, 40, 3)), 3, "deveria ter colocado pedra")
	assert_eq(GameState.inventario_hotbar.contar("pedra"), 4, "deveria ter consumido 1")


func test_colocar_bloco_em_celula_ocupada_nao_substitui_nem_consome() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	cm.set_block(Vector3i(3, 40, 3), 2)  # terra ocupando o destino

	GameState.inventario_hotbar.adicionar("pedra", 5)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	player._tentar_colocar_bloco(Vector3i(3, 40, 3))

	assert_eq(cm.get_block(Vector3i(3, 40, 3)), 2, "bloco sólido não deve ser substituído")
	assert_eq(GameState.inventario_hotbar.contar("pedra"), 5, "não deveria ter consumido")


func test_colocar_bloco_sobre_agua_substitui_a_agua_e_consome_item() -> void:
	## Lago raso, mirando o fundo (Ciclo 4): o destino "adjacente" é a célula
	## de água, que precisa aceitar o bloco em vez de ignorar o clique.
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	cm.set_block(Vector3i(3, 40, 3), BlockRegistry.AGUA_ID)

	GameState.inventario_hotbar.adicionar("pedra", 5)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	player._tentar_colocar_bloco(Vector3i(3, 40, 3))

	assert_eq(cm.get_block(Vector3i(3, 40, 3)), 3, "a pedra deveria substituir a água")
	assert_eq(GameState.inventario_hotbar.contar("pedra"), 4, "deveria ter consumido 1")


func test_colocar_sem_item_na_hotbar_nao_faz_nada() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 2
	add_child_autofree(cm)

	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	player._tentar_colocar_bloco(Vector3i(3, 40, 3))

	assert_eq(cm.get_block(Vector3i(3, 40, 3)), BlockRegistry.AR_ID)


func test_colocar_item_nao_placeavel_nao_faz_nada() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 3
	add_child_autofree(cm)

	GameState.inventario_hotbar.adicionar("picareta_pedra", 1)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	player._tentar_colocar_bloco(Vector3i(3, 40, 3))

	assert_eq(cm.get_block(Vector3i(3, 40, 3)), BlockRegistry.AR_ID)
	assert_eq(
		GameState.inventario_hotbar.contar("picareta_pedra"), 1, "ferramenta não deve ser consumida"
	)


func test_colocar_bloco_onde_o_mundo_nao_aceita_nao_consome_item() -> void:
	## Acima do topo do mundo (ou fora dele / em chunk não gerado) o set_block
	## é ignorado em silêncio; o item sumia da hotbar sem bloco nenhum.
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	GameState.inventario_hotbar.adicionar("pedra", 5)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	player._tentar_colocar_bloco(Vector3i(3, ChunkData.SIZE_V, 3))
	player._tentar_colocar_bloco(Vector3i(-1, 40, 3))

	assert_eq(GameState.inventario_hotbar.contar("pedra"), 5, "nada colocado, nada gasto")


func test_colocar_bloco_dentro_do_proprio_corpo_nao_acontece() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)
	while cm.tem_chunks_pendentes():
		cm._process(0.0)
	GameState.inventario_hotbar.adicionar("pedra", 5)
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player.global_position = Vector3(3.5, 41.0, 3.5)  # pés em y=40,05

	player._tentar_colocar_bloco(Vector3i(3, 40, 3))

	assert_eq(cm.get_block(Vector3i(3, 40, 3)), 0, "a célula dos pés pertence ao jogador")
	assert_eq(GameState.inventario_hotbar.contar("pedra"), 5, "nada gasto")


## Consolidação 08/nov: no PC o botão direito com comida na mão come (antes só a
## tecla R) e a rodinha do mouse troca o slot.
func test_botao_direito_com_maca_come_em_vez_de_colocar() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.hotbar_selecionado = 0
	GameState.inventario_hotbar.adicionar("maca", 2)
	GameState.fome_atual = 5
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player._tentar_colocar_bloco(Vector3i(3, 40, 3))
	assert_eq(GameState.inventario_hotbar.contar("maca"), 1, "comeu uma maçã")
	assert_gt(GameState.fome_atual, 5)


func test_sem_fome_maca_nao_e_gasta() -> void:
	GameState.inventario_hotbar.adicionar("maca", 1)
	GameState.fome_atual = GameState.fome_maxima
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player._tentar_comer()
	assert_eq(GameState.inventario_hotbar.contar("maca"), 1)


func test_rodinha_do_mouse_troca_o_slot() -> void:
	GameState.current_state = GameState.State.PLAYING
	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)
	player._girar_slot(1)
	assert_eq(GameState.hotbar_selecionado, 1)
	player._girar_slot(-1)
	player._girar_slot(-1)
	assert_eq(GameState.hotbar_selecionado, 7, "volta ao último")
