class_name DialogueScreen
extends CanvasLayer
## Tela de diálogo (F9): linhas sequenciais + escolha ocasional de aceitar/
## recusar missão. Abre via EventBus.dialogue_started. Ver docs/01-GDD.md §12
## e docs/07-DECISOES.md ADR-022.
## UI-DETALHE (08/nov): caixa larga embaixo da tela (estilo dos jogos de
## Pokémon), placa de madeira com o nome do NPC, texto maior, seta piscando
## quando há mais falas e botões em bloco (Aceitar/Desafiar em verde).

const LARGURA_MAX_CAIXA: float = 820.0

var _npc_def: NpcDef
var _indice_linha: int = 0
var _aberto: bool = false
## Aceitar a missão nova descartaria progresso da atual: pede o segundo toque.
var _confirmando_substituicao: bool = false
var _botao_loja: Button
var _seta: Label
var _tween_seta: Tween

@onready var _label_nome: Label = $Control/Painel/Margem/VBox/LabelNome
@onready var _label_texto: Label = $Control/Painel/Margem/VBox/LabelTexto
@onready var _botao_avancar: Button = $Control/Painel/Margem/VBox/Acoes/BotaoAvancar
@onready var _botao_aceitar: Button = $Control/Painel/Margem/VBox/Acoes/BotaoAceitar
@onready var _botao_recusar: Button = $Control/Painel/Margem/VBox/Acoes/BotaoRecusar
@onready var _botao_laboratorio: Button = $Control/Painel/Margem/VBox/Acoes/BotaoLaboratorio
@onready var _botao_caderno: Button = $Control/Painel/Margem/VBox/Acoes/BotaoCaderno
@onready var _botao_trocar: Button = $Control/Painel/Margem/VBox/Acoes/BotaoTrocar
@onready var _botao_desafiar: Button = $Control/Painel/Margem/VBox/Acoes/BotaoDesafiar
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/Acoes/BotaoFechar


func _ready() -> void:
	visible = false
	_botao_avancar.pressed.connect(_ao_avancar)
	_botao_aceitar.pressed.connect(_ao_aceitar_quest)
	_botao_recusar.pressed.connect(_ao_recusar_quest)
	_botao_laboratorio.pressed.connect(_ao_abrir_laboratorio)
	_botao_caderno.pressed.connect(_ao_abrir_caderno)
	_botao_trocar.pressed.connect(_ao_trocar)
	_botao_desafiar.pressed.connect(_ao_desafiar)
	_botao_fechar.pressed.connect(_fechar)
	_botao_loja = Button.new()
	_botao_loja.name = "BotaoLoja"
	_botao_loja.text = "Loja"
	_botao_loja.visible = false
	_botao_loja.pressed.connect(_ao_abrir_loja)
	_botao_fechar.get_parent().add_child(_botao_loja)
	_botao_fechar.get_parent().move_child(_botao_loja, _botao_fechar.get_index())
	EventBus.dialogue_started.connect(_abrir)
	_vestir()


func _vestir() -> void:
	EstiloMurilo.desfocar_fundo($Control as ColorRect, 0.3)
	var painel := $Control/Painel as PanelContainer
	painel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	painel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var vbox := _label_nome.get_parent() as VBoxContainer
	## Nome numa plaquinha de madeira com balão (o mesmo Label, só muda de pai).
	var placa := PanelContainer.new()
	placa.name = "PlacaNome"
	placa.theme_type_variation = &"Cabecalho"
	placa.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	vbox.add_child(placa)
	vbox.move_child(placa, 0)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	placa.add_child(linha)
	linha.add_child(EstiloMurilo.imagem(EstiloMurilo.icone("balao"), 20.0))
	_label_nome.reparent(linha)
	_label_nome.theme_type_variation = &"Subtitulo"
	_label_nome.add_theme_color_override("font_color", EstiloMurilo.CREME)
	_label_texto.add_theme_font_size_override("font_size", 20)
	_label_texto.custom_minimum_size.y = 56.0
	(_botao_avancar.get_parent() as HBoxContainer).alignment = BoxContainer.ALIGNMENT_END
	(_botao_avancar.get_parent() as HBoxContainer).add_theme_constant_override("separation", 8)
	_botao_avancar.icon = EstiloMurilo.icone("jogar")
	_botao_avancar.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for botao: Button in [_botao_aceitar, _botao_desafiar]:
		botao.theme_type_variation = &"BotaoPrimario"
	_botao_recusar.theme_type_variation = &"BotaoPerigo"
	_seta = Label.new()
	_seta.name = "SetaMais"
	_seta.text = "»"
	_seta.add_theme_color_override("font_color", EstiloMurilo.OURO)
	_seta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	## Filho do texto (Label não é contêiner): fica preso no canto de baixo.
	_label_texto.add_child(_seta)
	_seta.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE)
	get_viewport().size_changed.connect(_ajustar_caixa)
	_ajustar_caixa()


