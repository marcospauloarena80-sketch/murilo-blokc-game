class_name InventoryScreen
extends CanvasLayer
## Tela de mochila + craft. Toggle pela ação "inventario". Pausa o jogo
## (reaproveita GameState.PAUSED) enquanto aberta. Ver docs/02-ARQUITETURA.md §4.5.

const LADO_ICONE_RECEITA: int = 20
const MARGEM_TELA: float = 8.0

## Só testes: finge tela de toque no ambiente headless.
var forcar_toque: bool = false

var _botoes_mochila: Array[Button] = []
var _slots_mochila: Array[SlotItem] = []
var _aberto: bool = false
var _info: Label
var _motivo: Label
var _receita_escolhida: RecipeDef

@onready var _grid_mochila: GridContainer = $Control/Painel/Margem/VBox/GridMochila
@onready var _lista_receitas: VBoxContainer = $Control/Painel/Margem/VBox/ListaReceitas
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/BotaoFechar


func _ready() -> void:
	visible = false

	for i in range(24):
		var botao := Button.new()
		botao.custom_minimum_size = Vector2(56, 44)
		botao.theme_type_variation = &"Slot"
		botao.pressed.connect(_ao_clicar_slot_mochila.bind(i))
		_grid_mochila.add_child(botao)
		_botoes_mochila.append(botao)
		_slots_mochila.append(SlotItem.decorar(botao))

	for receita: RecipeDef in RecipeRegistry.todas():
		_criar_linha_receita(receita)

	_botao_fechar.pressed.connect(_fechar)
	_criar_organizacao()
	_preparar_rolagem()
	_criar_motivo()
	_decorar()
	if _toque():
		_preparar_toque()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventario"):
		if _aberto:
			_fechar()
		elif GameState.current_state == GameState.State.PLAYING:
			_abrir()


func _abrir() -> void:
	_aberto = true
	visible = true
	GameState.abrir_tela("inventario")
	_caber_na_tela()
	_atualizar()
	EstiloMurilo.entrar($Control/Painel)


func _fechar() -> void:
	_aberto = false
	visible = false
	GameState.fechar_tela("inventario")


## Botão Organizar e a linha de informação do item sob o mouse (ADR-043).
func _criar_organizacao() -> void:
	var organizar := Button.new()
	organizar.name = "BotaoOrganizar"
	organizar.text = "Organizar mochila (por categoria)"
	organizar.pressed.connect(organizar_mochila)
	_grid_mochila.get_parent().add_child(organizar)
	_grid_mochila.get_parent().move_child(organizar, _grid_mochila.get_index() + 1)
	_info = Label.new()
	_info.name = "InfoItem"
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(0, 36)
	_info.add_theme_font_size_override("font_size", 13)
	_info.text = "Passe o mouse num item para ver para que serve. Clique leva para a barra."
	_grid_mochila.get_parent().add_child(_info)
	_grid_mochila.get_parent().move_child(_info, organizar.get_index() + 1)
	for i in range(_botoes_mochila.size()):
		_botoes_mochila[i].mouse_entered.connect(_mostrar_info.bind(i))


func _toque() -> bool:
	return forcar_toque or DisplayServer.is_touchscreen_available()


## Celular (ADR-051) e desktop (auditoria QA, 03/nov/2026): a lista de receitas
## passava da tela e escondia a mochila e o Fechar. A mochila e as receitas
## rolam juntas dentro do painel, que se ajusta à tela, e o Fechar fica sempre
## embaixo.
func _preparar_rolagem() -> void:
	var vbox := _botao_fechar.get_parent()
	var rolagem := ScrollContainer.new()
	rolagem.name = "RolagemReceitas"
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var conteudo := VBoxContainer.new()
	conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conteudo.add_theme_constant_override("separation", 8)
	rolagem.add_child(conteudo)
	for filho: Node in vbox.get_children():
		if filho != _botao_fechar:
			filho.reparent(conteudo)
	vbox.add_child(rolagem)
	vbox.move_child(rolagem, 0)
	get_viewport().size_changed.connect(_caber_na_tela)


