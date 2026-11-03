class_name VisualJoystick
extends Control
## Desenho do joystick do toque (ADR-051): base redonda com alça, ou cruz no
## modo D-pad. Fica fraco parado (mostra onde mexer) e forte em uso. A posição
## do nó é o centro; o desenho é feito em volta da origem.

var raio: float = 60.0
var dpad: bool = false
var ativo: bool = false
var alca: Vector2 = Vector2.ZERO  ## deslocamento da alça em pixels
var direcao: Vector2 = Vector2.ZERO  ## direção já tratada (zona morta / D-pad)


func _init() -> void:
	name = "Joystick"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var forca := 1.0 if ativo else 0.5
	var fundo := Color(EstiloBloco.COR_FUNDO, 0.45 * forca)
	var borda := Color(EstiloBloco.COR_BORDA, 0.85 * forca)
	if dpad:
		_desenhar_cruz(fundo, borda)
		return
	draw_circle(Vector2.ZERO, raio, fundo)
	draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, borda, 2.0, true)
	draw_circle(alca, raio * 0.42, Color(1, 1, 1, 0.55 * forca))
	draw_arc(alca, raio * 0.42, 0.0, TAU, 32, borda, 2.0, true)


func _desenhar_cruz(fundo: Color, borda: Color) -> void:
	var braco := raio * 0.62
	var largura := raio * 0.6
	for eixo: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var centro := eixo * (raio - braco / 2.0)
		var tamanho := Vector2(largura, braco) if eixo.x == 0.0 else Vector2(braco, largura)
		var ret := Rect2(centro - tamanho / 2.0, tamanho)
		var aceso := ativo and direcao.dot(eixo) > 0.3
		draw_rect(ret, Color(EstiloBloco.COR_FUNDO_APERTADO, 0.9) if aceso else fundo)
		draw_rect(ret, borda, false, 2.0)
	draw_rect(Rect2(-largura / 2.0, -largura / 2.0, largura, largura), fundo)
