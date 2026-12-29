class_name EstiloMurilo
extends RefCounted
## Peças de acabamento compartilhadas pelas telas de menu (UI-DETALHE, 08/nov).
## O tema do projeto (ui/theme/tema_vale.tres, gerado por tools/gerar_tema.gd)
## já veste painéis, botões, barras e campos; aqui ficam os pedaços montados:
## cabeçalho de madeira com ícone, selos (tipo, quantidade), barras de vida/XP
## coloridas, fundo desfocado, entrada suave e estado vazio ilustrado.
## Ícones de cabeçalho são pixel art própria desenhada a partir de máscaras.

const SHADER_FUNDO: Shader = preload("res://ui/theme/fundo_desfocado.gdshader")

const OURO := Color("f2c14e")
const OURO_LUZ := Color("fff0a8")
const CREME := Color("fff4d6")
const TEXTO_SUAVE := Color("b9c4d0")
const COR_VIDA_ALTA := Color("4cd964")
const COR_VIDA_MEDIA := Color("f5c542")
const COR_VIDA_BAIXA := Color("ef4b4b")
const COR_XP := Color("4aa8ff")
const COR_MOEDA := Color("ffd23f")
const COR_FUNDO_TELA := Color(0.02, 0.04, 0.08, 0.55)
const DURACAO_ENTRADA: float = 0.18
const ESCALA_ICONE: int = 2

