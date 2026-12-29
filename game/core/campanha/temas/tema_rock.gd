extends RefCounted
## Cenografia do Ginásio Pedra (Consolidação 2, F-021; prancha "Ginásio Pedra_
## Fortaleza nas Montanhas"). Chamada por TemaGinasio.cenografia ("auto") por
## cima do traçado do Normal, antes do remapeamento de materiais do tema
## (data/campanha/temas/rock.json). Mesmo traçado e medidas; o que muda:
##   - emblema de rocha facetada (cor_do_emblema) no lugar da Poké Bola;
##   - fortaleza encravada na montanha: os telhados planos viram serras de
##     pedra (estratos de pedra, ardósia e pedra escura, minérios, grama,
##     pinheiros e cristais) que sobem para os fundos;
##   - quedas d'água descendo da serra pelas paredes (laterais do hall, fundos
##     da arena e da Loja) até poças de pedra;
##   - paredes de pedra mista (tijolo, pedra, escura, ardósia e musgo);
##   - hall com piso xadrez de pedra, pilares de rocha com cristais e lustres
##     de correntes; arena de pedreira com piso de arenito e cristais;
##   - percurso M3 (só blocos), a pedreira: etapa 1 = galerias de rocha
##     (labirinto) e socalcos de 2 em 2 de altura que só se sobem pelas
##     escadas, até o deck do Alpinista e uma passarela de pedra; etapa 2 =
##     plataformas de pedra penduradas por correntes sobre o vão, com
##     cachoeiras, até o mirante e a descida ao portão do vestiário.
## Coordenadas da planta (y 0 = praça; o piso do prédio fica em "elevacao").
## Puro e determinístico.

const GRAMA: int = 1
const TERRA: int = 2
const PEDRA: int = 3
const TRONCO: int = 4
const FOLHAS: int = 5
const CARVAO: int = 10
const FERRITE: int = 11
const CRISTAL_DOURADO: int = 12
const AGUA: int = 16
const TABUA: int = 23
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const FAIXA: int = 46
const TREPADEIRA: int = 47
const CORRENTE: int = 48
const CRISTAL_ROSA: int = 80
const CRISTAL_AMETISTA: int = 81
const ARDOSIA: int = 82
const LA_LARANJA: int = 85
const LA_AMARELA: int = 86
const MUSGO: int = 110
const FLORIDAS: int = 111

## Cores finais do emblema (rock.json): fundo, rocha clara, faceta e rachadura.
const FUNDO: int = PRETO
const ROCHA: int = LA_AMARELA
const FACETA: int = LA_LARANJA
const RACHADURA: int = ESCURA
const CORES_EMBLEMA: Array[int] = [PRETO, LA_AMARELA, LA_LARANJA, FAIXA]
## Contorno da rocha (pedra de 7 pontas), em fração do raio do disco.
const CONTORNO: Array[Vector2] = [
	Vector2(0.0, 1.0),
	Vector2(0.8, 0.6),
	Vector2(0.95, -0.2),
	Vector2(0.45, -0.95),
	Vector2(-0.5, -0.85),
	Vector2(-0.95, -0.05),
	Vector2(-0.7, 0.65),
]
## Rachadura (do alto para baixo), em fração do raio.
const FENDA: Array[Vector2] = [
	Vector2(-0.1, 0.9), Vector2(0.15, 0.25), Vector2(-0.2, -0.15), Vector2(0.1, -0.85)
]

## Rocha do emblema de raio 2 (5 x 5, de cima para baixo): 0 fundo, 1 rocha, 2 faceta.
const PEQUENA: Array[int] = [
	PRETO,
	PRETO,
	ROCHA,
	PRETO,
	PRETO,
	PRETO,
	ROCHA,
	ROCHA,
	FACETA,
	PRETO,
	PRETO,
	ROCHA,
	ROCHA,
	FACETA,
	PRETO,
	PRETO,
	ROCHA,
	FACETA,
	FACETA,
	PRETO,
	PRETO,
	PRETO,
	FACETA,
	PRETO,
	PRETO,
]

## Estratos da serra (de baixo para cima, repetidos de 6 em 6 camadas).
const ESTRATOS: Array[int] = [PEDRA, PEDRA, ARDOSIA, PEDRA, ESCURA, TIJOLO]

## Percurso do traçado: miolo x 3..66, z 97..146; divisória x 34; forro y+19.
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Códigos da grade do percurso (>0: nível do socalco; 0 = piso).
const ROCHA_BAIXA: int = -1
const ROCHA_ALTA: int = -3
const POCO: int = -2
## Vão da etapa 2 (2 abaixo do piso), degrau de volta ao piso e poço do vão.
const FOSSO: int = -4
const DEGRAU_FOSSO: int = -5
const POCO_FOSSO: int = -6
const DECK: int = 100
const PENDURADA: int = 200

