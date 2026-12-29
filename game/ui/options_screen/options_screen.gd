class_name OptionsScreen
extends CanvasLayer
## Tela de opções (Frente 6D): sensibilidade do mouse e volumes de Música/SFX.
## Cada slider grava em Opcoes, aplica nos buses e salva na hora. Aberta de
## dentro do jogo (pausa) entra na pilha de telas do GameState; no menu só
## aparece e some, sem mexer no estado. Com tela de toque ganha o botão
## "Controles de toque" (ADR-051), que abre a ControlesToqueScreen por cima.
## "Tela cheia" / "Sair da tela cheia" antes do Voltar (BotaoTelaCheia).
## UI-DETALHE (08/nov): placa de madeira, ícone em cada opção e o valor atual
## de cada barra num selo dourado à direita.
## Consolidação 2, D-006: botão "Controles" abre a lista de todas as teclas
## do teclado (só leitura: as teclas não mudam, R2.8).

const ID_TELA: String = "opcoes"

## Arquivo onde as opções são gravadas; os testes apontam pra um arquivo próprio.
var caminho_cfg: String = Opcoes.CAMINHO_PADRAO

var _aberta: bool = false
var _dentro_do_jogo: bool = false
var _controles_toque: ControlesToqueScreen
var _botao_controles_toque: Button
var _selos: Dictionary = {}  ## HSlider -> PanelContainer com o valor
var _botao_controles: Button
var _painel_controles: PanelContainer

@onready var _slider_sensibilidade: HSlider = $Control/Painel/Margem/VBox/SliderSensibilidade
@onready var _slider_musica: HSlider = $Control/Painel/Margem/VBox/SliderMusica
@onready var _slider_sfx: HSlider = $Control/Painel/Margem/VBox/SliderSFX
@onready var _botao_voltar: Button = $Control/Painel/Margem/VBox/BotaoVoltar


func _ready() -> void:
	visible = false
	_slider_sensibilidade.value_changed.connect(_ao_mudar_sensibilidade)
	_slider_musica.value_changed.connect(_ao_mudar_musica)
	_slider_sfx.value_changed.connect(_ao_mudar_sfx)
	_botao_voltar.pressed.connect(fechar)
	_controles_toque = ControlesToqueScreen.new()
	add_child(_controles_toque)
	_botao_controles_toque = Button.new()
	_botao_controles_toque.name = "BotaoControlesToque"
	_botao_controles_toque.text = "Controles de toque"
	_botao_controles_toque.visible = DisplayServer.is_touchscreen_available()
	_botao_controles_toque.pressed.connect(_controles_toque.abrir)
	_botao_voltar.add_sibling(_botao_controles_toque)
	_botao_voltar.get_parent().move_child(_botao_controles_toque, _botao_voltar.get_index())
	_criar_controles()
	var tela_cheia := BotaoTelaCheia.new()
	_botao_voltar.add_sibling(tela_cheia)
	_botao_voltar.get_parent().move_child(tela_cheia, _botao_voltar.get_index())
	_vestir()


## D-006: lista das teclas (ControlesTexto), para o painel e os testes.
static func texto_controles() -> String:
	return ControlesTexto.lista()


func _criar_controles() -> void:
	_botao_controles = Button.new()
	_botao_controles.name = "BotaoControles"
	_botao_controles.text = "Controles"
	_botao_controles.icon = EstiloMurilo.icone("mira")
	_botao_controles.pressed.connect(_alternar_controles)
	_botao_voltar.add_sibling(_botao_controles)
	_botao_voltar.get_parent().move_child(_botao_controles, _botao_voltar.get_index())
	_painel_controles = PanelContainer.new()
	_painel_controles.name = "PainelControles"
	_painel_controles.visible = false
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.08, 0.1, 0.16, 1.0)  ## opaco (H-004): a tela de Opções aparecia por trás
	fundo.border_color = EstiloMurilo.OURO
	fundo.set_border_width_all(3)
	fundo.set_corner_radius_all(6)
	fundo.set_content_margin_all(16)
	_painel_controles.add_theme_stylebox_override("panel", fundo)
	_painel_controles.set_anchors_preset(Control.PRESET_CENTER)
	_painel_controles.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_painel_controles.grow_vertical = Control.GROW_DIRECTION_BOTH
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	_painel_controles.add_child(coluna)
	var titulo := Label.new()
	titulo.text = "Controles do teclado"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 22)
	titulo.add_theme_color_override("font_color", EstiloMurilo.OURO)
	coluna.add_child(titulo)
	var lista := Label.new()
	lista.name = "Lista"
	lista.text = texto_controles()
	lista.add_theme_font_size_override("font_size", 15)
	lista.add_theme_color_override("font_color", EstiloMurilo.CREME)
	coluna.add_child(lista)
	var fechar_lista := Button.new()
	fechar_lista.name = "FecharControles"
	fechar_lista.text = "Fechar"
	fechar_lista.pressed.connect(_alternar_controles)
	coluna.add_child(fechar_lista)
	$Control.add_child(_painel_controles)


