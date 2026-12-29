class_name IntroLider
extends Control
## Entrada do líder (batalha estilo raid, BATALHA-UI 08/nov/2026): faixa com o
## título do desafio, o nome do líder, a frase dele e a equipe que ele vai
## usar (miniaturas da Pokédex). Some sozinha depois de DURACAO_S ou com um
## toque. Sem animações (headless/testes) conclui na hora.

signal concluida

const DURACAO_S: float = 3.6

var titulo: String = ""
var nome: String = ""
var frase: String = ""
var equipe: Array[CreatureDef] = []

var _concluiu: bool = false
var _faixa: PanelContainer
var _icones: HBoxContainer


func _init(
	novo_titulo: String, novo_nome: String, nova_frase: String, nova_equipe: Array[CreatureDef]
) -> void:
	name = "IntroLider"
	titulo = novo_titulo
	nome = novo_nome
	frase = nova_frase
	equipe = nova_equipe
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.35)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	_faixa = PanelContainer.new()
	_faixa.name = "Faixa"
	var estilo := HudBatalha.estilo_placa(HudBatalha.COR_BORDA_LIDER, 4)
	estilo.bg_color = Color(0.1, 0.05, 0.08, 0.94)
	_faixa.add_theme_stylebox_override("panel", estilo)
	_faixa.set_anchors_preset(Control.PRESET_CENTER)
	_faixa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_faixa.grow_vertical = Control.GROW_DIRECTION_BOTH
	_faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_faixa)
	var margem := MarginContainer.new()
	for lado: String in ["left", "right"]:
		margem.add_theme_constant_override("margin_" + lado, 24)
	for lado: String in ["top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 12)
	_faixa.add_child(margem)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 6)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	margem.add_child(caixa)
	caixa.add_child(_rotulo("Titulo", titulo, 16, HudBatalha.COR_BORDA))
	caixa.add_child(_rotulo("Nome", nome, 30, Color.WHITE))
	var rotulo_frase := _rotulo("Frase", "“%s”" % frase, 17, Color(1, 0.93, 0.85))
	rotulo_frase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa.add_child(rotulo_frase)
	_icones = HBoxContainer.new()
	_icones.name = "Equipe"
	_icones.alignment = BoxContainer.ALIGNMENT_CENTER
	_icones.add_theme_constant_override("separation", 6)
	caixa.add_child(_icones)
	for def: CreatureDef in equipe:
		var icone := TextureRect.new()
		icone.custom_minimum_size = Vector2(44, 44)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.texture = IndicePokedex.miniatura(def.numero_dex) if def.numero_dex > 0 else null
		icone.tooltip_text = def.nome
		_icones.add_child(icone)
	caixa.add_child(
		_rotulo(
			"Dica",
			"Equipe de %d Pokémon · toque para começar" % equipe.size(),
			14,
			Color(1, 1, 1, 0.75)
		)
	)
	resized.connect(_ajustar_largura)
	_ajustar_largura()


func _rotulo(nome_no: String, texto: String, tamanho: int, cor: Color) -> Label:
	var rotulo := Label.new()
	rotulo.name = nome_no
	rotulo.text = texto
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	return rotulo


func _ajustar_largura() -> void:
	var largura := minf(size.x - 24.0, 640.0)
	_faixa.custom_minimum_size.x = largura
	_faixa.offset_left = -largura / 2.0
	_faixa.offset_right = largura / 2.0


## Começa a apresentação; sem animação, conclui na hora.
func iniciar(animado: bool) -> void:
	if not animado:
		concluir()
		return
	_faixa.pivot_offset = _faixa.size / 2.0
	_faixa.scale = Vector2(1.0, 0.05)
	var tween := create_tween()
	tween.tween_property(_faixa, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	for icone: Node in _icones.get_children():
		(icone as Control).modulate.a = 0.0
		tween.tween_property(icone, "modulate:a", 1.0, 0.18)
	tween.tween_interval(maxf(DURACAO_S - 0.3 - 0.18 * _icones.get_child_count(), 0.6))
	tween.tween_callback(concluir)


func concluir() -> void:
	if _concluiu:
		return
	_concluiu = true
	visible = false
	concluida.emit()
	queue_free()


func _gui_input(evento: InputEvent) -> void:
	var toque := evento is InputEventScreenTouch and (evento as InputEventScreenTouch).pressed
	var clique := evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed
	if toque or clique:
		accept_event()
		concluir()
