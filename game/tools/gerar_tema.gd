extends SceneTree
## Gera ui/theme/tema_vale.tres: o tema do jogo, montado por código (sem asset
## de terceiro) e registrado em project.godot como gui/theme/custom, então
## vale pra todo Control sem mexer nos .tscn.
## UI-DETALHE (08/nov): a identidade passou dos painéis lisos arredondados para
## pixel art de blocos, a mesma da tela de título e da de dificuldade: moldura
## de pedra com cantoneiras douradas, faixa de madeira nos cabeçalhos, botões
## em bloco (com "degrau" embaixo que some ao apertar), slots fundos e selos.
## Cada textura é desenhada em pixels de arte e ampliada ESCALA vezes (vizinho
## mais próximo); o .tres guarda as texturas embutidas. Uma prancha com todas
## vai para a pasta de capturas da UI.
## Determinístico: cada sub-recurso tem id fixo, então rodar de novo produz o
## mesmo .tres. Prancha de revisão em docs/qa/consolidacao/capturas/ui/.
## Uso: godot --headless -s res://tools/gerar_tema.gd

const CAMINHO_TRES := "res://ui/theme/tema_vale.tres"
const PRANCHA_RELATIVA := "../docs/qa/consolidacao/capturas/ui/tema_prancha.png"
const ESCALA: int = 2

## Paleta (pedra escura, madeira e ouro da arte do título).
const CONTORNO := Color("0b0d12")
const CORPO := Color(0.094, 0.13, 0.17, 0.95)
const CORPO_LUZ := Color("26323f")
const PEDRA := Color("5d6673")
const PEDRA_LUZ := Color("939dab")
const PEDRA_SOMBRA := Color("363c46")
const OURO := Color("f2c14e")
const OURO_ESCURO := Color("9a6a1c")
const OURO_LUZ := Color("fff0a8")
const MADEIRA := Color("8a5a2b")
const MADEIRA_LUZ := Color("b07a40")
const MADEIRA_ESCURA := Color("5e3a18")
const FERRO := Color("a7b0bb")
const SOMBRA := Color(0, 0, 0, 0.45)
const CREME := Color("fff4d6")
const TEXTO_ESCURO := Color(0.12, 0.1, 0.06)
const FUNDO_CAMPO := Color("0d131b")

## Paletas dos botões: corpo, luz, sombra, degrau.
const BOTOES: Dictionary = {
	"": [Color("5f6b7a"), Color("8e9aab"), Color("47505c"), Color("2c323b")],
	"BotaoPrimario": [Color("3f9e35"), Color("7fd85a"), Color("2f7d28"), Color("1d5219")],
	"BotaoPerigo": [Color("cf3036"), Color("ff7a72"), Color("a32228"), Color("6a1418")],
}

var _texturas: Dictionary = {}  ## nome -> Image (para a prancha)
var _fonte_negrito: FontVariation


func _init() -> void:
	var tema := Theme.new()
	tema.default_font_size = 18
	_fonte_negrito = FontVariation.new()
	_fonte_negrito.resource_scene_unique_id = "fonte_negrito"
	_fonte_negrito.variation_embolden = 0.6
	_painel(tema)
	_cabecalho_e_cartao(tema)
	_selo(tema)
	_botoes(tema)
	_slot(tema)
	_rotulos(tema)
	_barra_progresso(tema)
	_separador(tema)
	_campo_texto(tema)
	_caixa_marcar(tema)
	_rolagem(tema)
	_abas(tema)
	_deslizante(tema)
	_lista_e_dica(tema)
	var caminho := ProjectSettings.globalize_path(CAMINHO_TRES)
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	var erro := ResourceSaver.save(tema, CAMINHO_TRES)
	print("TEMA ", caminho, " ", error_string(erro))
	_gravar_prancha()
	quit()


# --- desenho em pixels de arte ---------------------------------------------


func _imagem(w: int, h: int) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	return img


func _ret(img: Image, x: int, y: int, w: int, h: int, cor: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), cor)


## Contorno de 1 pixel com os quatro cantos "chanfrados" (pixel de quina vazio).
func _contorno(img: Image, x: int, y: int, w: int, h: int, cor: Color) -> void:
	_ret(img, x + 1, y, w - 2, 1, cor)
	_ret(img, x + 1, y + h - 1, w - 2, 1, cor)
	_ret(img, x, y + 1, 1, h - 2, cor)
	_ret(img, x + w - 1, y + 1, 1, h - 2, cor)


