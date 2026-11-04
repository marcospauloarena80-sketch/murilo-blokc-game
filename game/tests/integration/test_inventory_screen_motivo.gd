extends GutTest
## Auditoria QA-006: tocar (ou clicar) numa receita cinza mostra o motivo numa
## linha fixa acima do Fechar — dica de mouse não existe no celular.

const CENA_MOCHILA := preload("res://ui/inventory_screen/inventory_screen.tscn")


func before_each() -> void:
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.inventario_mochila.adicionar("tabua", 3)
	GameState.inventario_mochila.adicionar("graveto", 2)


func after_each() -> void:
	while GameState.telas_abertas.size() > 0:
		GameState.fechar_tela(GameState.telas_abertas[-1])
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)


func _botao_da_receita(tela: InventoryScreen, receita_id: String) -> Button:
	var receitas: Array[RecipeDef] = RecipeRegistry.todas()
	for i: int in range(receitas.size()):
		if receitas[i].id == receita_id:
			var linha: HBoxContainer = tela._lista_receitas.get_child(i)
			return linha.get_child(linha.get_child_count() - 1)
	return null


func _clicar(janela: SubViewport, posicao: Vector2) -> void:
	for apertado: bool in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = posicao
		evento.global_position = posicao
		evento.pressed = apertado
		janela.push_input(evento)


func _abrir_em(tamanho: Vector2i, toque: bool) -> Array:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	var tela := CENA_MOCHILA.instantiate() as InventoryScreen
	tela.forcar_toque = toque
	janela.add_child(tela)
	GameState.mudar_estado(GameState.State.PLAYING)
	tela._abrir()
	await get_tree().process_frame
	await get_tree().process_frame
	return [janela, tela]


func _tocar_picareta_cinza(janela: SubViewport, tela: InventoryScreen) -> Label:
	var botao := _botao_da_receita(tela, "picareta_madeira")
	assert_true(botao.disabled, "sem bancada a picareta fica cinza")
	var rolagem: ScrollContainer = tela.find_child("RolagemReceitas", true, false)
	rolagem.ensure_control_visible(botao)
	await get_tree().process_frame
	await get_tree().process_frame
	_clicar(janela, botao.get_global_rect().get_center())
	await get_tree().process_frame
	return tela.find_child("MotivoReceita", true, false) as Label


func test_no_toque_tocar_receita_cinza_mostra_o_motivo_na_tela() -> void:
	var tamanho := Vector2i(375, 812)
	var abertos: Array = await _abrir_em(tamanho, true)
	var janela: SubViewport = abertos[0]
	var tela: InventoryScreen = abertos[1]
	assert_eq(tela._grid_mochila.columns, 4, "4 colunas no celular")

	var motivo: Label = await _tocar_picareta_cinza(janela, tela)

	assert_not_null(motivo, "linha de motivo existe")
	if motivo == null:
		return
	assert_eq(motivo.text, "Picareta de Madeira: Precisa de bancada na mochila")
	var area := Rect2(Vector2.ZERO, tamanho)
	assert_true(motivo.is_visible_in_tree(), "motivo visível")
	assert_true(area.encloses(motivo.get_global_rect()), "motivo dentro da tela")
	var fechar: Button = tela.get_node("Control/Painel/Margem/VBox/BotaoFechar")
	assert_true(area.encloses(fechar.get_global_rect()), "Fechar continua visível")
	assert_false(
		motivo.get_global_rect().intersects(fechar.get_global_rect()), "não cobre o Fechar"
	)
	tela._fechar()


func test_no_desktop_clicar_receita_cinza_mostra_o_motivo_e_ele_se_atualiza() -> void:
	var abertos: Array = await _abrir_em(Vector2i(1280, 720), false)
	var janela: SubViewport = abertos[0]
	var tela: InventoryScreen = abertos[1]

	var motivo: Label = await _tocar_picareta_cinza(janela, tela)

	assert_not_null(motivo, "linha de motivo existe")
	if motivo == null:
		return
	assert_eq(motivo.text, "Picareta de Madeira: Precisa de bancada na mochila")
	GameState.inventario_mochila.adicionar("bancada", 1)
	tela._atualizar()
	assert_eq(motivo.text, "Picareta de Madeira: pronta para craftar")
	tela._fechar()


func test_antes_de_escolher_a_linha_ensina_a_tocar_na_receita_cinza() -> void:
	var abertos: Array = await _abrir_em(Vector2i(375, 812), true)
	var tela: InventoryScreen = abertos[1]
	var motivo := tela.find_child("MotivoReceita", true, false) as Label
	assert_not_null(motivo)
	if motivo == null:
		return
	assert_string_contains(motivo.text, "Toque")
	assert_string_contains(motivo.text, "cinza")
	tela._fechar()
