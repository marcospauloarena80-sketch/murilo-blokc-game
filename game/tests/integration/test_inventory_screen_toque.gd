extends GutTest
## ADR-051: no celular a lista de receitas passava da tela e escondia o Fechar,
## deixando o jogador preso na mochila.

const CENA_MOCHILA := preload("res://ui/inventory_screen/inventory_screen.tscn")


func after_each() -> void:
	while GameState.telas_abertas.size() > 0:
		GameState.fechar_tela(GameState.telas_abertas[-1])
	GameState.mudar_estado(GameState.State.PLAYING)


func test_no_toque_tudo_cabe_na_tela_e_o_fechar_aparece() -> void:
	for tamanho: Vector2i in [Vector2i(375, 812), Vector2i(412, 839), Vector2i(863, 360)]:
		var janela := SubViewport.new()
		janela.size = tamanho
		add_child_autofree(janela)
		var tela := CENA_MOCHILA.instantiate() as InventoryScreen
		tela.forcar_toque = true
		janela.add_child(tela)
		GameState.mudar_estado(GameState.State.PLAYING)
		tela._abrir()
		await get_tree().process_frame
		await get_tree().process_frame
		var area := Rect2(Vector2.ZERO, tamanho)
		var painel: Control = tela.get_node("Control/Painel")
		assert_true(area.encloses(painel.get_global_rect()), "painel cabe em %s" % tamanho)
		var fechar: Button = tela.get_node("Control/Painel/Margem/VBox/BotaoFechar")
		assert_true(area.encloses(fechar.get_global_rect()), "Fechar visível em %s" % tamanho)
		assert_gte(fechar.size.y, 44.0, "Fechar tocável")
		assert_not_null(tela.find_child("RolagemReceitas", true, false), "receitas rolam")
		tela._fechar()
		janela.free()


## Auditoria QA (03/nov/2026): no desktop a lista também passava da tela, em
## 1280x720 e até em 1920x1080, escondendo a mochila, a receita de Tábua da
## missão 2 e o Fechar. Agora rola como no toque; colunas e textos de mouse ficam.
func test_no_desktop_tudo_cabe_na_tela_e_os_textos_de_mouse_ficam() -> void:
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var janela := SubViewport.new()
		janela.size = tamanho
		add_child_autofree(janela)
		var tela := CENA_MOCHILA.instantiate() as InventoryScreen
		janela.add_child(tela)
		GameState.mudar_estado(GameState.State.PLAYING)
		tela._abrir()
		await get_tree().process_frame
		await get_tree().process_frame
		var area := Rect2(Vector2.ZERO, tamanho)
		var painel: Control = tela.get_node("Control/Painel")
		assert_true(area.encloses(painel.get_global_rect()), "painel cabe em %s" % tamanho)
		var fechar: Button = tela.get_node("Control/Painel/Margem/VBox/BotaoFechar")
		assert_true(area.encloses(fechar.get_global_rect()), "Fechar visível em %s" % tamanho)
		assert_true(
			area.encloses(tela._grid_mochila.get_global_rect()), "mochila visível em %s" % tamanho
		)
		assert_not_null(tela.find_child("RolagemReceitas", true, false), "receitas rolam")
		assert_eq(tela._grid_mochila.columns, 6, "colunas do desktop")
		var titulo: Label = tela.find_child("TituloMochila", true, false)
		assert_string_contains(titulo.text, "clique")
		tela._fechar()
		janela.free()
