class_name Montaria
extends Node
## Montarias (plano §10.9, W16): o jogador monta um Pokémon da equipe que tenha
## `montaria` no catálogo e anda (terra), voa (ar) ou nada na superfície (agua).
## Filho do Player; enquanto `montado`, o Player delega a física a `fisica()`.
## Quando cada modo libera está em data/campanha/montarias.json (zona e
## insígnias). Com o Muro das Colinas fechado, montado não passa da linha da
## divisa (nem voando por cima). Sem alocação por quadro: modos liberados e
## altura do chão ficam em cache e só mudam ao trocar de zona/coluna.

signal mudou(montado: bool)

const CAMINHO: String = "res://data/campanha/montarias.json"
const TERRA: String = "terra"
const AR: String = "ar"
const AGUA: String = "agua"
const PES: float = 0.95  ## centro da cápsula do jogador até os pés
const FORCA_PULO: float = 6.0
const GRAVIDADE: float = 9.8
const RAIO: float = 0.6  ## folga da divisa (cápsula + corpo da montaria)
## Voando mais alto que isto acima do chão, descer da montaria é recusado
## (a pé, a queda a partir de 3 blocos machuca: Player.ALTURA_QUEDA_SEGURA).
const ALTURA_DESMONTAR_SEGURA: float = 3.0

static var _cfg: Dictionary = {}

var jogador: CharacterBody3D
var chunks: ChunkManager  ## null em teste: sem água e chão em y = 0
var montado: bool = false
var instancia: CreatureInstance
var def: CreatureDef
var corpo: CorpoPokemon
var modo: String = ""
var altura_visual: float = 0.0  ## metros do corpo já escalado
var altura_assento: float = 0.0  ## dos pés até onde o jogador senta

var _velocidade: float = 5.0
var _pode_terra: bool = false
var _pode_ar: bool = false
var _pode_agua: bool = false
var _zona: int = 0
var _anim: String = ""
var _coluna_chao: Vector2i = Vector2i(-99999, -99999)
var _y_chao: float = 0.0
var _companheiro_escondido: Node3D


static func config() -> Dictionary:
	if _cfg.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		_cfg = lido if lido is Dictionary else {}
	return _cfg


## --- Regras puras (testáveis) ----------------------------------------------


static func modos_da(especie: CreatureDef) -> Array:
	if especie == null or especie.montaria.is_empty():
		return []
	return especie.montaria.get("tipos", [especie.montaria.get("tipo", TERRA)])


static func modo_liberado(
	especie: CreatureDef, modo_pedido: String, zona: int, insignias: int
) -> bool:
	if not modos_da(especie).has(modo_pedido):
		return false
	var c := config()
	if modo_pedido == TERRA:
		var limites: Dictionary = c["terra"]["altura_max_m_por_zona"]
		var chave := str(zona)
		return not limites.has(chave) or especie.altura <= float(limites[chave])
	return insignias >= int(c[modo_pedido]["insignias"])


## Modo ao montar: na água só nadar (ou voar); em terra, andar antes de voar.
static func modo_inicial(especie: CreatureDef, zona: int, insignias: int, na_agua: bool) -> String:
	if na_agua:
		if modo_liberado(especie, AGUA, zona, insignias):
			return AGUA
	elif modo_liberado(especie, TERRA, zona, insignias):
		return TERRA
	if modo_liberado(especie, AR, zona, insignias):
		return AR
	return ""


## Primeiro da equipe (o companheiro é o [0]) que dá para montar agora.
static func escolher(equipe: Array, zona: int, insignias: int, na_agua: bool) -> CreatureInstance:
	for criatura: CreatureInstance in equipe:
		if criatura.esta_desmaiado():
			continue
		if modo_inicial(criatura.especie_def(), zona, insignias, na_agua) != "":
			return criatura
	return null


