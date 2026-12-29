class_name CadernoScreen
extends CanvasLayer
## Pokédex (Ciclo 9, 9D; D17; W17 plano §4.5/§10.4): cartões por número da Pokédex com
## miniatura, número, nome, tipos e selo de estado; abas por geração e por zona (ginásio),
## busca por nome/número e filtros de estado, tipo e forma (IndicePokedex). Construída só na
## primeira abertura e paginada: no máximo PAGINA cartões existem, reaproveitados entre abas.
## Não vista = "?" e "???", sem revelar nada; tipo, forma e busca só valem entre as vistas.
## Tocar num cartão abre o detalhe (DetalhePokedex: visor 3D, formas, evolução, exemplares).
## Cada modo tem a sua (vistas/capturadas no save do modo). Tecla J (ação "caderno") ou botão
## no diálogo da Lina; Esc fecha o detalhe e depois a Pokédex. Pilha: "caderno".
## UI-DETALHE (08/nov): moldura de pedra do tema, cabeçalho vermelho em pixel art com
## contadores em selos e barra do próximo prêmio, mundo desfocado atrás e entrada suave.

const PAGINA: int = 160
const VERMELHO: Color = Color("#d7263d")
const VERMELHO_ESCURO: Color = Color("#a51d2f")
const TEXTO: Color = Color("#f3efe4")
const TEXTO_SUAVE: Color = Color("#aab2c5")
const NUMERAIS: Array[String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"]

var aba: String = "g1"  ## "todas" | "g1".."g9" | "z:<tipo de ginásio>"
var pagina: int = 0

var _aberto: bool = false
var _estreita: bool = false  ## retrato de celular: o prêmio vai para a 2ª linha do cabeçalho
var _construida: bool = false
var _filtrados: Array[int] = []
var _painel: PanelContainer
var _contadores: Label
var _selos: HFlowContainer
var _selo_vistos: PanelContainer
var _selo_capturados: PanelContainer
var _barra_premio: ProgressBar
var _texto_premio: Label
var _abas: HBoxContainer
var _grupo_abas: ButtonGroup
var _busca: LineEdit
var _estado: OptionButton
var _tipo: OptionButton
var _forma: OptionButton
var _resumo: Label
var _paginador: HBoxContainer
var _pagina_texto: Label
var _rolagem: ScrollContainer
var _grade: GridContainer
var _lista: VBoxContainer
var _detalhe: DetalhePokedex
var _botao_fechar: Button
var _margem_interna: MarginContainer


func _ready() -> void:
	visible = false
	EventBus.caderno_requested.connect(_abrir)


func _unhandled_input(event: InputEvent) -> void:
	## Auditoria QA-023: Esc fecha como no diálogo; consumido, para a pausa não
	## abrir com o mesmo Esc depois que o jogo volta a PLAYING. Com o detalhe aberto,
	## o Esc volta para a grade.
	if _aberto and event.is_action_pressed("pausar"):
		if detalhe_aberto():
			fechar_detalhe()
		else:
			_fechar()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("caderno"):
		if _aberto:
			_fechar()
		elif GameState.current_state == GameState.State.PLAYING:
			_abrir()


func _abrir() -> void:
	if not _construida:
		_construir()
	_aberto = true
	visible = true
	GameState.abrir_tela("caderno")
	IndicePokedex.recalcular()
	fechar_detalhe()
	_ajustar_layout()
	_atualizar()
	EstiloMurilo.entrar(_painel)


func _fechar() -> void:
	_aberto = false
	visible = false
	if _detalhe != null:
		_detalhe.fechar()
	GameState.fechar_tela("caderno")


## --- Construção (só na primeira abertura) ---


func _construir() -> void:
	_construida = true
	var fundo := ColorRect.new()
	fundo.name = "Fundo"
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	EstiloMurilo.desfocar_fundo(fundo, 0.5)
	add_child(fundo)
	_painel = PanelContainer.new()
	_painel.name = "Painel"
	_painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_painel.add_theme_stylebox_override("panel", _moldura_painel())
	fundo.add_child(_painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 2)
	_painel.add_child(coluna)
	coluna.add_child(_montar_cabecalho())
	var margem := MarginContainer.new()
	_margem_interna = margem
	margem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 8)
	coluna.add_child(margem)
	_lista = VBoxContainer.new()
	_lista.name = "Lista"
	_lista.add_theme_constant_override("separation", 8)
	margem.add_child(_lista)
	_lista.add_child(_montar_abas())
	_lista.add_child(_montar_filtros())
	_lista.add_child(_montar_resumo())
	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lista.add_child(_rolagem)
	_grade = GridContainer.new()
	_grade.name = "Grade"
	_grade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grade.add_theme_constant_override("h_separation", 8)
	_grade.add_theme_constant_override("v_separation", 8)
	_rolagem.add_child(_grade)
	_detalhe = DetalhePokedex.new()
	_detalhe.name = "Detalhe"
	_detalhe.visible = false
	_detalhe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detalhe.voltar.connect(fechar_detalhe)
	margem.add_child(_detalhe)
	get_viewport().size_changed.connect(_ajustar_layout)


