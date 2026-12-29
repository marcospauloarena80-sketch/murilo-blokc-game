class_name TelaInicial
extends CanvasLayer
## Escolha do Pokémon inicial (consolidação 08/nov). Abre sozinha uma vez,
## quando o jogo novo chega em PLAYING (depois do criador de personagem) e
## EscolhaInicial.precisa_escolher(). Três cartões com o modelo 3D girando
## (VisorPokemon), nome, tipos e categoria; tocar num cartão mostra a
## descrição e o Pokémon se apresenta (animação "feliz"); "Escolher" pede
## confirmação. Confirmado: EscolhaInicial.escolher, grava o save e fecha.
## Entra na pilha de telas como "inicial" (pausa o jogo por baixo).
## UI-DETALHE (08/nov): placa de madeira no topo, cartões grandes na cor do
## tipo (luz radial, plataforma sob o Pokémon, número da Pokédex, nome grande,
## tipos em selos, categoria), escolhido com moldura dourada que pulsa e os
## outros esmaecidos, descrição num cartão e "Escolher" em verde com peso.

signal escolhido(especie_id: String)

const ID_TELA: String = "inicial"
const LADO_VISOR: float = 150.0
const LADO_VISOR_BAIXO: float = 96.0  ## tela baixa (celular deitado)

var aberta: bool = false
var selecionado: String = ""
var visores: Dictionary = {}  ## especie_id -> VisorPokemon
var cartoes: Dictionary = {}  ## especie_id -> Button

var _titulo: Label
var _descricao: Label
var _botao_escolher: Button
var _confirmacao: VBoxContainer
var _texto_confirmacao: Label
var _linha: BoxContainer
var _ja_conferiu: bool = false
var _placa: PanelContainer
var _subtitulo: Label
var _painel: PanelContainer
var _pulso: Tween


func _ready() -> void:
	layer = 12
	visible = false
	_montar()
	get_viewport().size_changed.connect(_ajustar_layout)


## Abre uma vez, quando o mundo já está jogável; depois só por abrir().
func _process(_delta: float) -> void:
	if aberta or _ja_conferiu or GameState.current_state != GameState.State.PLAYING:
		return
	var cm := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	if cm != null and not cm.area_pronta:
		return
	_ja_conferiu = true
	if EscolhaInicial.precisa_escolher():
		abrir()


func abrir() -> void:
	if aberta or not EscolhaInicial.precisa_escolher():
		return
	aberta = true
	visible = true
	selecionado = ""
	for id: String in visores:
		(visores[id] as VisorPokemon).mostrar(CreatureRegistry.get_creature(id))
	_atualizar()
	_ajustar_layout()
	GameState.abrir_tela(ID_TELA)
	EstiloMurilo.entrar(_painel)


func fechar() -> void:
	if not aberta:
		return
	aberta = false
	visible = false
	for id: String in visores:
		(visores[id] as VisorPokemon).mostrar(null)
	GameState.fechar_tela(ID_TELA)


func selecionar(especie_id: String) -> void:
	if not EscolhaInicial.OPCOES.has(especie_id):
		return
	selecionado = especie_id
	_confirmacao.visible = false
	(visores[especie_id] as VisorPokemon).animar("feliz")
	_atualizar()


func pedir_confirmacao() -> void:
	if selecionado == "":
		return
	var def := CreatureRegistry.get_creature(selecionado)
	_texto_confirmacao.text = ("Levar %s com você? Essa escolha não pode ser desfeita." % def.nome)
	_confirmacao.visible = true
	_botao_escolher.visible = false


func cancelar_confirmacao() -> void:
	_confirmacao.visible = false
	_atualizar()


func confirmar() -> void:
	var especie := selecionado
	if not EscolhaInicial.escolher(especie):
		fechar()
		return
	var cena := get_tree().current_scene if is_inside_tree() else null
	if cena != null and cena.has_method("salvar_jogo"):
		cena.call("salvar_jogo")
	var nome := CreatureRegistry.get_creature(especie).nome
	fechar()
	EventBus.aviso.emit("%s agora é seu parceiro! Ele vai te seguir pela aventura." % nome)
	escolhido.emit(especie)


