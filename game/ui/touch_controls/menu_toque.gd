class_name MenuToque
extends Control
## Menu rápido do toque (ADR-051): os comandos de Pokémon e de jogo que não
## precisam de botão fixo (Equipe, Caderno, Mochila, Ginásios, Mapa, Controles e,
## na Aventura, os poderes Voar e Turbo) num círculo em volta do centro da tela.
## Entra na pilha de telas: enquanto aberto o jogo fica em PAUSED, então o
## jogador não anda nem gira. Fecha ao escolher, ao tocar fora, em Fechar ou Esc.

const ID_TELA: String = "menu_toque"
const TAMANHO_ITEM := Vector2(104, 48)

var _aberto: bool = false
var _itens: Array[Button] = []
var _fechar: Button


func _init() -> void:
	name = "MenuToque"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.45)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	_fechar = _novo_botao("Fechar")
	_fechar.pressed.connect(fechar)


## `itens`: [{"texto": String, "acao": Callable}], na ordem do círculo.
func abrir(itens: Array[Dictionary]) -> void:
	for botao: Button in _itens:
		botao.queue_free()
	_itens.clear()
	for item: Dictionary in itens:
		var botao := _novo_botao(item["texto"])
		botao.name = "Item" + String(item["texto"])
		botao.pressed.connect(_escolher.bind(item["acao"]))
		_itens.append(botao)
	_aberto = true
	visible = true
	_arrumar()
	GameState.abrir_tela(ID_TELA)


func fechar() -> void:
	if not _aberto:
		return
	_aberto = false
	visible = false
	GameState.fechar_tela(ID_TELA)


func aberto() -> bool:
	return _aberto


func itens() -> Array[Button]:
	return _itens


func _novo_botao(texto: String) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = TAMANHO_ITEM
	botao.size = TAMANHO_ITEM
	botao.add_theme_font_size_override("font_size", 16)
	EstiloBloco.aplicar(botao)
	add_child(botao)
	return botao


func _arrumar() -> void:
	var tela := get_viewport_rect().size
	var centro := tela / 2.0
	var raio := minf(minf(tela.x, tela.y) * 0.5 - TAMANHO_ITEM.y - 8.0, 190.0)
	raio = maxf(raio, TAMANHO_ITEM.x * 0.9)
	_fechar.position = centro - TAMANHO_ITEM / 2.0
	for i in range(_itens.size()):
		var angulo := -PI / 2.0 + TAU * i / _itens.size()
		var ponto := centro + Vector2(cos(angulo) * raio, sin(angulo) * raio * 0.9)
		ponto.x = clampf(ponto.x, TAMANHO_ITEM.x / 2.0 + 8.0, tela.x - TAMANHO_ITEM.x / 2.0 - 8.0)
		_itens[i].position = ponto - TAMANHO_ITEM / 2.0


func _escolher(acao: Callable) -> void:
	## Fecha antes: as telas só abrem com o jogo em PLAYING.
	fechar()
	acao.call()


func _gui_input(event: InputEvent) -> void:
	var tocou := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	if tocou or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
		fechar()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if _aberto and event.is_action_pressed("pausar"):
		fechar()
		get_viewport().set_input_as_handled()
