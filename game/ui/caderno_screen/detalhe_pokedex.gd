class_name DetalhePokedex
extends PanelContainer
## Detalhe de um número da Pokédex (W17): visualizador 3D (girar, aproximar, animações e
## grito), formas como abas (as não vistas ficam "???" e travadas), cadeia de evolução em
## linhas "A → método + 10 batalhas selvagens → B", exemplares do jogador com n/10,
## "Elegível" e "Pode evoluir com poção", e a ficha de sempre (CadernoScreen.linhas_da_ficha).
## Retrato: tudo em coluna; paisagem: visor à esquerda e informações à direita.
## UI-DETALHE (08/nov): cartão de pixel do tema, palco do visor com faixa na cor do tipo,
## títulos de seção com fio dourado, atributos base em barras desenhadas, passos de
## evolução em cartões e exemplares com a barra n/10 de batalhas.

signal voltar

const FUNDO_VISOR: Color = Color("#262c3d")
const TEXTO: Color = Color("#f3efe4")
const TEXTO_SUAVE: Color = Color("#aab2c5")
const SECAO: Color = Color("#e3a72f")
## Atributos base em barras (rótulo, chave, cor); 255 é o teto dos atributos base.
const ATRIBUTOS: Array = [
	["PS", "hp", Color("#ff5959")],
	["At", "atk", Color("#f5ac78")],
	["Df", "def", Color("#fae078")],
	["AtE", "spa", Color("#9db7f5")],
	["DfE", "spd", Color("#a7db8d")],
	["Vel", "spe", Color("#fa92b2")],
]
const ATRIBUTO_MAX: float = 255.0
const ANIMACOES: Array = [
	["Parado", "idle"], ["Andar", "walk"], ["Feliz", "feliz"], ["Grito", "grito"]
]

var num: int = 0
var especie_id: String = ""

var _titulo: Label
var _abas: HFlowContainer
var _corpo: BoxContainer
var _visor: VisorPokemon
var _moldura: PanelContainer
var _tipos: HBoxContainer
var _estado: Label
var _medidas: Label
var _descricao: Label
var _evolucao: VBoxContainer
var _exemplares: VBoxContainer
var _ficha: Label
var _atributos: GridContainer


func _init() -> void:
	theme_type_variation = &"Cartao"
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rolagem)
	var margem := MarginContainer.new()
	margem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 6)
	rolagem.add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var botao_voltar := Button.new()
	botao_voltar.name = "BotaoVoltar"
	botao_voltar.text = "‹ Voltar"
	botao_voltar.custom_minimum_size = Vector2(96, 44)
	botao_voltar.pressed.connect(func() -> void: voltar.emit())
	topo.add_child(botao_voltar)
	_titulo = Label.new()
	_titulo.theme_type_variation = &"Titulo"
	_titulo.add_theme_font_size_override("font_size", 24)
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	topo.add_child(_titulo)
	_abas = HFlowContainer.new()
	_abas.name = "AbasFormas"
	coluna.add_child(_abas)
	_corpo = BoxContainer.new()
	_corpo.add_theme_constant_override("separation", 14)
	coluna.add_child(_corpo)
	_corpo.add_child(_montar_visor())
	_corpo.add_child(_montar_info())


func _montar_visor() -> Control:
	var caixa := VBoxContainer.new()
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_moldura = PanelContainer.new()
	_moldura.name = "Palco"
	_pintar_palco(Color("#3a4258"))
	caixa.add_child(_moldura)
	_visor = VisorPokemon.new()
	_visor.name = "Visor"
	_visor.custom_minimum_size = Vector2(0, 240)
	_moldura.add_child(_visor)
	var dica := _rotulo(13, TEXTO_SUAVE)
	dica.text = "Arraste para girar · roda ou pinça aproxima"
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(dica)
	var botoes := HFlowContainer.new()
	botoes.name = "Animacoes"
	botoes.alignment = FlowContainer.ALIGNMENT_CENTER
	caixa.add_child(botoes)
	for par: Array in ANIMACOES:
		var botao := _botao(String(par[0]))
		botao.name = String(par[1])
		botao.pressed.connect(_visor.animar.bind(String(par[1])))
		botoes.add_child(botao)
	var menos := _botao("−")
	menos.pressed.connect(_visor.aproximar.bind(1.0 / 1.2))
	botoes.add_child(menos)
	var mais := _botao("+")
	mais.pressed.connect(_visor.aproximar.bind(1.2))
	botoes.add_child(mais)
	return caixa


