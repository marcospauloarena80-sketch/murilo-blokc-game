class_name WorldGenerator
extends RefCounted
## Geração procedural determinística por seed (ADR-005, docs/02-ARQUITETURA.md §4.2).
## Puro: mesma seed + mesmas coordenadas de chunk sempre produzem o mesmo ChunkData,
## chamado em qualquer ordem, sem estado compartilhado entre chunks.

const ALTURA_BASE: int = 30
const ALTURA_AMPLITUDE: float = 8.0
## Acima disto nunca há terreno natural (piso até 38, árvores e minhocas bem
## abaixo): aplainar e rampas só limpam até aqui, mesmo com o chunk de 80.
const TOPO_NATURAL: int = 64
const CHANCE_ARVORE: float = 0.04
const MARGEM_ARVORE: int = 2
const CHANCE_FERRITE: float = 0.018
const CHANCE_CARVAO: float = 0.035
const CHANCE_CRISTAL_DOURADO: float = 0.003  ## raro — tier de ferramenta final (F10, ADR-023)
const SEMENTE_MINERIO: int = 7919  ## offset pra descorrelacionar do hash de árvores

## Anéis de bioma por distância do centro do mundo (F11, ADR-024) — decidido
## por chunk inteiro (centro do chunk), sem blending, sem noise novo.
const CENTRO_MUNDO: Vector2 = Vector2(64.0, 64.0)
const RAIO_CAMPOS_DOURADOS: float = 25.0
const RAIO_FLORESTA_CUBICA: float = 40.0
const RAIO_COLINAS_DE_PEDRA: float = 52.0
const RAIO_DESERTO_DE_AMBAR: float = 65.0
## Clareira sem árvores em volta do spawn e do vilarejo: o jogador nasce no
## chão (não em cima de uma copa) e vê os NPCs logo de cara (ADR-027).
const RAIO_CLAREIRA_SPAWN: float = 7.0
const CHANCE_AMBAR: float = 0.05  ## nódulo raro na areia do Deserto de Âmbar (F11)
## Lagos (Ciclo 4, ADR-027): todo vale abaixo do nível da água enche, com
## fundo e margem de areia. Nos Picos Gelados o lago é gelo sólido até o nível
## da água; no Deserto de Âmbar os vales ficam secos.
const NIVEL_AGUA: int = 27
## Sem lago perto do vilarejo: os NPCs são aterrados no bloco sólido mais alto
## e em ~22% das sementes algum deles (até a Lina) ficava no fundo de um lago.
const RAIO_VILAREJO_SECO: float = 19.0

## Cavernas decoradas (F11, ADR-024): bolsão pequeno e determinístico, não
## geração 3D completa — resolve o hedge do ADR-020 sem risco de perf novo.
const SEMENTE_CAVERNA: int = 104729
const CHANCE_CAVERNA_POR_CHUNK: float = 0.35
const MARGEM_CAVERNA: int = 3
const RAIO_CAVERNA: int = 2
const Y_MIN_CAVERNA: int = 10
const Y_MAX_CAVERNA: int = 16

## Túneis (Ciclo 8, 8E): "minhocas" são caminhos aleatórios determinísticos que
## cavam ar contínuo no subsolo, sempre dentro do próprio chunk.
const SEMENTE_MINHOCA: int = 130363
const CHANCE_MINHOCAS_POR_CHUNK: float = 0.2
const MINHOCAS_POR_CHUNK: int = 2
const PASSOS_MINHOCA: int = 24
const RAIO_MINHOCA: float = 1.5
const Y_MIN_MINHOCA: int = 8
const Y_MAX_MINHOCA: int = 24
const MARGEM_MINHOCA: int = 2  ## o centro da minhoca fica a esta distância da borda do chunk
const FOLGA_SUPERFICIE_MINHOCA: int = 3  ## o túnel nunca chega perto do topo do terreno

## Jornada (ADR-061): perto de cada muro o relevo da zona volta ao normal
## (fator 1), para o caminho do portão não sair num paredão.
const FAIXA_RELEVO: float = 24.0
## Altura mínima do terreno ao norte (zonas de relevo forte): acima do teto
## das cavernas decoradas e das minhocas.
const ALTURA_MINIMA_JORNADA: int = 20
## Rampa de terreno dos dois lados do caminho de cada portão da jornada.
const RAMPA_PORTAO: int = 6
const SEMENTE_TEMA: int = 50411

static var _colunas_vilarejo: Dictionary = {}  ## colunas x,z das casas e moradores

var _seed: int
var _ruido: FastNoiseLite
var _luzes_locais_ultima_chunk: Array[Vector3i] = []  ## posições locais (lx,y,lz) de tochas geradas
var _fator_por_z: Dictionary = {}  ## z -> fator de relevo (só z < 0)
var _amostra_por_z: Dictionary = {}  ## z -> z de amostragem do terreno (Proposta A, F-016)


func _init(mundo_seed: int) -> void:
	_seed = mundo_seed
	_ruido = FastNoiseLite.new()
	_ruido.seed = mundo_seed
	_ruido.frequency = 0.02


## Linha z em que o terreno é amostrado (ruído, sorteios): na faixa preservada
## de cada zona é a do mundo antigo, então o terreno sai idêntico bloco a bloco
## depois do deslocamento (Proposta A, F-016). Em cache por linha.
func _amostra(world_z: int) -> int:
	if _amostra_por_z.has(world_z):
		return _amostra_por_z[world_z]
	var z := Zonas.z_amostra(world_z)
	_amostra_por_z[world_z] = z
	return z


## Linha de chunk usada nos sorteios por chunk (cavernas, minhocas, estruturas):
## o deslocamento é múltiplo do chunk, então a conta é exata.
func _cz_amostra(cz: int) -> int:
	return _amostra(cz * ChunkData.SIZE_H) / ChunkData.SIZE_H


func _altura_em(world_x: int, world_z: int) -> int:
	var zs := _amostra(world_z)
	var n := _ruido.get_noise_2d(float(world_x), float(zs))
	if zs >= 0:
		return ALTURA_BASE + int(round(n * ALTURA_AMPLITUDE))
	var altura := ALTURA_BASE + int(round(n * ALTURA_AMPLITUDE * _fator_relevo(world_z)))
	return maxi(altura, ALTURA_MINIMA_JORNADA)


