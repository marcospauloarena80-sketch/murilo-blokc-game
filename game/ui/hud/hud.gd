# gdlint: disable=max-file-lines
class_name Hud
extends CanvasLayer
## HUD sempre visível: hotbar refletindo GameState.inventario_hotbar, objetivo
## atual e avisos curtos (item coletado, missão concluída). Ver
## docs/02-ARQUITETURA.md §4.13. Objetivo e avisos entraram no ADR-027: jogando
## o build real, o jogador não tinha como saber o que fazer nem o que aconteceu.
## Ciclo 6 (6C): vida em corações, fome em maçãs, energia numa barra fina,
## cartão de objetivo que pulsa ao progredir e dicas de controle nos primeiros
## segundos; tudo criado em código, sem assets de terceiros.
## ADR-051 (toque estilo Bedrock): com tela de toque o layout vem de LayoutToque
## (o mesmo dos TouchControls), a hotbar, o minimapa e o objetivo respondem ao
## toque (tocar), o anel na mira mostra a quebra e uma tela cobre o mundo
## enquanto a área inicial é gerada.
## Pedidos 4 e 6 (NPCS-ACABAMENTO): faixa das 18 insígnias com o próximo
## desafio (FaixaInsignias) e o ícone de tela cheia (BotaoTelaCheia) numa
## coluna à direita, abaixo do minimapa (teclado) ou das moedas (toque);
## em telas estreitas a faixa recolhe para "Insígnias N/18".
## UI-DETALHE (08/nov): barra de itens sobre uma placa de pedra com cada slot
## num buraco de pixel (número da tecla no canto), slot escolhido com moldura
## branca, brilho dourado e "levantado"; nome do item aparece e some ao trocar;
## moedas numa plaquinha com moeda de pixel; cartão de objetivo e faixa de
## insígnias com moldura de pixel (caixa_hud) e ícone.

const TAMANHO_SLOT := Vector2(44, 44)
const COR_SLOT_VAZIO := Color(0.15, 0.15, 0.15, 0.6)
const AVISO_TOPO: float = 110.0
const DURACAO_AVISO_SEG: float = 3.0
const DURACAO_AVISO_IMPORTANTE_SEG: float = 5.0
## O aviso esmaece (modulate) nesse tempo final em vez de sumir de uma vez.
const FADE_AVISO_SEG: float = 0.3
## Dica de tecla mostrada ao lado do nome do alvo sob a mira (Ciclo 5, 5E).
const DICA_POR_TIPO: Dictionary = {"npc": "E falar", "criatura": "E desafiar", "bloco": "Q quebrar"}
## Blocos que se usam com E (cama, baú, porta, terra com enxada): a dica de
## quebrar escondia o uso (auditoria QA, 03/nov/2026).
const DICA_USAR_BLOCO: Dictionary = {
	"dormir": "E dormir", "abrir": "E abrir", "porta": "E abrir ou fechar", "arar": "E arar"
}
## Corações e maçãs: 16 x 16 desenhados por código e mostrados em 24 x 24.
const LADO_ICONE: int = 16
const TAMANHO_ICONE := Vector2(24, 24)
const QUANTIDADE_ICONES: int = 10  ## 20 de vida/fome = 10 ícones (2 pontos cada)
const LARGURA_ESTREITA: float = 560.0  ## abaixo disso a fome vai para cima dos corações
## Altura ocupada pelo HUD de baixo (hotbar, ícones, barras, moedas): os botões de
## toque ficam acima dela quando não cabem ao lado da hotbar.
const ALTURA_BASE: float = 136.0
const ALTURA_BASE_ESTREITA: float = 172.0
## Máscaras pixel art: '#' contorno, 'o' preenchimento, 'b' brilho,
## 'c' cabinho, 'f' folha, '.' transparente. Coluna >= 8 é a metade direita.
const MASCARA_CORACAO: PackedStringArray = [
	"................",
	"..####....####..",
	".#oooo#..#oooo#.",
	"#bboooo##oooooo#",
	"#booooooooooooo#",
	"#oooooooooooooo#",
	"#oooooooooooooo#",
	".#oooooooooooo#.",
	".#oooooooooooo#.",
	"..#oooooooooo#..",
	"...#oooooooo#...",
	"....#oooooo#....",
	".....#oooo#.....",
	"......#oo#......",
	".......##.......",
	"................",
]
const MASCARA_MACA: PackedStringArray = [
	".......cc.......",
	".......ccff.....",
	"...####..####...",
	"..#bboo##oooo#..",
	".#bboooooooooo#.",
	".#booooooooooo#.",
	".#oooooooooooo#.",
	".#oooooooooooo#.",
	".#oooooooooooo#.",
	".#oooooooooooo#.",
	".#oooooooooooo#.",
	"..#oooooooooo#..",
	"..#oooooooooo#..",
	"...#ooo##ooo#...",
	"....###..###....",
	"................",
]
const COR_CORACAO := Color("e03a3a")
const COR_CORACAO_CONTORNO := Color("5a1010")
const COR_MACA := Color("f2871e")
const COR_MACA_CONTORNO := Color("7a3f10")
const COR_ICONE_VAZIO := Color("6a6a6a")
const COR_ICONE_VAZIO_CONTORNO := Color("2e2e2e")
## Paleta dos painéis (fundo escuro e borda dourada do Vale Dourado).
const COR_PAINEL := Color(0.08, 0.1, 0.16, 0.86)
const COR_BORDA_PAINEL := Color(0.95, 0.78, 0.35)
## Dicas de controle de um jogo novo: cada linha some ao usar uma das ações.
## Abaixo disso a faixa de insígnias recolhe (as 18 ranhuras não cabem ao
## lado do cartão de objetivo sem cobrir nada).
const LARGURA_FAIXA_COMPLETA: float = 900.0
const DURACAO_DICAS_SEG: float = 25.0
## D-006: textos em ControlesTexto (Ctrl corre, Shift agacha, B monta, F...).
const DICAS_CONTROLES: Dictionary = ControlesTexto.DICAS_HUD

