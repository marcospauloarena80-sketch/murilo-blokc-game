extends CanvasLayer
## Tela de criação de personagem (ADR-015): escolha de cor por categoria,
## preview ao vivo no próprio Murilo já no mundo. Ver docs/01-GDD.md.
## D16/W15: botão "Guarda-roupa" abre o PainelGuardaRoupa no próprio painel
## (peças possuídas; no Criativo, todas) e o boneco veste na hora.
## UI-DETALHE (08/nov): título com a hierarquia do tema, rótulos dourados,
## amostras de cor em bloco (contorno escuro e brilho no canto) e "Jogar" em
## verde. Alturas mantidas: o enquadramento do boneco (QA-027/034) depende delas.

## Auditoria QA-004: a cor escolhida ganha um contorno claro por fora do
## quadrado, que aparece sobre o painel escuro qualquer que seja a cor.
const COR_CONTORNO := Color(1, 1, 1)
const LARGURA_CONTORNO: int = 3
const MARGEM_TELA: float = 20.0
## Em pé o painel é a faixa de baixo (altura mínima; cresce com o conteúdo).
const ALTURA_FAIXA_EM_PE: float = 280.0
## Em paisagem o painel fica à direita do boneco. A câmera de ombro do Player
## põe o boneco logo à esquerda do centro; a folga é fração da altura porque o
## campo de visão da câmera é vertical.
const FOLGA_DO_CENTRO: float = 0.02
const LARGURA_MAX_PAINEL: float = 520.0
const LADO_COR: float = 36.0
## Auditoria QA-020: no celular deitado a metade da tela é estreita; em
## paisagem os quadrados encolhem até aqui para cada paleta caber numa linha
## só e o painel caber na altura.
const LADO_COR_MIN: float = 28.0
const CORES_POR_LINHA: float = 8.0  ## a maior paleta (camisa e calça)
## Auditoria QA-027: em celular baixo o boneco não cabe acima do painel cheio.
## O painel aperta os espaços entre as linhas e nas bordas de cima e de baixo;
## as cores seguem com LADO_COR.
const ESPACO_APERTADO: int = 4
## Auditoria QA-034: nas telas mais baixas ainda, um segundo aperto tira também
## as bordas dos lados e quase toda a margem interna; cabem mais cores por
## linha (seis a partir de 360 px de largura) e o painel encolhe mais.
const ESPACO_BEM_APERTADO: int = 2
const MARGEM_BEM_APERTADO: float = 4.0
const APERTO_MAX: int = 2
## ADR-056: durante a criação o corpo vira de frente pra câmera de ombro, pra
## o rosto, o boné e o colete aparecerem; ao jogar volta a olhar pra frente.
const GIRO_DE_FRENTE: float = PI
## Folga na altura do boneco: na tela mais baixa (320 × 568) o retângulo
## projetado sai uns 5 px acima da conta por canto; 10 % de folga sobram em
## cima e embaixo e o boneco continua inteiro na tela.
const FOLGA_LENTE: float = 1.1

var _player: Player = null
var _em_pe: bool = false
## Câmera cuja lente o criador deslocou (só em pé); volta ao normal ao sair.
var _camera_enquadrada: Camera3D = null
## Caixa de cada parte do corpo do boneco no espaço do Player, para
## enquadrá-lo inteiro.
var _caixas_boneco: Array[AABB] = []
## 0 = painel do .tscn; 1 e 2 = apertos (_apertar_painel).
var _aperto: int = 0
## Espaços do .tscn: entre as linhas, bordas de cima e de baixo, dos lados.
var _espacos_normais := Vector3i.ZERO
var _estilo_bem_apertado: StyleBox
var _guarda_roupa: PainelGuardaRoupa

@onready var _painel: PanelContainer = $Control/Painel
@onready var _margem: MarginContainer = $Control/Painel/Margem
@onready var _vbox: VBoxContainer = $Control/Painel/Margem/VBox
@onready var _linha_pele: HFlowContainer = $Control/Painel/Margem/VBox/LinhaPele/Swatches
@onready var _linha_cabelo: HFlowContainer = $Control/Painel/Margem/VBox/LinhaCabelo/Swatches
@onready var _linha_camisa: HFlowContainer = $Control/Painel/Margem/VBox/LinhaCamisa/Swatches
@onready var _linha_calca: HFlowContainer = $Control/Painel/Margem/VBox/LinhaCalca/Swatches
@onready var _botao_jogar: Button = $Control/Painel/Margem/VBox/BotaoJogar


