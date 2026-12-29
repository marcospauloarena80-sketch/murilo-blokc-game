# gdlint: disable=max-public-methods
class_name LaboratorioScreen
extends CanvasLayer
## Laboratório da Professora Lina (F9; ampliado no ADR-043): equipe e depósito
## em caixas, busca, filtros, ordenação, favoritos, detalhes com histórico,
## evolução por pedra/item e troca simulada — tudo com confirmação. As regras
## ficam em Armazenamento e Evolucao; a tela só mostra e encaminha.
## Abre via EventBus.laboratorio_requested.
## D16/W15: botão "Guarda-roupa" abre por cima o PainelGuardaRoupa com prévia
## do Murilo; cada troca já veste o jogador no mundo (salva no autosave).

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
var _fundo: Control
var _sobre_guarda_roupa: PanelContainer
var _painel: PanelContainer
var _cabeca_ficha: HBoxContainer  ## miniatura, nome e tipos do selecionado
var _ilustracao_ficha: Control  ## estado vazio da ficha (nenhum selecionado)
var _tema_compacto: Theme


func _ready() -> void:
	visible = false
	layer = 10
	_montar()
	EventBus.laboratorio_requested.connect(_abrir)
	get_viewport().size_changed.connect(_ajustar_layout)


func _abrir() -> void:
	_aberto = true
	visible = true
	_editor_apelido.visible = false
	_confirmacao_soltar.visible = false
	_confirmacao_acao.visible = false
	_mensagem.text = ""
	_selecionado = null
	GameState.abrir_tela("laboratorio")
	_ajustar_layout()
	_atualizar()
	EstiloMurilo.entrar(_painel)


func _fechar() -> void:
	fechar_guarda_roupa()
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


## O companheiro que segue o jogador é o primeiro da equipe (Armazenamento).
func tornar_companheiro(instancia: CreatureInstance) -> void:
	var erro := Armazenamento.tornar_companheiro(instancia)
	_mensagem.text = (
		erro if erro != "" else "%s agora é seu companheiro!" % instancia.nome_exibido()
	)
	_atualizar()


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


## Remédios, reanimar, doces de experiência e frutas da mochila (W5, UsoItem).
func itens_de_uso() -> Array[String]:
	var lista: Array[String] = []
	for item_id: String in ItemRegistry.todos_os_ids():
		if Bolsa.contar(item_id) > 0 and UsoItem.usavel_em_pokemon(ItemRegistry.get_item(item_id)):
			lista.append(item_id)
	return lista


## Usa o item; recusado (sem efeito) não gasta.
func usar_item_no_pokemon(instancia: CreatureInstance, item_id: String) -> void:
	var r := UsoItem.usar(ItemRegistry.get_item(item_id), instancia)
	if bool(r["ok"]):
		Bolsa.consumir(item_id)
		EventBus.team_changed.emit()
		ContadorEvolucao.oferecer(instancia)  ## Doce Raro pode liberar a evolução
	_mensagem.text = String(r["texto"])
	_atualizar()  ## nível/espécie mudam a linha da lista


## Itens da mochila que o Pokémon pode segurar (consolidação, frente MOTOR).
func itens_para_segurar() -> Array[String]:
	var lista: Array[String] = []
	for item_id: String in ItemRegistry.todos_os_ids():
		if Bolsa.contar(item_id) > 0 and UsoItem.pode_segurar(ItemRegistry.get_item(item_id)):
			lista.append(item_id)
	return lista


## Dá o item para segurar: gasta 1 da mochila e devolve o que ele segurava.
func dar_item_para_segurar(instancia: CreatureInstance, item_id: String) -> void:
	var r := UsoItem.dar_para_segurar(ItemRegistry.get_item(item_id), instancia)
	if bool(r["ok"]):
		Bolsa.consumir(item_id)
		_devolver_a_mochila(String(r.get("devolvido", "")))
		EventBus.team_changed.emit()
	_mensagem.text = String(r["texto"])
	_atualizar()  ## nível/espécie mudam a linha da lista


func tirar_item_segurado(instancia: CreatureInstance) -> void:
	var r := UsoItem.tirar_item_segurado(instancia)
	if bool(r["ok"]):
		_devolver_a_mochila(String(r.get("devolvido", "")))
		EventBus.team_changed.emit()
	_mensagem.text = String(r["texto"])
	_atualizar()  ## nível/espécie mudam a linha da lista


