class_name LaboratorioScreen
extends CanvasLayer
## Laboratório da Professora Lina (F9; ampliado no ADR-043): equipe e depósito
## em caixas, busca, filtros, ordenação, favoritos, detalhes com histórico,
## evolução por pedra/item e troca simulada — tudo com confirmação. As regras
## ficam em Armazenamento e Evolucao; a tela só mostra e encaminha.
## Abre via EventBus.laboratorio_requested.

const TAMANHO_MAX_APELIDO: int = 12
const ORDENS: Array[String] = [
	Armazenamento.ORDEM_NUMERO, Armazenamento.ORDEM_NOME, Armazenamento.ORDEM_NIVEL
]
const NOMES_ORDEM: Array[String] = ["Nº da Pokédex", "Nome", "Nível"]

var _aberto: bool = false
var _titulo: Label
var _grid_equipe: VBoxContainer
var _grid_deposito: VBoxContainer
var _busca: LineEdit
var _filtro_tipo: OptionButton
var _filtro_caixa: OptionButton
var _ordem: OptionButton
var _so_favoritos: CheckBox
var _so_evolui: CheckBox
var _detalhe: Label
var _acoes: HFlowContainer
var _mensagem: Label
var _editor_apelido: HBoxContainer
var _campo_apelido: LineEdit
var _confirmacao_soltar: HBoxContainer
var _confirmacao_acao: HBoxContainer
var _texto_confirmacao: Label
var _acao_pendente: Callable
var _alvo_apelido: CreatureInstance
var _selecionado: CreatureInstance
var _indice_soltar: int = -1


func _ready() -> void:
	visible = false
	layer = 10
	_montar()
	EventBus.laboratorio_requested.connect(_abrir)


func _abrir() -> void:
	_aberto = true
	visible = true
	_editor_apelido.visible = false
	_confirmacao_soltar.visible = false
	_confirmacao_acao.visible = false
	_mensagem.text = ""
	_selecionado = null
	GameState.abrir_tela("laboratorio")
	_atualizar()


func _fechar() -> void:
	_aberto = false
	visible = false
	GameState.fechar_tela("laboratorio")


# --- ações (índices como nos testes e na versão anterior) -------------------


func _ao_clicar_equipe(indice: int) -> void:
	if indice < 0 or indice >= GameState.equipe_cubelins.size():
		return
	_mensagem.text = Armazenamento.depositar(GameState.equipe_cubelins[indice])
	_atualizar()


func _ao_clicar_deposito(indice: int) -> void:
	if indice < 0 or indice >= GameState.deposito_cubelins.size():
		return
	_mensagem.text = Armazenamento.retirar(GameState.deposito_cubelins[indice])
	_atualizar()


func selecionar(instancia: CreatureInstance) -> void:
	_selecionado = instancia
	_confirmacao_acao.visible = false
	_atualizar_detalhe()


func alternar_favorito(instancia: CreatureInstance) -> void:
	instancia.favorito = not instancia.favorito
	_atualizar()


func alternar_bloqueio_evolucao(instancia: CreatureInstance) -> void:
	instancia.bloquear_evolucao = not instancia.bloquear_evolucao
	_mensagem.text = (
		"%s não vai evoluir ao subir de nível." % instancia.nome_exibido()
		if instancia.bloquear_evolucao
		else "%s volta a evoluir normalmente." % instancia.nome_exibido()
	)
	_atualizar()


func mudar_caixa(instancia: CreatureInstance, delta: int) -> void:
	var nova := posmod(instancia.caixa + delta, CreatureInstance.MAX_CAIXAS)
	_mensagem.text = Armazenamento.mover_para_caixa(instancia, nova)
	_atualizar()


## Pede confirmação antes de gastar a pedra/item.
func pedir_evolucao_por_item(instancia: CreatureInstance, item_id: String) -> void:
	var destino := instancia.evolucao_por_item(item_id)
	if destino == "":
		return
	_pedir_confirmacao(
		(
			"Usar %s em %s? Ele evolui para %s e a pedra é gasta."
			% [
				ItemRegistry.get_item(item_id).nome,
				instancia.nome_exibido(),
				CreatureRegistry.get_creature(destino).nome
			]
		),
		_confirmar_evolucao_por_item.bind(instancia, item_id)
	)


func _confirmar_evolucao_por_item(instancia: CreatureInstance, item_id: String) -> void:
	var antes := instancia.especie_def().nome
	if Evolucao.usar_item(instancia, item_id):
		_mensagem.text = "%s evoluiu para %s!" % [antes, instancia.especie_def().nome]
	_atualizar()


