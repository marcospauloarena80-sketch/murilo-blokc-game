class_name ChunkManager
extends Node3D
## Orquestra os chunks do mundo: geração, malha e colisão. Mundo finito 8x17 chunks
## (ADR-005, ADR-053). API pública: get_block/set_block em coordenadas de mundo.
##
## Carregamento em fluxo (ADR-026, achado jogando o build real): os chunks são
## gerados do chunk do jogador pra fora, dentro de um orçamento de tempo por frame,
## e o jogo libera o jogador assim que a área 3x3 em volta dele está pronta
## (sinal area_inicial_pronta). O resto do mundo continua carregando em segundo
## plano. Antes, o chunk do jogador era o 36º de 64 e cada frame de carregamento
## levava ~0,5 s mesmo nativo, o que travava a entrada no mundo na Web.

signal area_inicial_pronta
signal chunk_pronto(coord: Vector2i)
## Toda vez que a malha de um chunk é refeita (blocos mudaram): o minimapa
## recalcula só as colunas desse chunk (Missão 3).
signal chunk_remontado(coord: Vector2i)
signal mundo_gerado

const TerrenoShader := preload("res://assets/shaders/terreno.gdshader")
## Blocos que acendem as faces em volta à noite (lanterna e tocha, ADR-046).
const IDS_LUZ: Array[int] = [37, 9]
const DecoracaoShader := preload("res://assets/shaders/decoracao.gdshader")
const AguaShader := preload("res://assets/shaders/agua.gdshader")
const WORLD_CHUNKS_X: int = 8
## 17 em z (ADR-053): o Ginásio Normal monumental cresce para o sul do vale.
## As coordenadas de 0 a 127 não mudam, então saves antigos seguem válidos.
const WORLD_CHUNKS_Z: int = 17
const RAIO_AREA_INICIAL: int = 1
## Jornada dos 18 ginásios (ADR-061): ao norte de z 0 o mundo segue até o muro
## do fim da jornada (Zonas.z_minimo), mas só os chunks a até RAIO_JORNADA do
## jogador ficam na memória; os que passam de RAIO_JORNADA + FOLGA_JORNADA saem
## (as edições do jogador ficam em _edicoes e voltam quando o chunk é gerado de
## novo). O vale de sempre (0..WORLD_CHUNKS_Z) continua inteiro carregado.
const RAIO_JORNADA: int = 4
const FOLGA_JORNADA: int = 2
## F-019: prédio de ginásio fora do vale (zonas 2..18, na faixa nova de cada
## zona). Perto dele (FAIXA_ATIVACAO_GINASIO blocos da pegada com rampa) entram
## TODOS os chunks do prédio mais MARGEM_GINASIO_CHUNKS de folga, e ficam
## enquanto o jogador estiver ali; ao sair seguem a regra do raio e os que
## saem vão para um cache (até CACHE_GINASIO_MAX) de onde voltam sem gerar de
## novo. O vale não entra nessa regra: já fica inteiro na memória.
const FAIXA_ATIVACAO_GINASIO: int = 48
const MARGEM_GINASIO_CHUNKS: int = 3
const CACHE_GINASIO_MAX: int = 240
## Orçamento de trabalho por frame. Antes da área inicial o jogador não se move,
## então dá pra gastar mais por frame; depois, o jogo precisa continuar fluido.
const ORCAMENTO_CARREGANDO_USEC: int = 30000
const ORCAMENTO_JOGANDO_USEC: int = 6000
## SIZE_H é 16: coordenada de chunk = x >> 4, local = x & 15 (vale pra negativos).
const _DESLOCAMENTO_CHUNK: int = 4
const _MASCARA_LOCAL: int = 15

@export var world_seed: int = 12345
## Limita a geração ao quadrado de chunks em volta do centro (-1 = mundo
## inteiro, o padrão). O menu usa 1: só os 3x3 do centro pro cenário de fundo.
@export var raio_chunks: int = -1

var area_pronta: bool = false
## Cópias das constantes lidas em _process: os testes zeram o orçamento pra
## verificar o fatiamento sem depender do relógio.
var orcamento_carregando_usec: int = ORCAMENTO_CARREGANDO_USEC
var orcamento_jogando_usec: int = ORCAMENTO_JOGANDO_USEC

