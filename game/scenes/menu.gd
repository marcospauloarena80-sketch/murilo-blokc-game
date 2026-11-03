extends Control
## Menu principal: Novo Jogo / Continuar / Opções. Ver docs/02-ARQUITETURA.md §4.1 (F5).
## Ao fundo, o mundo de verdade (Frente 6D): um ChunkManager pequeno dentro de
## um SubViewport gera só os 3x3 chunks do centro e a câmera orbita devagar.

## Órbita da câmera do cenário: ponto olhado, raio, altura e velocidade angular.
const CENTRO_CENARIO := Vector3(64, 34, 64)
const RAIO_ORBITA: float = 22.0
const ALTURA_ORBITA: float = 42.0
const VELOCIDADE_ORBITA_RAD_S: float = 0.08

const DESCRICOES_DIFICULDADE: Dictionary = {
	"facil": "líderes em níveis mais baixos e adversários menos espertos",
	"media": "desafio equilibrado",
	"dificil": "líderes fortes, adversários espertos e prêmios maiores",
}

var _angulo_orbita: float = 0.0
## Painel de escolhas do menu (confirmação, dificuldade, Criativo).
var _painel: CenterContainer
var _botao_criativo: Button

@onready var _botao_novo_jogo: Button = $VBox/BotaoNovoJogo
@onready var _botao_continuar: Button = $VBox/BotaoContinuar
@onready var _botao_opcoes: Button = $VBox/BotaoOpcoes
@onready var _camera_cenario: Camera3D = $Cenario3D/SubViewport/Cenario/Camera3D
@onready var _opcoes: OptionsScreen = $OptionsScreen


func _ready() -> void:
	GameState.mudar_estado(GameState.State.MENU)
	## O ChunkManager do cenário não tem Player e, com veio_de_continuar ligado
	## (volta da pausa), ordenaria a fila pela posição salva; o menu é estado
	## limpo e a câmera olha pro centro do mundo. Continuar religa a flag.
	GameState.veio_de_continuar = false
	Opcoes.carregar()
	Opcoes.aplicar()
	SaveManager.modo_criativo = false
	_botao_continuar.disabled = not SaveManager.existe_save_aventura()
	_botao_criativo = Button.new()
	_botao_criativo.name = "BotaoCriativo"
	_botao_criativo.text = "Modo Criativo"
	_botao_criativo.pressed.connect(_ao_criativo)
	$VBox.add_child(_botao_criativo)
	$VBox.move_child(_botao_criativo, _botao_opcoes.get_index())
	_botao_novo_jogo.pressed.connect(_ao_novo_jogo)
	_botao_continuar.pressed.connect(_ao_continuar)
	_botao_opcoes.pressed.connect(_opcoes.abrir)
	_posicionar_camera()


func _process(delta: float) -> void:
	_angulo_orbita = fmod(_angulo_orbita + VELOCIDADE_ORBITA_RAD_S * delta, TAU)
	_posicionar_camera()


func _posicionar_camera() -> void:
	_camera_cenario.position = Vector3(
		CENTRO_CENARIO.x + cos(_angulo_orbita) * RAIO_ORBITA,
		ALTURA_ORBITA,
		CENTRO_CENARIO.z + sin(_angulo_orbita) * RAIO_ORBITA
	)
	_camera_cenario.look_at(CENTRO_CENARIO)


## Novo Jogo nunca apaga uma Aventura sem perguntar (D13); a anterior fica
## arquivada em user://saves/legado/ antes do primeiro salvamento da nova.
func _ao_novo_jogo() -> void:
	if SaveManager.existe_save_aventura():
		mostrar_escolhas(
			"Já existe uma Aventura salva. Começar outra substitui esse progresso. Tem certeza?",
			[{"texto": "Sim, começar uma nova Aventura", "acao": _escolher_dificuldade}]
		)
		return
	_escolher_dificuldade()


