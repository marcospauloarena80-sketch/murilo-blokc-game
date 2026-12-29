class_name Npc
extends StaticBody3D
## NPC estacionário (F9) com corpo de blocos humanoide (Ciclo 5, Frente 5A):
## rosto, placa de nome acima da cabeça, "!" enquanto tem missão disponível e
## giro devagar pra olhar o jogador quando ele chega perto. Existe como
## obstáculo, sem física própria — interação via "interagir" abre diálogo.
## Ver docs/01-GDD.md §12 e docs/07-DECISOES.md ADR-022.

const DISTANCIA_OLHAR: float = 6.0
const VELOCIDADE_GIRO: float = 3.0  ## rad/s
const INTERVALO_MARCADOR_SEG: float = 0.5
## Pés em y=0, Corpo em 0,95: topo do cabelo fica em ~2,07.
const ALTURA_PLACA: float = 2.3
const ALTURA_MARCADOR: float = 2.7
const ALCANCE_PLACA: float = 24.0
const COR_MARCADOR := Color(1.0, 0.85, 0.1)
## Reações passageiras (surpresa, alegria) voltam ao rosto normal depois disso.
const DURACAO_REACAO_SEG: float = 4.0
## Jogador que se afastou mais que isso durante a batalha foi mandado embora (derrota).
const DESLOCAMENTO_DERROTA: float = 4.0
## Faixa do guardião por elemento da arena ("" = Coração Dourado).
const CORES_ELEMENTO: Dictionary[String, Color] = {
	"pedra": Color(0.45, 0.42, 0.4),
	"mato": Color(0.3, 0.7, 0.25),
	"brasa": Color(0.95, 0.45, 0.2),
	"gota": Color(0.3, 0.55, 0.85),
	"vento": Color(0.75, 0.85, 0.9),
	"faisca": Color(0.95, 0.85, 0.2),
	"": Color(0.95, 0.8, 0.25),
}

@export var npc_id_inicial: String = ""  ## preenchido na cena — auto-configura em _ready()

var def: NpcDef

var _jogador: Node3D
var _tempo_marcador: float = INTERVALO_MARCADOR_SEG
var _placa: Label3D
var _marcador: Label3D
var _em_dialogo: bool = false
## Desafio aberto por este NPC (NPCS-ACABAMENTO): a reação ao fim da batalha
## depende de quem venceu. Derrota manda o jogador para a enfermeira/Refúgio,
## então "o jogador saiu do lugar" também conta como vitória do NPC.
var _em_desafio: bool = false
var _jogador_venceu: bool = false
var _pos_jogador_no_desafio: Variant = null


func configurar(npc_def: NpcDef) -> void:
	def = npc_def
	## $Corpo direto (não @onready): o configurar pode vir antes do add_child.
	var corpo: Node3D = _corpo_para(def.modelo)
	corpo.call("aplicar_aparencia", def.aparencia())
	if def.abre_arena != "":
		corpo.call("definir_faixa", cor_do_elemento_da_arena(def.abre_arena))
	_criar_placas()
	_atualizar_marcador()


## ADR-057: NPC com modelo próprio (Theo) troca o Corpo de caixas pela cena
## pedida, uma vez só, no mesmo lugar; sem modelo continua o CorpoBlocos do
## .tscn. Os dois corpos têm aplicar_aparencia e definir_faixa.
func _corpo_para(modelo: String) -> Node3D:
	var atual := $Corpo as Node3D
	if modelo == "" or atual.scene_file_path == modelo:
		return atual
	var novo := (load(modelo) as PackedScene).instantiate() as Node3D
	novo.name = "Corpo"
	novo.position = atual.position
	var indice := atual.get_index()
	remove_child(atual)
	atual.free()
	add_child(novo)
	move_child(novo, indice)
	return novo


func _ready() -> void:
	add_to_group("npc")
	EventBus.dialogue_started.connect(_ao_iniciar_dialogo)
	EventBus.dialogue_ended.connect(_ao_terminar_dialogo)
	EventBus.arena_challenge_started.connect(_ao_desafiar)
	EventBus.treinador_vencido.connect(_ao_ser_vencido)
	EventBus.insignia_conquistada.connect(_ao_ser_vencido)
	EventBus.battle_ended.connect(_ao_terminar_batalha)
	EventBus.quest_completed.connect(_ao_concluir_missao)
	if npc_id_inicial != "":
		configurar(NpcRegistry.get_npc(npc_id_inicial))


## Saudação no diálogo (ADR-059): o corpo GLB toca "greet" (volta ao idle
## sozinho) e mostra a segunda expressão da lista enquanto o diálogo está
## aberto. Corpos sem "reagir" (caixas, Theo) ficam como estão.
func _ao_iniciar_dialogo(npc: Npc) -> void:
	if npc != self or not _reagir("saudacao"):
		return
	_em_dialogo = true
	_em_desafio = false  ## desafio anterior que não virou batalha não prende a cara


