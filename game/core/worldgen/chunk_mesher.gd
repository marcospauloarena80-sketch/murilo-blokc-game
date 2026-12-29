class_name ChunkMesher
extends RefCounted
## Constrói 1 ArrayMesh por chunk, só faces expostas (face culling). Puro e testável:
## não conhece ChunkManager nem coordenadas de mundo. Vizinhos dentro do chunk são
## lidos direto dos dados do ChunkData; o Callable só é consultado para posições
## fora do chunk em x/z (borda com o chunk vizinho). Acima do topo é ar; abaixo de
## y=0 conta como sólido (ninguém vê o fundo do mundo).
## Achado real (ADR-026): a versão anterior chamava o Callable e o SurfaceTool para
## cada face/vértice e custava ~250 ms por chunk mesmo nativo, o que travava a
## entrada no mundo na Web. Agora monta arrays compactos e um único add_surface.
## Ciclo 4 (ADR-027): cada vértice leva UV da face e uma cor que não é cor:
## r = oclusão de ambiente do canto, g = camada da textura / 255, b = direção da
## face / 255 (o shader reconstrói a normal) e a = luz (ADR-046: brilho próprio
## de 0,5 a 1; abaixo de 0,5, a luz das lanternas por perto). Assim são só
## 3 arrays por vértice, o que pesa no laço em GDScript. Os vizinhos ficam numa
## grade com 1 bloco de margem, então face e oclusão leem sem ramificar na borda.
## Ver docs/02-ARQUITETURA.md §4.2.

## Por face: deslocamento do vizinho, normal e os 4 cantos (anti-horário visto
## de fora; a ordem dos índices abaixo corrige pra convenção do Godot).
const _VIZINHOS := [
	Vector3i(0, 1, 0),
	Vector3i(0, -1, 0),
	Vector3i(0, 0, -1),
	Vector3i(0, 0, 1),
	Vector3i(1, 0, 0),
	Vector3i(-1, 0, 0),
]
const _CANTOS := [
	[Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 0, 0)],
	[Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0)],
]
## Luz do canto pela quantidade de vizinhos que o encobrem (3 = livre).
const _LUZ_AO: Array[float] = [0.42, 0.62, 0.81, 1.0]
const _BORDA_DESCONHECIDA: int = 2
const _GRADE_VIDRO: int = 3  ## célula de vidro na grade (não oclui, mas some entre vidros)
const _GRAMA_ID: int = 1
const _DENSIDADE_DECORACAO: float = 0.14  ## fração das gramas com capim ou flor
const _ALTURA_AGUA: float = 0.88  ## topo do lago um pouco abaixo da margem
const _ESPESSURA_PORTA: float = 0.2
## Luz das lanternas (ADR-046): alcance em blocos e o teto do canal a para a
## luz de fora (a >= 0,5 é o brilho próprio do bloco; ver terreno.gdshader).
const RAIO_LUZ: int = 4
const _TETO_LUZ: float = 0.49

## Cantos e UVs por (face * 4 + canto), montados uma vez (sem match por vértice).
static var _tab_cantos := PackedVector3Array()
static var _tab_uvs := PackedVector2Array()
## Vizinhança da lanterna: deslocamentos e intensidade (0-255), montada uma vez.
static var _nucleo_luz_desloc: Array[Vector3i] = []
static var _nucleo_luz_valor := PackedByteArray()