## Relevo da zona da jornada na linha z (1 = o de sempre), suavizado para 1
## perto dos muros. Só depende de z: guardado por linha.
func _fator_relevo(z: int) -> float:
	if _fator_por_z.has(z):
		return _fator_por_z[z]
	var fator := 1.0
	var zona := Zonas.zona_de(0.0, float(z))
	if zona >= 3:
		var alvo := float(Zonas.tema(Zonas.tipo_da_zona(zona)).get("relevo", 1.0))
		var sul := Zonas.z_da_divisa(zona - 1)
		var norte := Zonas.z_da_divisa(zona)
		## Costura (Proposta A): o terreno preservado fadeia como antes até o
		## muro ANTIGO, que agora é a costura; a faixa nova fadeia dos dois
		## lados, da costura e do muro novo.
		var costura := Zonas.z_costura(zona)
		var d := float(mini(sul - z, z - costura))
		if z < costura:
			d = float(mini(z - norte, costura - z))
		fator = lerpf(1.0, alvo, smoothstep(0.0, FAIXA_RELEVO, d))
	_fator_por_z[z] = fator
	return fator


func _bloco_de_subsolo(world_x: int, y: int, world_z: int) -> int:
	## Minérios em clusters determinísticos dentro da pedra (sem cavernas
	## de verdade — "strip mining" cavando reto pra baixo já funciona; F6).
	var h := _hash01(_seed + SEMENTE_MINERIO, world_x, world_z * 10007 + y)
	if h < CHANCE_FERRITE:
		return 11  # ferrite
	if h < CHANCE_FERRITE + CHANCE_CARVAO:
		return 10  # carvao
	if h < CHANCE_FERRITE + CHANCE_CARVAO + CHANCE_CRISTAL_DOURADO:
		return 12  # cristal dourado
	return 3  # pedra


static func bioma_em(world_x: int, world_z: int) -> String:
	## Jornada (ADR-061): ao norte das Colinas cada zona tem o bioma do tema;
	## a parte norte da zona 2 (z < 0) continua Colinas de Pedra.
	if world_z < 0:
		var tema := Zonas.tema_em(world_x, world_z)
		return String(tema.get("bioma", "colinas_de_pedra"))
	var cx := int(floor(float(world_x) / ChunkData.SIZE_H))
	var cz := int(floor(float(world_z) / ChunkData.SIZE_H))
	var centro_chunk := Vector2(
		cx * ChunkData.SIZE_H + ChunkData.SIZE_H / 2.0,
		cz * ChunkData.SIZE_H + ChunkData.SIZE_H / 2.0
	)
	var dist := centro_chunk.distance_to(CENTRO_MUNDO)
	if dist < RAIO_CAMPOS_DOURADOS:
		return "campos_dourados"
	if dist < RAIO_FLORESTA_CUBICA:
		return "floresta_cubica"
	if dist < RAIO_COLINAS_DE_PEDRA:
		return "colinas_de_pedra"
	if dist < RAIO_DESERTO_DE_AMBAR:
		return "deserto_de_ambar"
	return "picos_gelados"


func _talvez_cavar_caverna(chunk: ChunkData, cx: int, cz: int) -> void:
	## Bolsão pequeno e raro, sempre bem abaixo da superfície (Y_MAX_CAVERNA
	## está bem abaixo da altura mínima do terreno) — nunca vaza pra fora.
	var cz_h := _cz_amostra(cz)
	var h_existe := _hash01(_seed + SEMENTE_CAVERNA, cx, cz_h)
	if h_existe >= CHANCE_CAVERNA_POR_CHUNK:
		return
	var largura_util := ChunkData.SIZE_H - 2 * MARGEM_CAVERNA
	var h_x := _hash01(_seed + SEMENTE_CAVERNA + 1, cx, cz_h)
	var h_z := _hash01(_seed + SEMENTE_CAVERNA + 2, cx, cz_h)
	var h_y := _hash01(_seed + SEMENTE_CAVERNA + 3, cx, cz_h)
	var lx_centro := MARGEM_CAVERNA + int(h_x * largura_util)
	var lz_centro := MARGEM_CAVERNA + int(h_z * largura_util)
	var y_centro := Y_MIN_CAVERNA + int(h_y * (Y_MAX_CAVERNA - Y_MIN_CAVERNA + 1))

	for dx in range(-RAIO_CAVERNA, RAIO_CAVERNA + 1):
		for dz in range(-RAIO_CAVERNA, RAIO_CAVERNA + 1):
			for dy in range(-RAIO_CAVERNA, RAIO_CAVERNA + 1):
				if dx * dx + dz * dz + dy * dy <= RAIO_CAVERNA * RAIO_CAVERNA:
					chunk.set_block(
						lx_centro + dx, y_centro + dy, lz_centro + dz, BlockRegistry.AR_ID
					)

	var lx_tocha := lx_centro + RAIO_CAVERNA
	chunk.set_block(lx_tocha, y_centro, lz_centro, 9)  # tocha decorativa (id 9)
	_luzes_locais_ultima_chunk.append(Vector3i(lx_tocha, y_centro, lz_centro))


func _talvez_cavar_minhocas(chunk: ChunkData, cx: int, cz: int) -> void:
	var cz_h := _cz_amostra(cz)
	if _hash01(_seed + SEMENTE_MINHOCA, cx, cz_h) >= CHANCE_MINHOCAS_POR_CHUNK:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = (
		((_seed * 73856093) ^ (cx * 19349663) ^ (cz_h * 83492791) ^ SEMENTE_MINHOCA) & 0x7fffffff
	)
	var limite_h := float(ChunkData.SIZE_H - 1 - MARGEM_MINHOCA)
	for _m in range(MINHOCAS_POR_CHUNK):
		var pos := Vector3(
			rng.randf_range(MARGEM_MINHOCA, limite_h),
			rng.randf_range(Y_MIN_MINHOCA + 2, Y_MAX_MINHOCA - 2),
			rng.randf_range(MARGEM_MINHOCA, limite_h)
		)
		var direcao := Vector3(
			rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.3), rng.randf_range(-1, 1)
		)
		direcao = direcao.normalized()
		for _passo in range(PASSOS_MINHOCA):
			_cavar_esfera(chunk, cx, cz, pos)
			## Vira um pouco a cada passo; ao chegar numa borda do chunk ou nos
			## limites de altura, reflete o componente para continuar dentro.
			direcao += Vector3(
				rng.randf_range(-0.5, 0.5), rng.randf_range(-0.25, 0.25), rng.randf_range(-0.5, 0.5)
			)
			direcao = direcao.normalized()
			var proxima := pos + direcao
			if proxima.x < MARGEM_MINHOCA or proxima.x > limite_h:
				direcao.x = -direcao.x
			if proxima.z < MARGEM_MINHOCA or proxima.z > limite_h:
				direcao.z = -direcao.z
			if proxima.y < Y_MIN_MINHOCA or proxima.y > Y_MAX_MINHOCA:
				direcao.y = -direcao.y
			pos += direcao