## Moldura de pedra do tema com margem interna menor (a grade precisa do espaço).
func _moldura_painel() -> StyleBox:
	var base := ThemeDB.get_project_theme().get_stylebox("panel", "PanelContainer")
	var caixa := base.duplicate() as StyleBox
	caixa.content_margin_left = 10  ## o miolo começa no 8º pixel da moldura
	caixa.content_margin_right = 10
	caixa.content_margin_top = 12
	caixa.content_margin_bottom = 12
	return caixa


func _montar_cabecalho() -> Control:
	var faixa := PanelContainer.new()
	faixa.name = "Cabecalho"
	faixa.add_theme_stylebox_override(
		"panel",
		CartaoPokedex.caixa_pixel(
			VERMELHO, CartaoPokedex.CONTORNO, 3, VERMELHO_ESCURO.darkened(0.2), [10, 4, 6, 8]
		)
	)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	faixa.add_child(linha)
	var lente := Control.new()  ## a "lente" azul da Pokédex, com as três luzinhas
	lente.custom_minimum_size = Vector2(34, 34)
	lente.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lente.draw.connect(_desenhar_lente.bind(lente))
	linha.add_child(lente)
	## Título e selos na mesma linha quando cabe; em tela estreita os selos descem.
	var textos := HFlowContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	textos.add_theme_constant_override("h_separation", 14)
	textos.add_theme_constant_override("v_separation", 2)
	linha.add_child(textos)
	var titulo := Label.new()
	titulo.name = "Titulo"
	titulo.theme_type_variation = &"Titulo"
	titulo.add_theme_font_size_override("font_size", 24)
	titulo.add_theme_color_override("font_color", Color.WHITE)
	titulo.text = "Pokédex"
	textos.add_child(titulo)
	_contadores = _rotulo(14, Color("#ffe3e6"))
	_contadores.name = "Contadores"
	_contadores.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_contadores.visible = false  ## texto completo (testes/leitor); na tela vão os selos
	textos.add_child(_contadores)
	_selos = HFlowContainer.new()
	_selos.name = "Selos"
	_selos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_selos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_selos.add_theme_constant_override("h_separation", 6)
	_selos.add_theme_constant_override("v_separation", 4)
	textos.add_child(_selos)
	_selo_vistos = EstiloMurilo.selo("", Color("#3a86ff"), "SeloVistos")
	_selos.add_child(_selo_vistos)
	_selo_capturados = EstiloMurilo.selo("", Color("#2fbf71"), "SeloCapturados")
	_selos.add_child(_selo_capturados)
	var premio := HBoxContainer.new()
	premio.name = "Premio"
	premio.add_theme_constant_override("separation", 6)
	_selos.add_child(premio)
	_barra_premio = EstiloMurilo.barra(0, 10, EstiloMurilo.OURO, 12.0, "BarraPremio")
	_barra_premio.custom_minimum_size.x = 72
	premio.add_child(_barra_premio)
	_texto_premio = Label.new()
	_texto_premio.name = "TextoPremio"
	_texto_premio.theme_type_variation = &"Legenda"
	_texto_premio.add_theme_color_override("font_color", Color("#ffe3e6"))
	premio.add_child(_texto_premio)
	_botao_fechar = Button.new()
	_botao_fechar.name = "BotaoFechar"
	_botao_fechar.text = "×"
	_botao_fechar.tooltip_text = "Fechar (J ou Esc)"
	_botao_fechar.custom_minimum_size = Vector2(44, 44)
	_botao_fechar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_botao_fechar.pressed.connect(_fechar)
	linha.add_child(_botao_fechar)
	return faixa


