class_name EstiloBloco
extends RefCounted
## Acabamento dos botões do toque e dos painéis rápidos (ADR-051): bloco escuro
## translúcido de cantos quase retos, borda dourada do Vale Dourado com degrau
## embaixo, que "afunda" ao apertar.

const COR_FUNDO := Color(0.08, 0.1, 0.16, 0.72)
const COR_FUNDO_APERTADO := Color(0.36, 0.28, 0.1, 0.85)
const COR_BORDA := Color(0.95, 0.78, 0.35, 0.9)
const COR_TOPO := Color(1.0, 0.93, 0.7, 0.95)
const COR_DESLIGADO := Color(0.08, 0.1, 0.16, 0.4)


static func caixa(fundo: Color, borda: Color, afundado: bool = false) -> StyleBoxFlat:
	## Borda de baixo mais grossa = degrau do bloco; apertado, o degrau passa para
	## cima e o texto desce 2 px.
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fundo
	estilo.set_corner_radius_all(4)
	estilo.set_border_width_all(2)
	estilo.border_width_top = 3 if afundado else 2
	estilo.border_width_bottom = 2 if afundado else 4
	estilo.border_color = borda
	estilo.content_margin_left = 4
	estilo.content_margin_right = 4
	estilo.content_margin_top = 4 if afundado else 2
	estilo.content_margin_bottom = 2 if afundado else 4
	return estilo


static func aplicar(botao: Button) -> void:
	var normal := caixa(COR_FUNDO, COR_BORDA)
	botao.add_theme_stylebox_override("normal", normal)
	botao.add_theme_stylebox_override("hover", normal)
	botao.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var apertado := caixa(COR_FUNDO_APERTADO, COR_TOPO, true)
	botao.add_theme_stylebox_override("pressed", apertado)
	botao.add_theme_stylebox_override("hover_pressed", apertado)
	botao.add_theme_stylebox_override("disabled", caixa(COR_DESLIGADO, Color(0.6, 0.6, 0.6, 0.4)))
	botao.add_theme_color_override("font_color", Color.WHITE)
	botao.add_theme_color_override("font_pressed_color", COR_TOPO)
	botao.add_theme_color_override("font_hover_color", Color.WHITE)
	botao.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	botao.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	botao.add_theme_constant_override("outline_size", 4)
	botao.focus_mode = Control.FOCUS_NONE