## Só pra teste: força o layout "com tela de toque" (como TouchControls).
var forcar_toque: bool = false
## Ações que o teste declara "apertadas neste quadro" (just_pressed real varia com o quadro).
var acoes_novas_teste: PackedStringArray = PackedStringArray()
## Objetivo recolhido (só o título) por toque no cartão.
var objetivo_recolhido: bool = false

var _botoes: Array[Button] = []
## Ícone + quantidade de cada slot (Ciclo 6, 6B); antes o slot era um botão
## pintado com a cor do item e o número como texto.
var _slots: Array[SlotItem] = []
## Um par (normal, selecionado) por slot, criado uma vez: antes, _process criava
## um StyleBoxFlat novo para os 8 slots em todo quadro.
var _estilos_normal: Array[StyleBoxFlat] = []
var _estilos_selecionado: Array[StyleBoxFlat] = []
var _ultimo_selecionado: Array[bool] = []
var _chunk_manager: ChunkManager
var _label_aviso: Label
var _painel_aviso: PanelContainer
var _label_alvo: Label
var _jogador: Player
var _tempo_aviso: float = 0.0
var _aviso_importante: bool = false
## Vida, fome e energia (6C). As texturas ficam guardadas para comparar por
## identidade: o teste confere o coração pela textura atribuída.
var _tex_cheio: ImageTexture
var _tex_meio: ImageTexture
var _tex_vazio: ImageTexture
var _tex_maca_cheia: ImageTexture
var _tex_maca_vazia: ImageTexture
var _coracoes: Array[TextureRect] = []
var _macas: Array[TextureRect] = []
var _barra_energia: ProgressBar
var _label_moedas: Label
var _barra_poder: ProgressBar  ## carga dos poderes de voar e acelerar (toque)
## Cartão de objetivo (6C): substitui o label solto do ADR-027.
var _cartao_objetivo: PanelContainer
var _label_titulo_cartao: Label
var _label_descricao_cartao: Label
var _barra_cartao: ProgressBar
var _ultimo_progresso_cartao: int = -1  ## -1 = sem missão mostrada
var _tween_cartao: Tween
## Dicas de controle (6C): textos ainda não dispensados, na ordem de DICAS_CONTROLES.
var _label_dicas: Label
var _dicas_pendentes: Array[String] = []
var _minimapa: Minimapa
var _anel_quebra: AnelQuebra
var _tela_carregando: ColorRect
var _versao_toque: int = -1
var _painel_progresso: HBoxContainer
var _faixa_insignias: FaixaInsignias
var _botao_tela_cheia: BotaoTelaCheia
var _topo_progresso: float = 0.0
var _margem_progresso: float = 16.0
var _posicao_progresso: Vector3 = -Vector3.ONE
var _placa_hotbar: PlacaHotbar
var _label_nome_item: Label
var _tween_nome_item: Tween
var _ultimo_hotbar: int = -1
var _icone_objetivo: TextureRect

@onready var _hotbar: HBoxContainer = $Control/HotbarContainer
@onready var _barra_vida: ProgressBar = $Control/BarraVida
@onready var _label_carregando: Label = $Control/LabelCarregando
@onready var _mira: Label = $Control/Mira


func _ready() -> void:
	for i in range(8):
		var botao := Button.new()
		botao.custom_minimum_size = TAMANHO_SLOT
		botao.focus_mode = Control.FOCUS_NONE
		botao.pressed.connect(_ao_clicar_slot.bind(i))
		_hotbar.add_child(botao)
		_botoes.append(botao)
		_slots.append(SlotItem.decorar(botao))

		## O buraco do slot é desenhado na placa (_desenhar_placa); o estilo só
		## escurece de leve. Escolhido: moldura branca, brilho dourado e 3 px
		## "levantado" (expand_margin em cima).
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0, 0, 0, 0.12)
		normal.anti_aliasing = false
		var selecionado := StyleBoxFlat.new()
		selecionado.bg_color = Color(0.95, 0.78, 0.35, 0.22)
		selecionado.set_border_width_all(3)
		selecionado.border_color = Color.WHITE
		selecionado.anti_aliasing = false
		selecionado.expand_margin_top = 3
		selecionado.shadow_color = Color(0.95, 0.78, 0.35, 0.55)
		selecionado.shadow_size = 5
		var passando := normal.duplicate() as StyleBoxFlat
		passando.set_border_width_all(2)
		passando.border_color = COR_BORDA_PAINEL
		botao.add_theme_stylebox_override("normal", normal)
		botao.add_theme_stylebox_override("hover", passando)
		botao.add_theme_stylebox_override("pressed", selecionado)
		botao.add_theme_stylebox_override("hover_pressed", selecionado)
		_estilos_normal.append(normal)
		_estilos_selecionado.append(selecionado)
		_ultimo_selecionado.append(false)

	## A barra antiga fica na cena (6B e 6C não editam hud.tscn), só escondida.
	_barra_vida.visible = false
	_criar_placa_hotbar()
	_criar_vida_fome_energia()
	_criar_cartao_objetivo()
	_criar_toast()
	_criar_dicas()
	_criar_minimapa()
	_criar_painel_progresso()
	## Nome do alvo logo abaixo da mira "+", centrado como o aviso.
	_label_alvo = _criar_label(16)
	_label_alvo.set_anchors_preset(Control.PRESET_CENTER)
	_label_alvo.offset_left = 0
	_label_alvo.offset_right = 0
	_label_alvo.offset_top = 28
	_label_alvo.offset_bottom = 28
	_label_alvo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label_alvo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_alvo.visible = false
	_anel_quebra = AnelQuebra.new()
	$Control.add_child(_anel_quebra)
	_anel_quebra.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_criar_tela_carregando()
	add_to_group("hud")
	_arrumar_largura()
	get_viewport().size_changed.connect(_arrumar_largura)
	EventBus.item_collected.connect(_ao_coletar_item)
	EventBus.quest_completed.connect(_ao_concluir_missao)
	EventBus.aviso.connect(_mostrar_aviso.bind(false))


