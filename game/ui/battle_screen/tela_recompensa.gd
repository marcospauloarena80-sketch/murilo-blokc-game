class_name TelaRecompensa
extends Control
## Resultado da batalha de líder (BATALHA-UI 08/nov/2026): "Vitória!", quem foi
## vencido e a lista do que o jogador ganhou (insígnia, moedas, itens,
## troféu). "Continuar" fecha a batalha pelo caminho de sempre.

signal continuar

var titulo: String = ""
var subtitulo: String = ""
var linhas: Array[String] = []

var _caixa: PanelContainer


func _init(novo_titulo: String, novo_subtitulo: String, novas_linhas: Array[String]) -> void:
	name = "TelaRecompensa"
	titulo = novo_titulo
	subtitulo = novo_subtitulo
	linhas = novas_linhas
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.55)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	_caixa = PanelContainer.new()
	_caixa.name = "Caixa"
	_caixa.add_theme_stylebox_override("panel", HudBatalha.estilo_placa(HudBatalha.COR_BORDA, 4))
	_caixa.set_anchors_preset(Control.PRESET_CENTER)
	_caixa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_caixa.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(_caixa)
	var margem := MarginContainer.new()
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override(
			"margin_" + lado, 14 if lado in ["top", "bottom"] else 22
		)
	_caixa.add_child(margem)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 6)
	margem.add_child(lista)
	lista.add_child(_rotulo("Titulo", titulo, 30, HudBatalha.COR_BORDA))
	lista.add_child(_rotulo("Subtitulo", subtitulo, 18, Color.WHITE))
	var itens := VBoxContainer.new()
	itens.name = "Itens"
	itens.add_theme_constant_override("separation", 2)
	lista.add_child(itens)
	for linha: String in linhas:
		var rotulo := _rotulo("", "• " + linha, 17, Color(1, 0.95, 0.8))
		rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		itens.add_child(rotulo)
	var botao := Button.new()
	botao.name = "BotaoContinuar"
	botao.text = "Continuar"
	botao.custom_minimum_size = Vector2(180, 44)
	botao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	botao.pressed.connect(func() -> void: continuar.emit())
	lista.add_child(botao)
	resized.connect(_ajustar_largura)
	_ajustar_largura()


func _rotulo(nome_no: String, texto: String, tamanho: int, cor: Color) -> Label:
	var rotulo := Label.new()
	if nome_no != "":
		rotulo.name = nome_no
	rotulo.text = texto
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	return rotulo


func _ajustar_largura() -> void:
	var largura := minf(size.x - 24.0, 520.0)
	_caixa.custom_minimum_size.x = largura
	_caixa.offset_left = -largura / 2.0
	_caixa.offset_right = largura / 2.0


## Entrada com um pulinho (só com animações ligadas).
func animar() -> void:
	_caixa.pivot_offset = _caixa.size / 2.0
	_caixa.scale = Vector2.ONE * 0.6
	create_tween().tween_property(_caixa, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