## Lente em pixel: aro branco com contorno, vidro azul com brilho, e as três luzinhas.
func _desenhar_lente(lente: Control) -> void:
	var px := 2.0
	var c := Vector2(15, 17)
	for r: Array in [[15.0, CartaoPokedex.CONTORNO], [13.0, Color.WHITE], [10.0, Color("#0b3d6e")]]:
		_disco_pixel(lente, c, float(r[0]), r[1], px)
	_disco_pixel(lente, c, 8.0, Color("#2e86de"), px)
	_disco_pixel(lente, c - Vector2(3, 3), 3.0, Color("#bfe3ff"), px)
	for i in 3:
		var cor: Color = [Color("#ff5a5f"), Color("#ffd23f"), Color("#4cd964")][i]
		lente.draw_rect(Rect2(30 + i * 0.0, 2 + i * 7.0, 4, 4), CartaoPokedex.CONTORNO)
		lente.draw_rect(Rect2(31, 3 + i * 7.0, 2, 2), cor)


func _disco_pixel(alvo: Control, centro: Vector2, raio: float, cor: Color, px: float) -> void:
	var y := -raio
	while y <= raio:
		var meia := floorf(sqrt(maxf(0.0, raio * raio - y * y)) / px) * px
		alvo.draw_rect(Rect2(centro.x - meia, centro.y + y, meia * 2.0, px), cor)
		y += px


## Uma tira rolável: Todas, I..IX (gerações) e as zonas na ordem da jornada.
func _montar_abas() -> Control:
	var tira := ScrollContainer.new()
	tira.name = "TiraAbas"
	tira.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tira.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER  ## arrasta ou roda
	tira.custom_minimum_size = Vector2(0, 48)
	_abas = HBoxContainer.new()
	_abas.name = "Abas"
	_abas.add_theme_constant_override("separation", 6)
	tira.add_child(_abas)
	_grupo_abas = ButtonGroup.new()
	_abas.add_child(_botao_aba("todas", "Todas", CartaoPokedex.DESTAQUE))
	for g in IndicePokedex.GERACOES:
		_abas.add_child(_botao_aba("g%d" % (g + 1), "Ger. " + NUMERAIS[g], CartaoPokedex.DESTAQUE))
	var zonas := IndicePokedex.zonas()
	for i in zonas.size():
		var tipo := zonas[i]
		_abas.add_child(
			_botao_aba(
				"z:" + tipo, "Zona %d · %s" % [i + 1, TabelaTipos.nome(tipo)], TabelaTipos.cor(tipo)
			)
		)
	return tira


func _botao_aba(id: String, texto: String, cor: Color) -> Button:
	var botao := Button.new()
	botao.name = id.replace(":", "_")
	botao.text = texto
	botao.toggle_mode = true
	botao.button_group = _grupo_abas
	botao.custom_minimum_size = Vector2(0, 44)
	botao.add_theme_font_size_override("font_size", 15)
	CartaoPokedex.estilizar_chip(botao, cor)
	botao.pressed.connect(mostrar_aba.bind(id))
	return botao


func _montar_filtros() -> Control:
	var filtros := HFlowContainer.new()
	filtros.name = "Filtros"
	filtros.add_theme_constant_override("h_separation", 6)
	filtros.add_theme_constant_override("v_separation", 6)
	_busca = LineEdit.new()
	_busca.name = "Busca"
	_busca.placeholder_text = "Buscar nome ou nº"
	_busca.clear_button_enabled = true
	_busca.custom_minimum_size = Vector2(170, 44)
	_busca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_busca.text_changed.connect(func(_t: String) -> void: _ao_mudar_filtro())
	filtros.add_child(_busca)
	_estado = _opcoes("FiltroEstado", IndicePokedex.ESTADOS, IndicePokedex.ROTULOS_ESTADO)
	filtros.add_child(_estado)
	var tipos: Array[String] = ["todos"]
	tipos.append_array(TabelaTipos.TIPOS)
	var rotulos_tipo: Dictionary = {"todos": "Todos os tipos"}
	for tipo: String in TabelaTipos.TIPOS:
		rotulos_tipo[tipo] = TabelaTipos.nome(tipo)
	_tipo = _opcoes("FiltroTipo", tipos, rotulos_tipo)
	filtros.add_child(_tipo)
	_forma = _opcoes("FiltroForma", IndicePokedex.FORMAS, IndicePokedex.ROTULOS_FORMA)
	filtros.add_child(_forma)
	return filtros


