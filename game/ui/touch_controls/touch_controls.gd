class_name TouchControls
extends CanvasLayer
## Controles de toque no estilo do Bedrock (ADR-051; substitui a grade de botões
## dos ADR-025 e 050). Só traduz gestos em ações do InputMap: o Player não sabe
## que existe toque, e teclado e mouse continuam iguais no desktop.
##
## Cada dedo é seguido pelo índice, então mover, olhar e apertar botão funcionam
## ao mesmo tempo. Ordem ao encostar um dedo: peças do HUD (slot da hotbar,
## minimapa, objetivo), botões daqui, área do joystick, e o resto é câmera.
## Os botões não usam o clique emulado do Godot (só o 1º dedo vira mouse): são
## Button só para desenho (mouse_filter IGNORE) e o toque é tratado aqui.
##
## Fixos: joystick, Pular, Ação (muda com o alvo: Falar, Batalhar, Abrir,
## Dormir, Arar, Comer, Quebrar...), Mochila, Menu (comandos de Pokémon) e Pausa.
## Descer só aparece voando. Na câmera: arrastar gira, toque curto usa ou coloca,
## segurar quebra com anel de progresso na mira (Hud). Dois empurrões rápidos
## para a frente correm. No Criativo, dois toques em Pular voam (segurar sobe,
## Descer desce); na Aventura o pulo nunca liga voo, que fica no Menu (Poderes).

const ZONA_MORTA: float = 0.15
const LIMIAR_EIXO: float = 0.05
const JANELA_DUPLO_PULO_SEG: float = 0.35
const QUADROS_PULSO: int = 2  ## ações lidas com just_pressed duram 2 quadros de física
const FOLGA_TOQUE_PX: float = 4.0
const TEXTO_ACAO: Dictionary = {
	"falar": "Falar",
	"batalhar": "Batalhar",
	"ver": "Ver",
	"abrir": "Abrir",
	"porta": "Porta",
	"dormir": "Dormir",
	"arar": "Arar",
	"comer": "Comer",
	"quebrar": "Quebrar",
	"": "Usar",
}
## Alvo sem uso próprio: o toque no mundo coloca o bloco da mão.
const ACOES_DE_COLOCAR: PackedStringArray = ["", "quebrar", "comer"]

## Só pra teste: força o caminho "com tela de toque" sem depender do hardware.
var forcar_toque: bool = false

var _tem_toque: bool = false
var _jogador: Player
var _hud: Hud
var _layout: Dictionary = {}
var _versao_layout: int = -1
var _indice_joystick: int = -1
var _centro_joystick: Vector2 = Vector2.ZERO
var _frente: float = 0.0
var _indice_camera: int = -1
var _gesto := GestoMundo.new()
var _corrida := CorridaToque.new()
var _botao_por_dedo: Dictionary = {}  ## índice do dedo -> Button
var _dedos_ignorados: Dictionary = {}  ## dedos que caíram no HUD ou sobraram
var _seguradas: Dictionary = {}  ## ações apertadas por este nó
var _pulsos: Dictionary = {}  ## ação -> quadros de física até soltar
var _ultimo_pulo_seg: float = -100.0
var _process_anterior_seg: float = 0.0  ## ver _process (QA-018)
var _acao_atual: String = ""

var _controles: Control
var _joystick: VisualJoystick
var _botao_pular: Button
var _botao_acao: Button
var _botao_descer: Button
var _botao_mochila: Button
var _botao_menu: Button
var _botao_pausa: Button
var _botao_montar: Button  ## W16: só aparece com montaria na equipe
var _indicador: Label
var _menu: MenuToque
var _equipe: PainelEquipe
var _tela_controles: ControlesToqueScreen


func _ready() -> void:
	_tem_toque = _tem_tela_de_toque()
	_criar_interface()
	if DisplayServer.is_touchscreen_available():
		remover_mouse_das_acoes()
	get_viewport().size_changed.connect(_ao_mudar_tamanho)
	EventBus.block_broken.connect(_ao_quebrar_bloco)
	_arrumar()
	_controles.visible = false


