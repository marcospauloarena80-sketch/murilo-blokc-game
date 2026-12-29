extends Node
## Máquina de estados global do jogo. Não conhece UI, não conhece nós de cena.
## Ver docs/02-ARQUITETURA.md §3.

enum State { BOOT, MENU, CHARACTER_CREATION, PLAYING, PAUSED, BATTLE }

const DURACAO_CICLO_SEG: float = 900.0  ## dia 10min + noite 5min (GDD F6)
const FRACAO_DIA: float = 600.0 / 900.0
const MAX_EQUIPE: int = 6  ## equipe de até 6 Pokémon (D4, ADR-040)
const MODO_AVENTURA: String = "aventura"
const MODO_CRIATIVO: String = "criativo"
const PONTO_REFUGIO: Vector3 = Vector3(70, 45, 64)  ## Vilarejo Raiz, perto do spawn (F9)

var current_state: State = State.BOOT
var seed_atual: int = 0
var tempo_de_jogo_seg: float = 0.0
var aparencia_atual: CharacterAppearance = CharacterAppearance.new()
var inventario_hotbar: InventoryModel = InventoryModel.new(8)
var inventario_mochila: InventoryModel = InventoryModel.new(24)
var hotbar_selecionado: int = 0
var vida_atual: int = 20
var vida_maxima: int = 20
var fome_atual: int = 20
var fome_maxima: int = 20
var energia_atual: int = 20
var energia_maxima: int = 20
var ciclo_dia_noite_seg: float = DURACAO_CICLO_SEG * 0.25  ## começa de manhã
var ponto_respawn: Vector3 = Vector3(64, 45, 64)
var baus: Dictionary = {}  ## "x,y,z" -> InventoryModel(24)
var equipe_cubelins: Array[CreatureInstance] = []  ## até MAX_EQUIPE (F8)
var deposito_cubelins: Array[CreatureInstance] = []  ## excedente — vira tela do Laboratório na F9
var quest_atual_id: String = ""  ## "" = nenhuma ativa (F9)
var progresso_quest_atual: int = 0
var quests_concluidas: Array[String] = []
var insignias_conquistadas: Array[String] = []  ## ids das Arenas vencidas (F10)
## Caderno de Cubelins (Ciclo 9, 9D): espécies já vistas em batalha / capturadas.
var especies_vistas: Array[String] = []
var especies_capturadas: Array[String] = []
## Espécies obtidas por evolução (estado "evoluído" da Pokédex, ADR-043).
var especies_evoluidas: Array[String] = []
## Pokémon inicial escolhido na TelaInicial ("" = ainda não; "legado" = save
## antigo que já tinha Pokémon). Ver EscolhaInicial.
var inicial_escolhido: String = ""
## Treinadores de mundo (Ciclo 9, 9E): arena_id -> dia de jogo da última vitória.
var treinadores_vencidos: Dictionary = {}
## Contadores das medalhas de progresso (10.8): chave de Insignias -> int.
var medalhas: Dictionary = {}
## Aventura: campanha dos 18 ginásios e moedas (ADR-041).
var campanha: Campanha = Campanha.new()
var moedas: int = 0:
	set(valor):
		moedas = maxi(0, valor)
## "aventura" | "criativo" (D5, D9). No Criativo a campanha é uma cópia só de
## leitura da Aventura: diz quais ginásios estão desbloqueados, nada mais.
var modo: String = MODO_AVENTURA

## Preenchidos pelo menu antes de trocar pra scenes/main.tscn (F5).
var veio_de_continuar: bool = false
var delta_blocos_carregado: Dictionary = {}
var posicao_salva: Vector3 = Vector3(64, 45, 64)

## Pilha das telas de UI abertas (pausa, inventário, batalha...). O jogo só
## volta a PLAYING quando a última fecha — transições encadeadas (diálogo ->
## batalha, batalha -> créditos) não despausam por baixo da tela nova.
var telas_abertas: Array[String] = []

var _craft_service: CraftService = CraftService.new()