func _cavar_esfera(chunk: ChunkData, cx: int, cz: int, centro: Vector3) -> void:
	var r := int(ceil(RAIO_MINHOCA))
	var cxi := roundi(centro.x)
	var cyi := roundi(centro.y)
	var czi := roundi(centro.z)
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if float(dx * dx + dy * dy + dz * dz) > RAIO_MINHOCA * RAIO_MINHOCA:
					continue
				var lx := cxi + dx
				var lz := czi + dz
				var y := cyi + dy
				if lx < 0 or lx >= ChunkData.SIZE_H or lz < 0 or lz >= ChunkData.SIZE_H:
					continue
				if y < 1:
					continue
				var altura := _altura_em(cx * ChunkData.SIZE_H + lx, cz * ChunkData.SIZE_H + lz)
				if y > altura - FOLGA_SUPERFICIE_MINHOCA:
					continue
				var atual := chunk.get_block(lx, y, lz)
				if atual == 9 or atual == BlockRegistry.AGUA_ID:
					continue  # preserva a tocha da caverna decorada
				chunk.set_block(lx, y, lz, BlockRegistry.AR_ID)


static func _hash01(seed: int, x: int, z: int) -> float:
	var h: int = seed
	h = (h * 374761393 + x * 668265263) & 0x7fffffff
	h = (h ^ (h >> 13)) * 1274126177 & 0x7fffffff
	h = (h ^ (z * 2246822519)) & 0x7fffffff
	h = (h ^ (h >> 16)) & 0x7fffffff
	return float(h) / float(0x7fffffff)


func luzes_locais_da_ultima_chunk() -> Array[Vector3i]:
	return _luzes_locais_ultima_chunk


func gerar_chunk(cx: int, cz: int) -> ChunkData:
	## A ordem das zonas vem da semente deste gerador, não da partida aberta.
	var semente_anterior := Zonas.fixar_semente(_seed)
	var chunk := _gerar_chunk(cx, cz)
	Zonas.fixar_semente(semente_anterior)
	return chunk


func _gerar_chunk(cx: int, cz: int) -> ChunkData:
	var chunk := ChunkData.new()
	var alturas: Dictionary = {}
	_luzes_locais_ultima_chunk = []
	var bioma_id := bioma_em(
		cx * ChunkData.SIZE_H + ChunkData.SIZE_H / 2, cz * ChunkData.SIZE_H + ChunkData.SIZE_H / 2
	)
	## Zonas 3-18: chunk inteiro numa zona só (os muros caem em borda de chunk).
	var tema := Zonas.tema_em(
		cx * ChunkData.SIZE_H + ChunkData.SIZE_H / 2, cz * ChunkData.SIZE_H + ChunkData.SIZE_H / 2
	)
	if not tema.is_empty():
		return _gerar_chunk_da_jornada(chunk, cx, cz, tema)

	for lx in range(ChunkData.SIZE_H):
		for lz in range(ChunkData.SIZE_H):
			var world_x := cx * ChunkData.SIZE_H + lx
			var world_z := cz * ChunkData.SIZE_H + lz
			var altura := _altura_em(world_x, world_z)
			alturas[Vector2i(lx, lz)] = altura
			for y in range(0, altura - 2):
				chunk.set_block(lx, y, lz, _bloco_de_subsolo(world_x, y, _amostra(world_z)))
			_aplicar_superficie(chunk, lx, lz, altura, bioma_id, world_x, world_z)
			_encher_lago(chunk, lx, lz, altura, bioma_id, world_x, world_z)

	_talvez_cavar_caverna(chunk, cx, cz)
	_talvez_cavar_minhocas(chunk, cx, cz)

	var tem_arvore := bioma_id == "campos_dourados" or bioma_id == "floresta_cubica"
	if tem_arvore:
		for lx in range(MARGEM_ARVORE, ChunkData.SIZE_H - MARGEM_ARVORE):
			for lz in range(MARGEM_ARVORE, ChunkData.SIZE_H - MARGEM_ARVORE):
				var world_x := cx * ChunkData.SIZE_H + lx
				var world_z := cz * ChunkData.SIZE_H + lz
				if Vector2(world_x, world_z).distance_to(CENTRO_MUNDO) < RAIO_CLAREIRA_SPAWN:
					continue
				if alturas[Vector2i(lx, lz)] <= NIVEL_AGUA + 1:
					continue  # nada de árvore no lago nem na praia
				if _hash01(_seed, world_x, world_z) < CHANCE_ARVORE:
					_plantar_arvore(
						chunk, lx, alturas[Vector2i(lx, lz)], lz, bioma_id == "floresta_cubica"
					)

	_aplicar_vilarejo(chunk, cx, cz)
	_aplicar_ginasios(chunk, cx, cz)
	_aplicar_divisa(chunk, cx, cz)
	if cz * ChunkData.SIZE_H < Zonas.z_divisa():
		_aplicar_muros_da_jornada(chunk, cx, cz)
	_aplicar_portais(chunk, cx, cz)

	return chunk


func nivel_do_vilarejo() -> int:
	## Nível do chão do vilarejo: a altura do terreno no centro do mundo.
	return _altura_em(int(CENTRO_MUNDO.x), int(CENTRO_MUNDO.y))