var _worldgen: WorldGenerator
var _mesher: ChunkMesher
var _material: ShaderMaterial
var _material_decoracao: ShaderMaterial
var _material_agua: ShaderMaterial
var _chunks: Dictionary = {}
var _chunk_nodes: Dictionary = {}
var _chunks_com_malha: Dictionary = {}
var _fila_geracao: Array[Vector2i] = []
var _fila_malha: Array[Vector2i] = []
var _fila_ordenada: bool = false
var _centro_area: Vector2i = Vector2i.ZERO
var _fila_sujos: Array[Vector2i] = []
var _edicoes: Dictionary = {}
var _plantas: Dictionary = {}  ## Vector3i -> true: blocos com cresce_para (Ciclo 8)
var _delta_pendente: Dictionary = {}
var _centro_jornada: Vector2i = Vector2i(-999, -999)
var _mundo_gerado_emitido: bool = false
var _nivel_ginasio: int = -1
var _ginasio_ativo: String = ""
var _cache_ginasio: Dictionary = {}  ## Vector2i -> {"chunk": ChunkData, "luzes": Array[Vector3i]}
var _ordem_cache: Array[Vector2i] = []  ## do mais antigo para o mais novo
var _luzes_dos_predios: Dictionary = {}  ## Vector2i -> luzes locais do chunk de prédio carregado
var _coords_dos_predios: Dictionary = {}  ## Vector2i -> true (todos os prédios, com margem)
var _chave_dos_predios: String = ""
var _geracoes: int = 0  ## chunks gerados pelo WorldGenerator (medição do cache)
var _reusos_do_cache: int = 0


## Camadas animadas do terreno.gdshader (F0a parte 3): cascata d'água; lava,
## tóxica e energia descem; magma e lodo fluem; folhas floridas balançam.
static func parametros_de_animacao() -> Dictionary:
	return {
		"animacao_ligada": 1.0,
		"camada_cascata": float(AtlasBlocos.indice("cascata")),
		"camadas_escorrem":
		Vector4(
			AtlasBlocos.indice("cascata_lava"),
			AtlasBlocos.indice("cascata_toxica"),
			AtlasBlocos.indice("cascata_energia"),
			-1.0
		),
		"camadas_fluem":
		Vector4(AtlasBlocos.indice("magma"), AtlasBlocos.indice("lodo_toxico"), -1.0, -1.0),
		"camada_folhas_floridas": float(AtlasBlocos.indice("folhas_floridas")),
	}


## Liga/desliga a animação nova do terreno (cascatas, magma, folhas floridas):
## interruptor para medir o custo (sonda muriloAnimacao). A cascata d'água fica.
func definir_animacao(ligada: bool) -> void:
	_material.set_shader_parameter("animacao_ligada", 1.0 if ligada else 0.0)


func _ready() -> void:
	add_to_group("chunk_manager")
	if GameState.seed_atual != 0:
		world_seed = GameState.seed_atual
	_worldgen = WorldGenerator.new(world_seed)
	_mesher = ChunkMesher.new()
	_material = ShaderMaterial.new()
	_material.shader = TerrenoShader
	_material.set_shader_parameter("texturas", AtlasBlocos.textura_array())
	_material.set_shader_parameter("camada_folhas", float(AtlasBlocos.indice("folhas")))
	var animacao := parametros_de_animacao()
	for nome: String in animacao:
		_material.set_shader_parameter(nome, animacao[nome])
	_material_decoracao = ShaderMaterial.new()
	_material_decoracao.shader = DecoracaoShader
	_material_decoracao.set_shader_parameter("texturas", AtlasBlocos.textura_array())
	_material_agua = ShaderMaterial.new()
	_material_agua.shader = AguaShader
	for cx in range(WORLD_CHUNKS_X):
		for cz in range(WORLD_CHUNKS_Z):
			_fila_geracao.append(Vector2i(cx, cz))