## Por que este Pokémon não carrega o jogador agora (texto para o aviso, com o
## nome); "" = carrega. Mesmo critério de modo_inicial, motivo a motivo.
static func motivo_recusa(
	criatura: CreatureInstance, zona: int, insignias: int, na_agua: bool
) -> String:
	var especie := criatura.especie_def()
	var nome := criatura.nome_exibido()
	if criatura.esta_desmaiado():
		return "%s está desmaiado e precisa descansar." % nome
	var modos := modos_da(especie)
	if modos.is_empty():
		return "%s não aguenta te carregar." % nome
	if modo_inicial(especie, zona, insignias, na_agua) != "":
		return ""
	var c := config()
	if modos == [AGUA] and not na_agua:
		return "%s só te carrega nadando: entre na água para montar." % nome
	if modos.has(TERRA) and not na_agua:
		if not modo_liberado(especie, TERRA, zona, insignias):
			return "%s é grande demais para montar aqui. Tente depois do Muro das Colinas." % nome
	if na_agua and not modos.has(AGUA) and not modos.has(AR):
		return "%s não nada: saia da água para montar." % nome
	if modos.has(AGUA) and na_agua:
		return "%s só nada com você depois de %d insígnias." % [nome, int(c[AGUA]["insignias"])]
	if modos.has(AR):
		return "%s só voa com você depois de %d insígnias." % [nome, int(c[AR]["insignias"])]
	return "%s não consegue te carregar aqui." % nome


## Fração da altura onde o jogador senta: a da espécie/forma (assento_por_especie,
## depois a da espécie-base) ou a padrão de visual.fracao_assento.
static func fracao_assento_de(especie: CreatureDef) -> float:
	var c := config()
	var por_especie: Dictionary = c.get("assento_por_especie", {})
	for chave: String in [especie.especie_id, especie.especie_base]:
		if por_especie.has(chave):
			return float(por_especie[chave])
	return float(c["visual"]["fracao_assento"])


static func velocidade_de(especie: CreatureDef) -> float:
	var v: Dictionary = config()["velocidade"]
	var bruta := float(especie.montaria.get("velocidade", v["referencia"]))
	var fator := clampf(
		bruta / float(v["referencia"]), float(v["fator_min"]), float(v["fator_max"])
	)
	return float(v["base"]) * fator


## Menor z permitido montado: a divisa fechada é uma parede infinita para cima.
static func z_minimo(aberta: bool) -> float:
	return -INF if aberta else float(Zonas.z_divisa()) + 1.0 + RAIO


## Velocidade em z corrigida para não cruzar z_min neste passo.
static func conter_z(z: float, vel_z: float, delta: float, z_min: float) -> float:
	if z + vel_z * delta >= z_min:
		return vel_z
	return maxf(0.0, (z_min - z) / maxf(delta, 0.0001))


## Velocidade vertical do voo: subir até o teto, descer, ou pairar.
static func vertical_voo(y: float, y_chao: float, subir: bool, descer: bool) -> float:
	var voo: Dictionary = config()["voo"]
	var subida := float(voo["subida"])
	var teto := minf(y_chao + float(voo["teto_acima_do_chao"]), float(voo["teto_absoluto"]))
	if descer:
		return -subida
	if y > teto:
		return -subida * 0.5
	if subir:
		return minf(subida, (teto - y) * 10.0)
	return 0.0


## --- Montar e desmontar ----------------------------------------------------


func configurar(novo_jogador: CharacterBody3D) -> void:
	jogador = novo_jogador
	chunks = (
		get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
		if is_inside_tree()
		else null
	)


func alternar() -> bool:
	if montado:
		if not pode_desmontar():
			EventBus.aviso.emit("Pouse antes de descer: segure Agachar para baixar.")
			return false
		desmontar()
		return true
	return montar()


## Desce a qualquer hora, menos voando alto (a queda machucaria).
func pode_desmontar() -> bool:
	if not montado or modo != AR or jogador == null:
		return true
	var p := jogador.global_position
	return p.y - PES - _altura_chao(p) <= ALTURA_DESMONTAR_SEGURA


