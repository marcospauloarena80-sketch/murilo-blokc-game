class_name ControlesToqueScreen
extends CanvasLayer
## Tela "Controles de toque" (ADR-051): joystick flutuante, fixo ou setas
## (D-pad), sensibilidade da câmera, tamanho e opacidade dos botões, inverter Y,
## mão esquerda, vibração, ajudas na tela e Restaurar padrão. Cada mudança grava
## em ControlesToque e salva na hora; os TouchControls e o Hud se rearrumam pela
## `versao`. Aberta das Opções ou do menu do toque; dentro do jogo entra na pilha.

const ID_TELA: String = "controles_toque"
const NOMES_MODOS: Dictionary = {"flutuante": "Flutuante", "fixo": "Fixo", "dpad": "Setas"}

## Arquivo onde as preferências são gravadas; os testes apontam para um próprio.
var caminho_cfg: String = ControlesToque.CAMINHO_PADRAO

var _aberta: bool = false
var _dentro_do_jogo: bool = false
var _botoes_modo: Dictionary = {}
var _sliders: Dictionary = {}
var _caixas: Dictionary = {}


func _init() -> void:
	name = "ControlesToqueScreen"
	layer = 3
	visible = false


func _ready() -> void:
	var fundo := ColorRect.new()
	fundo.name = "Control"
	fundo.color = Color(0, 0, 0, 0.6)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var rolagem := ScrollContainer.new()
	rolagem.name = "Rolagem"
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado: String in ["left", "right", "top", "bottom"]:
		rolagem.set("offset_" + lado, 12.0 if lado in ["left", "top"] else -12.0)
	fundo.add_child(rolagem)
	var centro := CenterContainer.new()
	centro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.add_child(centro)
	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override(
		"panel", EstiloBloco.caixa(Color(0.08, 0.1, 0.16, 0.96), EstiloBloco.COR_BORDA)
	)
	centro.add_child(painel)
	var margem := MarginContainer.new()
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 14)
	painel.add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.name = "VBox"
	coluna.custom_minimum_size.x = 300
	coluna.add_theme_constant_override("separation", 6)
	margem.add_child(coluna)
	_rotulo(coluna, "Controles de toque", 22).add_theme_color_override(
		"font_color", EstiloBloco.COR_BORDA
	)
	_rotulo(coluna, "Joystick", 16)
	var modos := HBoxContainer.new()
	modos.add_theme_constant_override("separation", 6)
	coluna.add_child(modos)
	for modo: String in ControlesToque.MODOS:
		var botao := _botao(modos, NOMES_MODOS[modo])
		botao.toggle_mode = true
		botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		botao.pressed.connect(_mudar.bind("modo", modo))
		_botoes_modo[modo] = botao
	_slider(
		coluna,
		"sensibilidade",
		"Sensibilidade da câmera",
		ControlesToque.SENSIBILIDADE_MIN,
		ControlesToque.SENSIBILIDADE_MAX
	)
	_slider(
		coluna,
		"tamanho",
		"Tamanho dos botões",
		ControlesToque.TAMANHO_MIN,
		ControlesToque.TAMANHO_MAX
	)
	_slider(
		coluna,
		"opacidade",
		"Opacidade dos botões",
		ControlesToque.OPACIDADE_MIN,
		ControlesToque.OPACIDADE_MAX
	)
	_caixa(coluna, "inverter_y", "Inverter olhar para cima/baixo")
	_caixa(coluna, "mao_esquerda", "Joystick na direita (mão esquerda)")
	_caixa(coluna, "vibracao", "Vibrar ao tocar")
	_caixa(coluna, "ajudas", "Mostrar ajudas (nome do alvo, Voando)")
	var restaurar := _botao(coluna, "Restaurar padrão")
	restaurar.name = "BotaoRestaurar"
	restaurar.pressed.connect(_restaurar)
	var voltar := _botao(coluna, "Voltar")
	voltar.name = "BotaoVoltar"
	voltar.pressed.connect(fechar)


func _rotulo(pai: Node, texto: String, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", tamanho)
	pai.add_child(rotulo)
	return rotulo


func _botao(pai: Node, texto: String) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = Vector2(0, 44)
	botao.add_theme_font_size_override("font_size", 16)
	EstiloBloco.aplicar(botao)
	pai.add_child(botao)
	return botao


func _slider(pai: Node, chave: String, texto: String, minimo: float, maximo: float) -> void:
	_rotulo(pai, texto, 15)
	var slider := HSlider.new()
	slider.name = "Slider_" + chave
	slider.min_value = minimo
	slider.max_value = maximo
	slider.step = (maximo - minimo) / 20.0
	slider.custom_minimum_size = Vector2(0, 32)
	slider.value_changed.connect(_mudar_valor.bind(chave))
	pai.add_child(slider)
	_sliders[chave] = slider


func _caixa(pai: Node, chave: String, texto: String) -> void:
	var caixa := CheckButton.new()
	caixa.name = "Caixa_" + chave
	caixa.text = texto
	caixa.custom_minimum_size = Vector2(0, 40)
	caixa.add_theme_font_size_override("font_size", 15)
	caixa.focus_mode = Control.FOCUS_NONE
	caixa.toggled.connect(_mudar_valor.bind(chave))
	pai.add_child(caixa)
	_caixas[chave] = caixa


func abrir() -> void:
	_aberta = true
	_dentro_do_jogo = GameState.current_state != GameState.State.MENU
	_refletir()
	visible = true
	if _dentro_do_jogo:
		GameState.abrir_tela(ID_TELA)


func fechar() -> void:
	if not _aberta:
		return
	_aberta = false
	visible = false
	if _dentro_do_jogo:
		GameState.fechar_tela(ID_TELA)


func aberta() -> bool:
	return _aberta


## Mostra os valores atuais sem disparar sinal (refletir não é mudar).
func _refletir() -> void:
	for modo: String in _botoes_modo:
		(_botoes_modo[modo] as Button).set_pressed_no_signal(modo == ControlesToque.modo)
	for chave: String in _sliders:
		(_sliders[chave] as HSlider).set_value_no_signal(float(ControlesToque.valor(chave)))
	for chave: String in _caixas:
		(_caixas[chave] as CheckButton).set_pressed_no_signal(bool(ControlesToque.valor(chave)))


func _mudar_valor(valor: Variant, chave: String) -> void:
	_mudar(chave, valor)


func _mudar(chave: String, valor: Variant) -> void:
	ControlesToque.definir(chave, valor)
	ControlesToque.salvar(caminho_cfg)
	_refletir()


func _restaurar() -> void:
	ControlesToque.restaurar_padrao()
	ControlesToque.salvar(caminho_cfg)
	_refletir()


func _unhandled_input(event: InputEvent) -> void:
	if _aberta and event.is_action_pressed("pausar"):
		fechar()
		get_viewport().set_input_as_handled()