func _process(_delta: float) -> void:
	if not _fila_ordenada:
		_ordenar_fila_de_geracao()
	else:
		_atualizar_jornada(_chunk_central())
	var inicio := Time.get_ticks_usec()
	var orcamento := orcamento_jogando_usec if area_pronta else orcamento_carregando_usec
	var houve_trabalho := false

	## Edições do jogador primeiro: minerar não pode esperar o resto do mundo.
	## Pelo menos um remesh por quadro (o chunk do bloco editado entra antes dos
	## vizinhos), o resto obedece ao orçamento: um bloco de quina marca 3 chunks
	## (~33 ms cada na Web) e remontar os 3 no mesmo quadro engasgava ao minerar.
	while not _fila_sujos.is_empty():
		_remesh_chunk(_fila_sujos.pop_front())
		houve_trabalho = true
		if Time.get_ticks_usec() - inicio >= orcamento:
			break

	## Gerar e montar a malha são unidades separadas de trabalho: com o
	## orçamento curto de jogo, um frame paga só uma delas (sem engasgo na Web).
	## Se o remesh de edição já gastou o orçamento, o resto espera o próximo quadro.
	var orcamento_gasto := houve_trabalho and Time.get_ticks_usec() - inicio >= orcamento
	while not orcamento_gasto and (not _fila_malha.is_empty() or not _fila_geracao.is_empty()):
		if not _fila_malha.is_empty():
			_remesh_chunk(_fila_malha.pop_front())
			_verificar_area_inicial()
		else:
			var coord: Vector2i = _fila_geracao.pop_front()
			_gerar_um_chunk(coord)
			_fila_malha.append(coord)
			_reacender_vizinhos(coord)
		houve_trabalho = true
		if Time.get_ticks_usec() - inicio >= orcamento:
			break

	_verificar_area_inicial()
	if not _mundo_gerado_emitido and not tem_chunks_pendentes() and houve_trabalho:
		## Uma vez só: edições depois do carregamento também esvaziam a fila e
		## não podem reemitir "mundo pronto" (ADR-026).
		_mundo_gerado_emitido = true
		mundo_gerado.emit()


func _ordenar_fila_de_geracao() -> void:
	## Feito no primeiro _process, não no _ready: o _ready do ChunkManager roda
	## antes do Player existir (e em testes pode nem haver Player).
	_fila_ordenada = true
	_centro_area = _chunk_central()
	var centro := _centro_area
	_atualizar_jornada(centro)
	if raio_chunks >= 0:
		var dentro_do_raio: Array[Vector2i] = []
		for coord: Vector2i in _fila_geracao:
			var distancia := (coord - centro).abs()
			if maxi(distancia.x, distancia.y) <= raio_chunks:
				dentro_do_raio.append(coord)
		_fila_geracao = dentro_do_raio
	_fila_geracao.sort_custom(
		func(a: Vector2i, b: Vector2i) -> bool:
			return (a - centro).length_squared() < (b - centro).length_squared()
	)


func _chunk_central() -> Vector2i:
	## Sem jogador nem save, o centro é o do vale (o vilarejo), não o do mapa.
	var pos := Vector3(WorldGenerator.CENTRO_MUNDO.x, 0.0, WorldGenerator.CENTRO_MUNDO.y)
	var jogador := get_tree().get_first_node_in_group("player") as Node3D
	if jogador != null:
		pos = jogador.global_position
	elif GameState.veio_de_continuar:
		pos = GameState.posicao_salva
	return Vector2i(
		clampi(floori(pos.x) >> _DESLOCAMENTO_CHUNK, 0, WORLD_CHUNKS_X - 1),
		clampi(floori(pos.z) >> _DESLOCAMENTO_CHUNK, chunk_z_minimo(), WORLD_CHUNKS_Z - 1)
	)


## Tipo do ginásio (fora do vale) cuja zona de carregamento contém `pos`; "" se
## nenhum. O Normal fica de fora: o vale já está inteiro carregado.
static func ginasio_ativo(pos: Vector3) -> String:
	if pos.z >= 0.0:
		return ""
	var ponto := Vector2i(floori(pos.x), floori(pos.z))
	for tipo: String in PlantaGinasio.FISICOS:
		if tipo == "normal":
			continue
		var area := PlantaGinasio.area_com_margem(tipo).grow(FAIXA_ATIVACAO_GINASIO)
		if area.has_point(ponto):
			return tipo
	return ""


## Chunks que o prédio precisa inteiros: a pegada com rampa mais a margem, só
## ao norte de z 0 e dentro da largura do mundo.
static func chunks_do_ginasio(tipo: String) -> Array[Vector2i]:
	var area := PlantaGinasio.area_com_margem(tipo)
	var m := MARGEM_GINASIO_CHUNKS
	var cx0 := maxi(0, floori(area.position.x / 16.0) - m)
	var cx1 := mini(WORLD_CHUNKS_X - 1, floori((area.end.x - 1) / 16.0) + m)
	var cz0 := maxi(chunk_z_minimo(), floori(area.position.y / 16.0) - m)
	var cz1 := mini(-1, floori((area.end.y - 1) / 16.0) + m)
	var lista: Array[Vector2i] = []
	for cx in range(cx0, cx1 + 1):
		for cz in range(cz0, cz1 + 1):
			lista.append(Vector2i(cx, cz))
	return lista


