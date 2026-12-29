extends GutTest
## Ver docs/07-DECISOES.md ADR-015. Testa a lógica de seleção/preview/confirmação
## direto (sem depender de clique simulado em navegador — automação de clique em
## canvas WebGL não é confiável nesta ferramenta, mesmo problema já visto no F1/F2).

const PlayerScene := preload("res://entities/player/player.tscn")
const CharacterCreatorScene := preload("res://ui/character_creator/character_creator.tscn")


func test_escolher_cor_atualiza_estado_e_preview_do_player() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 1
	add_child_autofree(cm)

	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	var criador := CharacterCreatorScene.instantiate()
	add_child_autofree(criador)

	criador._ao_escolher_camisa(Color.RED)

	assert_eq(GameState.aparencia_atual.cor_camisa, Color.RED)
	assert_eq(player._mat_camisa.albedo_color, Color.RED, "preview ao vivo deveria tingir o tronco")


func test_confirmar_muda_estado_para_playing_e_remove_a_tela() -> void:
	var cm := ChunkManager.new()
	cm.world_seed = 2
	add_child_autofree(cm)

	var criador := CharacterCreatorScene.instantiate()
	add_child_autofree(criador)

	assert_eq(GameState.current_state, GameState.State.CHARACTER_CREATION)
	criador._ao_confirmar()
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func _cores_destacadas(linha: HFlowContainer) -> Array[int]:
	var destacadas: Array[int] = []
	for i in linha.get_child_count():
		if (linha.get_child(i) as Button).button_pressed:
			destacadas.append(i)
	return destacadas


## Auditoria QA-004: nada mostrava qual cor estava escolhida.
func test_so_a_cor_escolhida_de_cada_paleta_fica_destacada() -> void:
	GameState.aparencia_atual = CharacterAppearance.new()
	var criador := CharacterCreatorScene.instantiate()
	add_child_autofree(criador)
	var linhas: Array[HFlowContainer] = [
		criador._linha_pele, criador._linha_cabelo, criador._linha_camisa, criador._linha_calca
	]
	var padrao := CharacterAppearance.new()
	var indices_padrao: Array[int] = [
		CharacterAppearance.PALETA_PELE.find(padrao.cor_pele),
		CharacterAppearance.PALETA_CABELO.find(padrao.cor_cabelo),
		CharacterAppearance.PALETA_CAMISA.find(padrao.cor_camisa),
		CharacterAppearance.PALETA_CALCA.find(padrao.cor_calca),
	]
	for i in linhas.size():
		assert_eq(
			_cores_destacadas(linhas[i]),
			[indices_padrao[i]] as Array[int],
			"começa na cor padrão " + linhas[i].get_parent().name
		)
	(criador._linha_camisa.get_child(3) as Button).pressed.emit()
	assert_eq(GameState.aparencia_atual.cor_camisa, CharacterAppearance.PALETA_CAMISA[3])
	assert_eq(_cores_destacadas(criador._linha_camisa), [3] as Array[int], "só a escolhida")
	assert_eq(
		_cores_destacadas(criador._linha_pele),
		[indices_padrao[0]] as Array[int],
		"outras paletas não mudam"
	)
	var botao := criador._linha_camisa.get_child(3) as Button
	var marcado := botao.get_theme_stylebox("pressed") as StyleBoxFlat
	var solto := botao.get_theme_stylebox("normal") as StyleBoxFlat
	assert_gt(marcado.border_width_top, 0, "contorno na escolhida")
	assert_eq(solto.border_width_top, 0, "sem contorno nas outras")
	assert_eq(marcado.bg_color, solto.bg_color, "a cor continua a mesma")


## Tela do tamanho dado com o Murilo e a câmera de verdade (sem mundo): o
## boneco aparece onde a câmera de ombro o põe no jogo. Sem `com_criador`, só o
## Murilo, como a câmera o mostra durante o jogo.
func _montar_na_tela(tamanho: Vector2i, com_criador: bool = true) -> Array[Node]:
	var tela := SubViewport.new()
	tela.size = tamanho
	add_child_autofree(tela)
	var player := PlayerScene.instantiate() as Player
	tela.add_child(player)
	var montagem: Array[Node] = [player]
	if com_criador:
		var criador := CharacterCreatorScene.instantiate()
		tela.add_child(criador)
		montagem.append(criador)
	await wait_physics_frames(3)
	return montagem


