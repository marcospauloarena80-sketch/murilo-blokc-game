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
## Texto do placar à frente da face do telão (sem brigar com ela na tela).
const AFASTAMENTO_PLACAR: float = 0.04
## F-007: NPC da bancada do Laboratório (chave "laboratorio" do JSON).
const SUFIXO_LABORATORIO: String = "_laboratorio"
const NOME_LABORATORIO: String = "Laboratório"
const MODELO_LABORATORIO: String = "res://entities/characters/corpo_lina.tscn"
const CORES_LABORATORIO: Array[String] = ["#f1c27d", "#3b2a1a", "#f4f4f8", "#5a6a8a"]
const FALAS_LABORATORIO: Array[String] = [
	"Esta é a bancada do Laboratório do ginásio.",
	"Aqui você cuida da sua equipe antes do desafio.",
]

## F-006, mecânicas de percurso dos monumentais (Anexo 2, 4.4):
## M4 portão com "abre": "bau:<id>" (baú-chave);
## M1 ambiente com "piso_de_retorno": {"perigo": [ids], "largada": [x, z],
##    "altura": n, "aviso"?}: pisou (ou entrou) num bloco de perigo dentro do
##    ambiente, volta à largada ("altura" sobre o piso do prédio);
## M2 plataforma de "moveis" com "altura_ate": sobe/desce entre "altura" e ela.
const PREFIXO_CHAVE: String = "bau:"
const CHAVE_RETORNO: String = "piso_de_retorno"
const AVISO_RETORNO: String = "Cuidado! Você voltou para a largada do percurso."

var _nivel_piso: int = 0
## tipo -> true para os ginásios com algum "piso_de_retorno" (M1)
var _retornos: Dictionary = {}
## chave de posição do baú -> {tipo, bau}
var _baus: Dictionary = {}
## Npc -> {"tipo": String, "cfg": Dictionary}
var _npcs: Dictionary = {}
var _tempo: float = 0.0
var _conferiu_jogador: bool = false
var _placares: Array[PlacarArena] = []
var _espera_aviso_zona: float = 0.0


func _ready() -> void:
	add_to_group(GRUPO)
	_nivel_piso = WorldGenerator.new(GameState.seed_atual).nivel_do_vilarejo()
	for tipo: String in PlantaGinasio.FISICOS:
		_montar(tipo)
	_criar_placa(
		String(Zonas.divisa()["placa"]),
		Zonas.ponto_de_retorno(_nivel_piso) + _desvio_da_placa(1),
		48
	)
	## Jornada (ADR-061): placa em cada muro das zonas 2 a 18.
	for n in range(2, Zonas.ULTIMA_ZONA + 1):
		_criar_placa(
			String(Zonas.divisa_n(n)["placa"]),
			Zonas.ponto_de_retorno(_nivel_piso, n) + _desvio_da_placa(n),
			48
		)
	EventBus.chest_requested.connect(_ao_abrir_bau)
	_atualizar_falas()


## Placa do muro n em relação ao ponto de retorno. Com o portal (F-036) o painel
## da guarita ocupa o lugar dela: vai para a frente dele, acima do arco.
static func _desvio_da_placa(n: int) -> Vector3:
	if PortalZona.tem_no_muro(n):
		return Vector3(0.0, 13.6, 1.0)
	return Vector3(0.0, 5.6, -1.5)


func _process(delta: float) -> void:
	_conter_na_zona(delta)
	_conferir_piso_de_retorno()
	_tempo += delta
	if _tempo >= INTERVALO_FALAS_SEG:
		_tempo = 0.0
		_atualizar_falas()
		_sincronizar_blocos()
		atualizar_retornos()
		for placar: PlacarArena in _placares:
			placar.mostrar_progresso()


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
	for cfg: Dictionary in npcs_da_planta(c, tipo):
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
	for ambiente: Dictionary in c.get("ambientes", []):
		if ambiente.has("teloes"):
			_placares.append(_criar_placar(tipo, ambiente, elevacao))
	for ambiente: Dictionary in c.get("ambientes", []):
		for movel: Dictionary in ambiente.get("moveis", []):
			add_child(criar_plataforma_movel(tipo, movel, elevacao))
		if ambiente.has(CHAVE_RETORNO):
			_retornos[tipo] = true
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