func _criar_label(tamanho: int, pai: Node = null) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", tamanho)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var destino: Node = pai if pai != null else $Control
	destino.add_child(label)
	return label


func _estilo_painel() -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_PAINEL
	estilo.set_corner_radius_all(12)
	estilo.set_border_width_all(2)
	estilo.border_color = COR_BORDA_PAINEL
	estilo.content_margin_left = 14
	estilo.content_margin_right = 14
	estilo.content_margin_top = 8
	estilo.content_margin_bottom = 8
	return estilo


func _criar_painel(estilo_pai: Control.LayoutPreset) -> PanelContainer:
	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override("panel", _estilo_painel())
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Control.add_child(painel)
	painel.set_anchors_preset(estilo_pai)
	return painel


## --- Vida, fome e energia (6C) -------------------------------------------


static func _textura_pixel_art(
	mascara: PackedStringArray, cor_esquerda: Color, cor_direita: Color, cor_contorno: Color
) -> ImageTexture:
	## Pinta a máscara 16 x 16: metade esquerda e direita podem ter cores
	## diferentes (meio coração). Cabinho e folha da maçã têm cores fixas.
	var img := Image.create(LADO_ICONE, LADO_ICONE, false, Image.FORMAT_RGBA8)
	for y: int in range(LADO_ICONE):
		for x: int in range(LADO_ICONE):
			var preenchimento: Color = cor_esquerda if x < LADO_ICONE / 2 else cor_direita
			var cor := Color.TRANSPARENT
			match mascara[y][x]:
				"#":
					cor = cor_contorno
				"o":
					cor = preenchimento
				"b":
					cor = preenchimento.lightened(0.35)
				"c":
					cor = Color("5a3a20")
				"f":
					cor = Color("4caf50")
			img.set_pixel(x, y, cor)
	return ImageTexture.create_from_image(img)


func _criar_fileira_de_icones(nome: String, esquerda: float, direita: float) -> Array[TextureRect]:
	## 10 ícones 24 x 24 numa HBoxContainer ancorada embaixo no centro, logo
	## acima da hotbar (que vai de -60 a -10). Filtro nearest mantém o pixel art.
	var caixa := HBoxContainer.new()
	caixa.name = nome
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_theme_constant_override("separation", 2)
	$Control.add_child(caixa)
	caixa.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	caixa.offset_left = esquerda
	caixa.offset_right = direita
	caixa.offset_top = -92
	caixa.offset_bottom = -68
	caixa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caixa.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var icones: Array[TextureRect] = []
	for i in range(QUANTIDADE_ICONES):
		var icone := TextureRect.new()
		icone.custom_minimum_size = TAMANHO_ICONE
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caixa.add_child(icone)
		icones.append(icone)
	return icones


func _criar_vida_fome_energia() -> void:
	_tex_cheio = _textura_pixel_art(MASCARA_CORACAO, COR_CORACAO, COR_CORACAO, COR_CORACAO_CONTORNO)
	_tex_meio = _textura_pixel_art(
		MASCARA_CORACAO, COR_CORACAO, COR_ICONE_VAZIO, COR_CORACAO_CONTORNO
	)
	_tex_vazio = _textura_pixel_art(
		MASCARA_CORACAO, COR_ICONE_VAZIO, COR_ICONE_VAZIO, COR_ICONE_VAZIO_CONTORNO
	)
	_tex_maca_cheia = _textura_pixel_art(MASCARA_MACA, COR_MACA, COR_MACA, COR_MACA_CONTORNO)
	_tex_maca_vazia = _textura_pixel_art(
		MASCARA_MACA, COR_ICONE_VAZIO, COR_ICONE_VAZIO, COR_ICONE_VAZIO_CONTORNO
	)
	## 10 x 24 + 9 x 2 = 258 px por fileira; corações à esquerda, fome à direita.
	_coracoes = _criar_fileira_de_icones("Coracoes", -266, -8)
	_macas = _criar_fileira_de_icones("Fome", 8, 266)

	## Barra fina de energia acima das fileiras; só aparece ao gastar energia.
	_barra_energia = ProgressBar.new()
	_barra_energia.name = "Energia"
	_barra_energia.show_percentage = false
	_barra_energia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.5)
	fundo.set_corner_radius_all(3)
	var preenchimento := StyleBoxFlat.new()
	preenchimento.bg_color = COR_BORDA_PAINEL
	preenchimento.set_corner_radius_all(3)
	_barra_energia.add_theme_stylebox_override("background", fundo)
	_barra_energia.add_theme_stylebox_override("fill", preenchimento)
	$Control.add_child(_barra_energia)
	_criar_barra_de_poder()
	_criar_label_moedas()
	_barra_energia.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_barra_energia.offset_left = -100
	_barra_energia.offset_right = 100
	_barra_energia.offset_top = -102
	_barra_energia.offset_bottom = -96
	_barra_energia.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_barra_energia.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_barra_energia.visible = false


## Moedas da Aventura (ADR-041), na mesma linha dos corações e da fome.
func _criar_label_moedas() -> void:
	_label_moedas = _criar_label(18)
	_label_moedas.name = "Moedas"
	## Plaquinha escura com a moeda de pixel à esquerda do valor.
	var placa := PlacaHotbar.caixa(Color(0.08, 0.1, 0.16, 0.78), Color("9a6a1c"), [26, 1, 8, 2])
	_label_moedas.add_theme_stylebox_override("normal", placa)
	_label_moedas.add_theme_color_override("font_color", EstiloMurilo.COR_MOEDA)
	_label_moedas.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var moeda := EstiloMurilo.imagem(EstiloMurilo.icone("moeda"), 18.0, "IconeMoeda")
	_label_moedas.add_child(moeda)
	moeda.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	moeda.offset_left = 5
	moeda.offset_right = 23
	moeda.offset_top = -9
	moeda.offset_bottom = 9
	_label_moedas.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_label_moedas.offset_left = 276
	_label_moedas.offset_right = 420
	_label_moedas.offset_top = -94
	_label_moedas.offset_bottom = -68
	_label_moedas.grow_vertical = Control.GROW_DIRECTION_BEGIN


