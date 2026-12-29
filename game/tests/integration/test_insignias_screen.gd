extends GutTest
## Estojo de Insígnias (10.7): 18 ranhuras, aba Medalhas, abre/fecha pela
## pilha de telas, cabe no celular em pé e deitado; animação de conquista.


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela_na_janela(tamanho: Vector2i) -> InsigniasScreen:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	var tela := InsigniasScreen.new()
	janela.add_child(tela)
	return tela


func test_abre_e_fecha_pela_pilha_de_telas() -> void:
	assert_true(InputMap.has_action("insignias"), "tecla K")
	var tela := _tela_na_janela(Vector2i(1280, 720))
	assert_false(tela.visible)
	tela.abrir()
	assert_true(tela.visible)
	assert_has(GameState.telas_abertas, "insignias")
	assert_eq(GameState.current_state, GameState.State.PAUSED)
	tela.fechar_tela()
	assert_false(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func test_conquistada_colorida_e_bloqueada_silhueta() -> void:
	GameState.conquistar_insignia("ginasio_rock")
	var tela := _tela_na_janela(Vector2i(1280, 720))
	tela.abrir()
	assert_eq(tela._grade.get_child_count(), 18)
	assert_string_contains(tela._titulo.text, "1/18")
	var rocha: TextureRect = tela._ranhuras["rock"].get_node("Icone")
	var fogo: TextureRect = tela._ranhuras["fire"].get_node("Icone")
	assert_eq(rocha.modulate, Color.WHITE)
	assert_eq(fogo.modulate, InsigniasScreen.COR_SILHUETA)
	tela.selecionar("rock")
	assert_string_contains(tela._detalhe.text, "Conquistada")
	tela.selecionar("fire")
	assert_string_contains(tela._detalhe.text, "para conquistar")


func test_aba_medalhas_mostra_o_nivel() -> void:
	Insignias.registrar(GameState.medalhas, Insignias.CAPTURAS, 12)
	var tela := _tela_na_janela(Vector2i(1280, 720))
	tela.abrir()
	tela.mostrar_aba("medalhas")
	assert_false(tela._grade.visible)
	assert_eq(tela._medalhas.get_child_count(), 21)
	var colecionador: Label = tela._medalhas.get_child(0).get_child(0)
	assert_string_contains(colecionador.text, "Bronze")
	assert_string_contains(colecionador.text, "12")


func _assert_cabe(tamanho: Vector2i) -> void:
	var tela := _tela_na_janela(tamanho)
	tela.abrir()
	for aba: String in ["insignias", "medalhas"]:
		tela.mostrar_aba(aba)
		await get_tree().process_frame
		await get_tree().process_frame
		var area := Rect2(Vector2.ZERO, Vector2(tamanho))
		var painel := tela._painel.get_global_rect()
		assert_true(area.encloses(painel), "%s %s: painel %s" % [tamanho, aba, painel])
		var fechar: Button = tela._painel.find_child("BotaoFechar", true, false)
		assert_true(
			area.encloses(fechar.get_global_rect()), "%s %s: Fechar visível" % [tamanho, aba]
		)
		assert_gte(fechar.size.y, 44.0, "alvo de toque")
		if aba == "insignias":
			assert_lte(
				tela._grade.get_global_rect().end.x, painel.end.x, "%s: grade sem corte" % tamanho
			)
	assert_eq(tela._grade.columns, 3 if tamanho.x < tamanho.y else 6)


func test_cabe_no_celular_em_pe() -> void:
	await _assert_cabe(Vector2i(375, 812))


func test_cabe_no_celular_deitado() -> void:
	await _assert_cabe(Vector2i(812, 375))


func test_animacao_de_conquista_sem_bloquear() -> void:
	var anim := InsigniaConquista.new()
	add_child_autofree(anim)
	EventBus.insignia_conquistada.emit("pedra")
	assert_false(anim.tocando(), "arena antiga não tem insígnia no estojo")
	GameState.conquistar_insignia("ginasio_rock")
	assert_true(anim.tocando())
	assert_true(anim.visible)
	assert_eq(anim.texto_atual(), "Insígnia Pedra conquistada!")
	assert_eq(GameState.current_state, GameState.State.PLAYING, "não entra na pilha")
	await wait_seconds(InsigniaConquista.DURACAO_SEG + 0.3)
	assert_false(anim.tocando())
	assert_false(anim.visible)