## Placar dos telões da arena (ADR-055): o texto fica nas linhas de baixo do
## painel (ArenaNormal.Y_TELAO), um pouco à frente da face de dentro.
func _criar_placar(tipo: String, ambiente: Dictionary, elevacao: int) -> PlacarArena:
	var o := PlantaGinasio.origem(tipo)
	var telas: Array[Transform3D] = []
	for t: Dictionary in ambiente["teloes"]:
		var mais_x := String(t["face"]) == "+x"
		var x := o.x + float(t["x"]) + (1.0 + AFASTAMENTO_PLACAR if mais_x else -AFASTAMENTO_PLACAR)
		var y := _nivel_piso + elevacao + ArenaNormal.Y_TELAO.x + 1.5
		var z := PlantaGinasio.z_mundo(tipo, float(t["z"]) + 0.5)
		var giro := Basis(Vector3.UP, PI / 2.0 if mais_x else -PI / 2.0)
		telas.append(Transform3D(giro, Vector3(x, y, z)))
	var placar := PlacarArena.new()
	placar.name = "PlacarArena"
	placar.configurar(tipo, String(ambiente["batalha"]["arena"]), telas)
	add_child(placar)
	return placar


## ADR-055: palco da batalha de "arena_id" quando o jogador está dentro de um
## ambiente da planta com "batalha" dessa arena: a base da Arena3D no centro do
## campo (+x do desafiante para o líder, na escala do palco) e onde fica o
## corpo do jogador, na área do desafiante. Vazio = batalha no palco padrão.
func palco_da_arena(arena_id: String, pos_jogador: Vector3) -> Dictionary:
	var x := floori(pos_jogador.x)
	var z := floori(pos_jogador.z)
	var tipo := PlantaGinasio.tipo_em(x, z)
	if tipo == "" or pos_jogador.y < _nivel_piso:
		return {}
	var rel := PlantaGinasio.coluna_relativa(tipo, x, z)
	var c := PlantaGinasio.config(tipo)
	var elevacao := int(c.get("elevacao", 0))
	## Formato "salas" (jornada, ADR-061): a arena do líder dá o palco.
	for sala: Dictionary in c.get("salas", []):
		var bs: Dictionary = sala.get("batalha", {})
		var zs: Array = sala["z"]
		if String(bs.get("arena", "")) != arena_id or rel.y < int(zs[0]) or rel.y > int(zs[1]):
			continue
		return _palco(tipo, bs, 0)
	for a: Dictionary in c.get("ambientes", []):
		var b: Dictionary = a.get("batalha", {})
		if String(b.get("arena", "")) != arena_id or not GinasioMonumental.ret(a).has_point(rel):
			continue
		return _palco(tipo, b, elevacao)
	return {}


## Palco a partir do "batalha" da planta (centro e desafiante em [x, z]).
func _palco(tipo: String, b: Dictionary, elevacao: int) -> Dictionary:
	var centro := PlantaGinasio.no_mundo(tipo, b["centro"], elevacao, _nivel_piso)
	var desafiante := PlantaGinasio.no_mundo(tipo, b["desafiante"], elevacao, _nivel_piso)
	var frente := Vector3(centro.x - desafiante.x, 0.0, centro.z - desafiante.z).normalized()
	var base := Basis(frente, Vector3.UP, frente.cross(Vector3.UP))
	return {
		"base": Transform3D(base.scaled(Vector3.ONE * Arena3D.ESCALA_PALCO), centro),
		"desafiante": desafiante + Vector3(0.0, 0.95, 0.0),
		"frente": frente,
	}


static func meio_da_porta(c: Dictionary) -> float:
	var porta: Array = c["porta"]
	return (float(porta[0]) + float(porta[1]) + 1.0) / 2.0