## Caixa centrada embaixo: largura da tela menos margens, até LARGURA_MAX_CAIXA.
func _ajustar_caixa() -> void:
	if not is_inside_tree():
		return
	var tela := get_viewport().get_visible_rect().size
	var largura := minf(LARGURA_MAX_CAIXA, tela.x - 24.0)
	var painel := $Control/Painel as PanelContainer
	painel.offset_left = -largura / 2.0
	painel.offset_right = largura / 2.0
	painel.offset_bottom = -12.0
	painel.offset_top = painel.offset_bottom - 10.0


func _unhandled_input(event: InputEvent) -> void:
	if _aberto and event.is_action_pressed("pausar"):
		_fechar()
		get_viewport().set_input_as_handled()


func _abrir(npc: Npc) -> void:
	_npc_def = npc.def
	_indice_linha = 0
	_confirmando_substituicao = false
	_aberto = true
	visible = true
	GameState.abrir_tela("dialogo")
	if _npc_def.cura_ao_interagir:
		GameState.curar_no_refugio()
	_atualizar()
	_ajustar_caixa()
	EstiloMurilo.entrar($Control/Painel as Control)


func _fechar() -> void:
	_aberto = false
	_confirmando_substituicao = false
	visible = false
	_npc_def = null
	GameState.fechar_tela("dialogo")
	EventBus.dialogue_ended.emit()


func _ao_avancar() -> void:
	_indice_linha += 1
	_atualizar()


func _oferece_quest_pendente() -> bool:
	if _npc_def == null or _npc_def.oferece_quest_id == "":
		return false
	if GameState.quests_concluidas.has(_npc_def.oferece_quest_id):
		return false
	if GameState.quest_atual_id == _npc_def.oferece_quest_id:
		return false
	return QuestRegistry.liberada(_npc_def.oferece_quest_id)


func _ao_aceitar_quest() -> void:
	if (
		not _confirmando_substituicao
		and SubstituicaoQuest.exige_confirmacao(
			GameState.quest_atual(), GameState.progresso_quest_atual
		)
	):
		_confirmando_substituicao = true  ## 1º toque: só pergunta, nada muda
		_atualizar()
		return
	GameState.iniciar_quest(_npc_def.oferece_quest_id)
	_fechar()


func _ao_recusar_quest() -> void:
	if _confirmando_substituicao:
		_confirmando_substituicao = false  ## cancelar: a missão atual segue intacta
		_atualizar()
		return
	_fechar()


func _ao_abrir_laboratorio() -> void:
	EventBus.laboratorio_requested.emit()
	_fechar()


func _ao_abrir_loja() -> void:
	EventBus.loja_requested.emit(_npc_def.nome_da_loja)
	_fechar()


func _ao_abrir_caderno() -> void:
	EventBus.caderno_requested.emit()
	_fechar()


