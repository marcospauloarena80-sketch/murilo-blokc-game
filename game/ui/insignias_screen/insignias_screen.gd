class_name InsigniasScreen
extends CanvasLayer
## Estojo de Insígnias (10.7/10.8): grade com as 18 ranhuras (conquistada em
## cores, bloqueada como silhueta escura) e a aba Medalhas de progresso
## (bronze/prata/ouro). Tecla B (ação "insignias") ou "Insígnias" no menu do
## toque. Grade de 3 colunas em pé e 6 deitado: cabe em 375 x 812 e 812 x 375.
## Entra na pilha como "insignias".
## Pedido 4 (NPCS-ACABAMENTO): barra de progresso da campanha, "Próximo
## desafio" e três estados distintos (ProgressoCampanha): conquistada em
## cores; desbloqueada e não vencida com contorno dourado; bloqueada apagada.
## Ganhar uma insígnia com o estojo aberto atualiza na hora.
## UI-DETALHE (08/nov): placa de madeira com ícone no título, barra n/18 com selo,
## estojo forrado de veludo com ranhuras em pixel (conquistada dourada, próxima
## pulsando), medalhas em cartões e mundo desfocado atrás.

const ID_TELA: String = "insignias"
const LADO_RANHURA: float = 76.0
const COR_SILHUETA := Color(0.1, 0.1, 0.13)
const COR_DOURADA := Color(0.95, 0.78, 0.35)
const ALFA_BLOQUEADA: float = 0.5
const CORES_NIVEL: Array[Color] = [
	Color(0.6, 0.6, 0.65), Color(0.85, 0.55, 0.3), Color(0.82, 0.85, 0.92), Color(1.0, 0.84, 0.3)
]

var _aberto: bool = false
var _aba: String = "insignias"
var _painel: PanelContainer
var _titulo: Label
var _grade: GridContainer
var _medalhas: VBoxContainer
var _detalhe: Label
var _botao_insignias: Button
var _botao_medalhas: Button
var _ranhuras: Dictionary = {}  ## tipo -> Button
var _estados: Dictionary = {}  ## tipo -> estado (ProgressoCampanha)
var _barra_campanha: ProgressBar
var _proximo: Label
var _estilo_desbloqueada: StyleBox
var _estilo_conquistada: StyleBox
var _selo_contagem: PanelContainer
var _pulso: Tween
var _pulsando: Button


func _ready() -> void:
	visible = false
	layer = 10
	_montar()
	get_viewport().size_changed.connect(_ajustar_layout)
	EventBus.insignia_conquistada.connect(_ao_conquistar)


