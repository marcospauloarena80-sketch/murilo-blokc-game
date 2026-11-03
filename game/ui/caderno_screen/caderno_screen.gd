class_name CadernoScreen
extends CanvasLayer
## Pokédex (Ciclo 9, 9D; D17): grade rolável de todas as espécies em ordem de
## número. Não vista = "???" cinza, sem revelar nada; vista = número, cor e
## nome; capturada ganha o selo "Capturado". Filtro: todas, vistas, capturadas
## ou um tipo. Cada modo tem a sua (vistas/capturadas ficam no save do modo).
## Tecla J (ação "caderno") ou botão no diálogo da Lina. Pilha: "caderno".

const COR_SILHUETA: Color = Color(0.35, 0.35, 0.38)
const COLUNAS: int = 6

var _aberto: bool = false
var _botoes: Dictionary = {}  ## especie_id -> Button
var _filtros: Array[String] = []  ## "todas" | "vistas" | "capturadas" | id do tipo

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
	_filtros.assign(["todas", "vistas", "capturadas"])
	_filtros.append_array(TabelaTipos.TIPOS)
	for filtro: String in _filtros:
		var rotulos := {"todas": "Todas", "vistas": "Vistas", "capturadas": "Capturadas"}
		_filtro.add_item(String(rotulos.get(filtro, "Tipo " + TabelaTipos.nome(filtro))))
	_filtro.item_selected.connect(func(_i: int) -> void: _atualizar())
	for especie_id: String in ids_em_ordem():
		var botao := Button.new()
		botao.name = especie_id
		botao.custom_minimum_size = Vector2(76, 64)
		botao.pressed.connect(selecionar.bind(especie_id))
		_grade.add_child(botao)
		_botoes[especie_id] = botao


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("caderno"):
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
	match filtro:
		"todas":
			return true
		"vistas":
			return vista
		"capturadas":
			return GameState.especies_capturadas.has(especie_id)
	return vista and CreatureRegistry.get_creature(especie_id).tipos.has(filtro)


func filtrar(filtro: String) -> void:
	_filtro.select(maxi(0, _filtros.find(filtro)))
	_atualizar()


func _atualizar() -> void:
	var filtro: String = _filtros[maxi(0, _filtro.selected)]
	_titulo.text = (
		"Pokédex: %d vistos, %d capturados de %d (J fecha)"
		% [
			GameState.especies_vistas.size(),
			GameState.especies_capturadas.size(),
			_botoes.size(),
		]
	)
	for especie_id: String in _botoes:
		var botao: Button = _botoes[especie_id]
		var def := CreatureRegistry.get_creature(especie_id)
		botao.visible = passa_no_filtro(especie_id, filtro)
		if GameState.especies_vistas.has(especie_id):
			botao.text = "#%03d\n%s" % [def.numero_dex, def.nome]
			if GameState.especies_capturadas.has(especie_id):
				botao.text += "\nCapturado"
			botao.modulate = def.cor.lerp(Color.WHITE, 0.35)
		else:
			botao.text = "???"
			botao.modulate = COR_SILHUETA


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
	if GameState.especies_capturadas.has(especie_id):
		linhas.append("Capturado")
	return "\n".join(PackedStringArray(linhas))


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
