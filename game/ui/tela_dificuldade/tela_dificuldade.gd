class_name TelaDificuldade
extends Control
## Escolha da dificuldade do Modo Aventura (ADR-047). A arte enviada pelo dono
## (`assets/ui/menu_dificuldade.png`, 1672×941) aparece inteira, sem filtro nem
## corte, com a proporção travada (faixas escuras se a janela não for 16:9).
## Por cima, áreas de clique transparentes posicionadas em pixels da própria
## arte, então acompanham a imagem em qualquer resolução.

signal escolheu(dificuldade: String)
signal voltou
signal pediu_opcoes
signal pediu_ajuda

const ARTE: Texture2D = preload("res://assets/ui/menu_dificuldade.png")
const TAMANHO_ARTE := Vector2(1672, 941)
## Retângulos em pixels da arte.
const AREAS: Dictionary = {
	Campanha.FACIL: Rect2(385, 355, 380, 495),
	Campanha.MEDIA: Rect2(790, 355, 380, 495),
	Campanha.DIFICIL: Rect2(1195, 350, 385, 500),
	"voltar": Rect2(25, 843, 237, 75),
	"opcoes": Rect2(1505, 10, 67, 68),
	"ajuda": Rect2(1583, 10, 67, 68),
}
## Selo "DISPONÍVEL" do cartão Fácil, recortado da própria arte; cobre a caixa
## do cadeado de um cartão já liberado.
const SELO_DISPONIVEL := Rect2(436, 748, 280, 64)
const CAIXA_CADEADO: Dictionary = {
	Campanha.MEDIA: Rect2(840, 748, 280, 64),
	Campanha.DIFICIL: Rect2(1246, 748, 280, 64),
}
const AVISOS: Dictionary = {
	Campanha.MEDIA: "Conclua toda a jornada no modo Fácil para desbloquear o Médio.",
	Campanha.DIFICIL: "Conclua toda a jornada no modo Médio para desbloquear o Difícil.",
}
const DICAS: Dictionary = {
	Campanha.FACIL: "Fácil",
	Campanha.MEDIA: "Médio",
	Campanha.DIFICIL: "Difícil",
	"voltar": "Voltar",
	"opcoes": "Opções",
	"ajuda": "Ajuda",
}
const SEGUNDOS_AVISO: float = 3.0
const REGIAO_AVISO := Rect2(560, 855, 840, 70)
const FONTE_AVISO_MIN: int = 14
## Auditoria QA-028: na região acima o aviso cresce para cima conforme o texto
## quebra. Quando assim ele cobriria a caixa "Bloqueado" dos cartões (celular e
## tablet deitados), usa a faixa embaixo dos cartões à direita do Voltar, numa
## linha só e com menos margem interna. QA-033: a margem é menor também dos
## lados, senão em 568×320 o texto quebrava em duas linhas até na faixa.
const REGIAO_AVISO_FAIXA := Rect2(290, 855, 1360, 70)
const MARGEM_AVISO_FAIXA: float = 4.0
## H-001 (Consolidação 2): margem interna do aviso na região reservada, fixa
## aqui. O tema novo de 08/nov (UI-DETALHE) passou o painel para 18/16/18/18 e
## em 1280×720 o aviso em duas linhas descia para a faixa (QA-001 pede a região).
const MARGEM_AVISO: float = 14.0
## Encostar menos que isso (px) na borda da caixa do cadeado não cobre o texto:
## em 1280×720 o aviso em duas linhas encosta meio pixel nela.
const FOLGA_CADEADO: float = 1.0
## Janela em pé (ADR-050): recortes da mesma arte, um abaixo do outro, numa
## coluna que rola. Fundo = a arte desfocada.
const FUNDO_RETRATO: Texture2D = preload("res://assets/ui/menu_dificuldade_fundo.jpg")
## Logo recortado pelo contorno (fundo transparente); placa = retângulo da madeira.
const LOGO_RETRATO: Texture2D = preload("res://assets/ui/menu_dificuldade_logo.png")
const PLACA := Rect2(598, 204, 724, 132)
const CARTOES: Array[String] = [Campanha.FACIL, Campanha.MEDIA, Campanha.DIFICIL]
## Abaixo disso os três cartões lado a lado ficam pequenos demais para ler.
const LARGURA_MIN_TRES_COLUNAS: float = 200.0
const LARGURA_CARTAO_COLUNA: float = 300.0
## Dedo que arrastou mais que isso estava rolando, não escolhendo.
const ARRASTO_MAX: int = 12