## O Godot emula clique de mouse com o 1º dedo, e o botão esquerdo é "quebrar":
## sem isto, arrastar para olhar também quebrava e tocar colocava em dobro.
## Só em aparelho com tela de toque; teclas Q e C continuam valendo.
static func remover_mouse_das_acoes() -> void:
	for acao: String in ["quebrar", "colocar"]:
		for evento: InputEvent in InputMap.action_get_events(acao):
			if evento is InputEventMouseButton:
				InputMap.action_erase_event(acao, evento)


func _tem_tela_de_toque() -> bool:
	return forcar_toque or DisplayServer.is_touchscreen_available()


func _criar_interface() -> void:
	_controles = Control.new()
	_controles.name = "Controles"
	_controles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_controles)
	_joystick = VisualJoystick.new()
	_controles.add_child(_joystick)
	_botao_pular = _novo_botao("BotaoPular", "Pular")
	_botao_acao = _novo_botao("BotaoAcao", "Usar")
	_botao_descer = _novo_botao("BotaoDescer", "Descer")
	_botao_mochila = _novo_botao("BotaoMochila", "Mochila")
	_botao_menu = _novo_botao("BotaoMenu", "Menu")
	_botao_pausa = _novo_botao("BotaoPausa", "||")
	_botao_montar = _novo_botao("BotaoMontar", "Montar")
	_botao_descer.visible = false
	_botao_montar.visible = false
	_indicador = Label.new()
	_indicador.name = "Indicador"
	_indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_indicador.add_theme_font_size_override("font_size", 14)
	_indicador.add_theme_color_override("font_color", EstiloBloco.COR_TOPO)
	_indicador.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_indicador.add_theme_constant_override("outline_size", 5)
	_indicador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controles.add_child(_indicador)
	_menu = MenuToque.new()
	add_child(_menu)
	_equipe = PainelEquipe.new()
	add_child(_equipe)
	_tela_controles = ControlesToqueScreen.new()
	add_child(_tela_controles)


func _novo_botao(nome: String, texto: String) -> Button:
	var botao := Button.new()
	botao.name = nome
	botao.text = texto
	botao.toggle_mode = true  ## button_pressed desenha o "apertado"
	botao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.clip_text = true
	EstiloBloco.aplicar(botao)
	_controles.add_child(botao)
	return botao


func botoes() -> Array[Button]:
	return [
		_botao_pular,
		_botao_acao,
		_botao_descer,
		_botao_mochila,
		_botao_menu,
		_botao_pausa,
		_botao_montar,
	]


func layout() -> Dictionary:
	return _layout


## --- Disposição ------------------------------------------------------------


func _arrumar() -> void:
	_versao_layout = ControlesToque.versao
	var tela := get_viewport().get_visible_rect().size
	_layout = LayoutToque.calcular(tela, ControlesToque.tamanho, ControlesToque.mao_esquerda)
	_posicionar(_botao_pular, _layout["pular"])
	_posicionar(_botao_acao, _layout["acao"])
	_posicionar(_botao_descer, _layout["descer"])
	_posicionar(_botao_mochila, _layout["mochila"])
	_posicionar(_botao_menu, _layout["menu"])
	_posicionar(_botao_pausa, _layout["pausa"])
	_posicionar(_botao_montar, _layout["montar"])
	var indicador: Rect2 = _layout["indicador"]
	_indicador.position = indicador.position
	_indicador.size = indicador.size
	_controles.modulate.a = ControlesToque.opacidade
	_joystick.raio = _layout["raio"]
	_joystick.dpad = ControlesToque.modo == "dpad"
	_ajustar_letras()
	_soltar_joystick()


func _posicionar(botao: Button, ret: Rect2) -> void:
	botao.custom_minimum_size = ret.size
	botao.position = ret.position
	botao.size = ret.size


