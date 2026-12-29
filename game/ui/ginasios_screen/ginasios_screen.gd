class_name GinasiosScreen
extends CanvasLayer
## Tela dos Ginásios (ADR-041): a sequência sorteada da campanha com o estado
## de cada ginásio (vencido, disponível ou bloqueado e por quê), os
## treinadores do ginásio e o botão Desafiar. Antes da luta mostra o que se
## sabe sem revelar a equipe (Fase 1): líder, tipo, quantos Pokémon e o nível
## mais alto. Tecla G (ação "ginasios"). Entra na pilha como "ginasios".

var _aberto: bool = false
var _lista: VBoxContainer
var _titulo: Label
var _detalhe: Label


func _ready() -> void:
	visible = false
	layer = 10
	_montar()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.6)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var painel := PanelContainer.new()
	painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = 40
	painel.offset_top = 30
	painel.offset_right = -40
	painel.offset_bottom = -30
	fundo.add_child(painel)
	var vbox := VBoxContainer.new()
	painel.add_child(vbox)
	_titulo = Label.new()
	_titulo.add_theme_font_size_override("font_size", 24)
	vbox.add_child(_titulo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(_lista)
	_detalhe = Label.new()
	_detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_detalhe)
	var fechar := Button.new()
	fechar.name = "BotaoFechar"
	fechar.text = "Fechar"
	fechar.pressed.connect(fechar_tela)
	vbox.add_child(fechar)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ginasios"):
		return
	if _aberto:
		fechar_tela()
	elif GameState.current_state == GameState.State.PLAYING:
		abrir()


func abrir() -> void:
	_aberto = true
	visible = true
	GameState.abrir_tela("ginasios")
	atualizar()


func fechar_tela() -> void:
	if not _aberto:
		return
	_aberto = false
	visible = false
	GameState.fechar_tela("ginasios")


func esta_aberta() -> bool:
	return _aberto


func atualizar() -> void:
	for filho: Node in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	var campanha := GameState.campanha
	_titulo.text = (
		"Ginásios — dificuldade %s — insígnias %d/%d"
		% [
			Campanha.NOMES_DIFICULDADE.get(campanha.dificuldade, "?"),
			campanha.ginasios_vencidos.size(),
			campanha.sequencia.size()
		]
	)
	_detalhe.text = "Escolha um ginásio para ver as informações."
	if ModoCriativo.ativo():
		_titulo.text += " (treino no Criativo: sem prêmios)"
	for i in range(campanha.sequencia.size()):
		var tipo := campanha.sequencia[i]
		for treinador: Dictionary in CatalogoGinasios.intermediarios(tipo):
			_adicionar_linha_intermediario(tipo, treinador)
		_adicionar_linha_lider(i, tipo)
		LinhasLendarios.adicionar(_lista, tipo, desafiar_arena)


func _adicionar_linha_lider(posicao: int, tipo: String) -> void:
	var campanha := GameState.campanha
	var linha := HBoxContainer.new()
	linha.name = "Ginasio_" + tipo
	var rotulo := Label.new()
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var estado := ""
	if campanha.ginasios_vencidos.has(tipo):
		estado = "Insígnia conquistada"
	elif campanha.disponivel(tipo):
		estado = "Disponível"
	else:
		estado = campanha.motivo_bloqueio(tipo)
	rotulo.text = (
		"%d. Ginásio %s — %s — %s"
		% [posicao + 1, TabelaTipos.nome(tipo), CatalogoGinasios.nome_do_lider(tipo), estado]
	)
	rotulo.modulate = TabelaTipos.cor(tipo).lerp(Color.WHITE, 0.5)
	linha.add_child(rotulo)
	var info := Button.new()
	info.text = "Info"
	info.pressed.connect(_mostrar_info_lider.bind(posicao, tipo))
	linha.add_child(info)
	var desafiar := Button.new()
	desafiar.name = "Desafiar"
	desafiar.text = "Revanche" if campanha.ginasios_vencidos.has(tipo) else "Desafiar"
	desafiar.disabled = not pode_desafiar_lider(tipo)
	_marcar_so_no_predio(desafiar, tipo)
	desafiar.pressed.connect(desafiar_arena.bind(Campanha.PREFIXO_GINASIO + tipo))
	linha.add_child(desafiar)
	_lista.add_child(linha)