func _aplicar_vilarejo(chunk: ChunkData, cx: int, cz: int) -> void:
	## Casas e arenas (Ciclo 8, 8D) entram depois de árvores e cavernas, recortadas
	## pelo chunk: o terreno do footprint é aplainado no nível do chão central (some
	## árvore, morro e água) e só então entram os blocos da estrutura.
	var nivel := nivel_do_vilarejo()
	var origem := Vector2i(cx * ChunkData.SIZE_H, cz * ChunkData.SIZE_H)
	for npc_id: String in Vilarejo.POSICOES_NPCS:
		for coluna: Vector2i in Vilarejo.colunas_do_footprint(npc_id):
			var local := coluna - origem
			if local.x < 0 or local.x >= ChunkData.SIZE_H:
				continue
			if local.y < 0 or local.y >= ChunkData.SIZE_H:
				continue
			_aplainar_coluna(chunk, local.x, local.y, _altura_em(coluna.x, coluna.y), nivel)
		var blocos: Array[Dictionary] = []
		var ancora := Vector2i.ZERO
		if Vilarejo.tem_casa(npc_id):
			blocos = Vilarejo.casa_para(npc_id)
			ancora = Vilarejo.canto_da_casa(npc_id)
		else:
			blocos = Vilarejo.arena_para(npc_id)
			ancora = Vilarejo.centro_da_arena(npc_id)
		for bloco: Dictionary in blocos:
			var rel: Vector3i = bloco["pos"]
			var lx := ancora.x + rel.x - origem.x
			var lz := ancora.y + rel.z - origem.y
			if lx < 0 or lx >= ChunkData.SIZE_H or lz < 0 or lz >= ChunkData.SIZE_H:
				continue
			chunk.set_block(lx, nivel + rel.y, lz, bloco["id"])
			if bloco["id"] == Vilarejo.TOCHA_ID:
				_luzes_locais_ultima_chunk.append(Vector3i(lx, nivel + rel.y, lz))


func _aplicar_ginasios(chunk: ChunkData, cx: int, cz: int) -> void:
	## Prédios de ginásio (ADR-043): mesmo esquema do vilarejo — aplaina o
	## retângulo da planta no nível do vilarejo e põe os blocos deste chunk.
	var nivel := nivel_do_vilarejo()
	var origem_chunk := Vector2i(cx * ChunkData.SIZE_H, cz * ChunkData.SIZE_H)
	var area_chunk := Rect2i(origem_chunk, Vector2i(ChunkData.SIZE_H, ChunkData.SIZE_H))
	for tipo: String in PlantaGinasio.FISICOS:
		## 18 prédios (ADR-061): só os que encostam neste chunk.
		if not PlantaGinasio.area_com_margem(tipo).intersects(area_chunk):
			continue
		var o := PlantaGinasio.origem(tipo)
		var t := PlantaGinasio.tamanho(tipo)
		## Rampa de terreno nos lados e no fundo (ADR-053): o prédio grande fica
		## longe do vilarejo, onde o chão natural pode estar até 16 blocos acima
		## ou abaixo do piso; a frente (praça) continua como antes. Prédio
		## espelhado da jornada (ADR-061): rampa nos quatro lados.
		var margem := int(PlantaGinasio.config(tipo).get("margem_terreno", 0))
		var quatro_lados := PlantaGinasio.espelhado(tipo)
		## Mundo de teste (F0a parte 3): margem plana e de grama, sem rampa.
		var plano := bool(PlantaGinasio.config(tipo).get("terreno_plano", false))
		for lx in range(ChunkData.SIZE_H):
			for lz in range(ChunkData.SIZE_H):
				var x := origem_chunk.x + lx
				var z := origem_chunk.y + lz
				if x >= o.x and z >= o.y and x < o.x + t.x and z < o.y + t.y:
					_aplainar_coluna(chunk, lx, lz, _altura_em(x, z), nivel)
				elif (
					margem > 0
					and (z >= o.y or quatro_lados)
					and not PlantaGinasio.dentro_de_algum(x, z)
				):
					var d := maxi(maxi(o.x - x, x - (o.x + t.x - 1)), z - (o.y + t.y - 1))
					if quatro_lados:
						d = maxi(d, o.y - z)
					if d <= margem and plano:
						_chao_plano(chunk, lx, lz, _altura_em(x, z), nivel - 1)
					elif d <= margem:
						_rampa_coluna(chunk, lx, lz, _altura_em(x, z), nivel - 1, d, margem)
		for bloco: Dictionary in PlantaGinasio.blocos_do_chunk(tipo, Vector2i(cx, cz)):
			var mundo: Vector3i = bloco["pos"]
			var local := Vector3i(
				mundo.x - origem_chunk.x, nivel + mundo.y, mundo.z - origem_chunk.y
			)
			chunk.set_block(local.x, local.y, local.z, bloco["id"])
			if bloco["id"] == Vilarejo.TOCHA_ID:
				_luzes_locais_ultima_chunk.append(local)


## Muro das Colinas (ADR-060, Zonas): uma linha de tijolo de pedra que acompanha
## o terreno em z = divisa, com o portão de cerca num trecho aplainado no nível
## do vilarejo (caminho de 5 blocos de profundidade). Sempre nasce fechado;
## GinasioFisico abre quando o líder do Normal é vencido.
func _aplicar_divisa(chunk: ChunkData, cx: int, cz: int) -> void:
	var cfg := Zonas.divisa()
	var z_muro := int(cfg["z"])
	var z0 := cz * ChunkData.SIZE_H
	if z_muro + 2 < z0 or z_muro - 2 >= z0 + ChunkData.SIZE_H:
		return
	var nivel := nivel_do_vilarejo()
	var altura_muro := int(cfg["altura"])
	var faixa: Array = cfg["portao_x"]
	for lx in range(ChunkData.SIZE_H):
		var x := cx * ChunkData.SIZE_H + lx
		var no_caminho := x >= int(faixa[0]) - 1 and x <= int(faixa[1]) + 1
		for z in range(z_muro - 2, z_muro + 3):
			var lz := z - z0
			if lz < 0 or lz >= ChunkData.SIZE_H:
				continue
			if no_caminho:
				_aplainar_coluna(chunk, lx, lz, _altura_em(x, z), nivel)
				chunk.set_block(lx, nivel, lz, 3)  # chão de pedra do caminho
			if z != z_muro:
				continue
			if Zonas.no_portao(x):
				for y in range(nivel + 1, nivel + 1 + altura_muro):
					chunk.set_block(lx, y, lz, int(cfg["bloco_portao"]))
				continue
			var base := nivel if no_caminho else _altura_em(x, z)
			for y in range(base + 1, base + 1 + altura_muro):
				chunk.set_block(lx, y, lz, int(cfg["bloco_muro"]))
			if no_caminho:
				## Pilares do portão com lanterna no topo.
				chunk.set_block(lx, base + 1 + altura_muro, lz, int(cfg["bloco_muro"]))
				chunk.set_block(lx, base + 2 + altura_muro, lz, Vilarejo.TOCHA_ID)
				_luzes_locais_ultima_chunk.append(Vector3i(lx, base + 2 + altura_muro, lz))