## NPCs da planta: os do JSON e, com a chave "laboratorio" (F-007), o da
## bancada do Laboratório no fim. Sem a chave, a própria lista do JSON.
static func npcs_da_planta(c: Dictionary, tipo: String) -> Array:
	if not c.has("laboratorio"):
		return c["npcs"]
	var lista: Array = (c["npcs"] as Array).duplicate()
	lista.append(npc_do_laboratorio(c["laboratorio"], tipo))
	return lista


## Configuração do NPC da bancada a partir da chave "laboratorio" ("pos" e
## "altura" do NPC; "nome", "modelo", "cores" e "falas" opcionais).
static func npc_do_laboratorio(lab: Dictionary, tipo: String) -> Dictionary:
	return {
		"id": tipo + SUFIXO_LABORATORIO,
		"nome": String(lab.get("nome", NOME_LABORATORIO)),
		"pos": lab["pos"],
		"altura": int(lab.get("altura", 0)),
		"modelo": String(lab.get("modelo", MODELO_LABORATORIO)),
		"cores": lab.get("cores", CORES_LABORATORIO),
		"falas": lab.get("falas", FALAS_LABORATORIO),
		"laboratorio": true,
	}


func _criar_npc(tipo: String, cfg: Dictionary) -> void:
	var def := def_do_npc(tipo, cfg)
	var npc := NpcScene.instantiate() as Npc
	npc.name = def.npc_id
	npc.configurar(def)
	npc.set_meta("posicao_fixa", true)
	add_child(npc)
	npc.global_position = PlantaGinasio.no_mundo(
		tipo, cfg["pos"], int(cfg.get("altura", 0)), _nivel_piso
	)
	if def.abre_arena != "":
		npc.get_node("Corpo").call("definir_faixa", TabelaTipos.cor(tipo))
	_npcs[npc] = {"tipo": tipo, "cfg": cfg}


static func def_do_npc(tipo: String, cfg: Dictionary) -> NpcDef:
	var def := NpcDef.new()
	def.npc_id = String(cfg["id"])
	def.nome = String(cfg["nome"])
	var cores: Array = cfg["cores"]
	def.cor_pele = Color(String(cores[0]))
	def.cor_cabelo = Color(String(cores[1]))
	def.cor_camisa = Color(String(cores[2]))
	def.cor_calca = Color(String(cores[3]))
	def.abre_arena = String(cfg.get("arena", ""))
	def.modelo = String(cfg.get("modelo", ""))  ## ADR-057: corpo próprio (Theo)
	def.cura_ao_interagir = bool(cfg.get("cura", false))
	def.abre_loja = bool(cfg.get("loja", false))
	if def.abre_loja:
		def.nome_da_loja = String(cfg.get("nome_da_loja", "Loja do Ginásio"))
	def.abre_laboratorio = bool(cfg.get("laboratorio", false))  ## F-007
	def.papel = "guardiao" if def.abre_arena != "" else ""
	def.linhas_dialogo = falas(cfg, tipo)
	return def


## Plataforma móvel da planta (ADR-054): "de" e "ate" são o canto [x, z] do
## tampo (planta), "altura" o nível do pé em cima (0 = piso do prédio), "tam"
## [largura x, profundidade z] e "periodo" o ciclo de ida e volta em segundos.
func criar_plataforma_movel(tipo: String, movel: Dictionary, elevacao: int) -> PlataformaMovel:
	var tam: Array = movel.get("tam", [3, 3])
	var p := PlataformaMovel.new()
	p.name = "PlataformaMovel%d" % get_child_count()
	p.tamanho = Vector2(float(tam[0]), float(tam[1]))
	p.periodo = float(movel.get("periodo", 8.0))
	var y := _nivel_piso + elevacao + 1 + float(movel.get("altura", 1))
	for ponta: String in ["de", "ate"]:
		var c: Array = movel[ponta]
		var o := PlantaGinasio.origem(tipo)
		var centro := Vector3(
			o.x + float(c[0]) + p.tamanho.x / 2.0,
			y,
			PlantaGinasio.z_mundo(tipo, float(c[1]) + p.tamanho.y / 2.0)
		)
		## M2 (F-006): elevador, a ponta "ate" na altura "altura_ate".
		if ponta == "ate" and movel.has("altura_ate"):
			centro.y = _nivel_piso + elevacao + 1 + float(movel["altura_ate"])
		p.set(ponta, centro)
	return p


