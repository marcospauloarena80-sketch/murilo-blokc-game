class_name GinasioFisico
extends Node3D
## Gente, baús e portões dos prédios de ginásio (ADR-043, ADR-044). Os blocos
## vêm do gerador de mundo (PlantaGinasio); aqui ficam os NPCs da planta, as
## placas das salas, o conteúdo dos baús (entregue uma vez só por campanha) e
## os portões, que abrem na ordem das vitórias.

const NpcScene := preload("res://entities/npcs/npc.tscn")
const INTERVALO_FALAS_SEG: float = 0.5
const ALTURA_PLACA_SALA: float = 3.2
const PREFIXO_BAU: String = "bau_"
const ABRE_GINASIO: String = "ginasio"
const GRUPO: String = "ginasio_fisico"

var _nivel_piso: int = 0
## chave de posição do baú -> {tipo, bau}
var _baus: Dictionary = {}
## Npc -> {"tipo": String, "cfg": Dictionary}
var _npcs: Dictionary = {}
var _tempo: float = 0.0
var _conferiu_jogador: bool = false


func _ready() -> void:
	add_to_group(GRUPO)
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
		_sincronizar_blocos()


func npcs() -> Array:
	return _npcs.keys()


func nivel_piso() -> int:
	return _nivel_piso


func posicao_do_bau(tipo: String, bau: Dictionary) -> Vector3i:
	var pos: Array = bau["pos"]
	var coluna := PlantaGinasio.coluna_no_mundo(tipo, int(pos[0]), int(pos[1]))
	return Vector3i(coluna.x, _nivel_piso + 1 + int(bau.get("altura", 0)), coluna.y)


func celula_no_mundo(tipo: String, rel: Vector3i) -> Vector3i:
	var coluna := PlantaGinasio.coluna_no_mundo(tipo, rel.x, rel.z)
	return Vector3i(coluna.x, _nivel_piso + rel.y, coluna.y)


func _montar(tipo: String) -> void:
	var c := PlantaGinasio.config(tipo)
	for cfg: Dictionary in c["npcs"]:
		_criar_npc(tipo, cfg)
	for bau: Dictionary in c["baus"]:
		_baus[GameState.chave_posicao(posicao_do_bau(tipo, bau))] = {"tipo": tipo, "bau": bau}
	var o := PlantaGinasio.origem(tipo)
	if c.has("placas"):
		for placa: Dictionary in c["placas"]:
			var p: Array = placa["pos"]
			_criar_placa(
				String(placa["texto"]),
				Vector3(
					o.x + float(p[0]),
					_nivel_piso + 1 + float(p[1]),
					PlantaGinasio.z_mundo(tipo, p[2])
				),
				int(placa.get("tamanho", 64))
			)
	else:
		var porta: Array = c["porta"]
		var meio_porta := (float(porta[0]) + float(porta[1]) + 1.0) / 2.0
		_criar_placa(
			"Ginásio %s" % TabelaTipos.nome(tipo),
			Vector3(
				o.x + meio_porta,
				_nivel_piso + 1 + int(c["altura_parede"]) + 1.0,
				PlantaGinasio.z_mundo(tipo, 2.5)
			),
			96
		)
	var elevacao := int(c.get("elevacao", 0))
	for ambiente: Dictionary in c.get("ambientes", []):
		if not ambiente.has("placa"):
			continue
		var p: Array = ambiente["placa"]
		## Salas do prédio ficam sobre o embasamento; praça e jardins, no chão.
		var piso := 0 if GinasioMonumental.EXTERIORES.has(ambiente["tipo"]) else elevacao
		_criar_placa(
			String(ambiente["nome"]),
			Vector3(
				o.x + float(p[0]) + 0.5,
				_nivel_piso + 1 + piso + ALTURA_PLACA_SALA,
				PlantaGinasio.z_mundo(tipo, float(p[1]) + 0.5)
			),
			48
		)
	for sinal: Dictionary in c.get("sinalizacao", []):
		_criar_sinal(tipo, sinal, elevacao)
	for sala: Dictionary in c.get("salas", []):
		if not sala.has("nome") or String(sala["tipo"]).begins_with("patio"):
			continue
		var z0 := int((sala["z"] as Array)[0])
		_criar_placa(
			String(sala["nome"]),
			Vector3(
				o.x + meio_da_porta(c),
				_nivel_piso + 1 + ALTURA_PLACA_SALA,
				PlantaGinasio.z_mundo(tipo, z0 + 0.5)
			),
			48
		)