func _opcoes(nome: String, chaves: Array[String], rotulos: Dictionary) -> OptionButton:
	var opcoes := OptionButton.new()
	opcoes.name = nome
	opcoes.custom_minimum_size = Vector2(104, 44)
	opcoes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opcoes.fit_to_longest_item = false
	opcoes.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	opcoes.clip_text = true
	opcoes.add_theme_font_size_override("font_size", 15)
	## Discreto (quem chama atenção são os cartões): bloco escuro; dourado ao passar.
	var campo := CartaoPokedex.caixa_pixel(
		Color("#262c3d"), CartaoPokedex.CONTORNO, 2, Color("#161a24"), [10, 4, 10, 6]
	)
	var campo_realce := CartaoPokedex.caixa_pixel(
		Color("#2e3549"), CartaoPokedex.DESTAQUE, 2, Color("#161a24"), [10, 4, 10, 6]
	)
	for estado: String in ["normal", "pressed"]:
		opcoes.add_theme_stylebox_override(estado, campo)
	for estado: String in ["hover", "hover_pressed"]:
		opcoes.add_theme_stylebox_override(estado, campo_realce)
	opcoes.add_theme_color_override("font_hover_color", Color.WHITE)
	for chave: String in chaves:
		opcoes.add_item(String(rotulos[chave]))
		opcoes.set_item_metadata(opcoes.item_count - 1, chave)
	opcoes.item_selected.connect(func(_i: int) -> void: _ao_mudar_filtro())
	return opcoes


func _montar_resumo() -> Control:
	var linha := HBoxContainer.new()
	linha.name = "LinhaResumo"
	_resumo = _rotulo(15, EstiloMurilo.OURO)
	_resumo.name = "Resumo"
	_resumo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	linha.add_child(_resumo)
	_paginador = HBoxContainer.new()
	_paginador.name = "Paginador"
	linha.add_child(_paginador)
	var anterior := Button.new()
	anterior.name = "Anterior"
	anterior.text = "‹"
	anterior.custom_minimum_size = Vector2(44, 44)
	anterior.pressed.connect(func() -> void: ir_para_pagina(pagina - 1))
	_paginador.add_child(anterior)
	_pagina_texto = _rotulo(15, TEXTO)
	_paginador.add_child(_pagina_texto)
	var proxima := Button.new()
	proxima.name = "Proxima"
	proxima.text = "›"
	proxima.custom_minimum_size = Vector2(44, 44)
	proxima.pressed.connect(func() -> void: ir_para_pagina(pagina + 1))
	_paginador.add_child(proxima)
	return linha


## --- Abas, filtros e página ---


func mostrar_aba(id: String) -> void:
	aba = id
	pagina = 0
	if _construida:
		var botao := _abas.get_node_or_null(id.replace(":", "_")) as Button
		if botao != null:
			botao.button_pressed = true  ## o grupo solta a aba anterior (só "pressed" troca de aba)
			(_abas.get_parent() as ScrollContainer).ensure_control_visible(botao)
		_atualizar()


func ir_para_pagina(nova: int) -> void:
	pagina = clampi(nova, 0, maxi(0, total_paginas() - 1))
	_preencher_pagina()


## Atalho dos testes e da Lina: "capturado", "encontrado"... (IndicePokedex.ESTADOS).
func filtrar(estado: String) -> void:
	_estado.select(maxi(0, IndicePokedex.ESTADOS.find(estado)))
	_ao_mudar_filtro()


func filtrar_tipo(tipo: String) -> void:
	_tipo.select(maxi(0, TabelaTipos.TIPOS.find(tipo) + 1))
	_ao_mudar_filtro()


func filtrar_forma(forma: String) -> void:
	_forma.select(maxi(0, IndicePokedex.FORMAS.find(forma)))
	_ao_mudar_filtro()


func buscar(texto: String) -> void:
	_busca.text = texto
	_ao_mudar_filtro()


func _ao_mudar_filtro() -> void:
	pagina = 0
	_atualizar()


