extends Control
## Menu principal: Novo Jogo / Continuar / Opções. Ver docs/02-ARQUITETURA.md §4.1 (F5).
## Ao fundo, a arte própria da tela inicial (ADR-048): logo, treinador, Eevee,
## cenário e um painel de madeira e pedra vazio, onde ficam os botões. Os cartões
## de dificuldade só existem na TelaDificuldade. Fora da proporção da arte,
## faixas escuras. Por baixo continua o mundo de verdade (Frente 6D): um
## ChunkManager pequeno dentro de um SubViewport gera só os 3x3 chunks do centro
## e a câmera orbita devagar.

## Órbita da câmera do cenário: ponto olhado, raio, altura e velocidade angular.
const CENTRO_CENARIO := Vector3(64, 34, 64)
const RAIO_ORBITA: float = 22.0
const ALTURA_ORBITA: float = 42.0
const VELOCIDADE_ORBITA_RAD_S: float = 0.08

const ARTE_INICIAL: Texture2D = preload("res://assets/ui/menu_inicial.jpg")
const TAMANHO_INICIAL := Vector2(1375, 768)
## Miolo do painel desenhado na arte, em pixels dela: os botões ficam aqui.
const AREA_BOTOES := Rect2(700, 252, 490, 350)
## A arte inicial não tem engrenagem nem "?": os ícones vêm da arte aprovada da
## escolha de dificuldade e ficam no canto superior direito.
const ICONES: Dictionary = {
	"opcoes": Rect2(1240, 10, 55, 56),
	"ajuda": Rect2(1304, 10, 55, 56),
}
## Botões na escala da arte (multiplicados pela altura dela na tela ÷ 768).
const ALTURA_BOTAO: float = 64.0
const ESPACO_BOTOES: float = 24.0
const LETRA_BOTAO: float = 26.0
## Celular ou tablet em pé (janela mais alta que larga): composição vertical com
## recortes da mesma arte (logo em cima, treinador e Eevee no meio, painel de
## madeira e pedra embaixo) sobre um fundo desfocado dela.
const FUNDO_RETRATO: Texture2D = preload("res://assets/ui/menu_inicial_fundo.jpg")
## Arte vertical do dono para janela em pé (ADR-050), 768×1376. Áreas em
## pixels dela: o painel de botões não pode cobrir o logo nem o treinador.
const ARTE_RETRATO: Texture2D = preload("res://assets/ui/menu_inicial_retrato.jpg")
const TAMANHO_RETRATO := Vector2(768, 1376)
const LOGO_NA_ARTE_RETRATO := Rect2(95, 25, 585, 185)
const TREINADOR_NA_ARTE_RETRATO := Rect2(0, 760, 285, 616)
## Moldura do painel na arte, em pixels dela, e o tamanho dos cantos de pedra.
const MOLDURA_PAINEL := Rect2(587, 177, 714, 491)
const CANTO_PAINEL: int = 75
const COR_BOTAO_PRINCIPAL := Color(0.24, 0.55, 0.18)
const COR_BOTAO := Color(0.40, 0.41, 0.44)
const AJUDA: String = (
	"Modo Aventura: percorra os 18 ginásios. O Médio libera quando você conclui "
	+ "toda a jornada no Fácil; o Difícil, quando conclui no Médio.\n"
	+ "Controles: WASD anda, Espaço pula, E conversa/usa, Q quebra, C coloca, "
	+ "I mochila, Esc pausa. Configurações: botão da engrenagem."
)

var _angulo_orbita: float = 0.0
## Painel de escolhas do menu (confirmação, Criativo, ajuda).
var _painel: CenterContainer
var _botao_criativo: Button
var _tela_dificuldade: TelaDificuldade
var _painel_inicial: Control
var _paisagem: Array[Control] = []
var _retrato: Control
var _painel_retrato: Control