## luzes: posições locais (podem passar da borda até RAIO_LUZ) das lanternas e
## tochas deste chunk e dos vizinhos; acendem as faces em volta à noite.
func construir_malha(
	chunk: ChunkData, vizinho_solido: Callable, luzes: Array[Vector3i] = []
) -> ArrayMesh:
	var dados: PackedByteArray = chunk.dados()
	var solidos: PackedByteArray = BlockRegistry.tabela_solidos()
	var oclusao: PackedByteArray = BlockRegistry.tabela_oclusao()
	var texturas: PackedInt32Array = BlockRegistry.tabela_texturas()
	var brilhos: PackedFloat32Array = BlockRegistry.tabela_brilhos()
	var formas: PackedByteArray = BlockRegistry.tabela_formas()
	var h: int = ChunkData.SIZE_H
	var v: int = ChunkData.SIZE_V

	## Grade de sólidos com margem de 1: índice (y+1)*a2 + (z+1)*h2 + (x+1).
	var h2: int = h + 2
	var a2: int = h2 * h2
	var grade := PackedByteArray()
	grade.resize(a2 * (v + 2))
	var y_max: int = -1  ## camada mais alta com bloco: acima dela não há face
	var i: int = -1
	for y in range(v):
		for z in range(h):
			var linha: int = (y + 1) * a2 + (z + 1) * h2 + 1
			for x in range(h):
				i += 1
				var id: int = dados[i]
				if id != BlockRegistry.AR_ID:
					## Só cubo cheio que oclui vale 1 (cruz, 8A, oclui=false); vidro vale 3
					## (esconde só a face de outro vidro); laje, escada, porta e cerca não
					## ocluem (8C): ficam 0.
					var forma_id: int = formas[id]
					if forma_id == BlockRegistry.FORMA_CUBO:
						grade[linha + x] = oclusao[id]
					elif forma_id == BlockRegistry.FORMA_VIDRO:
						grade[linha + x] = _GRADE_VIDRO
					y_max = y
	if y_max < 0:
		return null
	for k in range(a2):
		grade[k] = 1  # abaixo de y=0: fundo do mundo nunca aparece
	_preencher_borda(grade, dados, vizinho_solido, y_max)
	if _tab_cantos.is_empty():
		for f in range(6):
			for c in range(4):
				_tab_cantos.append(_CANTOS[f][c])
				_tab_uvs.append(_uv(f, _CANTOS[f][c]))

	var desloc: PackedInt32Array = [a2, -a2, -h2, h2, 1, -1]
	var ao_a := PackedInt32Array()
	var ao_b := PackedInt32Array()
	_montar_deslocamentos_de_oclusao(ao_a, ao_b, h2, a2)

	var luz_grade := _grade_de_luz(luzes, h, h2, a2, v)
	var tem_luz: bool = not luz_grade.is_empty()
	var verts := PackedVector3Array()
	var cores_v := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var luz := PackedFloat32Array([1.0, 1.0, 1.0, 1.0])
	var caixas := _NovaMalha.new()  ## laje, escada, porta e cerca (8C), juntadas no fim
	var camada_h: int = h * h
	i = -1
	for y in range(y_max + 1):
		for z in range(h):
			for x in range(h):
				i += 1
				var id: int = dados[i]
				if solidos[id] == 0:
					continue  # ar e água (a água sai em construir_detalhes, sem colisão)
				var g: int = (y + 1) * a2 + (z + 1) * h2 + (x + 1)
				if (
					grade[g + a2] == 1
					and grade[g - a2] == 1
					and grade[g - h2] == 1
					and grade[g + h2] == 1
					and grade[g + 1] == 1
					and grade[g - 1] == 1
				):
					continue  # bloco enterrado: o caso mais comum, sai cedo
				var origem := Vector3(x, y, z)
				var brilho: float = 0.5 + 0.5 * brilhos[id] if brilhos[id] > 0.0 else 0.0
				var forma_id: int = formas[id]
				if forma_id >= BlockRegistry.FORMA_LAJE:
					var abaixo: int = dados[i - camada_h] if y > 0 else BlockRegistry.AR_ID
					var vizinhos_cheios: int = 0
					for f in range(6):
						if grade[g + desloc[f]] == 1:
							vizinhos_cheios |= 1 << f
					for caixa: Array in _caixas_da_forma(forma_id, id, abaixo):
						_caixa(
							caixas,
							caixa[0],
							caixa[1],
							caixa[2],
							vizinhos_cheios,
							texturas,
							id,
							origem,
							brilho
						)
					continue
				for f in range(6):
					var fora: int = g + desloc[f]
					if (
						grade[fora] == 1
						or (forma_id == BlockRegistry.FORMA_VIDRO and grade[fora] == _GRADE_VIDRO)
					):
						continue
					var base: int = verts.size()
					var camada_tex: float = texturas[id * 6 + f] / 255.0
					var face: float = f / 255.0
					var alfa: float = brilho
					if tem_luz and brilho == 0.0:
						alfa = luz_grade[fora] * (_TETO_LUZ / 255.0)
					for c in range(4):
						var k: int = f * 4 + c
						var lado_a: int = grade[fora + ao_a[k]]
						var lado_b: int = grade[fora + ao_b[k]]
						var nivel: int = 0
						if lado_a != 1 or lado_b != 1:
							var quina: int = grade[fora + ao_a[k] + ao_b[k]]
							nivel = (3 - int(lado_a == 1) - int(lado_b == 1) - int(quina == 1))
						var l: float = _LUZ_AO[nivel]
						luz[c] = l
						verts.append(origem + _tab_cantos[k])
						cores_v.append(Color(l, camada_tex, face, alfa))
						uvs.append(_tab_uvs[k])
					## Ordem invertida (0-2-1, 0-3-2): os cantos de _CANTOS estão em
					## sentido anti-horário visto de fora, e o Godot trata horário
					## como frente. Com 0-1-2 o mundo inteiro era desenhado do avesso
					## desde a F2 (ADR-027). A diagonal do quad acompanha a oclusão
					## pra o escurecido não formar um "X" no meio da face.
					var d: int = 0 if luz[0] + luz[2] >= luz[1] + luz[3] else 1
					indices.append(base + d)
					indices.append(base + (2 + d) % 4)
					indices.append(base + (1 + d) % 4)
					indices.append(base + d)
					indices.append(base + (3 + d) % 4)
					indices.append(base + (2 + d) % 4)

	if not caixas.indices.is_empty():
		var deslocamento: int = verts.size()
		verts.append_array(caixas.verts)
		cores_v.append_array(caixas.cores)
		uvs.append_array(caixas.uvs)
		for k: int in caixas.indices:
			indices.append(deslocamento + k)
	if indices.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cores_v
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return malha