## Amplia a arte, embute como ImageTexture com id fixo e devolve o StyleBox.
func _caixa_textura(
	id: String, img: Image, margens: Array, conteudo: Array = [], ladrilhar: bool = false
) -> StyleBoxTexture:
	_texturas[id] = img
	var grande := img.duplicate() as Image
	grande.resize(img.get_width() * ESCALA, img.get_height() * ESCALA, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(grande)
	tex.resource_scene_unique_id = "tex_" + id
	var caixa := StyleBoxTexture.new()
	caixa.resource_scene_unique_id = id
	caixa.texture = tex
	var lados := [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]
	for i in 4:
		caixa.set_texture_margin(lados[i], float(margens[i]) * ESCALA)
		if conteudo.size() == 4:
			caixa.set_content_margin(lados[i], float(conteudo[i]))
	if ladrilhar:
		caixa.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		caixa.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return caixa


func _icone(id: String, img: Image) -> ImageTexture:
	_texturas[id] = img
	var grande := img.duplicate() as Image
	grande.resize(img.get_width() * ESCALA, img.get_height() * ESCALA, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(grande)
	tex.resource_scene_unique_id = id
	return tex


## Desenha a partir de uma máscara de texto: cada letra vira uma cor.
func _mascara(linhas: PackedStringArray, cores: Dictionary) -> Image:
	var img := _imagem(linhas[0].length(), linhas.size())
	for y in linhas.size():
		for x in linhas[y].length():
			var c := linhas[y][x]
			if cores.has(c):
				img.set_pixel(x, y, cores[c])
	return img


# --- painéis ----------------------------------------------------------------


## Moldura de pedra: contorno escuro, faixa de pedra com luz em cima/esquerda e
## sombra embaixo/direita, cantoneiras douradas, fio interno e sombra projetada.
func _arte_moldura(corpo: Color, luz_corpo: Color, cantoneira: Color) -> Image:
	var w := 24
	var h := 24
	var img := _imagem(w + 1, h + 1)
	_ret(img, 2, 2, w - 1, h - 1, SOMBRA)
	_ret(img, 1, 1, w - 2, h - 2, CONTORNO)
	_contorno(img, 0, 0, w, h, CONTORNO)
	_ret(img, 1, 1, w - 2, h - 2, PEDRA)
	_ret(img, 1, 1, w - 2, 1, PEDRA_LUZ)
	_ret(img, 1, 1, 1, h - 2, PEDRA_LUZ)
	_ret(img, 1, h - 2, w - 2, 1, PEDRA_SOMBRA)
	_ret(img, w - 2, 2, 1, h - 3, PEDRA_SOMBRA)
	_ret(img, 3, 3, w - 6, h - 6, CONTORNO)
	_ret(img, 4, 4, w - 8, h - 8, corpo)
	_ret(img, 4, 4, w - 8, 1, luz_corpo)
	for canto: Vector2i in [
		Vector2i(1, 1), Vector2i(w - 6, 1), Vector2i(1, h - 6), Vector2i(w - 6, h - 6)
	]:
		_ret(img, canto.x, canto.y, 5, 5, CONTORNO)
		_ret(img, canto.x + 1, canto.y + 1, 3, 3, cantoneira)
		img.set_pixel(canto.x + 1, canto.y + 1, OURO_LUZ)
		img.set_pixel(canto.x + 3, canto.y + 3, OURO_ESCURO)
	return img


func _painel(tema: Theme) -> void:
	var painel := _caixa_textura(
		"painel", _arte_moldura(CORPO, CORPO_LUZ, OURO), [6, 6, 7, 7], [18, 16, 18, 18]
	)
	tema.set_stylebox("panel", "PanelContainer", painel)
	tema.set_stylebox("panel", "Panel", painel)
	tema.set_stylebox("panel", "PopupPanel", painel)
	tema.set_stylebox("panel", "PopupMenu", painel)
	tema.set_stylebox("embedded_border", "Window", painel)


## Faixa de madeira (tábuas com veio e pregos) com cantoneiras de ferro: a mesma
## placa "MODO AVENTURA" da tela de dificuldade. O miolo é ladrilhado.
func _arte_madeira() -> Image:
	var w := 40
	var h := 16
	var img := _imagem(w + 1, h + 1)
	_ret(img, 2, 2, w - 1, h - 1, SOMBRA)
	_ret(img, 1, 1, w - 2, h - 2, CONTORNO)
	_contorno(img, 0, 0, w, h, CONTORNO)
	_ret(img, 1, 1, w - 2, h - 2, MADEIRA)
	_ret(img, 1, 1, w - 2, 1, MADEIRA_LUZ)
	_ret(img, 1, h - 2, w - 2, 1, MADEIRA_ESCURA)
	## Tábuas: emenda horizontal no meio, veios curtos e emendas verticais
	## alternadas (dentro do miolo 6..w-7, que se repete).
	_ret(img, 1, 8, w - 2, 1, MADEIRA_ESCURA)
	_ret(img, 1, 9, w - 2, 1, MADEIRA_LUZ)
	for veio: Vector3i in [
		Vector3i(8, 4, 6), Vector3i(22, 5, 5), Vector3i(13, 11, 7), Vector3i(28, 12, 4)
	]:
		_ret(img, veio.x, veio.y, veio.z, 1, MADEIRA_ESCURA.lerp(MADEIRA, 0.5))
	for emenda: Vector2i in [Vector2i(19, 2), Vector2i(11, 10), Vector2i(30, 10)]:
		_ret(img, emenda.x, emenda.y, 1, 6, MADEIRA_ESCURA)
	for canto: Vector2i in [
		Vector2i(1, 1), Vector2i(w - 6, 1), Vector2i(1, h - 6), Vector2i(w - 6, h - 6)
	]:
		_ret(img, canto.x, canto.y, 5, 5, CONTORNO)
		_ret(img, canto.x + 1, canto.y + 1, 3, 3, FERRO)
		img.set_pixel(canto.x + 2, canto.y + 2, PEDRA_SOMBRA)
		img.set_pixel(canto.x + 1, canto.y + 1, Color.WHITE)
	return img


## Cartão interno: miolo um pouco mais claro que o painel, fio de luz no topo.
func _arte_cartao() -> Image:
	var img := _imagem(12, 12)
	_contorno(img, 0, 0, 12, 12, CONTORNO)
	_ret(img, 1, 1, 10, 10, Color("1f2a36"))
	_ret(img, 1, 1, 10, 1, Color("34445a"))
	_ret(img, 1, 10, 10, 1, Color("141b24"))
	return img


func _cabecalho_e_cartao(tema: Theme) -> void:
	var madeira := _caixa_textura("cabecalho", _arte_madeira(), [6, 6, 7, 7], [16, 8, 16, 10], true)
	tema.set_type_variation("Cabecalho", "PanelContainer")
	tema.set_stylebox("panel", "Cabecalho", madeira)
	var cartao := _caixa_textura("cartao", _arte_cartao(), [2, 2, 2, 2], [10, 8, 10, 8])
	tema.set_type_variation("Cartao", "PanelContainer")
	tema.set_stylebox("panel", "Cartao", cartao)


## Selo em tons de cinza: quem usa pinta com modulate_color (tipo, quantidade).
func _selo(tema: Theme) -> void:
	var img := _imagem(10, 9)
	_contorno(img, 0, 0, 10, 9, Color("1a1a1a"))
	_ret(img, 1, 1, 8, 7, Color("e8e8e8"))
	_ret(img, 1, 1, 8, 1, Color.WHITE)
	_ret(img, 1, 6, 8, 2, Color("a8a8a8"))
	var selo := _caixa_textura("selo", img, [3, 3, 3, 3], [7, 1, 7, 2])
	tema.set_type_variation("Selo", "PanelContainer")
	tema.set_stylebox("panel", "Selo", selo)
	tema.set_type_variation("SeloTexto", "Label")
	tema.set_font_size("font_size", "SeloTexto", 13)
	tema.set_font("font", "SeloTexto", _fonte_negrito)
	tema.set_constant("outline_size", "SeloTexto", 4)


# --- botões -----------------------------------------------------------------


## Botão em bloco: contorno, luz em cima/esquerda, sombra à direita e "degrau"
## escuro embaixo. Apertado: o degrau some e o bloco desce 2 pixels.
func _arte_botao(cores: Array, estado: String) -> Image:
	var w := 16
	var h := 16
	var corpo: Color = cores[0]
	var luz: Color = cores[1]
	var sombra: Color = cores[2]
	var degrau: Color = cores[3]
	var borda := CONTORNO
	match estado:
		"hover":
			corpo = corpo.lightened(0.14)
			luz = luz.lightened(0.2)
			borda = OURO
		"pressed":
			corpo = corpo.darkened(0.12)
			luz = corpo.lightened(0.08)
		"disabled":
			corpo = Color("3b4049")
			luz = Color("4a505a")
			sombra = Color("31353d")
			degrau = Color("24272d")
			borda = Color("1a1c21")
	var img := _imagem(w, h)
	var topo := 2 if estado == "pressed" else 0
	var alto := h - topo
	_ret(img, 1, topo + 1, w - 2, alto - 2, corpo)
	_contorno(img, 0, topo, w, alto, borda)
	_ret(img, 1, topo + 1, w - 2, 1, luz)
	_ret(img, 1, topo + 1, 1, alto - 5, luz)
	_ret(img, w - 2, topo + 2, 1, alto - 5, sombra)
	if estado != "pressed":
		_ret(img, 1, h - 4, w - 2, 3, degrau)
		_ret(img, 1, h - 4, w - 2, 1, sombra)
	else:
		_ret(img, 1, h - 2, w - 2, 1, sombra)
	if estado == "hover":
		img.set_pixel(2, topo + 2, OURO_LUZ)
	return img


func _botoes(tema: Theme) -> void:
	for variacao: String in BOTOES:
		var tipo := "Button" if variacao == "" else variacao
		if variacao != "":
			tema.set_type_variation(variacao, "Button")
		var prefixo := "botao" if variacao == "" else variacao.to_snake_case()
		for estado: String in ["normal", "hover", "pressed", "disabled"]:
			var topo := 9 if estado == "pressed" else 7
			var baixo := 7 if estado == "pressed" else 11
			var caixa := _caixa_textura(
				"%s_%s" % [prefixo, estado],
				_arte_botao(BOTOES[variacao], estado),
				[3, 3 + (2 if estado == "pressed" else 0), 3, 4 if estado != "pressed" else 2],
				[14, topo, 14, baixo]
			)
			tema.set_stylebox(estado, tipo, caixa)
		tema.set_stylebox("hover_pressed", tipo, tema.get_stylebox("pressed", tipo))
		tema.set_stylebox("focus", tipo, _foco("%s_focus" % prefixo))
	tema.set_font("font", "Button", _fonte_negrito)
	tema.set_font_size("font_size", "Button", 18)
	tema.set_constant("outline_size", "Button", 4)
	tema.set_constant("h_separation", "Button", 8)
	tema.set_color("font_outline_color", "Button", Color(0, 0, 0, 0.85))
	tema.set_color("font_color", "Button", Color.WHITE)
	tema.set_color("font_focus_color", "Button", Color.WHITE)
	tema.set_color("font_pressed_color", "Button", OURO_LUZ)
	tema.set_color("font_hover_color", "Button", OURO_LUZ)
	tema.set_color("font_hover_pressed_color", "Button", OURO_LUZ)
	tema.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.38))
	tema.set_color("icon_disabled_color", "Button", Color(1, 1, 1, 0.4))
	## Botão de menu (OptionButton/MenuButton): mesmo bloco, com setinha.
	tema.set_icon("arrow", "OptionButton", _seta_baixo())
	tema.set_constant("arrow_margin", "OptionButton", 8)


