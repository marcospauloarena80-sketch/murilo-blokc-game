extends GutTest
## Auditoria QA-006: receita cinza na mochila não dizia por quê (missão 3, a
## picareta precisava de bancada). O motivo sai em texto curto para a tela.


func before_each() -> void:
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.insignias_conquistadas = []


func after_each() -> void:
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.insignias_conquistadas = []


func test_sem_bancada_diz_que_precisa_de_bancada() -> void:
	var mochila := InventoryModel.new(24)
	mochila.adicionar("tabua", 3)
	mochila.adicionar("graveto", 2)
	var receita := RecipeRegistry.get_receita("picareta_madeira")

	assert_eq(
		CraftService.motivo_em(mochila, null, receita, false), "Precisa de bancada na mochila"
	)
	assert_eq(CraftService.motivo_em(mochila, null, receita, true), "", "com bancada nada falta")


func test_sem_fornalha_diz_que_precisa_de_fornalha() -> void:
	var mochila := InventoryModel.new(24)
	mochila.adicionar("areia", 1)
	var receita := RecipeRegistry.get_receita("vidro")

	assert_eq(
		CraftService.motivo_em(mochila, null, receita, true, false),
		"Precisa de fornalha na mochila"
	)


func test_ingrediente_faltando_diz_quanto_falta_somando_os_dois_inventarios() -> void:
	var mochila := InventoryModel.new(24)
	var hotbar := InventoryModel.new(8)
	mochila.adicionar("tabua", 1)
	hotbar.adicionar("graveto", 2)
	var receita := RecipeRegistry.get_receita("picareta_madeira")

	assert_eq(CraftService.motivo_em(mochila, hotbar, receita, true), "Falta: Tábua ×2")
	assert_eq(
		CraftService.motivo_em(mochila, null, receita, false),
		"Precisa de bancada na mochila · Falta: Tábua ×2, Graveto ×2"
	)


func test_motivo_da_tela_cobre_insignia_e_some_quando_da_pra_craftar() -> void:
	GameState.inventario_mochila.adicionar("cristal_dourado", 3)
	GameState.inventario_mochila.adicionar("graveto", 2)
	GameState.inventario_mochila.adicionar("bancada", 1)
	var receita := RecipeRegistry.get_receita("picareta_cristal_dourado")

	## Auditoria QA-029: a insígnia tem o nome da arena, não do guardião (Renato).
	assert_eq(InventoryScreen.motivo_bloqueio(receita), "Precisa da Insígnia da Arena de Pedra")
	GameState.conquistar_insignia("pedra")
	assert_eq(InventoryScreen.motivo_bloqueio(receita), "")


func test_motivo_da_tela_usa_os_inventarios_do_jogador() -> void:
	GameState.inventario_mochila.adicionar("tabua", 3)
	GameState.inventario_hotbar.adicionar("graveto", 2)
	var receita := RecipeRegistry.get_receita("picareta_madeira")

	assert_eq(InventoryScreen.motivo_bloqueio(receita), "Precisa de bancada na mochila")
	GameState.inventario_hotbar.adicionar("bancada", 1)
	assert_eq(InventoryScreen.motivo_bloqueio(receita), "")