## Primeira linha de chunks do mundo (a do muro do fim da jornada).
static func chunk_z_minimo() -> int:
	return floori(Zonas.z_minimo() / float(ChunkData.SIZE_H))


## Jornada (ADR-061): põe na fila (na frente, do mais perto ao mais longe) os
## chunks ao norte de z 0 a até RAIO_JORNADA do centro e tira da memória os
## que ficaram longe. Só refaz a conta quando o chunk do jogador muda.
func _atualizar_jornada(centro: Vector2i) -> void:
	if centro == _centro_jornada:
		return
	_centro_jornada = centro
	if raio_chunks >= 0:
		return  ## cenário do menu: só o quadrado em volta do vale
	## F-019: dentro da zona de um prédio fora do vale, os chunks dele são fixos.
	_ginasio_ativo = ginasio_ativo(Vector3(centro.x * 16 + 8, 0.0, centro.y * 16 + 8))
	var fixos: Dictionary = {}
	if _ginasio_ativo != "":
		for coord: Vector2i in chunks_do_ginasio(_ginasio_ativo):
			fixos[coord] = true
	var novos: Array[Vector2i] = []
	for cz in range(centro.y - RAIO_JORNADA, mini(centro.y + RAIO_JORNADA + 1, 0)):
		for cx in range(WORLD_CHUNKS_X):
			var coord := Vector2i(cx, cz)
			if absi(cx - centro.x) > RAIO_JORNADA or not _dentro_do_mundo(coord):
				continue
			if not _chunks.has(coord) and not _fila_geracao.has(coord):
				novos.append(coord)
	for coord: Vector2i in fixos:
		if _dentro_do_mundo(coord) and not _chunks.has(coord) and not _fila_geracao.has(coord):
			if not novos.has(coord):
				novos.append(coord)
	novos.sort_custom(
		func(a: Vector2i, b: Vector2i) -> bool:
			return (a - centro).length_squared() > (b - centro).length_squared()
	)
	for coord: Vector2i in novos:
		_fila_geracao.push_front(coord)
	var longe: Dictionary = {}
	for coord: Vector2i in _chunks:
		var d := coord - centro
		if (
			coord.y < 0
			and maxi(absi(d.x), absi(d.y)) > RAIO_JORNADA + FOLGA_JORNADA
			and not fixos.has(coord)
		):
			longe[coord] = true
	if not longe.is_empty():
		_descarregar(longe)
	## Pedido que ficou longe antes de ser gerado sai da fila.
	var fila: Array[Vector2i] = []
	for coord: Vector2i in _fila_geracao:
		var d := coord - centro
		if (
			coord.y >= 0
			or maxi(absi(d.x), absi(d.y)) <= RAIO_JORNADA + FOLGA_JORNADA
			or fixos.has(coord)
		):
			fila.append(coord)
	_fila_geracao = fila


func _descarregar(coords: Dictionary) -> void:
	for coord: Vector2i in coords:
		_guardar_no_cache(coord)
		if _chunk_nodes.has(coord):
			(_chunk_nodes[coord] as Node3D).queue_free()
			_chunk_nodes.erase(coord)
		_chunks.erase(coord)
		_chunks_com_malha.erase(coord)
		_fila_malha.erase(coord)
		_fila_sujos.erase(coord)
		_delta_pendente.erase(coord)
	## As edições do jogador nesses chunks voltam quando forem gerados de novo.
	for pos: Vector3i in _edicoes:
		var coord := _coord_do_chunk(pos)
		if coords.has(coord):
			if not _delta_pendente.has(coord):
				_delta_pendente[coord] = []
			(_delta_pendente[coord] as Array).append(
				Vector4i(pos.x & _MASCARA_LOCAL, pos.y, pos.z & _MASCARA_LOCAL, _edicoes[pos])
			)


func _verificar_area_inicial() -> void:
	if area_pronta or not _fila_ordenada:
		return
	for dx in range(-RAIO_AREA_INICIAL, RAIO_AREA_INICIAL + 1):
		for dz in range(-RAIO_AREA_INICIAL, RAIO_AREA_INICIAL + 1):
			var coord := _centro_area + Vector2i(dx, dz)
			if _dentro_do_mundo(coord) and not _chunks_com_malha.has(coord):
				return
	area_pronta = true
	area_inicial_pronta.emit()