static func texto_tipos(def: CreatureDef) -> String:
	var nomes: PackedStringArray = []
	for tipo: String in def.tipos:
		nomes.append(TabelaTipos.nome(tipo))
	return " / ".join(nomes)


func _atualizar() -> void:
	for id: String in cartoes:
		var cartao := cartoes[id] as Button
		cartao.button_pressed = id == selecionado
		## Com um escolhido, os outros esmaecem (o olho vai direto pro escolhido).
		cartao.modulate = Color.WHITE if selecionado in ["", id] else Color(0.72, 0.72, 0.78)
	_pulsar_escolhido()
	if selecionado == "":
		_descricao.text = "Toque num Pokémon para conhecê-lo."
		_botao_escolher.visible = false
		return
	var def := CreatureRegistry.get_creature(selecionado)
	_descricao.text = (
		"%s — Pokémon %s (%s)\n%s" % [def.nome, def.categoria, texto_tipos(def), def.descricao]
	)
	_botao_escolher.text = "Escolher %s" % def.nome
	_botao_escolher.visible = not _confirmacao.visible


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.name = "Fundo"
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	EstiloMurilo.desfocar_fundo(fundo, 0.6)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 12)
	fundo.add_child(margem)
	_painel = PanelContainer.new()
	_painel.name = "Painel"
	margem.add_child(_painel)
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_painel.add_child(rolagem)
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 8)
	rolagem.add_child(vbox)
	_placa = EstiloMurilo.cabecalho("Escolha seu primeiro Pokémon", "bola", "Placa")
	## Largura cheia: encolhida, o título com quebra de linha virava uma letra por linha.
	vbox.add_child(_placa)
	_titulo = _placa.get_node("Linha/Texto") as Label
	_subtitulo = Label.new()
	_subtitulo.name = "Subtitulo"
	_subtitulo.text = "Ele vai te acompanhar por toda a jornada. Toque num cartão para conhecê-lo."
	_subtitulo.theme_type_variation = &"Legenda"
	_subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_subtitulo)
	_linha = HBoxContainer.new()
	_linha.alignment = BoxContainer.ALIGNMENT_CENTER
	_linha.add_theme_constant_override("separation", 12)
	vbox.add_child(_linha)
	for id: String in EscolhaInicial.OPCOES:
		_linha.add_child(_cartao(id))
	var caixa_descricao := PanelContainer.new()
	caixa_descricao.name = "CaixaDescricao"
	caixa_descricao.theme_type_variation = &"Cartao"
	caixa_descricao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(caixa_descricao)
	_descricao = Label.new()
	_descricao.name = "Descricao"
	_descricao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao.custom_minimum_size = Vector2(240, 0)
	caixa_descricao.add_child(_descricao)
	_botao_escolher = Button.new()
	_botao_escolher.name = "Escolher"
	_botao_escolher.theme_type_variation = &"BotaoPrimario"
	_botao_escolher.icon = EstiloMurilo.icone("bola")
	_botao_escolher.add_theme_font_size_override("font_size", 20)
	_botao_escolher.custom_minimum_size = Vector2(260, 48)
	_botao_escolher.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_botao_escolher.pressed.connect(pedir_confirmacao)
	vbox.add_child(_botao_escolher)
	_confirmacao = VBoxContainer.new()
	_confirmacao.name = "Confirmacao"
	_confirmacao.alignment = BoxContainer.ALIGNMENT_CENTER
	_confirmacao.visible = false
	vbox.add_child(_confirmacao)
	_texto_confirmacao = Label.new()
	_texto_confirmacao.theme_type_variation = &"Subtitulo"
	_texto_confirmacao.add_theme_font_size_override("font_size", 18)
	_texto_confirmacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto_confirmacao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_confirmacao.custom_minimum_size = Vector2(240, 0)
	_confirmacao.add_child(_texto_confirmacao)
	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 12)
	_confirmacao.add_child(botoes)
	var sim := Button.new()
	sim.name = "Sim"
	sim.text = "Sim!"
	sim.theme_type_variation = &"BotaoPrimario"
	sim.icon = EstiloMurilo.icone("bola")
	sim.custom_minimum_size = Vector2(130, 46)
	sim.pressed.connect(confirmar)
	botoes.add_child(sim)
	var voltar := Button.new()
	voltar.name = "Voltar"
	voltar.text = "Voltar"
	voltar.custom_minimum_size = Vector2(130, 46)
	voltar.pressed.connect(cancelar_confirmacao)
	botoes.add_child(voltar)