## Auditoria QA-006: receita cinza não dizia por quê. Linha fixa acima do
## Fechar (fora da rolagem, sempre à vista) com o motivo da receita tocada ou
## sob o mouse — dica de mouse não existe no celular.
func _criar_motivo() -> void:
	_motivo = Label.new()
	_motivo.name = "MotivoReceita"
	_motivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_motivo.add_theme_font_size_override("font_size", 13)
	_motivo.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	var verbo := "Toque" if _toque() else "Clique ou passe o mouse"
	_motivo.text = "Receita cinza? %s nela para ver o que falta." % verbo
	_botao_fechar.get_parent().add_child(_motivo)
	_botao_fechar.get_parent().move_child(_motivo, _botao_fechar.get_index())


## O que impede a receita: missão, insígnia e depois o que falta no inventário.
static func motivo_bloqueio(receita: RecipeDef) -> String:
	if GameState.pode_craftar(receita):
		return ""
	if receita.requer_quest != "" and not GameState.quests_concluidas.has(receita.requer_quest):
		var quest := QuestRegistry.get_quest(receita.requer_quest)
		return "Libera na missão %s" % (quest.nome if quest != null else receita.requer_quest)
	if receita.requer_insignia != "" and not GameState.tem_insignia(receita.requer_insignia):
		return "Precisa da %s" % ArenaRegistry.nome_da_insignia(receita.requer_insignia)
	return CraftService.motivo_em(
		GameState.inventario_mochila,
		GameState.inventario_hotbar,
		receita,
		GameState.tem_bancada(),
		GameState.tem_fornalha()
	)


func _escolher_receita(receita: RecipeDef) -> void:
	_receita_escolhida = receita
	_mostrar_motivo()


func _ao_tocar_receita(evento: InputEvent, receita: RecipeDef) -> void:
	## Botão desabilitado não emite pressed, mas recebe gui_input.
	var apertou := evento is InputEventMouseButton or evento is InputEventScreenTouch
	if apertou and evento.is_pressed():
		_escolher_receita(receita)


func _mostrar_motivo() -> void:
	if _receita_escolhida == null:
		return
	var motivo := motivo_bloqueio(_receita_escolhida)
	if motivo == "":
		motivo = "pronta para craftar"
	_motivo.text = "%s: %s" % [_receita_escolhida.nome, motivo]


## No toque os textos falam de tocar, as receitas quebram linha e o Fechar
## cresce para o dedo.
func _preparar_toque() -> void:
	var conteudo: Node = find_child("RolagemReceitas", true, false).get_child(0)
	for linha: Node in _lista_receitas.get_children():
		var rotulo: Label = linha.get_child(1)
		rotulo.custom_minimum_size = Vector2.ZERO
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var titulo: Label = conteudo.get_node("TituloMochila")
	titulo.text = "Mochila (toque para levar para a barra)"
	titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(conteudo.get_node("BotaoOrganizar") as Button).text = "Organizar mochila"
	_info.text = "Toque num item para levar para a barra."
	_botao_fechar.custom_minimum_size = Vector2(0, 48)


func _caber_na_tela() -> void:
	var tela := get_viewport().get_visible_rect().size
	var painel: Control = $Control/Painel
	var largura := minf(440.0, tela.x - 2.0 * MARGEM_TELA)
	var altura := tela.y - 2.0 * MARGEM_TELA
	painel.offset_left = -largura / 2.0
	painel.offset_right = largura / 2.0
	painel.offset_top = -altura / 2.0
	painel.offset_bottom = altura / 2.0
	if _toque():
		## Bordas do painel e barra de rolagem ~72; cada coluna 56 + 4 de separação.
		_grid_mochila.columns = clampi(int((largura - 72.0 + 4.0) / 60.0), 3, 6)


func organizar_mochila() -> void:
	Bolsa.organizar(GameState.inventario_mochila)
	_atualizar()


static func texto_info(item_id: String, quantidade: int) -> String:
	var def := ItemRegistry.get_item(item_id)
	if def == null:
		return ""
	return (
		"%s ×%d · %s · %s — %s"
		% [def.nome, quantidade, def.categoria(), def.raridade, def.descricao_completa()]
	)


func _mostrar_info(indice: int) -> void:
	var item_id := GameState.inventario_mochila.get_item_id(indice)
	if item_id != "":
		_info.text = texto_info(item_id, GameState.inventario_mochila.get_quantidade(indice))


func _ao_clicar_slot_mochila(indice: int) -> void:
	GameState.mover_para_hotbar(indice)
	_atualizar()