func _ajustar_letras() -> void:
	## Maior letra em que o texto mais longo de cada botão cabe nele.
	var fonte := _botao_pular.get_theme_font("font")
	var margens := _botao_pular.get_theme_stylebox("normal").get_minimum_size().x + 4.0
	var textos := {_botao_acao: TEXTO_ACAO.values(), _botao_descer: ["Descer", "Pousar"]}
	for botao: Button in botoes():
		var possiveis: Array = textos.get(botao, [botao.text])
		var letra := clampi(int(botao.size.y * 0.3), 12, 22)
		for texto: String in possiveis:
			while (
				letra > 10
				and (
					fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra).x + margens
					> botao.size.x
				)
			):
				letra -= 1
		botao.add_theme_font_size_override("font_size", letra)


func _ao_mudar_tamanho() -> void:
	## Girar o aparelho muda a tela inteira: solta tudo para nada ficar preso.
	_soltar_tudo()
	_arrumar()


## --- Quadro a quadro -------------------------------------------------------


func _mundo_pronto() -> bool:
	var chunks := get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	return chunks == null or chunks.area_pronta


func _jogando() -> bool:
	return _tem_toque and GameState.current_state == GameState.State.PLAYING and _mundo_pronto()


func _garantir_referencias() -> void:
	if not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group("player") as Player
	if not is_instance_valid(_hud):
		_hud = get_tree().get_first_node_in_group("hud") as Hud


func _agora() -> float:
	return Time.get_ticks_msec() / 1000.0


func _process(_delta: float) -> void:
	## Auditoria QA-018: os eventos do dedo só chegam no começo do quadro, então
	## só se sabe o que o dedo fez até o _process anterior. Medir o segurar com
	## a hora de agora quebrava blocos a ~20 fps: o quadro lento passava dos
	## 0,3 s antes de o começo do arrasto (ainda na fila) chegar.
	var dedo_conhecido_ate := _process_anterior_seg
	_process_anterior_seg = _agora()
	var jogando := _jogando()
	_controles.visible = jogando
	if not jogando:
		if _segurando_algo():
			_soltar_tudo()  ## abriu tela, morreu, pausou: nada fica apertado
		return
	if ControlesToque.versao != _versao_layout:
		_arrumar()
	_garantir_referencias()
	var agora := _agora()
	if _gesto.atualizar(dedo_conhecido_ate):
		_segurar("quebrar")
	var correndo := _corrida.atualizar(_frente, agora)
	if correndo != _seguradas.has("correr"):
		if correndo:
			_segurar("correr")
		else:
			_soltar("correr")
	_atualizar_botoes()


func _segurando_algo() -> bool:
	return (
		not _seguradas.is_empty()
		or not _pulsos.is_empty()
		or _indice_joystick != -1
		or _indice_camera != -1
		or not _botao_por_dedo.is_empty()
	)


func _physics_process(_delta: float) -> void:
	for acao: String in _pulsos.keys():
		_pulsos[acao] -= 1
		if _pulsos[acao] <= 0:
			_pulsos.erase(acao)
			if not _seguradas.has(acao):
				Input.action_release(acao)


func _atualizar_botoes() -> void:
	_acao_atual = _jogador.acao_contextual() if _jogador != null else ""
	_botao_acao.text = TEXTO_ACAO.get(_acao_atual, "Usar")
	_botao_acao.disabled = _acao_atual == ""
	var montado := _montado()
	var voando := (
		_jogador != null
		and (_jogador.poderes.voando or (montado and _jogador.montaria.modo == Montaria.AR))
	)
	_botao_descer.visible = voando
	_botao_descer.text = "Descer" if ModoCriativo.ativo() or montado else "Pousar"
	_botao_montar.visible = montado or _tem_montaria_na_equipe()
	_botao_montar.text = "Descer" if montado else "Montar"
	var texto := ""
	if voando:
		texto = "Voando"
	elif _seguradas.has("correr"):
		texto = "Correndo"
	elif _jogador != null and _jogador.poderes.turbo:
		texto = "Turbo"
	_indicador.text = texto
	_indicador.visible = ControlesToque.ajudas and texto != ""


