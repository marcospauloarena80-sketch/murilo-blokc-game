class_name CreatureSpawner
extends Node3D
## Spawna Pokémon selvagens periodicamente: passivos de dia, agressivos de noite —
## sempre na superfície. Desde a F11 (ADR-024) o spawn também respeita o
## bioma da posição sorteada — espécies de caverna continuam onipresentes
## à noite (mesmo comportamento da F7/ADR-020), as outras exigem o habitat
## certo (ADR-040).

const CreatureScene := preload("res://entities/creatures/creature.tscn")

## Consolidação 2, D-004 (decisão C6): teto de selvagens vivos (Cubelins e animais
## juntos) por área onde o jogador está; intervalo de 15 s para 6 s.
const INTERVALO_SPAWN_SEG: float = 6.0
const MAX_CRIATURAS: int = 14
const MAX_CRIATURAS_CAMPO: int = 10  ## zonas 3 em diante ("campo_aberto")
const MAX_CRIATURAS_VILAREJO: int = 8  ## raio seguro do vilarejo (só dóceis, nível ≤ 5)
## Ao entrar numa área, nasce até esta fração do teto dela (arredondada), 2 tentativas por quadro.
const FRACAO_PREENCHIMENTO: float = 0.6
const JANELA_PREENCHIMENTO_SEG: float = 20.0
const TENTATIVAS_PREENCHIMENTO_POR_QUADRO: int = 2
const MAX_POR_ESPECIE: int = 2
const MAX_POR_ESPECIE_RARA: int = 1
const DISTANCIA_MINIMA_ENTRE_SELVAGENS: float = 6.0
## Animais (Ciclo 8, 8B) têm limite próprio, além do de Cubelins.
const MAX_ANIMAIS: int = 6
const CHANCE_ANIMAL: float = 0.5
const RAIO_SPAWN_MIN: float = 10.0
const RAIO_SPAWN_MAX: float = 24.0
const RAIO_DESPAWN: float = 48.0
## Caixa da criatura (0.7) é centrada na origem: nascer com o centro no topo do
## bloco deixava metade dela dentro do chão. Com a malha do avesso a física a
## empurrava pra fora por acaso; com a malha certa ela atravessava (ADR-027).
const ALTURA_ACIMA_DO_CHAO: float = 0.4
const GRAMA_ID: int = 1
## Perto do vilarejo (Ciclo 9, 9A) os agressivos fortes não nascem à noite.
const RAIO_VILAREJO_SEGURO: float = 30.0
const AGRESSIVOS_PERTO_DO_VILAREJO := ["geodude", "shinx"]
const HABITAT_CAVERNA: String = "caverna"  ## camada onipresente à noite (F6/F7), não é anel
const PESO_POR_RARIDADE: Dictionary = {"comum": 4, "incomum": 2, "rara": 1}

## Consolidação 2, D-002/D-004: parâmetros do spawn. O padrão é o valor final da
## decisão C6 (as constantes acima); o ensaio por degraus muda em tempo de execução.
var intervalo_seg: float = INTERVALO_SPAWN_SEG
var max_criaturas: int = MAX_CRIATURAS
var max_animais: int = MAX_ANIMAIS
var raio_min: float = RAIO_SPAWN_MIN
var raio_max: float = RAIO_SPAWN_MAX
var raio_despawn: float = RAIO_DESPAWN
var max_criaturas_campo: int = MAX_CRIATURAS_CAMPO
var max_criaturas_vilarejo: int = MAX_CRIATURAS_VILAREJO
var fracao_preenchimento: float = FRACAO_PREENCHIMENTO
## Máximo de selvagens vivos da mesma espécie (e das raras); 0 = sem limite.
var max_por_especie: int = MAX_POR_ESPECIE
var max_por_especie_rara: int = MAX_POR_ESPECIE_RARA
## Distância mínima até outro selvagem vivo; 0 = sem mínimo.
var distancia_minima: float = DISTANCIA_MINIMA_ENTRE_SELVAGENS
## Tentativas extras no primeiro quadro jogando (D-002); 0 = desligado.
var preenchimento_inicial: int = 0

## Área do jogador: "vilarejo", "mundo", "campo_aberto" ou "interior" (ginásio).
var area_atual: String = ""

## Por que a última tentativa não gerou criatura (diagnóstico; "" = gerou).
var ultimo_motivo_sem_spawn: String = ""