func _ao_conquistar(_arena_id: String) -> void:
	if _aberto:
		atualizar()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	EstiloMurilo.desfocar_fundo(fundo, 0.55)
	add_child(fundo)
	_painel = PanelContainer.new()
	_painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(_painel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_painel.add_child(vbox)
	var placa := EstiloMurilo.cabecalho("", "insignia", "Cabecalho")
	vbox.add_child(placa)
	_titulo = placa.get_node("Linha/Texto") as Label
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL  ## quebra linha na largura da placa
	var progresso := HBoxContainer.new()
	progresso.name = "Progresso"
	progresso.add_theme_constant_override("separation", 8)
	_barra_campanha = ProgressBar.new()
	_barra_campanha.name = "BarraCampanha"
	_barra_campanha.custom_minimum_size.y = 14
	_barra_campanha.show_percentage = false
	_barra_campanha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_barra_campanha.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	EstiloMurilo.pintar_barra(_barra_campanha, COR_DOURADA)
	progresso.add_child(_barra_campanha)
	_selo_contagem = EstiloMurilo.selo("0/18", Color("#c8901c"), "SeloContagem")
	progresso.add_child(_selo_contagem)
	_proximo = Label.new()
	_proximo.name = "ProximoDesafio"
	_proximo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_proximo.add_theme_color_override("font_color", COR_DOURADA)
	vbox.add_child(_proximo)
	_estilo_desbloqueada = CartaoPokedex.caixa_pixel(
		Color("#3a2c0e"), COR_DOURADA, 2, Color("#1e1606"), [4, 4, 4, 4]
	)
	_estilo_conquistada = CartaoPokedex.caixa_pixel(
		Color("#2e3f6e"), Color("#fff0a8"), 3, Color("#1a2647"), [4, 4, 4, 4]
	)
	var abas := HBoxContainer.new()
	abas.add_theme_constant_override("separation", 6)
	vbox.add_child(abas)
	## Abas e barra n/18 na mesma linha (economiza altura no celular deitado).
	progresso.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_botao_insignias = _botao_aba("Insígnias", "insignias")
	_botao_medalhas = _botao_aba("Medalhas", "medalhas")
	abas.add_child(_botao_insignias)
	abas.add_child(_botao_medalhas)
	abas.add_child(progresso)
	## O estojo: forro de veludo azul-noite, com as ranhuras em pixel.
	var estojo := PanelContainer.new()
	estojo.name = "Estojo"
	estojo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	estojo.add_theme_stylebox_override(
		"panel",
		CartaoPokedex.caixa_pixel(
			Color("#16203a"), CartaoPokedex.CONTORNO, 0, Color.TRANSPARENT, [8, 8, 8, 8]
		)
	)
	vbox.add_child(estojo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	estojo.add_child(rolagem)
	var conteudo := VBoxContainer.new()
	conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conteudo.add_theme_constant_override("separation", 6)
	rolagem.add_child(conteudo)
	_grade = GridContainer.new()
	_grade.name = "Grade"
	_grade.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_grade.add_theme_constant_override("h_separation", 6)
	_grade.add_theme_constant_override("v_separation", 6)
	conteudo.add_child(_grade)
	for tipo: String in Insignias.tipos():
		_grade.add_child(_nova_ranhura(tipo))
	_medalhas = VBoxContainer.new()
	_medalhas.name = "Medalhas"
	_medalhas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_medalhas.add_theme_constant_override("separation", 10)
	conteudo.add_child(_medalhas)
	var caixa_detalhe := PanelContainer.new()
	caixa_detalhe.name = "CaixaDetalhe"
	caixa_detalhe.theme_type_variation = &"Cartao"
	vbox.add_child(caixa_detalhe)
	_detalhe = Label.new()
	_detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detalhe.custom_minimum_size.y = 40
	_detalhe.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caixa_detalhe.add_child(_detalhe)
	var fechar := Button.new()
	fechar.name = "BotaoFechar"
	fechar.text = "Fechar"
	fechar.custom_minimum_size.y = 44
	fechar.pressed.connect(fechar_tela)
	vbox.add_child(fechar)


func _botao_aba(texto: String, aba: String) -> Button:
	var botao := Button.new()
	botao.name = "Aba" + texto
	botao.text = texto
	botao.toggle_mode = true
	botao.custom_minimum_size = Vector2(120, 44)
	botao.pressed.connect(mostrar_aba.bind(aba))
	return botao


func _nova_ranhura(tipo: String) -> Button:
	var botao := Button.new()
	botao.name = tipo
	botao.theme_type_variation = &"Slot"
	botao.custom_minimum_size = Vector2(LADO_RANHURA, LADO_RANHURA)
	botao.pressed.connect(selecionar.bind(tipo))
	var icone := TextureRect.new()
	icone.name = "Icone"
	icone.texture = Insignias.textura(tipo)
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icone.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icone.offset_left = 6
	icone.offset_top = 6
	icone.offset_right = -6
	icone.offset_bottom = -6
	botao.add_child(icone)
	_ranhuras[tipo] = botao
	return botao


func _unhandled_input(event: InputEvent) -> void:
	if _aberto and event.is_action_pressed("pausar"):
		fechar_tela()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("insignias"):
		if _aberto:
			fechar_tela()
		elif GameState.current_state == GameState.State.PLAYING:
			abrir()


func abrir() -> void:
	_aberto = true
	visible = true
	GameState.abrir_tela(ID_TELA)
	_ajustar_layout()
	mostrar_aba("insignias")
	EstiloMurilo.entrar(_painel)


func fechar_tela() -> void:
	if not _aberto:
		return
	_aberto = false
	visible = false
	_parar_pulso()
	GameState.fechar_tela(ID_TELA)


func esta_aberta() -> bool:
	return _aberto


func mostrar_aba(aba: String) -> void:
	_aba = aba
	_botao_insignias.button_pressed = aba == "insignias"
	_botao_medalhas.button_pressed = aba == "medalhas"
	_grade.visible = aba == "insignias"
	_medalhas.visible = aba == "medalhas"
	atualizar()


func atualizar() -> void:
	var lista := ProgressoCampanha.ranhuras_do_jogo()
	var feitas := ProgressoCampanha.conquistadas(lista)
	_titulo.text = "Estojo de Insígnias — %d/%d" % [feitas, lista.size()]
	_barra_campanha.max_value = lista.size()
	_barra_campanha.value = feitas
	(_selo_contagem.get_node("Texto") as Label).text = "%d/%d" % [feitas, lista.size()]
	_proximo.text = ProgressoCampanha.texto_proximo(ProgressoCampanha.proximo_desafio(lista))
	_estados.clear()
	for r: Dictionary in lista:
		_estados[String(r["tipo"])] = String(r["estado"])
	_parar_pulso()
	for tipo: String in _ranhuras:
		_aplicar_estado(_ranhuras[tipo], estado_de(tipo))
	if _aba == "insignias":
		_detalhe.text = "Toque numa insígnia para ver os detalhes."
		_detalhe.theme_type_variation = &"Legenda"
	else:
		_atualizar_medalhas()
		_detalhe.text = "Medalhas sobem de bronze para prata e ouro conforme você joga."


func estado_de(tipo: String) -> String:
	return String(_estados.get(tipo, ProgressoCampanha.BLOQUEADA))


## Conquistada: ícone em cores. Desbloqueada: silhueta com contorno dourado
## (é o próximo a vencer). Bloqueada: silhueta com a ranhura apagada.
func _aplicar_estado(botao: Button, estado: String) -> void:
	var icone: TextureRect = botao.get_node("Icone")
	icone.modulate = Color.WHITE if estado == ProgressoCampanha.CONQUISTADA else COR_SILHUETA
	botao.self_modulate = Color(
		1, 1, 1, ALFA_BLOQUEADA if estado == ProgressoCampanha.BLOQUEADA else 1.0
	)
	match estado:
		ProgressoCampanha.DESBLOQUEADA:
			botao.add_theme_stylebox_override("normal", _estilo_desbloqueada)
			_pulsando = botao
			if is_inside_tree() and _aberto:
				_pulso = EstiloMurilo.pulsar(botao)  ## o próximo desafio chama a atenção
		ProgressoCampanha.CONQUISTADA:
			botao.add_theme_stylebox_override("normal", _estilo_conquistada)
		_:
			botao.remove_theme_stylebox_override("normal")


func _parar_pulso() -> void:
	if _pulso != null:
		_pulso.kill()
		_pulso = null
	if _pulsando != null and is_instance_valid(_pulsando):
		_pulsando.self_modulate = Color.WHITE
	_pulsando = null


func selecionar(tipo: String) -> void:
	var estado := estado_de(tipo)
	_detalhe.theme_type_variation = &""
	_detalhe.text = texto_detalhe(tipo, estado == ProgressoCampanha.CONQUISTADA, estado)


static func texto_detalhe(tipo: String, conquistada: bool, estado: String = "") -> String:
	if conquistada:
		return '%s — "%s" Conquistada!' % [Insignias.nome(tipo), Insignias.lema(tipo)]
	var situacao := ""
	if estado == ProgressoCampanha.DESBLOQUEADA:
		situacao = " Ginásio liberado: é o seu próximo desafio."
	elif estado == ProgressoCampanha.BLOQUEADA:
		situacao = " Bloqueado: vença antes os ginásios anteriores."
	return (
		"%s — vença %s no Ginásio %s para conquistar.%s"
		% [
			Insignias.nome(tipo),
			CatalogoGinasios.nome_do_lider(tipo),
			TabelaTipos.nome(tipo),
			situacao
		]
	)


func _atualizar_medalhas() -> void:
	for filho: Node in _medalhas.get_children():
		_medalhas.remove_child(filho)
		filho.queue_free()
	for m: Dictionary in Insignias.medalhas(GameState.medalhas):
		var nivel := int(m["nivel"])
		var linha := VBoxContainer.new()
		linha.name = String(m["id"])
		linha.add_theme_constant_override("separation", 2)
		var rotulo := Label.new()
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var nome_nivel := Insignias.NIVEIS[nivel] if nivel > 0 else "sem medalha"
		var meta := " (próxima: %d)" % int(m["proximo"]) if int(m["proximo"]) > 0 else ""
		rotulo.text = (
			"%s — %s: %d %s%s" % [m["nome"], nome_nivel, int(m["valor"]), m["texto"], meta]
		)
		rotulo.modulate = CORES_NIVEL[nivel]
		linha.add_child(rotulo)
		## Medalha de pixel na cor do nível (apagada sem medalha) + barra até a próxima.
		var fileira := HBoxContainer.new()
		fileira.add_theme_constant_override("separation", 8)
		linha.add_child(fileira)
		var medalha := EstiloMurilo.imagem(EstiloMurilo.icone("insignia"), 24.0, "Medalha")
		medalha.modulate = CORES_NIVEL[nivel] if nivel > 0 else Color(0.4, 0.4, 0.45, 0.6)
		fileira.add_child(medalha)
		var barra := ProgressBar.new()
		barra.show_percentage = false
		barra.custom_minimum_size.y = 10
		barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.max_value = maxi(1, int(m["proximo"]))
		barra.value = int(m["valor"]) if int(m["proximo"]) > 0 else barra.max_value
		EstiloMurilo.pintar_barra(barra, CORES_NIVEL[maxi(nivel, 1)])
		fileira.add_child(barra)
		_medalhas.add_child(linha)


## Margens e colunas pela janela: 3 colunas em pé, 6 deitado.
func _ajustar_layout() -> void:
	var tela := get_viewport().get_visible_rect().size
	var margem := 12.0 if tela.x < 600.0 or tela.y < 500.0 else 32.0
	_painel.offset_left = margem
	_painel.offset_right = -margem
	_painel.offset_top = margem
	_painel.offset_bottom = -margem
	var largura_util := tela.x - margem * 2.0 - 16.0
	_grade.columns = 6 if largura_util >= 6 * (LADO_RANHURA + 4.0) else 3