func _montar_info() -> Control:
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 8)
	var linha := HFlowContainer.new()
	linha.add_theme_constant_override("h_separation", 6)
	info.add_child(linha)
	_tipos = HBoxContainer.new()
	_tipos.add_theme_constant_override("separation", 4)
	linha.add_child(_tipos)
	_estado = _rotulo(15, TEXTO)
	linha.add_child(_estado)
	_medidas = _rotulo(15, TEXTO_SUAVE)
	_medidas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_medidas)
	_descricao = _rotulo(17, TEXTO)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_descricao)
	info.add_child(_titulo_secao("Evolução"))
	_evolucao = VBoxContainer.new()
	_evolucao.name = "Evolucao"
	_evolucao.add_theme_constant_override("separation", 6)
	info.add_child(_evolucao)
	info.add_child(_titulo_secao("Seus exemplares"))
	_exemplares = VBoxContainer.new()
	_exemplares.name = "Exemplares"
	info.add_child(_exemplares)
	info.add_child(_titulo_secao("Atributos base"))
	_atributos = GridContainer.new()
	_atributos.name = "Atributos"
	_atributos.columns = 3
	_atributos.add_theme_constant_override("h_separation", 8)
	_atributos.add_theme_constant_override("v_separation", 4)
	info.add_child(_atributos)
	for par: Array in ATRIBUTOS:
		var nome := _rotulo(14, TEXTO_SUAVE)
		nome.text = String(par[0])
		nome.custom_minimum_size.x = 34
		_atributos.add_child(nome)
		var barra := EstiloMurilo.barra(0, ATRIBUTO_MAX, par[2], 12.0, "Barra_" + String(par[1]))
		barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_atributos.add_child(barra)
		var valor := _rotulo(14, TEXTO)
		valor.name = "Valor_" + String(par[1])
		valor.custom_minimum_size.x = 30
		valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_atributos.add_child(valor)
	info.add_child(_titulo_secao("Ficha"))
	_ficha = _rotulo(15, TEXTO_SUAVE)
	_ficha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(_ficha)
	return info


## Palco do visor: bloco escuro com a faixa de baixo na cor do (primeiro) tipo.
func _pintar_palco(cor_tipo: Color) -> void:
	_moldura.add_theme_stylebox_override(
		"panel",
		CartaoPokedex.caixa_pixel(
			FUNDO_VISOR, CartaoPokedex.CONTORNO, 4, cor_tipo.darkened(0.25), [4, 4, 4, 10]
		)
	)


## Retrato (vertical) ou paisagem (visor ao lado das informações).
func ajustar(paisagem: bool, altura_visor: float) -> void:
	_corpo.vertical = not paisagem
	_visor.custom_minimum_size.y = altura_visor


## Abre no número, na forma vista preferida.
func mostrar_numero(novo_num: int) -> void:
	num = novo_num
	mostrar_forma(IndicePokedex.id_exibido(num))


func mostrar_forma(id: String) -> void:
	especie_id = id
	var def := CreatureRegistry.get_creature(id)
	_titulo.text = "#%03d %s" % [num, def.nome]
	_montar_abas()
	_visor.mostrar(def)
	for filho: Node in _tipos.get_children():
		filho.queue_free()
	for tipo: String in def.tipos:
		_tipos.add_child(CartaoPokedex.pilula_tipo(tipo, 15))
	if not def.tipos.is_empty():
		_pintar_palco(TabelaTipos.cor(def.tipos[0]))
	for par: Array in ATRIBUTOS:
		var chave := String(par[1])
		var valor := int(def.base.get(chave, 0))
		(_atributos.get_node("Barra_" + chave) as ProgressBar).value = valor
		(_atributos.get_node("Valor_" + chave) as Label).text = str(valor)
	_estado.text = texto_estado(id)
	var medidas: Array[String] = []
	if def.categoria != "":
		medidas.append("Pokémon %s" % def.categoria)
	if def.altura > 0.0:
		medidas.append("%.1f m · %.1f kg" % [def.altura, def.peso])
	medidas.append("Geração %d" % def.geracao)
	_medidas.text = " · ".join(PackedStringArray(medidas))
	_descricao.text = def.descricao
	_montar_evolucao(id)
	_montar_exemplares()
	var ficha: Array[String] = []
	for linha: String in CadernoScreen.linhas_da_ficha(def):
		if linha.begins_with("Cadeia:") or linha.begins_with("Você tem:"):
			continue  ## cadeia e exemplares já têm seção própria
		if linha.begins_with("Base:"):
			continue  ## atributos base viram barras
		ficha.append(linha)
	_ficha.text = "\n".join(PackedStringArray(ficha))


