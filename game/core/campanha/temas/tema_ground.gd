extends RefCounted
## Cenografia do Ginásio Terra (Consolidação 2, F-035; SEM prancha: conceito
## próprio no mesmo padrão dos pilotos), chamada por TemaGinasio.cenografia ("auto")
## por cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/ground.json). Mina/pedreira escavada de terra, areia e barro:
##   - emblema de estratos (faixas onduladas de areia, arenito, terra e terra arada)
##     com uma pepita de ouro no centro, no lugar da Poké Bola (cor_do_emblema; o
##     Centro Pokémon fica com a Poké Bola): também no piso da arena, nos
##     estandartes (picareta) e no portal;
##   - fachada: picaretas de blocos ao lado do emblema, duas calhas de areia (cascata
##     de areia com a duna embaixo), vigas de madeira nos cantos, cabrestantes sobre
##     as torres de adobe;
##   - praça: chão de terra, areia e terra arada, dois cabrestantes (torre de madeira
##     com roldana e balde), dunas estratificadas, vagonetes de minério e cactos;
##   - hall, recepção, corredor, loja e vestiário: piso de terra e areia, vigas no
##     forro com lanternas penduradas por correntes, pilhas de minério nos cantos;
##   - percurso M3 (trincheiras e escalada, tudo a pé): o miolo do percurso é uma
##     pedreira em terraços: massas de estratos (terra arada, terra, arenito, areia e
##     barro, com veios de carvão e ouro) cortadas por trincheiras de 3 de largura,
##     com vigas de madeira cruzando a cada 6 blocos, lanternas nas paredes,
##     trilhos e dormentes, escadas de tábua de 5 degraus até a plataforma do Lucas e
##     a do baú (altura 6), três ramais sem saída com vagonetes; por cima das massas,
##     cactos, torres de adobe e cabrestantes; no forro, estalactites e lanternas;
##   - arena: campo em xadrez de terra arada e areia, morros de estratos nos cantos,
##     vagonetes de minério nas arquibancadas e estalactites no forro;
##   - portal do mundo de teste: um vagonete cheio sobre cada torre da guarita e um
##     diamante de ouro flutuando sobre o arco.
## Sem tochas: a luz é "assada" nos blocos (lanterna), para não passar do limite de
## luzes da Web. Coordenadas: as do mapa da planta (x, z do traçado; y já com a
## elevação no prédio, y 0 = praça fora dele). Puro e determinístico.

const AR: int = 0
const GRAMA: int = 1
const TERRA: int = 2
const AREIA: int = 6
const CARVAO: int = 10
## Barro = Lã Laranja (terracota): o bloco 11 é minério de ferrite, de pedra azulada.
const BARRO: int = 85
const OURO: int = 12
const ARADA: int = 22
const CLARA: int = 32
const ESCURA: int = 33
const BRANCO_ANTIGO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const CORRENTE: int = 48
const MATO: int = 74
const ARENITO: int = 76
const LA_VERDE: int = 87
const TABUAS: int = 112
const CERCA: int = 30

## Altura máxima de uma coluna de cenografia (ALTURA_MAXIMA do monumental).
const Y_MAXIMO: int = 41

## Percurso do traçado: interior x 3..66, z 97..146; divisória em x 34; forro a
## y + 18 (último bloco livre).
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Nível das plataformas do Lucas e do baú (altura 8 sobre a praça, piso em 2).
const NIVEL_CAMARA: int = 6
## Altura das paredes da trincheira acima do piso dela.
const PAREDE: int = 5
## Plataformas do Lucas e do baú: [x0, z0, x1, z1].
const CAMARAS_ALTAS: Array[Rect2i] = [Rect2i(9, 108, 8, 12), Rect2i(54, 105, 5, 9)]
## Medalhões de estratos no piso (largadas e portões): [x, z, raio].
const PADS: Array = [[8, 99, 2], [37, 102, 2], [63, 113, 2], [32, 103, 2]]

## Picareta de blocos (9 x 8): S cabeça de carvão, H cabo de madeira.
const PICARETA: PackedStringArray = [
	"..SSSSS..",
	".SS.H.SS.",
	"SS..H..SS",
	"S...H...S",
	"....H....",
	"....H....",
	"....H....",
	"....H....",
]

# --- emblema de estratos --------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida. Faixas
## onduladas de terra (areia no alto, terra arada embaixo), contorno de carvão e
## uma pepita de ouro (losango) no centro.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio >= 4 and d > raio - 0.5:
		return CARVAO
	if raio >= 3 and absi(u) + absi(v) <= maxi(1, roundi(raio * 0.4)):
		return OURO
	return estrato_do_emblema(u, v, raio)


## Cor da faixa do emblema no ponto (u, v): 4 faixas com borda ondulada.
static func estrato_do_emblema(u: int, v: int, raio: int) -> int:
	var f := float(v + raio) / float(2 * raio + 1) + 0.07 * sin(float(u) * 0.9)
	if f < 0.25:
		return AREIA
	if f < 0.5:
		return ARENITO
	return TERRA if f < 0.75 else ARADA


# --- utilidades -----------------------------------------------------------------


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003