func pedir_troca(instancia: CreatureInstance) -> void:
	var troca := Evolucao.troca_possivel(instancia)
	if troca.is_empty():
		return
	var item := String(troca["item"])
	var segurando := (
		" segurando %s (o item é gasto)" % ItemRegistry.get_item(item).nome if item != "" else ""
	)
	_pedir_confirmacao(
		(
			"Troca simulada: %s vai até a Professora Lina%s e volta como %s. Confirmar?"
			% [
				instancia.nome_exibido(),
				segurando,
				CreatureRegistry.get_creature(troca["para"]).nome
			]
		),
		_confirmar_troca.bind(instancia)
	)


func _confirmar_troca(instancia: CreatureInstance) -> void:
	var antes := instancia.especie_def().nome
	if Evolucao.trocar(instancia):
		_mensagem.text = "Troca concluída: %s virou %s!" % [antes, instancia.especie_def().nome]
	_atualizar()


func _pedir_confirmacao(texto: String, acao: Callable) -> void:
	_texto_confirmacao.text = texto
	_acao_pendente = acao
	_confirmacao_acao.visible = true


func confirmar_acao() -> void:
	_confirmacao_acao.visible = false
	if _acao_pendente.is_valid():
		var acao := _acao_pendente
		_acao_pendente = Callable()
		acao.call()


func cancelar_acao() -> void:
	_confirmacao_acao.visible = false
	_acao_pendente = Callable()
	_mensagem.text = "Nada mudou."


# --- lista ------------------------------------------------------------------


func filtro_atual() -> Dictionary:
	var tipo := ""
	if _filtro_tipo.selected > 0:
		tipo = TabelaTipos.TIPOS[_filtro_tipo.selected - 1]
	return {
		"texto": _busca.text,
		"tipo": tipo,
		"caixa": _filtro_caixa.selected - 1,
		"favoritos": _so_favoritos.button_pressed,
		"evolui": _so_evolui.button_pressed,
		"ordem": ORDENS[maxi(0, _ordem.selected)],
	}


func _atualizar() -> void:
	for grade: VBoxContainer in [_grid_equipe, _grid_deposito]:
		for filho in grade.get_children():
			grade.remove_child(filho)
			filho.queue_free()
	var equipe := GameState.equipe_cubelins
	_titulo.text = (
		"Laboratório — Equipe %d/%d · Depósito %d"
		% [equipe.size(), GameState.MAX_EQUIPE, GameState.deposito_cubelins.size()]
	)
	for i in range(equipe.size()):
		var botao := Button.new()
		botao.text = "%s (equipe)" % _rotulo(equipe[i])
		botao.tooltip_text = "Guardar no depósito"
		botao.disabled = equipe.size() <= 1
		botao.pressed.connect(_ao_clicar_equipe.bind(i))
		_grid_equipe.add_child(_linha(botao, equipe[i], -1))
	var filtro := filtro_atual()
	var visiveis := Armazenamento.filtrar(GameState.deposito_cubelins, filtro)
	for instancia: CreatureInstance in visiveis:
		var indice := GameState.deposito_cubelins.find(instancia)
		var botao := Button.new()
		botao.text = "%s (caixa %d)" % [_rotulo(instancia), instancia.caixa + 1]
		botao.tooltip_text = "Levar para a equipe"
		botao.disabled = equipe.size() >= GameState.MAX_EQUIPE
		botao.pressed.connect(_ao_clicar_deposito.bind(indice))
		_grid_deposito.add_child(_linha(botao, instancia, indice))
	if visiveis.is_empty():
		var vazio := Label.new()
		vazio.text = (
			"Nenhum Pokémon no depósito."
			if GameState.deposito_cubelins.is_empty()
			else "Nenhum Pokémon com esses filtros."
		)
		_grid_deposito.add_child(vazio)
	if _selecionado != null and not _ainda_existe(_selecionado):
		_selecionado = null
	_atualizar_detalhe()


func _ainda_existe(instancia: CreatureInstance) -> bool:
	return GameState.equipe_cubelins.has(instancia) or GameState.deposito_cubelins.has(instancia)


func _rotulo(instancia: CreatureInstance) -> String:
	var nomes: Array[String] = []
	for tipo: String in instancia.tipos():
		nomes.append(TabelaTipos.nome(tipo))
	return (
		"%s%s Nv.%d [%s]"
		% [
			"★ " if instancia.favorito else "",
			instancia.nome_exibido(),
			instancia.nivel,
			"/".join(PackedStringArray(nomes))
		]
	)


