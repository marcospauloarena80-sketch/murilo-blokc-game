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


## Auditoria QA-001: em 1280×720 o aviso do cartão bloqueado quebrava em duas
## linhas, crescia para baixo e saía pela borda da janela.
func test_aviso_do_cartao_bloqueado_cabe_inteiro_na_janela() -> void:
	for tamanho: Vector2 in [
		Vector2(1280, 720), Vector2(1920, 1080), Vector2(375, 812), Vector2(844, 390)
	]:
		var tela := _tela([], tamanho)
		await _arrumar()
		var prefixo := "AreaRetrato_" if tamanho.x < tamanho.y else "Area_"
		for chave: String in [Campanha.MEDIA, Campanha.DIFICIL]:
			(tela.find_child(prefixo + chave, true, false) as Button).pressed.emit()
			await _arrumar()
			assert_ne(tela.aviso_visivel(), "", "aviso aparece em %s" % tamanho)
			var aviso: Control = tela.find_child("Aviso", true, false)
			var dentro := Rect2(Vector2.ZERO, tamanho).encloses(aviso.get_global_rect())
			assert_true(
				dentro, "aviso de %s inteiro em %s: %s" % [chave, tamanho, aviso.get_global_rect()]
			)


func _arte_na_tela(tela: TelaDificuldade, regiao: Rect2) -> Rect2:
	var arte: Control = tela.find_child("Arte", true, false)
	var escala := arte.size.y / TelaDificuldade.TAMANHO_ARTE.y
	return Rect2(arte.global_position + regiao.position * escala, regiao.size * escala)


## Caixa do cadeado (texto "Conclua toda a jornada...") do cartão na tela, na
## arte deitada ou no recorte do cartão da coluna em pé.
func _texto_do_cadeado(tela: TelaDificuldade, chave: String) -> Rect2:
	var caixa: Rect2 = TelaDificuldade.CAIXA_CADEADO[chave]
	var retrato := _retrato(tela)
	if not retrato.visible:
		return _arte_na_tela(tela, caixa)
	var cartao: Control = retrato.find_child("Cartao_" + chave, true, false)
	var regiao: Rect2 = TelaDificuldade.AREAS[chave]
	var escala := cartao.size / regiao.size
	return Rect2(
		cartao.global_position + (caixa.position - regiao.position) * escala, caixa.size * escala
	)


## Auditoria QA-028: no celular deitado (844×390) a letra fica no piso e o
## aviso, em duas linhas na região reservada, crescia para cima por cima da
## caixa "Bloqueado" do próprio cartão tocado; no tablet deitado (1024×768,
## 1180×820) cobria o pé do texto. QA-033: no celular deitado pequeno
## (568×320) o texto quebrava em duas linhas até na faixa.
func test_aviso_nao_cobre_o_texto_do_cartao_tocado() -> void:
	for tamanho: Vector2 in [
		Vector2(844, 390),
		Vector2(932, 430),
		Vector2(740, 360),
		Vector2(667, 375),
		Vector2(640, 360),
		Vector2(568, 320),
		Vector2(1024, 768),
		Vector2(1180, 820),
		Vector2(768, 1024),
		Vector2(1920, 1080),
	]:
		var tela := _tela([], tamanho)
		await _arrumar()
		var prefixo := "AreaRetrato_" if tamanho.x < tamanho.y else "Area_"
		for chave: String in [Campanha.MEDIA, Campanha.DIFICIL]:
			(tela.find_child(prefixo + chave, true, false) as Button).pressed.emit()
			await _arrumar()
			var aviso := (tela.find_child("Aviso", true, false) as Control).get_global_rect()
			var texto := _texto_do_cadeado(tela, chave)
			assert_true(
				Rect2(Vector2.ZERO, tamanho).encloses(aviso),
				"aviso de %s inteiro em %s: %s" % [chave, tamanho, aviso]
			)
			assert_false(
				aviso.intersects(texto),
				"aviso %s cobre o texto %s de %s em %s" % [aviso, texto, chave, tamanho]
			)


## Auditoria QA-001 segue valendo: em 1280×720 o aviso fica na região
## reservada da arte, preso ao pé dela e crescendo para cima.
func test_em_1280_o_aviso_segue_na_regiao_reservada() -> void:
	var tela := _tela([], Vector2(1280, 720))
	await _arrumar()
	_area(tela, Campanha.MEDIA).pressed.emit()
	await _arrumar()
	var aviso := (tela.find_child("Aviso", true, false) as Control).get_global_rect()
	var regiao := _arte_na_tela(tela, TelaDificuldade.REGIAO_AVISO)
	assert_almost_eq(aviso.position.x, regiao.position.x, 1.0, "mesma esquerda")
	assert_almost_eq(aviso.end.x, regiao.end.x, 1.0, "mesma direita")
	assert_almost_eq(aviso.end.y, regiao.end.y, 1.0, "preso ao pé da região")
	assert_gt(aviso.size.y, regiao.size.y, "duas linhas: cresce para cima")


