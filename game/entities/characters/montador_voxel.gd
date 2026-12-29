class_name MontadorVoxel
extends RefCounted
## Grade de voxels (unidade U = 0,05 m, 20 por bloco) que vira uma ArrayMesh só
## com as faces expostas: uma superfície por material, cor por vértice com sombra
## gravada por face, ruído de tom por célula e oclusão ambiente nos cantos (o
## mesmo esquema do ChunkMesher). Placas são quadrados soltos, com fração de
## voxel, a uma folga da superfície (brilho do olho, sobrancelha, boca, cadarço).
## Usado por MuriloPecas e CorpoMurilo (ADR-056).

const U: float = 0.05
const FOLGA_PLACA: float = 0.06  ## em u, pra placa não brigar com a face
const RUIDO_PADRAO: float = 0.03
## Sombra gravada por face: cima, baixo, frente (-Z), costas (+Z), +X, -X.
const _SOMBRA_FACE: Array[float] = [1.0, 0.82, 0.96, 0.96, 0.92, 0.92]
## Luz do canto pela quantidade de vizinhos que o encobrem (3 = livre).
const _LUZ_AO: Array[float] = [0.52, 0.68, 0.84, 1.0]
## Por face: deslocamento do vizinho e os 4 cantos (anti-horário visto de
## fora; a ordem dos índices em _emitir_quad corrige pra convenção do Godot).
const _VIZINHOS: Array[Vector3i] = [
	Vector3i(0, 1, 0),
	Vector3i(0, -1, 0),
	Vector3i(0, 0, -1),
	Vector3i(0, 0, 1),
	Vector3i(1, 0, 0),
	Vector3i(-1, 0, 0),
]
const _CANTOS: Array = [
	[Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 0, 0)],
	[Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0)],
]
## Eixos tangentes de cada face (índice 0 = x, 1 = y, 2 = z).
const _TANGENTES: Array = [[0, 2], [0, 2], [0, 1], [0, 1], [1, 2], [1, 2]]

## Amplitude do ruído de tom por material (fração); ausente = RUIDO_PADRAO.
var ruido: Dictionary = {}

var _celulas: Dictionary = {}  ## Vector3i -> [material: String, cor: Color]
var _placas: Array = []  ## [material, centro: Vector3, normal: Vector3i, tamanho: Vector2, cor]


func encher(de: Vector3i, tamanho: Vector3i, material: String, cor: Color) -> void:
	for x in range(de.x, de.x + tamanho.x):
		for y in range(de.y, de.y + tamanho.y):
			for z in range(de.z, de.z + tamanho.z):
				_celulas[Vector3i(x, y, z)] = [material, cor]


func esvaziar(de: Vector3i, tamanho: Vector3i) -> void:
	for x in range(de.x, de.x + tamanho.x):
		for y in range(de.y, de.y + tamanho.y):
			for z in range(de.z, de.z + tamanho.z):
				_celulas.erase(Vector3i(x, y, z))


## Troca só a cor das células que existem na caixa (costuras, painéis, bolsos).
func pintar(de: Vector3i, tamanho: Vector3i, cor: Color) -> void:
	for x in range(de.x, de.x + tamanho.x):
		for y in range(de.y, de.y + tamanho.y):
			for z in range(de.z, de.z + tamanho.z):
				var celula := Vector3i(x, y, z)
				if _celulas.has(celula):
					_celulas[celula][1] = cor


## Quadrado solto: centro e tamanho em u (frações valem), normal em eixo.
func placa(
	material: String, centro: Vector3, normal: Vector3i, tamanho: Vector2, cor: Color
) -> void:
	_placas.append([material, centro, normal, tamanho, cor])


func tem(celula: Vector3i) -> bool:
	return _celulas.has(celula)


func cor_de(celula: Vector3i) -> Color:
	return _celulas[celula][1] if _celulas.has(celula) else Color.TRANSPARENT


func material_de(celula: Vector3i) -> String:
	return _celulas[celula][0] if _celulas.has(celula) else ""


func limites() -> AABB:
	var caixa := AABB()
	var primeira := true
	for celula: Vector3i in _celulas:
		var canto := Vector3(celula)
		if primeira:
			caixa = AABB(canto, Vector3.ONE)
			primeira = false
		else:
			caixa = caixa.merge(AABB(canto, Vector3.ONE))
	return caixa


func contar_faces_expostas() -> int:
	var total := 0
	for celula: Vector3i in _celulas:
		for f in range(6):
			if not _celulas.has(celula + _VIZINHOS[f]):
				total += 1
	return total