func _devolver_a_mochila(item_id: String) -> void:
	if item_id != "":
		GameState.adicionar_item(item_id, 1)


## Discos de troca de golpe na mochila que servem para este Pokémon.
func discos_que_servem(instancia: CreatureInstance) -> Array[String]:
	var lista: Array[String] = []
	for item_id: String in ItemRegistry.todos_os_ids():
		var def := ItemRegistry.get_item(item_id)
		if (
			Bolsa.contar(item_id) > 0
			and UsoItem.eh_disco(def)
			and not UsoItem.golpes_para_troca(def, instancia).is_empty()
		):
			lista.append(item_id)
	return lista


## Troca o golpe equipado pelo disco; recusado não gasta o disco.
func usar_disco(instancia: CreatureInstance, disco_id: String, golpe_id: String) -> void:
	var r := UsoItem.trocar_golpe(ItemRegistry.get_item(disco_id), instancia, golpe_id)
	if bool(r["ok"]):
		Bolsa.consumir(disco_id)
		EventBus.team_changed.emit()
	_mensagem.text = String(r["texto"])
	_atualizar()  ## nível/espécie mudam a linha da lista


func pedir_pocao(instancia: CreatureInstance, pocao_id: String) -> void:
	var def := ItemRegistry.get_item(pocao_id)
	var motivo := Evolucao.motivo_recusa_pocao(instancia, pocao_id)
	if motivo != "":
		_mensagem.text = motivo
		return
	var depois := mini(
		CreatureInstance.BATALHAS_NECESSARIAS,
		instancia.batalhas_selvagens + def.batalhas_concedidas
	)
	_pedir_confirmacao(
		(
			"Usar %s em %s? O contador vai de %d para %d/%d batalhas selvagens."
			% [
				def.nome,
				instancia.nome_exibido(),
				instancia.batalhas_selvagens,
				depois,
				CreatureInstance.BATALHAS_NECESSARIAS
			]
		),
		_confirmar_pocao.bind(instancia, pocao_id)
	)


func _confirmar_pocao(instancia: CreatureInstance, pocao_id: String) -> void:
	var motivo := Evolucao.usar_pocao(instancia, pocao_id)
	if motivo != "":
		_mensagem.text = motivo
	elif instancia.evolucao_pendente() != "":
		_mensagem.text = "%s já pode evoluir! Toque em Evoluir." % instancia.nome_exibido()
	else:
		_mensagem.text = (
			"%s: %d/%d batalhas selvagens."
			% [
				instancia.nome_exibido(),
				instancia.batalhas_selvagens,
				CreatureInstance.BATALHAS_NECESSARIAS
			]
		)
	_atualizar()


## O jogador escolhe evoluir agora (por nível/amizade já liberados).
func evoluir_agora(instancia: CreatureInstance, destino: String) -> void:
	var antes := instancia.especie_def().nome
	if ContadorEvolucao.aceitar(instancia, destino):
		_mensagem.text = "%s evoluiu para %s!" % [antes, instancia.especie_def().nome]
	_atualizar()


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
		botao.text = _rotulo(equipe[i])
		botao.tooltip_text = "Guardar no depósito"
		botao.disabled = equipe.size() <= 1
		botao.pressed.connect(_ao_clicar_equipe.bind(i))
		_grid_equipe.add_child(_linha(botao, equipe[i], -1))
	var filtro := filtro_atual()
	var visiveis := Armazenamento.filtrar(GameState.deposito_cubelins, filtro)
	for instancia: CreatureInstance in visiveis:
		var indice := GameState.deposito_cubelins.find(instancia)
		var botao := Button.new()
		botao.text = "%s · caixa %d" % [_rotulo(instancia), instancia.caixa + 1]
		botao.tooltip_text = "Levar para a equipe"
		botao.disabled = equipe.size() >= GameState.MAX_EQUIPE
		botao.pressed.connect(_ao_clicar_deposito.bind(indice))
		_grid_deposito.add_child(_linha(botao, instancia, indice))
	if visiveis.is_empty():
		_grid_deposito.add_child(
			EstiloMurilo.estado_vazio(
				(
					"Nenhum Pokémon no depósito."
					if GameState.deposito_cubelins.is_empty()
					else "Nenhum Pokémon com esses filtros."
				),
				"bola"
			)
		)
	if _selecionado != null and not _ainda_existe(_selecionado):
		_selecionado = null
	_atualizar_detalhe()