static func altura_base(largura: float) -> float:
	return ALTURA_BASE_ESTREITA if largura < LARGURA_ESTREITA else ALTURA_BASE


## Celular e tablet (ADR-050). Com toque, o HUD de baixo se centraliza no que
## sobra ao lado dos botões (TouchControls.medidas) e as moedas sobem para o
## lado da barra de energia, saindo da direita. Em faixa estreita corações e
## fome lado a lado (532 px) não cabem: a fome sobe para cima dos corações. O
## cartão de objetivo quebra linha para não ficar embaixo do minimapa.
func _arrumar_largura() -> void:
	_versao_toque = ControlesToque.versao
	var tela := get_viewport().get_visible_rect().size
	if _toque():
		_arrumar_toque(tela)
		return
	var estreita := tela.x < LARGURA_ESTREITA
	var dx := 0.0
	var coracoes: Control = _coracoes[0].get_parent()
	var fome: Control = _macas[0].get_parent()
	var subida := 28.0 if estreita else 0.0
	## Slots encolhem só quando os 8 de 44 px não cabem (celular de 375 px).
	## 8 slots + 7 separações de 6 px, com 8 px de folga de cada lado.
	var slot := minf(TAMANHO_SLOT.x, floorf((tela.x - 16.0 - 42.0) / 8.0))
	for botao: Button in _botoes:
		botao.custom_minimum_size = Vector2(slot, slot)
	var meia := 200.0 if slot >= TAMANHO_SLOT.x else 4.0 * slot + 21.0
	_hotbar.offset_left = dx - meia
	_hotbar.offset_right = dx + meia
	coracoes.offset_left = dx + (-129.0 if estreita else -266.0)
	coracoes.offset_right = dx + (129.0 if estreita else -8.0)
	fome.offset_left = dx + (-129.0 if estreita else 8.0)
	fome.offset_right = dx + (129.0 if estreita else 266.0)
	fome.offset_top = -92.0 - subida
	fome.offset_bottom = -68.0 - subida
	_barra_energia.offset_left = dx - 100.0
	_barra_energia.offset_right = dx + 100.0
	_barra_energia.offset_top = -102.0 - subida
	_barra_energia.offset_bottom = -96.0 - subida
	_barra_poder.offset_left = dx - 60.0
	_barra_poder.offset_right = dx + 60.0
	_barra_poder.offset_top = -111.0 - subida
	_barra_poder.offset_bottom = -107.0 - subida
	if estreita:
		_posicionar_moedas(dx, Rect2(0.0, -166.0, 129.0, 26.0), HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		_posicionar_moedas(dx, Rect2(272.0, -94.0, 144.0, 26.0), HORIZONTAL_ALIGNMENT_LEFT)
	var texto := 0.0
	if tela.x < LARGURA_ESTREITA:
		texto = tela.x - 2.0 * Minimapa.MARGEM - Minimapa.TAMANHO_PEQUENO - 8.0 - 28.0
	_label_descricao_cartao.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART if texto > 0.0 else TextServer.AUTOWRAP_OFF
	)
	_label_descricao_cartao.custom_minimum_size.x = texto
	_barra_cartao.custom_minimum_size.x = texto if texto > 0.0 else 220.0
	_arrumar_progresso(
		Minimapa.MARGEM + Minimapa.TAMANHO_PEQUENO + 8.0,
		Minimapa.MARGEM,
		tela.x < LARGURA_FAIXA_COMPLETA,
		BotaoTelaCheia.LADO_COMPACTO
	)


## Layout do toque (ADR-051): as mesmas contas dos TouchControls, então nada se
## cobre. Ícones menores numa faixa fina, minimapa compacto e objetivo estreito.
func _arrumar_toque(tela: Vector2) -> void:
	var r := LayoutToque.calcular(tela, ControlesToque.tamanho, ControlesToque.mao_esquerda)
	var slot: float = r["slot"]
	var icone: float = r["icone"]
	for botao: Button in _botoes:
		botao.custom_minimum_size = Vector2(slot, slot)
	_hotbar.add_theme_constant_override("separation", int(LayoutToque.SEPARACAO_SLOT))
	_colocar(_hotbar, r["hotbar"])
	var faixa: Rect2 = r["faixa"]
	var largura_fileira := (faixa.size.x - 12.0) / 2.0
	var fileiras: Array[Control] = [_coracoes[0].get_parent(), _macas[0].get_parent()]
	for i in range(2):
		fileiras[i].add_theme_constant_override("separation", int(LayoutToque.SEPARACAO_ICONE))
		for icone_no: Control in fileiras[i].get_children():
			icone_no.custom_minimum_size = Vector2(icone, icone)
		var x := faixa.position.x + i * (largura_fileira + 12.0)
		_colocar(fileiras[i], Rect2(x, faixa.position.y, largura_fileira, icone))
	var barras: Rect2 = r["barras"]
	_colocar(_barra_poder, Rect2(barras.position, Vector2(barras.size.x, 4.0)))
	_colocar(_barra_energia, Rect2(barras.position + Vector2(0, 8), Vector2(barras.size.x, 6.0)))
	_label_moedas.add_theme_font_size_override("font_size", 14)
	_label_moedas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_colocar(_label_moedas, r["moedas"])
	var mapa: Rect2 = r["minimapa"]
	_minimapa.configurar(mapa.size.x, r["minimapa_grande"], r["margem"])
	var objetivo: Rect2 = r["objetivo"]
	_cartao_objetivo.position = objetivo.position
	_label_titulo_cartao.add_theme_font_size_override("font_size", 16)
	_label_descricao_cartao.add_theme_font_size_override("font_size", 13)
	_label_descricao_cartao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_descricao_cartao.custom_minimum_size.x = objetivo.size.x - 28.0
	_label_titulo_cartao.clip_text = true
	_label_titulo_cartao.custom_minimum_size.x = objetivo.size.x - 28.0 - 26.0  ## ícone
	_barra_cartao.custom_minimum_size.x = objetivo.size.x - 28.0
	_cartao_objetivo.reset_size()
	var moedas: Rect2 = r["moedas"]
	_arrumar_progresso(
		moedas.end.y + 8.0, r["margem"], tela.x < LARGURA_FAIXA_COMPLETA, r["secundario"]
	)


