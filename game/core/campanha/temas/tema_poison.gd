extends RefCounted
## Cenografia do Ginásio Venenoso (Consolidação 2, F-024; prancha "Guia Visual
## do Ginásio Venenoso"). Chamada por TemaGinasio.cenografia ("auto") por cima
## do traçado do Normal, antes do remapeamento de materiais do tema
## (data/campanha/temas/poison.json). Mesmo traçado e medidas; o que muda:
##   - emblema de caveira (cor_do_emblema) no lugar da Poké Bola;
##   - laboratório industrial: paredes de pedra escura com musgo, telhados
##     planos com tanques de vidro verde, chaminés e fumaça, tanques gigantes
##     nos pátios, quedas de líquido tóxico nas torres e nas laterais;
##   - mutações: árvores de copa roxa na praça;
##   - hall com piso xadrez lima e roxo, estátuas de caveira e tubos de
##     contenção; arena com tanques nos cantos e correntes com lanternas;
##   - percurso M1, "a câmara dos tanques": o piso é um lago de líquido tóxico
##     (cascata tóxica 104, animada); só passarelas de metal, escadas e decks
##     o atravessam; pisar no líquido devolve à largada da etapa (ajuste do
##     tema, "piso_de_retorno"). Etapa 1: passarelas com vãos de 2 blocos até o
##     deck da Tânia (6 acima do piso) e a ponte alta até o portão 2. Etapa 2:
##     passarelas e pedras de apoio até o mirante do baú e a descida ao portão 3.
## Cuidado: o remapeamento do tema roda DEPOIS; aqui só se põem ids que ele não
## troca (ou os que se quer trocar, como 43 e 37).
## Coordenadas da planta (y 0 = praça; o piso do prédio fica em "elevacao").
## Puro e determinístico.

const TRONCO: int = 4
const CORRENTE: int = 48
const MADEIRA: int = 38
const ESCURA: int = 33
const PRETO: int = 36
const LANTERNA: int = 37
const CLARA: int = 32
const MUSGO: int = 110
const ARDOSIA: int = 82
const TIJOLO: int = 31
const LODO: int = 75
const METAL: int = 78
const OSSO: int = 80
const AMETISTA: int = 81
const LIMA: int = 88
const FAIXA_VERDE: int = 102
const TOXICO: int = 104
const VIDRO_ESTUFA: int = 106
const CHAMA: int = 107

## Cores finais do emblema (poison.json): fundo, caveira, sombra e aro.
const FUNDO: int = PRETO
const CAVEIRA: int = AMETISTA
const SOMBRA: int = LODO
const CORES_EMBLEMA: Array[int] = [PRETO, AMETISTA, LODO, FAIXA_VERDE]

## Caveira do emblema de raio 2 (5 x 5, de cima para baixo).
const PEQUENA: Array[int] = [
	PRETO,
	AMETISTA,
	AMETISTA,
	AMETISTA,
	PRETO,
	AMETISTA,
	PRETO,
	AMETISTA,
	PRETO,
	AMETISTA,
	AMETISTA,
	AMETISTA,
	PRETO,
	AMETISTA,
	AMETISTA,
	PRETO,
	AMETISTA,
	AMETISTA,
	AMETISTA,
	PRETO,
	PRETO,
	AMETISTA,
	PRETO,
	AMETISTA,
	PRETO,
]

## Percurso do traçado: miolo x 3..66, z 97..146; divisória x 34; forro y+19.
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
const CENTRO := Rect2i(81, 51, 36, 36)
const LARGURA_PLANTA: int = 119