func _gerar_um_chunk(coord: Vector2i) -> void:
	var chunk: ChunkData
	var candidatos_luz: Array[Vector3i] = []
	if _cache_ginasio.has(coord):
		## F-019: voltou à zona de um prédio; o chunk guardado já tem as edições.
		var guardado: Dictionary = _cache_ginasio[coord]
		_cache_ginasio.erase(coord)
		_ordem_cache.erase(coord)
		chunk = guardado["chunk"]
		candidatos_luz = (guardado["luzes"] as Array).duplicate()
		_chunks[coord] = chunk
		_reusos_do_cache += 1
	else:
		chunk = _worldgen.gerar_chunk(coord.x, coord.y)
		_chunks[coord] = chunk
		candidatos_luz = _worldgen.luzes_locais_da_ultima_chunk().duplicate()
		_geracoes += 1
	if coord.y < 0 and _e_de_predio(coord):
		_luzes_dos_predios[coord] = candidatos_luz.duplicate()
	if _delta_pendente.has(coord):
		for edicao: Vector4i in _delta_pendente[coord]:
			chunk.set_block(edicao.x, edicao.y, edicao.z, edicao.w)
			candidatos_luz.append(Vector3i(edicao.x, edicao.y, edicao.z))
		_delta_pendente.erase(coord)
	## _process só roda depois de todos os _ready() da árvore inicial, então o
	## TorchLightManager já está escutando (mesma classe de bug do CreatureSpawner
	## na F7, ADR-020).
	for local: Vector3i in candidatos_luz:
		var id := chunk.get_block(local.x, local.y, local.z)
		var def := BlockRegistry.get_block(id)
		if def != null and def.emite_luz:
			EventBus.light_block_loaded.emit(_local_para_mundo(coord, local), id)


## O chunk pertence à zona de algum prédio de ginásio fora do vale? (Conjunto
## refeito quando muda a semente da ordem das zonas ou a geometria.)
func _e_de_predio(coord: Vector2i) -> bool:
	var chave := "%d/%d" % [Zonas.semente(), Zonas.geometria()]
	if chave != _chave_dos_predios:
		_chave_dos_predios = chave
		_coords_dos_predios.clear()
		for tipo: String in PlantaGinasio.FISICOS:
			if tipo == "normal":
				continue
			for c: Vector2i in chunks_do_ginasio(tipo):
				_coords_dos_predios[c] = true
	return _coords_dos_predios.has(coord)


func _guardar_no_cache(coord: Vector2i) -> void:
	if not _chunks.has(coord) or coord.y >= 0 or not _e_de_predio(coord):
		return
	_cache_ginasio[coord] = {"chunk": _chunks[coord], "luzes": _luzes_dos_predios.get(coord, [])}
	_luzes_dos_predios.erase(coord)
	_ordem_cache.erase(coord)
	_ordem_cache.append(coord)
	while _ordem_cache.size() > CACHE_GINASIO_MAX:
		_cache_ginasio.erase(_ordem_cache.pop_front())


## Bloco de prédio de ginásio na Aventura: não se quebra nem se constrói ali.
func bloco_protegido(world_pos: Vector3i) -> bool:
	if _worldgen == null or ModoCriativo.ativo():
		return false
	if _nivel_ginasio < 0:
		_nivel_ginasio = _worldgen.nivel_do_vilarejo()
	return PlantaGinasio.protegido(world_pos, _nivel_ginasio) or Zonas.protegido(world_pos)


func chunk_carregado(world_pos: Vector3i) -> bool:
	return _chunks.has(_coord_do_chunk(world_pos))


func get_block(world_pos: Vector3i) -> int:
	if world_pos.y < 0 or world_pos.y >= ChunkData.SIZE_V:
		return BlockRegistry.AR_ID
	var chunk: ChunkData = _chunks.get(_coord_do_chunk(world_pos))
	if chunk == null:
		return BlockRegistry.AR_ID
	return chunk.get_block(world_pos.x & _MASCARA_LOCAL, world_pos.y, world_pos.z & _MASCARA_LOCAL)


func set_block(world_pos: Vector3i, id: int) -> void:
	## Edição feita pelo jogador durante o jogo: emite os eventos de jogo (drop,
	## som, partícula, missão). Save carregado usa aplicar_delta, que não emite.
	if world_pos.y < 0 or world_pos.y >= ChunkData.SIZE_V:
		return
	var coord := _coord_do_chunk(world_pos)
	if not _chunks.has(coord):
		return
	var chunk: ChunkData = _chunks[coord]
	var local := Vector3i(world_pos.x & _MASCARA_LOCAL, world_pos.y, world_pos.z & _MASCARA_LOCAL)
	var id_anterior := chunk.get_block(local.x, local.y, local.z)
	chunk.set_block(local.x, local.y, local.z, id)
	_edicoes[world_pos] = id
	_atualizar_planta(world_pos, id)
	if id == BlockRegistry.AR_ID:
		EventBus.block_broken.emit(world_pos, id_anterior)
	else:
		EventBus.block_placed.emit(world_pos, id)
	_marcar_sujo_com_vizinhos(coord, local)