func _colocar(no: Control, ret: Rect2) -> void:
	no.set_anchors_preset(Control.PRESET_TOP_LEFT)
	no.grow_horizontal = Control.GROW_DIRECTION_END
	no.grow_vertical = Control.GROW_DIRECTION_END
	no.offset_left = ret.position.x
	no.offset_top = ret.position.y
	no.offset_right = ret.end.x
	no.offset_bottom = ret.end.y


## Retângulo em offsets a partir do centro de baixo da tela.
func _posicionar_moedas(dx: float, r: Rect2, alinhamento: HorizontalAlignment) -> void:
	_label_moedas.offset_left = dx + r.position.x
	_label_moedas.offset_right = dx + r.end.x
	_label_moedas.offset_top = r.position.y
	_label_moedas.offset_bottom = r.end.y
	_label_moedas.horizontal_alignment = alinhamento
	_abracar_moedas()


## Alinhada à esquerda, a plaquinha abraça o valor (senão passava da borda em 812 px).
func _abracar_moedas() -> void:
	if _label_moedas.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT:
		_label_moedas.offset_right = _label_moedas.offset_left + _label_moedas.get_minimum_size().x


static func texto_moedas() -> String:
	if ModoCriativo.ativo():
		return "Criativo"
	return "%d moedas" % GameState.moedas


func _atualizar_vida_fome_energia() -> void:
	if _label_moedas.text != texto_moedas():
		_label_moedas.text = texto_moedas()
		_abracar_moedas()
	## Cada ícone vale 2 pontos: vida 13 = 6 cheios, 1 meio e 3 vazios.
	var cheios: int = GameState.vida_atual / 2
	var tem_meio: bool = GameState.vida_atual % 2 == 1
	for i in range(QUANTIDADE_ICONES):
		var textura: ImageTexture = _tex_vazio
		if i < cheios:
			textura = _tex_cheio
		elif i == cheios and tem_meio:
			textura = _tex_meio
		_coracoes[i].texture = textura
	var macas_cheias: int = GameState.fome_atual / 2
	for i in range(QUANTIDADE_ICONES):
		_macas[i].texture = _tex_maca_cheia if i < macas_cheias else _tex_maca_vazia
	_barra_energia.visible = GameState.energia_atual < GameState.energia_maxima
	_barra_energia.max_value = GameState.energia_maxima
	_barra_energia.value = GameState.energia_atual


## --- Cartão de objetivo (6C) ----------------------------------------------


func _criar_cartao_objetivo() -> void:
	_cartao_objetivo = _criar_painel(Control.PRESET_TOP_LEFT)
	_cartao_objetivo.name = "CartaoObjetivo"
	_cartao_objetivo.add_theme_stylebox_override(
		"panel", PlacaHotbar.caixa(COR_PAINEL, COR_BORDA_PAINEL, [14, 8, 14, 10])
	)
	_cartao_objetivo.position = Vector2(16, 14)
	var coluna := VBoxContainer.new()
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 4)
	_cartao_objetivo.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.add_theme_constant_override("separation", 6)
	coluna.add_child(topo)
	_icone_objetivo = EstiloMurilo.imagem(EstiloMurilo.icone("insignia"), 20.0, "IconeObjetivo")
	topo.add_child(_icone_objetivo)
	_label_titulo_cartao = _criar_label(18, topo)
	_label_titulo_cartao.add_theme_color_override("font_color", COR_BORDA_PAINEL)
	_label_titulo_cartao.add_theme_font_override(
		"font", ThemeDB.get_project_theme().get_font("font", "Titulo")
	)
	_label_descricao_cartao = _criar_label(14, coluna)
	_barra_cartao = ProgressBar.new()
	_barra_cartao.custom_minimum_size = Vector2(220, 10)
	_barra_cartao.show_percentage = false
	_barra_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	EstiloMurilo.pintar_barra(_barra_cartao, EstiloMurilo.COR_VIDA_ALTA)
	coluna.add_child(_barra_cartao)


func _atualizar_cartao_objetivo() -> void:
	## Reaproveita texto_objetivo(): "Objetivo: descrição (n/m)" ou a dica da
	## Lina sem missão; vazio quando não há nada a mostrar.
	var quest := GameState.quest_atual()
	var texto := texto_objetivo(_toque()).trim_prefix("Objetivo: ")
	_cartao_objetivo.visible = texto != ""
	_label_titulo_cartao.text = quest.nome if quest != null else "Objetivo"
	_label_descricao_cartao.text = texto
	_barra_cartao.visible = quest != null and not objetivo_recolhido
	_label_descricao_cartao.visible = not objetivo_recolhido
	if objetivo_recolhido and quest != null:
		var feito_titulo: int = mini(GameState.progresso_quest_atual, quest.quantidade_alvo)
		_label_titulo_cartao.text = "%s (%d/%d)" % [quest.nome, feito_titulo, quest.quantidade_alvo]
	var feito := -1
	if quest != null:
		feito = mini(GameState.progresso_quest_atual, quest.quantidade_alvo)
		_barra_cartao.max_value = quest.quantidade_alvo
		_barra_cartao.value = feito
	if feito >= 0 and _ultimo_progresso_cartao >= 0 and feito != _ultimo_progresso_cartao:
		_pulsar_cartao()
	_ultimo_progresso_cartao = feito