func _ready() -> void:
	if GameState.veio_de_continuar:
		# Aparência já vem do save; a tela de criação não faz sentido aqui.
		GameState.mudar_estado(GameState.State.PLAYING)
		queue_free()
		return

	GameState.mudar_estado(GameState.State.CHARACTER_CREATION)
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player != null:
		_virar_boneco(GIRO_DE_FRENTE)
		_caixas_boneco = _caixas_do_corpo()
	_espacos_normais = Vector3i(
		_vbox.get_theme_constant("separation"),
		_margem.get_theme_constant("margin_top"),
		_margem.get_theme_constant("margin_left")
	)
	_estilo_bem_apertado = _painel.get_theme_stylebox("panel").duplicate() as StyleBox
	_estilo_bem_apertado.set_content_margin_all(MARGEM_BEM_APERTADO)

	_popular_linha(_linha_pele, CharacterAppearance.PALETA_PELE, _ao_escolher_pele)
	_popular_linha(_linha_cabelo, CharacterAppearance.PALETA_CABELO, _ao_escolher_cabelo)
	_popular_linha(_linha_camisa, CharacterAppearance.PALETA_CAMISA, _ao_escolher_camisa)
	_popular_linha(_linha_calca, CharacterAppearance.PALETA_CALCA, _ao_escolher_calca)
	_atualizar_destaque()
	_montar_guarda_roupa()
	_vestir()
	_botao_jogar.pressed.connect(_ao_confirmar)
	get_viewport().size_changed.connect(_ajustar_layout)
	_linha_pele.resized.connect(_ajustar_cores)
	_painel.resized.connect(_enquadrar_boneco)
	_ajustar_layout()


## Na física, logo depois do Player (vem antes no main.tscn), que mexe o braço
## da câmera.
func _physics_process(_delta: float) -> void:
	_enquadrar_boneco()


func _exit_tree() -> void:
	_soltar_camera()
	_virar_boneco(0.0)


func _virar_boneco(giro: float) -> void:
	if is_instance_valid(_player):
		(_player.get_node("Corpo") as Node3D).rotation.y = giro


## Linhas que quebram: em celular em pé as cores descem para a linha de baixo.
func _popular_linha(linha: HFlowContainer, paleta: Array[Color], callback: Callable) -> void:
	for cor: Color in paleta:
		var botao := Button.new()
		botao.custom_minimum_size = Vector2(LADO_COR, LADO_COR)
		botao.toggle_mode = true
		botao.set_meta("cor", cor)
		## Bloco de cor com sombra projetada (degrau); só a escolhida tem contorno.
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = cor
		estilo.shadow_color = Color(0, 0, 0, 0.55)
		estilo.shadow_offset = Vector2(2, 3)
		estilo.shadow_size = 1
		var passando := estilo.duplicate() as StyleBoxFlat
		passando.border_color = EstiloMurilo.OURO
		passando.set_border_width_all(2)
		var marcado := estilo.duplicate() as StyleBoxFlat
		marcado.border_color = COR_CONTORNO
		marcado.set_border_width_all(LARGURA_CONTORNO)
		marcado.set_expand_margin_all(LARGURA_CONTORNO)
		botao.add_theme_stylebox_override("normal", estilo)
		botao.add_theme_stylebox_override("hover", passando)
		botao.add_theme_stylebox_override("pressed", marcado)
		botao.add_theme_stylebox_override("hover_pressed", marcado)
		botao.pressed.connect(callback.bind(cor))
		linha.add_child(botao)


## Marca em cada paleta só a cor que o Murilo está usando.
func _atualizar_destaque() -> void:
	var aparencia := GameState.aparencia_atual
	var escolhidas: Dictionary[HFlowContainer, Color] = {
		_linha_pele: aparencia.cor_pele,
		_linha_cabelo: aparencia.cor_cabelo,
		_linha_camisa: aparencia.cor_camisa,
		_linha_calca: aparencia.cor_calca,
	}
	for linha: HFlowContainer in escolhidas:
		for no: Node in linha.get_children():
			var cor: Color = no.get_meta("cor")
			(no as Button).set_pressed_no_signal(cor.is_equal_approx(escolhidas[linha]))