func fechar() -> void:
	_visor.mostrar(null)


func visor() -> VisorPokemon:
	return _visor


static func texto_estado(id: String) -> String:
	var partes: Array[String] = []
	match CadernoRegistro.estado(id):
		"evoluido":
			partes.append("• Capturado (Evoluído)")
		"capturado":
			partes.append("• Capturado")
		_:
			partes.append("– Visto, falta capturar")
	if IndicePokedex.disponivel(CreatureRegistry.get_creature(id).numero_dex):
		partes.append("dá para capturar agora")
	var lendario := Lendarios.texto_pokedex(GameState.campanha, id)
	if lendario != "":
		partes.append(lendario)
	return " · ".join(PackedStringArray(partes))


func _montar_abas() -> void:
	for filho: Node in _abas.get_children():
		filho.queue_free()
	var ids := IndicePokedex.ids_do_numero(num)
	_abas.visible = ids.size() > 1
	if ids.size() <= 1:
		return
	for id: String in ids:
		var def := CreatureRegistry.get_creature(id)
		var vista := GameState.especies_vistas.has(id)
		var botao := _botao(nome_da_forma(def) if vista else "???")
		botao.name = id
		botao.toggle_mode = true
		CartaoPokedex.estilizar_chip(botao, CartaoPokedex.DESTAQUE)
		botao.button_pressed = id == especie_id
		botao.disabled = not vista
		botao.pressed.connect(mostrar_forma.bind(id))
		_abas.add_child(botao)


static func nome_da_forma(def: CreatureDef) -> String:
	if def.especie_base == def.especie_id and def.forma == "":
		return "Normal" if def.forma_nome == "" else def.forma_nome
	return def.forma_nome if def.forma_nome != "" else def.forma.capitalize()


## Uma linha por passo da cadeia: [de] → método · 10 batalhas selvagens → [para].
func _montar_evolucao(id: String) -> void:
	for filho: Node in _evolucao.get_children():
		filho.queue_free()
	var passos := passos_da_cadeia(id)
	if passos.is_empty():
		var nada := _rotulo(15, TEXTO_SUAVE)
		nada.text = "Não evolui."
		_evolucao.add_child(nada)
		return
	for passo: Dictionary in passos:
		var cartao := PanelContainer.new()
		cartao.theme_type_variation = &"Cartao"
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 6)
		cartao.add_child(linha)
		linha.add_child(_chip(String(passo["de"])))
		var seta := _rotulo(14, TEXTO)
		seta.text = (
			"» %s\n+ %d batalhas selvagens"
			% [String(passo["metodo"]), CreatureInstance.BATALHAS_NECESSARIAS]
		)
		seta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		seta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		seta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(seta)
		linha.add_child(_chip(String(passo["para"])))
		_evolucao.add_child(cartao)


## Passos da linha evolutiva inteira do id (da raiz para frente): [{de, para, metodo}].
static func passos_da_cadeia(id: String) -> Array[Dictionary]:
	var raiz := id
	var guarda := 0
	while guarda < 5:
		var anterior := CreatureRegistry.get_creature(raiz).pre_evolucao
		if anterior == "" or CreatureRegistry.get_creature(anterior) == null:
			break
		raiz = anterior
		guarda += 1
	var passos: Array[Dictionary] = []
	var fila: Array[String] = [raiz]
	while not fila.is_empty() and passos.size() < 12:
		var atual: String = fila.pop_front()
		for evolucao: Dictionary in CreatureRegistry.get_creature(atual).evolucoes:
			var para := String(evolucao.get("para", ""))
			if CreatureRegistry.get_creature(para) == null:
				continue
			passos.append(
				{"de": atual, "para": para, "metodo": CadernoScreen.texto_metodo(evolucao)}
			)
			fila.append(para)
	return passos


