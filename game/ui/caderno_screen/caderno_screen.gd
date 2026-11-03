class_name CadernoScreen
extends CanvasLayer
## Caderno de Cubelins (Ciclo 9, 9D): grade das 18 formas. Não vista = silhueta
## cinza; vista = cor e nome; capturada ganha o selo "Capturado". Tecla J
## (ação "caderno") ou botão no diálogo da Lina. Entra na pilha como "caderno".

const COR_SILHUETA: Color = Color(0.35, 0.35, 0.38)
const COLUNAS: int = 6

var _aberto: bool = false
var _botoes: Dictionary = {}  ## especie_id -> Button

@onready var _grade: GridContainer = $Control/Painel/Margem/VBox/Grade
@onready var _detalhe: Label = $Control/Painel/Margem/VBox/Detalhe
@onready var _botao_fechar: Button = $Control/Painel/Margem/VBox/BotaoFechar


func _ready() -> void:
	visible = false
	_grade.columns = COLUNAS
	_botao_fechar.pressed.connect(_fechar)
	EventBus.caderno_requested.connect(_abrir)
	for especie_id: String in CreatureRegistry.todos_os_ids():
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
	_detalhe.text = "Escolha um Cubelin para ver os detalhes."


func _fechar() -> void:
	_aberto = false
	visible = false
	GameState.fechar_tela("caderno")


func _atualizar() -> void:
	for especie_id: String in _botoes:
		var botao: Button = _botoes[especie_id]
		var def := CreatureRegistry.get_creature(especie_id)
		if GameState.especies_vistas.has(especie_id):
			botao.text = def.nome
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
