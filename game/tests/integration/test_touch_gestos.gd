extends "res://tests/integration/base_toque.gd"
## ADR-051: joystick, câmera, gestos no mundo e multitoque (dedos pelo índice).


func test_joystick_flutuante_nasce_no_dedo_e_anda_para_a_frente() -> void:
	var controles := _controles()
	var origem := _ponto_do_joystick(controles)
	controles._ao_tocar(_toque(0, origem, true))
	var joystick: VisualJoystick = controles.get_node("Controles/Joystick")
	assert_true(joystick.ativo)
	assert_eq(joystick.position, origem, "flutuante: centro onde o dedo tocou")
	controles._ao_arrastar(_arrasto(0, origem + Vector2(0, -50), Vector2(0, -50)))
	assert_true(Input.is_action_pressed("mover_frente"))
	controles._ao_tocar(_toque(0, origem + Vector2(0, -50), false))
	assert_false(joystick.ativo, "soltar volta ao centro")
	assert_false(Input.is_action_pressed("mover_frente"))


func test_zona_morta_ignora_tremidinha_do_dedo() -> void:
	var controles := _controles()
	var origem := _ponto_do_joystick(controles)
	controles._ao_tocar(_toque(0, origem, true))
	controles._ao_arrastar(_arrasto(0, origem + Vector2(4, -5), Vector2(4, -5)))
	for acao: String in ["mover_frente", "mover_direita"]:
		assert_false(Input.is_action_pressed(acao), "%s parado na zona morta" % acao)


func test_intensidade_progressiva_e_diagonal() -> void:
	var controles := _controles()
	var raio: float = controles.layout()["raio"]
	var origem := _ponto_do_joystick(controles)
	controles._ao_tocar(_toque(0, origem, true))
	controles._ao_arrastar(_arrasto(0, origem + Vector2(0, -raio * 0.5), Vector2.ZERO))
	var meio := Input.get_action_strength("mover_frente")
	controles._ao_arrastar(_arrasto(0, origem + Vector2(0, -raio), Vector2.ZERO))
	var cheio := Input.get_action_strength("mover_frente")
	assert_between(meio, 0.2, 0.7, "meio caminho anda devagar")
	assert_almost_eq(cheio, 1.0, 0.01)
	controles._ao_arrastar(_arrasto(0, origem + Vector2(raio, -raio), Vector2.ZERO))
	assert_true(
		Input.is_action_pressed("mover_frente") and Input.is_action_pressed("mover_direita")
	)


func test_joystick_fixo_so_responde_perto_da_base() -> void:
	ControlesToque.definir("modo", "fixo")
	var controles := _controles()
	await get_tree().process_frame
	var base := _centro(controles, "joystick")
	controles._ao_tocar(_toque(0, base + Vector2(10, 0), true))
	var joystick: VisualJoystick = controles.get_node("Controles/Joystick")
	assert_eq(joystick.position, base, "fixo: centro não muda com o dedo")
	controles._ao_tocar(_toque(0, base, false))


func test_dpad_anda_em_oito_direcoes_com_forca_total() -> void:
	ControlesToque.definir("modo", "dpad")
	var controles := _controles()
	await get_tree().process_frame
	var base := _centro(controles, "joystick")
	controles._ao_tocar(_toque(0, base, true))
	controles._ao_arrastar(_arrasto(0, base + Vector2(4, -30), Vector2.ZERO))
	assert_almost_eq(Input.get_action_strength("mover_frente"), 1.0, 0.01)
	assert_false(Input.is_action_pressed("mover_direita"))


func test_arrastar_na_camera_gira_e_inverter_y_inverte() -> void:
	var jogador := _jogador()
	var controles := _controles()
	var ponto := _ponto_da_camera(controles)
	controles._ao_tocar(_toque(1, ponto, true))
	var yaw := jogador.rotation.y
	controles._ao_arrastar(_arrasto(1, ponto + Vector2(50, 0), Vector2(50, 0)))
	assert_ne(jogador.rotation.y, yaw)
	var pitch := jogador.camera_pivot.rotation.x
	controles._ao_arrastar(_arrasto(1, ponto + Vector2(50, 30), Vector2(0, 30)))
	var desceu := jogador.camera_pivot.rotation.x - pitch
	controles._ao_tocar(_toque(1, ponto, false))
	ControlesToque.definir("inverter_y", true)
	controles._ao_tocar(_toque(1, ponto, true))
	pitch = jogador.camera_pivot.rotation.x
	controles._ao_arrastar(_arrasto(1, ponto + Vector2(0, 30), Vector2(0, 30)))
	assert_eq(signf(jogador.camera_pivot.rotation.x - pitch), -signf(desceu), "Y invertido")