## Foco do teclado: só as quinas douradas (não esconde o estado do botão).
func _foco(id: String) -> StyleBoxTexture:
	var img := _imagem(12, 12)
	for canto: Vector2i in [Vector2i(0, 0), Vector2i(8, 0), Vector2i(0, 8), Vector2i(8, 8)]:
		var x := canto.x
		var y := canto.y
		var hx := x if x == 0 else x + 3
		var vy := y if y == 0 else y + 3
		_ret(img, x, vy, 4, 1, OURO_LUZ)
		_ret(img, hx, y, 1, 4, OURO_LUZ)
	var caixa := _caixa_textura(id, img, [5, 5, 5, 5])
	caixa.draw_center = false
	caixa.set_expand_margin_all(3)
	return caixa


func _seta_baixo() -> ImageTexture:
	var m: PackedStringArray = [
		"#########",
		"#ooooooo#",
		".#ooooo#.",
		"..#ooo#..",
		"...#o#...",
		"....#....",
	]
	return _icone("seta_baixo", _mascara(m, {"#": CONTORNO, "o": OURO}))


## Slot de item: buraco fundo (sombra em cima/esquerda, luz embaixo/direita).
## hover: borda dourada fina; pressed (= escolhido): moldura dourada grossa.
func _arte_slot(estado: String) -> Image:
	var img := _imagem(14, 14)
	_contorno(img, 0, 0, 14, 14, CONTORNO)
	_ret(img, 1, 1, 12, 12, Color("1a222c"))
	_ret(img, 1, 1, 12, 2, Color("0f141a"))
	_ret(img, 1, 1, 2, 12, Color("0f141a"))
	_ret(img, 2, 12, 11, 1, Color("3a4656"))
	_ret(img, 12, 2, 1, 11, Color("3a4656"))
	match estado:
		"hover":
			_contorno(img, 0, 0, 14, 14, OURO)
		"pressed":
			_contorno(img, 0, 0, 14, 14, OURO_LUZ)
			_ret(img, 1, 1, 12, 1, OURO)
			_ret(img, 1, 12, 12, 1, OURO_ESCURO)
			_ret(img, 1, 1, 1, 12, OURO)
			_ret(img, 12, 1, 1, 12, OURO_ESCURO)
			_ret(img, 2, 2, 10, 10, Color("2a3442"))
		"disabled":
			_ret(img, 1, 1, 12, 12, Color("14181e"))
	return img