## Grade com a mesma margem e índice da grade de sólidos: luz 0-255 de cada
## célula de ar, a mais forte das lanternas por perto (sem sombra: é o brilho
## em volta da luminária, não iluminação de verdade).
static func _grade_de_luz(
	luzes: Array[Vector3i], h: int, h2: int, a2: int, v: int
) -> PackedByteArray:
	var grade := PackedByteArray()
	if luzes.is_empty():
		return grade
	if _nucleo_luz_desloc.is_empty():
		for dy in range(-RAIO_LUZ, RAIO_LUZ + 1):
			for dz in range(-RAIO_LUZ, RAIO_LUZ + 1):
				for dx in range(-RAIO_LUZ, RAIO_LUZ + 1):
					var d := Vector3(dx, dy, dz).length()
					if d > RAIO_LUZ + 0.5:
						continue
					_nucleo_luz_desloc.append(Vector3i(dx, dy, dz))
					_nucleo_luz_valor.append(int(255.0 * (1.0 - d / (RAIO_LUZ + 1.0))))
	grade.resize(a2 * (v + 2))
	for luz: Vector3i in luzes:
		for k in range(_nucleo_luz_desloc.size()):
			var p: Vector3i = luz + _nucleo_luz_desloc[k]
			if p.x < -1 or p.x > h or p.z < -1 or p.z > h or p.y < -1 or p.y > v:
				continue
			var g: int = (p.y + 1) * a2 + (p.z + 1) * h2 + (p.x + 1)
			if _nucleo_luz_valor[k] > grade[g]:
				grade[g] = _nucleo_luz_valor[k]
	return grade