func filtros_atuais() -> Dictionary:
	return {
		"estado": String(_estado.get_selected_metadata()),
		"tipo": String(_tipo.get_selected_metadata()),
		"forma": String(_forma.get_selected_metadata()),
		"busca": _busca.text,
	}


## Números da aba (a busca procura na Pokédex inteira, não só na aba).
func numeros_da_aba() -> Array[int]:
	if _busca != null and _busca.text.strip_edges() != "":
		return IndicePokedex.numeros()
	if aba.begins_with("z:"):
		return IndicePokedex.numeros_da_zona(aba.substr(2))
	if aba.begins_with("g"):
		return IndicePokedex.numeros_da_geracao(aba.substr(1).to_int())
	return IndicePokedex.numeros()


func total_paginas() -> int:
	return maxi(1, ceili(_filtrados.size() / float(PAGINA)))


## Números dos cartões visíveis na página atual, em ordem.
func numeros_exibidos() -> Array[int]:
	var nums: Array[int] = []
	for cartao: Node in _grade.get_children():
		if (cartao as CartaoPokedex).visible:
			nums.append((cartao as CartaoPokedex).num)
	return nums


## Cartão do número na página atual (null fora dela).
func cartao(num: int) -> CartaoPokedex:
	for filho: Node in _grade.get_children():
		var c := filho as CartaoPokedex
		if c.visible and c.num == num:
			return c
	return null


func _atualizar() -> void:
	var todos := IndicePokedex.numeros()
	var total := IndicePokedex.contagem(todos)
	_contadores.text = (
		"Vistos %d · Capturados %d/%d%s"
		% [
			total["vistos"],
			total["capturados"],
			total["total"],
			texto_proximo_marco().replace(" · ", "\n") if _estreita else texto_proximo_marco()
		]
	)
	_atualizar_selos(total)
	var da_aba := numeros_da_aba()
	_filtrados = IndicePokedex.filtrar(da_aba, filtros_atuais())
	var parcial := IndicePokedex.contagem(da_aba)
	var nome_aba := _nome_da_aba()
	_resumo.text = (
		"%s · %d/%d vistos · %d capturados"
		% [nome_aba, parcial["vistos"], parcial["total"], parcial["capturados"]]
	)
	if _filtrados.size() != da_aba.size():
		_resumo.text += " · mostrando %d" % _filtrados.size()
	pagina = clampi(pagina, 0, total_paginas() - 1)
	_preencher_pagina()


func _atualizar_selos(total: Dictionary) -> void:
	(_selo_vistos.get_node("Texto") as Label).text = "VISTOS %d" % total["vistos"]
	(_selo_capturados.get_node("Texto") as Label).text = (
		"CAPTURADOS %d/%d" % [total["capturados"], total["total"]]
	)
	var marco := {} if ModoCriativo.ativo() else RecompensasPokedex.proximo()
	var premio := _barra_premio.get_parent() as Control
	premio.visible = not marco.is_empty()
	if marco.is_empty():
		return
	var meta := int(marco["capturadas"])
	_barra_premio.max_value = meta
	_barra_premio.value = mini(int(total["capturados"]), meta)
	_texto_premio.text = "Prêmio %d/%d" % [int(total["capturados"]), meta]


func _nome_da_aba() -> String:
	if _busca.text.strip_edges() != "":
		return "Busca na Pokédex toda"
	if aba.begins_with("z:"):
		var tipo := aba.substr(2)
		return "Zona %d · %s" % [IndicePokedex.zonas().find(tipo) + 1, TabelaTipos.nome(tipo)]
	if aba.begins_with("g"):
		return "Geração " + NUMERAIS[clampi(aba.substr(1).to_int() - 1, 0, 8)]
	return "Todas"


## Configura até PAGINA cartões (criados uma vez, sob demanda) com a página atual.
func _preencher_pagina() -> void:
	var inicio := pagina * PAGINA
	var nums := _filtrados.slice(inicio, mini(inicio + PAGINA, _filtrados.size()))
	while _grade.get_child_count() < nums.size():
		var novo := CartaoPokedex.new()
		novo.pressed.connect(_ao_tocar_cartao.bind(novo))
		_grade.add_child(novo)
	for i in _grade.get_child_count():
		_grade.get_child(i).name = "c%d" % i  ## nomes livres antes de renomear pela espécie
	for i in _grade.get_child_count():
		var c := _grade.get_child(i) as CartaoPokedex
		c.visible = i < nums.size()
		if c.visible:
			c.configurar(nums[i])
			c.name = IndicePokedex.id_base(nums[i])
	_paginador.visible = total_paginas() > 1
	_pagina_texto.text = "%d/%d" % [pagina + 1, total_paginas()]
	_rolagem.scroll_vertical = 0