func _slot(tema: Theme) -> void:
	tema.set_type_variation("Slot", "Button")
	for estado: String in ["normal", "hover", "pressed", "disabled"]:
		var caixa := _caixa_textura(
			"slot_" + estado, _arte_slot(estado), [3, 3, 3, 3], [4, 4, 4, 4]
		)
		tema.set_stylebox(estado, "Slot", caixa)
	tema.set_stylebox("hover_pressed", "Slot", tema.get_stylebox("pressed", "Slot"))
	tema.set_stylebox("focus", "Slot", _foco("slot_focus"))
	tema.set_font_size("font_size", "Slot", 13)


# --- texto ------------------------------------------------------------------


func _rotulos(tema: Theme) -> void:
	tema.set_color("font_outline_color", "Label", Color.BLACK)
	tema.set_constant("outline_size", "Label", 3)
	tema.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.35))
	tema.set_constant("shadow_offset_x", "Label", 1)
	tema.set_constant("shadow_offset_y", "Label", 2)
	## Hierarquia: título > subtítulo > corpo (18) > legenda.
	var niveis: Dictionary = {
		"Titulo": [28, CREME, 8, true],
		"Subtitulo": [21, OURO, 6, true],
		"Legenda": [14, Color("b9c4d0"), 3, false],
	}
	for nome: String in niveis:
		var v: Array = niveis[nome]
		tema.set_type_variation(nome, "Label")
		tema.set_font_size("font_size", nome, int(v[0]))
		tema.set_color("font_color", nome, v[1])
		tema.set_constant("outline_size", nome, int(v[2]))
		tema.set_color("font_outline_color", nome, Color("140c04"))
		if v[3]:
			tema.set_font("font", nome, _fonte_negrito)
	tema.set_color("font_outline_color", "RichTextLabel", Color.BLACK)
	tema.set_constant("outline_size", "RichTextLabel", 3)


