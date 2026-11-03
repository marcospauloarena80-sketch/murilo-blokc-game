class_name GinasioFisico
extends Node3D
## Gente e baús dos prédios de ginásio (ADR-043). Os blocos vêm do gerador de
## mundo (PlantaGinasio); aqui ficam os NPCs da planta, as placas das salas e o
## conteúdo dos baús, entregue uma vez só por campanha.

const NpcScene := preload("res://entities/npcs/npc.tscn")
const INTERVALO_FALAS_SEG: float = 0.5
const ALTURA_PLACA_SALA: float = 3.2
const PREFIXO_BAU: String = "bau_"

var _nivel_piso: int = 0
## chave de posição do baú -> {tipo, bau}
var _baus: Dictionary = {}
## Npc -> config do NPC na planta
var _npcs: Dictionary = {}
var _tempo: float = 0.0


func _ready() -> void:
	_nivel_piso = WorldGenerator.new(GameState.seed_atual).nivel_do_vilarejo()
	for tipo: String in PlantaGinasio.FISICOS:
		_montar(tipo)
	EventBus.chest_requested.connect(_ao_abrir_bau)
	_atualizar_falas()


func _process(delta: float) -> void:
	_tempo += delta
	if _tempo >= INTERVALO_FALAS_SEG:
		_tempo = 0.0
		_atualizar_falas()


func npcs() -> Array:
	return _npcs.keys()


func posicao_do_bau(tipo: String, bau: Dictionary) -> Vector3i:
	var o := PlantaGinasio.origem(tipo)
	var pos: Array = bau["pos"]
	return Vector3i(
		o.x + int(pos[0]), _nivel_piso + 1 + int(bau.get("altura", 0)), o.y + int(pos[1])
	)


func _montar(tipo: String) -> void:
	var c := PlantaGinasio.config(tipo)
	for cfg: Dictionary in c["npcs"]:
		_criar_npc(tipo, cfg)
	for bau: Dictionary in c["baus"]:
		_baus[GameState.chave_posicao(posicao_do_bau(tipo, bau))] = {"tipo": tipo, "bau": bau}
	var o := PlantaGinasio.origem(tipo)
	var porta: Array = c["porta"]
	var meio_porta := (float(porta[0]) + float(porta[1]) + 1.0) / 2.0
	_criar_placa(
		"Ginásio %s" % TabelaTipos.nome(tipo),
		Vector3(o.x + meio_porta, _nivel_piso + 1 + int(c["altura_parede"]) + 1.0, o.y + 2.5),
		96
	)
	for sala: Dictionary in c["salas"]:
		if not sala.has("nome") or sala["tipo"] == "patio":
			continue
		var z0 := int((sala["z"] as Array)[0])
		_criar_placa(
			String(sala["nome"]),
			Vector3(o.x + meio_porta, _nivel_piso + 1 + ALTURA_PLACA_SALA, o.y + z0 + 0.5),
			48
		)


func _criar_npc(tipo: String, cfg: Dictionary) -> void:
	var def := NpcDef.new()
	def.npc_id = String(cfg["id"])
	def.nome = String(cfg["nome"])
	var cores: Array = cfg["cores"]
	def.cor_pele = Color(String(cores[0]))
	def.cor_cabelo = Color(String(cores[1]))
	def.cor_camisa = Color(String(cores[2]))
	def.cor_calca = Color(String(cores[3]))
	def.abre_arena = String(cfg.get("arena", ""))
	def.cura_ao_interagir = bool(cfg.get("cura", false))
	def.abre_loja = bool(cfg.get("loja", false))
	def.papel = "guardiao" if def.abre_arena != "" else ""
	def.linhas_dialogo = falas(cfg)
	var npc := NpcScene.instantiate() as Npc
	npc.name = def.npc_id
	npc.configurar(def)
	npc.set_meta("posicao_fixa", true)
	add_child(npc)
	npc.global_position = PlantaGinasio.no_mundo(
		tipo, cfg["pos"], int(cfg.get("altura", 0)), _nivel_piso
	)
	if def.abre_arena != "":
		(npc.get_node("Corpo") as CorpoBlocos).definir_faixa(TabelaTipos.cor(tipo))
	_npcs[npc] = cfg


func _criar_placa(texto: String, pos: Vector3, tamanho: int) -> void:
	var placa := Label3D.new()
	placa.text = texto
	placa.font_size = tamanho
	placa.outline_size = tamanho / 4
	placa.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	placa.position = pos
	add_child(placa)


## Falas conforme o progresso: vencido, bloqueado ou as normais.
static func falas(cfg: Dictionary) -> PackedStringArray:
	var arena_id := String(cfg.get("arena", ""))
	var chave := "falas"
	if arena_id != "" and _arena_vencida(arena_id):
		chave = "falas_vencido"
	elif arena_id.begins_with(Campanha.PREFIXO_GINASIO):
		var tipo := arena_id.trim_prefix(Campanha.PREFIXO_GINASIO)
		if not GinasiosScreen.pode_desafiar_lider(tipo):
			chave = "falas_bloqueado"
	return PackedStringArray(cfg.get(chave, cfg["falas"]))


static func _arena_vencida(arena_id: String) -> bool:
	var campanha := GameState.campanha
	if arena_id.begins_with(Campanha.PREFIXO_GINASIO):
		return campanha.ginasios_vencidos.has(arena_id.trim_prefix(Campanha.PREFIXO_GINASIO))
	return campanha.intermediarios_vencidos.has(
		arena_id.trim_prefix(Campanha.PREFIXO_INTERMEDIARIO)
	)


func _atualizar_falas() -> void:
	for npc: Npc in _npcs:
		npc.def.linhas_dialogo = falas(_npcs[npc])


func _ao_abrir_bau(chave: String) -> void:
	if not _baus.has(chave):
		return
	var info: Dictionary = _baus[chave]
	var moedas := preencher_bau(info["bau"], GameState.obter_bau(chave), GameState.campanha)
	if moedas > 0:
		GameState.moedas += moedas
		EventBus.aviso.emit("+%d moedas" % moedas)


## Põe o prêmio no baú uma vez por campanha; devolve as moedas a creditar.
## Criativo não ganha prêmio (D9). Sorteio fixo pela semente da campanha.
static func preencher_bau(bau: Dictionary, inventario: InventoryModel, campanha: Campanha) -> int:
	var id := PREFIXO_BAU + String(bau["id"])
	if ModoCriativo.ativo() or campanha.recompensas_recebidas.has(id):
		return 0
	campanha.recompensas_recebidas.append(id)
	var itens: Dictionary = bau.get("itens", {})
	if bau.has("sorteio"):
		var opcoes: Array = bau["sorteio"]
		itens = opcoes[absi(hash("%d:%s" % [campanha.semente, id])) % opcoes.size()]
	var moedas := 0
	for item_id: String in itens:
		if item_id == "moedas":
			moedas += int(itens[item_id])
		else:
			inventario.adicionar(item_id, int(itens[item_id]))
	return moedas