func trocar_estado_do_bloco(world_pos: Vector3i, id: int) -> void:
	## Troca o id de um bloco que já existe (porta abrindo e fechando, 8C) sem
	## drop, som nem missão: não é quebrar nem construir. Entra no save.
	if world_pos.y < 0 or world_pos.y >= ChunkData.SIZE_V:
		return
	var coord := _coord_do_chunk(world_pos)
	if not _chunks.has(coord):
		return
	var local := Vector3i(world_pos.x & _MASCARA_LOCAL, world_pos.y, world_pos.z & _MASCARA_LOCAL)
	(_chunks[coord] as ChunkData).set_block(local.x, local.y, local.z, id)
	_edicoes[world_pos] = id
	_marcar_sujo_com_vizinhos(coord, local)


func exportar_delta() -> Dictionary:
	## Chaves viram String pra caber em JSON (ADR-006).
	var resultado: Dictionary = {}
	for pos: Vector3i in _edicoes:
		resultado["%d,%d,%d" % [pos.x, pos.y, pos.z]] = _edicoes[pos]
	return resultado


func aplicar_delta(delta: Dictionary) -> void:
	## Save carregado: a edição vai direto pros dados do chunk, sem EventBus.
	## Reaplicar um bloco minerado não é o jogador minerando de novo; antes isso
	## dropava o item outra vez e avançava missão de construir a cada Continuar
	## (achado real, ADR-026). Chunk ainda não gerado guarda a edição até gerar.
	## _edicoes é preenchido já aqui, então salvar antes do mundo terminar de
	## carregar não perde nada.
	## Prédio de ginásio na Aventura (ADR-044): edições antigas dentro dele
	## (paredes quebradas antes da proteção) não voltam; portões e baús são
	## repostos pelo GinasioFisico conforme o progresso.
	for chave: String in delta:
		var partes: PackedStringArray = chave.split(",")
		var pos := Vector3i(int(partes[0]), int(partes[1]), int(partes[2]))
		if pos.y < 0 or pos.y >= ChunkData.SIZE_V:
			continue
		if bloco_protegido(pos):
			continue
		var id: int = int(delta[chave])
		_edicoes[pos] = id
		_atualizar_planta(pos, id)
		var coord := _coord_do_chunk(pos)
		var edicao := Vector4i(pos.x & _MASCARA_LOCAL, pos.y, pos.z & _MASCARA_LOCAL, id)
		if _chunks.has(coord):
			(_chunks[coord] as ChunkData).set_block(edicao.x, edicao.y, edicao.z, id)
			_marcar_sujo_com_vizinhos(coord, Vector3i(edicao.x, edicao.y, edicao.z))
			var def := BlockRegistry.get_block(id)
			if def != null and def.emite_luz:
				EventBus.light_block_loaded.emit(pos, id)
		else:
			if not _delta_pendente.has(coord):
				_delta_pendente[coord] = []
			(_delta_pendente[coord] as Array).append(edicao)


func _atualizar_planta(pos: Vector3i, id: int) -> void:
	var def := BlockRegistry.get_block(id)
	if def != null and def.cresce_para != 0:
		_plantas[pos] = true
	else:
		_plantas.erase(pos)


func plantas_perto(chunk_central: Vector2i, raio_chunks: int) -> Array[Vector3i]:
	## Blocos que crescem (muda, trigo) nos chunks a até raio_chunks do central,
	## em ordem estável (Crescimento depende disso pra ser determinístico).
	var achadas: Array[Vector3i] = []
	for pos: Vector3i in _plantas:
		var coord := _coord_do_chunk(pos)
		if maxi(absi(coord.x - chunk_central.x), absi(coord.y - chunk_central.y)) <= raio_chunks:
			achadas.append(pos)
	achadas.sort_custom(
		func(a: Vector3i, b: Vector3i) -> bool:
			if a.x != b.x:
				return a.x < b.x
			if a.y != b.y:
				return a.y < b.y
			return a.z < b.z
	)
	return achadas