static func meio_da_porta(c: Dictionary) -> float:
	var porta: Array = c["porta"]
	return (float(porta[0]) + float(porta[1]) + 1.0) / 2.0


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
	def.linhas_dialogo = falas(cfg, tipo)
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
	_npcs[npc] = {"tipo": tipo, "cfg": cfg}


func _criar_placa(texto: String, pos: Vector3, tamanho: int) -> void:
	var placa := Label3D.new()
	placa.text = texto
	placa.font_size = tamanho
	placa.outline_size = tamanho / 4
	placa.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	placa.position = pos
	add_child(placa)


## Texto de uma placa de sinalização (ADR-052): preso à parede, sem girar com
## a câmera, logo à frente das células da placa, virado para "face".
func _criar_sinal(tipo: String, sinal: Dictionary, elevacao: int) -> void:
	var r := GinasioMonumental.ret(sinal)
	var face := String(sinal.get("face", "+z"))
	if PlantaGinasio.espelhado(tipo) and face.ends_with("z"):
		face = "-z" if face == "+z" else "+z"
	var normal := {
		"+x": Vector3.RIGHT, "-x": Vector3.LEFT, "+z": Vector3.BACK, "-z": Vector3.FORWARD
	}
	var giro := {"+x": 90.0, "-x": -90.0, "+z": 0.0, "-z": 180.0}
	var o := PlantaGinasio.origem(tipo)
	var centro := Vector3(
		o.x + r.position.x + r.size.x / 2.0,
		_nivel_piso + elevacao + int(sinal.get("y", 5)) + 0.5,
		PlantaGinasio.z_mundo(tipo, r.position.y + r.size.y / 2.0)
	)
	var texto := Label3D.new()
	texto.text = String(sinal["texto"])
	texto.font_size = 32
	texto.pixel_size = 0.01
	texto.outline_size = 8
	texto.modulate = Color(1.0, 0.94, 0.82)
	texto.position = centro + (normal[face] as Vector3) * 0.52
	texto.rotation_degrees.y = giro[face]
	texto.set_meta("sinalizacao", true)
	add_child(texto)


## Falas conforme o progresso: vencido, bloqueado, ginásio fechado ou as
## normais. {posicao} e {anterior} viram a ordem do ginásio na jornada.
static func falas(cfg: Dictionary, tipo: String = "") -> PackedStringArray:
	var arena_id := String(cfg.get("arena", ""))
	var chave := "falas"
	if arena_id != "" and _arena_vencida(arena_id):
		chave = "falas_vencido"
	elif arena_id.begins_with(Campanha.PREFIXO_GINASIO):
		if not GinasiosScreen.pode_desafiar_lider(arena_id.trim_prefix(Campanha.PREFIXO_GINASIO)):
			chave = "falas_bloqueado"
	elif tipo != "" and cfg.has("falas_ginasio_fechado") and not ginasio_liberado(tipo):
		chave = "falas_ginasio_fechado"
	var linhas := PackedStringArray()
	var campanha := GameState.campanha
	var pos := campanha.posicao(tipo) if tipo != "" else -1
	var anterior := TabelaTipos.nome(campanha.sequencia[pos - 1]) if pos > 0 else ""
	for linha: Variant in cfg.get(chave, cfg["falas"]):
		linhas.append(
			String(linha).replace("{posicao}", str(pos + 1)).replace("{anterior}", anterior)
		)
	return linhas


static func _arena_vencida(arena_id: String) -> bool:
	var campanha := GameState.campanha
	if arena_id.begins_with(Campanha.PREFIXO_GINASIO):
		return campanha.ginasios_vencidos.has(arena_id.trim_prefix(Campanha.PREFIXO_GINASIO))
	return campanha.intermediarios_vencidos.has(
		arena_id.trim_prefix(Campanha.PREFIXO_INTERMEDIARIO)
	)


## O ginásio já é a vez dele na sequência (ou já foi vencido).
static func ginasio_liberado(tipo: String) -> bool:
	if ModoCriativo.ativo():
		return true
	var campanha := GameState.campanha
	var pos := campanha.posicao(tipo)
	if pos < 0:
		return false
	return (
		pos == 0
		or campanha.ginasios_vencidos.has(tipo)
		or campanha.ginasios_vencidos.has(campanha.sequencia[pos - 1])
	)


## Portão aberto: o ginásio liberado e, se pedir, o treinador da sala vencido.
static func portao_aberto(tipo: String, condicao: String) -> bool:
	if ModoCriativo.ativo():
		return true
	if not ginasio_liberado(tipo):
		return false
	if condicao == ABRE_GINASIO:
		return true
	return _arena_vencida(condicao)