## M1 (F-006): o "piso_de_retorno" do ambiente da coluna rel (planta) quando o
## bloco pisado ou o do pé é de perigo; vazio se não. Os ids vêm do JSON como
## float (72.0): comparados como int (F0a parte 3, pedido 2b do F-011).
static func retorno_do_percurso(
	c: Dictionary, rel: Vector2i, pisado: int, no_pe: int
) -> Dictionary:
	for a: Dictionary in c.get("ambientes", []):
		if not a.has(CHAVE_RETORNO) or not GinasioMonumental.ret(a).has_point(rel):
			continue
		for id: Variant in (a[CHAVE_RETORNO] as Dictionary).get("perigo", []):
			if int(id) == pisado or int(id) == no_pe:
				return a[CHAVE_RETORNO]
	return {}


## M1: reconfere quais ginásios têm "piso_de_retorno" lendo a configuração de
## agora (F0a parte 3, pedido 2a do F-011): a planta pode ser montada depois do
## _ready; roda junto das falas (a cada INTERVALO_FALAS_SEG).
func atualizar_retornos() -> void:
	_retornos.clear()
	for tipo: String in PlantaGinasio.FISICOS:
		for ambiente: Dictionary in PlantaGinasio.config(tipo).get("ambientes", []):
			if ambiente.has(CHAVE_RETORNO):
				_retornos[tipo] = true
				break


func tem_retorno(tipo: String) -> bool:
	return _retornos.has(tipo)


## Posição do corpo do jogador na largada do "piso_de_retorno" r.
func largada_no_mundo(tipo: String, r: Dictionary) -> Vector3:
	var elevacao := int(PlantaGinasio.config(tipo).get("elevacao", 0))
	var altura := elevacao + int(r.get("altura", 0))
	return PlantaGinasio.no_mundo(tipo, r["largada"], altura, _nivel_piso) + Vector3(0, 0.95, 0)


## M1: no Criativo (voa) não vale; só os ginásios com a chave pagam a conta.
func _conferir_piso_de_retorno() -> void:
	if _retornos.is_empty() or ModoCriativo.ativo():
		return
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	var cm := _chunk_manager()
	if jogador == null or cm == null:
		return
	var x := floori(jogador.global_position.x)
	var z := floori(jogador.global_position.z)
	var tipo := PlantaGinasio.tipo_em(x, z)
	if not _retornos.has(tipo):
		return
	var pes := jogador.global_position.y - 0.95
	var r := retorno_do_percurso(
		PlantaGinasio.config(tipo),
		PlantaGinasio.coluna_relativa(tipo, x, z),
		cm.get_block(Vector3i(x, floori(pes - 0.1), z)),
		cm.get_block(Vector3i(x, floori(pes + 0.1), z))
	)
	if r.is_empty():
		return
	jogador.global_position = largada_no_mundo(tipo, r)
	if jogador is CharacterBody3D:
		(jogador as CharacterBody3D).velocity = Vector3.ZERO
	EventBus.aviso.emit(String(r.get("aviso", AVISO_RETORNO)))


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
	## F-006 M4: "bau:<id>" abre quando o baú-chave <id> já foi aberto.
	if condicao.begins_with(PREFIXO_CHAVE):
		return GameState.campanha.recompensas_recebidas.has(
			PREFIXO_BAU + condicao.trim_prefix(PREFIXO_CHAVE)
		)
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
	_sincronizar_divisa(cm)
	for chave: String in _baus:
		var info: Dictionary = _baus[chave]
		var pos := posicao_do_bau(info["tipo"], info["bau"])
		var recebido := GameState.campanha.recompensas_recebidas.has(
			PREFIXO_BAU + String(info["bau"]["id"])
		)
		if not recebido and cm.chunk_carregado(pos) and cm.get_block(pos) != PlantaGinasio.BAU_ID:
			cm.trocar_estado_do_bloco(pos, PlantaGinasio.BAU_ID)
	## O resgate só lê a planta e a campanha: basta a área em volta do jogador
	## pronta (ele já foi posto e desencalhado). Esperar a fila inteira deixava o
	## save preso na torre por mais de um minuto no build Web (ADR-055).
	if not _conferiu_jogador and cm.area_pronta:
		_conferiu_jogador = true
		_resgatar_jogador_preso()


