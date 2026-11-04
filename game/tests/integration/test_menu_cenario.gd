extends GutTest
## Frente 6D — menu com o mundo ao fundo: um ChunkManager pequeno (3x3 chunks
## do centro, raio_chunks = 1) dentro de um SubViewport com o céu do jogo e
## uma câmera orbitando devagar o centro do mundo. Título com contorno
## dourado, subtítulo e botão Opções.

const MenuScene := preload("res://scenes/menu.tscn")
const CENTRO := Vector3(64, 34, 64)


func before_each() -> void:
	DesbloqueioDificuldade.caminho = PastaUsuario.caminho("dificuldades_teste.json")


func after_each() -> void:
	DesbloqueioDificuldade.caminho = DesbloqueioDificuldade.CAMINHO_PADRAO
	GameState.veio_de_continuar = false
	GameState.posicao_salva = Vector3(64, 45, 64)
	GameState.mudar_estado(GameState.State.MENU)


func _cenario(menu: Node) -> Node3D:
	return menu.get_node("Cenario3D/SubViewport/Cenario")


func _drenar(cm: ChunkManager) -> void:
	while cm.tem_chunks_pendentes():
		cm._process(0.0)


func test_cenario_tem_ceu_luz_chunks_e_camera() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	var cenario := _cenario(menu)

	var ambiente: WorldEnvironment = cenario.get_node("WorldEnvironment")
	assert_not_null(ambiente.environment.sky, "o menu usa o céu do jogo")
	assert_true(ambiente.environment.sky.sky_material is ShaderMaterial)
	assert_not_null(cenario.get_node("DirectionalLight3D"))
	var camera: Camera3D = cenario.get_node("Camera3D")
	assert_true(camera.current)
	var cm: ChunkManager = cenario.get_node("ChunkManager")
	assert_eq(cm.raio_chunks, 1, "só os 3x3 chunks do centro")


func test_cenario_gera_so_os_nove_chunks_do_centro() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	var cm: ChunkManager = _cenario(menu).get_node("ChunkManager")

	_drenar(cm)

	assert_eq(cm._chunks.size(), 9)
	assert_true(cm._chunks.has(Vector2i(4, 4)))
	assert_false(cm.tem_chunks_pendentes())


func test_mesmo_com_save_anterior_o_centro_e_o_do_mundo() -> void:
	## Sem Player, o ChunkManager usaria a posição salva de um Continuar anterior;
	## no menu a câmera olha pro centro do mundo, então os chunks têm que ser os do centro.
	GameState.veio_de_continuar = true
	GameState.posicao_salva = Vector3(5, 40, 5)
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	var cm: ChunkManager = _cenario(menu).get_node("ChunkManager")

	_drenar(cm)

	assert_true(cm._chunks.has(Vector2i(4, 4)))
	assert_false(cm._chunks.has(Vector2i(0, 0)))


func test_camera_orbita_o_centro_devagar_olhando_pra_ele() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	var camera: Camera3D = _cenario(menu).get_node("Camera3D")

	menu._process(0.0)
	var antes := camera.global_position
	menu._process(1.0)
	var depois := camera.global_position

	assert_almost_eq(depois.y, 42.0, 0.01, "altura fixa")
	var horizontal := Vector2(depois.x - CENTRO.x, depois.z - CENTRO.z)
	assert_almost_eq(horizontal.length(), 22.0, 0.01, "raio fixo")
	var angulo := Vector2(antes.x - CENTRO.x, antes.z - CENTRO.z).angle_to(horizontal)
	assert_almost_eq(absf(angulo), 0.08, 0.001, "0,08 rad por segundo")
	var frente := -camera.global_transform.basis.z
	assert_almost_eq(frente.dot((CENTRO - depois).normalized()), 1.0, 0.001, "olha pro centro")


func test_titulo_subtitulo_e_botoes() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)

	var titulo: Label = menu.get_node("VBox/Titulo")
	assert_eq(titulo.text, "Murilo Blocks Game")
	assert_eq(titulo.get_theme_font_size("font_size"), 56)
	assert_gt(titulo.get_theme_constant("outline_size"), 0, "contorno dourado")
	assert_eq(menu.get_node("VBox/Subtitulo").text, "Vale Dourado")
	assert_eq(menu.get_node("VBox/BotaoNovoJogo").text, "Novo Jogo")
	assert_eq(menu.get_node("VBox/BotaoContinuar").text, "Continuar")
	assert_eq(menu.get_node("VBox/BotaoOpcoes").text, "Opções")


func test_botao_opcoes_abre_a_tela_de_opcoes_sem_sair_do_menu() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	var opcoes: OptionsScreen = menu.get_node("OptionsScreen")
	opcoes.caminho_cfg = PastaUsuario.caminho("opcoes_teste.cfg")

	menu.get_node("VBox/BotaoOpcoes").pressed.emit()

	assert_true(opcoes.visible)
	assert_eq(GameState.current_state, GameState.State.MENU)


func _menu_em(tamanho: Vector2) -> Control:
	var raiz := Control.new()
	raiz.size = tamanho
	add_child_autofree(raiz)
	var menu: Control = MenuScene.instantiate()
	raiz.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for _i in 4:
		await get_tree().process_frame
	return menu