func _retangulo_do_boneco(player: Player) -> Rect2:
	var camera := player.get_viewport().get_camera_3d()
	var pontos := PackedVector2Array()
	for no: Node in player.get_node("Corpo").find_children("*", "MeshInstance3D"):
		var malha := no as MeshInstance3D
		var caixa := malha.get_aabb()
		for i in 8:
			pontos.append(camera.unproject_position(malha.global_transform * caixa.get_endpoint(i)))
	var retangulo := Rect2(pontos[0], Vector2.ZERO)
	for ponto: Vector2 in pontos:
		retangulo = retangulo.expand(ponto)
	return retangulo


func _conferir_boneco_livre(tamanhos: Array[Vector2i]) -> void:
	for tamanho: Vector2i in tamanhos:
		var montagem := await _montar_na_tela(tamanho)
		var boneco := _retangulo_do_boneco(montagem[0] as Player)
		var painel := (montagem[1].get_node("Control/Painel") as Control).get_global_rect()
		var tela := Rect2(Vector2.ZERO, Vector2(tamanho))
		assert_true(tela.encloses(boneco), "boneco %s na tela em %s" % [boneco, tamanho])
		assert_false(
			painel.intersects(boneco),
			"painel %s cobre o boneco %s em %s" % [painel, boneco, tamanho]
		)
		assert_true(tela.encloses(painel), "painel inteiro na tela em %s: %s" % [tamanho, painel])
		## A mesma margem de 20 px do painel em pé: no celular deitado a barra do
		## navegador ainda come parte da altura.
		var com_margem := tela.grow(-20.0).encloses(painel)
		assert_true(com_margem, "painel com margem em %s: %s" % [tamanho, painel])


## Auditoria QA-004: o painel ocupava a faixa de baixo inteira e o boneco do
## preview ficava atrás dele.
func test_em_paisagem_o_painel_nao_cobre_o_boneco() -> void:
	await _conferir_boneco_livre([Vector2i(1280, 720), Vector2i(1920, 1080)])


## Auditoria QA-020: tablet e celular deitados.
func test_tablet_e_celular_deitados_o_painel_nao_cobre_o_boneco() -> void:
	await _conferir_boneco_livre([Vector2i(1024, 768), Vector2i(844, 390)])


func test_em_pe_o_painel_continua_inteiro_na_tela() -> void:
	var montagem := await _montar_na_tela(Vector2i(375, 812))
	var painel := (montagem[1].get_node("Control/Painel") as Control).get_global_rect()
	assert_true(Rect2(0, 0, 375, 812).encloses(painel), "painel inteiro: %s" % painel)


## Auditoria QA-027: em pé (celular) o painel segue no pé da tela, mas cobria
## o boneco do preview, que a câmera de ombro põe justo ali. Nos celulares
## baixos (375×667, 360×640) a cabeça saía por cima ou o boneco nem cabia.
## QA-034: nem nas telas mais baixas ainda (320×568, 360×600, 375×600).
func test_em_pe_o_painel_nao_cobre_o_boneco() -> void:
	await _conferir_boneco_livre(
		[
			Vector2i(375, 812),
			Vector2i(390, 844),
			Vector2i(430, 932),
			Vector2i(375, 667),
			Vector2i(360, 640),
			Vector2i(375, 600),
			Vector2i(360, 600),
			Vector2i(320, 568),
		]
	)


func test_em_pe_as_cores_seguem_tocaveis_e_o_jogar_inteiro() -> void:
	for tamanho: Vector2i in [
		Vector2i(375, 812),
		Vector2i(375, 667),
		Vector2i(360, 640),
		Vector2i(375, 600),
		Vector2i(360, 600),
		Vector2i(320, 568),
	]:
		var montagem := await _montar_na_tela(tamanho)
		var criador := montagem[1]
		var tela := Rect2(Vector2.ZERO, Vector2(tamanho))
		for linha: HFlowContainer in [
			criador._linha_pele, criador._linha_cabelo, criador._linha_camisa, criador._linha_calca
		]:
			for botao: Control in linha.get_children():
				var quadrado := botao.get_global_rect()
				assert_gte(quadrado.size.x, criador.LADO_COR, "cor cheia em %s" % tamanho)
				assert_gte(quadrado.size.y, criador.LADO_COR, "cor cheia em %s" % tamanho)
				assert_true(tela.encloses(quadrado), "cor na tela em %s: %s" % [tamanho, quadrado])
		var jogar := (criador._botao_jogar as Control).get_global_rect()
		assert_true(tela.encloses(jogar), "Jogar inteiro em %s: %s" % [tamanho, jogar])
		criador.get_parent().free()