func _adicionar_linha_intermediario(tipo: String, treinador: Dictionary) -> void:
	var campanha := GameState.campanha
	var id := String(treinador["id"])
	var linha := HBoxContainer.new()
	linha.name = "Treinador_" + id
	var rotulo := Label.new()
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vencido := campanha.intermediarios_vencidos.has(id)
	var estado := (
		"Vencido"
		if vencido
		else ("Disponível" if campanha.intermediario_disponivel(id) else "Bloqueado")
	)
	rotulo.text = (
		"    Treinador %s (Ginásio %s) — %s"
		% [String(treinador["nome"]), TabelaTipos.nome(tipo), estado]
	)
	linha.add_child(rotulo)
	var desafiar := Button.new()
	desafiar.name = "Desafiar"
	desafiar.text = "Revanche" if vencido else "Desafiar"
	desafiar.disabled = not (vencido or campanha.intermediario_disponivel(id))
	_marcar_so_no_predio(desafiar, tipo)
	desafiar.pressed.connect(desafiar_arena.bind(Campanha.PREFIXO_INTERMEDIARIO + id))
	linha.add_child(desafiar)
	_lista.add_child(linha)


## Ginásio com prédio no mundo (ADR-044): na Aventura, treinadores e líder
## só são enfrentados lá dentro, na ordem das salas. O Criativo segue livre.
static func so_no_predio(tipo: String) -> bool:
	return PlantaGinasio.FISICOS.has(tipo) and not ModoCriativo.ativo()


func _marcar_so_no_predio(botao: Button, tipo: String) -> void:
	if not so_no_predio(tipo):
		return
	botao.text = "No prédio"
	botao.disabled = true
	botao.tooltip_text = "Vá ao Ginásio %s e desafie lá dentro." % TabelaTipos.nome(tipo)


## Aventura: o próximo da sequência (ou revanche). Criativo (D5, D9): os
## ginásios já liberados na Aventura, e o Normal desde o começo.
static func pode_desafiar_lider(tipo: String) -> bool:
	var campanha := GameState.campanha
	if campanha.ginasios_vencidos.has(tipo) or campanha.disponivel(tipo):
		return true
	return ModoCriativo.ativo() and tipo == CatalogoGinasios.PRIMEIRO


## Informação antes da luta, sem revelar quais Pokémon o líder usa.
func _mostrar_info_lider(posicao: int, tipo: String) -> void:
	var niveis := Campanha.niveis_equipe(posicao, GameState.campanha.dificuldade)
	_detalhe.text = (
		(
			"%s, líder do Ginásio %s. Usa %d Pokémon; o mais forte está no nível %d. "
			+ "Dica: pense em quais tipos são fortes contra %s."
		)
		% [
			CatalogoGinasios.nome_do_lider(tipo),
			TabelaTipos.nome(tipo),
			CatalogoGinasios.equipe(tipo).size(),
			niveis.max(),
			TabelaTipos.nome(tipo)
		]
	)


func desafiar_arena(arena_id: String) -> void:
	## O aviso aparece aqui na tela: o do HUD ficaria escondido atrás dela.
	var tipo := arena_id.trim_prefix(Campanha.PREFIXO_GINASIO)
	if arena_id.begins_with(Campanha.PREFIXO_INTERMEDIARIO):
		tipo = CatalogoGinasios.tipo_do_intermediario(
			arena_id.trim_prefix(Campanha.PREFIXO_INTERMEDIARIO)
		)
	if so_no_predio(tipo):
		_detalhe.text = "Esse desafio é no prédio do Ginásio %s." % TabelaTipos.nome(tipo)
		return
	if GameState.equipe_cubelins.is_empty():
		_detalhe.text = "Você ainda não tem Pokémon. Fale com a Professora Lina."
		return
	if not GameState.tem_cubelin_disponivel():
		_detalhe.text = "Seus Pokémon precisam descansar no Refúgio antes de batalhar."
		return
	fechar_tela()
	EventBus.arena_challenge_started.emit(arena_id)