func _escolher_dificuldade() -> void:
	var opcoes: Array[Dictionary] = []
	for dificuldade: String in Campanha.DIFICULDADES:
		(
			opcoes
			. append(
				{
					"texto":
					(
						"%s — %s"
						% [
							Campanha.NOMES_DIFICULDADE[dificuldade],
							DESCRICOES_DIFICULDADE[dificuldade]
						]
					),
					"acao": iniciar_aventura.bind(dificuldade),
				}
			)
		)
	mostrar_escolhas("Escolha a dificuldade da Aventura", opcoes)


func iniciar_aventura(dificuldade: String) -> void:
	_esconder_escolhas()
	SaveManager.modo_criativo = false
	SaveManager.arquivar_aventura()
	GameState.reiniciar_para_novo_jogo(dificuldade)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _ao_criativo() -> void:
	var opcoes: Array[Dictionary] = []
	if SaveManager.existe_save_criativo():
		opcoes.append({"texto": "Continuar o mundo Criativo", "acao": continuar_criativo})
		(
			opcoes
			. append(
				{
					"texto": "Novo mundo Criativo (substitui o atual)",
					"acao":
					(
						mostrar_escolhas
						. bind(
							"O mundo Criativo atual será substituído. A Aventura não é afetada. Tem certeza?",
							[{"texto": "Sim, novo mundo Criativo", "acao": novo_criativo}]
						)
					),
				}
			)
		)
	else:
		opcoes.append({"texto": "Começar um mundo Criativo", "acao": novo_criativo})
	mostrar_escolhas(
		(
			"Modo Criativo: blocos sem fim, voo (tecla F), sem fome. Os ginásios "
			+ "liberados na Aventura podem ser desafiados como treino."
		),
		opcoes
	)


## Ginásios liberados no Criativo vêm da Aventura (só leitura).
func _campanha_da_aventura() -> Campanha:
	var dados := SaveManager.carregar_aventura()
	if dados.get("campanha") is Dictionary:
		return Campanha.carregar_serializado(dados["campanha"])
	var campanha := Campanha.new()
	campanha.iniciar(Campanha.FACIL, int(dados.get("seed", 0)))
	return campanha


func novo_criativo() -> void:
	_esconder_escolhas()
	var campanha := _campanha_da_aventura()
	SaveManager.modo_criativo = true
	ModoCriativo.iniciar(campanha)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func continuar_criativo() -> void:
	_esconder_escolhas()
	var campanha := _campanha_da_aventura()
	SaveManager.modo_criativo = true
	if not _carregar_save():
		SaveManager.modo_criativo = false
		return
	GameState.modo = GameState.MODO_CRIATIVO
	GameState.campanha = campanha
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func mostrar_escolhas(pergunta: String, opcoes: Array) -> void:
	_esconder_escolhas()
	## Tela inteira, centralizada e modal: os botões do menu atrás não recebem clique.
	_painel = CenterContainer.new()
	_painel.name = "PainelEscolhas"
	_painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_painel.mouse_filter = Control.MOUSE_FILTER_STOP
	var caixa := PanelContainer.new()
	caixa.custom_minimum_size = Vector2(560, 0)
	_painel.add_child(caixa)
	var vbox := VBoxContainer.new()
	caixa.add_child(vbox)
	var rotulo := Label.new()
	rotulo.text = pergunta
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(rotulo)
	for opcao: Dictionary in opcoes:
		var botao := Button.new()
		botao.text = String(opcao["texto"])
		botao.pressed.connect(opcao["acao"] as Callable)
		vbox.add_child(botao)
	var voltar := Button.new()
	voltar.name = "BotaoVoltar"
	voltar.text = "Voltar"
	voltar.pressed.connect(_esconder_escolhas)
	vbox.add_child(voltar)
	add_child(_painel)


func _esconder_escolhas() -> void:
	if _painel != null and is_instance_valid(_painel):
		_painel.queue_free()
	_painel = null


func _ao_continuar() -> void:
	SaveManager.modo_criativo = false
	if _carregar_save():
		get_tree().change_scene_to_file("res://scenes/main.tscn")


