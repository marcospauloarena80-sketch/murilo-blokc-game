extends GutTest
## ADR-047: a escolha de dificuldade mostra a arte original do dono, inteira e
## sem distorção, com áreas de clique presas aos pixels da arte.

const CAMINHO_ARTE: String = "res://assets/ui/menu_dificuldade.png"

var _escolhida: String = ""
var _voltou: bool = false


func before_each() -> void:
	_escolhida = ""
	_voltou = false


func _tela(concluidas: Array[String], tamanho: Vector2) -> TelaDificuldade:
	var raiz := Control.new()
	raiz.size = tamanho
	add_child_autofree(raiz)
	var tela := TelaDificuldade.new(concluidas)
	raiz.add_child(tela)
	tela.escolheu.connect(func(d: String) -> void: _escolhida = d)
	tela.voltou.connect(func() -> void: _voltou = true)
	return tela


func _arrumar() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func _area(tela: TelaDificuldade, chave: String) -> Button:
	return tela.find_child("Area_" + chave, true, false) as Button


func test_arte_e_o_arquivo_original_sem_perda() -> void:
	var original := Image.load_from_file(ProjectSettings.globalize_path(CAMINHO_ARTE))
	var no_jogo := TelaDificuldade.ARTE.get_image()
	assert_eq(no_jogo.get_size(), Vector2i(1672, 941))
	no_jogo.convert(original.get_format())
	assert_eq(no_jogo.get_data(), original.get_data(), "importação sem perda: pixels idênticos")


func test_em_16_por_9_as_areas_caem_nos_pixels_da_arte() -> void:
	var tela := _tela([], Vector2(1672, 941))
	await _arrumar()
	for chave: String in TelaDificuldade.AREAS:
		var r: Rect2 = TelaDificuldade.AREAS[chave]
		var area := _area(tela, chave)
		assert_almost_eq(area.global_position, r.position, Vector2.ONE, chave)
		assert_almost_eq(area.size, r.size, Vector2.ONE, chave)


func test_em_outra_proporcao_a_arte_nao_distorce_e_as_areas_acompanham() -> void:
	var tela := _tela([], Vector2(1280, 1024))
	await _arrumar()
	var arte := tela.find_child("Arte", true, false) as Control
	var escala := 1280.0 / 1672.0
	assert_almost_eq(arte.size, Vector2(1280, 941 * escala), Vector2.ONE, "largura inteira")
	assert_almost_eq(arte.global_position.y, (1024 - 941 * escala) / 2.0, 1.0, "centralizada")
	var r: Rect2 = TelaDificuldade.AREAS[Campanha.MEDIA]
	var area := _area(tela, Campanha.MEDIA)
	assert_almost_eq(area.global_position, arte.global_position + r.position * escala, Vector2.ONE)
	assert_almost_eq(area.size, r.size * escala, Vector2.ONE)


func test_letra_do_aviso_acompanha_o_tamanho_da_arte() -> void:
	var grande := _tela([], Vector2(1672, 941))
	var pequena := _tela([], Vector2(375, 812))
	await _arrumar()
	var fonte := func(tela: TelaDificuldade) -> int:
		var rotulo := tela.find_child("Aviso", true, false).get_child(0) as Label
		return rotulo.get_theme_font_size("font_size")
	assert_eq(fonte.call(grande), 26, "941 px de arte")
	assert_eq(fonte.call(pequena), 14, "piso no celular")


func test_facil_inicia_medio_e_dificil_bloqueados_avisam() -> void:
	var tela := _tela([], Vector2(1672, 941))
	await _arrumar()
	_area(tela, Campanha.MEDIA).pressed.emit()
	assert_eq(_escolhida, "", "Médio bloqueado não inicia")
	assert_string_contains(tela.aviso_visivel(), "modo Fácil")
	_area(tela, Campanha.DIFICIL).pressed.emit()
	assert_eq(_escolhida, "", "Difícil bloqueado não inicia")
	assert_string_contains(tela.aviso_visivel(), "modo Médio")
	_area(tela, Campanha.FACIL).pressed.emit()
	assert_eq(_escolhida, Campanha.FACIL)
	assert_null(tela.find_child("SeloMédio", true, false), "sem selo enquanto bloqueado")


func test_com_facil_concluido_o_medio_libera_e_ganha_o_selo() -> void:
	var concluidas: Array[String] = [Campanha.FACIL]
	var tela := _tela(concluidas, Vector2(1672, 941))
	await _arrumar()
	assert_not_null(tela.find_child("SeloMédio", true, false))
	assert_null(tela.find_child("SeloDifícil", true, false))
	_area(tela, Campanha.DIFICIL).pressed.emit()
	assert_eq(_escolhida, "")
	_area(tela, Campanha.MEDIA).pressed.emit()
	assert_eq(_escolhida, Campanha.MEDIA)


func test_voltar_avisa_quem_abriu() -> void:
	var tela := _tela([], Vector2(1672, 941))
	await _arrumar()
	_area(tela, "voltar").pressed.emit()
	assert_true(_voltou)


func test_areas_nao_desenham_nada_por_cima_da_arte() -> void:
	var tela := _tela([], Vector2(1672, 941))
	await _arrumar()
	for chave: String in TelaDificuldade.AREAS:
		var area := _area(tela, chave)
		assert_eq(area.text, "", chave)
		assert_true(area.get_theme_stylebox("normal") is StyleBoxEmpty, chave)
		assert_true(area.get_theme_stylebox("hover") is StyleBoxEmpty, chave)