func _pulsar_cartao() -> void:
	## Escala 1,0 -> 1,06 -> 1,0 em 0,4 s a partir do centro do cartão.
	if _tween_cartao != null and _tween_cartao.is_valid():
		_tween_cartao.kill()
	_cartao_objetivo.pivot_offset = _cartao_objetivo.size / 2.0
	_tween_cartao = create_tween()
	_tween_cartao.tween_property(_cartao_objetivo, "scale", Vector2(1.06, 1.06), 0.2)
	_tween_cartao.tween_property(_cartao_objetivo, "scale", Vector2.ONE, 0.2)


## --- Toast e dicas (6C) ----------------------------------------------------


func _criar_toast() -> void:
	## Painel centrado no topo que cresce para os dois lados a partir do meio
	## da tela (offsets zerados; antes metade do texto saía pela borda esquerda).
	_painel_aviso = _criar_painel(Control.PRESET_CENTER_TOP)
	_painel_aviso.name = "Aviso"
	_painel_aviso.offset_left = 0
	_painel_aviso.offset_right = 0
	_painel_aviso.offset_top = AVISO_TOPO
	_painel_aviso.offset_bottom = AVISO_TOPO
	_painel_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_painel_aviso.visible = false
	_label_aviso = _criar_label(24, _painel_aviso)
	_label_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_aviso.visible = false


func _criar_minimapa() -> void:
	_minimapa = Minimapa.new()
	$Control.add_child(_minimapa)


## --- Insígnias e tela cheia (pedidos 4 e 6) -------------------------------


func _criar_painel_progresso() -> void:
	_painel_progresso = HBoxContainer.new()
	_painel_progresso.name = "PainelProgresso"
	_painel_progresso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel_progresso.add_theme_constant_override("separation", 8)
	$Control.add_child(_painel_progresso)
	_faixa_insignias = FaixaInsignias.new()
	_faixa_insignias.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_painel_progresso.add_child(_faixa_insignias)
	_botao_tela_cheia = BotaoTelaCheia.new(true)
	_botao_tela_cheia.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_painel_progresso.add_child(_botao_tela_cheia)


## Coluna da direita: `topo` logo abaixo do minimapa pequeno (teclado) ou das
## moedas (toque); com o minimapa grande ela desce junto (_posicionar_progresso).
func _arrumar_progresso(topo: float, margem: float, compacta: bool, lado_botao: float) -> void:
	_topo_progresso = topo
	_margem_progresso = margem
	_botao_tela_cheia.custom_minimum_size = Vector2(lado_botao, lado_botao)
	if _faixa_insignias.compacta != compacta:
		_faixa_insignias.definir_compacta(compacta)
	_posicao_progresso = -Vector3.ONE
	_posicionar_progresso()


func _posicionar_progresso() -> void:
	var topo := _topo_progresso
	if _minimapa.visible:
		topo = maxf(topo, _minimapa.offset_bottom + 8.0)
		## Pedido do agente H (Consolidação 2): a ficha do minimapa aparece
		## embaixo dele; a faixa desce junto enquanto ela está visível.
		if _minimapa.ficha.visible:
			topo = maxf(topo, _minimapa.offset_bottom + 4.0 + _minimapa.ficha.size.y + 8.0)
	var largura := _painel_progresso.get_combined_minimum_size().x
	var chave := Vector3(topo, _margem_progresso, largura)
	if chave == _posicao_progresso:
		return
	_posicao_progresso = chave
	_painel_progresso.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_painel_progresso.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_painel_progresso.offset_right = -_margem_progresso
	_painel_progresso.offset_left = -_margem_progresso - largura
	_painel_progresso.offset_top = topo
	_painel_progresso.offset_bottom = topo


func _atualizar_painel_progresso() -> void:
	_painel_progresso.visible = _mira.visible and not _tela_carregando.visible
	if _painel_progresso.visible:
		_posicionar_progresso()


## Cobre o mundo enquanto a área inicial é gerada (ADR-051): antes só um texto
## "Gerando mundo..." ficava por cima do terreno pela metade.
func _criar_tela_carregando() -> void:
	_tela_carregando = ColorRect.new()
	_tela_carregando.name = "TelaCarregando"
	_tela_carregando.color = Color(0.05, 0.07, 0.12)
	_tela_carregando.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Control.add_child(_tela_carregando)
	_tela_carregando.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela_carregando.visible = false
	$Control.move_child(_label_carregando, -1)
	_label_carregando.set_anchors_preset(Control.PRESET_CENTER)
	_label_carregando.offset_left = -150
	_label_carregando.offset_right = 150
	_label_carregando.offset_top = -15
	_label_carregando.offset_bottom = 15
	_label_carregando.add_theme_color_override("font_color", COR_BORDA_PAINEL)


## Clique do mouse num slot (PC): seleciona; clicar de novo no já selecionado
## usa o item (comida = comer). No toque quem seleciona é tocar().
func _ao_clicar_slot(indice: int) -> void:
	if _toque():
		return
	if GameState.hotbar_selecionado == indice:
		get_tree().call_group("player", "comer_item_selecionado")
	else:
		GameState.hotbar_selecionado = indice


func _toque() -> bool:
	return forcar_toque or DisplayServer.is_touchscreen_available()