## Coluna d (1..margem) blocos fora do ginásio: o topo vai do piso (alvo, na
## borda) até a altura natural (longe), mantendo o bloco de superfície.
func _rampa_coluna(
	chunk: ChunkData, lx: int, lz: int, altura: int, alvo: int, d: int, margem: int
) -> void:
	var topo := int(round(lerpf(float(alvo), float(altura), float(d) / float(margem + 1))))
	var superficie := chunk.get_block(lx, altura, lz)
	if superficie == BlockRegistry.AGUA_ID or superficie == BlockRegistry.AR_ID:
		superficie = 2
	for y in range(mini(altura, topo), topo):
		chunk.set_block(lx, y, lz, 2)
	chunk.set_block(lx, topo, lz, superficie)
	for y in range(topo + 1, TOPO_NATURAL):
		chunk.set_block(lx, y, lz, BlockRegistry.AR_ID)


## Chão plano de grama com o topo em "topo" (terra embaixo, ar em cima).
func _chao_plano(chunk: ChunkData, lx: int, lz: int, altura: int, topo: int) -> void:
	for y in range(maxi(0, mini(altura, topo - 3)), topo):
		chunk.set_block(lx, y, lz, 2)
	chunk.set_block(lx, topo, lz, 1)
	for y in range(topo + 1, TOPO_NATURAL):
		chunk.set_block(lx, y, lz, BlockRegistry.AR_ID)


func _aplainar_coluna(chunk: ChunkData, lx: int, lz: int, altura: int, nivel: int) -> void:
	for y in range(maxi(0, mini(altura, nivel - 3)), nivel):
		chunk.set_block(lx, y, lz, 2)  # terra sob o piso
	for y in range(nivel, TOPO_NATURAL):
		chunk.set_block(lx, y, lz, BlockRegistry.AR_ID)


func _aplicar_superficie(
	chunk: ChunkData, lx: int, lz: int, altura: int, bioma_id: String, world_x: int, world_z: int
) -> void:
	## Cada bioma tem seu material de superfície (F11, ADR-024) — sem isso
	## todos os biomas seriam iguais debaixo dos pés, só mudando quem spawna.
	match bioma_id:
		"colinas_de_pedra":
			for y in range(max(altura - 2, 0), altura + 1):
				chunk.set_block(lx, y, lz, 3)  # pedra exposta, sem capa de terra/grama
		"deserto_de_ambar":
			for y in range(max(altura - 2, 0), altura):
				chunk.set_block(lx, y, lz, 6)  # areia
			if _hash01(_seed + SEMENTE_MINERIO + 31, world_x, world_z) < CHANCE_AMBAR:
				chunk.set_block(lx, altura, lz, 15)  # âmbar
			else:
				chunk.set_block(lx, altura, lz, 6)  # areia
		"picos_gelados":
			for y in range(max(altura - 2, 0), altura):
				chunk.set_block(lx, y, lz, 2)  # terra
			chunk.set_block(lx, altura, lz, 14)  # gelo
		_:
			for y in range(max(altura - 2, 0), altura):
				chunk.set_block(lx, y, lz, 2)  # terra
			chunk.set_block(lx, altura, lz, 1)  # grama


func _encher_lago(
	chunk: ChunkData, lx: int, lz: int, altura: int, bioma_id: String, world_x: int, world_z: int
) -> void:
	if bioma_id == "deserto_de_ambar" or altura > NIVEL_AGUA + 1:
		return
	if Vector2(world_x, world_z).distance_to(CENTRO_MUNDO) < RAIO_VILAREJO_SECO:
		return
	if bioma_id == "picos_gelados":
		## Lago congelado é gelo sólido até o nível da água, sem água por baixo:
		## quebrar o gelo de cima deixa um degrau de 1 bloco. Com água embaixo
		## o piso ficava 2 blocos abaixo e quem caía não saía mais (o pulo sobe
		## ~1,3 bloco; nadando sai ainda mais baixo).
		for y in range(altura + 1, NIVEL_AGUA + 1):
			chunk.set_block(lx, y, lz, 14)
		return
	if bioma_id != "colinas_de_pedra":
		chunk.set_block(lx, altura, lz, 6)  # fundo e praia de areia
		if altura > 0:
			chunk.set_block(lx, altura - 1, lz, 6)
	for y in range(altura + 1, NIVEL_AGUA + 1):
		chunk.set_block(lx, y, lz, BlockRegistry.AGUA_ID)


func _plantar_arvore(
	chunk: ChunkData, lx: int, altura_solo: int, lz: int, usar_madeira_rara: bool = false
) -> void:
	var base_tronco := altura_solo + 1
	var id_tronco := 13 if usar_madeira_rara else 4  # tronco raro (Floresta Cúbica) ou comum
	for i in range(4):
		chunk.set_block(lx, base_tronco + i, lz, id_tronco)
	var topo := base_tronco + 3
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(0, 2):
				if dx == 0 and dz == 0 and dy == 0:
					continue
				chunk.set_block(lx + dx, topo + dy, lz + dz, 5)  # folhas
	chunk.set_block(lx, topo + 2, lz, 5)


# --- Jornada dos 18 ginásios (ADR-061) ------------------------------------------


