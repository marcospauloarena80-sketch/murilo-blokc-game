extends GutTest
## Prêmio com a bolsa cheia (Missão 3): o que não cabe cai no chão aos pés do
## jogador; nada some depois de a recompensa única ser marcada como entregue.


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func _encher_bolsa() -> void:
	for i in range(GameState.inventario_mochila.tamanho):
		GameState.inventario_mochila.adicionar("pedra", 999)
	for i in range(GameState.inventario_hotbar.tamanho):
		GameState.inventario_hotbar.adicionar("pedra", 999)


func test_com_espaco_vai_para_a_bolsa() -> void:
	assert_eq(LootSpawner.entregar_premio("poke_bola", 3), 0)
	assert_eq(GameState.inventario_mochila.contar("poke_bola"), 3)


func test_bolsa_cheia_derruba_o_premio_no_chao() -> void:
	_encher_bolsa()
	var loot := LootSpawner.new()
	add_child_autofree(loot)
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	add_child_autofree(jogador)
	jogador.global_position = Vector3(10, 40, 10)
	assert_eq(LootSpawner.entregar_premio("poke_bola", 3), 0)
	var drops := loot.get_children()
	assert_eq(drops.size(), 1)
	assert_eq((drops[0] as ItemDrop).item_id, "poke_bola")
	assert_eq((drops[0] as ItemDrop).quantidade, 3)


func test_sem_mundo_devolve_a_sobra() -> void:
	_encher_bolsa()
	assert_eq(LootSpawner.entregar_premio("poke_bola", 3), 3)
