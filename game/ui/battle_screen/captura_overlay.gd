class_name CapturaOverlay
extends Control
## Mira de lançamento estilo Pokémon GO (ADR-060): o anel colorido encolhe e
## cresce dentro do alvo; "Lançar!" solta a bola com o tamanho do anel do
## momento (Lancamento.classificar). Curva deixa o anel mais rápido e rende
## x1,7; a Fruta Frambo vale para o próximo lançamento.

signal lancado(anel: float, curva: bool, fruta: String)
signal cancelado

var curva: bool = false
var fruta: String = ""
var _t: float = 0.0
var _botao_curva: Button
var _botao_fruta: Button
var _rotulo: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var caixa := HBoxContainer.new()
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(caixa)
	var lancar := Button.new()
	lancar.name = "BotaoLancar"
	lancar.text = "Lançar!"
	lancar.pressed.connect(func() -> void: lancado.emit(anel_atual(), curva, fruta))
	caixa.add_child(lancar)
	_botao_curva = Button.new()
	_botao_curva.name = "BotaoCurva"
	_botao_curva.toggle_mode = true
	_botao_curva.toggled.connect(
		func(v: bool) -> void:
			curva = v
			_atualizar_textos()
	)
	caixa.add_child(_botao_curva)
	_botao_fruta = Button.new()
	_botao_fruta.name = "BotaoFruta"
	_botao_fruta.pressed.connect(_trocar_fruta)
	caixa.add_child(_botao_fruta)
	var voltar := Button.new()
	voltar.text = "Voltar"
	voltar.pressed.connect(func() -> void: cancelado.emit())
	caixa.add_child(voltar)
	_rotulo = Label.new()
	_rotulo.add_theme_font_size_override("font_size", 22)
	add_child(_rotulo)
	_atualizar_textos()
	## Depois dos filhos: o preset usa o tamanho mínimo (botões e texto) para
	## centralizar a fileira embaixo e o rótulo em cima.
	caixa.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 56
	)
	caixa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caixa.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_rotulo.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 12
	)
	_rotulo.grow_horizontal = Control.GROW_DIRECTION_BOTH


func _trocar_fruta() -> void:
	var opcoes: Array[String] = [""]
	for id: String in Lancamento.FRUTAS:
		if Bolsa.contar(id) > 0:
			opcoes.append(id)
	fruta = opcoes[(opcoes.find(fruta) + 1) % opcoes.size()]
	_atualizar_textos()


func _atualizar_textos() -> void:
	_botao_curva.text = "Curva: sim" if curva else "Curva: não"
	var def := ItemRegistry.get_item(fruta) if fruta != "" else null
	_botao_fruta.text = "Fruta: " + (def.nome if def != null else "nenhuma")


func anel_atual() -> float:
	return Lancamento.anel_em(_t, curva)


func _process(delta: float) -> void:
	_t += delta
	var rotulo := Lancamento.classificar(anel_atual())
	_rotulo.text = Lancamento.texto(rotulo) + "!" if rotulo != "" else "Mire no anel"
	queue_redraw()


func _draw() -> void:
	var centro := size / 2.0 - Vector2(0, 30)
	var raio_max := minf(size.x, size.y) * 0.22
	draw_arc(centro, raio_max, 0.0, TAU, 64, Color(1, 1, 1, 0.85), 3.0)
	var anel := anel_atual()
	var cor := Color(0.95, 0.3, 0.2)
	match Lancamento.classificar(anel):
		"Excellent":
			cor = Color(0.3, 0.9, 0.3)
		"Great":
			cor = Color(0.95, 0.85, 0.2)
		"Nice":
			cor = Color(0.95, 0.55, 0.15)
	draw_arc(centro, maxf(4.0, raio_max * anel), 0.0, TAU, 64, cor, 5.0)