func montar(escolhida: CreatureInstance = null) -> bool:
	if montado or jogador == null:
		return false
	var p := jogador.global_position
	var zona := Zonas.zona_de(p.x, p.z)
	var insignias := GameState.insignias_conquistadas.size()
	var na_agua := _agua(p) or _agua(p - Vector3(0.0, PES, 0.0))
	if escolhida == null:
		escolhida = escolher(GameState.equipe_cubelins, zona, insignias, na_agua)
	if escolhida == null:
		EventBus.aviso.emit(_aviso_sem_montaria(zona, insignias, na_agua))
		return false
	instancia = escolhida
	def = escolhida.especie_def()
	modo = modo_inicial(def, zona, insignias, na_agua)
	if modo == "":
		return false
	_zona = zona
	_atualizar_liberacao(zona, insignias)
	_velocidade = velocidade_de(def)
	_criar_corpo()
	_esconder_companheiro(true)
	montado = true
	_anim = ""
	mudou.emit(true)
	return true


func desmontar(aviso: String = "") -> void:
	if not montado:
		return
	montado = false
	if is_instance_valid(corpo):
		corpo.queue_free()
	corpo = null
	_esconder_companheiro(false)
	instancia = null
	def = null
	modo = ""
	if aviso != "":
		EventBus.aviso.emit(aviso)
	mudou.emit(false)


## Aviso amigável: o motivo do companheiro (o primeiro da equipe).
static func _aviso_sem_montaria(zona: int, insignias: int, na_agua: bool) -> String:
	if GameState.equipe_cubelins.is_empty():
		return "Você ainda não tem Pokémon para montar."
	var motivo := motivo_recusa(GameState.equipe_cubelins[0], zona, insignias, na_agua)
	if motivo == "":
		motivo = "Nenhum Pokémon da equipe pode ser montado aqui ainda."
	return motivo


func _criar_corpo() -> void:
	var visual: Dictionary = config()["visual"]
	corpo = CorpoPokemon.criar(def, def.especie_id)
	corpo.name = "CorpoMontaria"
	var bruta := maxf(corpo.altura(), 0.1)
	var alvo := clampf(bruta, float(visual["altura_min_m"]), float(visual["altura_max_m"]))
	var escala := alvo / bruta
	corpo.scale = Vector3.ONE * escala
	corpo.position = Vector3(0.0, -PES, 0.0)
	altura_visual = alvo
	altura_assento = alvo * fracao_assento_de(def)
	jogador.add_child(corpo)


func _esconder_companheiro(esconder: bool) -> void:
	if not esconder:
		if is_instance_valid(_companheiro_escondido):
			_companheiro_escondido.visible = true
		_companheiro_escondido = null
		return
	if GameState.equipe_cubelins.is_empty() or GameState.equipe_cubelins[0] != instancia:
		return
	var comp := get_tree().root.find_child("Companheiro", true, false) if is_inside_tree() else null
	if comp is Companheiro and is_instance_valid((comp as Companheiro).criatura):
		_companheiro_escondido = (comp as Companheiro).criatura
		_companheiro_escondido.visible = false


func _atualizar_liberacao(zona: int, insignias: int) -> void:
	_pode_terra = modo_liberado(def, TERRA, zona, insignias)
	_pode_ar = modo_liberado(def, AR, zona, insignias)
	_pode_agua = modo_liberado(def, AGUA, zona, insignias)


## --- Quadro a quadro -------------------------------------------------------