## Toque de tela sobre peças do HUD (ADR-051), chamado pelos TouchControls: slot
## da hotbar seleciona, minimapa alterna o tamanho e o objetivo recolhe/abre.
## Devolve se o toque era de uma delas (aí não vira joystick nem câmera).
func tocar(posicao: Vector2) -> bool:
	if not visible:
		return false
	for i in range(_botoes.size()):
		if _botoes[i].is_visible_in_tree() and _botoes[i].get_global_rect().has_point(posicao):
			GameState.hotbar_selecionado = i
			return true
	if _minimapa.visible and _minimapa.get_global_rect().has_point(posicao):
		if not _minimapa.tocar(posicao):  ## perto de um marcador: mostra a ficha
			alternar_mapa()
		return true
	if (
		_botao_tela_cheia.is_visible_in_tree()
		and _botao_tela_cheia.get_global_rect().has_point(posicao)
	):
		_botao_tela_cheia.apertar()
		return true
	if _cartao_objetivo.visible and _cartao_objetivo.get_global_rect().has_point(posicao):
		objetivo_recolhido = not objetivo_recolhido
		_atualizar_cartao_objetivo()  ## esconde antes, senão o cartão não encolhe
		_cartao_objetivo.reset_size()
		return true
	return false


func alternar_mapa() -> void:
	_minimapa.alternar_tamanho()


func _criar_dicas() -> void:
	_dicas_pendentes.assign(DICAS_CONTROLES.keys())
	_label_dicas = _criar_label(16)
	_label_dicas.name = "Dicas"
	_label_dicas.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_label_dicas.offset_left = 16
	_label_dicas.offset_top = -16
	_label_dicas.offset_bottom = -16
	_label_dicas.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_label_dicas.visible = false


func _acao_nova(acao: String) -> bool:
	return acao in acoes_novas_teste or Input.is_action_just_pressed(acao)


func _atualizar_dicas() -> void:
	for texto: String in _dicas_pendentes.duplicate():
		for acao: String in DICAS_CONTROLES[texto]:
			if _acao_nova(acao):
				_dicas_pendentes.erase(texto)
				break
	var mostrar: bool = (
		GameState.current_state == GameState.State.PLAYING
		and GameState.tempo_de_jogo_seg < DURACAO_DICAS_SEG
		and not _dicas_pendentes.is_empty()
		## Dicas são de teclado; no toque os botões já dizem o que fazem.
		and not (forcar_toque or DisplayServer.is_touchscreen_available())
	)
	_label_dicas.visible = mostrar
	if mostrar:
		_label_dicas.text = "\n".join(PackedStringArray(_dicas_pendentes))


static func texto_objetivo(toque: bool = false) -> String:
	var quest := GameState.quest_atual()
	if quest != null:
		var feito: int = mini(GameState.progresso_quest_atual, quest.quantidade_alvo)
		return "Objetivo: %s (%d/%d)" % [quest.descricao, feito, quest.quantidade_alvo]
	if GameState.quests_concluidas.is_empty():
		if toque:
			return "Objetivo: fale com a Professora Lina (mire nela e toque em Falar)"
		return "Objetivo: fale com a Professora Lina (mire nela e aperte E)"
	return ""


func _ao_coletar_item(item_id: String, quantidade: int) -> void:
	if _aviso_importante and _tempo_aviso > 0.0:
		return
	var def := ItemRegistry.get_item(item_id)
	_mostrar_aviso("+%d %s" % [quantidade, def.nome if def != null else item_id], false)


func _ao_concluir_missao(quest_id: String) -> void:
	var quest := QuestRegistry.get_quest(quest_id)
	if quest == null:
		return
	var partes: Array[String] = ["Missão concluída: %s!" % quest.nome]
	for item_id: String in quest.recompensa_itens:
		var def := ItemRegistry.get_item(item_id)
		var nome: String = def.nome if def != null else item_id
		partes.append("+%d %s" % [int(quest.recompensa_itens[item_id]), nome])
	var presente := EscolhaInicial.presente_da_missao(quest)
	if presente != "":
		var especie := CreatureRegistry.get_creature(presente)
		var nome_especie: String = especie.nome if especie != null else presente
		partes.append("Novo Pokémon na equipe: %s!" % nome_especie)
	_mostrar_aviso("\n".join(PackedStringArray(partes)), true)


func _mostrar_aviso(texto: String, importante: bool) -> void:
	_label_aviso.text = texto
	_label_aviso.visible = true
	_painel_aviso.visible = true
	_painel_aviso.modulate.a = 1.0
	_aviso_importante = importante
	_tempo_aviso = DURACAO_AVISO_IMPORTANTE_SEG if importante else DURACAO_AVISO_SEG


func _process(delta: float) -> void:
	visible = GameState.current_state != GameState.State.CHARACTER_CREATION
	if not visible:
		return
	if ControlesToque.versao != _versao_toque:
		_arrumar_largura()
	_atualizar_label_carregando()
	## A mira só faz sentido jogando; pausado ela ficava por cima dos menus.
	_mira.visible = GameState.current_state == GameState.State.PLAYING
	_atualizar_label_alvo()
	_anel_quebra.visible = _mira.visible
	_atualizar_painel_progresso()
	if _mira.visible and is_instance_valid(_jogador):
		_anel_quebra.definir(_jogador.fracao_quebra())
	_atualizar_barra_de_poder()
	_atualizar_cartao_objetivo()
	_atualizar_dicas()
	## D-006: F fora do Criativo explica o que falta (o F continua sem voar lá).
	if _mira.visible and not ModoCriativo.ativo() and _acao_nova("voar"):
		_mostrar_aviso(ControlesTexto.aviso_voo(GameState.insignias_conquistadas.size()), true)
	## O aviso só conta tempo jogando: concluído dentro da batalha ou do
	## inventário, ele espera a tela fechar pra ser lido (senão expirava coberto).
	if _tempo_aviso > 0.0 and GameState.current_state == GameState.State.PLAYING:
		_tempo_aviso -= delta
		_label_aviso.visible = _tempo_aviso > 0.0
		_painel_aviso.visible = _label_aviso.visible
		_painel_aviso.modulate.a = clampf(_tempo_aviso / FADE_AVISO_SEG, 0.0, 1.0)
		if _painel_aviso.visible:
			PosicaoAviso.aplicar(_painel_aviso, _faixa_insignias, AVISO_TOPO)
	for i in range(8):
		_atualizar_slot(i)
	_atualizar_vida_fome_energia()
	_atualizar_placa_hotbar()
	if GameState.hotbar_selecionado != _ultimo_hotbar:
		if _ultimo_hotbar >= 0:
			_mostrar_nome_item()
		_ultimo_hotbar = GameState.hotbar_selecionado