## Ícones 12x12 (cada letra uma cor de PALETA_ICONES).
const ICONES: Dictionary = {
	"bola":
	[
		"....####....",
		"..##rrrr##..",
		".#rrwrrrrr#.",
		".#rwrrrrrr#.",
		"#rrrrrrrrrr#",
		"#####ww#####",
		"#kkkkwwkkkk#",
		"#wwwwwwwwww#",
		".#wwwwwwww#.",
		".#wwwwwwww#.",
		"..##wwww##..",
		"....####....",
	],
	"mochila":
	[
		"....####....",
		"...#....#...",
		"..########..",
		".#mmmmmmmm#.",
		"#mMMMMMMMMm#",
		"#mmmmmmmmmm#",
		"#mm#oooo#mm#",
		"#mm#oyyo#mm#",
		"#mm######mm#",
		"#mmmmmmmmmm#",
		".#mmmmmmmm#.",
		"..########..",
	],
	"moeda":
	[
		"...######...",
		"..#yyyyyy#..",
		".#yYYYYYYo#.",
		"#yYYyyyyYYo#",
		"#yYy#yy#yYo#",
		"#yYyy##yyYo#",
		"#yYyy##yyYo#",
		"#yYy#yy#yYo#",
		"#yYYyyyyYYo#",
		".#yYYYYYYo#.",
		"..#oooooo#..",
		"...######...",
	],
	"loja":
	[
		"############",
		"#rrwwrrwwrr#",
		"#rrwwrrwwrr#",
		".#rwwrrwwr#.",
		"..########..",
		"..#mmmmmm#..",
		"..#m####m#..",
		"..#m#cc#m#..",
		"..#m#cc#m#..",
		"..#m####m#..",
		"..#mmmmmm#..",
		"..########..",
	],
	"pokedex":
	[
		"..#########.",
		".#rrrrrrrr##",
		"#rrrrrrrrr#k",
		"#r##rrrrrr#k",
		"#r#cc#rrrr#k",
		"#r#cc#rrrr#k",
		"#r####rrrr#k",
		"#rrrrrrrrr#k",
		"#rr#####rr#k",
		"#rr#kkk#rr#k",
		"#rrrrrrrrr#.",
		".##########.",
	],
	"laboratorio":
	[
		"...######...",
		"....#ww#....",
		"....#ww#....",
		"....#ww#....",
		"...#wwww#...",
		"..#wwwwww#..",
		"..#cccccc#..",
		".#cCcccccc#.",
		".#cccccCcc#.",
		"#cccCcccccc#",
		"#cccccccccc#",
		".##########.",
	],
	"engrenagem":
	[
		".....##.....",
		"..#.#ss#.#..",
		".#s#ssss#s#.",
		"..#ssssss#..",
		".#sss##sss#.",
		"#sss#..#sss#",
		"#sss#..#sss#",
		".#sss##sss#.",
		"..#ssssss#..",
		".#s#ssss#s#.",
		"..#.#ss#.#..",
		".....##.....",
	],
	"pausa":
	[
		"............",
		"..####.####.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..#ww#.#ww#.",
		"..####.####.",
		"............",
	],
	"insignia":
	[
		".....##.....",
		"....#yy#....",
		"....#yy#....",
		"#####YY#####",
		"#yyyYYYYyyy#",
		".#yyYYYYyy#.",
		"..#yyYYyy#..",
		"..#yyyyyy#..",
		".#yyy##yyy#.",
		".#yy#..#yy#.",
		"#yy#....#yy#",
		"###......###",
	],
	"balao":
	[
		".##########.",
		"#wwwwwwwwww#",
		"#wwwwwwwwww#",
		"#ww#ww#ww#w#",
		"#wwwwwwwwww#",
		"#wwwwwwwwww#",
		".####wwwww#.",
		"....#www##..",
		"....#w##....",
		"....##......",
		"............",
		"............",
	],
	"jogar":
	[
		"..##........",
		"..#g##......",
		"..#ggg##....",
		"..#gGggg##..",
		"..#gGggggg#.",
		"..#gGgggggg#",
		"..#gggggggg#",
		"..#gggggg##.",
		"..#gggg##...",
		"..#gg##.....",
		"..###.......",
		"............",
	],
	"salvar":
	[
		"##########..",
		"#bb#ss#bb##.",
		"#bb#ss#bbb##",
		"#bb####bbbb#",
		"#bbbbbbbbbb#",
		"#b########b#",
		"#b#wwwwww#b#",
		"#b#w####w#b#",
		"#b#wwwwww#b#",
		"#b#w####w#b#",
		"#b#wwwwww#b#",
		"############",
	],
	"porta":
	[
		"..########..",
		"..#mmmmmm#..",
		"..#mMMMMm#..",
		"..#mMmmMm#..",
		"..#mMmmMm#..",
		"..#mmmmym#..",
		"..#mMMMMm#..",
		"..#mMmmMm#..",
		"..#mMmmMm#..",
		"..#mmmmmm#..",
		".##########.",
		"############",
	],
	"som":
	[
		"............",
		".....##.....",
		"....#s#..y..",
		"...#ss#...y.",
		"####ss#.y.y.",
		"#sssss#..y.y",
		"#sssss#..y.y",
		"####ss#.y.y.",
		"...#ss#...y.",
		"....#s#..y..",
		".....##.....",
		"............",
	],
	"mira":
	[
		".....ss.....",
		"...ssssss...",
		"..s.s..s.s..",
		".s..s..s..s.",
		".ssss..ssss.",
		"ss...yy...ss",
		"ss...yy...ss",
		".ssss..ssss.",
		".s..s..s..s.",
		"..s.s..s.s..",
		"...ssssss...",
		".....ss.....",
	],
	"camisa":
	[
		"..###..###..",
		".#bb#..#bb#.",
		"#bbbb##bbbb#",
		"#bbbbbbbbbb#",
		".##bbbbbb##.",
		"..#bbbbbb#..",
		"..#bBbbbb#..",
		"..#bbbbbb#..",
		"..#bbbbbb#..",
		"..#bbbbbb#..",
		"..#bbbbbb#..",
		"..########..",
	],
}
const PALETA_ICONES: Dictionary = {
	"#": Color("0b0d12"),
	"r": Color("e3363c"),
	"w": Color("f4f4f4"),
	"k": Color("2a2a2a"),
	"m": Color("b5733a"),
	"M": Color("d89a58"),
	"o": Color("9a6a1c"),
	"y": Color("f2c14e"),
	"Y": Color("fff0a8"),
	"c": Color("5fd3ff"),
	"C": Color("c8f2ff"),
	"s": Color("a7b0bb"),
	"b": Color("3a86ff"),
	"B": Color("8fbcff"),
	"g": Color("3fa535"),
	"G": Color("8fe36a"),
}

