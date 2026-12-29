extends GutTest
## UI-DETALHE (08/nov): placa da barra de itens, nome do item ao trocar de slot
## e moedas com moeda de pixel.

const CENA_HUD := preload("res://ui/hud/hud.tscn")


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_hotbar.adicionar("poke_bola", 3)
	GameState.inventario_hotbar.adicionar("tocha", 2)
	GameState.hotbar_selecionado = 0


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func test_trocar_de_slot_mostra_o_nome_do_item_e_some() -> void:
	var hud: Hud = CENA_HUD.instantiate()
	add_child_autofree(hud)
	hud._process(0.0)
	var nome: Label = hud.find_child("NomeItem", true, false)
	assert_false(nome.visible, "não aparece ao abrir o jogo")
	GameState.hotbar_selecionado = 1
	hud._process(0.0)
	assert_true(nome.visible)
	assert_eq(nome.text, ItemRegistry.get_item("tocha").nome)
	await wait_seconds(PlacaHotbar.DURACAO_NOME + 0.6)
	assert_false(nome.visible, "esmaece sozinho")
	GameState.hotbar_selecionado = 5
	hud._process(0.0)
	assert_false(nome.visible, "slot vazio não mostra nome")


func test_placa_fica_atras_da_barra_e_moedas_tem_icone() -> void:
	var hud: Hud = CENA_HUD.instantiate()
	add_child_autofree(hud)
	await get_tree().process_frame
	hud._process(0.0)
	var placa: Control = hud.find_child("PlacaHotbar", true, false)
	var barra: Control = hud.find_child("HotbarContainer", true, false)
	assert_lt(placa.get_index(), barra.get_index(), "placa por baixo")
	assert_true(placa.get_global_rect().encloses(barra.get_global_rect()))
	assert_eq(placa.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	var moedas: Label = hud.find_child("Moedas", true, false)
	assert_not_null(moedas.get_node_or_null("IconeMoeda"))