@onready var _botao_novo_jogo: Button = $VBox/BotaoNovoJogo
@onready var _botao_continuar: Button = $VBox/BotaoContinuar
@onready var _botao_opcoes: Button = $VBox/BotaoOpcoes
@onready var _camera_cenario: Camera3D = $Cenario3D/SubViewport/Cenario/Camera3D
@onready var _opcoes: OptionsScreen = $OptionsScreen


func _ready() -> void:
	GameState.mudar_estado(GameState.State.MENU)
	## O ChunkManager do cenário não tem Player e, com veio_de_continuar ligado
	## (volta da pausa), ordenaria a fila pela posição salva; o menu é estado
	## limpo e a câmera olha pro centro do mundo. Continuar religa a flag.
	GameState.veio_de_continuar = false
	Opcoes.carregar()
	ControlesToque.carregar()
	Opcoes.aplicar()
	SaveManager.modo_criativo = false
	_botao_continuar.disabled = not SaveManager.existe_save_aventura()
	_botao_criativo = Button.new()
	_botao_criativo.name = "BotaoCriativo"
	_botao_criativo.text = "Modo Criativo"
	_botao_criativo.pressed.connect(_ao_criativo)
	$VBox.add_child(_botao_criativo)
	$VBox.move_child(_botao_criativo, _botao_opcoes.get_index())
	_botao_novo_jogo.pressed.connect(_ao_novo_jogo)
	_botao_continuar.pressed.connect(_ao_continuar)
	_botao_opcoes.pressed.connect(_opcoes.abrir)
	_posicionar_camera()
	DesbloqueioDificuldade.registrar_do_save(SaveManager.carregar_aventura())
	_montar_arte_inicial()


## Tela inicial com arte própria: o título já está nela, então os rótulos somem;
## os 4 botões ficam no painel desenhado; engrenagem e "?" no canto.
func _montar_arte_inicial() -> void:
	## Fora da proporção da arte (ultrawide), as faixas mostram a própria arte
	## desfocada em vez de preto.
	var faixas := TextureRect.new()
	faixas.name = "Faixas"
	faixas.texture = FUNDO_RETRATO
	faixas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	faixas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	faixas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	faixas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(faixas)
	move_child(faixas, $VBox.get_index())
	var moldura := TelaDificuldade.criar_moldura(self, ARTE_INICIAL)
	move_child(moldura.get_parent(), $VBox.get_index())
	_painel_inicial = Control.new()
	_painel_inicial.name = "PainelInicial"
	_painel_inicial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TelaDificuldade.posicionar(_painel_inicial, AREA_BOTOES, TAMANHO_INICIAL)
	moldura.add_child(_painel_inicial)
	for chave: String in ICONES:
		var icone := _icone(chave)
		TelaDificuldade.posicionar(icone, ICONES[chave], TAMANHO_INICIAL)
		moldura.add_child(icone)
	for chave: String in ICONES:
		moldura.add_child(
			TelaDificuldade.criar_area(chave, _acao_icone(chave), ICONES[chave], TAMANHO_INICIAL)
		)
	## A arte cobre a tela toda: o mundo 3D do fundo não aparece, então não
	## precisa ser desenhado nem gerar chunks (economiza GPU e CPU na Web).
	$Cenario3D.visible = false
	$Cenario3D/SubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_camera_cenario.get_parent().get_node("ChunkManager").process_mode = PROCESS_MODE_DISABLED
	_paisagem = [faixas, moldura.get_parent()]
	_montar_retrato()
	$VBox/Titulo.visible = false
	$VBox/Subtitulo.visible = false
	for botao: Button in [_botao_novo_jogo, _botao_continuar, _botao_criativo, _botao_opcoes]:
		_estilizar(botao, COR_BOTAO_PRINCIPAL if botao == _botao_novo_jogo else COR_BOTAO)
	if _botao_continuar.disabled:
		_botao_continuar.tooltip_text = "Nenhuma Aventura salva ainda. Comece em Novo Jogo."
	_painel_inicial.resized.connect(_alinhar_botoes, CONNECT_DEFERRED)
	resized.connect(_alinhar_botoes, CONNECT_DEFERRED)
	_alinhar_botoes.call_deferred()