## Linha de um Pokémon: mover, Ver, Apelido e, só no depósito, Soltar.
func _linha(botao: Button, instancia: CreatureInstance, indice_deposito: int) -> VBoxContainer:
	var linha := VBoxContainer.new()
	var topo := HBoxContainer.new()
	botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	topo.add_child(botao)
	var ver := Button.new()
	ver.name = "BotaoVer"
	ver.text = "Ver"
	ver.pressed.connect(selecionar.bind(instancia))
	topo.add_child(ver)
	var botao_apelido := Button.new()
	botao_apelido.name = "BotaoApelido"
	botao_apelido.text = "Apelido"
	botao_apelido.pressed.connect(pedir_apelido.bind(instancia))
	topo.add_child(botao_apelido)
	if indice_deposito >= 0:
		var botao_soltar := Button.new()
		botao_soltar.name = "BotaoSoltar"
		botao_soltar.text = "Soltar"
		botao_soltar.disabled = instancia.favorito
		botao_soltar.pressed.connect(pedir_soltar.bind(indice_deposito))
		topo.add_child(botao_soltar)
	linha.add_child(topo)
	var detalhe := Label.new()
	detalhe.name = "Detalhe"
	detalhe.text = texto_detalhe(instancia)
	detalhe.add_theme_font_size_override("font_size", 12)
	linha.add_child(detalhe)
	return linha


static func texto_detalhe(instancia: CreatureInstance) -> String:
	var nomes: Array[String] = []
	for ataque_id: String in instancia.ataques_conhecidos:
		var ataque := AttackRegistry.get_ataque(ataque_id)
		nomes.append(ataque.nome if ataque != null else ataque_id)
	return (
		"Vida %d/%d  Nv.%d  Ataques: %s"
		% [
			instancia.vida_atual,
			instancia.vida_maxima_efetiva(),
			instancia.nivel,
			", ".join(PackedStringArray(nomes))
		]
	)


## Painel da direita: atributos, evolução e histórico do selecionado.
static func texto_ficha(instancia: CreatureInstance) -> String:
	var def := instancia.especie_def()
	var linhas: Array[String] = [
		"%s — #%03d %s" % [instancia.nome_exibido(), def.numero_dex, def.nome],
		"Nível %d · XP %d/%d" % [instancia.nivel, instancia.xp, instancia.xp_para_proximo_nivel()],
		(
			"PS %d · Ataque %d · Defesa %d · At.Esp %d · Def.Esp %d · Velocidade %d"
			% [
				instancia.vida_maxima_efetiva(),
				instancia.stat("atk"),
				instancia.stat("def"),
				instancia.stat("spa"),
				instancia.stat("spd"),
				instancia.stat("spe")
			]
		),
		"Amizade %d/%d" % [instancia.amizade, CreatureInstance.AMIZADE_MAXIMA],
	]
	var evolucoes: Array[String] = []
	for evolucao: Dictionary in def.evolucoes:
		var alvo := CreatureRegistry.get_creature(String(evolucao.get("para", "")))
		if alvo != null:
			evolucoes.append("%s (%s)" % [alvo.nome, _texto_metodo(evolucao)])
	linhas.append(
		"Evolui para: " + (", ".join(PackedStringArray(evolucoes)) if evolucoes else "não evolui")
	)
	if instancia.bloquear_evolucao:
		linhas.append("Evolução por nível desligada.")
	if not instancia.historico.is_empty():
		linhas.append("Histórico: " + "; ".join(PackedStringArray(instancia.historico)))
	return "\n".join(PackedStringArray(linhas))


static func _texto_metodo(evolucao: Dictionary) -> String:
	var valor: Variant = evolucao.get("valor", "")
	match String(evolucao.get("metodo", "")):
		"nivel", "especial":
			return "nível %d" % int(valor)
		"pedra":
			var item := ItemRegistry.get_item(String(valor))
			return item.nome if item != null else String(valor)
		"troca":
			var segurado := ItemRegistry.get_item(String(valor))
			return "troca" + (" segurando " + segurado.nome if segurado != null else "")
		"amizade":
			var periodo := String(valor)
			return "amizade" + (" de " + periodo if periodo in ["dia", "noite"] else "")
	return "?"