# --- barras, separador, campos ------------------------------------------------


func _barra_progresso(tema: Theme) -> void:
	var fundo := _imagem(10, 8)
	_contorno(fundo, 0, 0, 10, 8, CONTORNO)
	_ret(fundo, 1, 1, 8, 6, Color("0e1319"))
	_ret(fundo, 1, 1, 8, 1, Color("06080b"))
	_ret(fundo, 1, 6, 8, 1, Color("253040"))
	tema.set_stylebox(
		"background",
		"ProgressBar",
		_caixa_textura("barra_fundo", fundo, [2, 2, 2, 2], [2, 2, 2, 2])
	)
	## Preenchimento em cinza claro (quem usa pinta com modulate_color): brilho
	## em cima, sombra embaixo, como os corações e maçãs do HUD.
	var cheia := _imagem(6, 8)
	_ret(cheia, 1, 1, 4, 6, Color("d8d8d8"))
	_ret(cheia, 1, 1, 4, 2, Color.WHITE)
	_ret(cheia, 1, 5, 4, 2, Color("9a9a9a"))
	var fill := _caixa_textura("barra_cheia", cheia, [1, 2, 1, 2])
	fill.modulate_color = OURO
	tema.set_stylebox("fill", "ProgressBar", fill)
	tema.set_font_size("font_size", "ProgressBar", 13)
	tema.set_color("font_outline_color", "ProgressBar", Color.BLACK)
	tema.set_constant("outline_size", "ProgressBar", 3)