func test_voltar_avisa_quem_abriu() -> void:
	var tela := _tela([], Vector2(1672, 941))
	await _arrumar()
	_area(tela, "voltar").pressed.emit()
	assert_true(_voltou)


func _retrato(tela: TelaDificuldade) -> Control:
	return tela.find_child("LayoutRetratoDificuldade", true, false)


func test_em_pe_os_cartoes_ficam_grandes_sem_distorcer() -> void:
	for tamanho: Vector2 in [Vector2(375, 812), Vector2(390, 844), Vector2(430, 932)]:
		var tela := _tela([], tamanho)
		await _arrumar()
		var retrato := _retrato(tela)
		assert_true(retrato.visible, "coluna em %s" % tamanho)
		assert_false(tela.find_child("ArteMenu", true, false).visible, "arte deitada some")
		var tela_rect := Rect2(Vector2.ZERO, tamanho)
		for chave: String in TelaDificuldade.CARTOES:
			var cartao: Control = retrato.find_child("Cartao_" + chave, true, false)
			var r: Rect2 = TelaDificuldade.AREAS[chave]
			assert_gte(cartao.size.x, 280.0, "cartão legível " + chave)
			assert_almost_eq(cartao.size.y / cartao.size.x, r.size.y / r.size.x, 0.01, "proporção")
			var g := cartao.get_global_rect()
			assert_true(g.position.x >= 0 and g.end.x <= tamanho.x, "sem corte lateral " + chave)
		var facil: Control = retrato.find_child("Cartao_" + Campanha.FACIL, true, false)
		assert_true(tela_rect.encloses(facil.get_global_rect()), "Fácil inteiro sem rolar")
		var medio: Control = retrato.find_child("Cartao_" + Campanha.MEDIA, true, false)
		assert_lt(medio.global_position.y, tamanho.y, "Médio aparece no pé da tela")
		for chave: String in ["opcoes", "ajuda", "voltar"]:
			var fixo: Control = retrato.find_child("FixoRetrato_" + chave, true, false)
			assert_gte(fixo.size.y, 44.0, "toque em " + chave)
			assert_true(tela_rect.encloses(fixo.get_global_rect()), chave + " na tela")


func test_tablet_em_pe_mostra_os_tres_cartoes_lado_a_lado() -> void:
	var tela := _tela([], Vector2(768, 1024))
	await _arrumar()
	var retrato := _retrato(tela)
	assert_true(retrato.visible)
	var tela_rect := Rect2(0, 0, 768, 1024)
	for chave: String in TelaDificuldade.CARTOES:
		var cartao: Control = retrato.find_child("Cartao_" + chave, true, false)
		assert_true(tela_rect.encloses(cartao.get_global_rect()), "inteiro sem rolar " + chave)
		assert_gte(cartao.size.x, 200.0)


func test_em_pe_mantem_bloqueio_e_desbloqueio() -> void:
	var tela := _tela([], Vector2(375, 812))
	await _arrumar()
	var area := func(chave: String) -> Button:
		return tela.find_child("AreaRetrato_" + chave, true, false) as Button
	(area.call(Campanha.MEDIA) as Button).pressed.emit()
	assert_eq(_escolhida, "", "Médio bloqueado não inicia")
	assert_string_contains(tela.aviso_visivel(), "modo Fácil")
	await _arrumar()
	var aviso: Control = tela.find_child("Aviso", true, false)
	assert_true(Rect2(0, 0, 375, 812).encloses(aviso.get_global_rect()), "aviso cabe na tela")
	(area.call(Campanha.FACIL) as Button).pressed.emit()
	assert_eq(_escolhida, Campanha.FACIL)
	(area.call("voltar") as Button).pressed.emit()
	assert_true(_voltou)
	var concluidas: Array[String] = [Campanha.FACIL]
	var liberada := _tela(concluidas, Vector2(375, 812))
	await _arrumar()
	assert_not_null(liberada.find_child("SeloRetratoMédio", true, false))
	assert_null(liberada.find_child("SeloRetratoDifícil", true, false))


func test_em_pe_arrastar_para_rolar_nao_escolhe() -> void:
	var tela := _tela([], Vector2(375, 812))
	await _arrumar()
	var area := tela.find_child("AreaRetrato_" + Campanha.FACIL, true, false) as Button
	var rolagem := tela.find_child("Rolagem", true, false) as ScrollContainer
	area.button_down.emit()
	rolagem.scroll_vertical = 200
	area.pressed.emit()
	assert_eq(_escolhida, "", "soltar depois de rolar não inicia")


func test_areas_nao_desenham_nada_por_cima_da_arte() -> void:
	var tela := _tela([], Vector2(1672, 941))
	await _arrumar()
	for chave: String in TelaDificuldade.AREAS:
		var area := _area(tela, chave)
		assert_eq(area.text, "", chave)
		assert_true(area.get_theme_stylebox("normal") is StyleBoxEmpty, chave)
		assert_true(area.get_theme_stylebox("hover") is StyleBoxEmpty, chave)
