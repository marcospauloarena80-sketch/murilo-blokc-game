class_name PosicaoAviso
extends RefCounted
## H-004: o aviso longo do HUD (F fora do Criativo) é centrado e chegava a 25 px
## dentro da faixa de insígnias (canto direito), que o cortava. Devolve
## (deslocamento em x, topo) do aviso para não encostar na faixa: primeiro empurra
## para a esquerda (com `margem` de folga); se a tela é estreita demais para isso,
## desce para baixo da faixa. Sem encontro, (0, topo).


static func calcular(
	tela_largura: float, aviso: Vector2, topo: float, faixa: Rect2, margem: float = 12.0
) -> Vector2:
	if aviso.x <= 0.0 or faixa.size.x <= 0.0:
		return Vector2(0.0, topo)
	var esquerda := tela_largura / 2.0 - aviso.x / 2.0
	var direita := esquerda + aviso.x
	var cruza_y := faixa.position.y < topo + aviso.y and faixa.end.y > topo
	var cruza_x := direita + margem > faixa.position.x and esquerda < faixa.end.x
	if not (cruza_y and cruza_x):
		return Vector2(0.0, topo)
	var dx := faixa.position.x - margem - direita
	if esquerda + dx >= margem:
		return Vector2(dx, topo)
	return Vector2(0.0, faixa.end.y + 8.0)


## Aplica o cálculo ao painel do aviso (ancorado no topo, no centro da tela).
static func aplicar(painel: Control, faixa: Control, topo: float) -> void:
	var rect := Rect2()
	if faixa.is_visible_in_tree():
		rect = faixa.get_global_rect()
	var tela := painel.get_viewport().get_visible_rect().size.x
	var pos := calcular(tela, painel.size, topo, rect)
	painel.offset_left = pos.x
	painel.offset_right = pos.x
	painel.offset_top = pos.y
	painel.offset_bottom = pos.y