func _arena_disponivel() -> bool:
	if _npc_def == null or _npc_def.abre_arena == "":
		return false
	if not GameState.tem_cubelin_disponivel():
		return false  ## E0-4: ninguém em condições de lutar
	if Campanha.eh_arena_de_campanha(_npc_def.abre_arena):
		return _motivo_bloqueio_campanha(_npc_def.abre_arena) == ""
	var arena := ArenaRegistry.get_arena(_npc_def.abre_arena)
	if arena.requer_todas_insignias:
		return GameState.insignias_conquistadas.size() >= ArenaRegistry.ids_com_insignia().size()
	if not arena.da_insignia:
		return Treinadores.revanche_liberada(arena.arena_id)
	return true


func _texto_bloqueio() -> String:
	if not GameState.tem_cubelin_disponivel():
		return "Seus Pokémon precisam descansar antes de um desafio."
	if Campanha.eh_arena_de_campanha(_npc_def.abre_arena):
		return _motivo_bloqueio_campanha(_npc_def.abre_arena)
	var arena := ArenaRegistry.get_arena(_npc_def.abre_arena)
	if arena != null and arena.requer_todas_insignias:
		return "Volte quando tiver conquistado todas as insígnias."
	if arena != null and not arena.da_insignia:
		return "Volte amanhã."
	return "Volte quando tiver conquistado todas as insígnias."


## Ginásio físico (ADR-043): mesmas regras da tela de Ginásios. "" = liberado.
static func _motivo_bloqueio_campanha(arena_id: String) -> String:
	var campanha := GameState.campanha
	if arena_id.begins_with(Campanha.PREFIXO_GINASIO):
		var tipo := arena_id.trim_prefix(Campanha.PREFIXO_GINASIO)
		if GinasiosScreen.pode_desafiar_lider(tipo):
			return ""
		var motivo := campanha.motivo_bloqueio(tipo)
		return motivo if motivo != "" else "A arena ainda não está aberta."
	var id := arena_id.trim_prefix(Campanha.PREFIXO_INTERMEDIARIO)
	if campanha.intermediarios_vencidos.has(id):
		return ""
	return campanha.motivo_intermediario(id)


func _ao_desafiar() -> void:
	EventBus.arena_challenge_started.emit(_npc_def.abre_arena)
	_fechar()


func _pode_trocar() -> bool:
	if _npc_def == null or _npc_def.troca_pede_item == "":
		return false
	var quantidade := (
		GameState.inventario_hotbar.contar(_npc_def.troca_pede_item)
		+ GameState.inventario_mochila.contar(_npc_def.troca_pede_item)
	)
	return quantidade >= _npc_def.troca_pede_quantidade


func _ao_trocar() -> void:
	if not _pode_trocar():
		return
	var restante := _npc_def.troca_pede_quantidade
	restante -= _consumir_ate(_npc_def.troca_pede_item, restante)
	if restante > 0:
		return
	LootSpawner.entregar_premio(_npc_def.troca_oferece_item, _npc_def.troca_oferece_quantidade)
	_atualizar()


func _consumir_ate(item_id: String, quantidade: int) -> int:
	var disponivel_hotbar: int = min(quantidade, GameState.inventario_hotbar.contar(item_id))
	if disponivel_hotbar > 0:
		GameState.inventario_hotbar.remover(item_id, disponivel_hotbar)
	var restante := quantidade - disponivel_hotbar
	var disponivel_mochila: int = min(restante, GameState.inventario_mochila.contar(item_id))
	if disponivel_mochila > 0:
		GameState.inventario_mochila.remover(item_id, disponivel_mochila)
	return disponivel_hotbar + disponivel_mochila


static func _nome_do_item(item_id: String) -> String:
	var def := ItemRegistry.get_item(item_id)
	return def.nome if def != null else item_id


