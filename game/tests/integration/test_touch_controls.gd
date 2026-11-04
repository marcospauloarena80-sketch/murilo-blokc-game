extends "res://tests/integration/base_toque.gd"
## ADR-051: botões fixos, menu rápido, telas e layout dos controles de toque.


func test_sem_tela_de_toque_nada_aparece() -> void:
	## No desktop os botões cobriam o "Jogar" do criador e poluíam a tela; no
	## ambiente de teste headless não há tela de toque.
	var controles := _controles(false)
	await get_tree().process_frame
	assert_false(controles.get_node("Controles").visible)


func test_com_tela_de_toque_mostra_so_os_botoes_fixos() -> void:
	var controles := _controles()
	await get_tree().process_frame
	assert_true(controles.get_node("Controles").visible)
	for nome: String in ["BotaoPular", "BotaoAcao", "BotaoMochila", "BotaoMenu", "BotaoPausa"]:
		assert_true(controles.get_node("Controles/" + nome).visible, "%s visível" % nome)
	assert_false(controles.get_node("Controles/BotaoDescer").visible, "Descer só voando")
	for nome: String in ["BotaoQuebrar", "BotaoColocar", "BotaoInteragir", "Poderes"]:
		assert_null(controles.find_child(nome, true, false), "%s não existe mais" % nome)