func test_dois_dedos_movem_e_olham_ao_mesmo_tempo() -> void:
	var jogador := _jogador()
	var controles := _controles()
	var esquerda := _ponto_do_joystick(controles)
	var direita := _ponto_da_camera(controles)
	var yaw := jogador.rotation.y
	controles._ao_tocar(_toque(0, esquerda, true))
	controles._ao_tocar(_toque(1, direita, true))
	controles._ao_arrastar(_arrasto(0, esquerda + Vector2(0, -50), Vector2(0, -50)))
	controles._ao_arrastar(_arrasto(1, direita + Vector2(60, 0), Vector2(60, 0)))
	assert_true(Input.is_action_pressed("mover_frente"))
	assert_ne(jogador.rotation.y, yaw)


func test_tres_dedos_mover_olhar_e_pular_juntos() -> void:
	var jogador := _jogador()
	var controles := _controles()
	var esquerda := _ponto_do_joystick(controles)
	controles._ao_tocar(_toque(0, esquerda, true))
	controles._ao_arrastar(_arrasto(0, esquerda + Vector2(0, -50), Vector2(0, -50)))
	controles._ao_tocar(_toque(1, _ponto_da_camera(controles), true))
	controles._ao_tocar(_toque(2, _centro(controles, "pular"), true))
	assert_true(Input.is_action_pressed("pular"), "pular com o 3º dedo")
	assert_true(Input.is_action_pressed("mover_frente"), "joystick segue apertado")
	assert_false(Input.is_action_pressed("quebrar"), "câmera parada não quebra antes do tempo")
	controles._ao_tocar(_toque(2, _centro(controles, "pular"), false))
	assert_false(Input.is_action_pressed("pular"))
	assert_true(Input.is_action_pressed("mover_frente"))


func test_toque_no_botao_nao_vira_joystick_nem_camera() -> void:
	var jogador := _jogador()
	var controles := _controles()
	var yaw := jogador.rotation.y
	var pular := _centro(controles, "pular")
	controles._ao_tocar(_toque(0, pular, true))
	controles._ao_arrastar(_arrasto(0, pular + Vector2(30, 0), Vector2(30, 0)))
	assert_eq(jogador.rotation.y, yaw, "arrastar saindo do botão não gira")
	assert_false((controles.get_node("Controles/Joystick") as VisualJoystick).ativo)
	controles._ao_tocar(_toque(0, pular, false))


func test_segurar_na_camera_quebra_e_soltar_para() -> void:
	var controles := _controles()
	var ponto := _ponto_da_camera(controles)
	controles._ao_tocar(_toque(1, ponto, true))
	await wait_seconds(GestoMundo.TEMPO_SEGURAR_SEG + 0.15)
	assert_true(Input.is_action_pressed("quebrar"), "segurar parado quebra")
	controles._ao_arrastar(_arrasto(1, ponto + Vector2(40, 0), Vector2(40, 0)))
	assert_true(Input.is_action_pressed("quebrar"), "mirar com o dedo continua quebrando")
	controles._ao_tocar(_toque(1, ponto, false))
	assert_false(Input.is_action_pressed("quebrar"))


func test_arrastar_para_olhar_nunca_quebra() -> void:
	var controles := _controles()
	var ponto := _ponto_da_camera(controles)
	controles._ao_tocar(_toque(1, ponto, true))
	controles._ao_arrastar(_arrasto(1, ponto + Vector2(40, 0), Vector2(40, 0)))
	await wait_seconds(GestoMundo.TEMPO_SEGURAR_SEG + 0.15)
	assert_false(Input.is_action_pressed("quebrar"))
	controles._ao_tocar(_toque(1, ponto, false))