## Cartão = botão (o cartão inteiro responde ao toque). Dentro: o "palco"
## (luz radial na cor do tipo, plataforma e o Pokémon 3D girando, número da
## Pokédex no canto), o nome grande, os tipos em selos e a categoria.
func _cartao(id: String) -> Button:
	var def := CreatureRegistry.get_creature(id)
	var cor := TabelaTipos.cor(def.tipos[0])
	var cartao := Button.new()
	cartao.name = "Cartao_" + id
	cartao.toggle_mode = true
	cartao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cartao.pressed.connect(selecionar.bind(id))
	_estilizar_cartao(cartao, cor)
	var caixa := VBoxContainer.new()
	caixa.name = "Caixa"
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 2)
	cartao.add_child(caixa)
	var palco := Control.new()
	palco.name = "Palco"
	palco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	caixa.add_child(palco)
	palco.add_child(_luz(cor))
	palco.add_child(_plataforma(cor))
	var visor := VisorPokemon.new()
	visor.name = "Visor"
	## O cartão inteiro é o botão: o visor não rouba o toque (gira sozinho).
	visor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visor.set_anchors_preset(Control.PRESET_FULL_RECT)
	palco.add_child(visor)
	visores[id] = visor
	var numero := Label.new()
	numero.name = "Numero"
	numero.text = "Nº %03d" % def.numero_dex
	numero.theme_type_variation = &"Legenda"
	numero.add_theme_color_override("font_color", cor.lightened(0.55))
	numero.position = Vector2(2, 0)
	palco.add_child(numero)
	var nome := Label.new()
	nome.text = def.nome
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.name = "Nome"
	nome.theme_type_variation = &"Titulo"
	caixa.add_child(nome)
	caixa.add_child(EstiloMurilo.linha_tipos(def.tipos, "Tipos"))
	var categoria := Label.new()
	categoria.name = "Categoria"
	categoria.text = "Pokémon %s" % def.categoria
	categoria.theme_type_variation = &"Legenda"
	categoria.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(categoria)
	cartoes[id] = cartao
	return cartao