## Auditoria QA-004: a faixa de baixo de ponta a ponta cobria o boneco do
## preview. Em paisagem o painel vai para a direita dele; em pé segue no pé.
func _ajustar_layout() -> void:
	var tela := get_viewport().get_visible_rect().size
	_em_pe = tela.x < tela.y
	_apertar_painel(0)  ## _enquadrar_boneco aperta de novo se precisar
	_painel.anchor_right = 1.0
	_painel.offset_right = -MARGEM_TELA
	if _em_pe:
		_painel.anchor_left = 0.0
		_painel.anchor_top = 1.0
		_painel.anchor_bottom = 1.0
		_painel.offset_left = MARGEM_TELA
		_painel.offset_top = -MARGEM_TELA - ALTURA_FAIXA_EM_PE
		_painel.offset_bottom = -MARGEM_TELA
		_painel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	else:
		var largura := minf(
			LARGURA_MAX_PAINEL, tela.x / 2.0 - FOLGA_DO_CENTRO * tela.y - MARGEM_TELA
		)
		_painel.anchor_left = 1.0
		_painel.anchor_top = 0.5
		_painel.anchor_bottom = 0.5
		_painel.offset_left = -MARGEM_TELA - largura
		_painel.offset_top = 0.0
		_painel.offset_bottom = 0.0
		_painel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_ajustar_cores()


## Em paisagem, o maior quadrado (entre LADO_COR_MIN e LADO_COR) que deixa as
## oito cores numa linha; em pé as linhas quebram e o quadrado fica cheio.
## Refeito quando a linha muda de largura.
func _ajustar_cores() -> void:
	var lado := LADO_COR
	if not _em_pe:
		var separacao := float(_linha_pele.get_theme_constant("h_separation"))
		var cabe := floorf((_linha_pele.size.x + separacao) / CORES_POR_LINHA) - separacao
		lado = clampf(cabe, LADO_COR_MIN, LADO_COR)
	for linha: HFlowContainer in [_linha_pele, _linha_cabelo, _linha_camisa, _linha_calca]:
		for botao: Node in linha.get_children():
			(botao as Control).custom_minimum_size = Vector2(lado, lado)


## Auditoria QA-027: em pé o painel toma o pé da tela, justo onde a câmera de
## ombro põe o boneco. A lente da câmera desce (a câmera não sai do lugar e o
## boneco fica igual ao do jogo) até o boneco, do alto ao pé, ficar no meio do
## espaço livre acima do painel. Se ele não cabe ali com MARGEM_TELA em cima e
## embaixo, o painel aperta; se nem apertado ele cabe, aperta mais. Deitado, ou
## ao sair da tela, a lente volta ao normal.
func _enquadrar_boneco() -> void:
	var camera := get_viewport().get_camera_3d()
	if not _em_pe or _caixas_boneco.is_empty() or camera == null:
		_soltar_camera()
		return
	var olho := camera.global_transform.affine_inverse() * _player.global_transform
	var tangente := tan(deg_to_rad(camera.fov) / 2.0)
	## Em fração da altura da tela (0 = topo), na lente normal.
	var topo := INF
	var pe := -INF
	for caixa: AABB in _caixas_boneco:
		for i in 8:
			var canto := olho * caixa.get_endpoint(i)
			if canto.z > -camera.near:
				return  ## o braço da câmera ainda não esticou
			var y := 0.5 + canto.y / (2.0 * canto.z * tangente)
			topo = minf(topo, y)
			pe = maxf(pe, y)
	var altura_tela := get_viewport().get_visible_rect().size.y
	var livre := _painel.get_global_rect().position.y / altura_tela
	var margens := 2.0 * MARGEM_TELA / altura_tela if _aperto == 0 else 0.0
	## ADR-056: o boné e a aba deixaram o Murilo mais alto; a altura dele leva
	## FOLGA_LENTE pra conta não fechar no pixel.
	var altura_boneco := (pe - topo) * FOLGA_LENTE
	if _aperto < APERTO_MAX and altura_boneco + margens > livre:
		_apertar_painel(_aperto + 1)  ## o painel encolhe e o resized enquadra de novo
		return
	var lente := 2.0 * camera.near * tangente  ## altura da lente normal
	## Se nem com o painel bem apertado ele cabe, a lente recua só o necessário.
	var fator: float = maxf(1.0, altura_boneco / livre)
	topo = 0.5 + (topo - 0.5) / fator
	pe = 0.5 + (pe - 0.5) / fator
	camera.projection = Camera3D.PROJECTION_FRUSTUM
	camera.size = lente * fator
	camera.frustum_offset = Vector2(0.0, (livre - topo - pe) / 2.0 * lente * fator)
	_camera_enquadrada = camera