## Chunk das zonas 3-18: relevo, superfície, lagos, vegetação e estruturas do
## tema da zona (data/campanha/mundo.json), depois os prédios e os muros.
func _gerar_chunk_da_jornada(chunk: ChunkData, cx: int, cz: int, tema: Dictionary) -> ChunkData:
	var alturas: Dictionary = {}
	var nivel_agua := int(tema.get("nivel_agua", NIVEL_AGUA))
	var lago := int(tema.get("lago", BlockRegistry.AGUA_ID))
	for lx in range(ChunkData.SIZE_H):
		for lz in range(ChunkData.SIZE_H):
			var world_x := cx * ChunkData.SIZE_H + lx
			var world_z := cz * ChunkData.SIZE_H + lz
			var altura := _altura_em(world_x, world_z)
			alturas[Vector2i(lx, lz)] = altura
			for y in range(0, altura - 2):
				chunk.set_block(lx, y, lz, _bloco_de_subsolo(world_x, y, _amostra(world_z)))
			_superficie_do_tema(chunk, lx, lz, altura, tema, world_x, world_z)
			if lago != 0 and altura < nivel_agua:
				_lago_do_tema(chunk, lx, lz, altura, nivel_agua, lago)
	_talvez_cavar_caverna(chunk, cx, cz)
	_talvez_cavar_minhocas(chunk, cx, cz)
	_vegetacao_do_tema(chunk, cx, cz, tema, alturas, nivel_agua)
	_estruturas_do_tema(chunk, cx, cz, tema, alturas, nivel_agua)
	_aplicar_ginasios(chunk, cx, cz)
	_aplicar_muros_da_jornada(chunk, cx, cz)
	_aplicar_portais(chunk, cx, cz)
	return chunk


func _superficie_do_tema(
	chunk: ChunkData, lx: int, lz: int, altura: int, tema: Dictionary, world_x: int, world_z: int
) -> void:
	var topo := int(tema.get("superficie", 1))
	var subsolo := int(tema.get("subsolo", 2))
	var mancha: Array = tema.get("manchas", [])
	if not mancha.is_empty():
		## Manchas grandes e suaves (mesmo ruído do relevo, noutra escala).
		var v := _ruido.get_noise_2d(float(world_x) * 2.5 + 5000.0, float(_amostra(world_z)) * 2.5)
		if v > 1.0 - 2.0 * float(mancha[1]):
			topo = int(mancha[0])
	if _hash01(_seed + SEMENTE_TEMA, world_x, _amostra(world_z)) < float(tema.get("ambar", 0.0)):
		topo = 15
	for y in range(maxi(altura - 2, 0), altura):
		chunk.set_block(lx, y, lz, subsolo)
	chunk.set_block(lx, altura, lz, topo)


## Lago do tema: água com fundo de areia, ou sólido até o nível (gelo, magma,
## lodo), como o lago congelado dos Picos (quem quebra o de cima sai pulando).
func _lago_do_tema(
	chunk: ChunkData, lx: int, lz: int, altura: int, nivel_agua: int, lago: int
) -> void:
	if lago == BlockRegistry.AGUA_ID:
		chunk.set_block(lx, altura, lz, 6)
	for y in range(altura + 1, nivel_agua + 1):
		chunk.set_block(lx, y, lz, lago)


func _vegetacao_do_tema(
	chunk: ChunkData, cx: int, cz: int, tema: Dictionary, alturas: Dictionary, nivel_agua: int
) -> void:
	var estilo := String(tema.get("arvore", "nenhuma"))
	var chance := float(tema.get("chance_arvore", 0.0))
	var enfeites: Array = tema.get("enfeites", [])
	for lx in range(MARGEM_ARVORE, ChunkData.SIZE_H - MARGEM_ARVORE):
		for lz in range(MARGEM_ARVORE, ChunkData.SIZE_H - MARGEM_ARVORE):
			var world_x := cx * ChunkData.SIZE_H + lx
			var world_z := cz * ChunkData.SIZE_H + lz
			var altura: int = alturas[Vector2i(lx, lz)]
			if altura <= nivel_agua + 1 or Zonas.terreno_da_divisa(world_x, world_z):
				continue
			var h := _hash01(_seed, world_x, _amostra(world_z))
			if estilo != "nenhuma" and h < chance:
				_arvore_do_tema(chunk, lx, altura, lz, estilo)
				continue
			var acumulado := 0.0
			var h2 := _hash01(_seed + SEMENTE_TEMA + 1, world_x, _amostra(world_z))
			for enfeite: Array in enfeites:
				acumulado += float(enfeite[1])
				if h2 < acumulado:
					if chunk.get_block(lx, altura + 1, lz) == BlockRegistry.AR_ID:
						chunk.set_block(lx, altura + 1, lz, int(enfeite[0]))
					break


func _arvore_do_tema(chunk: ChunkData, lx: int, altura_solo: int, lz: int, estilo: String) -> void:
	match estilo:
		"rara":
			_plantar_arvore(chunk, lx, altura_solo, lz, true)
		"escura":
			_plantar_arvore_com(chunk, lx, altura_solo, lz, 38, 5)
		"pinheiro":
			## Tronco escuro alto e copa em cone com neve por cima.
			var base := altura_solo + 1
			for i in range(5):
				chunk.set_block(lx, base + i, lz, 38)
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					if dx != 0 or dz != 0:
						chunk.set_block(lx + dx, base + 2, lz + dz, 5)
						chunk.set_block(lx + dx, base + 4, lz + dz, 5)
			chunk.set_block(lx, base + 5, lz, 5)
			chunk.set_block(lx, base + 6, lz, 73)
		"seca":
			## Árvore morta: tronco e um galho, sem folhas.
			var base := altura_solo + 1
			for i in range(4):
				chunk.set_block(lx, base + i, lz, 4)
			chunk.set_block(lx + 1, base + 2, lz, 4)
		_:
			_plantar_arvore(chunk, lx, altura_solo, lz, false)


func _plantar_arvore_com(
	chunk: ChunkData, lx: int, altura_solo: int, lz: int, tronco: int, folhas: int
) -> void:
	var base_tronco := altura_solo + 1
	for i in range(4):
		chunk.set_block(lx, base_tronco + i, lz, tronco)
	var topo := base_tronco + 3
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(0, 2):
				if dx == 0 and dz == 0 and dy == 0:
					continue
				chunk.set_block(lx + dx, topo + dy, lz + dz, folhas)
	chunk.set_block(lx, topo + 2, lz, folhas)