func test_botoes_nao_guardam_foco_nem_pegam_o_clique_emulado() -> void:
	## Sem foco: Espaço/Enter reativavam o último botão tocado. Sem clique: o
	## Godot só emula mouse com o 1º dedo; os botões são tratados pelo índice.
	var controles := _controles()
	for botao: Button in controles.botoes():
		assert_eq(botao.focus_mode, Control.FOCUS_NONE, "%s sem foco" % botao.name)
		assert_eq(botao.mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s sem clique" % botao.name)


func test_some_na_criacao_de_personagem_e_volta_jogando() -> void:
	var controles := _controles()
	GameState.mudar_estado(GameState.State.CHARACTER_CREATION)
	await get_tree().process_frame
	assert_false(controles.get_node("Controles").visible)
	GameState.mudar_estado(GameState.State.PLAYING)
	await get_tree().process_frame
	assert_true(controles.get_node("Controles").visible)


func test_mochila_abre_o_inventario() -> void:
	## Regressão: Input.action_press não gera InputEvent, e o InventoryScreen
	## abre em _unhandled_input — o botão precisa despachar um InputEventAction.
	var inventario := InventoryScreenScene.instantiate() as InventoryScreen
	add_child_autofree(inventario)
	var controles := _controles()
	_tocar_botao(controles, "mochila")
	await get_tree().process_frame
	assert_true(inventario.visible, "a Mochila deve abrir o inventário")
	assert_eq(GameState.current_state, GameState.State.PAUSED)


func test_pausa_abre_a_tela_de_pausa() -> void:
	var pausa := PauseScreenScene.instantiate() as PauseScreen
	add_child_autofree(pausa)
	var controles := _controles()
	_tocar_botao(controles, "pausa")
	await get_tree().process_frame
	assert_true(pausa.visible)
	assert_eq(GameState.current_state, GameState.State.PAUSED)


func test_botao_acao_fica_desligado_sem_alvo_e_mostra_a_acao_do_alvo() -> void:
	var jogador := _jogador()
	jogador.set_physics_process(false)  ## sem mundo, a mira zeraria o alvo
	var controles := _controles()
	await get_tree().process_frame
	var acao: Button = controles.get_node("Controles/BotaoAcao")
	assert_true(acao.disabled, "sem alvo, nada a fazer")
	jogador.alvo_tipo = "npc"
	controles._atualizar_botoes()
	assert_eq(acao.text, "Falar")
	assert_false(acao.disabled)


func test_criativo_dois_toques_no_pular_voam_e_aventura_nao() -> void:
	var jogador := _jogador()
	var controles := _controles()
	GameState.modo = GameState.MODO_CRIATIVO
	_tocar_botao(controles, "pular")
	_tocar_botao(controles, "pular")
	assert_true(Input.is_action_pressed("voar"), "Criativo: duplo toque manda voar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	GameState.modo = GameState.MODO_AVENTURA
	_tocar_botao(controles, "pular")
	_tocar_botao(controles, "pular")
	assert_false(Input.is_action_pressed("voar"), "Aventura: pulo nunca liga voo")
	assert_false(jogador.poderes.voando)


func test_descer_aparece_so_voando() -> void:
	var jogador := _jogador()
	var controles := _controles()
	await get_tree().process_frame
	var descer: Button = controles.get_node("Controles/BotaoDescer")
	assert_false(descer.visible)
	jogador.poderes.voando = true
	await get_tree().process_frame
	assert_true(descer.visible)
	assert_eq(descer.text, "Pousar", "Aventura: Descer pousa")
	_tocar_botao(controles, "descer")
	assert_false(jogador.poderes.voando)


func test_menu_rapido_abre_pausa_o_jogo_e_fecha_ao_tocar_fora() -> void:
	_jogador()
	var controles := _controles()
	_tocar_botao(controles, "menu")
	var menu: MenuToque = controles.get_node("MenuToque")
	assert_true(menu.aberto())
	assert_eq(GameState.current_state, GameState.State.PAUSED, "menu aberto não move nem gira")
	var textos: Array[String] = []
	for botao: Button in menu.itens():
		textos.append(botao.text)
	for esperado: String in ["Equipe", "Caderno", "Mochila", "Ginásios", "Mapa", "Voar", "Turbo"]:
		assert_has(textos, esperado)
	var fora := InputEventMouseButton.new()
	fora.pressed = true
	fora.button_index = MOUSE_BUTTON_LEFT
	menu._gui_input(fora)
	assert_false(menu.aberto())
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func test_o_toque_que_abre_o_menu_nao_o_fecha() -> void:
	## Regressão (Web): o mesmo "encostou" seguia para a GUI e o menu recém-aberto
	## o tratava como toque fora, fechando na hora.
	_jogador()
	var controles := _controles()
	await get_tree().process_frame
	var centro := _centro(controles, "menu")
	_janela().push_input(_toque(0, centro, true))
	_janela().push_input(_toque(0, centro, false))
	assert_true((controles.get_node("MenuToque") as MenuToque).aberto())


func test_menu_voar_liga_o_poder_da_aventura() -> void:
	var jogador := _jogador()
	var controles := _controles()
	controles.abrir_menu()
	var menu: MenuToque = controles.get_node("MenuToque")
	for botao: Button in menu.itens():
		if botao.text == "Voar":
			botao.pressed.emit()
	assert_true(jogador.poderes.voando)
	assert_false(menu.aberto())


func test_menu_equipe_mostra_a_equipe() -> void:
	var equipe_antes := GameState.equipe_cubelins.duplicate()
	GameState.equipe_cubelins.clear()
	GameState.equipe_cubelins.append(CreatureInstance.new("pikachu", 5))
	var controles := _controles()
	controles.abrir_menu()
	for botao: Button in (controles.get_node("MenuToque") as MenuToque).itens():
		if botao.text == "Equipe":
			botao.pressed.emit()
	var painel: PainelEquipe = controles.get_node("PainelEquipe")
	assert_true(painel.aberto())
	await get_tree().process_frame
	assert_string_contains(painel.textos()[0], "Nv 5")
	painel.fechar()
	GameState.equipe_cubelins.assign(equipe_antes)


func test_tela_aberta_solta_tudo_e_ignora_novos_toques() -> void:
	var controles := _controles()
	var origem := _ponto_do_joystick(controles)
	controles._ao_tocar(_toque(0, origem, true))
	controles._ao_arrastar(_arrasto(0, origem + Vector2(0, -50), Vector2(0, -50)))
	GameState.abrir_tela("inventario")
	await get_tree().process_frame
	assert_false(Input.is_action_pressed("mover_frente"), "abrir tela solta o joystick")
	controles._ao_tocar(_toque(1, origem, true))
	assert_false((controles.get_node("Controles/Joystick") as VisualJoystick).ativo)
	GameState.fechar_tela("inventario")


func test_perder_o_foco_solta_tudo_e_pausa() -> void:
	var pausa := PauseScreenScene.instantiate() as PauseScreen
	add_child_autofree(pausa)
	var controles := _controles()
	await get_tree().process_frame
	controles._ao_tocar(_toque(2, _centro(controles, "pular"), true))
	assert_true(Input.is_action_pressed("pular"))
	controles._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await get_tree().process_frame
	assert_false(Input.is_action_pressed("pular"), "nada fica preso")
	assert_true(pausa.visible, "aba escondida pausa o jogo")


func test_remover_mouse_das_acoes_tira_so_o_clique() -> void:
	var quebrar := InputMap.action_get_events("quebrar").duplicate()
	var colocar := InputMap.action_get_events("colocar").duplicate()
	TouchControls.remover_mouse_das_acoes()
	for acao: String in ["quebrar", "colocar"]:
		var eventos := InputMap.action_get_events(acao)
		assert_false(eventos.any(func(e: InputEvent) -> bool: return e is InputEventMouseButton))
		assert_true(
			eventos.any(func(e: InputEvent) -> bool: return e is InputEventKey), "tecla fica"
		)
	InputMap.action_erase_events("quebrar")
	InputMap.action_erase_events("colocar")
	for evento: InputEvent in quebrar:
		InputMap.action_add_event("quebrar", evento)
	for evento: InputEvent in colocar:
		InputMap.action_add_event("colocar", evento)


func _desenho_do_joystick(controles: TouchControls) -> Rect2:
	## A base é desenhada em volta da posição do nó, com o raio do layout.
	var joystick: VisualJoystick = controles.get_node("Controles/Joystick")
	var canto := joystick.global_position - Vector2.ONE * joystick.raio
	return Rect2(canto, Vector2.ONE * 2.0 * joystick.raio)


func test_joystick_flutuante_no_canto_do_tablet_fica_inteiro_na_tela() -> void:
	## Auditoria QA-019: em 1024x768 o joystick nascia centrado no dedo e, com
	## o dedo perto da borda, saía cortado. A base fica inteira na tela e
	## encostar o dedo no canto não anda sozinho.
	_janela().size = Vector2i(1024, 768)
	var controles := _controles()
	var canto := Vector2(6, 762)
	controles._ao_tocar(_toque(0, canto, true))
	assert_true((controles.get_node("Controles/Joystick") as VisualJoystick).ativo)
	var tela := Rect2(Vector2.ZERO, Vector2(1024, 768))
	assert_true(tela.encloses(_desenho_do_joystick(controles)), "joystick inteiro na tela")
	for acao: String in ["mover_frente", "mover_tras", "mover_esquerda", "mover_direita"]:
		assert_false(Input.is_action_pressed(acao), "%s parado ao encostar" % acao)
	controles._ao_arrastar(_arrasto(0, canto + Vector2(0, -50), Vector2(0, -50)))
	assert_true(Input.is_action_pressed("mover_frente"), "arrastar pra cima anda")
	assert_true(tela.encloses(_desenho_do_joystick(controles)), "continua inteiro mexendo")
	controles._ao_tocar(_toque(0, canto + Vector2(0, -50), false))


func test_joystick_flutuante_preso_na_tela_nao_cobre_a_barra() -> void:
	## Auditoria QA-030: em 768x1024 a base presa no canto cobria o 1º espaço da
	## barra enquanto o dedo estava no joystick. Em pé e deitado, no canto ou
	## perto da barra, a base fica fora dela e o dedo no canto continua andando.
	for tamanho: Vector2i in [
		Vector2i(375, 812),
		Vector2i(412, 839),
		Vector2i(844, 390),
		Vector2i(932, 430),
		Vector2i(768, 1024),
		Vector2i(1024, 768)
	]:
		_janela().size = tamanho
		var controles := _controles()
		var tela := Rect2(Vector2.ZERO, tamanho)
		var zona: Rect2 = controles.layout()["zona_joystick"]
		var barra: Rect2 = controles.layout()["hotbar"]
		for dedo: Vector2 in [
			Vector2(6, tela.end.y - 6),
			Vector2(zona.end.x - 6, tela.end.y - 6),
			Vector2(zona.end.x - 6, barra.position.y - 4),
		]:
			var onde := "dedo em %s, tela %s" % [dedo, tamanho]
			controles._ao_tocar(_toque(0, dedo, true))
			assert_true((controles.get_node("Controles/Joystick") as VisualJoystick).ativo, onde)
			var base := _desenho_do_joystick(controles)
			assert_false(base.intersects(barra), "joystick cobre a barra: " + onde)
			assert_true(tela.encloses(base), "joystick inteiro na tela: " + onde)
			assert_false(Input.is_action_pressed("mover_frente"), "parado ao encostar: " + onde)
			controles._ao_arrastar(_arrasto(0, dedo + Vector2(0, -50), Vector2(0, -50)))
			assert_true(Input.is_action_pressed("mover_frente"), "arrastar pra cima anda: " + onde)
			controles._ao_tocar(_toque(0, dedo + Vector2(0, -50), false))
		controles.free()


func test_joystick_flutuante_preso_na_tela_nao_cobre_vida_e_fome() -> void:
	## Auditoria QA-035: no celular em pé (375x812) a base empurrada para cima
	## da barra (QA-030) cobria parte dos corações e da fome, e logo acima deles
	## ficam as barras de poder e energia. Os retângulos vêm do HUD de verdade.
	for tamanho: Vector2i in [
		Vector2i(375, 812),
		Vector2i(412, 839),
		Vector2i(844, 390),
		Vector2i(932, 430),
		Vector2i(768, 1024),
		Vector2i(1024, 768)
	]:
		var janela := SubViewport.new()
		janela.size = tamanho
		add_child_autofree(janela)
		var hud: Hud = HudScene.instantiate()
		hud.forcar_toque = true
		janela.add_child(hud)
		var controles := TouchControlsScene.instantiate() as TouchControls
		controles.forcar_toque = true
		janela.add_child(controles)
		await get_tree().process_frame
		await get_tree().process_frame
		var tela := Rect2(Vector2.ZERO, tamanho)
		var pecas: Dictionary = {}
		for nome: String in ["HotbarContainer", "Coracoes", "Fome", "Poder", "Energia"]:
			pecas[nome] = (hud.find_child(nome, true, false) as Control).get_global_rect()
		var zona: Rect2 = controles.layout()["zona_joystick"]
		var barra: Rect2 = pecas["HotbarContainer"]
		for dedo: Vector2 in [
			Vector2(6, tela.end.y - 6),
			Vector2(zona.end.x - 6, tela.end.y - 6),
			Vector2(zona.end.x - 6, barra.position.y - 4),
			(pecas["Coracoes"] as Rect2).get_center(),
		]:
			var onde := "dedo em %s, tela %s" % [dedo, tamanho]
			controles._ao_tocar(_toque(0, dedo, true))
			assert_true((controles.get_node("Controles/Joystick") as VisualJoystick).ativo, onde)
			var base := _desenho_do_joystick(controles)
			for nome: String in pecas:
				assert_false(base.intersects(pecas[nome]), "joystick cobre %s: %s" % [nome, onde])
			assert_true(tela.encloses(base), "joystick inteiro na tela: " + onde)
			assert_false(Input.is_action_pressed("mover_frente"), "parado ao encostar: " + onde)
			controles._ao_arrastar(_arrasto(0, dedo + Vector2(0, -50), Vector2(0, -50)))
			assert_true(Input.is_action_pressed("mover_frente"), "arrastar pra cima anda: " + onde)
			controles._ao_tocar(_toque(0, dedo + Vector2(0, -50), false))
		janela.free()


## ADR-051: com HUD e controles juntos, em celular em pé e deitado e tablet,
## nada sai da tela nem se cobre, e o botão mais largo cabe o texto inteiro.


func test_hud_e_controles_juntos_cabem_sem_se_cobrir() -> void:
	for tamanho: Vector2i in [
		Vector2i(375, 812),
		Vector2i(390, 844),
		Vector2i(412, 839),
		Vector2i(430, 932),
		Vector2i(844, 390),
		Vector2i(863, 360),
		Vector2i(932, 430),
		Vector2i(768, 1024),
		Vector2i(1024, 768)
	]:
		var janela := SubViewport.new()
		janela.size = tamanho
		add_child_autofree(janela)
		var hud: Hud = HudScene.instantiate()
		hud.forcar_toque = true
		janela.add_child(hud)
		var controles := TouchControlsScene.instantiate() as TouchControls
		controles.forcar_toque = true
		janela.add_child(controles)
		await get_tree().process_frame
		await get_tree().process_frame
		var tela := Rect2(Vector2.ZERO, tamanho)
		var pecas: Dictionary = {}
		for nome: String in ["HotbarContainer", "Coracoes", "Fome", "Moedas", "Minimapa"]:
			pecas[nome] = (hud.find_child(nome, true, false) as Control).get_global_rect()
		for botao: Button in controles.botoes():
			if botao.name != "BotaoDescer":
				pecas[botao.name] = botao.get_global_rect()
		pecas["Joystick"] = _desenho_do_joystick(controles)
		var nomes := pecas.keys()
		for i in range(nomes.size()):
			var a: Rect2 = pecas[nomes[i]]
			assert_true(tela.encloses(a), "%s na tela em %s" % [nomes[i], tamanho])
			for j in range(i + 1, nomes.size()):
				assert_false(
					a.intersects(pecas[nomes[j]]),
					"%s cobre %s em %s" % [nomes[i], nomes[j], tamanho]
				)
		for botao: Button in controles.botoes():
			assert_gte(botao.size.x, 44.0, "toque em %s %s" % [botao.name, tamanho])
			## Regressão: "Mochila" saía cortado ("Mochil") em 375 e 390 de largura.
			var textos: Array = [botao.text]
			if botao.name == "BotaoAcao":
				textos = TouchControls.TEXTO_ACAO.values()
			elif botao.name == "BotaoDescer":
				textos = ["Descer", "Pousar"]
			var margens := botao.get_theme_stylebox("normal").get_minimum_size().x
			for texto: String in textos:
				var largura := botao.get_theme_font("font").get_string_size(
					texto, HORIZONTAL_ALIGNMENT_LEFT, -1, botao.get_theme_font_size("font_size")
				)
				assert_lte(largura.x + margens, botao.size.x, "'%s' cabe em %s" % [texto, tamanho])
		janela.free()
