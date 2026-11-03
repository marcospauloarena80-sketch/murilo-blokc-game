extends GutTest
## Economia (ADR-043): loja, limites, saldo, espaço, Criativo e bônus de troféu.


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func test_catalogo_carrega_e_nao_vende_bola_mestra() -> void:
	assert_gt(Loja.produtos().size(), 10)
	assert_true(Loja.produto("bola_mestra").is_empty())
	for produto: Dictionary in Loja.produtos():
		assert_gt(int(produto["preco"]), 0, String(produto["item"]))


func test_compra_debita_entrega_e_registra() -> void:
	GameState.moedas = 100
	assert_eq(Loja.comprar("poke_bola", 3), "")
	assert_eq(GameState.moedas, 40)
	assert_eq(Bolsa.contar("poke_bola"), 3)


func test_sem_saldo_nao_compra_nem_muda_nada() -> void:
	GameState.moedas = 19
	assert_eq(Loja.comprar("poke_bola", 1), "Moedas insuficientes.")
	assert_eq(GameState.moedas, 19)
	assert_eq(Bolsa.contar("poke_bola"), 0)


func test_requisito_de_insignias() -> void:
	GameState.moedas = 1000
	assert_string_contains(Loja.comprar("ultra_bola", 1), "insígnia")
	GameState.insignias_conquistadas.assign(["ginasio_normal", "a", "b"])
	assert_eq(Loja.comprar("ultra_bola", 1), "")


func test_item_unico_so_uma_vez_mesmo_depois_do_save() -> void:
	GameState.moedas = 5000
	GameState.insignias_conquistadas.assign(["ginasio_normal"])
	assert_eq(Loja.restante("melhoria"), 1)
	assert_eq(Loja.comprar("melhoria", 1), "")
	assert_eq(Loja.restante("melhoria"), 0)
	GameState.campanha = Campanha.carregar_serializado(GameState.campanha.serializar())
	assert_eq(Loja.comprar("melhoria", 1), "Item único: já comprado.")
	assert_eq(Bolsa.contar("melhoria"), 1)


func test_sem_espaco_nao_compra() -> void:
	GameState.moedas = 100000
	for i in range(GameState.inventario_mochila.tamanho):
		GameState.inventario_mochila.adicionar("pedra", 64)
	for i in range(GameState.inventario_hotbar.tamanho):
		GameState.inventario_hotbar.adicionar("terra", 64)
	assert_eq(Loja.comprar("poke_bola", 1), "Sem espaço na barra e na mochila.")
	assert_eq(GameState.moedas, 100000)


func test_criativo_nao_usa_loja() -> void:
	ModoCriativo.iniciar(Campanha.new())
	GameState.moedas = 1000
	assert_string_contains(Loja.comprar("poke_bola", 1), "Criativo")


func test_bonus_de_xp_do_trofeu() -> void:
	var campanha := Campanha.new()
	assert_eq(campanha.bonus_xp(), 1.0)
	campanha.trofeus.append("Amuleto do Treinador")
	assert_almost_eq(campanha.bonus_xp(), 1.1, 0.001)
	campanha.trofeus.append("Cristal do Mestre")
	assert_almost_eq(campanha.bonus_xp(), 1.2, 0.001)


func test_organizar_junta_pilhas_e_ordena_por_categoria() -> void:
	var mochila := GameState.inventario_mochila
	mochila.adicionar("pedra", 10)
	mochila.adicionar("poke_bola", 2)
	mochila._slots[5] = {"item_id": "pedra", "quantidade": 5}
	Bolsa.organizar(mochila)
	assert_eq(mochila.get_item_id(0), "poke_bola")
	assert_eq(mochila.get_item_id(1), "pedra")
	assert_eq(mochila.get_quantidade(1), 15)
	assert_eq(mochila.contar("pedra"), 15)


func test_moedas_de_missao_so_na_primeira_vez() -> void:
	var tracker := QuestTracker.new()
	add_child_autofree(tracker)
	var quest := QuestRegistry.get_quest("quest_r3_cacador")
	GameState.iniciar_quest("quest_r3_cacador")
	tracker._concluir_quest(quest)
	assert_eq(GameState.moedas, quest.recompensa_moedas)
	tracker._concluir_quest(quest)
	assert_eq(GameState.moedas, quest.recompensa_moedas, "repetível não paga moedas de novo")