func _criar_linha_receita(receita: RecipeDef) -> void:
	## "[ícone] Nome   3x [ícone] 2x [ícone]   Craftar" — o botão é sempre o
	## último filho (ver _atualizar).
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	linha.draw.connect(_desenhar_cartao.bind(linha))
	linha.add_child(SlotItem.icone_solto(receita.resultado_id, LADO_ICONE_RECEITA))
	var rotulo := Label.new()
	rotulo.custom_minimum_size = Vector2(150, 0)
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotulo.text = receita.nome
	linha.add_child(rotulo)
	for ingrediente_id: String in receita.ingredientes:
		var quantidade := Label.new()
		quantidade.text = "%dx" % int(receita.ingredientes[ingrediente_id])
		linha.add_child(quantidade)
		linha.add_child(SlotItem.icone_solto(ingrediente_id, LADO_ICONE_RECEITA))
	var botao := Button.new()
	botao.text = "Craftar"
	botao.theme_type_variation = &"BotaoPrimario"
	botao.add_theme_font_size_override("font_size", 14)
	botao.pressed.connect(_ao_craftar.bind(receita))
	botao.mouse_entered.connect(_escolher_receita.bind(receita))
	botao.gui_input.connect(_ao_tocar_receita.bind(receita))
	linha.gui_input.connect(_ao_tocar_receita.bind(receita))
	linha.add_child(botao)
	_lista_receitas.add_child(linha)


## Acabamento (UI-DETALHE, 08/nov): placa de madeira com ícone no topo, fundo
## do mundo desfocado, títulos com hierarquia e fio dourado antes das receitas.
## A estrutura que os testes leem (títulos, grade, linhas) não muda.
func _decorar() -> void:
	EstiloMurilo.desfocar_fundo($Control as ColorRect, 0.5)
	var vbox := _botao_fechar.get_parent()
	var placa := EstiloMurilo.cabecalho("Mochila", "mochila")
	vbox.add_child(placa)
	vbox.move_child(placa, 0)
	## Rótulo com quebra de linha precisa de largura (senão vira uma letra por linha).
	(placa.get_node("Linha/Texto") as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var conteudo: Node = find_child("RolagemReceitas", true, false).get_child(0)
	var titulo: Label = conteudo.get_node("TituloMochila")
	titulo.theme_type_variation = &"Legenda"
	var titulo_receitas: Label = conteudo.get_node("TituloReceitas")
	titulo_receitas.theme_type_variation = &"Subtitulo"
	var separador := EstiloMurilo.separador()
	conteudo.add_child(separador)
	conteudo.move_child(separador, titulo_receitas.get_index())
	_info.theme_type_variation = &"Legenda"
	_lista_receitas.add_theme_constant_override("separation", 10)


## Cartão atrás de cada linha de receita (a linha continua um HBoxContainer).
func _desenhar_cartao(linha: Control) -> void:
	var estilo := linha.get_theme_stylebox("panel", "Cartao")
	if estilo != null:
		linha.draw_style_box(estilo, Rect2(Vector2(-6, -4), linha.size + Vector2(12, 8)))


func _ao_craftar(receita: RecipeDef) -> void:
	## Ingredientes contam hotbar + mochila (Ciclo 6, 6E).
	var sucesso := GameState.craftar(receita)
	if sucesso:
		EventBus.recipe_crafted.emit(receita.id)
	_atualizar()


func _process(_delta: float) -> void:
	if visible:
		_atualizar()


func _atualizar() -> void:
	for i in range(24):
		var item_id := GameState.inventario_mochila.get_item_id(i)
		var quantidade := GameState.inventario_mochila.get_quantidade(i)
		_slots_mochila[i].mostrar(item_id, quantidade)
		_botoes_mochila[i].tooltip_text = texto_info(item_id, quantidade)

	var receitas: Array[RecipeDef] = RecipeRegistry.todas()
	for i in range(_lista_receitas.get_child_count()):
		var linha: HBoxContainer = _lista_receitas.get_child(i)
		var receita: RecipeDef = receitas[i]
		var botao_craftar: Button = linha.get_child(linha.get_child_count() - 1)
		botao_craftar.disabled = not GameState.pode_craftar(receita)
	_mostrar_motivo()