func _ainda_existe(instancia: CreatureInstance) -> bool:
	return GameState.equipe_cubelins.has(instancia) or GameState.deposito_cubelins.has(instancia)


## Nome no botão de mover; os tipos vão em selos coloridos ao lado.
func _rotulo(instancia: CreatureInstance) -> String:
	return (
		"%s%s  Nv.%d"
		% ["* " if instancia.favorito else "", instancia.nome_exibido(), instancia.nivel]
	)


## Cartão de um Pokémon: miniatura, botão de mover (nome), selos de tipo, Ver,
## Apelido e, só no depósito, Soltar; embaixo, barras de PS e XP e os golpes.
func _linha(botao: Button, instancia: CreatureInstance, indice_deposito: int) -> PanelContainer:
	var cartao := PanelContainer.new()
	cartao.theme_type_variation = &"Cartao"
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", 8)
	cartao.add_child(caixa)
	var mini := EstiloMurilo.miniatura_pokemon(instancia.especie_id)
	if mini != null:
		var retrato := EstiloMurilo.imagem(mini, 48.0, "Miniatura")
		retrato.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		caixa.add_child(retrato)
	var linha := VBoxContainer.new()
	linha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_theme_constant_override("separation", 3)
	caixa.add_child(linha)
	var topo := HBoxContainer.new()
	botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.clip_text = true
	botao.custom_minimum_size.x = 120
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
		botao_soltar.theme_type_variation = &"BotaoPerigo"
		botao_soltar.disabled = Armazenamento.motivo_nao_soltar(instancia) != ""
		botao_soltar.pressed.connect(pedir_soltar.bind(indice_deposito))
		topo.add_child(botao_soltar)
	if _painel.theme == null:
		for b: Node in topo.get_children():
			(b as Button).add_theme_font_size_override("font_size", 16)
	linha.add_child(topo)
	linha.add_child(_barras(instancia))
	var detalhe := Label.new()
	detalhe.name = "Detalhe"
	detalhe.text = "Golpes: " + _nomes_golpes(instancia)
	detalhe.theme_type_variation = &"Legenda"
	detalhe.add_theme_font_size_override("font_size", 12)
	detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	linha.add_child(detalhe)
	return cartao


## Selos de tipo + barra de PS (cor pela fração) + barra de XP do nível.
func _barras(instancia: CreatureInstance) -> HBoxContainer:
	var barras := HBoxContainer.new()
	barras.name = "Barras"
	barras.add_theme_constant_override("separation", 6)
	barras.add_child(EstiloMurilo.linha_tipos(instancia.tipos()))
	var vida_max := maxi(1, instancia.vida_maxima_efetiva())
	barras.add_child(_legenda("PS"))
	var vida := EstiloMurilo.barra(
		instancia.vida_atual,
		vida_max,
		EstiloMurilo.cor_vida(float(instancia.vida_atual) / vida_max),
		10.0,
		"BarraVida"
	)
	vida.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vida.size_flags_stretch_ratio = 2.0
	barras.add_child(vida)
	barras.add_child(_legenda("%d/%d" % [instancia.vida_atual, vida_max]))
	barras.add_child(_legenda("XP"))
	var xp := EstiloMurilo.barra(
		instancia.xp,
		maxi(1, instancia.xp_para_proximo_nivel()),
		EstiloMurilo.COR_XP,
		6.0,
		"BarraXP"
	)
	xp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barras.add_child(xp)
	return barras


func _legenda(texto: String) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.theme_type_variation = &"Legenda"
	rotulo.add_theme_font_size_override("font_size", 12)
	return rotulo


static func _nomes_golpes(instancia: CreatureInstance) -> String:
	var nomes: Array[String] = []
	for ataque_id: String in instancia.ataques_conhecidos:
		var ataque := AttackRegistry.get_ataque(ataque_id)
		nomes.append(ataque.nome if ataque != null else ataque_id)
	return ", ".join(PackedStringArray(nomes))