var concluidas: Array[String] = []
var _moldura: Control
var _aviso: PanelContainer
var _texto_aviso: Label
var _estilo_aviso: StyleBox
var _estilo_aviso_faixa: StyleBox
var _tempo_aviso: float = 0.0
var _retrato: Control
var _rolagem: ScrollContainer
var _rolagem_no_toque: int = 0


func _init(dificuldades_concluidas: Array[String] = []) -> void:
	concluidas = dificuldades_concluidas


func _ready() -> void:
	name = "TelaDificuldade"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.04, 0.06, 1)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	_moldura = criar_moldura(self)
	for dificuldade: String in CAIXA_CADEADO:
		if liberada(dificuldade):
			var selo := TextureRect.new()
			selo.name = "Selo" + String(DICAS[dificuldade])
			var recorte := AtlasTexture.new()
			recorte.atlas = ARTE
			recorte.region = SELO_DISPONIVEL
			selo.texture = recorte
			selo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			selo.stretch_mode = TextureRect.STRETCH_SCALE
			selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			posicionar(selo, CAIXA_CADEADO[dificuldade])
			_moldura.add_child(selo)
	for chave: String in AREAS:
		_moldura.add_child(criar_area(chave, _clicar.bind(chave)))
	_criar_aviso()
	_montar_retrato()
	resized.connect(_alinhar, CONNECT_DEFERRED)
	_alinhar.call_deferred()


func _process(delta: float) -> void:
	if _tempo_aviso > 0.0:
		_tempo_aviso -= delta
		_aviso.visible = _tempo_aviso > 0.0


func liberada(dificuldade: String) -> bool:
	return DesbloqueioDificuldade.liberada(dificuldade, concluidas)


## O que cada área faz ao ser clicada.
func _clicar(chave: String) -> void:
	match chave:
		"voltar":
			voltou.emit()
		"opcoes":
			pediu_opcoes.emit()
		"ajuda":
			pediu_ajuda.emit()
		_:
			if liberada(chave):
				escolheu.emit(chave)
			else:
				mostrar_aviso(String(AVISOS[chave]))


func mostrar_aviso(texto: String) -> void:
	_texto_aviso.text = texto
	_aviso.visible = true
	_tempo_aviso = SEGUNDOS_AVISO
	_ajustar_fonte_aviso()


func aviso_visivel() -> String:
	return _texto_aviso.text if _aviso.visible else ""


func _criar_aviso() -> void:
	_aviso = PanelContainer.new()
	_aviso.name = "Aviso"
	_aviso.visible = false
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	posicionar(_aviso, REGIAO_AVISO)
	_texto_aviso = Label.new()
	_texto_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.add_child(_texto_aviso)
	_moldura.add_child(_aviso)
	_estilo_aviso = _aviso.get_theme_stylebox("panel").duplicate() as StyleBox
	_estilo_aviso.set_content_margin_all(MARGEM_AVISO)
	_aviso.add_theme_stylebox_override("panel", _estilo_aviso)
	_estilo_aviso_faixa = _estilo_aviso.duplicate() as StyleBox
	_estilo_aviso_faixa.set_content_margin_all(MARGEM_AVISO_FAIXA)
	_moldura.resized.connect(_ajustar_fonte_aviso)