func trocar_bloco_sem_evento(pos: Vector3i, id: int) -> void:
	## Troca feita pelo mundo (planta que cresce), não pelo jogador: entra no
	## save como edição mas não solta drop, som nem avança missão.
	aplicar_delta({"%d,%d,%d" % [pos.x, pos.y, pos.z]: id})


func plantar_arvore(pos: Vector3i) -> bool:
	## Reproduz _plantar_arvore do WorldGenerator em blocos editados (entram no
	## save), com a base do tronco em pos (onde estava a muda). false se algo
	## sólido atrapalha o tronco: a muda fica e tenta de novo depois.
	var topo: int = pos.y + 3
	if topo + 2 >= ChunkData.SIZE_V:
		return false
	var id_tronco: int = 4
	if WorldGenerator.bioma_em(pos.x, pos.z) == "floresta_cubica":
		id_tronco = 13
	var delta: Dictionary = {}
	for i in range(4):
		var celula := Vector3i(pos.x, pos.y + i, pos.z)
		if i > 0 and not _celula_livre_pra_arvore(celula):
			return false
		delta["%d,%d,%d" % [celula.x, celula.y, celula.z]] = id_tronco
	var folhas: Array[Vector3i] = [Vector3i(pos.x, topo + 2, pos.z)]
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(0, 2):
				if dx == 0 and dz == 0 and dy == 0:
					continue
				folhas.append(Vector3i(pos.x + dx, topo + dy, pos.z + dz))
	for celula: Vector3i in folhas:
		if _celula_livre_pra_arvore(celula):
			delta["%d,%d,%d" % [celula.x, celula.y, celula.z]] = 5
	aplicar_delta(delta)
	return true


func _celula_livre_pra_arvore(celula: Vector3i) -> bool:
	var id := get_block(celula)
	return id == BlockRegistry.AR_ID or BlockRegistry.e_cruz(id)


## O jogador mudou de lugar de uma vez (resgate do ginásio, ADR-055): no próximo
## quadro, o que falta gerar volta a sair de perto dele.
func reordenar_fila() -> void:
	_fila_ordenada = false


func tem_chunks_pendentes() -> bool:
	return not _fila_geracao.is_empty() or not _fila_malha.is_empty() or not _fila_sujos.is_empty()


func fila_pendente_tamanho() -> int:
	return _fila_sujos.size()


func definir_cor_do_ceu(cor: Color) -> void:
	## A água reflete o céu do momento (scenes/main.gd chama a cada quadro).
	_material_agua.set_shader_parameter("cor_ceu", cor)


func altura_da_superficie(x: int, z: int) -> int:
	## y do bloco sólido mais alto na coluna, ou -1 se não houver (fora do mundo
	## ou chunk não gerado). Único lugar desse cálculo (antes duplicado em 3).
	for y in range(ChunkData.SIZE_V - 1, -1, -1):
		if BlockRegistry.e_solido(get_block(Vector3i(x, y, z))):
			return y
	return -1


func chunk_pronto_em(pos: Vector3) -> bool:
	## true quando o chunk dessa posição já tem malha e colisão. Fora do mundo
	## nunca vai existir chunk, então não bloqueia (senão o jogador congelaria na borda).
	var coord := Vector2i(
		floori(pos.x) >> _DESLOCAMENTO_CHUNK, floori(pos.z) >> _DESLOCAMENTO_CHUNK
	)
	if not _dentro_do_mundo(coord):
		return true
	return _chunks_com_malha.has(coord)


func _dentro_do_mundo(coord: Vector2i) -> bool:
	return (
		coord.x >= 0
		and coord.y >= chunk_z_minimo()
		and coord.x < WORLD_CHUNKS_X
		and coord.y < WORLD_CHUNKS_Z
	)


func _coord_do_chunk(world_pos: Vector3i) -> Vector2i:
	return Vector2i(world_pos.x >> _DESLOCAMENTO_CHUNK, world_pos.z >> _DESLOCAMENTO_CHUNK)


func _local_para_mundo(coord: Vector2i, local: Vector3i) -> Vector3i:
	return Vector3i(
		coord.x * ChunkData.SIZE_H + local.x, local.y, coord.y * ChunkData.SIZE_H + local.z
	)


func _marcar_sujo_com_vizinhos(coord: Vector2i, local: Vector3i) -> void:
	_marcar_sujo(coord, true)
	if local.x == 0:
		_marcar_sujo(coord + Vector2i(-1, 0))
	if local.x == ChunkData.SIZE_H - 1:
		_marcar_sujo(coord + Vector2i(1, 0))
	if local.z == 0:
		_marcar_sujo(coord + Vector2i(0, -1))
	if local.z == ChunkData.SIZE_H - 1:
		_marcar_sujo(coord + Vector2i(0, 1))