## Luz radial na cor do tipo atrás do Pokémon.
static func _luz(cor: Color) -> TextureRect:
	var gradiente := Gradient.new()
	gradiente.set_color(0, Color(cor.lightened(0.25), 0.85))
	gradiente.set_color(1, Color(cor, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradiente
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.55)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	var luz := TextureRect.new()
	luz.name = "Luz"
	luz.texture = tex
	luz.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	luz.set_anchors_preset(Control.PRESET_FULL_RECT)
	luz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return luz


## Plataforma oval clara sob os pés do Pokémon.
static func _plataforma(cor: Color) -> TextureRect:
	var gradiente := Gradient.new()
	gradiente.offsets = PackedFloat32Array([0.0, 0.7, 0.86, 1.0])
	gradiente.colors = PackedColorArray(
		[
			Color(cor.lightened(0.6), 0.9),
			Color(cor.lightened(0.2), 0.8),
			Color(0.05, 0.05, 0.08, 0.7),
			Color(0, 0, 0, 0)
		]
	)
	var tex := GradientTexture2D.new()
	tex.gradient = gradiente
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 16
	var base := TextureRect.new()
	base.name = "Plataforma"
	base.texture = tex
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base.anchor_left = 0.12
	base.anchor_right = 0.88
	base.anchor_top = 0.8
	base.anchor_bottom = 0.96
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return base


## Fundo na cor do tipo (escurecida), contorno escuro e sombra; o escolhido
## ganha moldura dourada e brilho dourado em volta.
static func _estilizar_cartao(cartao: Button, cor: Color) -> void:
	var estados := {
		"normal": [cor.darkened(0.62), Color("0b0d12"), 3, Color(0, 0, 0, 0.5), 4],
		"hover": [cor.darkened(0.5), EstiloMurilo.OURO, 3, Color(0, 0, 0, 0.5), 4],
		"pressed":
		[cor.darkened(0.42), EstiloMurilo.OURO_LUZ, 4, Color(EstiloMurilo.OURO, 0.55), 10],
		"hover_pressed":
		[cor.darkened(0.38), EstiloMurilo.OURO_LUZ, 4, Color(EstiloMurilo.OURO, 0.65), 12],
		"disabled": [Color(0.12, 0.13, 0.16), Color("0b0d12"), 3, Color(0, 0, 0, 0), 0],
	}
	for estado: String in estados:
		var v: Array = estados[estado]
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = v[0]
		caixa.border_color = v[1]
		caixa.set_border_width_all(int(v[2]))
		caixa.shadow_color = v[3]
		caixa.shadow_size = int(v[4])
		caixa.shadow_offset = Vector2(3, 4) if estado in ["normal", "hover"] else Vector2.ZERO
		caixa.set_corner_radius_all(4)
		caixa.set_content_margin_all(8)
		cartao.add_theme_stylebox_override(estado, caixa)
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.border_color = Color(EstiloMurilo.OURO_LUZ, 0.7)
	foco.set_border_width_all(2)
	foco.set_expand_margin_all(4)
	foco.set_corner_radius_all(6)
	cartao.add_theme_stylebox_override("focus", foco)


## Moldura do escolhido pulsa devagar (self_modulate não mexe nos filhos).
func _pulsar_escolhido() -> void:
	if _pulso != null:
		_pulso.kill()
		_pulso = null
	for id: String in cartoes:
		(cartoes[id] as Button).self_modulate = Color.WHITE
	if selecionado == "" or not is_inside_tree():
		return
	_pulso = EstiloMurilo.pulsar(cartoes[selecionado] as Button)


## Cartões lado a lado; a altura do visor encolhe em tela baixa (deitado).
func _ajustar_layout() -> void:
	if not is_inside_tree():
		return
	var tela := get_viewport().get_visible_rect().size
	var baixa := tela.y < 600.0
	var lado := LADO_VISOR if not baixa else LADO_VISOR_BAIXO
	## Margens da tela, do painel e entre os cartões: em pé (390 px) cabem os três.
	lado = minf(lado, (tela.x - 110.0) / 3.0)
	var estreito := tela.x < 560.0
	for id: String in visores:
		var visor := visores[id] as VisorPokemon
		var palco := visor.get_parent() as Control
		palco.custom_minimum_size = Vector2(lado, lado)
		var caixa := palco.get_parent() as Control
		var alto := lado + (96.0 if estreito else (78.0 if baixa else 96.0))
		(cartoes[id] as Button).custom_minimum_size = Vector2(lado + 16.0, alto)
		caixa.custom_minimum_size = Vector2(lado + 16.0, alto)
		(caixa.get_node("Nome") as Label).add_theme_font_size_override(
			"font_size", 16 if estreito else (20 if baixa else 24)
		)
		(caixa.get_node("Categoria") as Label).visible = not baixa or estreito
	_subtitulo.visible = not baixa
	_titulo.add_theme_font_size_override("font_size", 17 if estreito else (19 if baixa else 24))
	_botao_escolher.custom_minimum_size = Vector2(220, 40) if baixa else Vector2(260, 48)