## Chamado pelo Player no _physics_process enquanto montado.
func fisica(delta: float, jogando: bool) -> void:
	var p := jogador.global_position
	if not GameState.equipe_cubelins.has(instancia) or instancia.esta_desmaiado():
		desmontar()
		return
	var zona := Zonas.zona_de(p.x, p.z)
	if zona != _zona:
		_zona = zona
		_atualizar_liberacao(zona, GameState.insignias_conquistadas.size())
		if not _modo_atual_liberado():
			desmontar("%s ainda não anda por aqui." % instancia.nome_exibido())
			return
	var entrada := Vector2.ZERO
	var subir := false
	var descer := false
	var pulou := false
	if jogando:
		entrada = Input.get_vector("mover_esquerda", "mover_direita", "mover_frente", "mover_tras")
		subir = Input.is_action_pressed("pular")
		pulou = Input.is_action_just_pressed("pular")
		descer = Input.is_action_pressed("agachar")
	var centro_agua := _agua(p)
	var pes_agua := _agua(p - Vector3(0.0, PES, 0.0)) or _agua(p - Vector3(0.0, PES + 0.6, 0.0))
	if not _trocar_modo(centro_agua, pes_agua, pulou):
		return
	var direcao := (jogador.transform.basis * Vector3(entrada.x, 0.0, entrada.y)).normalized()
	var v := jogador.velocity
	v.x = direcao.x * _velocidade
	v.z = direcao.z * _velocidade
	match modo:
		AR:
			v.y = vertical_voo(p.y, _altura_chao(p), subir, descer)
			if centro_agua and not _pode_agua:
				v.y = maxf(v.y, 0.0)  ## não mergulha
		AGUA:
			var alvo := _topo_agua(p) - _submerso() + PES
			v.y = clampf((alvo - p.y) * 5.0, -3.0, 3.0)
			if jogador.is_on_wall() and direcao != Vector3.ZERO:
				v.y = 4.0  ## sobe na margem
		_:
			if jogador.is_on_floor():
				v.y = FORCA_PULO if pulou else minf(v.y, 0.0)
			else:
				v.y -= GRAVIDADE * delta
	v.z = conter_z(p.z, v.z, delta, z_minimo(Zonas.divisa_aberta()))
	jogador.velocity = v
	jogador.move_and_slide()
	if modo == AR and jogador.is_on_floor() and not subir and _pode_terra:
		modo = TERRA  ## pousou
	_animar(direcao != Vector3.ZERO)


## Transições de modo; false quando desmontou.
func _trocar_modo(centro_agua: bool, pes_agua: bool, pulou: bool) -> bool:
	match modo:
		TERRA:
			if pulou and _pode_ar:
				modo = AR
			elif centro_agua:
				if _pode_agua:
					modo = AGUA
				elif _pode_ar:
					modo = AR
				else:
					desmontar("A água ficou funda: %s não nada!" % instancia.nome_exibido())
					return false
		AGUA:
			if pulou and _pode_ar:
				modo = AR
			elif not pes_agua and not centro_agua:
				if _pode_terra:
					modo = TERRA
				elif _pode_ar:
					modo = AR
				else:
					desmontar("%s só anda na água." % instancia.nome_exibido())
					return false
		AR:
			if centro_agua and _pode_agua:
				modo = AGUA
	return true


func _modo_atual_liberado() -> bool:
	match modo:
		TERRA:
			return _pode_terra
		AR:
			return _pode_ar
		AGUA:
			return _pode_agua
	return false


func _animar(movendo: bool) -> void:
	var nome := "idle"
	match modo:
		AR:
			nome = "voo"
		AGUA:
			nome = "nado"
		_:
			if movendo:
				nome = "run"
	if nome != _anim and is_instance_valid(corpo):
		_anim = nome
		corpo.tocar(nome)


func _submerso() -> float:
	return altura_visual * float(config()["nado"]["fracao_submersa"])


func _agua(ponto: Vector3) -> bool:
	return chunks != null and chunks.get_block(Vector3i(ponto.floor())) == BlockRegistry.AGUA_ID


## y do topo da coluna de água sob/ao redor dos pés.
func _topo_agua(p: Vector3) -> float:
	var celula := Vector3i((p - Vector3(0.0, PES + 0.6, 0.0)).floor())
	if chunks == null:
		return p.y - PES
	var achou := false
	for _i in range(8):
		if chunks.get_block(celula) == BlockRegistry.AGUA_ID:
			achou = true
			celula.y += 1
		elif achou:
			break
		else:
			celula.y += 1
	return float(celula.y) if achou else p.y - PES


## Altura do chão sob o jogador, recalculada só ao trocar de coluna.
func _altura_chao(p: Vector3) -> float:
	var coluna := Vector2i(floori(p.x), floori(p.z))
	if coluna != _coluna_chao:
		_coluna_chao = coluna
		_y_chao = (
			float(chunks.altura_da_superficie(coluna.x, coluna.y) + 1) if chunks != null else 0.0
		)
	return _y_chao
