class_name AnelQuebra
extends Control
## Anel em volta da mira que enche enquanto o bloco é quebrado (ADR-051): antes
## não havia nenhum sinal de quanto faltava. Lê Player.fracao_quebra(); a
## posição do nó é o centro da tela.

const RAIO: float = 20.0
const COR_FUNDO := Color(0, 0, 0, 0.45)
const COR_PROGRESSO := Color(1.0, 0.86, 0.4, 0.95)

var fracao: float = 0.0


func _init() -> void:
	name = "AnelQuebra"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func definir(nova: float) -> void:
	if is_equal_approx(nova, fracao):
		return
	fracao = nova
	queue_redraw()


func _draw() -> void:
	if fracao <= 0.0:
		return
	draw_arc(Vector2.ZERO, RAIO, 0.0, TAU, 40, COR_FUNDO, 6.0, true)
	draw_arc(Vector2.ZERO, RAIO, -PI / 2.0, -PI / 2.0 + TAU * fracao, 40, COR_PROGRESSO, 4.0, true)