func _ready() -> void:
	EventBus.battle_started.connect(_ao_iniciar_batalha)
	EventBus.creature_captured.connect(CadernoRegistro.registrar_capturada)
	EventBus.creature_captured.connect(_contar_captura)
	DesafioLendario.ligar()  ## conquista e limite de usos dos lendários
	Doces.ligar()  ## 3 doces por captura da linha (Bloco E)
	EventBus.pokemon_evoluiu.connect(
		func(_i: RefCounted, _de: String, _para: String) -> void:
			Insignias.registrar(medalhas, Insignias.EVOLUCOES)
	)
	## Na Web a janela tem pixels físicos (devicePixelRatio × pixels CSS): num
	## celular 3x a interface ficaria com um terço do tamanho. A escala faz a
	## interface medir em pixels CSS (ADR-050).
	if OS.has_feature("web"):
		get_tree().root.content_scale_factor = DisplayServer.screen_get_scale()


func mudar_estado(novo_estado: State) -> void:
	current_state = novo_estado
	if novo_estado != State.PAUSED:
		telas_abertas.clear()


func abrir_tela(id: String) -> void:
	if not telas_abertas.has(id):
		telas_abertas.append(id)
	mudar_estado(State.PAUSED)


func fechar_tela(id: String) -> void:
	telas_abertas.erase(id)
	if telas_abertas.is_empty() and current_state == State.PAUSED:
		mudar_estado(State.PLAYING)


func reiniciar_para_novo_jogo(dificuldade: String = Campanha.FACIL) -> void:
	seed_atual = randi()
	campanha = Campanha.new()
	campanha.iniciar(dificuldade, seed_atual)
	moedas = 0
	modo = MODO_AVENTURA
	tempo_de_jogo_seg = 0.0
	aparencia_atual = CharacterAppearance.new()
	inventario_hotbar = InventoryModel.new(8)
	inventario_mochila = InventoryModel.new(24)
	hotbar_selecionado = 0
	vida_atual = vida_maxima
	fome_atual = fome_maxima
	energia_atual = energia_maxima
	ciclo_dia_noite_seg = DURACAO_CICLO_SEG * 0.25
	ponto_respawn = Vector3(64, 45, 64)
	baus = {}
	equipe_cubelins = []
	deposito_cubelins = []
	EventBus.team_changed.emit()
	quest_atual_id = ""
	progresso_quest_atual = 0
	quests_concluidas = []
	insignias_conquistadas = []
	especies_vistas = []
	especies_capturadas = []
	especies_evoluidas = []
	inicial_escolhido = ""
	treinadores_vencidos = {}
	medalhas = {}
	veio_de_continuar = false
	delta_blocos_carregado = {}


func adicionar_item(item_id: String, quantidade: int) -> int:
	## Coleta vai pra mochila primeiro (é onde o craft busca ingredientes);
	## hotbar só recebe por transferência manual do jogador na tela de inventário.
	var sobra: int = inventario_mochila.adicionar(item_id, quantidade)
	if sobra > 0:
		sobra = inventario_hotbar.adicionar(item_id, sobra)
	return sobra


func mover_para_hotbar(indice_mochila: int) -> void:
	var item_id: String = inventario_mochila.get_item_id(indice_mochila)
	if item_id == "":
		return
	var quantidade: int = inventario_mochila.get_quantidade(indice_mochila)
	var sobra: int = inventario_hotbar.adicionar(item_id, quantidade)
	var movido: int = quantidade - sobra
	if movido > 0:
		inventario_mochila.remover(item_id, movido)


func tem_bancada() -> bool:
	return inventario_hotbar.contar("bancada") > 0 or inventario_mochila.contar("bancada") > 0


func tem_fornalha() -> bool:
	return inventario_hotbar.contar("fornalha") > 0 or inventario_mochila.contar("fornalha") > 0