## A letra do aviso acompanha o tamanho da arte na tela (14 a 28 px). Se na
## região reservada ele cobriria a caixa do cadeado, desce para a faixa
## embaixo dos cartões (REGIAO_AVISO_FAIXA).
func _ajustar_fonte_aviso() -> void:
	if _retrato != null and _retrato.visible:
		return
	var tamanho := clampi(roundi(_moldura.size.y * 0.028), FONTE_AVISO_MIN, 28)
	_texto_aviso.add_theme_font_size_override("font_size", tamanho)
	var escala := _moldura.size.y / TAMANHO_ARTE.y
	var topo := REGIAO_AVISO.end.y * escala - _altura_aviso_na_regiao(escala)
	var cadeado: Rect2 = CAIXA_CADEADO[Campanha.MEDIA]  ## os dois na mesma altura
	var na_faixa := topo < cadeado.end.y * escala - FOLGA_CADEADO
	posicionar(_aviso, REGIAO_AVISO_FAIXA if na_faixa else REGIAO_AVISO)
	if na_faixa:
		_aviso.add_theme_stylebox_override("panel", _estilo_aviso_faixa)
	else:
		_aviso.add_theme_stylebox_override("panel", _estilo_aviso)


## Altura (px) do aviso na região reservada: o texto quebra como no Label e o
## aviso nunca fica menor que a região.
func _altura_aviso_na_regiao(escala: float) -> float:
	var fonte := _texto_aviso.get_theme_font("font")
	var tamanho := _texto_aviso.get_theme_font_size("font_size")
	var paragrafo := TextParagraph.new()
	paragrafo.break_flags = (
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	)
	paragrafo.width = REGIAO_AVISO.size.x * escala - _estilo_aviso.get_minimum_size().x
	paragrafo.add_string(_texto_aviso.text, fonte, tamanho)
	var linhas := paragrafo.get_line_count()
	var entre_linhas := _texto_aviso.get_theme_constant("line_spacing")
	var texto := linhas * fonte.get_height(tamanho) + (linhas - 1) * entre_linhas
	return maxf(REGIAO_AVISO.size.y * escala, texto + _estilo_aviso.get_minimum_size().y)


## Recorte da arte do tamanho que o layout der (proporção mantida por quem
## define o tamanho mínimo).
func _recorte(nome: String, regiao: Rect2) -> TextureRect:
	var recorte := AtlasTexture.new()
	recorte.atlas = ARTE
	recorte.region = regiao
	var no := TextureRect.new()
	no.name = nome
	no.texture = recorte
	no.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	no.stretch_mode = TextureRect.STRETCH_SCALE
	no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	no.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return no


func _area_retrato(chave: String, acao: Callable) -> Button:
	var area := criar_area(chave, acao, Rect2(0, 0, 1, 1), Vector2.ONE)
	area.name = "AreaRetrato_" + chave
	return area