func _atualizar_label_alvo() -> void:
	## Nome do que está sob a mira com a dica de tecla (Ciclo 5, 5E), lido do
	## jogador (grupo "player"), que o atualiza junto com o raio da mira. Só
	## aparece com a mira: fora de PLAYING ficaria por cima dos menus.
	if not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group("player") as Player
	var texto := ""
	## No toque o botão de ação já diz o que fazer: sem dica de tecla, e as
	## ajudas podem ser desligadas nos Controles de toque (ADR-051).
	var toque := _toque()
	if _mira.visible and _jogador != null and _jogador.alvo_mirado != "":
		if toque and not ControlesToque.ajudas:
			_label_alvo.visible = false
			return
		var dica: String = "" if toque else DICA_POR_TIPO.get(_jogador.alvo_tipo, "")
		if dica != "" and _jogador.alvo_tipo == "bloco":
			dica = DICA_USAR_BLOCO.get(_jogador.acao_contextual(), dica)
		## Animal não luta: E só mostra o nome (I-003b).
		if dica != "" and _jogador.alvo_tipo == "criatura" and _jogador.acao_contextual() == "ver":
			dica = "E ver"
		texto = _jogador.alvo_mirado if dica == "" else "%s  %s" % [_jogador.alvo_mirado, dica]
	_label_alvo.text = texto
	_label_alvo.visible = texto != ""


func _atualizar_label_carregando() -> void:
	## Aviso só enquanto a área em volta do jogador carrega (o personagem fica
	## parado até area_inicial_pronta); o resto do mundo carrega em segundo
	## plano sem aviso (ADR-026).
	if _chunk_manager == null:
		_chunk_manager = get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	_label_carregando.visible = _chunk_manager != null and not _chunk_manager.area_pronta
	_tela_carregando.visible = _label_carregando.visible


func _atualizar_slot(indice: int) -> void:
	var botao: Button = _botoes[indice]
	var selecionado: bool = indice == GameState.hotbar_selecionado

	_slots[indice].mostrar(
		GameState.inventario_hotbar.get_item_id(indice),
		GameState.inventario_hotbar.get_quantidade(indice),
		GameState.inventario_hotbar.fracao_durabilidade(indice)
	)

	if selecionado != _ultimo_selecionado[indice]:
		var estilo: StyleBoxFlat = (
			_estilos_selecionado[indice] if selecionado else _estilos_normal[indice]
		)
		botao.add_theme_stylebox_override("normal", estilo)
		_ultimo_selecionado[indice] = selecionado


func _criar_barra_de_poder() -> void:
	## Barra discreta acima da energia: só aparece quando os poderes gastaram ou
	## gastam carga (vazia, o poder desliga e só volta depois de recarregar).
	_barra_poder = ProgressBar.new()
	_barra_poder.name = "Poder"
	_barra_poder.show_percentage = false
	_barra_poder.min_value = 0.0
	_barra_poder.max_value = 1.0
	_barra_poder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.35)
	var preenchimento := StyleBoxFlat.new()
	preenchimento.bg_color = Color(0.45, 0.85, 1.0, 0.9)
	_barra_poder.add_theme_stylebox_override("background", fundo)
	_barra_poder.add_theme_stylebox_override("fill", preenchimento)
	$Control.add_child(_barra_poder)
	_barra_poder.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_barra_poder.offset_left = -60
	_barra_poder.offset_right = 60
	_barra_poder.offset_top = -111
	_barra_poder.offset_bottom = -107
	_barra_poder.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_barra_poder.visible = false


func _atualizar_barra_de_poder() -> void:
	if not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group("player") as Player
	if _jogador == null:
		_barra_poder.visible = false
		return
	var poderes: Poderes = _jogador.poderes
	_barra_poder.value = poderes.carga
	_barra_poder.visible = poderes.ativo() or poderes.carga < Poderes.CARGA_MAXIMA


## --- Acabamento (UI-DETALHE) ------------------------------------------------


## Placa de pedra atrás da barra de itens (PlacaHotbar) e o nome do item.
func _criar_placa_hotbar() -> void:
	_placa_hotbar = PlacaHotbar.new()
	_placa_hotbar.name = "PlacaHotbar"
	_placa_hotbar.botoes = _botoes
	$Control.add_child(_placa_hotbar)
	$Control.move_child(_placa_hotbar, _hotbar.get_index())
	_label_nome_item = _criar_label(18)
	_label_nome_item.name = "NomeItem"
	_label_nome_item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_nome_item.add_theme_color_override("font_color", Color("fff4d6"))
	_label_nome_item.add_theme_font_override(
		"font", ThemeDB.get_project_theme().get_font("font", "Titulo")
	)
	_label_nome_item.visible = false


func _atualizar_placa_hotbar() -> void:
	_placa_hotbar.acompanhar(_hotbar, $Control as Control, _toque())


## Nome do item escolhido logo acima dos corações/fome; some sozinho.
func _mostrar_nome_item() -> void:
	var item_id := GameState.inventario_hotbar.get_item_id(GameState.hotbar_selecionado)
	var def := ItemRegistry.get_item(item_id) if item_id != "" else null
	if _tween_nome_item != null and _tween_nome_item.is_valid():
		_tween_nome_item.kill()
	_label_nome_item.visible = def != null
	if def == null:
		return
	var topo := minf(
		(_coracoes[0].get_parent() as Control).get_global_rect().position.y,
		(_macas[0].get_parent() as Control).get_global_rect().position.y
	)
	_tween_nome_item = PlacaHotbar.mostrar_nome(
		_label_nome_item, def.nome, _hotbar.get_global_rect().get_center().x, topo - 30.0
	)
