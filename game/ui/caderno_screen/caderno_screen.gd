class_name CadernoScreen
extends CanvasLayer
## Pokédex (Ciclo 9, 9D; D17): grade rolável de todas as espécies em ordem de
## número. Não vista = "???" cinza, sem revelar nada; vista = número, cor e
## nome; capturada ganha o selo "Capturado" e a obtida por evolução, "Evoluído".
## Filtros por estado, raridade e tipo; busca por nome (só entre as vistas);
## ficha com atributos, habitat, cadeia evolutiva e golpes (ADR-043). Cada
## modo tem a sua (vistas/capturadas ficam no save do modo). Tecla J (ação
## "caderno") ou botão no diálogo da Lina. Pilha: "caderno".

const COR_SILHUETA: Color = Color(0.35, 0.35, 0.38)
const COLUNAS: int = 8
const SELOS: Dictionary = {"capturado": "\nCapturado", "evoluido": "\nEvoluído"}
const ROTULOS_FILTRO: Dictionary = {
	"todas": "Todas",
	"vistas": "Vistas",
	"capturadas": "Capturadas",
	"evoluidas": "Evoluídas",
	"nao_encontradas": "Não encontradas",
	"raras": "Raras e lendárias",
}
const RARAS: Array[String] = ["rara", "lendaria", "mitica"]

var _aberto: bool = false
var _botoes: Dictionary = {}  ## especie_id -> Button
var _filtros: Array[String] = []  ## chave de ROTULOS_FILTRO ou id do tipo
var _busca: LineEdit

@onready var _grade: GridContainer = $Control/Painel/Margem/VBox/Rolagem/Grade
@onready var _titulo: Label = $Control/Painel/Margem/VBox/Titulo
@onready var _filtro: OptionButton = $Control/Painel/Margem/VBox/Filtro
@onready var _detalhe: Label = $Control/Painel/Margem/VBox/Detalhe
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/BotaoFechar


func _ready() -> void:
	visible = false
	_grade.columns = COLUNAS
	_botao_fechar.pressed.connect(_fechar)
	EventBus.caderno_requested.connect(_abrir)
	_filtros.assign(ROTULOS_FILTRO.keys())
	_filtros.append_array(TabelaTipos.TIPOS)
	for filtro: String in _filtros:
		_filtro.add_item(String(ROTULOS_FILTRO.get(filtro, "Tipo " + TabelaTipos.nome(filtro))))
	_filtro.item_selected.connect(func(_i: int) -> void: _atualizar())
	_busca = LineEdit.new()
	_busca.name = "Busca"
	_busca.placeholder_text = "Buscar por nome ou número"
	_busca.text_changed.connect(func(_t: String) -> void: _atualizar())
	_filtro.get_parent().add_child(_busca)
	_filtro.get_parent().move_child(_busca, _filtro.get_index() + 1)
	_detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for especie_id: String in ids_em_ordem():
		var botao := Button.new()
		botao.name = especie_id
		botao.custom_minimum_size = Vector2(76, 64)
		botao.pressed.connect(selecionar.bind(especie_id))
		_grade.add_child(botao)
		_botoes[especie_id] = botao


func _unhandled_input(event: InputEvent) -> void:
	## Auditoria QA-023: Esc fecha como no diálogo; consumido, para a pausa não
	## abrir com o mesmo Esc depois que o jogo volta a PLAYING.
	if _aberto and event.is_action_pressed("pausar"):
		_fechar()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("caderno"):
		if _aberto:
			_fechar()
		elif GameState.current_state == GameState.State.PLAYING:
			_abrir()


func _abrir() -> void:
	_aberto = true
	visible = true
	GameState.abrir_tela("caderno")
	_atualizar()
	_detalhe.text = "Escolha um Pokémon para ver os detalhes."


func _fechar() -> void:
	_aberto = false
	visible = false
	GameState.fechar_tela("caderno")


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


## Um tipo só filtra espécies já vistas: não revela o tipo de quem não foi visto.
static func passa_no_filtro(especie_id: String, filtro: String) -> bool:
	var vista := GameState.especies_vistas.has(especie_id)
	var def := CreatureRegistry.get_creature(especie_id)
	match filtro:
		"todas":
			return true
		"vistas":
			return vista
		"capturadas":
			return GameState.especies_capturadas.has(especie_id)
		"evoluidas":
			return GameState.especies_evoluidas.has(especie_id)
		"nao_encontradas":
			return not vista
		"raras":
			return vista and RARAS.has(def.raridade)
	return vista and def.tipos.has(filtro)


## Busca por nome ou número, só entre as espécies já vistas.
static func passa_na_busca(especie_id: String, texto: String) -> bool:
	var busca := texto.strip_edges().to_lower()
	if busca == "":
		return true
	if not GameState.especies_vistas.has(especie_id):
		return false
	var def := CreatureRegistry.get_creature(especie_id)
	return def.nome.to_lower().contains(busca) or str(def.numero_dex) == busca.lstrip("#0")


func filtrar(filtro: String) -> void:
	_filtro.select(maxi(0, _filtros.find(filtro)))
	_atualizar()


func _atualizar() -> void:
	var filtro: String = _filtros[maxi(0, _filtro.selected)]
	_titulo.text = (
		"Pokédex: %d vistos, %d capturados, %d evoluídos de %d (J ou Esc fecha)%s"
		% [
			GameState.especies_vistas.size(),
			GameState.especies_capturadas.size(),
			GameState.especies_evoluidas.size(),
			_botoes.size(),
			texto_proximo_marco(),
		]
	)
	for especie_id: String in _botoes:
		var botao: Button = _botoes[especie_id]
		var def := CreatureRegistry.get_creature(especie_id)
		botao.visible = (
			passa_no_filtro(especie_id, filtro) and passa_na_busca(especie_id, _busca.text)
		)
		if GameState.especies_vistas.has(especie_id):
			botao.text = "#%03d\n%s" % [def.numero_dex, def.nome]
			botao.text += String(SELOS.get(CadernoRegistro.estado(especie_id), ""))
			botao.modulate = def.cor.lerp(Color.WHITE, 0.35)
		else:
			botao.text = "???"
			botao.modulate = COR_SILHUETA


static func texto_proximo_marco() -> String:
	if ModoCriativo.ativo():
		return ""
	var marco := RecompensasPokedex.proximo()
	if marco.is_empty():
		return " · todos os prêmios da Pokédex recebidos"
	return " · próximo prêmio com %d capturados" % int(marco["capturadas"])


func selecionar(especie_id: String) -> void:
	_detalhe.text = texto_detalhe(especie_id)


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
	linhas.append_array(_linhas_da_ficha(def))
	return "\n".join(PackedStringArray(linhas))


## Ficha extra: raridade, habitat, cadeia, atributos base e golpes.
static func _linhas_da_ficha(def: CreatureDef) -> Array[String]:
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
		"Cadeia: " + " → ".join(PackedStringArray(cadeia_evolutiva(def.especie_id))),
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