## Fio dourado com losangos nas pontas.
func _separador(tema: Theme) -> void:
	var m: PackedStringArray = [
		"..#....................#..",
		".#o#..................#o#.",
		"#oLo##################oLo#",
		".#o#ddddddddddddddddd##o#.",
		"..#....................#..",
	]
	var img := _mascara(m, {"#": CONTORNO, "o": OURO, "L": OURO_LUZ, "d": OURO_ESCURO})
	_ret(img, 4, 2, 18, 1, OURO)
	var caixa := _caixa_textura("separador", img, [5, 2, 5, 2])
	tema.set_stylebox("separator", "HSeparator", caixa)
	tema.set_constant("separation", "HSeparator", 14)
	var vert := _imagem(3, 8)
	_ret(vert, 0, 0, 3, 8, CONTORNO)
	_ret(vert, 1, 1, 1, 6, OURO_ESCURO)
	tema.set_stylebox("separator", "VSeparator", _caixa_textura("separador_v", vert, [1, 1, 1, 1]))
	tema.set_constant("separation", "VSeparator", 10)


func _campo_texto(tema: Theme) -> void:
	var img := _imagem(10, 10)
	_contorno(img, 0, 0, 10, 10, CONTORNO)
	_ret(img, 1, 1, 8, 8, FUNDO_CAMPO)
	_ret(img, 1, 1, 8, 1, Color("05080c"))
	_ret(img, 1, 8, 8, 1, Color("2b3747"))
	tema.set_stylebox(
		"normal", "LineEdit", _caixa_textura("campo_normal", img, [2, 2, 2, 2], [10, 6, 10, 6])
	)
	var foco := img.duplicate() as Image
	_contorno(foco, 0, 0, 10, 10, OURO)
	var caixa_foco := _caixa_textura("campo_focus", foco, [2, 2, 2, 2])
	caixa_foco.draw_center = false
	tema.set_stylebox("focus", "LineEdit", caixa_foco)
	var leitura := _imagem(10, 10)
	_contorno(leitura, 0, 0, 10, 10, CONTORNO)
	_ret(leitura, 1, 1, 8, 8, Color("2a2f37"))
	tema.set_stylebox(
		"read_only",
		"LineEdit",
		_caixa_textura("campo_leitura", leitura, [2, 2, 2, 2], [10, 6, 10, 6])
	)
	tema.set_color("font_color", "LineEdit", Color.WHITE)
	tema.set_color("font_placeholder_color", "LineEdit", Color(1, 1, 1, 0.45))
	tema.set_color("caret_color", "LineEdit", OURO)
	tema.set_color("selection_color", "LineEdit", Color(OURO, 0.35))


## Caixinha de marcar em pixel: vazia (buraco) e marcada (visto verde).
func _caixa_marcar(tema: Theme) -> void:
	var vazia: PackedStringArray = [
		".##########.",
		"#ssssssssss#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#sffffffffl#",
		"#llllllllll#",
		".##########.",
	]
	var marcada: PackedStringArray = [
		".##########.",
		"#ssssssssss#",
		"#sfffffff##l",
		"#sffffff#gg#",
		"#sfffff#gg#l",
		"##ffff#gg#fl",
		"#g#ff#gg#ffl",
		"#gg##gg#fffl",
		"#sgggg#ffffl",
		"#sf#g#fffffl",
		"#lll#lllllll",
		".##########.",
	]
	var cores := {
		"#": CONTORNO,
		"s": Color("080b0f"),
		"f": FUNDO_CAMPO,
		"l": Color("2b3747"),
		"g": Color("6ee05a")
	}
	var desligada := {
		"#": Color("1a1c21"),
		"s": Color("15181d"),
		"f": Color("23272e"),
		"l": Color("2a2f37"),
		"g": Color("5a6a58")
	}
	for tipo: String in ["CheckBox", "CheckButton"]:
		tema.set_icon("unchecked", tipo, _icone("marcar_vazia", _mascara(vazia, cores)))
		tema.set_icon("checked", tipo, _icone("marcar_cheia", _mascara(marcada, cores)))
		tema.set_icon(
			"unchecked_disabled", tipo, _icone("marcar_vazia_off", _mascara(vazia, desligada))
		)
		tema.set_icon(
			"checked_disabled", tipo, _icone("marcar_cheia_off", _mascara(marcada, desligada))
		)
	tema.set_stylebox("focus", "CheckBox", _foco("marcar_focus"))
	tema.set_font_size("font_size", "CheckBox", 18)
	tema.set_constant("h_separation", "CheckBox", 8)
	tema.set_color("font_color", "CheckBox", Color.WHITE)
	tema.set_color("font_hover_color", "CheckBox", OURO_LUZ)
	tema.set_color("font_pressed_color", "CheckBox", Color.WHITE)
	tema.set_color("font_hover_pressed_color", "CheckBox", OURO_LUZ)
	tema.set_color("font_disabled_color", "CheckBox", Color(1, 1, 1, 0.5))
	tema.set_color("font_outline_color", "CheckBox", Color.BLACK)
	tema.set_constant("outline_size", "CheckBox", 3)