static var _icones_cache: Dictionary = {}


## Ícone de cabeçalho em pixel art (24x24 na tela). null se o nome não existe.
static func icone(nome: String) -> Texture2D:
	if _icones_cache.has(nome):
		return _icones_cache[nome]
	if not ICONES.has(nome):
		return null
	var linhas: Array = ICONES[nome]
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for y in linhas.size():
		var linha: String = linhas[y]
		for x in linha.length():
			if PALETA_ICONES.has(linha[x]):
				img.set_pixel(x, y, PALETA_ICONES[linha[x]])
	img.resize(12 * ESCALA_ICONE, 12 * ESCALA_ICONE, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(img)
	_icones_cache[nome] = tex
	return tex


## Ícone em TextureRect nítido (pixel art sem borrar), com lado fixo.
static func imagem(tex: Texture2D, lado: float, nome: String = "Icone") -> TextureRect:
	var rect := TextureRect.new()
	rect.name = nome
	rect.texture = tex
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(lado, lado)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## Miniatura da Pokédex da espécie (null se a folha da geração não existe).
static func miniatura_pokemon(especie_id: String) -> Texture2D:
	var def := CreatureRegistry.get_creature(especie_id)
	if def == null or def.numero_dex <= 0:
		return null
	return IndicePokedex.miniatura_id(especie_id)


## Placa de madeira com ícone e título (variação "Cabecalho" do tema).
## O rótulo fica em `<placa>/Linha/Texto`.
static func cabecalho(
	texto: String, nome_icone: String = "", nome: String = "Cabecalho"
) -> PanelContainer:
	var placa := PanelContainer.new()
	placa.name = nome
	placa.theme_type_variation = &"Cabecalho"
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HBoxContainer.new()
	linha.name = "Linha"
	linha.add_theme_constant_override("separation", 10)
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	placa.add_child(linha)
	if nome_icone != "" and icone(nome_icone) != null:
		linha.add_child(imagem(icone(nome_icone), 24.0))
	var rotulo := Label.new()
	rotulo.name = "Texto"
	rotulo.text = texto
	rotulo.theme_type_variation = &"Titulo"
	rotulo.add_theme_font_size_override("font_size", 22)
	rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	## Preenche a largura (texto centrado): encolhido + quebra de linha viraria
	## uma letra por linha em contêiner estreito.
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	linha.add_child(rotulo)
	return placa


## Fio dourado com losangos nas pontas.
static func separador() -> HSeparator:
	var sep := HSeparator.new()
	sep.name = "Separador"
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sep


## Selo colorido (pílula) com texto curto: tipo, quantidade, "NOVO".
static func selo(texto: String, cor: Color, nome: String = "Selo") -> PanelContainer:
	var caixa := PanelContainer.new()
	caixa.name = nome
	caixa.theme_type_variation = &"Selo"
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	caixa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pintar_selo(caixa, cor)
	var rotulo := Label.new()
	rotulo.name = "Texto"
	rotulo.text = texto
	rotulo.theme_type_variation = &"SeloTexto"
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(rotulo)
	return caixa


static func pintar_selo(caixa: PanelContainer, cor: Color) -> void:
	var base := caixa.get_theme_stylebox("panel", "Selo")
	if base == null:
		base = ThemeDB.get_project_theme().get_stylebox("panel", "Selo")
	var estilo := base.duplicate() as StyleBox
	if estilo is StyleBoxTexture:
		(estilo as StyleBoxTexture).modulate_color = cor
	caixa.add_theme_stylebox_override("panel", estilo)


## Etiqueta de tipo Pokémon com a cor oficial do tipo (TabelaTipos).
static func etiqueta_tipo(tipo: String) -> PanelContainer:
	var etiqueta := selo(TabelaTipos.nome(tipo).to_upper(), TabelaTipos.cor(tipo), "Tipo_" + tipo)
	return etiqueta


static func linha_tipos(tipos: Array, nome: String = "TiposSelos") -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.name = nome
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 4)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for tipo: Variant in tipos:
		linha.add_child(etiqueta_tipo(String(tipo)))
	return linha