func test_arrastar_com_o_jogo_lento_nunca_quebra() -> void:
	## Auditoria QA-018: a ~20 fps o quadro em que o dedo encosta demora; os
	## primeiros movimentos do arrasto ficam na fila e só chegam no quadro
	## seguinte, depois do _process que já via 0,3 s passados.
	var controles := _controles()
	controles.set_process(false)  ## os quadros são dados à mão
	var ponto := _ponto_da_camera(controles)
	controles._process(0.05)
	controles._ao_tocar(_toque(1, ponto, true))
	OS.delay_msec(int((GestoMundo.TEMPO_SEGURAR_SEG + 0.1) * 1000))  ## quadro lento
	controles._process(GestoMundo.TEMPO_SEGURAR_SEG + 0.1)
	assert_false(Input.is_action_pressed("quebrar"), "o arrasto ainda nem tinha chegado")
	controles._ao_arrastar(_arrasto(1, ponto + Vector2(40, 0), Vector2(40, 0)))
	for i in range(3):
		OS.delay_msec(50)
		controles._process(0.05)
	assert_false(Input.is_action_pressed("quebrar"), "arrastou antes do tempo: só câmera")
	controles._ao_tocar(_toque(1, ponto + Vector2(40, 0), false))


func test_segurar_parado_com_o_jogo_lento_ainda_quebra() -> void:
	var controles := _controles()
	controles.set_process(false)
	var ponto := _ponto_da_camera(controles)
	controles._process(0.05)
	controles._ao_tocar(_toque(1, ponto, true))
	for i in range(10):  ## 0,5 s a 20 fps, dedo parado
		OS.delay_msec(50)
		controles._process(0.05)
	assert_true(Input.is_action_pressed("quebrar"), "segurar parado quebra mesmo lento")
	controles._ao_tocar(_toque(1, ponto, false))
	assert_false(Input.is_action_pressed("quebrar"))


func test_toque_curto_no_mundo_sem_alvo_coloca() -> void:
	_jogador()
	var controles := _controles()
	await get_tree().process_frame
	var ponto := _ponto_da_camera(controles)
	controles._ao_tocar(_toque(1, ponto, true))
	controles._ao_tocar(_toque(1, ponto, false))
	assert_true(Input.is_action_pressed("colocar"), "pulso de colocar")
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_false(Input.is_action_pressed("colocar"), "pulso solta sozinho")


func test_duplo_empurrao_para_frente_corre() -> void:
	var controles := _controles()
	var origem := _ponto_do_joystick(controles)
	var raio: float = controles.layout()["raio"]
	controles._ao_tocar(_toque(0, origem, true))
	controles._ao_arrastar(_arrasto(0, origem + Vector2(0, -raio), Vector2.ZERO))
	await get_tree().process_frame
	controles._ao_tocar(_toque(0, origem, false))
	await get_tree().process_frame
	assert_false(Input.is_action_pressed("correr"), "um empurrão só anda")
	controles._ao_tocar(_toque(0, origem, true))
	controles._ao_arrastar(_arrasto(0, origem + Vector2(0, -raio), Vector2.ZERO))
	await get_tree().process_frame
	assert_true(Input.is_action_pressed("correr"), "dois empurrões rápidos correm")
	controles._ao_tocar(_toque(0, origem, false))
	await get_tree().process_frame
	assert_false(Input.is_action_pressed("correr"))


func test_toque_na_hotbar_seleciona_o_slot_e_nao_vira_joystick() -> void:
	var hud: Hud = HudScene.instantiate()
	hud.forcar_toque = true
	_janela().add_child(hud)
	autofree(hud)
	var controles := _controles()
	await get_tree().process_frame
	await get_tree().process_frame
	var antes := GameState.hotbar_selecionado
	var slot: Control = hud.find_child("HotbarContainer", true, false).get_child(5)
	controles._ao_tocar(_toque(0, slot.get_global_rect().get_center(), true))
	assert_eq(GameState.hotbar_selecionado, 5)
	assert_false((controles.get_node("Controles/Joystick") as VisualJoystick).ativo)
	controles._ao_tocar(_toque(0, slot.get_global_rect().get_center(), false))
	GameState.hotbar_selecionado = antes


func test_toque_no_objetivo_recolhe_e_o_cartao_encolhe() -> void:
	var hud: Hud = HudScene.instantiate()
	hud.forcar_toque = true
	_janela().add_child(hud)
	autofree(hud)
	await get_tree().process_frame
	await get_tree().process_frame
	var cartao: Control = hud.find_child("CartaoObjetivo", true, false)
	var altura := cartao.size.y
	assert_true(hud.tocar(cartao.get_global_rect().get_center()))
	assert_true(hud.objetivo_recolhido)
	assert_lt(cartao.size.y, altura, "recolhido ocupa menos tela")
	hud.tocar(cartao.get_global_rect().get_center())
	assert_false(hud.objetivo_recolhido)