## Alturas máximas das serras por trecho do telhado: [x0, z0, x1, z1, altura].
const SERRAS: Array = [
	[35, 12, 83, 50, 17],
	[3, 52, 36, 85, 22],
	[38, 52, 80, 85, 19],
	[3, 87, 116, 95, 5],
	[3, 98, 66, 146, 16],
	[68, 97, 116, 126, 17],
	[3, 148, 65, 179, 10],
	[67, 153, 115, 178, 6],
]
## Flancos de pedra nos dois pátios da frente (junto às torres de canto).
const FLANCOS: Array[Rect2i] = [Rect2i(9, 18, 7, 26), Rect2i(103, 18, 7, 26)]
## Centro Pokémon: telhado e Poké Bola preservados.
const CENTRO := Rect2i(81, 51, 36, 36)

## Cachoeiras: [x, z, dx, dz, passos, largura]. O riacho parte do alto da serra
## em (x, z), segue na direção (dx, dz), desce degrau por degrau e cai pela
## parede até o chão, onde a poça (água sobre pedra) recebe a queda.
const CASCATAS: Array = [
	[50, 20, -1, 0, 24, 4],
	[68, 20, 1, 0, 24, 4],
	[14, 73, 0, -1, 28, 4],
	[11, 40, 0, -1, 24, 4],
	[104, 40, 0, -1, 24, 4],
	[75, 160, 0, 1, 32, 4],
	[104, 160, 0, 1, 32, 4],
]

## Plataformas penduradas da etapa 2: [x0, x1, z0, z1, nível].
const PLATAFORMAS: Array = [
	[40, 42, 101, 103, 1],
	[44, 46, 101, 103, 2],
	[48, 50, 101, 103, 3],
	[48, 50, 105, 107, 4],
	[48, 50, 109, 111, 5],
	[52, 59, 108, 114, 6],
]

static var _semente: int = 0


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	paredes_de_pedra(m, e)
	serras(m, e)
	montanhas_dos_patios(m, e)
	cascatas(m)
	interiores(c, m, e)
	ornamentos_das_torres(c, m, e)


# --- emblema de rocha -----------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_rocha(u, v, raio)


