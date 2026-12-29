class_name CartaoPokedex
extends Button
## Cartão de um número da Pokédex (W17): número, miniatura, nome, tipos nas cores oficiais e
## selo de estado (Pokébola = capturado, ponto verde = dá para capturar agora). Não visto =
## cartão escuro com "?" e "???", sem miniatura nem tipo. Reaproveitado entre páginas:
## configurar() troca o conteúdo sem recriar nós.
## UI-DETALHE (08/nov): cartão em bloco de pixel art (contorno, brilho em cima e degrau
## embaixo), tipos em selos coloridos do tema, Poké Bola de pixel no selo de capturado e
## marca-d'água de Poké Bola atrás do "?" nos não vistos. caixa_pixel() é usada também
## pelo cabeçalho, abas e detalhe da Pokédex.

const LARGURA_MIN: float = 104.0
const ALTURA_MIN: float = 138.0
const CREME: Color = Color("#f6f1e4")
const CREME_HOVER: Color = Color("#fff9ea")
const BORDA: Color = Color("#d8ccb0")
const OCULTO: Color = Color("#2b3142")
const OCULTO_HOVER: Color = Color("#353c50")
const TEXTO: Color = Color("#1d1c22")
const TEXTO_SUAVE: Color = Color("#6d6655")
const TEXTO_OCULTO: Color = Color("#8a93a8")
const DESTAQUE: Color = Color("#e3a72f")
const VERMELHO: Color = Color("#d7263d")
const VERDE: Color = Color("#2fbf71")
const CONTORNO: Color = Color("#0b0d12")
const CONTORNO_CREME: Color = Color("#4a3a22")
const ESCALA_PIXEL: int = 2

static var _estilos: Dictionary = {}
static var _caixas_pixel: Dictionary = {}

var num: int = 0
var especie_id: String = ""

var _numero: Label
var _imagem: TextureRect
var _interrogacao: Label
var _marca_dagua: TextureRect
var _nome: Label
var _margem: MarginContainer
var _tipos: HFlowContainer
var _selo: Control
var _estado: String = "nao_descoberto"
var _disponivel: bool = false


func _init() -> void:
	custom_minimum_size = Vector2(LARGURA_MIN, ALTURA_MIN)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_ALL
	var margem := MarginContainer.new()
	_margem = margem
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 6)
	add_child(margem)
	margem.minimum_size_changed.connect(_ajustar_altura)
	var coluna := VBoxContainer.new()
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 2)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(topo)
	_numero = _rotulo(13)
	_numero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(_numero)
	_selo = Control.new()
	_selo.custom_minimum_size = Vector2(16, 16)
	_selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_selo.draw.connect(_desenhar_selo)
	topo.add_child(_selo)
	var palco := CenterContainer.new()
	palco.custom_minimum_size = Vector2(0, 64)
	palco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(palco)
	_imagem = TextureRect.new()
	_imagem.custom_minimum_size = Vector2(64, 64)
	_imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_imagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.add_child(_imagem)
	_marca_dagua = TextureRect.new()
	_marca_dagua.texture = EstiloMurilo.icone("bola")
	_marca_dagua.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_marca_dagua.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_marca_dagua.custom_minimum_size = Vector2(56, 56)
	_marca_dagua.modulate = Color(0.55, 0.62, 0.78, 0.16)
	_marca_dagua.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.add_child(_marca_dagua)
	_interrogacao = _rotulo(40)
	_interrogacao.text = "?"
	_interrogacao.add_theme_color_override("font_color", TEXTO_OCULTO)
	palco.add_child(_interrogacao)
	_nome = _rotulo(15)
	_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_nome.clip_text = true
	coluna.add_child(_nome)
	_tipos = HFlowContainer.new()  ## dois tipos longos quebram em duas linhas
	_tipos.alignment = FlowContainer.ALIGNMENT_CENTER
	_tipos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tipos.add_theme_constant_override("h_separation", 3)
	_tipos.add_theme_constant_override("v_separation", 2)
	coluna.add_child(_tipos)
	for i in 2:
		var pilula := CartaoPokedex.pilula_tipo("normal", 12)
		_tipos.add_child(pilula)


## O botão não mede os filhos: cresce com o conteúdo (dois tipos longos = duas linhas).
func _ajustar_altura() -> void:
	custom_minimum_size.y = maxf(ALTURA_MIN, _margem.get_combined_minimum_size().y)