func _marcar_sujo(coord: Vector2i, na_frente: bool = false) -> void:
	if not _chunks.has(coord):
		return
	if na_frente:
		_fila_sujos.erase(coord)  # já estava como vizinho: a edição passa na frente
		_fila_sujos.push_front(coord)
	elif not _fila_sujos.has(coord):
		_fila_sujos.append(coord)


func _remesh_chunk(coord: Vector2i) -> void:
	var chunk: ChunkData = _chunks[coord]
	var vizinho_solido := func(lx: int, ly: int, lz: int) -> bool:
		var wx: int = coord.x * ChunkData.SIZE_H + lx
		var wz: int = coord.y * ChunkData.SIZE_H + lz
		return BlockRegistry.e_oclusor(get_block(Vector3i(wx, ly, wz)))
	var malha := _mesher.construir_malha(chunk, vizinho_solido, _luzes_perto(coord))
	var detalhes := _mesher.construir_detalhes(
		chunk, coord.x * 7919 + coord.y * 104729 + world_seed
	)
	_atualizar_no_chunk(coord, malha, detalhes)
	if not _chunks_com_malha.has(coord):
		_chunks_com_malha[coord] = true
		chunk_pronto.emit(coord)
	chunk_remontado.emit(coord)


## Lanternas e tochas do chunk e dos vizinhos, em coordenadas locais do chunk
## (ADR-046): o mesher acende as faces em volta. find() é nativo, então varrer
## os 9 chunks custa pouco mesmo sem lanterna nenhuma.
func _luzes_perto(coord: Vector2i) -> Array[Vector3i]:
	var luzes: Array[Vector3i] = []
	var h := ChunkData.SIZE_H
	var r := ChunkMesher.RAIO_LUZ
	for dcx in range(-1, 2):
		for dcz in range(-1, 2):
			var vizinho := coord + Vector2i(dcx, dcz)
			if not _chunks.has(vizinho):
				continue
			var dados: PackedByteArray = (_chunks[vizinho] as ChunkData).dados()
			for id: int in IDS_LUZ:
				var i := dados.find(id)
				while i != -1:
					var x := i % h + dcx * h
					var z := (i / h) % h + dcz * h
					if x >= -r and x < h + r and z >= -r and z < h + r:
						luzes.append(Vector3i(x, i / (h * h), z))
					i = dados.find(id, i + 1)
	return luzes


## Chunk novo com lanterna ou tocha: os vizinhos que já têm malha foram montados
## sem essa luz e voltam para a fila (senão a luz para na borda do chunk).
func _reacender_vizinhos(coord: Vector2i) -> void:
	var dados: PackedByteArray = (_chunks[coord] as ChunkData).dados()
	var tem_luz := false
	for id: int in IDS_LUZ:
		tem_luz = tem_luz or dados.find(id) != -1
	if not tem_luz:
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var vizinho := coord + Vector2i(dx, dz)
			if vizinho != coord and _chunks_com_malha.has(vizinho):
				if not _fila_malha.has(vizinho):
					_fila_malha.append(vizinho)


func definir_noite(intensidade: float) -> void:
	_material.set_shader_parameter("luz_noturna", intensidade)


func _atualizar_no_chunk(coord: Vector2i, malha: ArrayMesh, detalhes: Dictionary = {}) -> void:
	if _chunk_nodes.has(coord):
		var antigo: Node3D = _chunk_nodes[coord]
		antigo.queue_free()
		_chunk_nodes.erase(coord)
	if malha == null:
		return
	var no := StaticBody3D.new()
	no.position = Vector3(coord.x * ChunkData.SIZE_H, 0, coord.y * ChunkData.SIZE_H)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = malha
	mesh_instance.material_override = _material
	no.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	collision.shape = malha.create_trimesh_shape()
	no.add_child(collision)
	## Água e decoração ficam fora da colisão: a mira e o jogador atravessam.
	for chave: String in ["decoracao", "agua"]:
		var extra: ArrayMesh = detalhes.get(chave, null)
		if extra == null:
			continue
		var instancia := MeshInstance3D.new()
		instancia.mesh = extra
		instancia.material_override = _material_agua if chave == "agua" else _material_decoracao
		instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.add_child(instancia)
	add_child(no)
	_chunk_nodes[coord] = no