var _chunk_manager: ChunkManager
var _jogador: Node3D
var _tempo_desde_spawn: float = 0.0
var _rng := RandomNumberGenerator.new()
var _preencheu: bool = false
var _tempo_preenchimento: float = 0.0


func _process(delta: float) -> void:
	_garantir_referencias()
	if GameState.current_state != GameState.State.PLAYING:
		return
	_despawnar_distantes()
	_atualizar_area(delta)
	if not _preencheu:
		_preencheu = true
		for _i in range(preenchimento_inicial):
			_tentar_spawnar()
	_tempo_desde_spawn += delta
	if _tempo_desde_spawn < intervalo_seg:
		return
	_tempo_desde_spawn = 0.0
	_tentar_spawnar()


## Área onde o jogador está (C6): ginásio por dentro, vilarejo, campo aberto
## (zona 3 em diante) ou o resto do mundo.
static func area_de(x: float, z: float) -> String:
	if PlantaGinasio.dentro_de_algum(int(floor(x)), int(floor(z))):
		return "interior"
	if Vector2(x, z).distance_to(WorldGenerator.CENTRO_MUNDO) <= RAIO_VILAREJO_SEGURO:
		return "vilarejo"
	if Zonas.zona_de(x, z) >= 3:
		return "campo_aberto"
	return "mundo"


## Teto de selvagens vivos na área (nunca acima de max_criaturas); interior = 0.
func limite_da_area(area: String) -> int:
	match area:
		"interior":
			return 0
		"vilarejo":
			return mini(max_criaturas, max_criaturas_vilarejo)
		"campo_aberto":
			return mini(max_criaturas, max_criaturas_campo)
	return max_criaturas


## Ao mudar de área abre uma janela que preenche até fracao_preenchimento do teto.
func _atualizar_area(delta: float) -> void:
	if _jogador == null:
		return
	var area := area_de(_jogador.global_position.x, _jogador.global_position.z)
	if area != area_atual:
		area_atual = area
		_tempo_preenchimento = JANELA_PREENCHIMENTO_SEG if fracao_preenchimento > 0.0 else 0.0
		return
	if _tempo_preenchimento <= 0.0:
		return
	var alvo := roundi(fracao_preenchimento * limite_da_area(area_atual))
	if get_tree().get_nodes_in_group("creature").size() >= alvo:
		_tempo_preenchimento = 0.0
		return
	_tempo_preenchimento -= delta
	for _i in range(TENTATIVAS_PREENCHIMENTO_POR_QUADRO):
		_tentar_spawnar()


func _garantir_referencias() -> void:
	if _chunk_manager == null:
		_chunk_manager = get_tree().get_first_node_in_group("chunk_manager") as ChunkManager
	if _jogador == null:
		_jogador = get_tree().get_first_node_in_group("player")


func _tentar_spawnar() -> void:
	_garantir_referencias()
	if _jogador == null or _chunk_manager == null:
		ultimo_motivo_sem_spawn = "sem jogador ou chunk_manager"
		return
	var area := area_de(_jogador.global_position.x, _jogador.global_position.z)
	if area == "interior":
		ultimo_motivo_sem_spawn = "jogador dentro do ginásio"
		return
	var animais: int = get_tree().get_nodes_in_group("animal").size()
	var vivos: int = get_tree().get_nodes_in_group("creature").size()
	var cheio_de_cubelins: bool = vivos >= limite_da_area(area)
	if cheio_de_cubelins and not _missao_pede_selvagem():
		ultimo_motivo_sem_spawn = "limite de criaturas"
		return

	var angulo: float = randf() * TAU
	var raio: float = randf_range(raio_min, raio_max)
	var x: int = int(floor(_jogador.global_position.x + cos(angulo) * raio))
	var z: int = int(floor(_jogador.global_position.z + sin(angulo) * raio))
	if not _chunk_manager.chunk_pronto_em(Vector3(x, 0, z)):
		ultimo_motivo_sem_spawn = "chunk sem colisão"  # cairia pelo mundo (ADR-026)
		return
	var y: int = _altura_da_superficie(x, z)
	if y < 0:
		ultimo_motivo_sem_spawn = "sem superfície em %d,%d" % [x, z]
		return
	var proibido := _lugar_proibido(x, y, z)
	if proibido == "" and distancia_minima > 0.0 and _selvagem_perto(x, z):
		proibido = "perto de outro selvagem em %d,%d" % [x, z]
	if proibido != "":
		ultimo_motivo_sem_spawn = proibido
		return

	var periodo: String = "noite" if GameState.eh_noite() else "dia"
	var zona := Zonas.zona_de(x, z)
	## Consolidação 2, C-005: baixa antes os pacotes das espécies da zona.
	PacotesModelos.pre_carregar_zona(get_tree(), Zonas.tipo_da_zona(zona) if zona >= 3 else "")
	var bioma_id := WorldGenerator.bioma_em(x, z)
	if zona >= 3:
		_spawnar_na_zona(x, y, z, periodo, zona, cheio_de_cubelins)
	elif not (
		periodo == "dia"
		and animais < max_animais
		and not cheio_de_cubelins
		and randf() < CHANCE_ANIMAL
		and _spawnar_animal(x, y, z, bioma_id)
	):
		_spawnar_cubelin(x, y, z, periodo, bioma_id, cheio_de_cubelins)


