extends GutTest
## Base dos testes de toque (test_touch_controls e test_touch_gestos): cenas,
## eventos de toque e posições do layout.
## ADR-051 (controles de toque estilo Bedrock; substitui
## a grade de botões dos ADR-025 e 050). Cada dedo é seguido pelo índice: mover,
## olhar e apertar botão funcionam juntos. Os toques são InputEventScreenTouch e
## Drag de verdade, entregues direto ao roteador (_ao_tocar / _ao_arrastar).

const TouchControlsScene := preload("res://ui/touch_controls/touch_controls.tscn")
const PlayerScene := preload("res://entities/player/player.tscn")
const InventoryScreenScene := preload("res://ui/inventory_screen/inventory_screen.tscn")
const PauseScreenScene := preload("res://ui/pause_screen/pause_screen.tscn")
const HudScene := preload("res://ui/hud/hud.tscn")
const ACOES: PackedStringArray = [
	"mover_frente",
	"mover_tras",
	"mover_esquerda",
	"mover_direita",
	"pular",
	"quebrar",
	"colocar",
	"interagir",
	"correr",
	"agachar",
	"voar",
	"comer",
]

var _tela: SubViewport


func before_each() -> void:
	## Testes anteriores da suíte (test_menu_fluxo_completo) trocam de cena de
	## verdade e deixam um Main inteiro pendente/na árvore, com InventoryScreen
	## e PauseScreen próprios que receberiam o InputEventAction antes dos nós
	## deste teste. Flusha a troca pendente e descarta a sobra.
	await get_tree().process_frame
	if get_tree().current_scene != null:
		get_tree().unload_current_scene()
	ControlesToque.restaurar_padrao()
	GameState.modo = GameState.MODO_AVENTURA
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	for acao: String in ACOES:
		Input.action_release(acao)
	ControlesToque.restaurar_padrao()
	GameState.modo = GameState.MODO_AVENTURA
	GameState.mudar_estado(GameState.State.PLAYING)


func _toque(index: int, posicao: Vector2, pressionado: bool) -> InputEventScreenTouch:
	var evento := InputEventScreenTouch.new()
	evento.index = index
	evento.position = posicao
	evento.pressed = pressionado
	return evento


func _arrasto(index: int, posicao: Vector2, relativo: Vector2) -> InputEventScreenDrag:
	var evento := InputEventScreenDrag.new()
	evento.index = index
	evento.position = posicao
	evento.relative = relativo
	return evento


## Tela de celular em pé (Pixel 7): a janela headless dos testes tem 64 px.
func _janela() -> SubViewport:
	if not is_instance_valid(_tela):
		_tela = SubViewport.new()
		_tela.size = Vector2i(412, 839)
		add_child_autofree(_tela)
	return _tela


func _controles(com_toque: bool = true) -> TouchControls:
	var controles := TouchControlsScene.instantiate() as TouchControls
	controles.forcar_toque = com_toque
	_janela().add_child(controles)
	autofree(controles)
	return controles


func _jogador() -> Player:
	var jogador := PlayerScene.instantiate() as Player
	add_child_autofree(jogador)
	return jogador


func _centro(controles: TouchControls, peca: String) -> Vector2:
	return (controles.layout()[peca] as Rect2).get_center()


func _ponto_da_camera(controles: TouchControls) -> Vector2:
	## Lado direito, no meio da altura: fora do joystick e dos botões.
	var tela := controles.get_viewport().get_visible_rect().size
	return Vector2(tela.x * 0.75, tela.y * 0.45)


func _ponto_do_joystick(controles: TouchControls) -> Vector2:
	var zona: Rect2 = controles.layout()["zona_joystick"]
	return zona.get_center()


func _tocar_botao(controles: TouchControls, peca: String, indice: int = 3) -> void:
	controles._ao_tocar(_toque(indice, _centro(controles, peca), true))
	controles._ao_tocar(_toque(indice, _centro(controles, peca), false))