func _icone(chave: String) -> TextureRect:
	var icone := TextureRect.new()
	icone.name = "Icone_" + chave
	var recorte := AtlasTexture.new()
	recorte.atlas = TelaDificuldade.ARTE
	recorte.region = TelaDificuldade.AREAS[chave]
	icone.texture = recorte
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_SCALE
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icone


func _acao_icone(chave: String) -> Callable:
	return _opcoes.abrir if chave == "opcoes" else mostrar_ajuda


## Composição vertical; os tamanhos saem de `_layout_retrato`.
func _montar_retrato() -> void:
	_retrato = Control.new()
	_retrato.name = "LayoutRetrato"
	_retrato.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_retrato)
	move_child(_retrato, $VBox.get_index())
	var fundo := TextureRect.new()
	fundo.name = "FundoRetrato"
	fundo.texture = FUNDO_RETRATO
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_retrato.add_child(fundo)
	var arte := TextureRect.new()
	arte.name = "ArteRetrato"
	arte.texture = ARTE_RETRATO
	arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arte.stretch_mode = TextureRect.STRETCH_SCALE
	_retrato.add_child(arte)
	var moldura := NinePatchRect.new()
	moldura.name = "MolduraRetrato"
	moldura.texture = ARTE_INICIAL
	moldura.region_rect = MOLDURA_PAINEL
	## O miolo da arte é cenário desfocado; esticado ficaria em faixas. No lugar,
	## madeira escura lisa.
	moldura.draw_center = false
	var miolo := ColorRect.new()
	miolo.name = "MioloRetrato"
	miolo.color = Color(0.17, 0.12, 0.08, 0.92)
	_retrato.add_child(miolo)
	for lado: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		moldura.set_patch_margin(lado, CANTO_PAINEL)
	_retrato.add_child(moldura)
	_painel_retrato = Control.new()
	_painel_retrato.name = "PainelRetrato"
	_retrato.add_child(_painel_retrato)
	for chave: String in ICONES:
		_retrato.add_child(_icone(chave))
		var area := TelaDificuldade.criar_area(chave, _acao_icone(chave), Rect2(0, 0, 1, 1))
		area.name = "AreaRetrato_" + chave
		_retrato.add_child(area)
	for no: Control in _retrato.get_children():
		no.mouse_filter = (
			Control.MOUSE_FILTER_STOP if no is Button else Control.MOUSE_FILTER_IGNORE
		)