## D-002: algum selvagem vivo a menos de distancia_minima (no plano) de x, z.
func _selvagem_perto(x: int, z: int) -> bool:
	var ponto := Vector2(x + 0.5, z + 0.5)
	for no: Node in get_tree().get_nodes_in_group("creature"):
		var p := (no as Node3D).global_position
		if Vector2(p.x, p.z).distance_to(ponto) < distancia_minima:
			return true
	return false


func _missao_pede_selvagem() -> bool:
	var quest := GameState.quest_atual()
	return quest != null and quest.tipo in ["capturar", "derrotar"]


## D-002/D-004: tira as espécies que já têm o máximo vivo (2; 1 se rara); 0 = não mexe.
func _sem_excesso_da_especie(candidatas: Array[CreatureDef]) -> Array[CreatureDef]:
	if max_por_especie <= 0:
		return candidatas
	var vivos: Dictionary = {}
	for no: Node in get_tree().get_nodes_in_group("creature"):
		var especie: Variant = no.get("especie")
		if especie is CreatureDef:
			var id := (especie as CreatureDef).especie_id
			vivos[id] = int(vivos.get(id, 0)) + 1
	var resultado: Array[CreatureDef] = []
	for def: CreatureDef in candidatas:
		var maximo := max_por_especie_rara if def.raridade == "rara" else max_por_especie
		if int(vivos.get(def.especie_id, 0)) < maximo:
			resultado.append(def)
	return resultado


## D-002: parâmetros atuais (o ensaio e a sonda leem daqui).
func parametros() -> Dictionary:
	return {
		"intervalo_seg": intervalo_seg,
		"max_criaturas": max_criaturas,
		"max_animais": max_animais,
		"raio_min": raio_min,
		"raio_max": raio_max,
		"raio_despawn": raio_despawn,
		"max_criaturas_campo": max_criaturas_campo,
		"max_criaturas_vilarejo": max_criaturas_vilarejo,
		"fracao_preenchimento": fracao_preenchimento,
		"max_por_especie": max_por_especie,
		"max_por_especie_rara": max_por_especie_rara,
		"distancia_minima": distancia_minima,
		"preenchimento_inicial": preenchimento_inicial,
	}


## D-002: muda só as chaves conhecidas (o ensaio por degraus usa em tempo de execução).
func aplicar_parametros(novos: Dictionary) -> void:
	for chave: String in parametros():
		if novos.has(chave):
			set(chave, novos[chave])


func restaurar_padrao() -> void:
	aplicar_parametros(
		{
			"intervalo_seg": INTERVALO_SPAWN_SEG,
			"max_criaturas": MAX_CRIATURAS,
			"max_animais": MAX_ANIMAIS,
			"raio_min": RAIO_SPAWN_MIN,
			"raio_max": RAIO_SPAWN_MAX,
			"raio_despawn": RAIO_DESPAWN,
			"max_criaturas_campo": MAX_CRIATURAS_CAMPO,
			"max_criaturas_vilarejo": MAX_CRIATURAS_VILAREJO,
			"fracao_preenchimento": FRACAO_PREENCHIMENTO,
			"max_por_especie": MAX_POR_ESPECIE,
			"max_por_especie_rara": MAX_POR_ESPECIE_RARA,
			"distancia_minima": DISTANCIA_MINIMA_ENTRE_SELVAGENS,
			"preenchimento_inicial": 0,
		}
	)