func _atualizar_detalhe() -> void:
	for filho in _acoes.get_children():
		_acoes.remove_child(filho)
		filho.queue_free()
	if _selecionado == null:
		_detalhe.text = "Toque em Ver para abrir a ficha de um Pokémon."
		return
	var alvo := _selecionado
	_detalhe.text = texto_ficha(alvo)
	_botao_acao("Tirar estrela" if alvo.favorito else "Favoritar", alternar_favorito.bind(alvo))
	for item_id: String in Evolucao.itens_que_servem(alvo):
		_botao_acao(
			"Usar %s" % ItemRegistry.get_item(item_id).nome,
			pedir_evolucao_por_item.bind(alvo, item_id)
		)
	if not Evolucao.troca_possivel(alvo).is_empty():
		_botao_acao("Troca simulada", pedir_troca.bind(alvo))
	else:
		var falta := Evolucao.item_faltando_para_troca(alvo)
		if falta != "":
			var item := ItemRegistry.get_item(falta)
			var botao := _botao_acao(
				"Troca (falta %s)" % (item.nome if item else falta), Callable()
			)
			botao.disabled = true
	if not alvo.especie_def().evolucoes.is_empty():
		_botao_acao(
			"Permitir evolução" if alvo.bloquear_evolucao else "Impedir evolução",
			alternar_bloqueio_evolucao.bind(alvo)
		)
	if GameState.deposito_cubelins.has(alvo):
		_botao_acao("◀ Caixa", mudar_caixa.bind(alvo, -1))
		_botao_acao("Caixa ▶", mudar_caixa.bind(alvo, 1))