## Topo ocupado da coluna (x, z) a partir de y0 (-1 = vazia).
static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _livre(m: Dictionary, x: int, z: int, y0: int, y1: int, raio: int = 0) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for y in range(y0, y1 + 1):
				if m.has(Vector3i(x + dx, y, z + dz)):
					return false
	return true


static func _por(m: Dictionary, x: int, y: int, z: int, id: int) -> void:
	if y >= 0 and y <= Y_MAXIMO and not m.has(Vector3i(x, y, z)):
		m[Vector3i(x, y, z)] = id


## Cor do estrato no bloco (x, y, z) de uma massa que nasce no piso "e": camadas de
## terra arada, terra, arenito, areia e barro, onduladas, com veios de carvão e ouro.
static func estrato(x: int, y: int, z: int, e: int) -> int:
	var rel := y - e + ((x / 5 + z / 6) % 2)
	var h := _h(x, y, z)
	if rel >= 1 and h % 53 == 0:
		return OURO
	if rel >= 1 and rel <= 3 and h % 17 == 0:
		return CARVAO
	match rel:
		0, 1:
			return ARADA
		2, 6:
			return TERRA
		3, 7:
			return ARENITO
		4, 8:
			return AREIA
		5:
			return BARRO
	return TERRA


## Chão de terra de superfície (praça, topo dos morros): areia, terra e terra arada em
## manchas de 3 x 3, com um mato de grama escura de vez em quando.
static func chao_de_terra(x: int, z: int) -> int:
	var n := _h(x / 3, 1, z / 3) % 11
	if n < 3:
		return AREIA
	if n == 3 or n == 4:
		return ARADA
	if n == 5 and _h(x, 2, z) % 3 == 0:
		return MATO
	return TERRA


# --- peças: cabrestante, vagonete, duna, cacto ----------------------------------


## Cabrestante (torre de madeira da mina): quatro prumos nos cantos de um quadrado de
## 3 x 3, travessas no alto, roldana (anel de carvão) sobre as travessas e balde de
## barro pendurado por corrente. Sobe de y0 a y0 + alt.
static func cabrestante(m: Dictionary, cx: int, y0: int, cz: int, alt: int) -> void:
	for dx: int in [-1, 1]:
		for dz: int in [-1, 1]:
			for k in range(alt):
				_por(m, cx + dx, y0 + k, cz + dz, MADEIRA)
	for d in range(-1, 2):
		_por(m, cx + d, y0 + alt, cz - 1, MADEIRA)
		_por(m, cx + d, y0 + alt, cz + 1, MADEIRA)
		_por(m, cx - 1, y0 + alt, cz + d, MADEIRA)
		_por(m, cx + 1, y0 + alt, cz + d, MADEIRA)
	## Roldana no plano z: anel 3 x 3 de carvão, vazado no meio, sobre as travessas.
	for dx in range(-1, 2):
		for dy in range(1, 4):
			if dx != 0 or dy != 2:
				_por(m, cx + dx, y0 + alt + dy - 1, cz, CARVAO)
	_por(m, cx, y0 + alt + 3, cz, LANTERNA)
	for k in range(1, 4):
		_por(m, cx, y0 + alt - k, cz, CORRENTE)
	_por(m, cx, y0 + alt - 4, cz, BARRO)