## Posições da composição vertical para a janela atual. Devolve a altura dos
## botões, o espaço entre eles e a letra.
func _layout_retrato() -> Vector3:
	var largura := size.x
	var altura := size.y
	var margem := roundf(largura * 0.04)
	## A arte vertical ocupa a altura toda; em celular sobra nas laterais (corta
	## o céu e a mata das bordas), em tablet faltam laterais (fundo desfocado).
	var escala := altura / TAMANHO_RETRATO.y
	var origem := Vector2((largura - TAMANHO_RETRATO.x * escala) / 2.0, 0.0)
	var arte: Control = _retrato.get_node("ArteRetrato")
	arte.position = origem
	arte.size = TAMANHO_RETRATO * escala
	## Borda direita útil: a da tela ou, em tablet, a da própria arte.
	var direita := minf(largura, origem.x + TAMANHO_RETRATO.x * escala) - margem
	var lado_icone := clampf(largura * 0.11, 44.0, 64.0)
	## Engrenagem e "?" no canto de baixo à direita, sobre o caminho.
	for i in ICONES.size():
		var chave: String = ICONES.keys()[i]
		var pos := Vector2(
			direita - (ICONES.size() - i) * (lado_icone + 8.0) + 8.0, altura - margem - lado_icone
		)
		for nome: String in ["Icone_", "AreaRetrato_"]:
			var no: Control = _retrato.get_node(nome + chave)
			no.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			no.position = pos
			no.size = Vector2.ONE * lado_icone
	## Painel centralizado entre o logo e a cabeça do treinador: não cobre
	## nenhum dos dois. Os botões encolhem para caber nessa faixa.
	var k := clampf(largura / 1000.0, 0.35, 0.6)
	var canto := roundf(CANTO_PAINEL * k + 6.0)
	var folga := 6.0
	var topo_faixa := LOGO_NA_ARTE_RETRATO.end.y * escala + folga
	var base_faixa := TREINADOR_NA_ARTE_RETRATO.position.y * escala - folga
	var cabe := (base_faixa - topo_faixa - 2.0 * canto) / (4.0 + 3.0 * 0.2)
	var altura_botao := roundf(clampf(minf(altura * 0.062, cabe), 48.0, 72.0))
	var espaco := roundf(altura_botao * 0.2)
	var largura_visivel := direita - maxf(origem.x, 0.0) - margem
	var tamanho_painel := Vector2(
		minf(largura_visivel, 460.0), 4.0 * altura_botao + 3.0 * espaco + 2.0 * canto
	)
	var pos_painel := Vector2(
		roundf((largura - tamanho_painel.x) / 2.0),
		roundf(maxf(topo_faixa, (topo_faixa + base_faixa - tamanho_painel.y) / 2.0))
	)
	var moldura: NinePatchRect = _retrato.get_node("MolduraRetrato")
	moldura.position = pos_painel
	moldura.scale = Vector2.ONE * k
	moldura.size = tamanho_painel / k
	var miolo: Control = _retrato.get_node("MioloRetrato")
	miolo.position = pos_painel + Vector2.ONE * canto * 0.5
	miolo.size = tamanho_painel - Vector2.ONE * canto
	_painel_retrato.position = pos_painel + Vector2.ONE * canto
	_painel_retrato.size = tamanho_painel - Vector2.ONE * 2.0 * canto
	return Vector3(altura_botao, espaco, clampf(altura_botao * 0.4, 16.0, 30.0))


## Botão de bloco: cor sólida, borda escura, sombra; mais claro no foco do mouse.
func _estilizar(botao: Button, cor: Color) -> void:
	var estilos := {
		"normal": cor,
		"hover": cor.lightened(0.15),
		"pressed": cor.darkened(0.2),
		"focus": cor.lightened(0.15),
		"disabled": Color(0.22, 0.22, 0.24, 0.9),
	}
	for estado: String in estilos:
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = estilos[estado]
		caixa.set_border_width_all(3)
		caixa.border_color = Color(0.08, 0.07, 0.06)
		caixa.set_corner_radius_all(2)
		## Margem curta em cima e embaixo: em janela pequena a altura vem da arte.
		caixa.content_margin_top = 2
		caixa.content_margin_bottom = 2
		caixa.shadow_color = Color(0, 0, 0, 0.45)
		caixa.shadow_size = 2
		caixa.shadow_offset = Vector2(0, 4)
		botao.add_theme_stylebox_override(estado, caixa)
	botao.add_theme_color_override("font_color", Color.WHITE)
	botao.add_theme_color_override("font_hover_color", Color.WHITE)
	botao.add_theme_color_override("font_pressed_color", Color(0.9, 0.9, 0.9))
	botao.add_theme_color_override("font_disabled_color", Color(0.6, 0.6, 0.62))
	botao.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05))
	botao.add_theme_constant_override("outline_size", 4)
	botao.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## Janela deitada: os botões ocupam o miolo do painel da arte e crescem ou
