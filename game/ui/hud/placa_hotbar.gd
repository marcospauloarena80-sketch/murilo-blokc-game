class_name PlacaHotbar
extends Control
## Placa de pedra atrás da barra de itens do HUD (UI-DETALHE, 08/nov): moldura com
## quinas douradas e um buraco de pixel por slot (sombra em cima/esquerda, luz
## embaixo/direita) com o número da tecla no canto. Fica por baixo da hotbar na
## árvore, ignora o mouse e só redesenha quando a hotbar muda de lugar/tamanho.
## caixa() é a moldura de pixel leve do HUD (objetivo, moedas, faixa de insígnias).

const CONTORNO := Color("0b0d12")
const FOLGA: float = 6.0
const DURACAO_NOME: float = 1.4

static var _caixas: Dictionary = {}

var botoes: Array[Button] = []
var _toque: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Moldura de pixel (escala 2): contorno escuro, fio na cor `borda`, brilho no
## topo e quinas claras. Sem sombra, para não pesar sobre o mundo. Cacheada.
static func caixa(corpo: Color, borda: Color, conteudo: Array) -> StyleBoxTexture:
	var chave := "%s|%s|%s" % [corpo.to_html(), borda.to_html(), conteudo]
	if _caixas.has(chave):
		return _caixas[chave]
	var lado := 10
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	img.fill_rect(Rect2i(1, 0, lado - 2, lado), CONTORNO)
	img.fill_rect(Rect2i(0, 1, lado, lado - 2), CONTORNO)
	img.fill_rect(Rect2i(1, 1, lado - 2, lado - 2), borda)
	img.fill_rect(Rect2i(2, 2, lado - 4, lado - 4), corpo)
	img.fill_rect(Rect2i(2, 2, lado - 4, 1), corpo.lightened(0.15))
	for canto: Vector2i in [Vector2i(1, 1), Vector2i(lado - 2, 1), Vector2i(1, lado - 2)]:
		img.set_pixel(canto.x, canto.y, Color("fff0a8"))
	img.set_pixel(lado - 2, lado - 2, borda.darkened(0.4))
	img.resize(lado * 2, lado * 2, Image.INTERPOLATE_NEAREST)
	var estilo := StyleBoxTexture.new()
	estilo.texture = ImageTexture.create_from_image(img)
	estilo.set_texture_margin_all(6)
	estilo.content_margin_left = float(conteudo[0])
	estilo.content_margin_top = float(conteudo[1])
	estilo.content_margin_right = float(conteudo[2])
	estilo.content_margin_bottom = float(conteudo[3])
	_caixas[chave] = estilo
	return estilo


## Segue a hotbar (em coordenadas do `pai`); redesenha só quando muda.
func acompanhar(hotbar: Control, pai: Control, toque: bool) -> void:
	visible = hotbar.visible
	var ret := hotbar.get_global_rect().grow(FOLGA)
	var local := Rect2(ret.position - pai.get_global_rect().position, ret.size)
	if position != local.position or size != local.size or toque != _toque:
		_toque = toque
		position = local.position
		size = local.size
		queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(r.position + Vector2(2, 2), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, CONTORNO)
	draw_rect(r.grow(-2), Color("5d6673"))
	draw_rect(Rect2(2, 2, r.size.x - 4, 2), Color("939dab"))
	draw_rect(Rect2(2, r.size.y - 4, r.size.x - 4, 2), Color("363c46"))
	for canto: Vector2 in [
		Vector2(2, 2), Vector2(r.size.x - 6, 2), Vector2(2, r.size.y - 6), r.size - Vector2(6, 6)
	]:
		draw_rect(Rect2(canto, Vector2(4, 4)), Color("f2c14e"))
	var fonte := get_theme_default_font()
	var origem := get_global_rect().position
	for i in range(botoes.size()):
		var s := botoes[i].get_global_rect()
		var b := Rect2(s.position - origem, s.size)
		draw_rect(b.grow(2), CONTORNO)
		draw_rect(b, Color("1a222c"))
		draw_rect(Rect2(b.position, Vector2(b.size.x, 3)), Color("0b1016"))
		draw_rect(Rect2(b.position, Vector2(3, b.size.y)), Color("0b1016"))
		draw_rect(Rect2(b.position.x, b.end.y - 2, b.size.x, 2), Color("3a4656"))
		draw_rect(Rect2(b.end.x - 2, b.position.y, 2, b.size.y), Color("3a4656"))
		if not _toque and b.size.x >= 36.0:
			draw_string(
				fonte,
				b.position + Vector2(4, 12),
				str(i + 1),
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				10,
				Color(1, 1, 1, 0.45)
			)


## Mostra `texto` centrado em `centro_x` com o topo em `y` e esmaece depois de
## DURACAO_NOME (nome do item ao trocar de slot). Devolve o tween para cancelar.
static func mostrar_nome(rotulo: Label, texto: String, centro_x: float, y: float) -> Tween:
	rotulo.text = texto
	rotulo.visible = true
	rotulo.reset_size()
	rotulo.position = Vector2(centro_x - rotulo.size.x / 2.0, y)
	rotulo.modulate.a = 1.0
	var tween := rotulo.create_tween()
	tween.tween_interval(DURACAO_NOME)
	tween.tween_property(rotulo, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func() -> void: rotulo.visible = false)
	return tween