## Cor do emblema no ponto (u, v) do disco de raio "raio" (v para cima): fundo
## escuro, rocha de arenito facetada com a face de baixo e da direita mais
## escura e uma rachadura. -1 = fora do disco (fica o aro aceso).
static func cor_da_rocha(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio == 2:
		return PEQUENA[(2 - v) * 5 + u + 2]
	var escala := maxf(1.0, raio - 0.8)
	var p := Vector2(u, v) / escala
	if not Geometry2D.is_point_in_polygon(p, PackedVector2Array(CONTORNO)):
		return FUNDO
	if raio >= 4 and _perto_da_fenda(p, 0.11):
		return RACHADURA
	## Faceta escura: abaixo e à direita de uma diagonal.
	if p.x * 0.55 - p.y * 0.8 > 0.18:
		return FACETA
	return ROCHA


static func _perto_da_fenda(p: Vector2, folga: float) -> bool:
	for i in range(FENDA.size() - 1):
		var q := Geometry2D.get_closest_point_to_segment(p, FENDA[i], FENDA[i + 1])
		if q.distance_to(p) <= folga:
			return true
	return false


# --- paredes de pedra ------------------------------------------------------------


## Pedra mista nas paredes: parte do tijolo vira pedra escura, ardósia e tijolo
## com musgo; a pedra clara de cantos e molduras fica em tom de pedra (o
## remapeamento do tema a leva ao cinza); trepadeiras caem das cornijas.
static func paredes_de_pedra(m: Dictionary, e: int) -> void:
	var novos: Dictionary = {}
	var centro := Rect2i(81, 51, 36, 36)
	for p: Vector3i in m:
		if p.y <= e or centro.has_point(Vector2i(p.x, p.z)):
			continue
		var id: int = m[p]
		var h := _h(p.x, p.y, p.z) % 100
		if id == TIJOLO:
			if h < 7:
				novos[p] = ESCURA
			elif h < 14:
				novos[p] = ARDOSIA
			elif h < 19:
				novos[p] = MUSGO
		elif id == CLARA:
			if h < 25:
				novos[p] = TIJOLO
			elif h < 31:
				novos[p] = ARDOSIA
	for p: Vector3i in novos:
		m[p] = novos[p]


# --- serras e cascatas -----------------------------------------------------------


## Serras de pedra sobre os telhados planos (tampo de madeira ou de pedra
## escura): a fortaleza fica encravada na montanha. A serra é baixa perto da
## borda e da frente e sobe para os fundos de cada telhado.
static func serras(m: Dictionary, e: int) -> void:
	var topo: Dictionary = {}
	var cobertos: Dictionary = {}
	for p: Vector3i in m:
		var k := Vector2i(p.x, p.z)
		if p.y > int(topo.get(k, -1)):
			topo[k] = p.y
	for k: Vector2i in topo:
		var y: int = topo[k]
		var id: int = m[Vector3i(k.x, y, k.y)]
		if y >= e + 10 and (id == MADEIRA or id == ESCURA) and not CENTRO.has_point(k):
			cobertos[k] = y
	## Distância (4 vizinhos) até a borda do telhado, até 8.
	var dist: Dictionary = {}
	var fronteira: Array[Vector2i] = []
	for k: Vector2i in cobertos:
		var borda := false
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not cobertos.has(k + d) or cobertos[k + d] != cobertos[k]:
				borda = true
		if borda:
			dist[k] = 0
			fronteira.append(k)
	var i := 0
	while i < fronteira.size():
		var k: Vector2i = fronteira[i]
		i += 1
		var n: int = dist[k]
		if n >= 8:
			continue
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := k + d
			if cobertos.has(q) and not dist.has(q):
				dist[q] = n + 1
				fronteira.append(q)
	var alturas: Dictionary = {}
	for k: Vector2i in cobertos:
		var trecho := _trecho(k)
		if trecho.is_empty():
			continue
		var teto: int = mini(int(trecho[4]), GinasioMonumental.ALTURA_MAXIMA - int(cobertos[k]) - 2)
		var t := clampf(
			float(k.y - int(trecho[1])) / maxf(1.0, float(int(trecho[3]) - int(trecho[1]))),
			0.0,
			1.0
		)
		var borda := smoothstep(0.0, 1.0, (float(dist.get(k, 8)) - 1.0) / 3.0)
		var suave := _ruido(k.x * 0.09, k.y * 0.09) * 0.7 + _ruido(k.x * 0.21, k.y * 0.21) * 0.3
		var crista := 1.0 - absf(2.0 * _ruido(k.x * 0.07 + 5.0, k.y * 0.07) - 1.0)
		var forma := (0.5 + 0.5 * t) * borda * (0.2 + 0.45 * suave + 0.45 * crista)
		var n := roundi(teto * forma * 1.25)
		alturas[k] = clampi(n, 0, teto)
	for k: Vector2i in cobertos:
		## Tampo de pedra no lugar do madeirame do telhado plano.
		var y0: int = cobertos[k]
		m[Vector3i(k.x, y0, k.y)] = PEDRA if _h(k.x, y0, k.y) % 4 else ESCURA
		if alturas.has(k):
			_coluna_da_serra(m, k, y0, int(alturas[k]))


## Montanhas dos pátios da frente: massiço de pedra que sobe para a parede de
## fora (junto às torres de canto), no lugar do gramado e das sebes, com a
## queda d'água descendo pela frente (CASCATAS) e pinheiros nas encostas.
static func montanhas_dos_patios(m: Dictionary, e: int) -> void:
	for r: Rect2i in FLANCOS:
		var oeste := r.position.x < 59
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				for y in range(e + 1, e + 8):
					m.erase(Vector3i(x, y, z))
				var fora := float((r.end.x - 1 - x) if oeste else (x - r.position.x))
				var t := fora / float(r.size.x - 1)
				var frente := float(z - r.position.y) / float(r.size.y)
				var suave := _ruido(x * 0.16, z * 0.16) * 0.6 + _ruido(x * 0.4, z * 0.4) * 0.4
				var n := roundi(
					(
						24.0
						* (0.2 + 0.8 * pow(t, 1.1))
						* (0.5 + 0.5 * pow(frente, 0.6))
						* (0.55 + 0.6 * suave)
					)
				)
				_coluna_da_serra(m, Vector2i(x, z), e, clampi(n, 1, 26))


static func _trecho(k: Vector2i) -> Array:
	for t: Array in SERRAS:
		if k.x >= int(t[0]) and k.x <= int(t[2]) and k.y >= int(t[1]) and k.y <= int(t[3]):
			return t
	return []


## Ruído de valor suave em [0, 1] (determinístico).
static func _ruido(x: float, y: float) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var fx := x - xi
	var fy := y - yi
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := _h(xi, 3, yi) / 1000003.0
	var b := _h(xi + 1, 3, yi) / 1000003.0
	var c := _h(xi, 3, yi + 1) / 1000003.0
	var d := _h(xi + 1, 3, yi + 1) / 1000003.0
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)