func _ao_tocar_cartao(c: CartaoPokedex) -> void:
	abrir_detalhe(c.num)


## --- Detalhe ---


## Abre o detalhe do número; não vista não abre (continua oculta).
func abrir_detalhe(num: int) -> bool:
	if not IndicePokedex.visto(num):
		return false
	_lista.visible = false
	_detalhe.visible = true
	_detalhe.mostrar_numero(num)
	return true


func fechar_detalhe() -> void:
	if _detalhe == null:
		return
	_detalhe.visible = false
	_detalhe.fechar()
	_lista.visible = true


func detalhe_aberto() -> bool:
	return _detalhe != null and _detalhe.visible


func detalhe() -> DetalhePokedex:
	return _detalhe


## --- Layout ---


func _ajustar_layout() -> void:
	if not _construida:
		return
	var tela := get_viewport().get_visible_rect().size
	var estreita := tela.x < 600.0
	if estreita != _estreita:
		_estreita = estreita
		if _aberto:
			_atualizar()
	var margem := 8.0 if estreita or tela.y < 500.0 else 24.0
	_painel.offset_left = margem
	_painel.offset_right = -margem
	_painel.offset_top = margem
	_painel.offset_bottom = -margem
	var interna := 0 if estreita else 8
	_margem_interna.add_theme_constant_override("margin_left", interna)
	_margem_interna.add_theme_constant_override("margin_right", interna)
	## moldura (2 x 10), margens internas e barra de rolagem
	var largura := tela.x - margem * 2.0 - 20.0 - interna * 2.0 - 10.0
	var passo := CartaoPokedex.LARGURA_MIN + 8.0
	_grade.columns = maxi(2, int((largura + 8.0) / passo))
	var paisagem := tela.x > tela.y and tela.x >= 700.0
	## H-004: 0,42 (era 0,5) para os botões Parado/Andar/Feliz/Grito caberem em 1280x673.
	_detalhe.ajustar(paisagem, clampf(tela.y * (0.42 if paisagem else 0.32), 180.0, 420.0))


func _rotulo(tamanho: int, cor: Color) -> Label:
	var rotulo := Label.new()
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	return rotulo


## --- Textos da ficha (também usados pelo detalhe e pelos testes) ---


## Espécies do catálogo pela ordem do número da Pokédex.
static func ids_em_ordem() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(CreatureRegistry.todos_os_ids())
	ids.sort_custom(
		func(a: String, b: String) -> bool:
			return (
				CreatureRegistry.get_creature(a).numero_dex
				< CreatureRegistry.get_creature(b).numero_dex
			)
	)
	return ids


static func texto_proximo_marco() -> String:
	if ModoCriativo.ativo():
		return ""
	var marco := RecompensasPokedex.proximo()
	if marco.is_empty():
		return " · todos os prêmios da Pokédex recebidos"
	return " · próximo prêmio com %d capturados" % int(marco["capturadas"])


static func texto_detalhe(especie_id: String) -> String:
	var def := CreatureRegistry.get_creature(especie_id)
	if def == null or not GameState.especies_vistas.has(especie_id):
		return "Ainda não visto."
	var tipos: Array[String] = []
	for tipo: String in def.tipos:
		tipos.append(TabelaTipos.nome(tipo))
	var linhas: Array[String] = [
		"#%03d %s" % [def.numero_dex, def.nome], "Tipo: %s" % "/".join(tipos), def.descricao
	]
	var evolucoes: Array[String] = []
	for evolucao: Dictionary in def.evolucoes:
		var proxima := CreatureRegistry.get_creature(String(evolucao.get("para", "")))
		if proxima != null:
			evolucoes.append("%s (%s)" % [proxima.nome, texto_metodo(evolucao)])
	if evolucoes.is_empty():
		linhas.append("Não evolui mais.")
	else:
		linhas.append("Evolui para " + ", ".join(evolucoes) + ".")
	var estado := CadernoRegistro.estado(especie_id)
	if estado == "evoluido":
		linhas.append("Capturado (Evoluído)")
	elif estado == "capturado":
		linhas.append("Capturado")
	linhas.append_array(linhas_da_ficha(def))
	return "\n".join(PackedStringArray(linhas))