func _ao_terminar_dialogo() -> void:
	if not _em_dialogo:
		return
	_em_dialogo = false
	if _em_desafio:
		return  ## o desafio fecha o diálogo: a cara confiante fica até a batalha acabar
	var corpo := get_node_or_null("Corpo")
	if corpo != null and corpo.has_method("definir_expressao"):
		corpo.call("definir_expressao", "normal")


## Desafio aceito com este NPC: pose "confident" e cara confiante.
func _ao_desafiar(arena_id: String) -> void:
	if def == null or def.abre_arena == "" or arena_id != def.abre_arena:
		return
	_em_desafio = true
	_jogador_venceu = false
	_pos_jogador_no_desafio = _posicao_do_jogador()
	_reagir("confiante")


func _ao_ser_vencido(arena_id: String) -> void:
	if _em_desafio and arena_id == def.abre_arena:
		_jogador_venceu = true


## Fim da batalha: perdeu -> "surprised"; venceu -> aceno feliz.
func _ao_terminar_batalha() -> void:
	if not _em_desafio:
		return
	_em_desafio = false
	var agora: Variant = _posicao_do_jogador()
	var mandado_embora := (
		_pos_jogador_no_desafio != null
		and agora != null
		and (
			(agora as Vector3).distance_to(_pos_jogador_no_desafio as Vector3)
			> DESLOCAMENTO_DERROTA
		)
	)
	var perdeu := _jogador_venceu or (_pos_jogador_no_desafio != null and not mandado_embora)
	_reagir("surpreso" if perdeu else "feliz", DURACAO_REACAO_SEG)


## Missão deste NPC concluída (recompensa entregue): aceno feliz.
func _ao_concluir_missao(quest_id: String) -> void:
	var quest := QuestRegistry.get_quest(quest_id)
	if def != null and quest != null and quest.npc_id == def.npc_id:
		_reagir("feliz", DURACAO_REACAO_SEG)


func _reagir(humor: String, segundos: float = 0.0) -> bool:
	var corpo := get_node_or_null("Corpo")
	if corpo == null or not corpo.has_method("reagir"):
		return false
	corpo.call("reagir", humor, segundos)
	return true


func _posicao_do_jogador() -> Variant:
	if not is_inside_tree():
		return null
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	return jogador.global_position if jogador != null else null


func _process(delta: float) -> void:
	_tempo_marcador += delta
	if _tempo_marcador >= INTERVALO_MARCADOR_SEG:
		_tempo_marcador = 0.0
		_atualizar_marcador()
		if not is_instance_valid(_jogador):
			_jogador = get_tree().get_first_node_in_group("player") as Node3D
	_olhar_para_o_jogador(delta)


static func cor_do_elemento_da_arena(arena_id: String) -> Color:
	var arena := ArenaRegistry.get_arena(arena_id)
	var elemento := arena.elemento if arena != null else ""
	if CORES_ELEMENTO.has(elemento):
		return CORES_ELEMENTO[elemento]
	return CORES_ELEMENTO[""]


func _criar_placas() -> void:
	if _placa == null:
		_placa = _criar_label("Placa", 30, Color.WHITE, ALTURA_PLACA)
		add_child(_placa)
	_placa.text = def.nome
	if _marcador == null:
		_marcador = _criar_label("Marcador", 64, COR_MARCADOR, ALTURA_MARCADOR)
		_marcador.text = "!"
		add_child(_marcador)


func _criar_label(nome: String, tamanho: int, cor: Color, altura: float) -> Label3D:
	var label := Label3D.new()
	label.name = nome
	label.font_size = tamanho
	label.modulate = cor
	label.outline_size = 12
	label.outline_modulate = Color.BLACK
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	label.visibility_range_end = ALCANCE_PLACA
	label.position = Vector3(0.0, altura, 0.0)
	return label


func _atualizar_marcador() -> void:
	## "!" só enquanto a missão oferecida não está ativa nem concluída.
	if _marcador == null or def == null:
		return
	_marcador.visible = (
		def.oferece_quest_id != ""
		and GameState.quest_atual_id != def.oferece_quest_id
		and not GameState.quests_concluidas.has(def.oferece_quest_id)
		and QuestRegistry.liberada(def.oferece_quest_id)
	)


func _olhar_para_o_jogador(delta: float) -> void:
	if not is_instance_valid(_jogador):
		return
	var para_jogador := _jogador.global_position - global_position
	para_jogador.y = 0.0
	var distancia := para_jogador.length()
	if distancia > DISTANCIA_OLHAR or distancia < 0.01:
		return
	## A frente do corpo é -Z: ângulo em Y que leva -Z até o jogador.
	var alvo := atan2(-para_jogador.x, -para_jogador.z)
	rotation.y = lerp_angle(rotation.y, alvo, minf(1.0, VELOCIDADE_GIRO * delta))