func _atualizar_falas() -> void:
	for npc: Npc in _npcs:
		var info: Dictionary = _npcs[npc]
		npc.def.linhas_dialogo = falas(info["cfg"], info["tipo"])


func _chunk_manager() -> ChunkManager:
	if not is_inside_tree():
		return null
	return get_tree().get_first_node_in_group("chunk_manager") as ChunkManager


## Põe o mundo de acordo com o progresso: abre ou fecha portões e devolve o
## baú que sumiu sem ter sido aberto (o prêmio nunca se perde).
func _sincronizar_blocos() -> void:
	var cm := _chunk_manager()
	if cm == null:
		return
	for tipo: String in PlantaGinasio.FISICOS:
		var id_portao := PlantaGinasio.id_portao(tipo)
		for portao: Dictionary in PlantaGinasio.portoes(tipo):
			var aberto := portao_aberto(tipo, String(portao["abre"]))
			for rel: Vector3i in portao["celulas"]:
				var pos := celula_no_mundo(tipo, rel)
				if not cm.chunk_carregado(pos):
					continue
				var atual := cm.get_block(pos)
				if aberto and atual == id_portao:
					cm.trocar_estado_do_bloco(pos, BlockRegistry.AR_ID)
				elif not aberto and atual == BlockRegistry.AR_ID:
					cm.trocar_estado_do_bloco(pos, id_portao)
	for chave: String in _baus:
		var info: Dictionary = _baus[chave]
		var pos := posicao_do_bau(info["tipo"], info["bau"])
		var recebido := GameState.campanha.recompensas_recebidas.has(
			PREFIXO_BAU + String(info["bau"]["id"])
		)
		if not recebido and cm.chunk_carregado(pos) and cm.get_block(pos) != PlantaGinasio.BAU_ID:
			cm.trocar_estado_do_bloco(pos, PlantaGinasio.BAU_ID)
	if not _conferiu_jogador and not cm.tem_chunks_pendentes():
		_conferiu_jogador = true
		_resgatar_jogador_preso()


## Save antigo (antes dos portões) pode ter o jogador numa sala ainda fechada:
## ele volta para a frente do ginásio em vez de ficar preso.
func _resgatar_jogador_preso() -> void:
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	if jogador == null:
		return
	var x := floori(jogador.global_position.x)
	var z := floori(jogador.global_position.z)
	var tipo := PlantaGinasio.tipo_em(x, z)
	if tipo == "" or jogador.global_position.y < _nivel_piso:
		return
	var coluna := PlantaGinasio.coluna_relativa(tipo, x, z)
	var abertos: Array = []
	for portao: Dictionary in PlantaGinasio.portoes(tipo):
		if portao_aberto(tipo, String(portao["abre"])):
			abertos.append(portao["abre"])
	for p: Vector3i in PlantaGinasio.alcancaveis(tipo, abertos, coluna):
		if p.x == coluna.x and p.z == coluna.y:
			return
	jogador.global_position = posicao_de_entrada(tipo)
	EventBus.aviso.emit("Você voltou para a entrada do Ginásio %s." % TabelaTipos.nome(tipo))


## Centro do pátio, em frente à porta (posição do corpo do jogador).
func posicao_de_entrada(tipo: String) -> Vector3:
	var porta: Array = PlantaGinasio.config(tipo)["porta"]
	var x := (int(porta[0]) + int(porta[1])) / 2
	return PlantaGinasio.no_mundo(tipo, [x, 1], 0, _nivel_piso) + Vector3(0, 0.95, 0)


## Auditoria QA-013: derrota numa batalha começada dentro de um prédio de
## ginásio com enfermeira volta para o lado dela (posição do corpo do jogador).
## Vector3.INF = fora dos ginásios, ou ginásio sem enfermeira (vale o Refúgio).
func posicao_perto_da_enfermeira(pos: Vector3) -> Vector3:
	var tipo := PlantaGinasio.tipo_em(floori(pos.x), floori(pos.z))
	if tipo == "" or pos.y < _nivel_piso:
		return Vector3.INF
	var lugar := PlantaGinasio.lugar_da_enfermeira(tipo)
	if lugar.x < 0:
		return Vector3.INF
	var pes := PlantaGinasio.no_mundo(tipo, [lugar.x, lugar.z], lugar.y, _nivel_piso)
	return pes + Vector3(0, 0.95, 0)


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