func _chip(id: String) -> Control:
	var vista := GameState.especies_vistas.has(id)
	var def := CreatureRegistry.get_creature(id)
	var chip := VBoxContainer.new()
	chip.custom_minimum_size = Vector2(76, 0)
	chip.add_theme_constant_override("separation", 0)
	var imagem := TextureRect.new()
	imagem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	imagem.custom_minimum_size = Vector2(48, 48)
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagem.texture = IndicePokedex.miniatura_id(def.especie_id) if vista else null
	chip.add_child(imagem)
	var nome := _rotulo(14, TEXTO if vista else TEXTO_SUAVE)
	nome.text = def.nome if vista else "???"
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.add_child(nome)
	return chip


## Exemplares do jogador desta forma: nível, n/10, Elegível e poções que servem.
func _montar_exemplares() -> void:
	for filho: Node in _exemplares.get_children():
		filho.queue_free()
	var linhas := linhas_exemplares(especie_id)
	if linhas.is_empty():
		var vazio := _rotulo(15, TEXTO_SUAVE)
		vazio.text = "Você ainda não tem nenhum."
		_exemplares.add_child(vazio)
		return
	var instancias: Array[CreatureInstance] = []
	for lista: Array[CreatureInstance] in [GameState.equipe_cubelins, GameState.deposito_cubelins]:
		for instancia: CreatureInstance in lista:
			if instancia.especie_id == especie_id:
				instancias.append(instancia)
	for i in linhas.size():
		var texto := linhas[i]
		var cor := TEXTO
		if texto.ends_with("Elegível"):
			cor = CartaoPokedex.VERDE
		elif texto.ends_with("poção"):
			cor = SECAO
		var cartao := PanelContainer.new()
		cartao.theme_type_variation = &"Cartao"
		_exemplares.add_child(cartao)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		cartao.add_child(linha)
		var mini := EstiloMurilo.miniatura_pokemon(especie_id)
		if mini != null:
			linha.add_child(EstiloMurilo.imagem(mini, 36.0))
		var coluna := VBoxContainer.new()
		coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		coluna.add_theme_constant_override("separation", 3)
		linha.add_child(coluna)
		var rotulo := _rotulo(15, cor)
		rotulo.text = texto
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		coluna.add_child(rotulo)
		if i < instancias.size():
			var feitas := instancias[i].batalhas_selvagens
			var meta := CreatureInstance.BATALHAS_NECESSARIAS
			coluna.add_child(
				EstiloMurilo.barra(
					feitas,
					meta,
					EstiloMurilo.COR_VIDA_ALTA if feitas >= meta else EstiloMurilo.COR_XP,
					10.0,
					"BarraBatalhas"
				)
			)


static func linhas_exemplares(id: String) -> Array[String]:
	var linhas: Array[String] = []
	for lista: Array[CreatureInstance] in [GameState.equipe_cubelins, GameState.deposito_cubelins]:
		for instancia: CreatureInstance in lista:
			if instancia.especie_id != id:
				continue
			var partes: Array[String] = [
				"%s Nv.%d" % [instancia.nome_exibido(), instancia.nivel],
				(
					"%d/%d batalhas"
					% [instancia.batalhas_selvagens, CreatureInstance.BATALHAS_NECESSARIAS]
				),
			]
			if instancia.tem_evolucao():
				if instancia.evolucao_liberada() and not instancia.bloquear_evolucao:
					partes.append("Elegível")
				elif not Evolucao.pocoes_que_servem(instancia).is_empty():
					partes.append("Pode evoluir com poção")
			linhas.append(" · ".join(PackedStringArray(partes)))
	return linhas


## Título de seção: fio dourado em cima e o nome em Subtítulo.
func _titulo_secao(texto: String) -> Control:
	var caixa := VBoxContainer.new()
	caixa.name = "Secao_" + texto.replace(" ", "_")
	caixa.add_theme_constant_override("separation", 0)
	caixa.add_child(EstiloMurilo.separador())
	var rotulo := Label.new()
	rotulo.theme_type_variation = &"Subtitulo"
	rotulo.add_theme_font_size_override("font_size", 17)
	rotulo.text = texto.to_upper()
	caixa.add_child(rotulo)
	return caixa


func _rotulo(tamanho: int, cor: Color) -> Label:
	var rotulo := Label.new()
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	return rotulo


func _botao(texto: String) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = Vector2(44, 44)
	botao.add_theme_font_size_override("font_size", 16)
	return botao