static func _caixas_da_forma(forma_id: int, id: int, id_abaixo: int) -> Array:
	## Formas não cúbicas (8C): caixas dentro da célula, orientação fixa (MVP).
	## Cada caixa é [mínimo, máximo, faces ocultas (bit por face)].
	var caixas: Array = []
	match forma_id:
		BlockRegistry.FORMA_LAJE:
			caixas.append([Vector3(0, 0, 0), Vector3(1, 0.5, 1), 0])
		BlockRegistry.FORMA_ESCADA:
			caixas.append([Vector3(0, 0, 0), Vector3(1, 0.5, 1), 0])
			caixas.append([Vector3(0, 0.5, 0), Vector3(1, 1, 0.5), 1 << 1])  # degrau alto ao norte
		## ADR-054: escadas orientadas (telhados e cúpulas), balaústre e laje alta.
		BlockRegistry.FORMA_ESCADA_L:
			caixas.append([Vector3(0, 0, 0), Vector3(1, 0.5, 1), 0])
			caixas.append([Vector3(0.5, 0.5, 0), Vector3(1, 1, 1), 1 << 1])
		BlockRegistry.FORMA_ESCADA_S:
			caixas.append([Vector3(0, 0, 0), Vector3(1, 0.5, 1), 0])
			caixas.append([Vector3(0, 0.5, 0.5), Vector3(1, 1, 1), 1 << 1])
		BlockRegistry.FORMA_ESCADA_O:
			caixas.append([Vector3(0, 0, 0), Vector3(1, 0.5, 1), 0])
			caixas.append([Vector3(0, 0.5, 0), Vector3(0.5, 1, 1), 1 << 1])
		BlockRegistry.FORMA_BALAUSTRE:
			caixas.append([Vector3(0.375, 0, 0.375), Vector3(0.625, 0.85, 0.625), 1 << 0])
			caixas.append([Vector3(0, 0.85, 0), Vector3(1, 1, 1), 0])
		BlockRegistry.FORMA_LAJE_ALTA:
			caixas.append([Vector3(0, 0.5, 0), Vector3(1, 1, 1), 0])
		BlockRegistry.FORMA_PORTA:
			## O topo acompanha o estado do bloco de baixo.
			var estado: int = id_abaixo if id == BlockRegistry.PORTA_TOPO_ID else id
			if estado == BlockRegistry.PORTA_ABERTA_ID:
				caixas.append([Vector3(0, 0, 0), Vector3(_ESPESSURA_PORTA, 1, 1), 0])
			else:
				caixas.append([Vector3(0, 0, 0), Vector3(1, 1, _ESPESSURA_PORTA), 0])
		BlockRegistry.FORMA_CERCA:
			caixas.append([Vector3(0.375, 0, 0.375), Vector3(0.625, 1, 0.625), 0])
			caixas.append([Vector3(0, 0.3, 0.4375), Vector3(1, 0.45, 0.5625), 0])
			caixas.append([Vector3(0, 0.65, 0.4375), Vector3(1, 0.8, 0.5625), 0])
	return caixas


func _caixa(
	m: _NovaMalha,
	minimo: Vector3,
	maximo: Vector3,
	faces_ocultas: int,
	vizinhos_cheios: int,
	texturas: PackedInt32Array,
	id: int,
	origem: Vector3,
	brilho: float
) -> void:
	## Face encostada na borda da célula some quando o vizinho é um cubo cheio
	## (bit na máscara vizinhos_cheios); sem oclusão de canto, luz cheia.
	var tamanho: Vector3 = maximo - minimo
	var na_borda := PackedByteArray(
		[
			int(maximo.y >= 1.0),
			int(minimo.y <= 0.0),
			int(minimo.z <= 0.0),
			int(maximo.z >= 1.0),
			int(maximo.x >= 1.0),
			int(minimo.x <= 0.0),
		]
	)
	for f in range(6):
		if faces_ocultas & (1 << f) != 0:
			continue
		if na_borda[f] == 1 and vizinhos_cheios & (1 << f) != 0:
			continue
		var base: int = m.verts.size()
		var cor := Color(1.0, texturas[id * 6 + f] / 255.0, f / 255.0, brilho)
		for c in range(4):
			var canto: Vector3 = _CANTOS[f][c]
			var local: Vector3 = minimo + canto * tamanho
			m.verts.append(origem + local)
			m.cores.append(cor)
			m.uvs.append(_uv(f, local))
		m.indices.append_array([base, base + 2, base + 1, base, base + 3, base + 2])