## Lê o save do modo atual do SaveManager para o GameState. false = sem save.
func _carregar_save() -> bool:
	var dados := SaveManager.carregar()
	if dados.is_empty():
		return false

	GameState.seed_atual = int(dados.get("seed", 0))
	GameState.tempo_de_jogo_seg = float(dados.get("tempo_de_jogo_seg", 0.0))
	GameState.ciclo_dia_noite_seg = float(
		dados.get("ciclo_dia_noite_seg", GameState.DURACAO_CICLO_SEG * 0.25)
	)
	GameState.vida_atual = int(dados.get("vida_atual", GameState.vida_maxima))
	GameState.fome_atual = int(dados.get("fome_atual", GameState.fome_maxima))
	GameState.energia_atual = int(dados.get("energia_atual", GameState.energia_maxima))
	GameState.hotbar_selecionado = int(dados.get("hotbar_selecionado", 0))

	GameState.aparencia_atual = CharacterAppearance.new()
	GameState.aparencia_atual.carregar_serializado(dados.get("aparencia", {}))

	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_hotbar.carregar_serializado(dados.get("hotbar", []))
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.inventario_mochila.carregar_serializado(dados.get("mochila", []))

	GameState.delta_blocos_carregado = dados.get("delta_blocos", {})
	GameState.posicao_salva = _array_para_vector3(dados.get("jogador_posicao", []))
	GameState.ponto_respawn = _array_para_vector3(dados.get("ponto_respawn", []))
	GameState.baus = _dicionario_para_baus(dados.get("baus", {}))
	GameState.equipe_cubelins = _array_para_cubelins(dados.get("equipe_cubelins", []))
	GameState.deposito_cubelins = _array_para_cubelins(dados.get("deposito_cubelins", []))
	GameState.quest_atual_id = String(dados.get("quest_atual_id", ""))
	GameState.progresso_quest_atual = int(dados.get("progresso_quest_atual", 0))
	GameState.quests_concluidas = _array_para_strings(dados.get("quests_concluidas", []))
	GameState.insignias_conquistadas = _array_para_strings(dados.get("insignias_conquistadas", []))
	GameState.especies_vistas = _array_para_strings(dados.get("especies_vistas", []))
	GameState.especies_capturadas = _array_para_strings(dados.get("especies_capturadas", []))
	GameState.especies_evoluidas = _array_para_strings(dados.get("especies_evoluidas", []))
	GameState.treinadores_vencidos = _dicionario_de_dias(dados.get("treinadores_vencidos", {}))
	GameState.moedas = maxi(0, int(dados.get("moedas", 0)))
	## Save de antes da campanha: começa a campanha no Fácil com a semente do mundo.
	if dados.get("campanha") is Dictionary:
		GameState.campanha = Campanha.carregar_serializado(dados["campanha"])
	else:
		GameState.campanha = Campanha.new()
		GameState.campanha.iniciar(Campanha.FACIL, GameState.seed_atual)
	GameState.modo = String(dados.get("modo", GameState.MODO_AVENTURA))
	GameState.veio_de_continuar = true
	return true


static func _dicionario_de_dias(dados: Variant) -> Dictionary:
	var resultado: Dictionary = {}
	if dados is Dictionary:
		for chave: Variant in dados:
			resultado[String(chave)] = int(dados[chave])
	return resultado


static func _array_para_vector3(dados: Array) -> Vector3:
	if dados.size() < 3:
		return Vector3(64, 45, 64)
	return Vector3(dados[0], dados[1], dados[2])


static func _dicionario_para_baus(dados: Dictionary) -> Dictionary:
	var resultado: Dictionary = {}
	for chave: String in dados:
		var inventario := InventoryModel.new(24)
		inventario.carregar_serializado(dados[chave])
		resultado[chave] = inventario
	return resultado


static func _array_para_cubelins(dados: Array) -> Array[CreatureInstance]:
	var resultado: Array[CreatureInstance] = []
	for item: Dictionary in dados:
		var instancia := CreatureInstance.carregar_serializado(item)
		if instancia != null:
			resultado.append(instancia)
	return resultado


static func _array_para_strings(dados: Array) -> Array[String]:
	var resultado: Array[String] = []
	for item: String in dados:
		resultado.append(item)
	return resultado