## encolhem com ela. Em pé: composição vertical com botões grandes de tocar.
func _alinhar_botoes() -> void:
	var em_pe := size.x < size.y
	for no: Control in _paisagem:
		no.visible = not em_pe
	_retrato.visible = em_pe
	var medidas: Vector3
	var painel: Control
	if em_pe:
		medidas = _layout_retrato()
		painel = _painel_retrato
	else:
		var escala := _painel_inicial.size.y / AREA_BOTOES.size.y
		medidas = Vector3(
			ALTURA_BOTAO * escala, ESPACO_BOTOES * escala, maxf(LETRA_BOTAO * escala, 8.0)
		)
		painel = _painel_inicial
	var caixa: VBoxContainer = $VBox
	caixa.add_theme_constant_override("separation", roundi(medidas.y))
	for botao: Button in [_botao_novo_jogo, _botao_continuar, _botao_criativo, _botao_opcoes]:
		botao.custom_minimum_size = Vector2(0, roundf(medidas.x))
		botao.add_theme_font_size_override("font_size", roundi(medidas.z))
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.size = painel.size
	caixa.global_position = painel.global_position


func mostrar_ajuda() -> void:
	mostrar_escolhas(AJUDA, [])


func _process(delta: float) -> void:
	_angulo_orbita = fmod(_angulo_orbita + VELOCIDADE_ORBITA_RAD_S * delta, TAU)
	_posicionar_camera()


func _posicionar_camera() -> void:
	_camera_cenario.position = Vector3(
		CENTRO_CENARIO.x + cos(_angulo_orbita) * RAIO_ORBITA,
		ALTURA_ORBITA,
		CENTRO_CENARIO.z + sin(_angulo_orbita) * RAIO_ORBITA
	)
	_camera_cenario.look_at(CENTRO_CENARIO)


## Novo Jogo nunca apaga uma Aventura sem perguntar (D13); a anterior fica
## arquivada em user://saves/legado/ antes do primeiro salvamento da nova.
func _ao_novo_jogo() -> void:
	if SaveManager.existe_save_aventura():
		mostrar_escolhas(
			"Já existe uma Aventura salva. Começar outra substitui esse progresso. Tem certeza?",
			[{"texto": "Sim, começar uma nova Aventura", "acao": _escolher_dificuldade}]
		)
		return
	_escolher_dificuldade()


## Tela da arte do Modo Aventura (ADR-047). Médio e Difícil só iniciam
## liberados; Voltar fecha a tela sem mexer em save nem desbloqueio.
func _escolher_dificuldade() -> void:
	_esconder_escolhas()
	_fechar_tela_dificuldade()
	_tela_dificuldade = TelaDificuldade.new(DesbloqueioDificuldade.concluidas())
	_tela_dificuldade.escolheu.connect(iniciar_aventura)
	_tela_dificuldade.voltou.connect(_fechar_tela_dificuldade)
	_tela_dificuldade.pediu_opcoes.connect(_opcoes.abrir)
	_tela_dificuldade.pediu_ajuda.connect(mostrar_ajuda)
	add_child(_tela_dificuldade)


func _fechar_tela_dificuldade() -> void:
	if _tela_dificuldade != null and is_instance_valid(_tela_dificuldade):
		_tela_dificuldade.queue_free()
	_tela_dificuldade = null


func iniciar_aventura(dificuldade: String) -> void:
	_esconder_escolhas()
	_fechar_tela_dificuldade()
	SaveManager.modo_criativo = false
	SaveManager.arquivar_aventura()
	GameState.reiniciar_para_novo_jogo(dificuldade)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _ao_criativo() -> void:
	var opcoes: Array[Dictionary] = []
	if SaveManager.existe_save_criativo():
		opcoes.append({"texto": "Continuar o mundo Criativo", "acao": continuar_criativo})
		(
			opcoes
			. append(
				{
					"texto": "Novo mundo Criativo (substitui o atual)",
					"acao":
					(
						mostrar_escolhas
						. bind(
							"O mundo Criativo atual será substituído. A Aventura não é afetada. Tem certeza?",
							[{"texto": "Sim, novo mundo Criativo", "acao": novo_criativo}]
						)
					),
				}
			)
		)
	else:
		opcoes.append({"texto": "Começar um mundo Criativo", "acao": novo_criativo})
	## No toque o voo é pelo pulo duplo, não pela tecla F (ADR-051).
	var voo := "toque 2 vezes em Pular" if DisplayServer.is_touchscreen_available() else "tecla F"
	mostrar_escolhas(
		(
			"Modo Criativo: blocos sem fim, voo (%s), sem fome. Os ginásios " % voo
			+ "liberados na Aventura podem ser desafiados como treino."
		),
		opcoes
	)