## Portão do Muro das Colinas (ADR-060): abre quando o líder do Normal cai.
## Jornada (ADR-061): o portão do muro n abre quando o líder da zona n cai.
func _sincronizar_divisa(cm: ChunkManager) -> void:
	for n in range(1, Zonas.ULTIMA_ZONA):
		var aberta := Zonas.divisa_aberta(n)
		var id_portao := int(Zonas.divisa_n(n)["bloco_portao"])
		for pos: Vector3i in Zonas.celulas_portao(_nivel_piso, n):
			if not cm.chunk_carregado(pos):
				break
			var atual := cm.get_block(pos)
			if aberta and atual == id_portao:
				cm.trocar_estado_do_bloco(pos, BlockRegistry.AR_ID)
			elif not aberta and atual == BlockRegistry.AR_ID:
				cm.trocar_estado_do_bloco(pos, id_portao)


## Jornada linear: enquanto o portão está fechado, quem passar para as Colinas
## (por cima do muro, voando numa montaria, por um save antigo) volta para a
## frente do portão, com um aviso de no máximo um a cada 3 s.
func _conter_na_zona(delta: float) -> void:
	_espera_aviso_zona = maxf(0.0, _espera_aviso_zona - delta)
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	if jogador == null:
		return
	## Jornada (ADR-061): vale para todos os muros; a zona máxima é a primeira
	## com o muro de saída fechado.
	var maxima := Zonas.zona_maxima_aberta()
	if Zonas.zona_de(jogador.global_position.x, jogador.global_position.z) <= maxima:
		return
	jogador.global_position = Zonas.ponto_de_retorno(_nivel_piso, maxima)
	if jogador is CharacterBody3D:
		(jogador as CharacterBody3D).velocity = Vector3.ZERO
	if _espera_aviso_zona <= 0.0:
		_espera_aviso_zona = 3.0
		EventBus.aviso.emit(aviso_da_zona(maxima))


## Aviso de quem tentou passar do muro n antes da hora.
static func aviso_da_zona(n: int) -> String:
	if n <= 1:
		return "As Colinas de Pedra abrem quando você vencer o Ginásio Normal."
	return (
		"%s abre quando você vencer o Ginásio %s."
		% [
			Zonas.ambiente_do_tipo(Zonas.tipo_da_zona(n + 1)),
			TabelaTipos.nome(Zonas.tipo_da_zona(n))
		]
	)


## Save antigo (antes dos portões) pode ter o jogador numa sala ainda fechada:
## ele volta para a frente do ginásio em vez de ficar preso. ADR-055: na
## Aventura vale o ponto de pouso (dentro do fuste oco de uma torre, ou no alto
## de uma peça nova sobre um piso alcançável, também volta); no Criativo, que
## voa, basta a coluna.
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
	var nivel := -1
	if not ModoCriativo.ativo():
		## O nó do jogador fica 0,95 acima dos pés.
		var pisado := floori(jogador.global_position.y - 0.96) - _nivel_piso
		nivel = PlantaGinasio.ponto_de_pouso(tipo, abertos, coluna, pisado)
	for p: Vector3i in PlantaGinasio.alcancaveis(tipo, abertos, coluna, nivel):
		if p.x != coluna.x or p.z != coluna.y:
			continue
		if nivel < 0 or absi(p.y - nivel) <= PlantaGinasio.TOLERANCIA_POUSO:
			return
	jogador.global_position = posicao_de_entrada(tipo)
	## O jogador espera parado até o chunk da entrada ter colisão (ADR-026).
	var cm := _chunk_manager()
	if cm != null:
		cm.reordenar_fila()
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