## materiais: nome -> Material. deslocamento (em u) centra a peça no pivô.
func construir(materiais: Dictionary, deslocamento: Vector3 = Vector3.ZERO) -> ArrayMesh:
	var por_material: Dictionary = {}  ## nome -> SurfaceTool
	var contagem: Dictionary = {}  ## nome -> vértices já postos
	for celula: Vector3i in _celulas:
		var dados: Array = _celulas[celula]
		var nome: String = dados[0]
		var cor_base: Color = dados[1] * _ruido_de(celula, nome)
		for f in range(6):
			var fora: Vector3i = celula + _VIZINHOS[f]
			if _celulas.has(fora):
				continue
			var pontos: Array[Vector3] = []
			var cores: Array[Color] = []
			for c in range(4):
				var canto: Vector3 = _CANTOS[f][c]
				pontos.append((Vector3(celula) + canto + deslocamento) * U)
				var luz: float = _luz_do_canto(fora, f, canto) * _SOMBRA_FACE[f]
				cores.append(cor_base * Color(luz, luz, luz, 1.0))
			_emitir_quad(
				_ferramenta(por_material, contagem, nome),
				contagem,
				nome,
				pontos,
				Vector3(_VIZINHOS[f]),
				cores
			)
	for p: Array in _placas:
		var nome: String = p[0]
		var normal := Vector3(p[2] as Vector3i)
		var tangente_a: Vector3 = Vector3(0, 1, 0).cross(normal)
		if tangente_a.length_squared() < 0.5:
			tangente_a = Vector3(1, 0, 0)
		var tangente_b: Vector3 = normal.cross(tangente_a)
		var a: Vector3 = tangente_a.normalized() * (p[3] as Vector2).x * 0.5
		var b: Vector3 = tangente_b.normalized() * (p[3] as Vector2).y * 0.5
		var centro: Vector3 = p[1] as Vector3
		var pontos: Array[Vector3] = []
		for canto: Vector3 in [centro - a - b, centro + a - b, centro + a + b, centro - a + b]:
			pontos.append((canto + deslocamento) * U)
		var cores: Array[Color] = [p[4], p[4], p[4], p[4]]
		_emitir_quad(
			_ferramenta(por_material, contagem, nome), contagem, nome, pontos, normal, cores
		)
	var malha := ArrayMesh.new()
	for nome: String in por_material:
		var st: SurfaceTool = por_material[nome]
		st.commit(malha)
		malha.surface_set_material(malha.get_surface_count() - 1, materiais.get(nome))
	return malha


func _ferramenta(por_material: Dictionary, contagem: Dictionary, nome: String) -> SurfaceTool:
	if not por_material.has(nome):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		por_material[nome] = st
		contagem[nome] = 0
	return por_material[nome]


## pontos em sentido anti-horário visto de fora (do lado da normal).
func _emitir_quad(
	st: SurfaceTool,
	contagem: Dictionary,
	nome: String,
	pontos: Array[Vector3],
	normal: Vector3,
	cores: Array[Color]
) -> void:
	var ordem: Array[int] = [0, 1, 2, 3]
	if (pontos[1] - pontos[0]).cross(pontos[2] - pontos[0]).dot(normal) < 0.0:
		ordem = [0, 3, 2, 1]
	var base: int = contagem[nome]
	st.set_normal(normal)
	for i: int in ordem:
		st.set_color(cores[i])
		st.add_vertex(pontos[i])
	## Diagonal acompanha a oclusão, pra o escurecido não formar um X na face.
	var v: Array[float] = []
	for i: int in ordem:
		v.append(cores[i].v)
	var d: int = 0 if v[0] + v[2] >= v[1] + v[3] else 1
	for k: int in [d, (2 + d) % 4, (1 + d) % 4, d, (3 + d) % 4, (2 + d) % 4]:
		st.add_index(base + k)
	contagem[nome] = base + 4


func _luz_do_canto(fora: Vector3i, face: int, canto: Vector3) -> float:
	var eixos: Array = _TANGENTES[face]
	var passo_a := Vector3i.ZERO
	var passo_b := Vector3i.ZERO
	passo_a[eixos[0]] = 1 if canto[eixos[0]] > 0.5 else -1
	passo_b[eixos[1]] = 1 if canto[eixos[1]] > 0.5 else -1
	var lado_a: bool = _celulas.has(fora + passo_a)
	var lado_b: bool = _celulas.has(fora + passo_b)
	var nivel: int = 0
	if not (lado_a and lado_b):
		var quina: bool = _celulas.has(fora + passo_a + passo_b)
		nivel = 3 - int(lado_a) - int(lado_b) - int(quina)
	return _LUZ_AO[nivel]


func _ruido_de(celula: Vector3i, material: String) -> Color:
	var amplitude: float = ruido.get(material, RUIDO_PADRAO)
	if amplitude <= 0.0:
		return Color.WHITE
	var h: int = (celula.x * 73856093) ^ (celula.y * 19349663) ^ (celula.z * 83492791)
	var fracao: float = float(absi(h) % 1000) / 999.0
	var fator: float = 1.0 - amplitude * fracao
	return Color(fator, fator, fator, 1.0)