func _preencher_borda(
	grade: PackedByteArray, dados: PackedByteArray, vizinho_solido: Callable, y_max: int
) -> void:
	## A margem em x/z só é consultada em volta de bloco na beira do chunk (face e
	## oclusão leem a vizinhança 3x3x3 dele). Bloco no meio não chama o Callable.
	var h: int = ChunkData.SIZE_H
	var v: int = ChunkData.SIZE_V
	var h2: int = h + 2
	var a2: int = h2 * h2
	for y in range(v):
		for z in range(1, h + 1):
			grade[(y + 1) * a2 + z * h2] = _BORDA_DESCONHECIDA
			grade[(y + 1) * a2 + z * h2 + h + 1] = _BORDA_DESCONHECIDA
		for x in range(h2):
			grade[(y + 1) * a2 + x] = _BORDA_DESCONHECIDA
			grade[(y + 1) * a2 + (h + 1) * h2 + x] = _BORDA_DESCONHECIDA
	var camada: int = h * h
	for y in range(y_max + 1):
		for z in range(h):
			var passo_x: int = 1 if z == 0 or z == h - 1 else h - 1  # só a beira
			for x in range(0, h, passo_x):
				if dados[y * camada + z * h + x] == BlockRegistry.AR_ID:
					continue
				for dy in range(-1, 2):
					var yy: int = y + dy
					if yy < 0 or yy >= v:
						continue
					for dz in range(-1, 2):
						for dx in range(-1, 2):
							var lx: int = x + dx
							var lz: int = z + dz
							if lx >= 0 and lx < h and lz >= 0 and lz < h:
								continue
							var g: int = (yy + 1) * a2 + (lz + 1) * h2 + (lx + 1)
							if grade[g] == _BORDA_DESCONHECIDA:
								grade[g] = 1 if vizinho_solido.call(lx, yy, lz) else 0


func _montar_deslocamentos_de_oclusao(
	ao_a: PackedInt32Array, ao_b: PackedInt32Array, h2: int, a2: int
) -> void:
	## Para cada face e canto: os dois vizinhos laterais na camada de fora da
	## face (eixos tangentes), apontando pro lado do canto.
	var passo := Vector3i(1, a2, h2)  # x, y, z
	for f in range(6):
		var eixo_normal: int = 1 if f < 2 else (2 if f < 4 else 0)
		var tangentes: Array[int] = []
		for e: int in [0, 1, 2]:
			if e != eixo_normal:
				tangentes.append(e)
		for c in range(4):
			var canto: Vector3 = _CANTOS[f][c]
			var sinal_a: int = 1 if canto[tangentes[0]] > 0.5 else -1
			var sinal_b: int = 1 if canto[tangentes[1]] > 0.5 else -1
			ao_a.append(sinal_a * passo[tangentes[0]])
			ao_b.append(sinal_b * passo[tangentes[1]])


static func _uv(face: int, canto: Vector3) -> Vector2:
	## Textura em pé nas laterais (v=0 no alto), vista de fora sem espelhar.
	match face:
		0, 1:
			return Vector2(canto.x, canto.z)
		2:
			return Vector2(1.0 - canto.x, 1.0 - canto.y)
		3:
			return Vector2(canto.x, 1.0 - canto.y)
		4:
			return Vector2(1.0 - canto.z, 1.0 - canto.y)
		_:
			return Vector2(canto.z, 1.0 - canto.y)