func _alternar_controles() -> void:
	_painel_controles.visible = not _painel_controles.visible
	if _painel_controles.visible:
		EstiloMurilo.entrar(_painel_controles)


func _vestir() -> void:
	var vbox := $Control/Painel/Margem/VBox
	EstiloMurilo.vestir_tela(
		$Control as ColorRect, vbox.get_node("Titulo") as Label, "engrenagem", 380.0
	)
	for par: Array in [
		["RotuloSensibilidade", _slider_sensibilidade, "mira"],
		["RotuloMusica", _slider_musica, "som"],
		["RotuloSFX", _slider_sfx, "som"],
	]:
		var rotulo := vbox.get_node(String(par[0])) as Label
		## Linha: ícone, rótulo (o mesmo nó, só muda de pai) e selo do valor.
		var linha := HBoxContainer.new()
		linha.name = "Linha" + String(par[0]).trim_prefix("Rotulo")
		linha.add_theme_constant_override("separation", 8)
		vbox.add_child(linha)
		vbox.move_child(linha, rotulo.get_index())
		linha.add_child(EstiloMurilo.imagem(EstiloMurilo.icone(par[2]), 20.0))
		rotulo.reparent(linha)
		rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var selo := EstiloMurilo.selo("", EstiloMurilo.OURO, "Valor")
		linha.add_child(selo)
		_selos[par[1]] = selo
		(par[1] as HSlider).value_changed.connect(_mostrar_valor.bind(par[1]).unbind(1))
	_botao_voltar.icon = EstiloMurilo.icone("porta")
	var sep := EstiloMurilo.separador()
	_slider_sfx.add_sibling(sep)


func _mostrar_valor(slider: HSlider) -> void:
	var selo := _selos.get(slider) as PanelContainer
	if selo == null:
		return
	var texto := ""
	if slider == _slider_sensibilidade:
		texto = (
			"%d%%"
			% roundi(
				100.0 * (slider.value - slider.min_value) / (slider.max_value - slider.min_value)
			)
		)
	else:
		texto = "%d dB" % roundi(slider.value)
	(selo.get_node("Texto") as Label).text = texto


func _unhandled_input(event: InputEvent) -> void:
	## Esc fecha só esta tela: marca o evento como tratado pra pausa (que vem
	## depois na ordem de input) não fechar junto.
	if _aberta and event.is_action_pressed("pausar") and not _controles_toque.aberta():
		if _painel_controles.visible:
			_painel_controles.visible = false
		else:
			fechar()
		get_viewport().set_input_as_handled()


func abrir() -> void:
	_aberta = true
	_dentro_do_jogo = GameState.current_state != GameState.State.MENU
	## Refletir o valor atual não é "mudar": sem sinal, não grava nada.
	_slider_sensibilidade.set_value_no_signal(Opcoes.sensibilidade)
	_slider_musica.set_value_no_signal(Opcoes.volume_musica_db)
	_slider_sfx.set_value_no_signal(Opcoes.volume_sfx_db)
	visible = true
	for slider: HSlider in _selos:
		_mostrar_valor(slider)
	EstiloMurilo.entrar($Control/Painel as Control)
	if _dentro_do_jogo:
		GameState.abrir_tela(ID_TELA)


func fechar() -> void:
	if not _aberta:
		return
	_aberta = false
	visible = false
	_painel_controles.visible = false
	if _dentro_do_jogo:
		GameState.fechar_tela(ID_TELA)


func _ao_mudar_sensibilidade(valor: float) -> void:
	Opcoes.sensibilidade = valor
	_aplicar_e_salvar()


func _ao_mudar_musica(valor: float) -> void:
	Opcoes.volume_musica_db = valor
	_aplicar_e_salvar()


func _ao_mudar_sfx(valor: float) -> void:
	Opcoes.volume_sfx_db = valor
	_aplicar_e_salvar()


func _aplicar_e_salvar() -> void:
	Opcoes.aplicar()
	Opcoes.salvar(caminho_cfg)