func _montar_retrato() -> void:
	_retrato = Control.new()
	_retrato.name = "LayoutRetratoDificuldade"
	_retrato.visible = false
	_retrato.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_retrato)
	var fundo := TextureRect.new()
	fundo.name = "FundoRetrato"
	fundo.texture = FUNDO_RETRATO
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato.add_child(fundo)
	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_retrato.add_child(_rolagem)
	var coluna := VBoxContainer.new()
	coluna.name = "Coluna"
	_rolagem.add_child(coluna)
	var topo := Control.new()
	topo.name = "Topo"
	topo.mouse_filter = Control.MOUSE_FILTER_PASS
	coluna.add_child(topo)
	var logo := _recorte("LogoRetrato", Rect2())
	logo.texture = LOGO_RETRATO
	coluna.add_child(logo)
	coluna.add_child(_recorte("PlacaRetrato", PLACA))
	var grade := GridContainer.new()
	grade.name = "Cartoes"
	grade.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(grade)
	for chave: String in CARTOES:
		var cartao := _recorte("Cartao_" + chave, AREAS[chave])
		if CAIXA_CADEADO.has(chave) and liberada(chave):
			var selo := _recorte("SeloRetrato" + String(DICAS[chave]), SELO_DISPONIVEL)
			var caixa: Rect2 = CAIXA_CADEADO[chave]
			var cartao_arte: Rect2 = AREAS[chave]
			posicionar(
				selo, Rect2(caixa.position - cartao_arte.position, caixa.size), cartao_arte.size
			)
			cartao.add_child(selo)
		var area := _area_retrato(chave, _clicar_retrato.bind(chave))
		## Passa o arrasto adiante para a coluna rolar com o dedo.
		area.mouse_filter = Control.MOUSE_FILTER_PASS
		area.button_down.connect(func() -> void: _rolagem_no_toque = _rolagem.scroll_vertical)
		cartao.add_child(area)
		grade.add_child(cartao)
	var base := Control.new()
	base.name = "Base"
	base.mouse_filter = Control.MOUSE_FILTER_PASS
	coluna.add_child(base)
	## Faixa escura no pé: os cartões passam por baixo dela e do Voltar.
	var faixa := ColorRect.new()
	faixa.name = "FaixaVoltar"
	faixa.color = Color(0.04, 0.05, 0.07, 0.85)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato.add_child(faixa)
	## Engrenagem e "?" ficam na linha do topo e rolam com o conteúdo, para não
	## cobrir o texto dos cartões; o Voltar fica preso no pé.
	for chave: String in ["opcoes", "ajuda", "voltar"]:
		var fixo := _recorte("FixoRetrato_" + chave, AREAS[chave])
		fixo.add_child(_area_retrato(chave, _clicar.bind(chave)))
		(_retrato if chave == "voltar" else topo).add_child(fixo)


func _clicar_retrato(chave: String) -> void:
	if absi(_rolagem.scroll_vertical - _rolagem_no_toque) > ARRASTO_MAX:
		return
	_clicar(chave)


## Janela mais alta que larga troca a arte deitada pela coluna de recortes.
func _alinhar() -> void:
	var em_pe := size.x < size.y
	_moldura.get_parent().visible = not em_pe
	_retrato.visible = em_pe
	var pai_aviso: Control = _retrato if em_pe else _moldura
	if _aviso.get_parent() != pai_aviso:
		_aviso.reparent(pai_aviso, false)
	if em_pe:
		_layout_retrato()
	else:
		## Auditoria QA-001: texto em duas linhas é mais alto que a região; cresce
		## para cima, senão sai pela borda de baixo da janela.
		_aviso.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_ajustar_fonte_aviso()


func _layout_retrato() -> void:
	var largura := size.x
	var altura := size.y
	var margem := roundf(largura * 0.04)
	var util := largura - 2.0 * margem
	var espaco := roundf(maxf(margem * 0.75, 8.0))
	var lado_icone := clampf(largura * 0.11, 44.0, 64.0)
	var topo: Control = _rolagem.get_node("Coluna/Topo")
	for i in 2:
		var icone: Control = topo.get_node("FixoRetrato_" + ["opcoes", "ajuda"][i])
		icone.size = Vector2(lado_icone, lado_icone)
		icone.position = Vector2(largura - margem - (2 - i) * (lado_icone + 8.0) + 8.0, margem)
	var voltar: Control = _retrato.get_node("FixoRetrato_voltar")
	var altura_voltar := roundf(clampf(altura * 0.06, 44.0, 64.0))
	var arte_voltar: Rect2 = AREAS["voltar"]
	voltar.size = Vector2(altura_voltar * arte_voltar.size.x / arte_voltar.size.y, altura_voltar)
	voltar.position = Vector2(margem, altura - margem - altura_voltar)
	var faixa: Control = _retrato.get_node("FaixaVoltar")
	faixa.position = Vector2(0, altura - 2.0 * margem - altura_voltar)
	faixa.size = Vector2(largura, 2.0 * margem + altura_voltar)
	var coluna: VBoxContainer = _rolagem.get_node("Coluna")
	coluna.custom_minimum_size.x = largura
	coluna.add_theme_constant_override("separation", roundi(espaco))
	topo.custom_minimum_size.y = 2.0 * margem + lado_icone - espaco
	coluna.get_node("Base").custom_minimum_size.y = altura_voltar + margem * 2.0
	var tres := (util - 2.0 * espaco) / 3.0 >= LARGURA_MIN_TRES_COLUNAS
	for par: Array in [
		["LogoRetrato", LOGO_RETRATO.get_size(), 560.0], ["PlacaRetrato", PLACA.size, 620.0]
	]:
		var medida: Vector2 = par[1]
		var w := minf(util, par[2])
		(coluna.get_node(par[0]) as Control).custom_minimum_size = Vector2(
			w, roundf(w * medida.y / medida.x)
		)
	var grade: GridContainer = coluna.get_node("Cartoes")
	grade.columns = 3 if tres else 1
	grade.add_theme_constant_override("h_separation", roundi(espaco))
	grade.add_theme_constant_override("v_separation", roundi(espaco))
	var largura_cartao := (
		floorf((util - 2.0 * espaco) / 3.0) if tres else minf(util, LARGURA_CARTAO_COLUNA)
	)
	for chave: String in CARTOES:
		var regiao: Rect2 = AREAS[chave]
		(grade.get_node("Cartao_" + chave) as Control).custom_minimum_size = Vector2(
			largura_cartao, roundf(largura_cartao * regiao.size.y / regiao.size.x)
		)
	_texto_aviso.add_theme_font_size_override("font_size", clampi(roundi(largura * 0.038), 14, 22))
	## Preso acima do Voltar; cresce para cima conforme o texto.
	_aviso.remove_theme_stylebox_override("panel")
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_aviso.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_aviso.offset_left = margem
	_aviso.offset_right = -margem
	_aviso.offset_bottom = -(margem + altura_voltar + espaco)
	_aviso.offset_top = _aviso.offset_bottom