func _botao_acao(texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.text = texto
	if acao.is_valid():
		botao.pressed.connect(acao)
	_acoes.add_child(botao)
	return botao


# --- apelido e soltar -------------------------------------------------------


func pedir_apelido(instancia: CreatureInstance) -> void:
	_alvo_apelido = instancia
	_confirmacao_soltar.visible = false
	_campo_apelido.text = instancia.apelido
	_editor_apelido.visible = true
	_campo_apelido.grab_focus()


func confirmar_apelido() -> void:
	if _alvo_apelido == null:
		return
	## Vazio volta ao nome da espécie.
	_alvo_apelido.apelido = _campo_apelido.text.strip_edges().left(TAMANHO_MAX_APELIDO)
	_alvo_apelido = null
	_editor_apelido.visible = false
	_atualizar()


func pedir_soltar(indice_deposito: int) -> void:
	if indice_deposito < 0 or indice_deposito >= GameState.deposito_cubelins.size():
		return
	_indice_soltar = indice_deposito
	_editor_apelido.visible = false
	_confirmacao_soltar.visible = true


func confirmar_soltar() -> void:
	if _indice_soltar >= 0 and _indice_soltar < GameState.deposito_cubelins.size():
		## Só o depósito solta Pokémon: a equipe nunca fica vazia por acidente.
		_mensagem.text = Armazenamento.soltar(GameState.deposito_cubelins[_indice_soltar])
	_indice_soltar = -1
	_confirmacao_soltar.visible = false
	_atualizar()


# --- montagem ---------------------------------------------------------------


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.name = "Control"
	fundo.color = Color(0, 0, 0, 0.6)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var painel := PanelContainer.new()
	painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = 32
	painel.offset_top = 24
	painel.offset_right = -32
	painel.offset_bottom = -24
	fundo.add_child(painel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	painel.add_child(vbox)
	_titulo = Label.new()
	_titulo.add_theme_font_size_override("font_size", 22)
	vbox.add_child(_titulo)
	vbox.add_child(_montar_filtros())
	var corpo := HBoxContainer.new()
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(corpo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.size_flags_stretch_ratio = 1.5
	corpo.add_child(rolagem)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(lista)
	lista.add_child(_rotulo_secao("Equipe (toque no nome para guardar)"))
	_grid_equipe = VBoxContainer.new()
	_grid_equipe.name = "GridEquipe"
	lista.add_child(_grid_equipe)
	lista.add_child(_rotulo_secao("Depósito (toque no nome para levar à equipe)"))
	_grid_deposito = VBoxContainer.new()
	_grid_deposito.name = "GridDeposito"
	lista.add_child(_grid_deposito)
	var ficha := VBoxContainer.new()
	ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_child(ficha)
	_detalhe = Label.new()
	_detalhe.name = "Ficha"
	_detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ficha.add_child(_detalhe)
	_acoes = HFlowContainer.new()
	_acoes.name = "AcoesFicha"
	ficha.add_child(_acoes)
	_mensagem = Label.new()
	_mensagem.name = "Mensagem"
	_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mensagem.modulate = Color(1.0, 0.9, 0.5)
	vbox.add_child(_mensagem)
	_criar_editores(vbox)
	var fechar := Button.new()
	fechar.name = "BotaoFechar"
	fechar.text = "Fechar"
	fechar.pressed.connect(_fechar)
	vbox.add_child(fechar)


func _rotulo_secao(texto: String) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", 16)
	return rotulo


func _montar_filtros() -> HFlowContainer:
	var filtros := HFlowContainer.new()
	filtros.name = "Filtros"
	_busca = LineEdit.new()
	_busca.name = "Busca"
	_busca.placeholder_text = "Buscar por nome"
	_busca.custom_minimum_size = Vector2(180, 0)
	_busca.text_changed.connect(func(_t: String) -> void: _atualizar())
	filtros.add_child(_busca)
	_filtro_tipo = OptionButton.new()
	_filtro_tipo.name = "FiltroTipo"
	_filtro_tipo.add_item("Todos os tipos")
	for tipo: String in TabelaTipos.TIPOS:
		_filtro_tipo.add_item(TabelaTipos.nome(tipo))
	filtros.add_child(_filtro_tipo)
	_filtro_caixa = OptionButton.new()
	_filtro_caixa.name = "FiltroCaixa"
	_filtro_caixa.add_item("Todas as caixas")
	for i in range(CreatureInstance.MAX_CAIXAS):
		_filtro_caixa.add_item("Caixa %d" % (i + 1))
	filtros.add_child(_filtro_caixa)
	_ordem = OptionButton.new()
	_ordem.name = "Ordem"
	for nome: String in NOMES_ORDEM:
		_ordem.add_item("Ordenar: " + nome)
	filtros.add_child(_ordem)
	for opcao: OptionButton in [_filtro_tipo, _filtro_caixa, _ordem]:
		opcao.item_selected.connect(func(_i: int) -> void: _atualizar())
	_so_favoritos = CheckBox.new()
	_so_favoritos.name = "SoFavoritos"
	_so_favoritos.text = "Só favoritos"
	filtros.add_child(_so_favoritos)
	_so_evolui = CheckBox.new()
	_so_evolui.name = "SoEvolui"
	_so_evolui.text = "Só os que evoluem"
	filtros.add_child(_so_evolui)
	for caixa: CheckBox in [_so_favoritos, _so_evolui]:
		caixa.toggled.connect(func(_b: bool) -> void: _atualizar())
	return filtros


func _criar_editores(vbox: VBoxContainer) -> void:
	_editor_apelido = HBoxContainer.new()
	_editor_apelido.name = "EditorApelido"
	_editor_apelido.visible = false
	_campo_apelido = LineEdit.new()
	_campo_apelido.name = "CampoApelido"
	_campo_apelido.max_length = TAMANHO_MAX_APELIDO
	_campo_apelido.placeholder_text = "Apelido (até %d letras)" % TAMANHO_MAX_APELIDO
	_campo_apelido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_campo_apelido.text_submitted.connect(func(_t: String) -> void: confirmar_apelido())
	_editor_apelido.add_child(_campo_apelido)
	_editor_apelido.add_child(_botao("BotaoApelidoOk", "Salvar", confirmar_apelido))
	_editor_apelido.add_child(
		_botao("", "Cancelar", func() -> void: _editor_apelido.visible = false)
	)
	vbox.add_child(_editor_apelido)

	_confirmacao_soltar = HBoxContainer.new()
	_confirmacao_soltar.name = "ConfirmacaoSoltar"
	_confirmacao_soltar.visible = false
	var pergunta := Label.new()
	pergunta.text = "Soltar este Pokémon na natureza? Não dá para desfazer."
	_confirmacao_soltar.add_child(pergunta)
	_confirmacao_soltar.add_child(_botao("BotaoSoltarSim", "Sim, soltar", confirmar_soltar))
	_confirmacao_soltar.add_child(
		_botao("BotaoSoltarNao", "Não", func() -> void: _confirmacao_soltar.visible = false)
	)
	vbox.add_child(_confirmacao_soltar)

	_confirmacao_acao = HBoxContainer.new()
	_confirmacao_acao.name = "ConfirmacaoAcao"
	_confirmacao_acao.visible = false
	_texto_confirmacao = Label.new()
	_texto_confirmacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto_confirmacao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirmacao_acao.add_child(_texto_confirmacao)
	_confirmacao_acao.add_child(_botao("BotaoConfirmarAcao", "Confirmar", confirmar_acao))
	_confirmacao_acao.add_child(_botao("BotaoCancelarAcao", "Cancelar", cancelar_acao))
	vbox.add_child(_confirmacao_acao)


func _botao(nome: String, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	if nome != "":
		botao.name = nome
	botao.text = texto
	botao.pressed.connect(acao)
	return botao