func _rotulo(tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_constant_override("outline_size", 0)  ## contorno do tema borra no creme
	rotulo.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rotulo


## Mostra o número; oculto quando nenhuma forma foi vista.
func configurar(novo_num: int) -> void:
	num = novo_num
	especie_id = IndicePokedex.id_exibido(num)
	_estado = IndicePokedex.estado(num)
	_disponivel = IndicePokedex.disponivel(num)
	var visto := _estado != "nao_descoberto"
	_numero.text = "#%03d" % num
	_numero.add_theme_color_override("font_color", TEXTO_SUAVE if visto else TEXTO_OCULTO)
	_imagem.visible = visto
	_interrogacao.visible = not visto
	_imagem.texture = IndicePokedex.miniatura(num) if visto else null
	_marca_dagua.visible = not visto
	_tipos.visible = visto
	var def := CreatureRegistry.get_creature(especie_id)
	_nome.text = def.nome if visto else "???"
	_nome.add_theme_color_override("font_color", TEXTO if visto else TEXTO_OCULTO)
	tooltip_text = ("#%03d %s" % [num, def.nome]) if visto else "#%03d ainda não visto" % num
	if visto:
		for i in 2:
			var pilula := _tipos.get_child(i) as Label
			pilula.visible = i < def.tipos.size()
			if pilula.visible:
				CartaoPokedex.pintar_pilula(pilula, def.tipos[i])
	for estado_botao: String in ["normal", "hover", "pressed"]:
		add_theme_stylebox_override(estado_botao, _estilo(estado_botao, visto))
	_selo.queue_redraw()


## Texto do cartão (para testes e leitores de tela): "#025\nPikachu\nCapturado".
func resumo() -> String:
	var linhas: Array[String] = [_numero.text, _nome.text]
	if _estado == "capturado":
		linhas.append("Capturado")
	if _disponivel:
		linhas.append("Disponível")
	return "\n".join(PackedStringArray(linhas))


func _desenhar_selo() -> void:
	if _estado == "capturado":
		_selo.draw_texture_rect(EstiloMurilo.icone("bola"), Rect2(Vector2.ZERO, _selo.size), false)
	elif _disponivel:
		## Losango verde de pixel: "dá para capturar agora".
		var c := (_selo.size / 2.0).floor()
		_selo.draw_rect(Rect2(c.x - 2, c.y - 6, 4, 12), CONTORNO)
		_selo.draw_rect(Rect2(c.x - 6, c.y - 2, 12, 4), CONTORNO)
		_selo.draw_rect(Rect2(c.x - 4, c.y - 4, 8, 8), CONTORNO)
		_selo.draw_rect(Rect2(c.x - 2, c.y - 4, 4, 8), VERDE)
		_selo.draw_rect(Rect2(c.x - 4, c.y - 2, 8, 4), VERDE)
		_selo.draw_rect(Rect2(c.x - 2, c.y - 2, 2, 2), Color("#b8ffd6"))


func _estilo(estado_botao: String, visto: bool) -> StyleBoxTexture:
	var chave := "%s_%s" % [estado_botao, visto]
	if not _estilos.has(chave):
		var realce := estado_botao == "hover"
		var corpo := (
			(CREME_HOVER if realce else CREME) if visto else (OCULTO_HOVER if realce else OCULTO)
		)
		var borda := DESTAQUE if realce else (CONTORNO_CREME if visto else CONTORNO)
		var degrau := 0 if estado_botao == "pressed" else 3
		var base := BORDA if visto else Color("#1e2331")
		_estilos[chave] = caixa_pixel(corpo, borda, degrau, base, [6, 4, 6, 6])
	return _estilos[chave]


## Caixa 9-patch em pixel art (escala 2): contorno com quinas chanfradas, brilho em cima,
## sombra à direita e `degrau` linhas mais escuras embaixo (efeito de bloco). Cacheada.
static func caixa_pixel(
	corpo: Color,
	contorno: Color = CONTORNO,
	degrau: int = 2,
	cor_degrau: Color = Color.TRANSPARENT,
	conteudo: Array = [8, 6, 8, 6]
) -> StyleBoxTexture:
	var chave := (
		"%s|%s|%d|%s|%s"
		% [corpo.to_html(), contorno.to_html(), degrau, cor_degrau.to_html(), conteudo]
	)
	if _caixas_pixel.has(chave):
		return _caixas_pixel[chave]
	if cor_degrau.a == 0.0:
		cor_degrau = corpo.darkened(0.35)
	var lado := 12
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	img.fill_rect(Rect2i(1, 1, lado - 2, lado - 2), corpo)
	img.fill_rect(Rect2i(1, 0, lado - 2, 1), contorno)
	img.fill_rect(Rect2i(1, lado - 1, lado - 2, 1), contorno)
	img.fill_rect(Rect2i(0, 1, 1, lado - 2), contorno)
	img.fill_rect(Rect2i(lado - 1, 1, 1, lado - 2), contorno)
	img.fill_rect(Rect2i(1, 1, lado - 2, 1), corpo.lightened(0.22))
	img.fill_rect(Rect2i(lado - 2, 2, 1, lado - 3), corpo.darkened(0.12))
	if degrau > 0:
		img.fill_rect(Rect2i(1, lado - 1 - degrau, lado - 2, degrau), cor_degrau)
	img.resize(lado * ESCALA_PIXEL, lado * ESCALA_PIXEL, Image.INTERPOLATE_NEAREST)
	var caixa := StyleBoxTexture.new()
	caixa.texture = ImageTexture.create_from_image(img)
	var margem_baixo := maxi(2, degrau + 1)
	caixa.texture_margin_left = 2 * ESCALA_PIXEL
	caixa.texture_margin_right = 2 * ESCALA_PIXEL
	caixa.texture_margin_top = 2 * ESCALA_PIXEL
	caixa.texture_margin_bottom = margem_baixo * ESCALA_PIXEL
	caixa.content_margin_left = float(conteudo[0])
	caixa.content_margin_top = float(conteudo[1])
	caixa.content_margin_right = float(conteudo[2])
	caixa.content_margin_bottom = float(conteudo[3])
	_caixas_pixel[chave] = caixa
	return caixa


## Etiqueta de tipo nas cores oficiais: selo de pixel do tema pintado na cor do tipo.
static func pilula_tipo(tipo: String, tamanho: int = 12) -> Label:
	var pilula := Label.new()
	pilula.theme_type_variation = &"SeloTexto"
	pilula.add_theme_font_size_override("font_size", tamanho)
	pilula.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pilula.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pintar_pilula(pilula, tipo)
	return pilula


static func pintar_pilula(pilula: Label, tipo: String) -> void:
	var cor := TabelaTipos.cor(tipo)
	pilula.text = TabelaTipos.nome(tipo).to_upper()
	var caixa := pilula.get_theme_stylebox("normal") as StyleBoxTexture
	if caixa == null or not pilula.has_theme_stylebox_override("normal"):
		caixa = ThemeDB.get_project_theme().get_stylebox("panel", "Selo").duplicate()
		pilula.add_theme_stylebox_override("normal", caixa)
	caixa.modulate_color = cor
	pilula.add_theme_color_override("font_color", Color.WHITE)


## Botão-pílula das abas (gerações, zonas, formas): escuro com filete na cor; marcado, cheio
## na cor com texto contrastante.
static func estilizar_chip(botao: Button, cor: Color) -> void:
	var normal := caixa_pixel(Color("#262c3d"), CONTORNO, 2, cor, [12, 4, 12, 6])
	var passando := caixa_pixel(Color("#323a50"), DESTAQUE, 2, cor, [12, 4, 12, 6])
	var marcado := caixa_pixel(cor, CONTORNO, 2, cor.darkened(0.4), [12, 4, 12, 6])
	var desligado := caixa_pixel(
		Color("#1d2230"), Color("#2a3042"), 0, Color.TRANSPARENT, [12, 4, 12, 6]
	)
	botao.add_theme_stylebox_override("normal", normal)
	botao.add_theme_stylebox_override("hover", passando)
	botao.add_theme_stylebox_override("pressed", marcado)
	botao.add_theme_stylebox_override("hover_pressed", marcado)
	botao.add_theme_stylebox_override("disabled", desligado)
	botao.add_theme_color_override("font_color", Color("#f3efe4"))
	botao.add_theme_color_override("font_hover_color", Color.WHITE)
	botao.add_theme_color_override("font_focus_color", Color("#f3efe4"))
	botao.add_theme_color_override("font_pressed_color", Color.WHITE)
	botao.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
	botao.add_theme_color_override("font_disabled_color", Color("#7d869b"))


static func cor_do_texto(fundo: Color) -> Color:
	return TEXTO if fundo.get_luminance() > 0.55 else Color.WHITE