## A arte inteira dentro de um contêiner de proporção fixa. Devolve o Control
## que tem exatamente o tamanho da arte na tela: filhos posicionados com
## `posicionar` ficam presos aos pixels da imagem. A tela inicial passa a
## própria arte (ADR-048).
static func criar_moldura(pai: Control, textura: Texture2D = ARTE) -> Control:
	var proporcao := AspectRatioContainer.new()
	proporcao.name = "ArteMenu"
	proporcao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	proporcao.ratio = float(textura.get_width()) / textura.get_height()
	proporcao.stretch_mode = AspectRatioContainer.STRETCH_FIT
	proporcao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var moldura := Control.new()
	moldura.name = "Moldura"
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	proporcao.add_child(moldura)
	var arte := TextureRect.new()
	arte.name = "Arte"
	arte.texture = textura
	arte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arte.stretch_mode = TextureRect.STRETCH_SCALE
	arte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.add_child(arte)
	pai.add_child(proporcao)
	return moldura


## `tamanho` é o da arte da moldura (por padrão, a da escolha de dificuldade).
static func posicionar(no: Control, regiao: Rect2, tamanho: Vector2 = TAMANHO_ARTE) -> void:
	no.anchor_left = regiao.position.x / tamanho.x
	no.anchor_top = regiao.position.y / tamanho.y
	no.anchor_right = regiao.end.x / tamanho.x
	no.anchor_bottom = regiao.end.y / tamanho.y
	no.offset_left = 0
	no.offset_top = 0
	no.offset_right = 0
	no.offset_bottom = 0


## Botão sem desenho (só a arte aparece), com a mãozinha do mouse e dica.
## Sem `regiao`, usa a área da chave nesta arte.
static func criar_area(
	chave: String, acao: Callable, regiao := Rect2(), tamanho: Vector2 = TAMANHO_ARTE
) -> Button:
	var area := Button.new()
	area.name = "Area_" + chave
	area.flat = true
	area.focus_mode = Control.FOCUS_NONE
	area.tooltip_text = String(DICAS.get(chave, chave))
	area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for estilo: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		area.add_theme_stylebox_override(estilo, StyleBoxEmpty.new())
	posicionar(area, regiao if regiao.has_area() else AREAS[chave], tamanho)
	area.pressed.connect(acao)
	return area