## Lago ou prédio de ginásio (ADR-043): "" quando pode nascer.
func _lugar_proibido(x: int, y: int, z: int) -> String:
	if _chunk_manager.get_block(Vector3i(x, y + 1, z)) == BlockRegistry.AGUA_ID:
		return "lago em %d,%d" % [x, z]
	if PlantaGinasio.dentro_de_algum(x, z):
		return "dentro do ginásio em %d,%d" % [x, z]
	return ""


func _spawnar_cubelin(
	x: int, y: int, z: int, periodo: String, bioma_id: String, cheio_de_cubelins: bool
) -> void:
	var perto: bool = Vector2(x, z).distance_to(WorldGenerator.CENTRO_MUNDO) <= RAIO_VILAREJO_SEGURO
	var candidatas := _sem_excesso_da_especie(
		_especies_do_periodo_e_bioma(periodo, bioma_id, perto)
	)
	var def: CreatureDef = _alvo_de_missao_faltando(candidatas)
	if def == null:
		if cheio_de_cubelins:
			ultimo_motivo_sem_spawn = "limite de criaturas"
			return
		if candidatas.is_empty():
			ultimo_motivo_sem_spawn = "nenhuma espécie pra %s/%s" % [periodo, bioma_id]
			return
		def = candidatas[randi() % candidatas.size()]
	ultimo_motivo_sem_spawn = ""

	var criatura := CreatureScene.instantiate() as Creature
	criatura.configurar(def)
	criatura.definir_nivel(NivelPorRegiao.sortear(bioma_id, _rng, perto))
	add_child(criatura)
	criatura.global_position = Vector3(x + 0.5, y + 1.0 + ALTURA_ACIMA_DO_CHAO, z + 0.5)


## Auditoria QA-017: a missão 6 pede um Budew (4 de 61 no sorteio da floresta
## de dia), a 5 um Geodude (só à noite) e o limite enchia com outras espécies.
## Sem nenhum alvo vivo da missão de capturar ou derrotar, ele nasce na próxima
## posição do habitat dele, mesmo com o limite cheio (no máximo um a mais).
## null = sorteio normal.
func _alvo_de_missao_faltando(candidatas: Array[CreatureDef]) -> CreatureDef:
	var quest := GameState.quest_atual()
	if quest == null or not quest.tipo in ["capturar", "derrotar"]:
		return null
	var alvo: CreatureDef = null
	for def: CreatureDef in candidatas:
		if def.especie_id == quest.alvo_id:
			alvo = def
			break
	if alvo == null:
		return null
	for criatura: Node in get_tree().get_nodes_in_group("creature"):
		var especie: Variant = criatura.get("especie")
		if especie is CreatureDef and (especie as CreatureDef).especie_id == quest.alvo_id:
			return null
	return alvo


## Animais nascem de dia, só em grama, no bioma da espécie. true = nasceu.
func _spawnar_animal(x: int, y: int, z: int, bioma_id: String) -> bool:
	if _chunk_manager.get_block(Vector3i(x, y, z)) != GRAMA_ID:
		return false
	var candidatas: Array[CreatureDef] = []
	for id: String in CreatureRegistry.ids_animais():
		var def: CreatureDef = CreatureRegistry.get_creature(id)
		if def.bioma_animal == "" or def.bioma_animal == bioma_id:
			candidatas.append(def)
	candidatas = _sem_excesso_da_especie(candidatas)
	if candidatas.is_empty():
		return false
	ultimo_motivo_sem_spawn = ""
	var animal := CreatureScene.instantiate() as Creature
	animal.configurar(candidatas[randi() % candidatas.size()])
	add_child(animal)
	animal.global_position = Vector3(x + 0.5, y + 1.0 + ALTURA_ACIMA_DO_CHAO, z + 0.5)
	return true