## Vagonete cheio de minério (3 x 3 x 3): caixa de barro com carvão e um monte de
## ouro.
static func vagonete(m: Dictionary, cx: int, y0: int, cz: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var borda := absi(dx) == 1 or absi(dz) == 1
			_por(m, cx + dx, y0, cz + dz, BARRO if borda else CARVAO)
			if borda:
				_por(m, cx + dx, y0 + 1, cz + dz, BARRO)
	_por(m, cx, y0 + 1, cz, CARVAO)
	_por(m, cx, y0 + 2, cz, OURO)
	_por(m, cx + 1, y0 + 2, cz, CARVAO)
	_por(m, cx - 1, y0 + 2, cz + 1, OURO if _h(cx, y0, cz) % 2 == 0 else CARVAO)


## Caixote de minério (1 x 1 x 3): barro, barro e uma carga de carvão ou ouro.
static func caixote(m: Dictionary, x: int, y0: int, z: int) -> void:
	_por(m, x, y0, z, BARRO)
	_por(m, x, y0 + 1, z, BARRO)
	_por(m, x, y0 + 2, z, OURO if _h(x, y0, z) % 5 == 0 else CARVAO)


## Duna estratificada: monte de raio "raio" e altura "alt" com as camadas de estrato
## (a casca de cima é areia), a partir de y0.
static func duna(m: Dictionary, cx: int, cz: int, y0: int, raio: int, alt: int) -> void:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			var d2 := float(dx * dx + dz * dz) / float(raio * raio + 1)
			var h := roundi(float(alt) * (1.0 - d2))
			for k in range(h):
				var y := y0 + k
				_por(
					m,
					cx + dx,
					y,
					cz + dz,
					AREIA if k == h - 1 else estrato(cx + dx, y, cz + dz, y0)
				)


## Cacto: coluna de lã verde de "alt" blocos com um braço.
static func cacto(m: Dictionary, x: int, y0: int, z: int, alt: int) -> void:
	for k in range(alt):
		_por(m, x, y0 + k, z, LA_VERDE)
	if alt >= 3:
		var dx := 1 if _h(x, y0, z) % 2 == 0 else -1
		_por(m, x + dx, y0 + alt / 2, z, LA_VERDE)
		_por(m, x + dx, y0 + alt / 2 + 1, z, LA_VERDE)


## Cacto só em chão de terra, areia, terra arada ou mato (e sem nada em cima).
static func _cacto_no_chao(m: Dictionary, x: int, y_chao: int, z: int, alt: int) -> void:
	var chao := int(m.get(Vector3i(x, y_chao, z), 0))
	if chao in [TERRA, AREIA, ARADA, MATO] and not m.has(Vector3i(x, y_chao + 1, z)):
		cacto(m, x, y_chao + 1, z, alt)


## Estalactite: cone de terra e arenito pendurado de y_alto para baixo.
static func estalactite(m: Dictionary, x: int, y_alto: int, z: int, comprimento: int) -> void:
	for k in range(comprimento):
		_por(m, x, y_alto - k, z, ARENITO if k % 2 == 0 else TERRA)
	if comprimento >= 4:
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			_por(m, x + d.x, y_alto, z + d.y, TERRA)


## Pilha de minério (cone pequeno de carvão com barro e uma pepita de ouro).
static func pilha(m: Dictionary, cx: int, y0: int, cz: int) -> void:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			var d := Vector2(dx, dz).length()
			if d > 2.2:
				continue
			_por(m, cx + dx, y0, cz + dz, CARVAO if (dx + dz) % 2 == 0 else BARRO)
			if d <= 1.2:
				_por(m, cx + dx, y0 + 1, cz + dz, CARVAO)
	_por(m, cx, y0 + 2, cz, OURO)


## Poste de luz: pedestal de madeira escura com a lanterna em cima, só em chão livre.
static func poste_de_luz(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	if not m.has(Vector3i(x, y_piso, z)) or m.has(Vector3i(x, y_piso + 1, z)):
		return
	m[Vector3i(x, y_piso + 1, z)] = MADEIRA
	m[Vector3i(x, y_piso + 2, z)] = MADEIRA
	m[Vector3i(x, y_piso + 3, z)] = LANTERNA


## Poste de madeira com lanterna em cima, "alt" blocos de altura.
static func poste(m: Dictionary, x: int, y_piso: int, z: int, alt: int) -> void:
	for k in range(1, alt + 1):
		_por(m, x, y_piso + k, z, MADEIRA)
	_por(m, x, y_piso + alt + 1, z, LANTERNA)


# --- cenografia -----------------------------------------------------------------


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"praca":
				_praca(a, m)
			"patio":
				_patio(a, m, e)
			"hall":
				_hall(a, m, e)
				_fachada(a, m, e)
			"recepcao", "loja", "corredor", "vestiario":
				_salao(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"portal_zona":
				_peca_do_portal(GinasioMonumental.ret(a), m, e)
	_cabrestantes_das_torres(c, m, e)
	_laterais(c, m, e)


# --- praça ------------------------------------------------------------------------


## Praça (y 0): chão de terra em manchas, calçada central de arenito e areia, postes
## de luz, dois cabrestantes, dunas, vagonetes e cactos.
static func _praca(a: Dictionary, m: Dictionary) -> void:
	var r := GinasioMonumental.ret(a)
	var meio := int((a["mosaico"] as Array)[0])
	var cz := int((a["mosaico"] as Array)[1])
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var p := Vector3i(x, 0, z)
			var id := int(m.get(p, AR))
			if id == GRAMA:
				m[p] = chao_de_terra(x, z)
			elif (id == CLARA or id == ESCURA) and absi(x - meio) <= 6:
				if Vector2(x - meio, z - cz).length() <= 3.5:
					continue
				if absi(x - meio) >= 5:
					m[p] = ARADA
				else:
					m[p] = ARENITO if (x / 2 + z / 2) % 2 == 0 else AREIA
	for z: int in [1, 4, 7]:
		for x: int in [meio - 7, meio + 7]:
			poste_de_luz(m, x, 0, z)
	for x: int in [20, 98]:
		cabrestante(m, x, 1, 5, 9)
		pilha(m, x + (5 if x < 60 else -5), 1, 7)
	for x: int in [8, 33, 85, 111]:
		duna(m, x, 6, 1, 4, 4)
	for x: int in [44, 74]:
		vagonete(m, x, 1, 3)
	for x in range(4, 116, 7):
		if absi(x - meio) < 9 or absi(x - 20) < 5 or absi(x - 98) < 5:
			continue
		var z := 1 + _h(x, 3, 1) % 7
		_cacto_no_chao(m, x, 0, z, 2 + _h(x, 4, z) % 3)
	for x in range(3, 116, 6):
		if absi(x - meio) > 8:
			_por(m, x, 1, 8, CERCA)


## Pátios laterais: o jardim vira terra, areia e terra arada, com cactos, uma pilha
## de minério e um vagonete.
static func _patio(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var t := topo(m, x, z, 0, e + 1)
			if t >= 0 and int(m[Vector3i(x, t, z)]) == GRAMA:
				m[Vector3i(x, t, z)] = chao_de_terra(x, z)
	for x in range(r.position.x + 2, r.end.x - 2, 5):
		for z in range(r.position.y + 14, r.end.y - 2, 6):
			var t := topo(m, x, z, 0, e + 1)
			if t >= 0 and _h(x, 7, z) % 3 == 0:
				_cacto_no_chao(m, x, t, z, 2 + _h(x, 8, z) % 3)
	var cx := r.position.x + r.size.x / 2
	var t0 := topo(m, cx, r.end.y - 6, 0, e + 1)
	if t0 >= 0 and _livre(m, cx, r.end.y - 6, t0 + 1, t0 + 4, 2):
		pilha(m, cx, t0 + 1, r.end.y - 6)
	var t1 := topo(m, cx + 7, r.end.y - 9, 0, e + 1)
	if t1 >= 0 and _livre(m, cx + 7, r.end.y - 9, t1 + 1, t1 + 4, 2):
		vagonete(m, cx + 7, t1 + 1, r.end.y - 9)


# --- fachada ----------------------------------------------------------------------


## Fachada do hall: picaretas de blocos nos dois lados do emblema, duas calhas de
## areia (cascata de areia) com a duna embaixo, vigas de madeira nos cantos e postes
## de luz dos dois lados da porta.
static func _fachada(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y
	var y_topo := topo(m, r.position.x, z, e)
	for x0: int in [r.position.x + 4, r.end.x - 13]:
		for i in range(PICARETA.size()):
			var linha := PICARETA[i]
			for j in range(linha.length()):
				var cor := -1
				match linha[j]:
					"S":
						cor = CARVAO
					"H":
						cor = MADEIRA
				var p := Vector3i(x0 + j, e + 15 - i, z)
				if cor >= 0 and m.has(p):
					m[p] = cor
	for x: int in [r.position.x + 14, r.end.x - 15]:
		_calha_de_areia(m, x, z - 1, e)
	for x: int in [r.position.x, r.end.x - 1]:
		for y in range(e + 1, mini(y_topo, e + 19)):
			if m.has(Vector3i(x, y, z)) and y % 6 != 0:
				m[Vector3i(x, y, z)] = MADEIRA
	var porta: Array = a["porta"]
	for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
		poste_de_luz(m, x, e, z - 1)


## Calha de areia: bica de madeira saindo da parede no alto e uma coluna de areia e
## arenito caindo até o chão, com uma duna pequena na base.
static func _calha_de_areia(m: Dictionary, x: int, z: int, e: int) -> void:
	var chao := topo(m, x, z, 0, e + 2)
	var y_base := chao + 1
	for k in range(3):
		_por(m, x - 1 + k, e + 15, z, MADEIRA)
		_por(m, x - 1 + k, e + 15, z - 1, MADEIRA)
	for y in range(e + 14, y_base - 1, -1):
		_por(m, x, y, z, AREIA if (y / 2) % 2 == 0 else ARENITO)
		_por(m, x, y, z - 1, AREIA if (y / 3) % 2 == 0 else ARENITO)
	var t := topo(m, x, z - 4, 0, 4)
	duna(m, x, z - 4, t + 1, 3, 3)


## Cabrestante sobre cada torre: caule de madeira, travessa, balde pendurado e lanterna.
static func _cabrestantes_das_torres(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if tipo != "torre" and tipo != "torre_monumental":
			continue
		var r := GinasioMonumental.ret(a)
		var cx := r.position.x + r.size.x / 2
		var cz := r.position.y + r.size.y / 2
		var t := topo(m, cx, cz, e, Y_MAXIMO)
		if t < 0:
			continue
		var alt := 6 if tipo == "torre_monumental" else 4
		for k in range(1, alt + 1):
			_por(m, cx, t + k, cz, MADEIRA)
		for dx in range(-1, 2):
			_por(m, cx + dx, t + alt, cz, MADEIRA)
		_por(m, cx + 1, t + alt - 1, cz, CORRENTE)
		_por(m, cx + 1, t + alt - 2, cz, CORRENTE)
		_por(m, cx + 1, t + alt - 3, cz, BARRO)
		_por(m, cx, t + alt + 1, cz, LANTERNA)


## Vigas e cactos nas fachadas laterais (de fora do prédio), fora do Centro Pokémon.
static func _laterais(c: Dictionary, m: Dictionary, e: int) -> void:
	var predio := Rect2i()
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "embasamento":
			predio = GinasioMonumental.ret(a["predio"])
	if predio.size == Vector2i.ZERO:
		return
	var xo := predio.position.x - 1
	var xl := predio.end.x
	for z in range(20, 150, 8):
		for x: int in [xo, xl]:
			if x == xl and z >= 50 and z <= 88:
				continue
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			if t > e + 4:
				for y in range(1, t - 1):
					_por(m, x, y, z, MADEIRA)
				_por(m, x, t - 1, z, LANTERNA if z % 16 == 4 else MADEIRA)
	for z in range(22, 150, 10):
		for x: int in [xo - 1, xl + 1]:
			if x == xl + 1 and z >= 50 and z <= 88:
				continue
			if _h(x, 3, z) % 2 == 0:
				_cacto_no_chao(m, x, 0, z, 2 + _h(x, 5, z) % 3)


# --- salões -----------------------------------------------------------------------


## Piso do hall: corredor central de arenito e areia em listras, laterais em xadrez de
## terra arada e terra; postes de madeira com lanterna junto às paredes, pilhas de
## minério nos cantos, vigas e lanternas no forro.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a).grow(-1)
	var porta: Array = a["porta"]
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != BRANCO_ANTIGO:
				continue
			var no_eixo := x >= int(porta[0]) and x <= int(porta[1])
			if no_eixo:
				m[p] = ARENITO if (x + z) % 4 < 2 else AREIA
			else:
				m[p] = ARADA if (x / 3 + z / 3) % 2 == 0 else TERRA
	var rr := GinasioMonumental.ret(a)
	for z in range(rr.position.y + 5, rr.end.y - 3, 8):
		for x: int in [rr.position.x + 2, rr.end.x - 3]:
			if _livre(m, x, z, e + 1, e + 6):
				poste(m, x, e, z, 3)
	for z: int in [rr.position.y + 3, rr.end.y - 4]:
		for x: int in [rr.position.x + 3, rr.end.x - 4]:
			if _livre(m, x, z, e + 1, e + 4, 2):
				pilha(m, x, e + 1, z)
	_forro(m, rr, e + int(a["altura"]))


## Forro de um salão: vigas de madeira cruzando de lado a lado e lanternas penduradas
## por correntes, só onde há ar embaixo.
static func _forro(m: Dictionary, r: Rect2i, y_forro: int) -> void:
	for z in range(r.position.y + 5, r.end.y - 3, 9):
		for x in range(r.position.x + 1, r.end.x - 1):
			if m.has(Vector3i(x, y_forro + 1, z)):
				_por(m, x, y_forro, z, MADEIRA)
	for x in range(r.position.x + 5, r.end.x - 4, 8):
		for z in range(r.position.y + 5, r.end.y - 3, 9):
			if m.has(Vector3i(x, y_forro, z)) and _livre(m, x, z, y_forro - 3, y_forro - 1):
				m[Vector3i(x, y_forro - 1, z)] = CORRENTE
				m[Vector3i(x, y_forro - 2, z)] = LANTERNA


## Recepção, loja, corredor e vestiário: piso em xadrez de terra arada e terra, tapete
## de arenito e areia no eixo da recepção e do corredor, postes com lanterna nos
## cantos, vigas no forro. Os armários (vermelhos) viram barro pelo tema.
static func _salao(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var tapete := String(a["tipo"]) in ["recepcao", "corredor"]
	var loja := String(a["tipo"]) == "loja"
	var eixo_x := r.position.x + r.size.x / 2
	var eixo_z := r.position.y + r.size.y / 2
	for x in range(r.position.x + 1, r.end.x - 1):
		for z in range(r.position.y + 1, r.end.y - 1):
			var p := Vector3i(x, e, z)
			var atual := int(m.get(p, AR))
			if loja and (atual == BRANCO_ANTIGO or atual == PRETO):
				m[p] = AREIA if atual == BRANCO_ANTIGO else ARADA
				continue
			if atual != CLARA:
				continue
			var no_tapete := false
			if tapete:
				if String(a["tipo"]) == "recepcao":
					no_tapete = absi(x - eixo_x) <= 2
				else:
					no_tapete = absi(z - eixo_z) <= 2
			if no_tapete:
				m[p] = ARENITO if (x + z) % 4 < 2 else AREIA
			else:
				m[p] = ARADA if (x / 3 + z / 3) % 2 == 0 else TERRA
	for x: int in [r.position.x + 2, r.end.x - 3]:
		for z: int in [r.position.y + 2, r.end.y - 3]:
			if _livre(m, x, z, e + 1, e + 5, 1):
				poste(m, x, e, z, 2)
	_forro(m, r, e + int(a.get("altura", 12)))


# --- arena ------------------------------------------------------------------------


## Arena: campo em xadrez de terra arada e areia (o disco do emblema fica como o
## gerador desenhou), morros de estratos nos cantos do campo, caixotes e vagonetes de
## minério nas arquibancadas, estalactites no forro, correntes e lanternas.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var eixo := int(a["eixo"])
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == ESCURA:
				m[p] = ARADA if (x / 3 + z / 3) % 2 == 0 else AREIA
	var forro := e + int(a["altura"])
	var r := GinasioMonumental.ret(a)
	for x in range(r.position.x + 3, r.end.x - 3, 2):
		for z in range(r.position.y + 3, r.end.y - 3, 2):
			var h := _h(x, 6, z)
			var y_alto := forro
			while m.has(Vector3i(x, y_alto, z)) and y_alto > forro - 6:
				y_alto -= 1
			if (
				h % 4 == 0
				and m.has(Vector3i(x, y_alto + 1, z))
				and not m.has(Vector3i(x, y_alto, z))
			):
				estalactite(m, x, y_alto, z, 3 + h % 5)
	for z: int in [160, 170]:
		for dx: int in [-17, 17]:
			if m.has(Vector3i(eixo + dx, forro, z)) or not m.has(Vector3i(eixo + dx, forro + 1, z)):
				continue
			for dy in range(0, 5):
				_por(m, eixo + dx, forro - dy, z, CORRENTE)
			_por(m, eixo + dx, forro - 5, z, LANTERNA)
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y + 1, campo.end.y - 3]:
			if _livre(m, cx, cz, e + 1, e + 8, 3):
				duna(m, cx, cz, e + 1, 3, 5)
				_cacto_no_chao(m, cx, e + 5, cz, 3)
	_minerio_nas_arquibancadas(a, m, e, campo)


## Arquibancadas (dos dois lados do campo): caixotes de minério em alguns assentos,
## para não ficarem iguais às do Normal.
static func _minerio_nas_arquibancadas(a: Dictionary, m: Dictionary, e: int, campo: Rect2i) -> void:
	var r := GinasioMonumental.ret(a)
	for x in range(r.position.x + 1, r.end.x - 1):
		if x >= campo.position.x and x < campo.end.x:
			continue
		for z in range(campo.position.y, campo.end.y):
			if (x * 7 + z * 3) % 9 != 0:
				continue
			var t := topo(m, x, z, e, e + 14)
			if t > e and _livre(m, x, z, t + 1, t + 3):
				caixote(m, x, t + 1, z)


# --- portal do mundo de teste ------------------------------------------------------


## Guarita do portal (PortalZona: torres de 5 x 5 de cada lado do vão): um vagonete
## cheio de minério sobre cada torre e um diamante de ouro flutuando sobre o arco
## (peça própria do tipo).
static func _peca_do_portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO
	var x_esq := r.position.x + PortalZona.GUARITA / 2
	var x_dir := r.position.x + PortalZona.LARGURA - 1 - PortalZona.GUARITA / 2
	for x: int in [x_esq, x_dir]:
		var y0 := e + PortalZona.TOPO_TORRE + 1
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				for y in range(y0, y0 + 8):
					m.erase(Vector3i(x + dx, y, z + dz))
				m[Vector3i(x + dx, y0, z + dz)] = ARENITO if (dx + dz) % 2 == 0 else AREIA
		vagonete(m, x, y0 + 1, z)
	var cx := (x_esq + x_dir) / 2
	var cy := e + PortalZona.TOPO_TORRE + 8
	var raio := (x_dir - x_esq) / 2 - 1
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var n := absi(u) + absi(v)
			if n > raio:
				continue
			if n >= raio - 1:
				m[Vector3i(cx + u, cy + v, z)] = OURO
			else:
				m[Vector3i(cx + u, cy + v, z)] = ARENITO if (u + v) % 2 == 0 else AREIA


# --- percurso M3 --------------------------------------------------------------


## Peças do percurso, em ordem: [x0, z0, x1, z1, nivel, tipo]; tipo 0 = trincheira, 1 =
## plataforma, 2 = degrau da escalada. Tudo que fica fora delas é massa de estratos.
static func pecas() -> Array:
	return [
		## --- 1ª etapa (x 3..33): da entrada (portão 1, x 6..10) até o Lucas e ao portão 2 ---
		[5, 97, 11, 101, 0, 1],  ## largada
		[12, 99, 29, 101, 0, 0],  ## trincheira leste
		[27, 102, 29, 138, 0, 0],  ## trincheira sul (a mais longa)
		[24, 139, 31, 145, 0, 1],  ## praça do canto
		[12, 140, 23, 142, 0, 0],  ## trincheira oeste
		[12, 130, 14, 139, 0, 0],  ## trincheira norte
		[12, 128, 14, 129, 1, 2],  ## escalada ao Lucas (degraus de 2 em 2)
		[12, 126, 14, 127, 2, 2],
		[12, 124, 14, 125, 3, 2],
		[12, 122, 14, 123, 4, 2],
		[12, 120, 14, 121, 5, 2],
		[9, 108, 16, 119, NIVEL_CAMARA, 1],  ## plataforma do Lucas
		[17, 108, 18, 110, 5, 2],  ## descida de volta, para leste
		[19, 108, 20, 110, 4, 2],
		[21, 108, 22, 110, 3, 2],
		[23, 108, 24, 110, 2, 2],
		[25, 108, 26, 110, 1, 2],
		[30, 100, 33, 105, 0, 1],  ## praça do portão 2
		[20, 118, 26, 120, 0, 0],  ## ramal sem saída (vagonete)
		## --- 2ª etapa (x 35..66): do portão 2 ao portão 3 (x 67, z 112..115) ---
		[35, 99, 40, 105, 0, 1],  ## largada
		[41, 102, 52, 104, 0, 0],
		[50, 105, 52, 123, 0, 0],
		[50, 124, 62, 126, 0, 0],
		[60, 113, 62, 123, 0, 0],
		[60, 110, 66, 117, 0, 1],  ## praça do portão 3
		[55, 122, 57, 123, 1, 2],  ## escalada ao baú
		[55, 120, 57, 121, 2, 2],
		[55, 118, 57, 119, 3, 2],
		[55, 116, 57, 117, 4, 2],
		[55, 114, 57, 115, 5, 2],
		[54, 105, 58, 113, NIVEL_CAMARA, 1],  ## plataforma do baú
		[43, 112, 49, 114, 0, 0],  ## ramal sem saída (vagonete)
		[56, 127, 58, 131, 0, 0],  ## ramal sem saída (vagonete)
	]


## Grade do percurso: {Vector2i: [nivel, tipo]}.
static func grade() -> Dictionary:
	var g: Dictionary = {}
	for p: Array in pecas():
		for x in range(int(p[0]), int(p[2]) + 1):
			for z in range(int(p[1]), int(p[3]) + 1):
				var k := Vector2i(x, z)
				## Plataforma vence trincheira onde as duas se tocam.
				if not g.has(k) or int(p[5]) == 1:
					g[k] = [int(p[4]), int(p[5])]
	return g


## Altura (acima de e) do topo da massa na célula (x, z) fora da grade: parede de
## PAREDE blocos acima do piso mais alto a até 3 células, e terraços de 7 x 7 mais
## altos que isso lá longe (a pedreira sobe em degraus para fora das trincheiras).
static func _altura_da_massa(g: Dictionary, x: int, z: int) -> int:
	var parede := -1
	for dx in range(-3, 4):
		for dz in range(-3, 4):
			var q := Vector2i(x + dx, z + dz)
			if g.has(q):
				parede = maxi(parede, int(g[q][0]) + PAREDE)
	return maxi(parede, 6 + (x / 7 + z / 7) % 3)


## Percurso M3: limpa o miolo do traçado do Normal e monta as massas de estratos, as
## trincheiras, as plataformas e a escalada. "e" = elevação do prédio.
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade()
	_massas(m, e, g)
	for k: Vector2i in g:
		_piso(m, e, k, g[k])
	_vigas(m, e, g)
	_luzes_nas_paredes(m, e, g)
	_trilhos(m, e)
	for r: Rect2i in CAMARAS_ALTAS:
		_decorar_plataforma(m, e, r)
	for pad: Array in PADS:
		_medalhao(m, e, int(pad[0]), int(pad[1]), int(pad[2]))
	_vagonetes_dos_ramais(m, e)
	_por_cima_das_massas(m, e, g)
	_forro_do_percurso(m, e, g)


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
			m[Vector3i(x, e - 1, z)] = MADEIRA
			m[Vector3i(x, e, z)] = TERRA


## Massas de estratos: toda célula do percurso fora da grade sobe do piso até a altura
## da massa; o topo é terra, areia, terra arada e mato.
static func _massas(m: Dictionary, e: int, g: Dictionary) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			if g.has(Vector2i(x, z)):
				continue
			var topo_y := e + _altura_da_massa(g, x, z)
			for y in range(e, topo_y):
				m[Vector3i(x, y, z)] = estrato(x, y, z, e)
			m[Vector3i(x, topo_y, z)] = chao_de_terra(x, z)


## Piso (terra e areia; degrau de tábua; plataforma em xadrez de areia e arenito) da
## célula k da grade, sobre o enchimento de estratos.
static func _piso(m: Dictionary, e: int, k: Vector2i, celula: Array) -> void:
	var nivel := int(celula[0])
	var tipo := int(celula[1])
	for y in range(e, e + nivel):
		m[Vector3i(k.x, y, k.y)] = estrato(k.x, y, k.y, e)
	var id := TERRA
	if tipo == 2:
		id = TABUAS
	elif tipo == 1:
		id = AREIA if (k.x / 2 + k.y / 2) % 2 == 0 else ARENITO
	elif (k.x * 5 + k.y * 3) % 7 == 0:
		id = AREIA
	elif (k.x * 3 + k.y * 11) % 13 == 0:
		id = ARADA
	m[Vector3i(k.x, e + nivel, k.y)] = id


## Vigas de madeira: a cada 6 blocos ao longo de uma trincheira, uma travessa cruza
## acima das paredes (a 6 do piso), apoiada em dois prumos embutidos nas paredes, com
## uma lanterna pendurada no meio.
static func _vigas(m: Dictionary, e: int, g: Dictionary) -> void:
	for p: Array in pecas():
		if int(p[5]) != 0:
			continue
		var x0 := int(p[0])
		var z0 := int(p[1])
		var x1 := int(p[2])
		var z1 := int(p[3])
		var y := e + int(p[4])
		if x1 - x0 >= z1 - z0:
			for x in range(x0 + 1, x1):
				if x % 6 != 0 or x == DIVISORIA:
					continue
				if g.has(Vector2i(x, z0 - 1)) or g.has(Vector2i(x, z1 + 1)):
					continue
				_viga(m, y, Vector3i(x, 0, z0), Vector3i(x, 0, z1), true)
		else:
			for z in range(z0 + 1, z1):
				if z % 6 != 0:
					continue
				if g.has(Vector2i(x0 - 1, z)) or g.has(Vector2i(x1 + 1, z)):
					continue
				_viga(m, y, Vector3i(x0, 0, z), Vector3i(x1, 0, z), false)


## Uma viga: travessa em y + 6 de "a" a "b" (a trincheira inteira), prumos nas células
## fora das pontas e lanterna no meio.
static func _viga(m: Dictionary, y_piso: int, a: Vector3i, b: Vector3i, ao_longo_x: bool) -> void:
	var passo := Vector3i(0, 0, 1) if ao_longo_x else Vector3i(1, 0, 0)
	var p := a
	while p != b + passo:
		m[Vector3i(p.x, y_piso + 6, p.z)] = MADEIRA
		p += passo
	for lado: Vector3i in [a - passo, b + passo]:
		for k in range(1, 8):
			m[Vector3i(lado.x, y_piso + k, lado.z)] = MADEIRA
	var meio := (a + b) / 2
	m[Vector3i(meio.x, y_piso + 5, meio.z)] = LANTERNA


## Lanternas embutidas nas paredes das trincheiras (luz assada), a 3 do piso.
static func _luzes_nas_paredes(m: Dictionary, e: int, g: Dictionary) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			var k := Vector2i(x, z)
			if g.has(k) or (x * 7 + z * 5) % 9 != 0:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q := k + d
				if g.has(q) and int(g[q][1]) != 2:
					m[Vector3i(x, e + int(g[q][0]) + 3, z)] = LANTERNA
					break


## Trilhos (pedra escura) e dormentes (madeira) na trincheira sul e na leste.
static func _trilhos(m: Dictionary, e: int) -> void:
	for z in range(102, 139):
		m[Vector3i(27, e, z)] = ESCURA
		m[Vector3i(29, e, z)] = ESCURA
		m[Vector3i(28, e, z)] = MADEIRA if z % 2 == 0 else TERRA
	for x in range(12, 27):
		m[Vector3i(x, e, 99)] = ESCURA
		m[Vector3i(x, e, 101)] = ESCURA
		m[Vector3i(x, e, 100)] = MADEIRA if x % 2 == 0 else TERRA


## Medalhão de estratos no piso (largadas e portões), centrado em (cx, cz).
static func _medalhao(m: Dictionary, e: int, cx: int, cz: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var d := Vector2(u, v).length()
			if d > raio + 0.5:
				continue
			var p := Vector3i(cx + u, e, cz + v)
			if m.has(p):
				m[p] = OURO if d < 0.5 else (AREIA if d <= 1.5 else ARADA)


## Plataforma alta (Lucas e baú): prumo de madeira com lanterna nos quatro cantos.
static func _decorar_plataforma(m: Dictionary, e: int, r: Rect2i) -> void:
	var y := e + NIVEL_CAMARA
	for k: Vector2i in [
		r.position,
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		r.end - Vector2i.ONE
	]:
		poste(m, k.x, y, k.y, 4)


## Vagonete cheio no fim de cada ramal sem saída.
static func _vagonetes_dos_ramais(m: Dictionary, e: int) -> void:
	vagonete(m, 21, e + 1, 119)
	vagonete(m, 44, e + 1, 113)
	vagonete(m, 57, e + 1, 130)


## Nenhuma célula da grade a "folga" blocos de (x, z).
static func _longe_da_grade(g: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return false
	return true


## Por cima das massas (ninguém chega lá): cactos nos topos, torres de adobe e
## cabrestantes nos terraços largos e longe das trincheiras.
static func _por_cima_das_massas(m: Dictionary, e: int, g: Dictionary) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0 + 1, PZ1):
			if g.has(Vector2i(x, z)) or _h(x, 11, z) % 41 != 0:
				continue
			_cacto_no_chao(m, x, topo(m, x, z, e, e + 14), z, 2 + _h(x, 12, z) % 3)
	for a in range(PX0 - 1, PX1, 7):
		for b in range(PZ0 - 1, PZ1, 7):
			var cx := a + 3
			var cz := b + 3
			if cx < PX0 + 2 or cx > PX1 - 2 or cz < PZ0 + 2 or cz > PZ1 - 2:
				continue
			if absi(cx - DIVISORIA) < 4 or not _longe_da_grade(g, cx, cz, 5):
				continue
			var t := topo(m, cx, cz, e, e + 14)
			if _h(a, 13, b) % 2 == 0:
				_torre_de_adobe(m, cx, t + 1, cz)
			else:
				cabrestante(m, cx, t + 1, cz, 6)


## Torre de adobe de 3 x 3 x 5: arenito com porta escura, coroa de madeira e lanterna.
static func _torre_de_adobe(m: Dictionary, cx: int, y0: int, cz: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for k in range(5):
				_por(m, cx + dx, y0 + k, cz + dz, ARENITO if k % 2 == 0 else AREIA)
			if absi(dx) == 1 and absi(dz) == 1:
				_por(m, cx + dx, y0 + 5, cz + dz, MADEIRA)
				_por(m, cx + dx, y0 + 6, cz + dz, MADEIRA)
			else:
				_por(m, cx + dx, y0 + 5, cz + dz, MADEIRA)
	for k in range(1, 3):
		m[Vector3i(cx, y0 + k, cz - 1)] = CARVAO
	_por(m, cx, y0 + 6, cz, LANTERNA)


## Forro do percurso: estalactites de terra e arenito sobre as massas e lanternas
## penduradas por correntes sobre as trincheiras.
static func _forro_do_percurso(m: Dictionary, e: int, g: Dictionary) -> void:
	var y_alto := e + ALTURA_LIVRE
	for x in range(PX0 + 1, PX1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0 + 1, PZ1):
			if not m.has(Vector3i(x, y_alto + 1, z)) or m.has(Vector3i(x, y_alto, z)):
				continue
			var h := _h(x, 14, z)
			if g.has(Vector2i(x, z)):
				if h % 23 == 0:
					for k in range(5):
						_por(m, x, y_alto - k, z, CORRENTE)
					_por(m, x, y_alto - 5, z, LANTERNA)
			elif h % 11 == 0:
				estalactite(m, x, y_alto, z, 3 + h % 4)