func _painel_em(tamanho: Vector2i) -> Rect2:
	var montagem := await _montar_na_tela(tamanho)
	var painel := (montagem[1].get_node("Control/Painel") as Control).get_global_rect()
	montagem[1].get_parent().free()
	return painel


## Só a tela baixa aperta o painel: de 375×812 para cima ele é o mesmo de uma
## tela bem alta da mesma largura.
func test_em_pe_so_a_tela_baixa_aperta_o_painel() -> void:
	for tamanho: Vector2i in [Vector2i(375, 812), Vector2i(390, 844), Vector2i(430, 932)]:
		var alto := await _painel_em(Vector2i(tamanho.x, 2000))
		var painel := await _painel_em(tamanho)
		assert_almost_eq(painel.size, alto.size, Vector2.ONE, "painel cheio em %s" % tamanho)
	for tamanho: Vector2i in [
		Vector2i(375, 667),
		Vector2i(360, 640),
		Vector2i(375, 600),
		Vector2i(360, 600),
		Vector2i(320, 568),
	]:
		var alto := await _painel_em(Vector2i(tamanho.x, 2000))
		var painel := await _painel_em(tamanho)
		assert_lt(painel.size.y, alto.size.y, "painel apertado em %s" % tamanho)


## O criador só mexe no enquadramento em pé; deitado o boneco fica onde a
## câmera de ombro o põe no jogo, e ao jogar tudo volta a ser assim.
func test_ao_jogar_o_boneco_volta_ao_enquadramento_do_jogo() -> void:
	for tamanho: Vector2i in [Vector2i(375, 812), Vector2i(1280, 720), Vector2i(844, 390)]:
		var sozinho := await _montar_na_tela(tamanho, false)
		var no_jogo := _retangulo_do_boneco(sozinho[0] as Player)
		## No criador o corpo fica virado de frente (ADR-056): a referência
		## "deitado" é o mesmo Murilo virado, com a câmera do jogo.
		var corpo_sozinho := sozinho[0].get_node("Corpo") as Node3D
		corpo_sozinho.rotation.y = PI
		var no_jogo_virado := _retangulo_do_boneco(sozinho[0] as Player)
		sozinho[0].get_parent().free()  ## um Murilo só no mundo por vez
		var montagem := await _montar_na_tela(tamanho)
		var player := montagem[0] as Player
		var no_criador := _retangulo_do_boneco(player)
		if tamanho.x > tamanho.y:
			assert_almost_eq(no_criador.position, no_jogo_virado.position, Vector2.ONE, "deitado")
		else:
			assert_lt(no_criador.position.y, no_jogo_virado.position.y, "em pé o boneco sobe")
		montagem[1]._ao_confirmar()
		await wait_physics_frames(2)
		var depois := _retangulo_do_boneco(player)
		assert_almost_eq(depois.position, no_jogo.position, Vector2.ONE, "ao jogar em %s" % tamanho)
		assert_almost_eq(depois.size, no_jogo.size, Vector2.ONE, "mesmo tamanho em %s" % tamanho)
		player.get_parent().free()


## ADR-056: no criador o Murilo vira de frente pra câmera (rosto, boné e
## colete visíveis); ao confirmar, volta a olhar pra frente do jogo.
func test_no_criador_o_boneco_fica_de_frente_e_volta_ao_jogar() -> void:
	var montagem := await _montar_na_tela(Vector2i(1280, 720))
	var corpo := (montagem[0] as Player).get_node("Corpo") as Node3D

	assert_almost_eq(corpo.rotation.y, PI, 0.001, "de frente pra câmera de ombro")

	(montagem[1] as CanvasLayer)._ao_confirmar()
	await wait_physics_frames(2)

	assert_almost_eq(corpo.rotation.y, 0.0, 0.001, "de volta pra frente do jogo")


func test_movimento_do_player_fica_mudo_fora_do_estado_playing() -> void:
	GameState.mudar_estado(GameState.State.CHARACTER_CREATION)
	var cm := ChunkManager.new()
	cm.world_seed = 3
	add_child_autofree(cm)

	var player := PlayerScene.instantiate() as Player
	add_child_autofree(player)

	while cm.tem_chunks_pendentes():
		cm._process(0.0)

	Input.action_press("mover_frente")
	player._physics_process(1.0 / 60.0)
	Input.action_release("mover_frente")

	## Velocidade, não posição: o move_and_slide pode empurrar o corpo para fora
	## de uma colisão sem que o input tenha sido lido.
	assert_eq(
		Vector2(player.velocity.x, player.velocity.z),
		Vector2.ZERO,
		"sem estar em PLAYING, input de movimento não deve mover o player no plano XZ"
	)