## Caixa de cada parte do corpo (pose parada).
func _caixas_do_corpo() -> Array[AABB]:
	var caixas: Array[AABB] = []
	var para_o_player := _player.global_transform.affine_inverse()
	for no: Node in _player.get_node("Corpo").find_children("*", "MeshInstance3D"):
		var malha := no as MeshInstance3D
		caixas.append(para_o_player * malha.global_transform * malha.get_aabb())
	return caixas


## Espaços entre as linhas, nas bordas de cima e de baixo e nas dos lados, e a
## margem interna do painel, conforme o aperto (0 = como no .tscn).
func _apertar_painel(aperto: int) -> void:
	_aperto = aperto
	var espacos := _espacos_normais
	if aperto == 1:
		espacos = Vector3i(ESPACO_APERTADO, ESPACO_APERTADO, _espacos_normais.z)
	elif aperto == APERTO_MAX:
		espacos = Vector3i(ESPACO_BEM_APERTADO, 0, 0)
	_vbox.add_theme_constant_override("separation", espacos.x)
	_margem.add_theme_constant_override("margin_top", espacos.y)
	_margem.add_theme_constant_override("margin_bottom", espacos.y)
	_margem.add_theme_constant_override("margin_left", espacos.z)
	_margem.add_theme_constant_override("margin_right", espacos.z)
	if aperto == APERTO_MAX:
		_painel.add_theme_stylebox_override("panel", _estilo_bem_apertado)
	else:
		_painel.remove_theme_stylebox_override("panel")


func _soltar_camera() -> void:
	if is_instance_valid(_camera_enquadrada):
		_camera_enquadrada.projection = Camera3D.PROJECTION_PERSPECTIVE
	_camera_enquadrada = null


func _ao_escolher_pele(cor: Color) -> void:
	GameState.aparencia_atual.cor_pele = cor
	_atualizar_preview()


func _ao_escolher_cabelo(cor: Color) -> void:
	GameState.aparencia_atual.cor_cabelo = cor
	_atualizar_preview()


func _ao_escolher_camisa(cor: Color) -> void:
	GameState.aparencia_atual.cor_camisa = cor
	_atualizar_preview()


func _ao_escolher_calca(cor: Color) -> void:
	GameState.aparencia_atual.cor_calca = cor
	_atualizar_preview()


func _atualizar_preview() -> void:
	_atualizar_destaque()
	if _player != null:
		_player.aplicar_aparencia(GameState.aparencia_atual)


## Botão que mostra/esconde o guarda-roupa, na mesma linha do Jogar (o
## painel não cresce: QA-027/034 continuam valendo com ele fechado).
func _montar_guarda_roupa() -> void:
	var linha := HBoxContainer.new()
	linha.name = "LinhaBotoes"
	_vbox.add_child(linha)
	_vbox.move_child(linha, _botao_jogar.get_index())
	var botao := Button.new()
	botao.name = "BotaoGuardaRoupa"
	botao.text = "Guarda-roupa"
	botao.toggle_mode = true
	linha.add_child(botao)
	_botao_jogar.reparent(linha)
	_botao_jogar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_guarda_roupa = PainelGuardaRoupa.new()
	_guarda_roupa.visible = false
	_vbox.add_child(_guarda_roupa)
	_vbox.move_child(_guarda_roupa, linha.get_index())
	_guarda_roupa.mudou.connect(_atualizar_preview)
	botao.toggled.connect(func(ligado: bool) -> void: _guarda_roupa.visible = ligado)


func _ao_confirmar() -> void:
	_virar_boneco(0.0)
	GameState.mudar_estado(GameState.State.PLAYING)
	queue_free()


## Hierarquia do tema: título maior e creme, rótulos das linhas dourados,
## "Jogar" em verde. Só cor/fonte: as alturas do painel quase não mudam.
func _vestir() -> void:
	var titulo := _vbox.get_node("Titulo") as Label
	titulo.theme_type_variation = &"Titulo"
	titulo.add_theme_font_size_override("font_size", 22)
	for nome: String in [
		"LinhaPele/RotuloPele",
		"LinhaCabelo/RotuloCabelo",
		"LinhaCamisa/RotuloCamisa",
		"LinhaCalca/RotuloCalca"
	]:
		var rotulo := _vbox.get_node(nome) as Label
		rotulo.add_theme_color_override("font_color", EstiloMurilo.OURO)
	_botao_jogar.theme_type_variation = &"BotaoPrimario"