static func _coluna_da_serra(m: Dictionary, k: Vector2i, y0: int, n: int) -> void:
	if n <= 0:
		return
	for dy in range(1, n + 1):
		var y := y0 + dy
		var h := _h(k.x, y, k.y) % 100
		var id := PEDRA
		if h < 12:
			id = TIJOLO
		elif h < 20:
			id = ESCURA
		elif h < 26:
			id = ARDOSIA
		elif h < 28:
			id = CARVAO
		elif h < 30:
			id = FERRITE
		elif h == 30:
			id = CRISTAL_DOURADO
		elif y % 6 == 0:
			id = ARDOSIA
		m[Vector3i(k.x, y, k.y)] = id
	var cima := Vector3i(k.x, y0 + n, k.y)
	var h2 := _h(k.x, 77, k.y) % 100
	if n <= 9 and h2 < 60:
		m[cima] = GRAMA
		if h2 < 1:
			_pinheiro(m, cima + Vector3i.UP, 4 + h2)
		elif h2 < 5:
			m[cima + Vector3i.UP] = FLORIDAS
	elif h2 < 1:
		_cristais(m, cima + Vector3i.UP, h2)
	elif h2 < 3:
		m[cima + Vector3i.UP] = LANTERNA


## Pinheiro: tronco e copa em cone de folhas.
static func _pinheiro(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dy in range(altura):
		m[base + Vector3i(0, dy, 0)] = TRONCO
	for dy in range(2, altura + 2):
		var raio := clampi((altura + 1 - dy) / 2 + (1 if dy % 2 == 0 else 0), 0, 2)
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				var p := base + Vector3i(dx, dy, dz)
				if not m.has(p):
					m[p] = FOLHAS
	m[base + Vector3i(0, altura + 2, 0)] = FOLHAS


## Cacho de cristais (ametista, rosa e minério dourado), de 1 a 3 de altura.
static func _cristais(m: Dictionary, base: Vector3i, h: int) -> void:
	var ids: Array[int] = [CRISTAL_AMETISTA, CRISTAL_ROSA, CRISTAL_AMETISTA]
	var id := ids[h % 3]
	m[base] = id
	m[base + Vector3i.UP] = id
	if h % 2 == 0:
		m[base + Vector3i(1, 0, 0)] = id
		m[base + Vector3i(1, 1, 0)] = id
		m[base + Vector3i(1, 2, 0)] = id
	if h == 1:
		m[base + Vector3i(0, 0, 1)] = CRISTAL_DOURADO


static func cascatas(m: Dictionary) -> void:
	for c: Array in CASCATAS:
		_cascata(m, c)


static func _cascata(m: Dictionary, c: Array) -> void:
	var dir := Vector2i(int(c[2]), int(c[3]))
	var lado := Vector2i(absi(dir.y), absi(dir.x))
	var largura := int(c[5])
	var anterior: Array[int] = []
	var fim := Vector2i.ZERO
	for i in range(int(c[4])):
		var k := Vector2i(int(c[0]), int(c[1])) + dir * i
		for w in range(largura):
			var q := k + lado * w
			var topo := _topo(m, q.x, q.y)
			if i > 0 and topo > anterior[w]:
				for y in range(anterior[w] + 1, topo + 1):
					m.erase(Vector3i(q.x, y, q.y))
				topo = anterior[w]
			elif i > 0 and topo < anterior[w]:
				for y in range(topo + 1, anterior[w] + 1):
					m[Vector3i(q.x, y, q.y)] = CASCATA
			if topo > 0:
				m[Vector3i(q.x, topo, q.y)] = AGUA if i == 0 else CASCATA
			if i > 0 and topo == 0:
				topo = anterior[w]
			if w < anterior.size():
				anterior[w] = topo
			else:
				anterior.append(topo)
		fim = k
	## Poça no pé da queda.
	var base := _topo(m, fim.x, fim.y)
	for dx in range(-2, 4):
		for dz in range(-2, 4):
			var p := Vector3i(fim.x + dx, base, fim.y + dz)
			if m.has(p) and not m.has(p + Vector3i.UP):
				m[p] = AGUA


# --- interiores ---------------------------------------------------------------------


## Interiores: piso xadrez de pedra no hall, recepção, corredor e portal
## (prancha, "Entrada"), pilares de rocha com cristais e lustres de correntes
## no hall, arena de pedreira com piso de arenito, cristais e correntes.
static func interiores(c: Dictionary, m: Dictionary, e: int) -> void:
	var xadrez := ["hall", "recepcao", "corredor", "portal"]
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		var r := GinasioMonumental.ret(a).grow(-1)
		if xadrez.has(tipo):
			for x in range(r.position.x, r.end.x):
				for z in range(r.position.y, r.end.y):
					var p := Vector3i(x, e, z)
					if m.get(p, 0) == CLARA:
						m[p] = PEDRA if (x / 2 + z / 2) % 2 == 0 else ESCURA
		match tipo:
			"hall":
				_hall(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"vestiario", "recepcao", "loja":
				_lustres(m, e, r, 14)


static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	## Pilares de rocha com cristais junto às paredes laterais.
	for z in range(r.position.y + 6, r.end.y - 3, 8):
		for lado: int in [r.position.x + 3, r.end.x - 4]:
			_pilar_de_rocha(m, Vector3i(lado, e + 1, z))
	_lustres(m, e, r.grow(-1), 18)


## Monte de rochas de 3 x 3 (altura 2 a 3) com cristais no topo.
static func _pilar_de_rocha(m: Dictionary, base: Vector3i) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var n := 2 if (absi(dx) + absi(dz)) >= 2 else 3
			for dy in range(n):
				var p := base + Vector3i(dx, dy, dz)
				if m.has(p):
					return
			for dy in range(n):
				var id := ESTRATOS[(dy + _h(base.x + dx, 1, base.z + dz)) % ESTRATOS.size()]
				m[base + Vector3i(dx, dy, dz)] = id
	_cristais(m, base + Vector3i(0, 3, 0), _h(base.x, 2, base.z) % 3)


## Lustres de corrente com lanterna, pendurados do forro de "r" (sem passar por
## cima de nada), a cada 12 blocos.
static func _lustres(m: Dictionary, e: int, r: Rect2i, passo: int) -> void:
	for x in range(r.position.x + 5, r.end.x - 3, passo):
		for z in range(r.position.y + 5, r.end.y - 3, passo):
			var forro := -1
			for y in range(e + 5, GinasioMonumental.ALTURA_MAXIMA):
				if m.has(Vector3i(x, y, z)):
					forro = y
					break
			if forro < e + 9:
				continue
			var n := 3 + _h(x, 12, z) % 3
			for k in range(1, n + 1):
				var p := Vector3i(x, forro - k, z)
				if m.has(p):
					break
				m[p] = CORRENTE if k < n else LANTERNA


static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			if CORES_EMBLEMA.has(int(m.get(p, 0))):
				continue
			var borda := (
				x == campo.position.x
				or x == campo.end.x - 1
				or z == campo.position.y
				or z == campo.end.y - 1
			)
			if borda:
				m[p] = ESCURA
			else:
				m[p] = PEDRA if (x / 4 + z / 4) % 2 == 0 else TIJOLO
	## Cristais nos cantos do campo e correntes com lanterna no forro.
	for cx: int in [campo.position.x - 2, campo.end.x + 1]:
		for cz: int in [campo.position.y - 1, campo.end.y]:
			var base := Vector3i(cx, e + 1, cz)
			if not m.has(base) and not m.has(base + Vector3i.UP):
				_cristais(m, base, (cx + cz) % 3)
	var r := GinasioMonumental.ret(a)
	_lustres(m, e, r.grow(-2), 11)


# --- torres --------------------------------------------------------------------------


## Cristais e lanternas nos cantos das coroas das torres e um friso de pedra
## escura sob as ameias.
static func ornamentos_das_torres(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if tipo != "torre" and tipo != "torre_monumental":
			continue
		var r := GinasioMonumental.ret(a)
		var cx := r.position.x + r.size.x / 2
		var cz := r.position.y + r.size.y / 2
		var topo := _topo(m, cx, cz)
		for dx: int in [-1, 1]:
			for dz: int in [-1, 1]:
				var base := Vector3i(
					cx + dx * (r.size.x / 2 + 1), topo, cz + dz * (r.size.y / 2 + 1)
				)
				var y := _topo(m, base.x, base.z)
				if y > e:
					_cristais(m, Vector3i(base.x, y + 1, base.z), (dx + dz + 2) % 3)


# --- percurso M3 (a pedreira) --------------------------------------------------------


## Percurso M3 (só blocos): as duas etapas do traçado (antes e depois da
## divisória). Etapa 1: galerias de rocha (labirinto) com socalcos de 2 em 2
## de altura (só escadas os sobem) até o deck do Alpinista e uma passarela de
## pedra com correntes até a escada que desce ao portão 2. Etapa 2: plataformas
## de pedra penduradas por correntes até o mirante (baú) e a descida ao portão 3.
## As faixas dos móveis do traçado ficam livres.
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g: Dictionary = {}
	_semente = 9091
	_etapa_1(g)
	_etapa_2(g)
	var pontes: Array = []
	## Passarela do deck (nível 6) até a escada do recanto do portão 2.
	pontes.append([Rect2i(15, 111, 18, 4), 6])
	_construir(m, e, g, pontes)
	_correntes_e_lanternas(m, e, g)
	_enfeites_do_percurso(m, e, g)


static func _limpar_percurso(m: Dictionary, e: int) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			var parede := z == PZ0 or z == PZ1
			for y in range(e + 1, e + ALTURA_LIVRE + 1):
				if parede and y > e + 5:
					continue
				m.erase(Vector3i(x, y, z))
			m[Vector3i(x, e - 1, z)] = TERRA
			m[Vector3i(x, e, z)] = PEDRA if _h(x, 0, z) % 5 else ESCURA


## Labirinto perfeito (busca em profundidade, semente fixa) de w x h células de
## 2 x 2 com paredes de 1 entre elas, a partir de (x0, z0); "reservadas"
## (células) ficam de fora e continuam parede.
static func _labirinto(g: Dictionary, x0: int, z0: int, w: int, h: int, reservadas: Rect2i) -> void:
	for x in range(x0, x0 + 3 * w + 1):
		for z in range(z0, z0 + 3 * h + 1):
			g[Vector2i(x, z)] = ROCHA_BAIXA
	var visitadas: Dictionary = {}
	var inicio := Vector2i(1, 0)
	var pilha: Array[Vector2i] = [inicio]
	visitadas[inicio] = true
	_abrir_celula(g, x0, z0, inicio)
	while not pilha.is_empty():
		var atual: Vector2i = pilha.back()
		var vizinhas: Array[Vector2i] = []
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var n := atual + d
			if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h:
				continue
			if visitadas.has(n) or reservadas.has_point(n):
				continue
			vizinhas.append(n)
		if vizinhas.is_empty():
			pilha.pop_back()
			continue
		var prox := vizinhas[_sorteio(vizinhas.size())]
		visitadas[prox] = true
		_abrir_celula(g, x0, z0, prox)
		var d := prox - atual
		var px := x0 + 3 * atual.x + 1
		var pz := z0 + 3 * atual.y + 1
		for k in range(2):
			if d.x != 0:
				g[Vector2i(px + (2 if d.x > 0 else -1), pz + k)] = 0
			else:
				g[Vector2i(px + k, pz + (2 if d.y > 0 else -1))] = 0
		pilha.append(prox)


static func _abrir_celula(g: Dictionary, x0: int, z0: int, c: Vector2i) -> void:
	for dx in range(2):
		for dz in range(2):
			g[Vector2i(x0 + 3 * c.x + 1 + dx, z0 + 3 * c.y + 1 + dz)] = 0


static func _sorteio(n: int) -> int:
	_semente = (_semente * 1103515245 + 12345) & 0x7fffffff
	return (_semente >> 8) % n


static func _faixa(g: Dictionary, x0: int, x1: int, z0: int, z1: int, codigo: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			g[Vector2i(x, z)] = codigo


## Etapa 1 (x 3..33): entrada pelo portão 1 (x 6..10, z 96); galerias de rocha;
## socalcos em x 7..17, z 107..120 (níveis 2, 4 e 6 = deck do Alpinista em
## x 10..14, z 110..115); recanto do portão 2 (x 34, z 101..104) cercado por
## rocha alta, alcançado só pela passarela e pela escada; lago de pedreira.
static func _etapa_1(g: Dictionary) -> void:
	_labirinto(g, 3, 97, 8, 16, Rect2i(1, 3, 4, 5))
	_faixa(g, 3, 33, 146, 146, ROCHA_BAIXA)
	_faixa(g, 6, 10, 97, 97, 0)  ## portão 1
	## Socalcos: cada um sobe 2 (só a escada de 1 em 1 passa de um ao outro).
	_faixa(g, 7, 16, 107, 120, 2)
	_faixa(g, 8, 14, 108, 116, 4)
	_faixa(g, 10, 14, 110, 115, DECK + 6)
	_faixa(g, 17, 17, 119, 120, 1)  ## 1º degrau, do chão ao socalco 1
	_faixa(g, 9, 10, 117, 117, 3)  ## degrau do socalco 1 ao 2
	_faixa(g, 10, 11, 109, 109, 5)  ## degrau do socalco 2 ao deck
	_faixa(g, 18, 18, 119, 120, 0)  ## saída das galerias para a escada
	## Recanto do portão 2: rocha alta em x 28; piso; escada de 1 a 5.
	_faixa(g, 28, 28, 97, 111, ROCHA_ALTA)
	_faixa(g, 29, 33, 97, 106, 0)
	for k in range(5):
		_faixa(g, 29, 33, 107 + k, 107 + k, k + 1)
	## Lago de pedreira com a cachoeira do fundo (faixa do móvel do traçado).
	_faixa(g, 28, 33, 112, 145, ROCHA_BAIXA)
	_faixa(g, 29, 32, 114, 144, POCO)


## Etapa 2 (x 35..66): entrada pelo portão 2 (x 35, z 101..104); plataformas
## de pedra penduradas (vão de 1 entre elas, subindo de 1 em 1) até o mirante
## (nível 6, baú em 57, 111); escada de descida a leste até o piso do portão 3
## (x 67, z 112..115).
static func _etapa_2(g: Dictionary) -> void:
	## Vão: o piso do meio da etapa 2 é um fosso de 2 de profundidade; só as
	## plataformas penduradas (e a descida do mirante) o atravessam. Quem cai
	## volta pelos degraus de 1 em 1 junto ao piso da entrada (x 39).
	_faixa(g, 40, 64, 97, 146, FOSSO)
	_faixa(g, 39, 39, 100, 104, DEGRAU_FOSSO)
	for p: Array in PLATAFORMAS:
		_faixa(g, int(p[0]), int(p[1]), int(p[2]), int(p[3]), PENDURADA + int(p[4]))
	## Descida do mirante: níveis 5 a 1 em x 60..64, z 109..113.
	for k in range(5):
		_faixa(g, 60 + k, 60 + k, 109, 113, 5 - k)
	## Poços no fundo do vão.
	_faixa(g, 43, 47, 130, 135, POCO_FOSSO)
	_faixa(g, 55, 59, 120, 124, POCO_FOSSO)


static func _construir(m: Dictionary, e: int, g: Dictionary, pontes: Array) -> void:
	for k: Vector2i in g:
		var codigo: int = g[k]
		var x := k.x
		var z := k.y
		if codigo == ROCHA_BAIXA or codigo == ROCHA_ALTA:
			var topo := 4 if codigo == ROCHA_BAIXA else 9
			for y in range(e + 1, e + topo + 1):
				m[Vector3i(x, y, z)] = _pedra_da_galeria(x, y, z)
		elif codigo == POCO:
			m[Vector3i(x, e - 1, z)] = PEDRA
			m[Vector3i(x, e, z)] = AGUA
		elif codigo == FOSSO or codigo == POCO_FOSSO:
			_cavar(m, e, x, z, codigo == POCO_FOSSO)
		elif codigo == DEGRAU_FOSSO:
			m.erase(Vector3i(x, e, z))
			m[Vector3i(x, e - 1, z)] = PEDRA
		elif codigo >= PENDURADA:
			_cavar(m, e, x, z, false)
			m[Vector3i(x, e + codigo - PENDURADA, z)] = PEDRA if (x + z) % 3 else ESCURA
		elif codigo >= DECK:
			for y in range(e + 1, e + codigo - DECK):
				m[Vector3i(x, y, z)] = PEDRA
			m[Vector3i(x, e + codigo - DECK, z)] = TIJOLO if (x + z) % 2 == 0 else CLARA
		elif codigo > 0:
			## Na etapa 2 as escadas nascem do fundo do vão.
			for y in range(e - 2 if x >= 40 and x <= 64 else e + 1, e + codigo):
				m[Vector3i(x, y, z)] = ESTRATOS[y % ESTRATOS.size()]
			m[Vector3i(x, e + codigo, z)] = PEDRA if (x + z) % 4 else TIJOLO
	for p: Array in pontes:
		var r: Rect2i = p[0]
		var y := e + int(p[1])
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				## O degrau do recanto (x 29.., z 111) fica livre: a escada desce dali.
				if x >= 29 and z == r.position.y:
					continue
				m[Vector3i(x, y, z)] = TIJOLO if (x + z) % 5 else ESCURA
				## Mureta de pedra nas bordas da passarela.
				if z == r.end.y - 1 or (z == r.position.y and x < 29):
					m[Vector3i(x, y + 1, z)] = ESCURA


## Coluna do vão: fundo de pedra 2 abaixo do piso (com água rasa se "agua").
static func _cavar(m: Dictionary, e: int, x: int, z: int, agua: bool) -> void:
	m[Vector3i(x, e - 2, z)] = PEDRA
	if agua:
		m[Vector3i(x, e - 1, z)] = AGUA
	else:
		m.erase(Vector3i(x, e - 1, z))
	m.erase(Vector3i(x, e, z))


static func _pedra_da_galeria(x: int, y: int, z: int) -> int:
	var h := _h(x, y, z) % 100
	if h < 4:
		return CARVAO
	if h < 7:
		return FERRITE
	if h < 8:
		return CRISTAL_DOURADO
	if h < 30:
		return ESCURA
	if h < 45:
		return ARDOSIA
	return PEDRA if (y % 2) else TIJOLO


## Correntes das plataformas e da passarela até o forro, lanternas penduradas e
## cristais nas bordas do mirante e do deck.
static func _correntes_e_lanternas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for p: Array in PLATAFORMAS:
		var y := e + int(p[4])
		for x: int in [int(p[0]), int(p[1])]:
			for z: int in [int(p[2]), int(p[3])]:
				for yy in range(y + 1, forro + 1):
					m[Vector3i(x, yy, z)] = CORRENTE
		if int(p[4]) < 6:
			var mx := (int(p[0]) + int(p[1])) / 2
			var mz := (int(p[2]) + int(p[3])) / 2
			for yy in range(y + 5, forro + 1):
				m[Vector3i(mx, yy, mz)] = CORRENTE
			m[Vector3i(mx, y + 4, mz)] = LANTERNA
	## Mirante: baú em (57, 111); cristais nos cantos e lanternas.
	var y6 := e + 6
	for cnt: Vector2i in [
		Vector2i(52, 108), Vector2i(59, 108), Vector2i(52, 114), Vector2i(59, 114)
	]:
		for yy in range(y6 + 1, forro + 1):
			m[Vector3i(cnt.x, yy, cnt.y)] = CORRENTE
		_cristais(
			m,
			Vector3i(
				cnt.x + (1 if cnt.x == 52 else -1), y6 + 1, cnt.y + (1 if cnt.y == 108 else -1)
			),
			(cnt.x + cnt.y) % 3
		)
	## Passarela: correntes do forro a cada 4.
	for x in range(16, 32, 4):
		for z: int in [111, 114]:
			for yy in range(e + 8, forro + 1):
				if not m.has(Vector3i(x, yy, z)):
					m[Vector3i(x, yy, z)] = CORRENTE
	## Lanternas penduradas do forro sobre o piso livre.
	for x in range(7, PX1, 8):
		for z in range(102, PZ1, 8):
			if g.get(Vector2i(x, z), 0) != 0:
				continue
			var livre := true
			for yy in range(forro - 4, forro + 1):
				livre = livre and not m.has(Vector3i(x, yy, z))
			if not livre:
				continue
			for yy in range(forro - 2, forro + 1):
				m[Vector3i(x, yy, z)] = CORRENTE
			m[Vector3i(x, forro - 3, z)] = LANTERNA


## Cachoeiras de parede e cristais do percurso, estalagmites no vão da etapa 2.
static func _enfeites_do_percurso(m: Dictionary, e: int, g: Dictionary) -> void:
	## Cachoeiras descendo pela parede de fundo da etapa 2 até os poços.
	for x: int in [44, 45, 46]:
		for y in range(e - 1, e + ALTURA_LIVRE - 4):
			m[Vector3i(x, y, PZ1 - 1)] = CASCATA
	for z: int in [121, 122, 123]:
		for y in range(e + 1, e + ALTURA_LIVRE - 4):
			m[Vector3i(PX1, y, z)] = CASCATA
	## Cachoeira do lago da etapa 1, na parede de fundo.
	for x: int in [30, 31]:
		for y in range(e + 1, e + ALTURA_LIVRE - 4):
			m[Vector3i(x, y, PZ1 - 1)] = CASCATA
	## Estalagmites e cristais no fundo do vão da etapa 2 (nunca sob as
	## plataformas nem na faixa dos degraus de volta).
	for x in range(43, 64, 3):
		for z in range(98, PZ1, 3):
			if _h(x, 21, z) % 100 >= 16 or g.get(Vector2i(x, z), 0) != FOSSO:
				continue
			var p := Vector3i(x, e - 1, z)
			var n := 1 + _h(x, 22, z) % 2
			for dy in range(n):
				m[p + Vector3i(0, dy, 0)] = ESCURA if dy % 2 == 0 else ARDOSIA
			if _h(x, 23, z) % 3 == 0:
				_cristais(m, p + Vector3i(0, n, 0), _h(x, 24, z) % 3)


# --- utilidades ------------------------------------------------------------------------


static func _topo(m: Dictionary, x: int, z: int) -> int:
	for y in range(GinasioMonumental.ALTURA_MAXIMA, -1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return 0


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