## --- Dedos -----------------------------------------------------------------


func _input(event: InputEvent) -> void:
	if not _tem_toque:
		return
	var jogando := _jogando()
	if event is InputEventScreenTouch:
		_ao_tocar(event)
	elif event is InputEventScreenDrag:
		_ao_arrastar(event)
	else:
		return
	## Jogando, todo dedo é dos controles: sem isto o toque que abre o Menu
	## seguia para a GUI e o próprio menu o via como "toque fora" e fechava.
	if jogando:
		get_viewport().set_input_as_handled()


func _ao_tocar(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_comecar_dedo(event.index, event.position)
	else:
		_terminar_dedo(event.index)


func _comecar_dedo(indice: int, posicao: Vector2) -> void:
	if not _jogando():
		return
	## Navegador pode repetir o "encostou" de um dedo já seguido quando outro
	## encosta: ignorar, senão ele virava também a câmera parada (e quebrava).
	if (
		indice == _indice_joystick
		or indice == _indice_camera
		or _botao_por_dedo.has(indice)
		or _dedos_ignorados.has(indice)
	):
		return
	_garantir_referencias()
	if _hud != null and _hud.tocar(posicao):
		_dedos_ignorados[indice] = true
		return
	var botao := _botao_em(posicao)
	if botao != null:
		_botao_por_dedo[indice] = botao
		_apertar(botao)
	elif _indice_joystick == -1 and _na_area_do_joystick(posicao):
		_comecar_joystick(indice, posicao)
	elif _indice_camera == -1:
		_indice_camera = indice
		_gesto.comecar(posicao, _agora())
	else:
		_dedos_ignorados[indice] = true


func _terminar_dedo(indice: int) -> void:
	if _dedos_ignorados.erase(indice):
		return
	if _botao_por_dedo.has(indice):
		var botao: Button = _botao_por_dedo[indice]
		_botao_por_dedo.erase(indice)
		_soltar_botao(botao)
	elif indice == _indice_joystick:
		_indice_joystick = -1
		_soltar_joystick()
	elif indice == _indice_camera:
		_indice_camera = -1
		var segurava := _gesto.segurando
		if _gesto.terminar(_agora()):
			_tocar_no_mundo()
		if segurava:
			_soltar("quebrar")


func _ao_arrastar(event: InputEventScreenDrag) -> void:
	if event.index == _indice_joystick:
		_mover_joystick(event.position)
	elif event.index == _indice_camera:
		_gesto.mover(event.position)
		_garantir_referencias()
		if _jogador != null:
			var dy := -event.relative.y if ControlesToque.inverter_y else event.relative.y
			_jogador.girar_camera(event.relative.x, dy, ControlesToque.sensibilidade)


func _botao_em(posicao: Vector2) -> Button:
	for botao: Button in botoes():
		if botao.visible and botao.get_global_rect().grow(FOLGA_TOQUE_PX).has_point(posicao):
			return botao if not botao.disabled else null
	return null


func _tocar_no_mundo() -> void:
	var acao := _jogador.acao_contextual() if _jogador != null else ""
	_pulso("colocar" if ACOES_DE_COLOCAR.has(acao) else "interagir")


## --- Joystick --------------------------------------------------------------


func _na_area_do_joystick(posicao: Vector2) -> bool:
	if ControlesToque.modo == "flutuante":
		return (_layout["zona_joystick"] as Rect2).has_point(posicao)
	var base: Rect2 = _layout["joystick"]
	return posicao.distance_to(base.get_center()) <= base.size.x * 0.8


func _comecar_joystick(indice: int, posicao: Vector2) -> void:
	_indice_joystick = indice
	_centro_joystick = posicao
	if ControlesToque.modo != "flutuante":
		_centro_joystick = (_layout["joystick"] as Rect2).get_center()
	_joystick.ativo = true
	## Auditoria QA-019: com o dedo perto da borda o flutuante nascia cortado.
	## A base fica inteira na tela; a direção segue medida a partir do dedo,
	## então encostar no canto não anda sozinho.
	var raio: float = _layout["raio"]
	var folga := Vector2.ONE * (raio + float(_layout["margem"]))
	var tela := get_viewport().get_visible_rect().size
	var base := _centro_joystick.clamp(folga, tela - folga)
	## Auditoria QA-030: no tablet em pé a base presa no canto cobria o 1º
	## espaço da barra. Se ficaria em cima dela, sobe até a margem acima.
	## QA-035: e acima da barra o HUD põe vida e fome (faixa) e as barras de
	## poder e energia (barras), que a base também cobria no celular em pé.
	var barra := (_layout["hotbar"] as Rect2).merge(_layout["faixa"]).merge(_layout["barras"])
	barra = barra.grow(float(_layout["margem"]))
	if absf(base.x - barra.get_center().x) < raio + barra.size.x / 2.0:
		base.y = minf(base.y, barra.position.y - raio)
	_joystick.position = base
	_mover_joystick(posicao)


func _mover_joystick(posicao: Vector2) -> void:
	var raio: float = _layout["raio"]
	var bruto := VirtualJoystickMath.direcao_normalizada(posicao - _centro_joystick, raio)
	var direcao := VirtualJoystickMath.com_zona_morta(bruto, ZONA_MORTA)
	if ControlesToque.modo == "dpad":
		direcao = VirtualJoystickMath.para_dpad(direcao)
	_joystick.alca = bruto * raio
	_joystick.direcao = direcao
	_joystick.queue_redraw()
	_aplicar_forcas(direcao)


func _soltar_joystick() -> void:
	## Parado o joystick fica fraco no lugar padrão, mostrando onde mexer.
	_joystick.ativo = false
	_joystick.alca = Vector2.ZERO
	_joystick.direcao = Vector2.ZERO
	if not _layout.is_empty():
		_joystick.position = (_layout["joystick"] as Rect2).get_center()
	_joystick.queue_redraw()
	_aplicar_forcas(Vector2.ZERO)


func _aplicar_forcas(direcao: Vector2) -> void:
	_frente = maxf(0.0, -direcao.y)
	var forcas := VirtualJoystickMath.forcas_dos_eixos(direcao)
	for acao: String in forcas:
		var forca: float = forcas[acao]
		if forca > LIMIAR_EIXO:
			Input.action_press(acao, forca)
			_seguradas[acao] = true
		else:
			_soltar(acao)


## --- Botões ----------------------------------------------------------------


func _apertar(botao: Button) -> void:
	botao.button_pressed = true
	_vibrar(12)
	match botao:
		_botao_pular:
			_apertar_pular()
		_botao_acao:
			_apertar_acao()
		_botao_descer:
			if ModoCriativo.ativo() or _montado():
				_segurar("agachar")
			elif _jogador != null:
				_jogador.poderes.tocar_baixo()  ## Aventura: pousa
		_botao_mochila:
			_evento("inventario")
		_botao_menu:
			abrir_menu()
		_botao_pausa:
			_evento("pausar")
		_botao_montar:
			_pulso("montar")


func _soltar_botao(botao: Button) -> void:
	botao.button_pressed = false
	match botao:
		_botao_pular:
			_soltar("pular")
			if _jogador != null:
				_jogador.poderes.soltar_cima()
		_botao_acao:
			_soltar("quebrar")
		_botao_descer:
			_soltar("agachar")


func _montado() -> bool:
	return _jogador != null and _jogador.montaria != null and _jogador.montaria.montado


## Sem alocar: só olha se alguém da equipe tem montaria no catálogo.
func _tem_montaria_na_equipe() -> bool:
	for criatura: CreatureInstance in GameState.equipe_cubelins:
		if not criatura.especie_def().montaria.is_empty():
			return true
	return false


func _apertar_pular() -> void:
	var agora := _agora()
	if ModoCriativo.ativo():
		if agora - _ultimo_pulo_seg <= JANELA_DUPLO_PULO_SEG:
			_pulso("voar")
			_ultimo_pulo_seg = -100.0
		else:
			_ultimo_pulo_seg = agora
		_segurar("pular")
	elif _jogador != null and _jogador.poderes.voando:
		_jogador.poderes.tocar_cima(agora)  ## voo da Aventura: segurar sobe
	else:
		_segurar("pular")


func _apertar_acao() -> void:
	match _acao_atual:
		"":
			return
		"quebrar":
			_segurar("quebrar")
		"comer":
			_pulso("comer")
		_:
			_pulso("interagir")


func abrir_menu() -> void:
	_soltar_tudo()
	var itens: Array[Dictionary] = [
		{"texto": "Equipe", "acao": _equipe.abrir},
		{"texto": "Caderno", "acao": _evento.bind("caderno")},
		{"texto": "Mochila", "acao": _evento.bind("inventario")},
		{"texto": "Ginásios", "acao": _evento.bind("ginasios")},
		{"texto": "Insígnias", "acao": _evento.bind("insignias")},
		{"texto": "Mapa", "acao": _alternar_mapa},
		{"texto": "Controles", "acao": _tela_controles.abrir},
	]
	if not ModoCriativo.ativo():
		itens.append({"texto": "Voar", "acao": _ativar_voo})
		itens.append({"texto": "Turbo", "acao": _alternar_turbo})
	_menu.abrir(itens)


func _alternar_mapa() -> void:
	_garantir_referencias()
	if _hud != null:
		_hud.alternar_mapa()


func _ativar_voo() -> void:
	_garantir_referencias()
	if _jogador != null and not _jogador.poderes.ativar_voo():
		EventBus.aviso.emit("Poder sem carga: descanse um pouco")


func _alternar_turbo() -> void:
	_garantir_referencias()
	if _jogador != null:
		_jogador.poderes.alternar_turbo()


## --- Ações -----------------------------------------------------------------


func _segurar(acao: String) -> void:
	Input.action_press(acao, 1.0)
	_seguradas[acao] = true


func _soltar(acao: String) -> void:
	if _seguradas.erase(acao):
		Input.action_release(acao)


func _pulso(acao: String) -> void:
	Input.action_press(acao, 1.0)
	_pulsos[acao] = QUADROS_PULSO


## Ações lidas por evento (_unhandled_input das telas) precisam de um
## InputEventAction: Input.action_press não gera evento.
func _evento(acao: String) -> void:
	for pressionado: bool in [true, false]:
		var evento := InputEventAction.new()
		evento.action = acao
		evento.pressed = pressionado
		evento.strength = 1.0
		Input.parse_input_event(evento)


func _soltar_tudo() -> void:
	for acao: String in _seguradas.keys() + _pulsos.keys():
		Input.action_release(acao)
	_seguradas.clear()
	_pulsos.clear()
	_indice_joystick = -1
	_indice_camera = -1
	_gesto = GestoMundo.new()
	_corrida.zerar()
	_botao_por_dedo.clear()
	_dedos_ignorados.clear()
	for botao: Button in botoes():
		botao.button_pressed = false
	if is_instance_valid(_jogador):
		_jogador.poderes.soltar_cima()
	if _joystick != null:
		_soltar_joystick()


func _notification(what: int) -> void:
	## Aba escondida, app em segundo plano ou outra janela na frente: nada fica
	## preso e o jogo pausa (volta pelo Continuar).
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		var pausar := _jogando()
		_soltar_tudo()
		if pausar:
			_evento("pausar")


func _vibrar(ms: int) -> void:
	if _tem_toque and ControlesToque.vibracao:
		Input.vibrate_handheld(ms)


func _ao_quebrar_bloco(_pos: Vector3i, _id: int) -> void:
	if _jogando():
		_vibrar(30)
