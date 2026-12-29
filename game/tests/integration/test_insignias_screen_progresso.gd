extends GutTest
## Estojo (pedido 4): barra da campanha, próximo desafio, estados
## conquistada/desbloqueada/bloqueada e atualização com o estojo aberto.


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela() -> InsigniasScreen:
	var janela := SubViewport.new()
	janela.size = Vector2i(1280, 720)
	add_child_autofree(janela)
	var tela := InsigniasScreen.new()
	janela.add_child(tela)
	tela.abrir()
	return tela


func test_estados_distintos_e_proximo_desafio() -> void:
	var tela := _tela()
	var segundo := GameState.campanha.sequencia[1]
	var terceiro := GameState.campanha.sequencia[2]
	assert_eq(tela.estado_de("normal"), ProgressoCampanha.DESBLOQUEADA)
	assert_eq(tela.estado_de(segundo), ProgressoCampanha.BLOQUEADA)
	assert_eq(tela._barra_campanha.value, 0.0)
	assert_eq(tela._barra_campanha.max_value, 18.0)
	assert_string_contains(tela._proximo.text, "Próximo desafio: Ginásio Normal")
	var normal: Button = tela._ranhuras["normal"]
	var bloqueada: Button = tela._ranhuras[terceiro]
	assert_true(normal.has_theme_stylebox_override("normal"), "contorno dourado")
	assert_false(bloqueada.has_theme_stylebox_override("normal"))
	assert_lt(bloqueada.self_modulate.a, 1.0, "bloqueada apagada")
	tela.selecionar("normal")
	assert_string_contains(tela._detalhe.text, "próximo desafio")
	tela.selecionar(terceiro)
	assert_string_contains(tela._detalhe.text, "Bloqueado")


func test_ganhar_insignia_com_o_estojo_aberto_atualiza() -> void:
	var tela := _tela()
	GameState.campanha.registrar_vitoria("ginasio_normal", false)
	GameState.conquistar_insignia("ginasio_normal")
	assert_string_contains(tela._titulo.text, "1/18")
	assert_eq(tela._barra_campanha.value, 1.0)
	assert_eq(tela.estado_de("normal"), ProgressoCampanha.CONQUISTADA)
	var icone: TextureRect = tela._ranhuras["normal"].get_node("Icone")
	assert_eq(icone.modulate, Color.WHITE)
	assert_eq(tela.estado_de(GameState.campanha.sequencia[1]), ProgressoCampanha.DESBLOQUEADA)
	assert_string_contains(tela._proximo.text, "Ginásio Pedra")