func _rolagem(tema: Theme) -> void:
	var trilho := _imagem(6, 8)
	_ret(trilho, 0, 0, 6, 8, Color(0, 0, 0, 0.45))
	_ret(trilho, 1, 0, 4, 8, Color("0b1016"))
	var pegador := _imagem(6, 8)
	_contorno(pegador, 0, 0, 6, 8, CONTORNO)
	_ret(pegador, 1, 1, 4, 6, PEDRA)
	_ret(pegador, 1, 1, 4, 1, PEDRA_LUZ)
	_ret(pegador, 1, 6, 4, 1, PEDRA_SOMBRA)
	var pegador_luz := pegador.duplicate() as Image
	_ret(pegador_luz, 1, 1, 4, 6, OURO)
	_ret(pegador_luz, 1, 1, 4, 1, OURO_LUZ)
	_ret(pegador_luz, 1, 6, 4, 1, OURO_ESCURO)
	var t := _caixa_textura("rolagem_trilho", trilho, [2, 2, 2, 2], [5, 5, 5, 5])
	var g := _caixa_textura("rolagem_pegador", pegador, [2, 3, 2, 3], [5, 5, 5, 5])
	var gl := _caixa_textura("rolagem_pegador_luz", pegador_luz, [2, 3, 2, 3], [5, 5, 5, 5])
	for tipo: String in ["VScrollBar", "HScrollBar"]:
		tema.set_stylebox("scroll", tipo, t)
		tema.set_stylebox("grabber", tipo, g)
		tema.set_stylebox("grabber_highlight", tipo, gl)
		tema.set_stylebox("grabber_pressed", tipo, gl)


## Abas: a escolhida é uma plaquinha de madeira; as outras, pedra apagada.
func _abas(tema: Theme) -> void:
	var escolhida := _imagem(12, 12)
	_contorno(escolhida, 0, 0, 12, 13, CONTORNO)
	_ret(escolhida, 1, 1, 10, 11, MADEIRA)
	_ret(escolhida, 1, 1, 10, 1, MADEIRA_LUZ)
	_ret(escolhida, 1, 6, 10, 1, MADEIRA_ESCURA)
	_ret(escolhida, 1, 1, 1, 1, OURO_LUZ)
	var outra := _imagem(12, 12)
	_contorno(outra, 0, 2, 12, 11, CONTORNO)
	_ret(outra, 1, 3, 10, 9, Color("2b333e"))
	_ret(outra, 1, 3, 10, 1, Color("3e4855"))
	var passando := outra.duplicate() as Image
	_ret(passando, 1, 3, 10, 9, Color("3a4452"))
	_ret(passando, 1, 3, 10, 1, OURO)
	var sel := _caixa_textura("aba_escolhida", escolhida, [3, 3, 3, 2], [14, 6, 14, 6])
	var nao := _caixa_textura("aba_outra", outra, [3, 4, 3, 2], [12, 8, 12, 5])
	var hov := _caixa_textura("aba_hover", passando, [3, 4, 3, 2], [12, 8, 12, 5])
	for tipo: String in ["TabBar", "TabContainer"]:
		tema.set_stylebox("tab_selected", tipo, sel)
		tema.set_stylebox("tab_unselected", tipo, nao)
		tema.set_stylebox("tab_hovered", tipo, hov)
		tema.set_stylebox("tab_disabled", tipo, nao)
		tema.set_stylebox("tab_focus", tipo, _foco("aba_focus"))
		tema.set_font("font", tipo, _fonte_negrito)
		tema.set_font_size("font_size", tipo, 16)
		tema.set_color("font_selected_color", tipo, CREME)
		tema.set_color("font_unselected_color", tipo, Color("aeb8c4"))
		tema.set_color("font_hovered_color", tipo, OURO_LUZ)
		tema.set_color("font_outline_color", tipo, Color.BLACK)
		tema.set_constant("outline_size", tipo, 4)
		tema.set_constant("h_separation", tipo, 4)
	tema.set_stylebox("panel", "TabContainer", tema.get_stylebox("panel", "PanelContainer"))