## Ginásios liberados no Criativo vêm da Aventura (só leitura).
func _campanha_da_aventura() -> Campanha:
	var dados := SaveManager.carregar_aventura()
	if dados.get("campanha") is Dictionary:
		return Campanha.carregar_serializado(dados["campanha"])
	var campanha := Campanha.new()
	campanha.iniciar(Campanha.FACIL, int(dados.get("seed", 0)))
	return campanha


func novo_criativo() -> void:
	_esconder_escolhas()
	var campanha := _campanha_da_aventura()
	SaveManager.modo_criativo = true
	ModoCriativo.iniciar(campanha)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func continuar_criativo() -> void:
	_esconder_escolhas()
	var campanha := _campanha_da_aventura()
	SaveManager.modo_criativo = true
	if not _carregar_save():
		SaveManager.modo_criativo = false
		return
	GameState.modo = GameState.MODO_CRIATIVO
	GameState.campanha = campanha
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func mostrar_escolhas(pergunta: String, opcoes: Array) -> void:
	_esconder_escolhas()
	## Tela inteira, centralizada e modal: os botões do menu atrás não recebem clique.
	_painel = CenterContainer.new()
	_painel.name = "PainelEscolhas"
	_painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_painel.mouse_filter = Control.MOUSE_FILTER_STOP
	var caixa := PanelContainer.new()
	## Em celular em pé a caixa encolhe para caber com 16 px de cada lado.
	caixa.custom_minimum_size = Vector2(minf(560.0, size.x - 32.0), 0)
	_painel.add_child(caixa)
	var vbox := VBoxContainer.new()
	caixa.add_child(vbox)
	var rotulo := Label.new()
	rotulo.text = pergunta
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(rotulo)
	for opcao: Dictionary in opcoes:
		var botao := Button.new()
		botao.text = String(opcao["texto"])
		botao.pressed.connect(opcao["acao"] as Callable)
		vbox.add_child(botao)
	var voltar := Button.new()
	voltar.name = "BotaoVoltar"
	voltar.text = "Voltar"
	voltar.pressed.connect(_esconder_escolhas)
	vbox.add_child(voltar)
	add_child(_painel)


func _esconder_escolhas() -> void:
	if _painel != null and is_instance_valid(_painel):
		_painel.queue_free()
	_painel = null


func _ao_continuar() -> void:
	SaveManager.modo_criativo = false
	if _carregar_save():
		get_tree().change_scene_to_file("res://scenes/main.tscn")