func _receita_desbloqueada(receita: RecipeDef) -> bool:
	## Gates de missão (ADR-022) e de insígnia de Arena (ADR-023).
	var quest_ok: bool = receita.requer_quest == "" or quests_concluidas.has(receita.requer_quest)
	var insignia_ok: bool = receita.requer_insignia == "" or tem_insignia(receita.requer_insignia)
	return quest_ok and insignia_ok


func pode_craftar(receita: RecipeDef) -> bool:
	## Craft com as duas mochilas (Ciclo 6): ingredientes somam hotbar + mochila.
	return _craft_service.pode_craftar_em(
		inventario_mochila,
		inventario_hotbar,
		receita,
		tem_bancada(),
		tem_fornalha(),
		_receita_desbloqueada(receita)
	)


func craftar(receita: RecipeDef) -> bool:
	## Consome da mochila primeiro e depois da hotbar; o resultado vai pra
	## mochila e a sobra cai na hotbar. Auditoria QA-007: ferramenta ou arma
	## craftada vai pro 1º espaço vazio da barra (barra cheia: mochila).
	var resultado := ItemRegistry.get_item(receita.resultado_id)
	var eh_ferramenta := resultado != null and resultado.categoria() == "Ferramentas"
	return _craft_service.craftar_em(
		inventario_mochila,
		inventario_hotbar,
		receita,
		tem_bancada(),
		tem_fornalha(),
		_receita_desbloqueada(receita),
		eh_ferramenta
	)


func eh_noite() -> bool:
	var fase: float = fmod(ciclo_dia_noite_seg, DURACAO_CICLO_SEG) / DURACAO_CICLO_SEG
	return fase >= FRACAO_DIA


func adicionar_cubelin(instancia: CreatureInstance) -> void:
	## Equipe até MAX_EQUIPE; excedente vai pro depósito (Laboratório na F9).
	CadernoRegistro.registrar_capturada(instancia.especie_id)  ## cobre capturas e presentes de missão
	if equipe_cubelins.size() < MAX_EQUIPE:
		equipe_cubelins.append(instancia)
	else:
		deposito_cubelins.append(instancia)
	EventBus.team_changed.emit()


func _contar_captura(especie_id: String) -> void:
	var def := CreatureRegistry.get_creature(especie_id)
	Insignias.registrar_captura(medalhas, def.tipos if def != null else ([] as Array[String]))


func _ao_iniciar_batalha(criatura: Creature) -> void:
	if criatura != null and criatura.especie != null:
		CadernoRegistro.registrar_vista(criatura.especie.especie_id)


func tem_cubelin_disponivel() -> bool:
	for cubelin: CreatureInstance in equipe_cubelins:
		if not cubelin.esta_desmaiado() and DesafioLendario.pode_lutar(cubelin):
			return true
	return false


func curar_no_refugio() -> void:
	## "Cura rápida" do Refúgio (F9): jogador e equipe inteira, sempre.
	vida_atual = vida_maxima
	fome_atual = fome_maxima
	energia_atual = energia_maxima
	for membro: CreatureInstance in equipe_cubelins:
		membro.curar_tudo()


func iniciar_quest(quest_id: String) -> void:
	quest_atual_id = quest_id
	progresso_quest_atual = 0


func quest_atual() -> QuestDef:
	if quest_atual_id == "":
		return null
	return QuestRegistry.get_quest(quest_atual_id)


func quest_atual_completa() -> bool:
	var quest := quest_atual()
	if quest == null:
		return false
	return progresso_quest_atual >= quest.quantidade_alvo


func conquistar_insignia(arena_id: String) -> void:
	if not insignias_conquistadas.has(arena_id):
		insignias_conquistadas.append(arena_id)
		EventBus.insignia_conquistada.emit(arena_id)


func tem_insignia(arena_id: String) -> bool:
	return insignias_conquistadas.has(arena_id)


func obter_bau(chave: String) -> InventoryModel:
	if not baus.has(chave):
		baus[chave] = InventoryModel.new(24)
	return baus[chave]


static func chave_posicao(pos: Vector3i) -> String:
	return "%d,%d,%d" % [pos.x, pos.y, pos.z]