func _atualizar() -> void:
	if _npc_def == null:
		return

	_label_nome.text = _npc_def.nome
	var fim_das_linhas := _indice_linha >= _npc_def.linhas_dialogo.size()
	var mostra_oferta := fim_das_linhas and _oferece_quest_pendente()
	var mostra_laboratorio := fim_das_linhas and not mostra_oferta and _npc_def.abre_laboratorio
	var mostra_troca := fim_das_linhas and not mostra_oferta and _npc_def.troca_pede_item != ""
	var eh_guardiao := _npc_def.abre_arena != ""
	## A oferta de missão é opcional: não esconde o Desafiar (aceitar, recusar ou
	## ignorar a missão não muda se o jogador pode lutar).
	var mostra_desafio := (
		fim_das_linhas and eh_guardiao and _arena_disponivel() and not _confirmando_substituicao
	)
	var mostra_bloqueado := (
		fim_das_linhas and not mostra_oferta and eh_guardiao and not _arena_disponivel()
	)

	if not fim_das_linhas:
		_label_texto.text = _npc_def.linhas_dialogo[_indice_linha]
	elif mostra_oferta:
		## O jogador precisa saber o que está aceitando (antes era só
		## "Aceita esta missão?", achado jogando, ADR-027).
		var oferta := QuestRegistry.get_quest(_npc_def.oferece_quest_id)
		_label_texto.text = (
			"%s: %s\nAceita esta missão?" % [oferta.nome, oferta.descricao]
			if oferta != null
			else "Aceita esta missão?"
		)
		if _confirmando_substituicao:
			_label_texto.text = SubstituicaoQuest.texto_confirmacao(
				GameState.quest_atual(), GameState.progresso_quest_atual, oferta
			)
		elif eh_guardiao and not _arena_disponivel():
			_label_texto.text += "\n(" + _texto_bloqueio() + ")"
	elif mostra_troca:
		_label_texto.text = (
			"Troco %s ×%d por %s ×%d."
			% [
				_nome_do_item(_npc_def.troca_pede_item),
				_npc_def.troca_pede_quantidade,
				_nome_do_item(_npc_def.troca_oferece_item),
				_npc_def.troca_oferece_quantidade
			]
		)
	elif mostra_bloqueado:
		_label_texto.text = _texto_bloqueio()
	elif not _npc_def.linhas_dialogo.is_empty():
		## Auditoria QA-010: a última página ficava vazia, só com os botões.
		_label_texto.text = _npc_def.linhas_dialogo[-1]
	else:
		_label_texto.text = ""

	_botao_avancar.visible = not fim_das_linhas
	_piscar_seta(not fim_das_linhas)
	_botao_aceitar.visible = mostra_oferta
	_botao_aceitar.text = "Substituir" if _confirmando_substituicao else "Aceitar"
	_botao_recusar.visible = mostra_oferta
	_botao_recusar.text = "Cancelar" if _confirmando_substituicao else "Recusar"
	_botao_laboratorio.visible = mostra_laboratorio
	_botao_caderno.visible = mostra_laboratorio
	_botao_loja.visible = fim_das_linhas and not mostra_oferta and _npc_def.abre_loja
	_botao_trocar.visible = mostra_troca
	_botao_trocar.disabled = not _pode_trocar()
	_botao_desafiar.visible = mostra_desafio
	_botao_fechar.visible = fim_das_linhas and not mostra_oferta
	_focar_botao_principal()


## Auditoria QA-002: sem foco o Enter e o Espaço não faziam nada. Na
## confirmação de substituir o foco fica no Cancelar, para Enter repetido não
## descartar a missão atual; o Desafiar nunca recebe foco sozinho.
func _focar_botao_principal() -> void:
	var principal: Button = null
	if _botao_avancar.visible:
		principal = _botao_avancar
	elif _botao_aceitar.visible:
		principal = _botao_recusar if _confirmando_substituicao else _botao_aceitar
	elif _botao_fechar.visible:
		principal = _botao_fechar
	if principal != null and principal.is_inside_tree():
		principal.grab_focus()


## Seta "tem mais" piscando no canto da caixa enquanto há falas pela frente.
func _piscar_seta(ligada: bool) -> void:
	if _seta == null:
		return
	if _tween_seta != null:
		_tween_seta.kill()
		_tween_seta = null
	_seta.visible = ligada
	if not ligada or not _seta.is_inside_tree():
		return
	_tween_seta = _seta.create_tween().set_loops()
	_tween_seta.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween_seta.tween_property(_seta, "modulate:a", 0.2, 0.45)
	_tween_seta.tween_property(_seta, "modulate:a", 1.0, 0.45)