## Barra desenhada (vida, XP, contador n/10) com a cor pedida.
static func barra(
	valor: float, maximo: float, cor: Color, altura: float = 10.0, nome: String = "Barra"
) -> ProgressBar:
	var b := ProgressBar.new()
	b.name = nome
	b.show_percentage = false
	b.max_value = maxf(maximo, 1.0)
	b.value = clampf(valor, 0.0, b.max_value)
	b.custom_minimum_size = Vector2(0, altura)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pintar_barra(b, cor)
	return b


static func pintar_barra(b: ProgressBar, cor: Color) -> void:
	var base := b.get_theme_stylebox("fill", "ProgressBar")
	if base == null:
		base = ThemeDB.get_project_theme().get_stylebox("fill", "ProgressBar")
	var estilo := base.duplicate() as StyleBox
	if estilo is StyleBoxTexture:
		(estilo as StyleBoxTexture).modulate_color = cor
	elif estilo is StyleBoxFlat:
		(estilo as StyleBoxFlat).bg_color = cor
	b.add_theme_stylebox_override("fill", estilo)


static func cor_vida(fracao: float) -> Color:
	if fracao > 0.5:
		return COR_VIDA_ALTA
	if fracao > 0.2:
		return COR_VIDA_MEDIA
	return COR_VIDA_BAIXA


## Transforma o ColorRect de fundo de uma tela em mundo desfocado + escurecido
## + vinheta. A cor (alfa) do retângulo continua mandando no escurecimento.
static func desfocar_fundo(rect: ColorRect, escurecer: float = 0.55) -> void:
	var material := ShaderMaterial.new()
	material.shader = SHADER_FUNDO
	rect.material = material
	rect.color = Color(COR_FUNDO_TELA, escurecer)


## Entrada suave (só opacidade: não mexe em tamanho/posição que testes medem).
static func entrar(no: CanvasItem, duracao: float = DURACAO_ENTRADA) -> void:
	if not no.is_inside_tree():
		return
	no.modulate.a = 0.0
	var tween := no.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(no, "modulate:a", 1.0, duracao).set_ease(Tween.EASE_OUT)


## Brilho pulsante leve (destaque do escolhido). Devolve o tween para parar.
static func pulsar(no: CanvasItem) -> Tween:
	var tween := no.create_tween().set_loops()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(no, "self_modulate", Color(1.18, 1.12, 0.95), 0.6).set_trans(
		Tween.TRANS_SINE
	)
	tween.tween_property(no, "self_modulate", Color.WHITE, 0.6).set_trans(Tween.TRANS_SINE)
	return tween


## Estado vazio ilustrado: ícone grande apagado + frase curta.
static func estado_vazio(
	texto: String, nome_icone: String = "bola", nome: String = "Vazio"
) -> VBoxContainer:
	var caixa := VBoxContainer.new()
	caixa.name = nome
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ilustracao := imagem(icone(nome_icone), 48.0, "Ilustracao")
	ilustracao.modulate = Color(1, 1, 1, 0.45)
	ilustracao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	caixa.add_child(ilustracao)
	var rotulo := Label.new()
	rotulo.name = "Texto"
	rotulo.text = texto
	rotulo.theme_type_variation = &"Legenda"
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa.add_child(rotulo)
	return caixa


## Veste uma tela simples feita em .tscn (fundo ColorRect + painel + título):
## fundo desfocado, título vira placa de madeira com ícone (o Label original
## fica escondido no lugar, para quem o procura pelo caminho) e o painel ganha
## largura mínima. Devolve a placa.
static func vestir_tela(
	fundo: ColorRect, titulo: Label, nome_icone: String, largura_min: float = 0.0
) -> PanelContainer:
	desfocar_fundo(fundo)
	var placa := cabecalho(titulo.text, nome_icone)
	titulo.add_sibling(placa)
	titulo.visible = false
	var painel := titulo.get_parent()
	while painel != null and not painel is PanelContainer:
		painel = painel.get_parent()
	if painel != null and largura_min > 0.0:
		(painel as Control).custom_minimum_size.x = largura_min
	return placa