func test_janela_deitada_usa_o_painel_da_arte() -> void:
	for tamanho: Vector2 in [Vector2(1672, 941), Vector2(1024, 768)]:
		var menu: Control = await _menu_em(tamanho)
		var painel: Control = menu.find_child("PainelInicial", true, false)
		assert_true(painel.is_visible_in_tree(), "arte deitada em %s" % tamanho)
		assert_false(menu.find_child("LayoutRetrato", true, false).visible)
		assert_true(
			painel.get_global_rect().encloses(menu.get_node("VBox").get_global_rect()),
			"botões no painel em %s" % tamanho
		)


## Retângulo da arte vertical (em pixels dela) na tela.
func _na_tela(arte: Control, regiao: Rect2) -> Rect2:
	var escala: float = arte.size.y / 1376.0
	return Rect2(arte.global_position + regiao.position * escala, regiao.size * escala)


func test_janela_em_pe_tem_composicao_vertical_com_botoes_de_tocar() -> void:
	for tamanho: Vector2 in [
		Vector2(375, 812), Vector2(390, 844), Vector2(430, 932), Vector2(768, 1024)
	]:
		var menu: Control = await _menu_em(tamanho)
		var retrato: Control = menu.find_child("LayoutRetrato", true, false)
		assert_true(retrato.visible, "vertical em %s" % tamanho)
		assert_false(menu.find_child("ArteMenu", true, false).visible)
		var tela := Rect2(Vector2.ZERO, tamanho)
		var arte: Control = retrato.get_node("ArteRetrato")
		assert_eq(arte.texture, menu.ARTE_RETRATO, "arte vertical do dono")
		assert_almost_eq(arte.size.y, tamanho.y, 1.0, "arte com a altura toda")
		assert_almost_eq(arte.size.x / arte.size.y, 768.0 / 1376.0, 0.01, "sem distorção")
		var logo := _na_tela(arte, menu.LOGO_NA_ARTE_RETRATO)
		var treinador := _na_tela(arte, menu.TREINADOR_NA_ARTE_RETRATO)
		var painel: Rect2 = retrato.get_node("MolduraRetrato").get_global_rect()
		assert_true(tela.encloses(logo), "logo inteiro em %s" % tamanho)
		assert_true(tela.encloses(painel), "painel inteiro em %s" % tamanho)
		assert_false(painel.intersects(logo), "painel não cobre o logo")
		assert_false(painel.intersects(treinador), "painel não cobre treinador e Eevee")
		assert_lte(painel.end.x, arte.get_global_rect().end.x, "painel sobre a arte, não na faixa")
		assert_almost_eq(painel.get_center().x, tamanho.x / 2.0, 1.0, "painel centralizado")
		assert_lt(painel.end.y, tamanho.y * 0.62, "painel no alto, acima do treinador")
		assert_true(
			retrato.get_node("PainelRetrato").get_global_rect().encloses(
				menu.get_node("VBox").get_global_rect()
			)
		)
		var botao: Button = menu.get_node("VBox/BotaoNovoJogo")
		assert_gte(botao.size.y, 48.0, "área de toque")
		assert_gte(botao.get_theme_font_size("font_size"), 16, "letra legível")
		for chave: String in ["opcoes", "ajuda"]:
			var area: Control = retrato.get_node("AreaRetrato_" + chave)
			assert_gte(area.size.x, 44.0, "toque no ícone " + chave)
			assert_true(tela.encloses(area.get_global_rect()))
			assert_false(area.get_global_rect().intersects(logo), chave + " fora do logo")
		menu.mostrar_ajuda()
		for _i in 2:
			await get_tree().process_frame
		var caixa: Control = menu.get_node("PainelEscolhas").get_child(0)
		assert_true(tela.encloses(caixa.get_global_rect()), "ajuda cabe em %s" % tamanho)


func test_tela_inicial_tem_arte_propria_sem_os_cartoes_de_dificuldade() -> void:
	var menu: Control = MenuScene.instantiate()
	add_child_autofree(menu)
	await get_tree().process_frame
	var arte: TextureRect = menu.find_child("Arte", true, false)
	assert_eq(arte.texture, menu.ARTE_INICIAL, "fundo é a arte da tela inicial")
	assert_ne(arte.texture, TelaDificuldade.ARTE, "a arte da dificuldade não é fundo do menu")
	var cenario: SubViewport = menu.get_node("Cenario3D/SubViewport")
	assert_eq(
		cenario.render_target_update_mode,
		SubViewport.UPDATE_DISABLED,
		"mundo 3D coberto pela arte não é desenhado"
	)
	assert_null(
		menu.find_child("TelaDificuldade", true, false), "dificuldade só depois de Novo Jogo"
	)
	for chave: String in [Campanha.FACIL, Campanha.MEDIA, Campanha.DIFICIL, "voltar"]:
		assert_null(menu.find_child("Area_" + chave, true, false), "sem área " + chave)
	for chave: String in ["opcoes", "ajuda"]:
		assert_not_null(menu.find_child("Icone_" + chave, true, false), "ícone " + chave)
		assert_not_null(menu.find_child("Area_" + chave, true, false), "clique " + chave)