func _especies_do_periodo_e_bioma(
	periodo: String, bioma_id: String, perto_do_vilarejo: bool = false
) -> Array[CreatureDef]:
	## Habitat da espécie (ADR-040): o bioma da posição, mais a camada de
	## caverna, que continua onipresente à noite (F6/F7). Comuns pesam mais.
	var tempestade := _tempestade_ativa()
	var resultado: Array[CreatureDef] = []
	for id: String in CreatureRegistry.ids_selvagens():
		var def: CreatureDef = CreatureRegistry.get_creature(id)
		if def.periodo_spawn != periodo:
			continue
		var no_bioma := def.habitat.has(bioma_id)
		var na_caverna := periodo == "noite" and def.habitat.has(HABITAT_CAVERNA)
		if not (no_bioma or na_caverna):
			continue
		if (
			perto_do_vilarejo
			and def.eh_agressivo
			and not AGRESSIVOS_PERTO_DO_VILAREJO.has(def.especie_id)
		):
			continue
		var peso: int = int(PESO_POR_RARIDADE.get(def.raridade, 1))
		if tempestade and def.tipos.has("electric"):
			peso *= 2  # peso dobrado durante tempestade (F11, ADR-024)
		for _i in range(peso):
			resultado.append(def)
	return resultado


func _tempestade_ativa() -> bool:
	var clima := get_tree().get_first_node_in_group("weather_system") as WeatherSystem
	return clima != null and clima.eh_tempestade()


func _altura_da_superficie(x: int, z: int) -> int:
	return _chunk_manager.altura_da_superficie(x, z)


func _despawnar_distantes() -> void:
	if _jogador == null:
		return
	for no: Node in get_tree().get_nodes_in_group("creature"):
		var criatura := no as Node3D
		if criatura.global_position.distance_to(_jogador.global_position) > raio_despawn:
			criatura.queue_free()


## Jornada (ADR-061): nas zonas 3-18 nasce a fauna do tipo da zona
## (data/pokemon/distribuicao.json, só 1º estágio) mais as neutras de toda a
## jornada ("comum_global"), no período do dia (sem espécie noturna, as do
## dia) e com o peso da raridade; o nível segue a zona (Zonas.faixa_de_nivel).
func _spawnar_na_zona(
	x: int, y: int, z: int, periodo: String, zona: int, cheio_de_cubelins: bool
) -> void:
	if cheio_de_cubelins:
		ultimo_motivo_sem_spawn = "limite de criaturas"
		return
	var candidatas := _sem_excesso_da_especie(especies_da_zona(Zonas.tipo_da_zona(zona), periodo))
	if candidatas.is_empty():
		ultimo_motivo_sem_spawn = "nenhuma espécie pra zona %d/%s" % [zona, periodo]
		return
	ultimo_motivo_sem_spawn = ""
	var criatura := CreatureScene.instantiate() as Creature
	criatura.configurar(candidatas[randi() % candidatas.size()])
	var faixa := Zonas.faixa_de_nivel(zona)
	criatura.definir_nivel(_rng.randi_range(faixa.x, faixa.y))
	add_child(criatura)
	criatura.global_position = Vector3(x + 0.5, y + 1.0 + ALTURA_ACIMA_DO_CHAO, z + 0.5)


## Sorteio ponderado (repetições pelo peso da raridade) das espécies de primeiro
## estágio da zona do tipo `tipo` no período; sem nenhuma no período, as de qualquer período.
static func especies_da_zona(tipo: String, periodo: String) -> Array[CreatureDef]:
	var especies: Dictionary = CreatureRegistry.distribuicao().get("especies", {})
	var resultado: Array[CreatureDef] = []
	for so_do_periodo: bool in [true, false]:
		for id: String in especies:
			var dados: Dictionary = especies[id]
			if String(dados["ginasio"]) != tipo and not bool(dados.get("comum_global", false)):
				continue
			if so_do_periodo and String(dados.get("periodo", "dia")) != periodo:
				continue
			var def: CreatureDef = CreatureRegistry.get_creature(id)
			## Só o primeiro estágio anda solto (as evoluções vêm de batalha/poção).
			if def == null or def.eh_lendario() or def.estagio != 1:
				continue
			for _i in range(int(PESO_POR_RARIDADE.get(String(dados.get("raridade", "")), 1))):
				resultado.append(def)
		## Só as neutras no período não bastam: a zona precisa da fauna dela.
		var do_tipo := 0
		for def: CreatureDef in resultado:
			if String((especies.get(def.especie_id, {}) as Dictionary).get("ginasio", "")) == tipo:
				do_tipo += 1
		if do_tipo > 0:
			return resultado
		resultado.clear()
	return resultado