## Barra deslizante: trilho fundo com parte cheia dourada e uma Poké Bola de
## pixel como pegador.
func _deslizante(tema: Theme) -> void:
	var trilho := _imagem(8, 6)
	_contorno(trilho, 0, 0, 8, 6, CONTORNO)
	_ret(trilho, 1, 1, 6, 4, Color("0b1016"))
	var cheio := _imagem(8, 6)
	_contorno(cheio, 0, 0, 8, 6, CONTORNO)
	_ret(cheio, 1, 1, 6, 4, OURO)
	_ret(cheio, 1, 1, 6, 1, OURO_LUZ)
	_ret(cheio, 1, 4, 6, 1, OURO_ESCURO)
	var bola: PackedStringArray = [
		"...####...",
		"..#rrrr#..",
		".#rwrrrr#.",
		"#rrrrrrrr#",
		"####ww####",
		"#kkkwwkkk#",
		"#wwwwwwww#",
		".#wwwwww#.",
		"..#wwww#..",
		"...####...",
	]
	var cores := {"#": CONTORNO, "r": Color("e3363c"), "w": Color("f4f4f4"), "k": Color("222222")}
	var cores_luz := {
		"#": OURO_ESCURO, "r": Color("ff5a5f"), "w": Color.WHITE, "k": Color("444444")
	}
	cores["w"] = Color("f4f4f4")
	for tipo: String in ["HSlider", "VSlider"]:
		tema.set_stylebox(
			"slider", tipo, _caixa_textura("deslizante_trilho", trilho, [2, 2, 2, 2], [0, 4, 0, 4])
		)
		tema.set_stylebox(
			"grabber_area",
			tipo,
			_caixa_textura("deslizante_cheio", cheio, [2, 2, 2, 2], [0, 4, 0, 4])
		)
		tema.set_stylebox(
			"grabber_area_highlight",
			tipo,
			_caixa_textura("deslizante_cheio", cheio, [2, 2, 2, 2], [0, 4, 0, 4])
		)
		tema.set_icon("grabber", tipo, _icone("pegador_bola", _mascara(bola, cores)))
		tema.set_icon(
			"grabber_highlight", tipo, _icone("pegador_bola_luz", _mascara(bola, cores_luz))
		)
		tema.set_icon("grabber_disabled", tipo, _icone("pegador_bola", _mascara(bola, cores)))


func _lista_e_dica(tema: Theme) -> void:
	var dica := _caixa_textura("dica", _arte_cartao(), [2, 2, 2, 2], [10, 6, 10, 6])
	tema.set_stylebox("panel", "TooltipPanel", dica)
	tema.set_font_size("font_size", "TooltipLabel", 15)
	tema.set_color("font_color", "TooltipLabel", CREME)
	tema.set_color("font_outline_color", "TooltipLabel", Color.BLACK)
	tema.set_constant("outline_size", "TooltipLabel", 3)
	var hover := _imagem(6, 6)
	_ret(hover, 0, 0, 6, 6, Color(OURO, 0.25))
	_contorno(hover, 0, 0, 6, 6, OURO)
	tema.set_stylebox(
		"hover", "PopupMenu", _caixa_textura("menu_hover", hover, [2, 2, 2, 2], [8, 4, 8, 4])
	)
	tema.set_color("font_hover_color", "PopupMenu", OURO_LUZ)
	tema.set_constant("v_separation", "PopupMenu", 8)
	tema.set_stylebox(
		"panel",
		"ItemList",
		_caixa_textura("cartao_lista", _arte_cartao(), [2, 2, 2, 2], [6, 6, 6, 6])
	)


## Prancha com todas as artes (tamanho de arte x ESCALA x 2) para revisão.
func _gravar_prancha() -> void:
	var nomes := _texturas.keys()
	nomes.sort()
	var zoom := ESCALA * 2
	var x := 8
	var y := 8
	var alto_linha := 0
	var largura := 1200
	var folha := Image.create(largura, 900, false, Image.FORMAT_RGBA8)
	folha.fill(Color("3a5a3a"))
	for nome: String in nomes:
		var img := (_texturas[nome] as Image).duplicate() as Image
		img.resize(img.get_width() * zoom, img.get_height() * zoom, Image.INTERPOLATE_NEAREST)
		if x + img.get_width() > largura - 8:
			x = 8
			y += alto_linha + 8
			alto_linha = 0
		folha.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, y))
		x += img.get_width() + 8
		alto_linha = maxi(alto_linha, img.get_height())
	var caminho := ProjectSettings.globalize_path("res://").path_join(PRANCHA_RELATIVA)
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	folha.crop(largura, mini(900, y + alto_linha + 8))
	folha.save_png(caminho)
	print("PRANCHA ", caminho)