## Ficha extra (também no detalhe): raridade, habitat, cadeia, atributos base e golpes.
static func linhas_da_ficha(def: CreatureDef) -> Array[String]:
	var habitats: Array[String] = []
	for bioma_id: String in def.habitat:
		var bioma := BiomeRegistry.get_bioma(bioma_id)
		habitats.append(bioma.nome if bioma != null else bioma_id)
	var linhas: Array[String] = [
		(
			"Raridade: %s · Captura: %d/255%s"
			% [def.raridade, def.taxa_captura, " · Forma Mega" if def.forma == "mega" else ""]
		),
		(
			"Onde vive: %s (%s)"
			% [
				", ".join(PackedStringArray(habitats)) if habitats else "não aparece na natureza",
				"de noite" if def.periodo_spawn == "noite" else "de dia",
			]
		),
		"Cadeia: " + " » ".join(PackedStringArray(cadeia_evolutiva(def.especie_id))),
	]
	var base := def.base
	(
		linhas
		. append(
			(
				"Base: PS %d · At %d · Df %d · AtE %d · DfE %d · Vel %d"
				% [
					int(base.get("hp", 0)),
					int(base.get("atk", 0)),
					int(base.get("def", 0)),
					int(base.get("spa", 0)),
					int(base.get("spd", 0)),
					int(base.get("spe", 0)),
				]
			)
		)
	)
	var golpes: Array[String] = []
	for par: Array in def.golpes_por_nivel.slice(0, 6):
		var golpe := AttackRegistry.get_ataque(String(par[1]))
		golpes.append("%s (Nv.%d)" % [golpe.nome if golpe else String(par[1]), int(par[0])])
	linhas.append("Golpes: " + ", ".join(PackedStringArray(golpes)))
	var tem := 0
	for lista: Array[CreatureInstance] in [GameState.equipe_cubelins, GameState.deposito_cubelins]:
		for instancia: CreatureInstance in lista:
			if instancia.especie_id == def.especie_id:
				tem += 1
	linhas.append("Você tem: %d" % tem)
	return linhas


## Da forma mais básica até a espécie e as próximas (só nomes já vistos; o
## resto aparece como "???" para não revelar quem ainda não foi visto).
static func cadeia_evolutiva(especie_id: String) -> Array[String]:
	var anteriores: Dictionary = {}
	for id: String in CreatureRegistry.todos_os_ids():
		for evolucao: Dictionary in CreatureRegistry.get_creature(id).evolucoes:
			anteriores[String(evolucao.get("para", ""))] = id
	var raiz := especie_id
	while anteriores.has(raiz) and anteriores[raiz] != especie_id:
		raiz = anteriores[raiz]
	var cadeia: Array[String] = []
	var atual := raiz
	while atual != "" and cadeia.size() < 4:
		cadeia.append(_nome_se_visto(atual))
		var def := CreatureRegistry.get_creature(atual)
		var proximos: Array[String] = []
		for evolucao: Dictionary in def.evolucoes:
			if CreatureRegistry.get_creature(String(evolucao.get("para", ""))) != null:
				proximos.append(String(evolucao.get("para", "")))
		if proximos.size() > 1:
			var nomes: Array[String] = []
			for id: String in proximos:
				nomes.append(_nome_se_visto(id))
			cadeia.append("/".join(PackedStringArray(nomes)))
			break
		atual = proximos[0] if proximos.size() == 1 else ""
	return cadeia


static func _nome_se_visto(especie_id: String) -> String:
	if GameState.especies_vistas.has(especie_id):
		return CreatureRegistry.get_creature(especie_id).nome
	return "???"


static func texto_metodo(evolucao: Dictionary) -> String:
	var valor: Variant = evolucao.get("valor", "")
	match String(evolucao.get("metodo", "")):
		"nivel", "especial":
			return "nível %d" % int(valor)
		"amizade":
			return "amizade" + (" de " + String(valor) if String(valor) != "" else "")
		"pedra":
			var item := ItemRegistry.get_item(String(valor))
			return item.nome if item != null else String(valor)
		"troca":
			return "troca" + (" segurando item" if String(valor) != "" else "")
	return "?"