## Estruturas do tema, no máximo uma de cada por chunk e longe dos muros:
## rochedos, torres de energia (Elétrico/Metal), nuvens (Voador) e dojos ao ar
## livre (Lutador). Os prédios de ginásio vêm depois e aplainam por cima.
func _estruturas_do_tema(
	chunk: ChunkData, cx: int, cz: int, tema: Dictionary, alturas: Dictionary, nivel_agua: int
) -> void:
	var cz_h := _cz_amostra(cz)
	var lx := 4 + int(_hash01(_seed + SEMENTE_TEMA + 2, cx, cz_h) * 8.0)
	var lz := 4 + int(_hash01(_seed + SEMENTE_TEMA + 3, cx, cz_h) * 8.0)
	var world_z := cz * ChunkData.SIZE_H + lz
	if Zonas.terreno_da_divisa(cx * ChunkData.SIZE_H + lx, world_z):
		return
	var altura: int = alturas[Vector2i(lx, lz)]
	var seco := altura > nivel_agua
	var torres: Dictionary = tema.get("torres", {})
	if seco and _hash01(_seed + SEMENTE_TEMA + 4, cx, cz_h) < float(torres.get("chance", 0.0)):
		var topo := altura + int(torres.get("altura", 6))
		for y in range(altura + 1, topo):
			chunk.set_block(lx, y, lz, int(torres["corpo"]))
		chunk.set_block(lx, topo, lz, int(torres["topo"]))
	var rochas: Dictionary = tema.get("rochas", {})
	if not rochas.is_empty():
		for i in range(3):
			var rx := 2 + int(_hash01(_seed + SEMENTE_TEMA + 10 + i, cx, cz_h) * 11.0)
			var rz := 2 + int(_hash01(_seed + SEMENTE_TEMA + 20 + i, cx, cz_h) * 11.0)
			if _hash01(_seed + SEMENTE_TEMA + 30 + i, cx, cz_h) * 0.05 >= float(rochas["chance"]):
				continue
			var base: int = alturas[Vector2i(rx, rz)]
			if base <= nivel_agua:
				continue
			for dx in range(2):
				for dz in range(2):
					for dy in range(1, 3 - (dx + dz) / 2):
						chunk.set_block(rx + dx, base + dy, rz + dz, int(rochas["bloco"]))
	var nuvens: Dictionary = tema.get("nuvens", {})
	if _hash01(_seed + SEMENTE_TEMA + 5, cx, cz_h) < float(nuvens.get("chance", 0.0)):
		var y := (
			int(nuvens.get("altura", 52)) + int(_hash01(_seed + SEMENTE_TEMA + 6, cx, cz_h) * 6.0)
		)
		for dx in range(-2, 3):
			for dz in range(-1, 2):
				if absi(dx) + absi(dz) < 3:
					chunk.set_block(lx + dx, y, lz + dz, int(nuvens["bloco"]))
	var dojos: Dictionary = tema.get("dojos", {})
	if seco and _hash01(_seed + SEMENTE_TEMA + 7, cx, cz_h) < float(dojos.get("chance", 0.0)):
		## Tablado 5x5 de tatame com postes de madeira nos cantos.
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var x := clampi(lx + dx, 0, ChunkData.SIZE_H - 1)
				var z := clampi(lz + dz, 0, ChunkData.SIZE_H - 1)
				for y in range(altura + 1, altura + 4):
					chunk.set_block(x, y, z, BlockRegistry.AR_ID)
				chunk.set_block(x, altura + 1, z, int(dojos["piso"]))
				if absi(dx) == 2 and absi(dz) == 2:
					## Lanterna (só acende as faces), não tocha: sem OmniLight por
					## dojo nas zonas que entram e saem da memória.
					chunk.set_block(x, altura + 2, z, int(dojos["poste"]))
					chunk.set_block(x, altura + 3, z, 37)


## Muros 2..18 que cruzam este chunk (o 1 é o Muro das Colinas, _aplicar_divisa):
## linha de tijolo que acompanha o terreno, portão de cerca num caminho de
## pedra aplainado no nível do vilarejo, com rampa dos dois lados. O 18 fecha o
## fim da jornada, sem portão. Sempre nascem fechados; GinasioFisico abre.
func _aplicar_muros_da_jornada(chunk: ChunkData, cx: int, cz: int) -> void:
	var z0 := cz * ChunkData.SIZE_H
	var vistos: Array[int] = []
	for z in range(z0 - 2 - RAMPA_PORTAO, z0 + ChunkData.SIZE_H + 2 + RAMPA_PORTAO):
		var n := Zonas.divisa_na_linha(z)
		if n >= 2 and not vistos.has(n):
			vistos.append(n)
			_aplicar_muro(chunk, cx, cz, n)


func _aplicar_muro(chunk: ChunkData, cx: int, cz: int, n: int) -> void:
	var cfg := Zonas.divisa_n(n)
	var z_muro := int(cfg["z"])
	var z0 := cz * ChunkData.SIZE_H
	var nivel := nivel_do_vilarejo()
	var altura_muro := int(cfg["altura"])
	var faixa: Array = cfg["portao_x"]
	var tem_portao := bool(cfg["tem_portao"])
	for lx in range(ChunkData.SIZE_H):
		var x := cx * ChunkData.SIZE_H + lx
		var no_caminho := tem_portao and x >= int(faixa[0]) - 1 and x <= int(faixa[1]) + 1
		var na_rampa := tem_portao and x >= int(faixa[0]) - 2 and x <= int(faixa[1]) + 2
		for z in range(z_muro - 2 - RAMPA_PORTAO, z_muro + 3 + RAMPA_PORTAO):
			var lz := z - z0
			if lz < 0 or lz >= ChunkData.SIZE_H:
				continue
			var dz := absi(z - z_muro)
			if no_caminho and dz <= 2:
				_aplainar_coluna(chunk, lx, lz, _altura_em(x, z), nivel)
				chunk.set_block(lx, nivel, lz, 3)  # chão de pedra do caminho
			elif na_rampa and dz > 2 and dz <= 2 + RAMPA_PORTAO:
				_rampa_coluna(chunk, lx, lz, _altura_em(x, z), nivel, dz - 2, RAMPA_PORTAO)
				if dz - 2 <= 2 and no_caminho:
					var topo := _topo_solido(chunk, lx, lz)
					if topo >= 0:
						chunk.set_block(lx, topo, lz, 3)
			if z != z_muro:
				continue
			if tem_portao and Zonas.no_portao(x):
				for y in range(nivel + 1, nivel + 1 + altura_muro):
					chunk.set_block(lx, y, lz, int(cfg["bloco_portao"]))
				continue
			var base := nivel if no_caminho else _altura_em(x, z)
			for y in range(base + 1, base + 1 + altura_muro):
				chunk.set_block(lx, y, lz, int(cfg["bloco_muro"]))
			if no_caminho:
				## Pilares do portão com lanterna no topo.
				chunk.set_block(lx, base + 1 + altura_muro, lz, int(cfg["bloco_muro"]))
				chunk.set_block(lx, base + 2 + altura_muro, lz, Vilarejo.TOCHA_ID)
				_luzes_locais_ultima_chunk.append(Vector3i(lx, base + 2 + altura_muro, lz))