static func texto_detalhe(instancia: CreatureInstance) -> String:
	return (
		"PS %d/%d  Nv.%d  Golpes: %s"
		% [
			instancia.vida_atual,
			instancia.vida_maxima_efetiva(),
			instancia.nivel,
			_nomes_golpes(instancia)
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
	if instancia.tem_evolucao():
		linhas.append(
			(
				(
					"Batalhas selvagens: %d/%d — evolução liberada"
					% [instancia.batalhas_selvagens, CreatureInstance.BATALHAS_NECESSARIAS]
				)
				if instancia.evolucao_liberada()
				else (
					"Batalhas selvagens: %d/%d — faltam %d para poder evoluir"
					% [
						instancia.batalhas_selvagens,
						CreatureInstance.BATALHAS_NECESSARIAS,
						instancia.batalhas_restantes()
					]
				)
			)
		)
		if instancia.evolucao_liberada():
			linhas.append_array(PassosEvolucao.do_pokemon(instancia))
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
	_montar_cabeca_ficha(_selecionado)
	_ilustracao_ficha.visible = _selecionado == null
	if _selecionado == null:
		_detalhe.text = "Toque em Ver para abrir a ficha de um Pokémon."
		return
	var alvo := _selecionado
	_detalhe.text = texto_ficha(alvo) + DocesFicha.texto(alvo)
	_botao_acao("Tirar estrela" if alvo.favorito else "Favoritar", alternar_favorito.bind(alvo))
	if GameState.equipe_cubelins.find(alvo) != 0:
		var companheiro := _botao_acao("Tornar companheiro", tornar_companheiro.bind(alvo))
		companheiro.theme_type_variation = &"BotaoPrimario"
	var pendente := alvo.evolucao_pendente()
	if pendente != "":
		var evoluir := _botao_acao(
			"Evoluir para %s" % CreatureRegistry.get_creature(pendente).nome,
			evoluir_agora.bind(alvo, pendente)
		)
		evoluir.theme_type_variation = &"BotaoPrimario"
	for item_id: String in Evolucao.itens_que_servem(alvo):
		_botao_acao(
			"Usar %s" % ItemRegistry.get_item(item_id).nome,
			pedir_evolucao_por_item.bind(alvo, item_id)
		)
	for pocao_id: String in Evolucao.pocoes_que_servem(alvo):
		_botao_acao(
			"Usar %s (%d)" % [ItemRegistry.get_item(pocao_id).nome, Bolsa.contar(pocao_id)],
			pedir_pocao.bind(alvo, pocao_id)
		)
	for item_id: String in itens_de_uso():
		_botao_acao(
			"Usar %s (%d)" % [ItemRegistry.get_item(item_id).nome, Bolsa.contar(item_id)],
			usar_item_no_pokemon.bind(alvo, item_id)
		)
	DocesFicha.adicionar_botoes(self, alvo)
	for disco_id: String in discos_que_servem(alvo):
		var disco := ItemRegistry.get_item(disco_id)
		for golpe_id: String in UsoItem.golpes_para_troca(disco, alvo):
			_botao_acao(
				"%s: equipar %s" % [disco.nome, AttackRegistry.get_ataque(golpe_id).nome],
				usar_disco.bind(alvo, disco_id, golpe_id)
			)
	for item_id: String in itens_para_segurar():
		_botao_acao(
			"Segurar %s (%d)" % [ItemRegistry.get_item(item_id).nome, Bolsa.contar(item_id)],
			dar_item_para_segurar.bind(alvo, item_id)
		)
	if alvo.item_segurado != "":
		_botao_acao("Tirar item segurado", tirar_item_segurado.bind(alvo))
	if not Evolucao.troca_possivel(alvo).is_empty():
		_botao_acao("Troca simulada", pedir_troca.bind(alvo))
	elif alvo.evolucao_liberada() and not alvo.bloquear_evolucao:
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
		_botao_acao("‹ Caixa", mudar_caixa.bind(alvo, -1))
		_botao_acao("Caixa ›", mudar_caixa.bind(alvo, 1))


## Topo da ficha: retrato grande, nome e selos de tipo (vazio sem seleção).
func _montar_cabeca_ficha(alvo: CreatureInstance) -> void:
	for filho in _cabeca_ficha.get_children():
		_cabeca_ficha.remove_child(filho)
		filho.queue_free()
	_cabeca_ficha.visible = alvo != null
	if alvo == null:
		return
	var mini := EstiloMurilo.miniatura_pokemon(alvo.especie_id)
	if mini != null:
		_cabeca_ficha.add_child(EstiloMurilo.imagem(mini, 72.0, "Retrato"))
	var nome := VBoxContainer.new()
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.alignment = BoxContainer.ALIGNMENT_CENTER
	_cabeca_ficha.add_child(nome)
	var rotulo := Label.new()
	rotulo.text = "%s  Nv.%d" % [alvo.nome_exibido(), alvo.nivel]
	rotulo.theme_type_variation = &"Subtitulo"
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nome.add_child(rotulo)
	var tipos := EstiloMurilo.linha_tipos(alvo.tipos())
	tipos.alignment = BoxContainer.ALIGNMENT_BEGIN
	nome.add_child(tipos)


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
	DocesFicha.pergunta_soltar(_confirmacao_soltar, GameState.deposito_cubelins[indice_deposito])
	_editor_apelido.visible = false
	_confirmacao_soltar.visible = true


func confirmar_soltar() -> void:
	if _indice_soltar >= 0 and _indice_soltar < GameState.deposito_cubelins.size():
		## Só o depósito solta Pokémon: a equipe nunca fica vazia por acidente.
		_mensagem.text = DocesFicha.soltar(GameState.deposito_cubelins[_indice_soltar])
	_indice_soltar = -1
	_confirmacao_soltar.visible = false
	_atualizar()


# --- montagem ---------------------------------------------------------------


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.name = "Control"
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	EstiloMurilo.desfocar_fundo(fundo)
	add_child(fundo)
	var painel := PanelContainer.new()
	painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = 24
	painel.offset_top = 16
	painel.offset_right = -24
	painel.offset_bottom = -16
	fundo.add_child(painel)
	_painel = painel
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	painel.add_child(vbox)
	var placa := EstiloMurilo.cabecalho("Laboratório", "laboratorio")
	vbox.add_child(placa)
	_titulo = placa.get_node("Linha/Texto") as Label
	## Com quebra de linha o rótulo precisa de largura (senão vira uma letra por linha).
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_montar_filtros())
	var corpo := HBoxContainer.new()
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(corpo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.size_flags_stretch_ratio = 1.5
	corpo.add_child(rolagem)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(lista)
	lista.add_child(_rotulo_secao("Equipe", "toque no nome para guardar", "bola"))
	_grid_equipe = VBoxContainer.new()
	_grid_equipe.name = "GridEquipe"
	lista.add_child(_grid_equipe)
	lista.add_child(EstiloMurilo.separador())
	lista.add_child(_rotulo_secao("Depósito", "toque no nome para levar à equipe", "mochila"))
	_grid_deposito = VBoxContainer.new()
	_grid_deposito.name = "GridDeposito"
	lista.add_child(_grid_deposito)
	var moldura_ficha := PanelContainer.new()
	moldura_ficha.name = "MolduraFicha"
	moldura_ficha.theme_type_variation = &"Cartao"
	moldura_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_child(moldura_ficha)
	var rolagem_ficha := ScrollContainer.new()
	rolagem_ficha.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	moldura_ficha.add_child(rolagem_ficha)
	var ficha := VBoxContainer.new()
	ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ficha.add_theme_constant_override("separation", 6)
	rolagem_ficha.add_child(ficha)
	_cabeca_ficha = HBoxContainer.new()
	_cabeca_ficha.name = "CabecaFicha"
	_cabeca_ficha.add_theme_constant_override("separation", 10)
	_cabeca_ficha.visible = false
	ficha.add_child(_cabeca_ficha)
	_ilustracao_ficha = EstiloMurilo.estado_vazio("", "laboratorio", "IlustracaoFicha")
	ficha.add_child(_ilustracao_ficha)
	_detalhe = Label.new()
	_detalhe.name = "Ficha"
	_detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detalhe.add_theme_font_size_override("font_size", 15)
	_detalhe.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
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
	_fundo = fundo
	var rodape := HBoxContainer.new()
	rodape.name = "Rodape"
	rodape.add_theme_constant_override("separation", 8)
	vbox.add_child(rodape)
	var guarda := _botao("BotaoGuardaRoupa", "Guarda-roupa", abrir_guarda_roupa)
	guarda.icon = EstiloMurilo.icone("camisa")
	guarda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rodape.add_child(guarda)
	var fechar := Button.new()
	fechar.name = "BotaoFechar"
	fechar.text = "Fechar"
	fechar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fechar.pressed.connect(_fechar)
	rodape.add_child(fechar)


## Guarda-roupa por cima da tela (criado ao abrir, com a prévia 3D).
func abrir_guarda_roupa() -> void:
	if _sobre_guarda_roupa != null:
		return
	_sobre_guarda_roupa = PanelContainer.new()
	_sobre_guarda_roupa.name = "SobreGuardaRoupa"
	_sobre_guarda_roupa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(_sobre_guarda_roupa)
	var vbox := VBoxContainer.new()
	_sobre_guarda_roupa.add_child(vbox)
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(rolagem)
	var painel := PainelGuardaRoupa.new()
	painel.com_previa = true
	painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	painel.mudou.connect(_vestir_jogador)
	rolagem.add_child(painel)
	vbox.add_child(_botao("BotaoVoltarGuardaRoupa", "Voltar", fechar_guarda_roupa))


func fechar_guarda_roupa() -> void:
	if _sobre_guarda_roupa != null:
		_sobre_guarda_roupa.queue_free()
		_sobre_guarda_roupa = null


func _vestir_jogador() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player != null:
		player.aplicar_aparencia(GameState.aparencia_atual)


## Título de seção com ícone e dica em legenda.
func _rotulo_secao(texto: String, dica: String, nome_icone: String) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.add_child(EstiloMurilo.imagem(EstiloMurilo.icone(nome_icone), 20.0))
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.theme_type_variation = &"Subtitulo"
	rotulo.add_theme_font_size_override("font_size", 18)
	linha.add_child(rotulo)
	var legenda := _legenda("(%s)" % dica)
	legenda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	legenda.clip_text = true
	linha.add_child(legenda)
	return linha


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
	for filtro: Control in [_busca, _filtro_tipo, _filtro_caixa, _ordem, _so_favoritos, _so_evolui]:
		filtro.add_theme_font_size_override("font_size", 15)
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
	var salvar := _botao("BotaoApelidoOk", "Salvar", confirmar_apelido)
	salvar.theme_type_variation = &"BotaoPrimario"
	_editor_apelido.add_child(salvar)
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
	var soltar := _botao("BotaoSoltarSim", "Sim, soltar", confirmar_soltar)
	soltar.theme_type_variation = &"BotaoPerigo"
	_confirmacao_soltar.add_child(soltar)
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
	var confirmar := _botao("BotaoConfirmarAcao", "Confirmar", confirmar_acao)
	confirmar.theme_type_variation = &"BotaoPrimario"
	_confirmacao_acao.add_child(confirmar)
	_confirmacao_acao.add_child(_botao("BotaoCancelarAcao", "Cancelar", cancelar_acao))
	vbox.add_child(_confirmacao_acao)


func _botao(nome: String, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	if nome != "":
		botao.name = nome
	botao.text = texto
	botao.pressed.connect(acao)
	return botao


## Celular deitado: margens menores e um tema local com botões e textos
## menores (o resto continua vindo do tema do projeto).
func _ajustar_layout() -> void:
	if not is_inside_tree() or _painel == null:
		return
	var compacta := get_viewport().get_visible_rect().size.y < TemaCompacto.ALTURA
	var margem := Vector2(8, 6) if compacta else Vector2(24, 16)
	_painel.offset_left = margem.x
	_painel.offset_top = margem.y
	_painel.offset_right = -margem.x
	_painel.offset_bottom = -margem.y
	if compacta and _tema_compacto == null:
		_tema_compacto = TemaCompacto.criar()
	_painel.theme = _tema_compacto if compacta else null
	_titulo.add_theme_font_size_override("font_size", 16 if compacta else 22)
