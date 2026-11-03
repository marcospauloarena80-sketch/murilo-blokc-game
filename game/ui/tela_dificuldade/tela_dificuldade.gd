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
	"opcoes": "Configurações",
	"ajuda": "Ajuda",
}
const SEGUNDOS_AVISO: float = 3.0

var concluidas: Array[String] = []
var _moldura: Control
var _aviso: PanelContainer
var _texto_aviso: Label
var _tempo_aviso: float = 0.0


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


func aviso_visivel() -> String:
	return _texto_aviso.text if _aviso.visible else ""


func _criar_aviso() -> void:
	_aviso = PanelContainer.new()
	_aviso.name = "Aviso"
	_aviso.visible = false
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	posicionar(_aviso, Rect2(560, 855, 840, 70))
	_texto_aviso = Label.new()
	_texto_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.add_child(_texto_aviso)
	_moldura.add_child(_aviso)
	_moldura.resized.connect(_ajustar_fonte_aviso)


## A letra do aviso acompanha o tamanho da arte na tela (14 a 28 px).
func _ajustar_fonte_aviso() -> void:
	var tamanho := clampi(roundi(_moldura.size.y * 0.028), 14, 28)
	_texto_aviso.add_theme_font_size_override("font_size", tamanho)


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