## Coluna dentro da área de uma casa ou morador do vilarejo.
static func _coluna_do_vilarejo(x: int, z: int) -> bool:
	if _colunas_vilarejo.is_empty():
		for npc_id: String in Vilarejo.POSICOES_NPCS:
			for c: Vector2i in Vilarejo.colunas_do_footprint(npc_id):
				_colunas_vilarejo[c] = true
	return _colunas_vilarejo.has(Vector2i(x, z))


## Portal temático (PortalZona, F-036) em volta do portão de cada muro 1..17.
## Vem depois dos muros e dos prédios: aplaina a pegada da guarita no nível do
## portão, faz a rampa de PortalZona.RAMPA blocos em volta (misturada com a rampa do
## prédio que fica atrás do muro, sem degrau) e põe as peças do tipo da zona
## que o muro dá acesso. O vão do portão e a linha do muro não são tocados.
func _aplicar_portais(chunk: ChunkData, cx: int, cz: int) -> void:
	if not Zonas.monumental_implantado():
		return
	var x0 := cx * ChunkData.SIZE_H
	var z0 := cz * ChunkData.SIZE_H
	var area := Rect2i(x0, z0, ChunkData.SIZE_H, ChunkData.SIZE_H)
	var nivel := nivel_do_vilarejo()
	for n in range(1, PortalZona.ULTIMO_MURO + 1):
		var base := PortalZona.area_no_muro(n)
		var alcance := base.grow(maxi(PortalZona.RAMPA, PortalZona.FOLGA_PECAS))
		if not alcance.intersects(area):
			continue
		_terreno_do_portal(chunk, area, n, nivel)
		_pecas_do_portal(chunk, area, n, nivel)


func _terreno_do_portal(chunk: ChunkData, area: Rect2i, n: int, nivel: int) -> void:
	var base := PortalZona.area_no_muro(n)
	var z_muro := Zonas.z_da_divisa(n)
	var faixa: Array = Zonas.divisa()["portao_x"]
	var tipo_atras := Zonas.tipo_da_zona(n) if n >= 2 else ""
	var campo := base.grow(PortalZona.RAMPA).intersection(area)
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			if z == z_muro and x >= int(faixa[0]) and x <= int(faixa[1]):
				continue  ## o portão do mundo
			var lx := x - area.position.x
			var lz := z - area.position.y
			if _coluna_do_vilarejo(x, z):
				continue  ## o vilarejo já está pronto: o portal não passa por cima
			var altura := _altura_em(x, z)
			if base.has_point(Vector2i(x, z)):
				_aplainar_coluna(chunk, lx, lz, altura, nivel)
				continue
			if z == z_muro:
				continue  ## o muro segue em volta da guarita
			var d := maxi(
				maxi(base.position.x - x, x - (base.end.x - 1)),
				maxi(base.position.y - z, z - (base.end.y - 1))
			)
			var peso := maxf(
				1.0 - float(d) / float(PortalZona.RAMPA + 1),
				_peso_da_rampa_do_predio(tipo_atras, x, z)
			)
			var topo := int(round(lerpf(float(altura), float(nivel), peso)))
			_nivelar_coluna(chunk, lx, lz, altura, topo)


## Quanto da rampa do prédio (margem de terreno nos quatro lados) pesa na
## coluna: 1 dentro da pegada, 0 fora da margem.
func _peso_da_rampa_do_predio(tipo: String, x: int, z: int) -> float:
	if tipo == "":
		return 0.0
	var margem := int(PlantaGinasio.config(tipo).get("margem_terreno", 0))
	if margem <= 0:
		return 0.0
	var o := PlantaGinasio.origem(tipo)
	var t := PlantaGinasio.tamanho(tipo)
	var d := maxi(maxi(o.x - x, x - (o.x + t.x - 1)), maxi(o.y - z, z - (o.y + t.y - 1)))
	if d > margem:
		return 0.0
	return 1.0 - float(maxi(d, 0)) / float(margem + 1)


## Coluna com o topo em "topo" (terra até ele, a superfície natural no topo).
func _nivelar_coluna(chunk: ChunkData, lx: int, lz: int, altura: int, topo: int) -> void:
	var superficie := chunk.get_block(lx, altura, lz)
	if superficie == BlockRegistry.AGUA_ID or superficie == BlockRegistry.AR_ID:
		superficie = 2
	for y in range(mini(altura, topo), topo):
		chunk.set_block(lx, y, lz, 2)
	chunk.set_block(lx, topo, lz, superficie)
	for y in range(topo + 1, TOPO_NATURAL):
		chunk.set_block(lx, y, lz, BlockRegistry.AR_ID)


func _pecas_do_portal(chunk: ChunkData, area: Rect2i, n: int, nivel: int) -> void:
	var pecas := PortalZona.blocos_do_muro(n)
	for p: Vector3i in pecas:
		var lx := p.x - area.position.x
		var lz := p.z - area.position.y
		var y := nivel + p.y
		if lx < 0 or lx >= ChunkData.SIZE_H or lz < 0 or lz >= ChunkData.SIZE_H:
			continue
		if y < 0 or y >= TOPO_NATURAL or _coluna_do_vilarejo(p.x, p.z):
			continue
		chunk.set_block(lx, y, lz, pecas[p])
		if pecas[p] == Vilarejo.TOCHA_ID:
			_luzes_locais_ultima_chunk.append(Vector3i(lx, y, lz))
	## Lanternas dos pilares do portão que a guarita cobriu deixam de existir.
	var luzes: Array[Vector3i] = []
	for l: Vector3i in _luzes_locais_ultima_chunk:
		if chunk.get_block(l.x, l.y, l.z) == Vilarejo.TOCHA_ID:
			luzes.append(l)
	_luzes_locais_ultima_chunk = luzes


func _topo_solido(chunk: ChunkData, lx: int, lz: int) -> int:
	for y in range(TOPO_NATURAL - 1, -1, -1):
		if BlockRegistry.e_solido(chunk.get_block(lx, y, lz)):
			return y
	return -1