## Passarelas e decks do percurso: [x0, x1, z0, z1, nível]. O que não está aqui
## é líquido tóxico (1 abaixo do piso).
const PASSARELAS: Array = [
	## Etapa 1: largada (pátio da porta), passarela com 2 vãos de 2, pátio de
	## baixo da escada, deck da Tânia (nível 6), ponte alta com um vão de 2 e
	## uma pedra de apoio, pátio do alto, pátio do portão 2.
	[4, 12, 97, 101, 0],
	[4, 6, 102, 106, 0],
	[4, 6, 109, 113, 0],
	[4, 6, 116, 121, 0],
	[4, 16, 122, 128, 0],
	[10, 14, 110, 116, 6],
	[15, 19, 111, 113, 6],
	[22, 24, 111, 113, 6],
	[26, 32, 107, 114, 6],
	[29, 33, 97, 101, 0],
	[32, 33, 102, 104, 0],
	## Etapa 2: pátio da entrada, passarela com 2 vãos, pátio do meio,
	## passarelas e pedras até o pátio do pé da escada, mirante (baú, nível 6),
	## descida e pátio do portão 3.
	[35, 40, 98, 106, 0],
	[36, 38, 107, 112, 0],
	[36, 38, 115, 120, 0],
	[36, 38, 123, 126, 0],
	[35, 44, 127, 133, 0],
	[45, 49, 129, 131, 0],
	[51, 53, 129, 131, 0],
	[55, 57, 129, 131, 0],
	[58, 63, 125, 133, 0],
	[52, 62, 120, 124, 0],
	[52, 59, 108, 114, 6],
	[65, 66, 110, 117, 0],
]
## Escadas: [x0, x1, z do 1º degrau, dz, nível do 1º degrau, passos]. Cada degrau
## sobe 1 em relação ao anterior, andando em z no sentido dz.
const ESCADAS: Array = [
	[11, 13, 121, -1, 1, 5],
	[29, 31, 102, 1, 1, 5],
	[54, 56, 119, -1, 1, 5],
]
## Escada que sobe em x (descida do mirante): [z0, z1, x_do_cume, nível_do_cume].
const DESCIDA_MIRANTE: Array = [111, 114, 59, 6]

## Tubos de contenção no lago (3 x 3): [x, z, altura]. Só entram onde nem a
## coluna nem a vizinhança têm passarela.
const TUBOS: Array = [
	[18, 103, 14],
	[24, 101, 9],
	[10, 105, 9],
	[18, 120, 14],
	[27, 120, 9],
	[22, 134, 14],
	[12, 138, 9],
	[30, 138, 14],
	[20, 143, 9],
	[9, 134, 14],
	[44, 100, 14],
	[58, 100, 9],
	[63, 104, 14],
	[47, 112, 9],
	[44, 120, 14],
	[42, 141, 9],
	[52, 141, 14],
	[63, 141, 9],
]
## Quedas de líquido tóxico nas paredes do percurso [x0, x1, z da face de dentro].
const CASCATAS_PERCURSO: Array = [[12, 13, 145], [26, 27, 145], [44, 45, 145], [58, 59, 145]]


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	paredes_de_laboratorio(m, e)
	telhados(m, e)
	patios(m, e)
	torres(c, m, e)
	praca(c, m)
	interiores(c, m, e)


# --- emblema de caveira ---------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_caveira(u, v, raio)


