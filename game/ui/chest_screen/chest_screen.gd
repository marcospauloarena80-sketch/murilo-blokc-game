class_name ChestScreen
extends CanvasLayer
## Tela de baú: grid do baú + grid da mochila, clique move o stack inteiro pro
## outro lado. Abre via EventBus.chest_requested (F6).
## Ver docs/02-ARQUITETURA.md §4.5 e docs/07-DECISOES.md ADR-018.

const MARGEM_TELA: float = 8.0
const LADO_PAINEL: float = 520.0

var _botoes_bau: Array[Button] = []
var _botoes_mochila: Array[Button] = []
var _slots_bau: Array[SlotItem] = []
var _slots_mochila: Array[SlotItem] = []
var _aberto: bool = false
var _chave_bau: String = ""

@onready var _lados: BoxContainer = %Lados
@onready var _grid_bau: GridContainer = %GridBau
@onready var _grid_mochila: GridContainer = %GridMochila
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/BotaoFechar


func _ready() -> void:
	visible = false

	for i in range(24):
		var botao_bau := Button.new()
		botao_bau.custom_minimum_size = Vector2(56, 44)
		botao_bau.theme_type_variation = &"Slot"
		botao_bau.pressed.connect(_ao_clicar_bau.bind(i))
		_grid_bau.add_child(botao_bau)
		_botoes_bau.append(botao_bau)
		_slots_bau.append(SlotItem.decorar(botao_bau))

		var botao_mochila := Button.new()
		botao_mochila.custom_minimum_size = Vector2(56, 44)
		botao_mochila.theme_type_variation = &"Slot"
		botao_mochila.pressed.connect(_ao_clicar_mochila.bind(i))
		_grid_mochila.add_child(botao_mochila)
		_botoes_mochila.append(botao_mochila)
		_slots_mochila.append(SlotItem.decorar(botao_mochila))

	_botao_fechar.pressed.connect(_fechar)
	_decorar()
	EventBus.chest_requested.connect(_abrir)
	get_viewport().size_changed.connect(_caber_na_tela)
	## Os títulos quebram linha: a altura deles só fica certa depois que ganham
	## largura, então o painel é recalculado quando o mínimo do conteúdo muda.
	_lados.minimum_size_changed.connect(_caber_na_tela)


func _abrir(chave: String) -> void:
	_chave_bau = chave
	_aberto = true
	visible = true
	GameState.abrir_tela("bau")
	_caber_na_tela()
	_atualizar()
	EstiloMurilo.entrar($Control/Painel)


## Acabamento (UI-DETALHE, 08/nov): placa de madeira, fundo desfocado e
## títulos das colunas com ícone; os nós lidos pelos testes não mudam.
func _decorar() -> void:
	EstiloMurilo.desfocar_fundo($Control as ColorRect, 0.5)
	var vbox := _botao_fechar.get_parent()
	var placa := EstiloMurilo.cabecalho("Baú", "mochila")
	vbox.add_child(placa)
	vbox.move_child(placa, 0)
	## Rótulo com quebra de linha precisa de largura (senão vira uma letra por linha).
	(placa.get_node("Linha/Texto") as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for titulo: Label in [
		_grid_bau.get_parent().get_node("TituloBau"),
		_grid_mochila.get_parent().get_node("TituloMochila")
	]:
		titulo.theme_type_variation = &"Subtitulo"
		titulo.add_theme_font_size_override("font_size", 16)


func _fechar() -> void:
	_aberto = false
	visible = false
	_chave_bau = ""
	GameState.fechar_tela("bau")


func _ao_clicar_bau(indice: int) -> void:
	_mover_stack(GameState.obter_bau(_chave_bau), GameState.inventario_mochila, indice)
	_atualizar()


func _ao_clicar_mochila(indice: int) -> void:
	_mover_stack(GameState.inventario_mochila, GameState.obter_bau(_chave_bau), indice)
	_atualizar()


func _mover_stack(origem: InventoryModel, destino: InventoryModel, indice: int) -> void:
	var item_id: String = origem.get_item_id(indice)
	if item_id == "":
		return
	var quantidade: int = origem.get_quantidade(indice)
	var sobra: int = destino.adicionar(item_id, quantidade)
	var movido: int = quantidade - sobra
	if movido > 0:
		origem.remover(item_id, movido)


func _process(_delta: float) -> void:
	if visible:
		_atualizar()


func _atualizar() -> void:
	if _chave_bau == "":
		return
	_preencher_grid(_slots_bau, GameState.obter_bau(_chave_bau))
	_preencher_grid(_slots_mochila, GameState.inventario_mochila)


func _preencher_grid(slots: Array[SlotItem], inventario: InventoryModel) -> void:
	for i in range(24):
		slots[i].mostrar(inventario.get_item_id(i), inventario.get_quantidade(i))


## Auditoria do Ginásio Normal GN-02/GN-03 (05/nov/2026): o painel tinha 520×520
## fixos. No celular deitado o Fechar ficava abaixo da tela e o jogador ficava
## preso; em pé o painel saía cortado dos lados. Agora o painel cabe na tela, as
## grades rolam acima do Fechar e, em tela deitada e baixa, baú e mochila ficam
## lado a lado. No desktop continua 520 de largura, 6 colunas, um embaixo do outro.
func _caber_na_tela() -> void:
	var tela := get_viewport().get_visible_rect().size
	var livre := tela - Vector2.ONE * 2.0 * MARGEM_TELA
	var lado_a_lado := tela.x > tela.y and livre.y < LADO_PAINEL
	_lados.vertical = not lado_a_lado
	## Bordas do painel e barra de rolagem ~72; cada coluna 56 + 4 de separação.
	var largura_grade := minf(LADO_PAINEL, livre.x) - 72.0
	if lado_a_lado:
		largura_grade = (livre.x - 72.0) / 2.0
	var colunas := clampi(int((largura_grade + 4.0) / 60.0), 3, 6)
	_grid_bau.columns = colunas
	_grid_mochila.columns = colunas
	var painel: Control = $Control/Painel
	var minimo := painel.get_combined_minimum_size()
	var largura := minf(livre.x, maxf(LADO_PAINEL, minimo.x))
	var altura := minf(livre.y, minimo.y + _lados.get_combined_minimum_size().y)
	painel.offset_left = -largura / 2.0
	painel.offset_right = largura / 2.0
	painel.offset_top = -altura / 2.0
	painel.offset_bottom = altura / 2.0