func construir_detalhes(chunk: ChunkData, semente: int) -> Dictionary:
	## O que fica fora da colisão (Ciclo 4, ADR-027): superfície dos lagos e a
	## decoração de capim e flores. A decoração não é bloco salvo: nasce de
	## "grama com ar em cima", então some sozinha quando a grama é quebrada ou
	## coberta. Devolve {"agua": ArrayMesh ou null, "decoracao": ArrayMesh ou null}.
	var dados: PackedByteArray = chunk.dados()
	var h: int = ChunkData.SIZE_H
	var v: int = ChunkData.SIZE_V
	var camada: int = h * h
	var agua := _NovaMalha.new()
	var decoracao := _NovaMalha.new()
	var tiles: PackedInt32Array = [
		AtlasBlocos.indice("capim"),
		AtlasBlocos.indice("capim"),
		AtlasBlocos.indice("capim"),
		AtlasBlocos.indice("flor_amarela"),
		AtlasBlocos.indice("flor_rosa"),
		AtlasBlocos.indice("flor_lumen"),
	]
	var cruzes: PackedByteArray = BlockRegistry.tabela_cruz()
	var texturas: PackedInt32Array = BlockRegistry.tabela_texturas()
	var brilhos: PackedFloat32Array = BlockRegistry.tabela_brilhos()
	for y in range(v - 1):
		for z in range(h):
			for x in range(h):
				var i: int = y * camada + z * h + x
				var id: int = dados[i]
				var acima: int = dados[i + camada]
				if cruzes[id] == 1:
					## Bloco em cruz (muda, cogumelo, trigo): mesma via do capim,
					## mas centrado, na altura do BlockDef e sem sorteio.
					_cruz(
						decoracao,
						Vector3(x, y, z),
						texturas[id * 6],
						brilhos[id],
						0.0,
						BlockRegistry.get_block(id).altura_cruz
					)
				elif id == BlockRegistry.AGUA_ID and acima == BlockRegistry.AR_ID:
					_quad_de_agua(agua, Vector3(x, y, z))
				elif id == _GRAMA_ID and acima == BlockRegistry.AR_ID:
					var sorteio: float = _hash01(semente, x + 31 * z, y)
					if sorteio < _DENSIDADE_DECORACAO:
						var tipo: int = int(sorteio / _DENSIDADE_DECORACAO * tiles.size())
						var tile: int = tiles[mini(tipo, tiles.size() - 1)]
						var brilho: float = 0.8 if tipo == tiles.size() - 1 else 0.0
						_cruz(decoracao, Vector3(x, y + 1, z), tile, brilho, sorteio)
	return {"agua": agua.fechar(), "decoracao": decoracao.fechar()}


func _quad_de_agua(m: _NovaMalha, origem: Vector3) -> void:
	var base: int = m.verts.size()
	for canto: Vector3 in _CANTOS[0]:
		m.verts.append(origem + Vector3(canto.x, _ALTURA_AGUA, canto.z))
		m.cores.append(Color(1, 0, 0, 0))
		m.uvs.append(Vector2(canto.x, canto.z))
	m.indices.append_array([base, base + 2, base + 1, base, base + 3, base + 2])


func _cruz(
	m: _NovaMalha,
	origem: Vector3,
	tile: int,
	brilho: float,
	sorteio: float,
	altura_fixa: float = -1.0
) -> void:
	## Dois planos cruzados em X, um pouco deslocados pra não ficarem alinhados.
	## Com altura_fixa >= 0 (bloco em cruz do mundo) ficam centrados na célula.
	var desvio := Vector3(fmod(sorteio * 97.0, 0.3) - 0.15, 0.0, fmod(sorteio * 57.0, 0.3) - 0.15)
	var altura: float = 0.75 + fmod(sorteio * 13.0, 0.3)
	if altura_fixa >= 0.0:
		desvio = Vector3.ZERO
		altura = altura_fixa
	var c := origem + Vector3(0.5, 0.0, 0.5) + desvio
	var r: float = 0.42
	var camada_tex: float = tile / 255.0
	for diagonal: Vector3 in [Vector3(r, 0, r), Vector3(r, 0, -r)]:
		var base: int = m.verts.size()
		(
			m
			. verts
			. append_array(
				[
					c - diagonal,
					c - diagonal + Vector3(0, altura, 0),
					c + diagonal + Vector3(0, altura, 0),
					c + diagonal,
				]
			)
		)
		for uv: Vector2 in [Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)]:
			m.uvs.append(uv)
			m.cores.append(Color(1.0, camada_tex, 0.0, brilho))
		m.indices.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


static func _hash01(semente: int, a: int, b: int) -> float:
	var hh: int = (semente * 374761393 + a * 668265263) & 0x7fffffff
	hh = ((hh ^ (hh >> 13)) * 1274126177) & 0x7fffffff
	hh = (hh ^ (b * 2246822519)) & 0x7fffffff
	hh = (hh ^ (hh >> 16)) & 0x7fffffff
	return float(hh) / float(0x7fffffff)


class _NovaMalha:
	var verts := PackedVector3Array()
	var cores := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()

	func fechar() -> ArrayMesh:
		if indices.is_empty():
			return null
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_COLOR] = cores
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = indices
		var malha := ArrayMesh.new()
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return malha