## Cor do emblema no ponto (u, v) do disco de raio "raio" (v para cima): fundo
## escuro, crânio roxo aceso com órbitas, nariz e dentes escuros e a mandíbula
## com sombra. -1 = fora do disco (fica o aro aceso).
static func cor_da_caveira(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio == 2:
		return PEQUENA[(2 - v) * 5 + u + 2]
	var p := Vector2(u, v) / maxf(1.0, raio - 0.8)
	## Crânio: círculo achatado em cima e mandíbula em baixo.
	var cranio := Vector2(p.x, (p.y - 0.18) * 1.1).length() <= 0.74
	var mandibula := p.y <= -0.38 and p.y >= -0.86 and absf(p.x) <= 0.42
	if not cranio and not mandibula:
		return FUNDO
	## Órbitas, nariz e dentes.
	if Vector2(absf(p.x) - 0.33, p.y - 0.12).length() <= 0.2 and p.y > -0.15:
		return FUNDO
	if p.y <= -0.14 and p.y >= -0.34 and absf(p.x) <= 0.1 + (-0.14 - p.y) * 0.5:
		return FUNDO
	if p.y <= -0.52 and p.y >= -0.84 and absi(roundi(p.x * 6.0)) % 2 == 1:
		return FUNDO
	## Sombra: lado de baixo e da direita.
	if p.x * 0.5 - p.y * 0.6 > 0.62:
		return SOMBRA
	return CAVEIRA


# --- paredes de laboratório ------------------------------------------------------


## Pedra escura mista: o tijolo vira pedra escura, ardósia e tijolo com musgo
## (o remapeamento leva o tijolo e a pedra clara ao tom escuro); trepadeiras
## nas cornijas ficam como estão.
static func paredes_de_laboratorio(m: Dictionary, e: int) -> void:
	var novos: Dictionary = {}
	for p: Vector3i in m:
		if p.y <= e or CENTRO.has_point(Vector2i(p.x, p.z)):
			continue
		var id: int = m[p]
		var h := _h(p.x, p.y, p.z) % 100
		if id == TIJOLO:
			if h < 18:
				novos[p] = ARDOSIA
			elif h < 33:
				novos[p] = MUSGO
			elif h < 36:
				novos[p] = PRETO
		elif id == CLARA:
			if h < 20:
				novos[p] = MUSGO
	for p: Vector3i in novos:
		m[p] = novos[p]


# --- telhados --------------------------------------------------------------------


## Telhados planos (tampo de madeira ou de pedra escura): tanques de vidro verde,
## chaminés com fumaça e lanternas, em grade, só onde cabe com folga.
static func telhados(m: Dictionary, e: int) -> void:
	var topo: Dictionary = {}
	for p: Vector3i in m:
		var k := Vector2i(p.x, p.z)
		if p.y > int(topo.get(k, -1)):
			topo[k] = p.y
	var cobertos: Dictionary = {}
	for k: Vector2i in topo:
		var y: int = topo[k]
		var id: int = m[Vector3i(k.x, y, k.y)]
		if y >= e + 10 and (id == MADEIRA or id == ESCURA) and not CENTRO.has_point(k):
			cobertos[k] = y
	var dist := _distancia_da_borda(cobertos)
	for k: Vector2i in cobertos:
		if (k.x - 3) % 7 != 0 or (k.y - 3) % 7 != 0 or int(dist.get(k, 8)) < 3:
			continue
		var y0: int = cobertos[k]
		var livre := true
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var q := Vector2i(k.x + dx, k.y + dz)
				livre = livre and cobertos.get(q, -1) == y0
		if not livre:
			continue
		var h := _h(k.x, y0, k.y) % 100
		if h < 50:
			tanque(m, Vector3i(k.x, y0, k.y), 2, 3 + h % 3)
		elif h < 80:
			chamine(m, Vector3i(k.x, y0, k.y), 6 + h % 4)
		else:
			tanque(m, Vector3i(k.x, y0, k.y), 1, 3)
			m[Vector3i(k.x, y0 + 6, k.y)] = LANTERNA


## Distância (4 vizinhos) até a borda do telhado, até 8.
static func _distancia_da_borda(cobertos: Dictionary) -> Dictionary:
	var dist: Dictionary = {}
	var fronteira: Array[Vector2i] = []
	for k: Vector2i in cobertos:
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not cobertos.has(k + d) or cobertos[k + d] != cobertos[k]:
				dist[k] = 0
				fronteira.append(k)
				break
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
	return dist


## Tanque cilíndrico de vidro verde cheio de líquido tóxico: base preta, costelas
## nos 4 pontos cardeais, tampa preta com lâmpadas roxas. "y0" é o piso (o
## tanque começa em y0 + 1) e "raio" 1 ou 2 (3 x 3 ou 5 x 5 redondo).
static func tanque(m: Dictionary, base: Vector3i, raio: int, altura: int) -> void:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			var d := Vector2(dx, dz).length()
			if d > raio + 0.4:
				continue
			var costela := (dx == 0 or dz == 0) and d > raio - 0.6
			m[base + Vector3i(dx, 1, dz)] = PRETO
			for dy in range(2, altura + 1):
				var id := TOXICO
				if costela:
					id = PRETO
				elif d > raio - 0.6:
					id = VIDRO_ESTUFA
				m[base + Vector3i(dx, dy, dz)] = id
			m[base + Vector3i(dx, altura + 1, dz)] = PRETO
			if costela and raio >= 1 and (dx != 0 or dz != 0):
				m[base + Vector3i(dx, altura + 2, dz)] = AMETISTA


## Chaminé de pedra escura (3 x 3, oca por cima): boca de líquido aceso, anel
## de ametista e fumaça lima subindo em colunas irregulares.
static func chamine(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var centro := dx == 0 and dz == 0
			for dy in range(1, altura):
				m[base + Vector3i(dx, dy, dz)] = (
					PRETO if centro or dy % 4 == 0 else (ARDOSIA if dy % 2 == 0 else ESCURA)
				)
			m[base + Vector3i(dx, altura, dz)] = TOXICO if centro else AMETISTA
	_fumaca(m, base + Vector3i(0, altura + 1, 0))


## Fumaça lima: nuvem de 3 a 5 camadas, larga embaixo (cruz de 5 blocos) e
## afinando para cima, com um bloco solto ao lado.
static func _fumaca(m: Dictionary, base: Vector3i) -> void:
	var n := 3 + _h(base.x, base.y, base.z) % 3
	for dy in range(n):
		var cruz := dy < n - 2
		var lados: Array[Vector3i] = [Vector3i.ZERO]
		if cruz:
			lados.append_array(
				[Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
			)
		for d: Vector3i in lados:
			var p := base + Vector3i(d.x, dy, d.z)
			if not m.has(p):
				m[p] = LIMA
	var solto := base + Vector3i(1 - 2 * (_h(base.x, 9, base.z) % 2), n - 1, 1)
	if not m.has(solto):
		m[solto] = LIMA


# --- pátios, torres e praça --------------------------------------------------------


## Tanques gigantes nos dois pátios da frente (prancha: tanques verdes ao lado do
## caminho) com lanternas nos pés, no lugar das sebes: espelhados em x.
static func patios(m: Dictionary, e: int) -> void:
	var tanques: Array = [[13, 22, 3, 9], [13, 36, 3, 7], [24, 29, 3, 11], [8, 29, 1, 5]]
	for t: Array in tanques:
		for espelho: bool in [false, true]:
			var x := int(t[0])
			if espelho:
				x = LARGURA_PLANTA - 1 - x
			var raio := int(t[2])
			for dx in range(-raio, raio + 1):
				for dz in range(-raio, raio + 1):
					for dy in range(1, int(t[3]) + 4):
						m.erase(Vector3i(x + dx, e + dy, int(t[1]) + dz))
			tanque(m, Vector3i(x, e, int(t[1])), raio, int(t[3]))
			for lado: Vector2i in [Vector2i(raio + 2, 0), Vector2i(-raio - 2, 0)]:
				var q := Vector3i(x + lado.x, e + 1, int(t[1]) + lado.y)
				if not m.has(q):
					m[q] = PRETO
					m[q + Vector3i.UP] = LANTERNA


## Torres monumentais: duas quedas de líquido tóxico na face da frente caindo
## numa bacia; as chaminés das torres pequenas trocam a chama por fumaça.
static func torres(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "torre_monumental":
			continue
		var r := GinasioMonumental.ret(a)
		var z := r.position.y - 1
		for x: int in [r.position.x + 1, r.end.x - 2]:
			queda(m, x, z, e, e + 15)
			m[Vector3i(x, e - 1, z - 1)] = TOXICO
	var chamas: Array[Vector3i] = []
	for p: Vector3i in m:
		if m[p] == CHAMA:
			chamas.append(p)
	for p: Vector3i in chamas:
		m.erase(p)
		_fumaca(m, p)


## Queda de líquido tóxico de y_alto até y_baixo na coluna (x, z), com bacia.
static func queda(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = TOXICO
	m[Vector3i(x, y_baixo - 1, z)] = TOXICO


## Praça: árvores mutantes (tronco e copa de lodo roxo, frutos de ametista) nas
## beiras e lanternas roxas nos postes.
static func praca(c: Dictionary, m: Dictionary) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "praca":
			continue
		var r := GinasioMonumental.ret(a)
		for x in range(r.position.x + 6, r.end.x - 4, 14):
			if x > 44 and x < 74:
				continue
			var t := _topo_em(m, x, r.position.y + 2, 0, 4)
			if t >= 0:
				_arvore_mutante(m, Vector3i(x, t + 1, r.position.y + 2), 4 + x % 3)


static func _arvore_mutante(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dy in range(altura):
		m[base + Vector3i(0, dy, 0)] = TRONCO
	for dy in range(altura - 2, altura + 2):
		var raio := 2 if dy < altura + 1 else 1
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				if absi(dx) + absi(dz) > raio + 1:
					continue
				var p := base + Vector3i(dx, dy, dz)
				if m.has(p):
					continue
				m[p] = AMETISTA if _h(p.x, p.y, p.z) % 12 == 0 else LODO


# --- interiores ---------------------------------------------------------------------


## Interiores: piso xadrez lima e roxo no hall, recepção, corredor e portal
## (prancha, "Entrada"), estátuas de caveira e tubos de contenção no hall,
## lustres de correntes, tanques nos cantos do campo da arena.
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
						m[p] = LIMA if (x / 2 + z / 2) % 2 == 0 else LODO
		match tipo:
			"hall":
				_hall(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"vestiario", "recepcao", "loja":
				_lustres(m, e, r, 14)


static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	for z: int in [23, 31, 39]:
		_estatua(m, Vector3i(r.position.x + 3, e, z), 1)
		_estatua(m, Vector3i(r.end.x - 4, e, z), -1)
	for z: int in [19, 27, 35, 43]:
		for x: int in [r.position.x + 3, r.end.x - 4]:
			if _livre(m, Vector3i(x, e + 1, z), 1, 8):
				tanque(m, Vector3i(x, e, z), 1, 7)
	_lustres(m, e, r.grow(-1), 18)


## Estátua de caveira: plinto, coluna de ardósia e a cabeça de osso com as
## órbitas, o nariz e os dentes virados para o centro do salão ("frente" = +1/-1 em x).
static func _estatua(m: Dictionary, base: Vector3i, frente: int) -> void:
	if not _livre(m, base + Vector3i.UP, 1, 6):
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
	for dy in range(2, 4):
		m[base + Vector3i(0, dy, 0)] = ARDOSIA
	for dx: int in [0, frente]:
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 4, dz)] = OSSO
			m[base + Vector3i(dx, 5, dz)] = OSSO
	for dz: int in [-1, 1]:
		m[base + Vector3i(frente, 5, dz)] = PRETO
	m[base + Vector3i(frente, 4, 0)] = PRETO
	m[base + Vector3i(0, 6, 0)] = AMETISTA


static func _livre(m: Dictionary, base: Vector3i, raio: int, altura: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for dy in range(altura):
				if m.has(base + Vector3i(dx, dy, dz)):
					return false
	return true


## Lustres de corrente com lanterna roxa, pendurados do forro de "r" (sem passar
## por cima de nada), a cada "passo" blocos.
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
				m[p] = LIMA
			else:
				m[p] = ESCURA if (x / 4 + z / 4) % 2 == 0 else ARDOSIA
	## Tanques nos 4 cantos do campo e lustres de corrente no forro.
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y - 2, campo.end.y + 1]:
			if _livre(m, Vector3i(cx, e + 1, cz), 1, 8):
				tanque(m, Vector3i(cx, e, cz), 1, 6)
	_lustres(m, e, GinasioMonumental.ret(a).grow(-2), 11)


# --- percurso M1 (a câmara dos tanques) ------------------------------------------------


## Percurso M1: as duas etapas do traçado (antes e depois da divisória). Piso =
## lago de líquido tóxico, 1 abaixo do piso do prédio; passarelas de metal, decks
## e escadas o atravessam (PASSARELAS, ESCADAS). Pisar no líquido (104 ou 75)
## devolve à largada da etapa (ajuste do tema, piso_de_retorno).
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade_do_percurso()
	_construir(m, e, g)
	_tubos(m, e, g)
	_correntes_e_lanternas(m, e, g)
	_cascatas_do_percurso(m, e)


## Grade do percurso: coluna -> nível da superfície (nível 0 = piso do prédio).
static func grade_do_percurso() -> Dictionary:
	var g: Dictionary = {}
	for p: Array in PASSARELAS:
		for x in range(int(p[0]), int(p[1]) + 1):
			for z in range(int(p[2]), int(p[3]) + 1):
				g[Vector2i(x, z)] = int(p[4])
	for s: Array in ESCADAS:
		for passo in range(int(s[5])):
			var z: int = int(s[2]) + int(s[3]) * passo
			for x in range(int(s[0]), int(s[1]) + 1):
				g[Vector2i(x, z)] = int(s[4]) + passo
	for z in range(int(DESCIDA_MIRANTE[0]), int(DESCIDA_MIRANTE[1]) + 1):
		for passo in range(1, 6):
			g[Vector2i(int(DESCIDA_MIRANTE[2]) + passo, z)] = int(DESCIDA_MIRANTE[3]) - passo
	return g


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
			m.erase(Vector3i(x, e, z))
			m[Vector3i(x, e - 1, z)] = TOXICO
			m[Vector3i(x, e - 2, z)] = LODO


static func _construir(m: Dictionary, e: int, g: Dictionary) -> void:
	var escadas := _celulas_de_escada()
	for k: Vector2i in g:
		var nivel: int = g[k]
		var x := k.x
		var z := k.y
		var borda := _borda(g, k)
		var topo: int = METAL
		if borda:
			topo = AMETISTA if (x + z) % 3 == 0 else PRETO
		elif (x + z) % 7 == 0:
			topo = PRETO
		if escadas.has(k):
			## Degraus: pilar maciço desde o fundo do tanque.
			for y in range(e - 1, e + nivel):
				m[Vector3i(x, y, z)] = ESCURA if y % 2 == 0 else ARDOSIA
		elif nivel > 0:
			## Deck/ponte suspenso: laje com a parte de baixo escura.
			m[Vector3i(x, e + nivel - 1, z)] = ESCURA
		else:
			m[Vector3i(x, e - 1, z)] = ESCURA
		m[Vector3i(x, e + nivel, z)] = topo
	## Pilares sob os decks (a cada 6 blocos, no centro).
	for k: Vector2i in g:
		var nivel: int = g[k]
		if nivel < 4 or escadas.has(k) or (k.x + k.y) % 6 != 0 or _borda(g, k):
			continue
		for y in range(e - 1, e + nivel - 1):
			m[Vector3i(k.x, y, k.y)] = ESCURA if y % 3 else PRETO
	## Muretas e postes de luz roxa nas bordas dos decks e das pontes altas.
	for k: Vector2i in g:
		var nivel: int = g[k]
		if nivel < 4 or escadas.has(k) or not _borda(g, k):
			continue
		m[Vector3i(k.x, e + nivel + 1, k.y)] = PRETO
		if (k.x + k.y) % 4 == 0:
			m[Vector3i(k.x, e + nivel + 2, k.y)] = AMETISTA


## Colunas que são degraus (nível diferente da vizinhança imediata de decks).
static func _celulas_de_escada() -> Dictionary:
	var d: Dictionary = {}
	for s: Array in ESCADAS:
		for passo in range(int(s[5])):
			var z: int = int(s[2]) + int(s[3]) * passo
			for x in range(int(s[0]), int(s[1]) + 1):
				d[Vector2i(x, z)] = true
	for z in range(int(DESCIDA_MIRANTE[0]), int(DESCIDA_MIRANTE[1]) + 1):
		for passo in range(1, 6):
			d[Vector2i(int(DESCIDA_MIRANTE[2]) + passo, z)] = true
	return d


## Célula na beira: algum vizinho de 4 não tem superfície.
static func _borda(g: Dictionary, k: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if not g.has(k + d):
			return true
	return false


## Tubos de contenção (3 x 3, do fundo do tanque ao teto) onde nenhuma passarela
## chega a menos de 2 blocos.
static func _tubos(m: Dictionary, e: int, g: Dictionary) -> void:
	for t: Array in TUBOS:
		var livre := true
		for dx in range(-3, 4):
			for dz in range(-3, 4):
				livre = livre and not g.has(Vector2i(int(t[0]) + dx, int(t[1]) + dz))
		if not livre:
			continue
		var altura := int(t[2])
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var costela := absi(dx) == 1 and absi(dz) == 1
				for dy in range(e - 1, e + altura):
					var id := TOXICO
					if dy == e - 1 or dy == e + altura - 1:
						id = PRETO
					elif costela:
						id = PRETO
					elif dx != 0 or dz != 0:
						id = VIDRO_ESTUFA
					m[Vector3i(int(t[0]) + dx, dy, int(t[1]) + dz)] = id
		m[Vector3i(int(t[0]), e + altura, int(t[1]))] = AMETISTA
		for y in range(e + altura + 1, e + ALTURA_LIVRE + 1):
			m[Vector3i(int(t[0]), y, int(t[1]))] = CORRENTE


## Correntes até o forro nos cantos dos decks, lanternas roxas penduradas sobre o
## lago e canos (correntes) nos cantos dos pátios.
static func _correntes_e_lanternas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	var escadas := _celulas_de_escada()
	for x in range(7, PX1, 8):
		for z in range(102, PZ1, 8):
			if x == DIVISORIA or g.has(Vector2i(x, z)):
				continue
			var livre := true
			for yy in range(forro - 4, forro + 1):
				livre = livre and not m.has(Vector3i(x, yy, z))
			if not livre:
				continue
			for yy in range(forro - 2, forro + 1):
				m[Vector3i(x, yy, z)] = CORRENTE
			m[Vector3i(x, forro - 3, z)] = LANTERNA
	## Correntes dos decks altos até o forro (nos cantos).
	for k: Vector2i in g:
		if int(g[k]) < 6 or escadas.has(k):
			continue
		var canto := (
			(not g.has(k + Vector2i.LEFT) or not g.has(k + Vector2i.RIGHT))
			and (not g.has(k + Vector2i.UP) or not g.has(k + Vector2i.DOWN))
		)
		if canto:
			for yy in range(e + int(g[k]) + 3, forro + 1):
				if not m.has(Vector3i(k.x, yy, k.y)):
					m[Vector3i(k.x, yy, k.y)] = CORRENTE


## Quedas de líquido tóxico pela parede de fundo, no lago.
static func _cascatas_do_percurso(m: Dictionary, e: int) -> void:
	for c: Array in CASCATAS_PERCURSO:
		for x in range(int(c[0]), int(c[1]) + 1):
			for y in range(e - 1, e + ALTURA_LIVRE - 4):
				m[Vector3i(x, y, int(c[2]))] = TOXICO


# --- utilidades ------------------------------------------------------------------------


static func _topo_em(m: Dictionary, x: int, z: int, y0: int, y1: int) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