## Lê o save do modo atual do SaveManager para o GameState. false = sem save.
func _carregar_save() -> bool:
	var dados := SaveManager.carregar()
	if dados.is_empty():
		return false

	GameState.seed_atual = int(dados.get("seed", 0))
	GameState.tempo_de_jogo_seg = float(dados.get("tempo_de_jogo_seg", 0.0))
	GameState.ciclo_dia_noite_seg = float(
		dados.get("ciclo_dia_noite_seg", GameState.DURACAO_CICLO_SEG * 0.25)
	)
	GameState.vida_atual = int(dados.get("vida_atual", GameState.vida_maxima))
	GameState.fome_atual = int(dados.get("fome_atual", GameState.fome_maxima))
	GameState.energia_atual = int(dados.get("energia_atual", GameState.energia_maxima))
	GameState.hotbar_selecionado = int(dados.get("hotbar_selecionado", 0))

	GameState.aparencia_atual = CharacterAppearance.new()
	GameState.aparencia_atual.carregar_serializado(dados.get("aparencia", {}))

	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_hotbar.carregar_serializado(dados.get("hotbar", []))
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.inventario_mochila.carregar_serializado(dados.get("mochila", []))

	GameState.delta_blocos_carregado = dados.get("delta_blocos", {})
	GameState.posicao_salva = _array_para_vector3(dados.get("jogador_posicao", []))
	GameState.ponto_respawn = _array_para_vector3(dados.get("ponto_respawn", []))
	GameState.baus = _dicionario_para_baus(dados.get("baus", {}))
	GameState.equipe_cubelins = _array_para_cubelins(dados.get("equipe_cubelins", []))
	GameState.deposito_cubelins = _array_para_cubelins(dados.get("deposito_cubelins", []))
	GameState.quest_atual_id = String(dados.get("quest_atual_id", ""))
	GameState.progresso_quest_atual = int(dados.get("progresso_quest_atual", 0))
	GameState.quests_concluidas = _array_para_strings(dados.get("quests_concluidas", []))
	GameState.insignias_conquistadas = _array_para_strings(dados.get("insignias_conquistadas", []))
	GameState.especies_vistas = _array_para_strings(dados.get("especies_vistas", []))
	GameState.especies_capturadas = _array_para_strings(dados.get("especies_capturadas", []))
	GameState.especies_evoluidas = _array_para_strings(dados.get("especies_evoluidas", []))
	GameState.treinadores_vencidos = _dicionario_de_dias(dados.get("treinadores_vencidos", {}))
	GameState.medalhas = _dicionario_de_dias(dados.get("medalhas", {}))  ## save antigo: sem medalhas
	GameState.moedas = maxi(0, int(dados.get("moedas", 0)))
	## Save de antes da campanha: começa a campanha no Fácil com a semente do mundo.
	if dados.get("campanha") is Dictionary:
		GameState.campanha = Campanha.carregar_serializado(dados["campanha"])
		GameState.campanha.alinhar_ao_mundo(GameState.seed_atual)
	else:
		GameState.campanha = Campanha.new()
		GameState.campanha.iniciar(Campanha.FACIL, GameState.seed_atual)
	GameState.modo = String(dados.get("modo", GameState.MODO_AVENTURA))
	GameState.inicial_escolhido = EscolhaInicial.ao_carregar(
		String(dados.get("inicial_escolhido", "")),
		not (GameState.equipe_cubelins.is_empty() and GameState.deposito_cubelins.is_empty())
	)
	GameState.veio_de_continuar = true
	return true


static func _dicionario_de_dias(dados: Variant) -> Dictionary:
	var resultado: Dictionary = {}
	if dados is Dictionary:
		for chave: Variant in dados:
			resultado[String(chave)] = int(dados[chave])
	return resultado


static func _array_para_vector3(dados: Array) -> Vector3:
	if dados.size() < 3:
		return Vector3(64, 45, 64)
	return Vector3(dados[0], dados[1], dados[2])


static func _dicionario_para_baus(dados: Dictionary) -> Dictionary:
	var resultado: Dictionary = {}
	for chave: String in dados:
		var inventario := InventoryModel.new(24)
		inventario.carregar_serializado(dados[chave])
		resultado[chave] = inventario
	return resultado


static func _array_para_cubelins(dados: Array) -> Array[CreatureInstance]:
	var resultado: Array[CreatureInstance] = []
	for item: Dictionary in dados:
		var instancia := CreatureInstance.carregar_serializado(item)
		if instancia != null:
			resultado.append(instancia)
	return resultado


static func _array_para_strings(dados: Array) -> Array[String]:
	var resultado: Array[String] = []
	for item: String in dados:
		resultado.append(item)
	return resultado
