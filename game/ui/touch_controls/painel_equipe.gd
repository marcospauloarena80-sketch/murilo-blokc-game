class_name PainelEquipe
extends Control
## Painel compacto da equipe (ADR-051), aberto pelo menu do toque: nome, nível
## e vida de cada Pokémon da equipe, só leitura (trocar e guardar continuam no
## Laboratório). Entra na pilha de telas; fecha em Fechar, tocando fora ou Esc.

const ID_TELA: String = "equipe"

var _aberto: bool = false
var _lista: VBoxContainer


func _init() -> void:
	name = "PainelEquipe"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.45)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var painel := PanelContainer.new()
	painel.name = "Painel"
	painel.add_theme_stylebox_override(
		"panel", EstiloBloco.caixa(Color(0.08, 0.1, 0.16, 0.94), EstiloBloco.COR_BORDA)
	)
	painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	painel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	painel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(painel)
	var margem := MarginContainer.new()
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 14)
	painel.add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	margem.add_child(coluna)
	var titulo := Label.new()
	titulo.text = "Equipe"
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", EstiloBloco.COR_BORDA)
	coluna.add_child(titulo)
	_lista = VBoxContainer.new()
	_lista.name = "Lista"
	_lista.add_theme_constant_override("separation", 4)
	coluna.add_child(_lista)
	var botao := Button.new()
	botao.name = "BotaoFechar"
	botao.text = "Fechar"
	botao.custom_minimum_size = Vector2(120, 44)
	botao.add_theme_font_size_override("font_size", 16)
	EstiloBloco.aplicar(botao)
	botao.pressed.connect(fechar)
	coluna.add_child(botao)


static func linha(cubelin: CreatureInstance) -> String:
	var texto := (
		"%s  Nv.%d  PS %d/%d"
		% [cubelin.nome_exibido(), cubelin.nivel, cubelin.vida_atual, cubelin.vida_maxima_efetiva()]
	)
	return texto + "  (desmaiado)" if cubelin.esta_desmaiado() else texto


func abrir() -> void:
	for filho: Node in _lista.get_children():
		filho.queue_free()
	var textos: Array[String] = []
	for cubelin: CreatureInstance in GameState.equipe_cubelins:
		textos.append(linha(cubelin))
	if textos.is_empty():
		textos.append("Nenhum Pokémon na equipe ainda.")
	for texto: String in textos:
		var rotulo := Label.new()
		rotulo.text = texto
		rotulo.add_theme_font_size_override("font_size", 16)
		_lista.add_child(rotulo)
	_aberto = true
	visible = true
	GameState.abrir_tela(ID_TELA)


func fechar() -> void:
	if not _aberto:
		return
	_aberto = false
	visible = false
	GameState.fechar_tela(ID_TELA)


func aberto() -> bool:
	return _aberto


func textos() -> Array[String]:
	var saida: Array[String] = []
	for filho: Node in _lista.get_children():
		if not filho.is_queued_for_deletion():
			saida.append((filho as Label).text)
	return saida


func _gui_input(event: InputEvent) -> void:
	var tocou := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	if tocou or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
		fechar()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if _aberto and event.is_action_pressed("pausar"):
		fechar()
		get_viewport().set_input_as_handled()
