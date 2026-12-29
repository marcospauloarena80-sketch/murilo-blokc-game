extends RefCounted
## Cenografia do Ginásio Fantasma (Consolidação 2, F-026; prancha "Ginásio
## Fantasma em Arquitetura Gótica"). Chamada por TemaGinasio.cenografia ("auto")
## por cima do traçado do Normal, antes do remapeamento de materiais do tema
## (data/campanha/temas/ghost.json). Mesmo traçado e medidas; o que muda:
##   - emblema de fantasma (cor_do_emblema) no lugar da Poké Bola;
##   - catedral gótica: pedra escura e ardósia, janelas de vitral roxo, telhas
##     pretas, pináculos de pedra com chama de ametista nos telhados, torres de
##     agulha; as árvores viram árvores secas e o gramado vira cemitério (lápides,
##     cruzes, velas, grades) na praça e nos pátios; grandes lanternas flanqueiam
##     o caminho da entrada;
##   - interiores: piso xadrez roxo e preto, estátuas de fantasma no hall,
##     lustres de velas em correntes, arena com xadrez roxo e preto e lanternas
##     nos cantos;
##   - percurso M1, "a cripta flutuante": o chão é um mar de névoa (nuvem 84 e
##     cristal rosa 80), lajes de pedra pairam sobre ele presas por correntes ao
##     teto da cripta, com nervuras góticas no forro, pilares e fantasmas
##     etéreos; cair na névoa devolve à largada da etapa (ajuste do tema,
##     "piso_de_retorno"). Etapa 1: pulos de 2 blocos até a laje larga, degraus
##     flutuantes até o deck de Hugo (6 acima do piso), ponte alta e descida
##     flutuante até o portão 2. Etapa 2: ilhas, pulos, degraus flutuantes até o
##     mirante do baú e descida ao portão 3.
## Cuidado: o remapeamento do tema roda DEPOIS; aqui só se põem ids que ele não
## troca (ou os que se quer trocar).
## Coordenadas da planta (y 0 = praça; o piso do prédio fica em "elevacao").
## Puro e determinístico.

const TRONCO: int = 4
const FOLHAS: int = 5
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const TREPADEIRA: int = 47
const CORRENTE: int = 48
const LODO: int = 75
const ROSA: int = 80
const AMETISTA: int = 81
const ARDOSIA: int = 82
const NUVEM: int = 84
const TELHA_PRETA: int = 89
const BASALTO: int = 71

## Cores finais do emblema (ghost.json): fundo, fantasma, olhos e sombra.
const FUNDO: int = LODO
const FANTASMA: int = ROSA
const OLHOS: int = PRETO
const SOMBRA: int = AMETISTA
const CORES_EMBLEMA: Array[int] = [LODO, ROSA, PRETO, AMETISTA]

## Fantasma do emblema de raio 2 (5 x 5, de cima para baixo; F fundo, R fantasma,
## K olhos e boca; os cantos ficam fora do disco).
const PEQUENO: Array[String] = ["FRRRF", "RKRKR", "RRKRR", "RRRRR", "RFRFR"]

## Percurso do traçado: miolo x 3..66, z 97..146; divisória x 34; forro y+19.
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
const CENTRO := Rect2i(81, 51, 36, 36)
const LARGURA_PLANTA: int = 119

## Lajes do percurso: [x0, x1, z0, z1, nível, aparar_cantos]. O que não está aqui
## é névoa (1 abaixo do piso). Vão de 1 ou 2 blocos entre lajes do mesmo nível
## (ou descendo) se vence com o pulo; vão de 1 sobe 1.
const ILHAS: Array = [
	## Etapa 1: largada diante da porta, três lajes pulando de 2 em 2, a laje
	## larga, 5 degraus flutuantes para leste, a laje alta e a ponte (nível 6)
	## até o deck de Hugo, os degraus de descida e as lajes até o portão 2.
	[4, 12, 97, 101, 0, false],
	[4, 8, 104, 108, 0, false],
	[4, 8, 111, 115, 0, false],
	[4, 12, 118, 125, 0, true],
	[14, 16, 120, 122, 1, false],
	[18, 20, 120, 122, 2, false],
	[22, 24, 120, 122, 3, false],
	[26, 28, 120, 122, 4, false],
	[30, 32, 120, 122, 5, false],
	[26, 32, 113, 118, 6, true],
	[18, 23, 114, 118, 6, false],
	[9, 16, 110, 116, 6, true],
	[14, 16, 106, 108, 5, false],
	[14, 16, 102, 104, 4, false],
	[14, 16, 98, 100, 3, false],
	[18, 20, 98, 100, 2, false],
	[22, 24, 98, 100, 1, false],
	[25, 27, 97, 101, 0, false],
	[30, 33, 97, 104, 0, false],
	## Etapa 2: laje da entrada, ilhas pulando de 2 em 2 para o sul, a laje
	## larga, ilhas para leste, a laje de embarque, 5 degraus flutuantes para o
	## norte, o mirante do baú (nível 6) e a descida flutuante até o portão 3.
	[35, 40, 98, 106, 0, false],
	[36, 39, 109, 112, 0, false],
	[36, 39, 115, 118, 0, false],
	[36, 39, 121, 124, 0, false],
	[36, 39, 127, 130, 0, false],
	[35, 42, 133, 140, 0, true],
	[45, 47, 135, 139, 0, false],
	[50, 52, 135, 139, 0, false],
	[55, 60, 134, 141, 0, true],
	[56, 58, 130, 132, 1, false],
	[56, 58, 126, 128, 2, false],
	[56, 58, 122, 124, 3, false],
	[56, 58, 118, 120, 4, false],
	[56, 58, 114, 116, 5, false],
	[54, 62, 104, 112, 6, true],
	[60, 62, 100, 102, 5, false],
	[60, 62, 97, 99, 4, false],
	[64, 66, 97, 99, 3, false],
	[64, 66, 101, 103, 2, false],
	[64, 66, 105, 107, 1, false],
	[64, 66, 109, 117, 0, false],
]

## Pilares góticos no mar de névoa: [x, z, altura]. Só entram onde nenhuma laje
## chega a menos de 3 blocos.
const PILARES: Array = [
	[10, 132, 15],
	[20, 138, 12],
	[28, 130, 15],
	[8, 143, 12],
	[16, 126, 14],
	[30, 142, 15],
	[24, 106, 13],
	[10, 103, 12],
	[44, 118, 14],
	[48, 126, 12],
	[50, 106, 15],
	[46, 102, 13],
	[62, 124, 14],
	[64, 134, 12],
	[48, 143, 15],
	[62, 143, 13],
	[42, 112, 12],
	[28, 108, 12],
]

## Fantasmas etéreos flutuando sobre a névoa: [x, z, y acima do piso, de frente
## para +z]. Só entram onde a caixa de 5 x 6 está livre e longe das lajes.
const FANTASMAS: Array = [
	[12, 134, 4],
	[24, 129, 8],
	[22, 141, 5],
	[44, 124, 6],
	[48, 108, 9],
	[63, 128, 5],
	[46, 144, 7],
	[30, 108, 3],
	[8, 129, 7],
]

## Nervuras do forro, z de cada arco; os lados são x 3..33 e x 35..66.
const NERVURAS: Array = [106, 114, 122, 130, 138, 144]


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	arvores_secas(c, m, e)
	paredes_gotico(m, e)
	telhados(m, e)
	patios(c, m, e)
	torres(c, m, e)
	praca(c, m)
	interiores(c, m, e)


# --- emblema de fantasma ----------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_do_fantasma(u, v, raio)


## Cor do emblema no ponto (u, v) do disco de raio "raio" (v para cima): fundo
## roxo, fantasma rosado de cabeça redonda e franja ondulada embaixo, olhos e boca
## escuros e sombra roxa no lado de baixo e da direita. -1 = fora do disco (fica o
## aro aceso).
static func cor_do_fantasma(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio == 2:
		var letra: String = PEQUENO[2 - v].substr(u + 2, 1)
		return FUNDO if letra == "F" else (OLHOS if letra == "K" else FANTASMA)
	var p := Vector2(u, v) / maxf(1.0, raio - 0.8)
	## Corpo: cúpula em cima, laterais retas e a franja de 4 pontas embaixo.
	var dentro := false
	if p.y >= 0.12:
		dentro = Vector2(p.x, p.y - 0.12).length() <= 0.66
	else:
		var franja := -0.62 - (0.16 if absi(roundi(p.x * 4.0)) % 2 == 0 else 0.0)
		dentro = absf(p.x) <= 0.66 and p.y >= franja
	## Braços: dois cotocos ao lado do corpo.
	var braco := absf(p.x) > 0.6 and absf(p.x) <= 0.82 and p.y <= 0.02 and p.y >= -0.22
	if not dentro and not braco:
		return FUNDO
	## Olhos e boca.
	if Vector2(absf(p.x) - 0.26, p.y - 0.2).length() <= 0.15:
		return OLHOS
	if Vector2(p.x, (p.y + 0.12) * 1.4).length() <= 0.12:
		return OLHOS
	## Sombra: lado de baixo e da direita.
	if p.x * 0.5 - p.y * 0.6 > 0.4:
		return SOMBRA
	return FANTASMA


# --- árvores secas ---------------------------------------------------------------------


## Folhagem e sebes somem (o cemitério não tem verde); os troncos viram árvores
## secas, de galhos tortos, e os cotocos sem copa saem.
static func arvores_secas(_c: Dictionary, m: Dictionary, e: int) -> void:
	var folhas: Array[Vector3i] = []
	for p: Vector3i in m:
		if m[p] == FOLHAS and not CENTRO.has_point(Vector2i(p.x, p.z)):
			folhas.append(p)
	var perto: Dictionary = {}
	for p: Vector3i in folhas:
		m.erase(p)
		perto[Vector2i(p.x, p.z)] = true
	var troncos: Array[Vector3i] = []
	for p: Vector3i in m:
		if m[p] == TRONCO and perto.has(Vector2i(p.x, p.z)):
			troncos.append(p)
	for p: Vector3i in troncos:
		m.erase(p)
	## Troncos novos: as bases dos antigos (a coluna mais baixa de cada árvore).
	var bases: Dictionary = {}
	for p: Vector3i in troncos:
		var k := Vector2i(p.x, p.z)
		bases[k] = mini(int(bases.get(k, 999)), p.y)
	for k: Vector2i in bases:
		_arvore_seca(m, Vector3i(k.x, int(bases[k]), k.y), 5 + _h(k.x, 3, k.y) % 3)
	## Árvores grandes de cada lado da entrada (prancha: troncos retorcidos altos).
	for x: int in [10, 108]:
		var t := _topo_em(m, x, 5, 0, e + 2)
		if t >= 0:
			_arvore_seca(m, Vector3i(x, t + 1, 5), 12)


## Árvore seca: tronco torto e galhos que sobem em diagonal e se bifurcam.
static func _arvore_seca(m: Dictionary, base: Vector3i, altura: int) -> void:
	var x := 0
	for dy in range(altura):
		if dy == altura / 2:
			x += 1 - 2 * (_h(base.x, 5, base.z) % 2)
		m[base + Vector3i(x, dy, 0)] = TRONCO
	var topo := base + Vector3i(x, altura - 1, 0)
	for lado: int in [-1, 1]:
		for k in range(1, 4):
			m[topo + Vector3i(lado * k, k - 1, 0)] = TRONCO
		m[topo + Vector3i(lado * 3, 3, 1)] = TRONCO
		m[topo + Vector3i(lado * 2, 2, -1)] = TRONCO
	for k in range(1, 4):
		m[topo + Vector3i(0, k, 0)] = TRONCO
	m[topo + Vector3i(1, 3, -1)] = TRONCO
	if altura >= 10:
		for k in range(1, 5):
			m[base + Vector3i(x + k, altura / 2 + k - 1, k / 2)] = TRONCO
			m[base + Vector3i(x - k, altura / 2 + k, -k / 2)] = TRONCO


# --- paredes góticas ------------------------------------------------------------------


## Pedra escura mista: o tijolo vira pedra escura, ardósia, basalto e alguns blocos
## pretos (o remapeamento leva o tijolo e a pedra clara ao tom escuro).
static func paredes_gotico(m: Dictionary, e: int) -> void:
	var novos: Dictionary = {}
	for p: Vector3i in m:
		if p.y <= e or CENTRO.has_point(Vector2i(p.x, p.z)):
			continue
		var id: int = m[p]
		var h := _h(p.x, p.y, p.z) % 100
		if id == TIJOLO:
			if h < 20:
				novos[p] = ARDOSIA
			elif h < 30:
				novos[p] = BASALTO
			elif h < 34:
				novos[p] = PRETO
		elif id == CLARA:
			if h < 18:
				novos[p] = BASALTO
		elif id == JANELA and (p.x + p.z) % 6 > 1:
			## Vitrais estreitos: só faixas de 2 em cada 6 colunas ficam acesas.
			novos[p] = ARDOSIA if h % 3 != 0 else ESCURA
	for p: Vector3i in novos:
		m[p] = novos[p]


# --- telhados --------------------------------------------------------------------------


## Telhados planos (tampo de madeira ou de pedra escura): pináculos de pedra com
## chama de ametista nas bordas, torretas pontiagudas em grade e lanternas, só onde
## cabe com folga.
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
	var chaves: Array[Vector2i] = []
	chaves.assign(cobertos.keys())
	chaves.sort_custom(
		func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x)
	)
	## Campanários: torres de 5 x 5 em telhado plano, afastados uns dos outros.
	var torres: Array[Vector2i] = []
	for k: Vector2i in chaves:
		if int(dist.get(k, 8)) < 3 or k.x < 34 or k.x > 84:
			continue
		var perto := false
		for q: Vector2i in torres:
			perto = perto or maxi(absi(q.x - k.x), absi(q.y - k.y)) < 16
		if perto or not _plano(cobertos, k, 2):
			continue
		torres.append(k)
		campanario(m, Vector3i(k.x, cobertos[k], k.y), 14 + _h(k.x, 2, k.y) % 5)
	for k: Vector2i in chaves:
		var y0: int = cobertos[k]
		var d := int(dist.get(k, 8))
		var livre_de_torre := true
		for q: Vector2i in torres:
			livre_de_torre = livre_de_torre and maxi(absi(q.x - k.x), absi(q.y - k.y)) > 3
		if not livre_de_torre:
			continue
		if d == 1 and (k.x + k.y) % 9 == 0:
			var h := _h(k.x, y0, k.y) % 100
			pinaculo(m, Vector3i(k.x, y0, k.y), 3 + (8 if h < 25 else h % 3))
			continue
		if (k.x - 3) % 11 != 0 or (k.y - 3) % 11 != 0 or d < 3:
			continue
		if _plano(cobertos, k, 2):
			torreta(m, Vector3i(k.x, y0, k.y), 7 + _h(k.x, y0, k.y) % 5)


## Telhado plano (mesma altura) num quadrado de raio "raio" em torno de k.
static func _plano(cobertos: Dictionary, k: Vector2i, raio: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			if cobertos.get(Vector2i(k.x + dx, k.y + dz), -1) != cobertos[k]:
				return false
	return true


## Campanário de catedral: torre de 5 x 5 com janelas de vitral nas quatro faces,
## cornija preta, fuste de 3 x 3 e flecha de telha preta com chama de ametista.
static func campanario(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(1, 6):
				m[base + Vector3i(dx, dy, dz)] = ARDOSIA if (dx + dz + dy) % 2 == 0 else ESCURA
	for dy: int in [3, 4]:
		for lado: int in [-2, 2]:
			m[base + Vector3i(lado, dy, 0)] = AMETISTA
			m[base + Vector3i(0, dy, lado)] = AMETISTA
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			m[base + Vector3i(dx, 6, dz)] = PRETO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(7, altura - 3):
				var fenda := absi(dx) + absi(dz) == 1 and dy % 4 == 2
				m[base + Vector3i(dx, dy, dz)] = (
					AMETISTA if fenda else (ARDOSIA if (dx + dz + dy) % 2 == 0 else ESCURA)
				)
	for dx: int in [-2, 2]:
		for dz: int in [-2, 2]:
			for dy in range(7, 10):
				m[base + Vector3i(dx, dy, dz)] = ESCURA
			m[base + Vector3i(dx, 10, dz)] = AMETISTA
			m[base + Vector3i(dx, 11, dz)] = AMETISTA
	var topo := altura - 3
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, topo, dz)] = TELHA_PRETA
	for dy in range(topo + 1, topo + 4):
		m[base + Vector3i(0, dy, 0)] = TELHA_PRETA
	m[base + Vector3i(0, topo + 4, 0)] = AMETISTA
	m[base + Vector3i(0, topo + 5, 0)] = AMETISTA
	m[base + Vector3i(0, topo + 6, 0)] = LANTERNA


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


## Pináculo: fuste de ardósia, anel de pedra escura e chama de ametista na ponta.
static func pinaculo(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dy in range(1, altura + 1):
		m[base + Vector3i(0, dy, 0)] = ARDOSIA if dy % 2 == 1 else ESCURA
	m[base + Vector3i(0, 2, 0)] = PRETO
	m[base + Vector3i(0, altura + 1, 0)] = AMETISTA
	m[base + Vector3i(0, altura + 2, 0)] = AMETISTA


## Torreta pontiaguda de catedral: base 3 x 3, fuste que afina, quatro pináculos
## nos cantos da base, flecha de ametista e lanterna.
static func torreta(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
			m[base + Vector3i(dx, 2, dz)] = ESCURA
			for dy in range(3, mini(altura - 2, 6)):
				m[base + Vector3i(dx, dy, dz)] = ARDOSIA if (dx + dz + dy) % 2 == 0 else ESCURA
	for dx: int in [-1, 1]:
		for dz: int in [-1, 1]:
			var topo := base + Vector3i(dx, mini(altura - 2, 6), dz)
			m[topo] = PRETO
			m[topo + Vector3i.UP] = AMETISTA
	for dy in range(mini(altura - 2, 6), altura + 1):
		m[base + Vector3i(0, dy, 0)] = ARDOSIA if dy % 2 == 0 else ESCURA
	m[base + Vector3i(0, altura + 1, 0)] = AMETISTA
	m[base + Vector3i(0, altura + 2, 0)] = AMETISTA
	m[base + Vector3i(0, altura + 3, 0)] = LANTERNA


# --- pátios, torres e praça ---------------------------------------------------------------


## Pátios da frente: cemitério. Lápides, cruzes e velas em fileiras, de ambos os
## lados (espelhados em x), longe do caminho do meio e das beiras.
static func patios(_c: Dictionary, m: Dictionary, e: int) -> void:
	for lado: bool in [false, true]:
		for x in range(5, 31, 4):
			for z in range(13, 49, 4):
				if x >= 13 and x <= 21:
					continue
				var xx := LARGURA_PLANTA - 1 - x if lado else x
				_tumulo(m, Vector3i(xx, e, z + _h(x, 7, z) % 2), _h(x, 11, z))


## Túmulo sobre o gramado em "base" (piso): lápide, cruz ou lápide com velas; só
## se a coluna e a vizinhança estão livres e o piso é grama ou terra.
static func _tumulo(m: Dictionary, base: Vector3i, h: int) -> void:
	var piso: int = m.get(base, 0)
	if piso != 1 and piso != 2 and piso != 74:
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(1, 5):
				if m.has(base + Vector3i(dx, dy, dz)):
					return
	var tipo := h % 5
	if tipo <= 1:
		m[base + Vector3i(0, 1, 0)] = ARDOSIA
		m[base + Vector3i(0, 2, 0)] = ARDOSIA
		m[base + Vector3i(0, 3, 0)] = ESCURA
	elif tipo == 2:
		m[base + Vector3i(0, 1, 0)] = ARDOSIA
		m[base + Vector3i(0, 2, 0)] = ARDOSIA
		m[base + Vector3i(0, 3, 0)] = ARDOSIA
		m[base + Vector3i(1, 2, 0)] = ARDOSIA
		m[base + Vector3i(-1, 2, 0)] = ARDOSIA
	elif tipo == 3:
		m[base + Vector3i(0, 1, 0)] = ESCURA
		m[base + Vector3i(0, 2, 0)] = ARDOSIA
		m[base + Vector3i(1, 1, 1)] = ESCURA
		m[base + Vector3i(1, 2, 1)] = LANTERNA
		m[base + Vector3i(-1, 1, 1)] = ESCURA
	else:
		m[base + Vector3i(0, 1, 0)] = ESCURA
		m[base + Vector3i(0, 2, 0)] = ESCURA
		m[base + Vector3i(0, 3, 0)] = AMETISTA
		m[base + Vector3i(-1, 1, 0)] = ESCURA
		m[base + Vector3i(-1, 2, 0)] = LANTERNA


## Torres monumentais: contrafortes de ardósia com pináculo de ametista na frente
## de cada uma (a agulha do kit já vem em telha preta).
static func torres(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "torre_monumental":
			continue
		var r := GinasioMonumental.ret(a)
		for x: int in [r.position.x + 1, r.end.x - 2]:
			_contraforte(m, x, e)


## Contraforte da frente (z 8, antes da saia da torre): coluna de ardósia do chão
## ao alto, mais larga embaixo, com pináculo de ametista.
static func _contraforte(m: Dictionary, x: int, e: int) -> void:
	var t := _topo_em(m, x, 8, 0, e + 2)
	if t < 0:
		return
	for y in range(t + 1, e + 15):
		for dx in range(-1 if y < e + 6 else 0, 1 if y < e + 6 else 1):
			if not m.has(Vector3i(x + dx, y, 8)):
				m[Vector3i(x + dx, y, 8)] = ARDOSIA if y % 3 else ESCURA
	m[Vector3i(x, e + 15, 8)] = AMETISTA
	m[Vector3i(x, e + 16, 8)] = AMETISTA


## Praça: cemitério (lápides, cruzes, velas) nos dois lados, grandes lanternas em
## pedestais ladeando o caminho, e a névoa dos tanques de água (já remapeada).
static func praca(c: Dictionary, m: Dictionary) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "praca":
			continue
		var r := GinasioMonumental.ret(a)
		for x in range(r.position.x + 12, r.end.x - 10, 4):
			if x > 38 and x < 80:
				continue
			for z: int in [r.position.y + 3, r.position.y + 6]:
				var t := _topo_em(m, x, z, 0, 4)
				if t >= 0:
					_tumulo(m, Vector3i(x, t, z), _h(x, 17, z))
		for x: int in [50, 68]:
			_lanternao(m, x, r.position.y + 3, _topo_em(m, x, r.position.y + 3, 0, 4))


## Lanternão: pedestal de pedra escura de 3 x 3 e a grande lanterna (cubo aceso
## com moldura preta), como nos postes da entrada da prancha.
static func _lanternao(m: Dictionary, cx: int, cz: int, piso: int) -> void:
	if piso < 0:
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(cx + dx, piso + 1, cz + dz)] = ESCURA
			m[Vector3i(cx + dx, piso + 2, cz + dz)] = ARDOSIA
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var canto := absi(dx) == 1 and absi(dz) == 1
			for dy in range(3, 6):
				m[Vector3i(cx + dx, piso + dy, cz + dz)] = PRETO if canto else LANTERNA
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(cx + dx, piso + 6, cz + dz)] = PRETO
	m[Vector3i(cx, piso + 7, cz)] = AMETISTA


# --- interiores ---------------------------------------------------------------------


## Interiores: piso xadrez roxo e preto no hall, recepção, corredor e portal
## (prancha, "Entrada"), estátuas de fantasma e lanternas no hall, lustres de velas,
## lanternas nos cantos do campo da arena.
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
						m[p] = AMETISTA if (x / 2 + z / 2) % 2 == 0 else PRETO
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
		_estatua(m, Vector3i(r.position.x + 3, e, z))
		_estatua(m, Vector3i(r.end.x - 4, e, z))
	## Lanternas de pedestal entre as estátuas e colunas de cristal.
	for z: int in [19, 27, 35, 43]:
		for x: int in [r.position.x + 3, r.end.x - 4]:
			if _livre(m, Vector3i(x, e + 1, z), 1, 8):
				_coluna_de_cristal(m, Vector3i(x, e, z), 7)
	_lustres(m, e, r.grow(-1), 18)


## Estátua de fantasma: plinto e o fantasma de cristal rosa, plano, no plano z-y
## (visto de frente por quem anda pelo salão).
static func _estatua(m: Dictionary, base: Vector3i) -> void:
	if not _livre(m, base + Vector3i.UP, 1, 8):
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
			m[base + Vector3i(dx, 2, dz)] = ESCURA
	var forma: Array[String] = [".RRR.", "RKRKR", "RRRRR", "RRRRR", "RRRRR", "R.R.R"]
	for i in range(forma.size()):
		for j in range(5):
			var letra := forma[i].substr(j, 1)
			if letra == ".":
				continue
			var id := PRETO if letra == "K" else ROSA
			m[base + Vector3i(0, 3 + (forma.size() - 1 - i), j - 2)] = id
	m[base + Vector3i(0, 3 + forma.size(), 0)] = AMETISTA


## Coluna de cristal etéreo: fuste de pedra com veios de ametista e capitel aceso.
static func _coluna_de_cristal(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
	for dy in range(2, altura):
		m[base + Vector3i(0, dy, 0)] = AMETISTA if dy % 3 == 1 else ARDOSIA
	m[base + Vector3i(0, altura, 0)] = LANTERNA


static func _livre(m: Dictionary, base: Vector3i, raio: int, altura: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for dy in range(altura):
				if m.has(base + Vector3i(dx, dy, dz)):
					return false
	return true


## Lustres de velas: corrente do forro de "r" (sem passar por cima de nada), com um
## anel de lanternas no fim, a cada "passo" blocos.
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
			var anel := Vector3i(x, forro - n, z)
			for d: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1)]:
				if not m.has(anel + d):
					m[anel + d] = LANTERNA
			if not m.has(anel + Vector3i(0, 0, -1)):
				m[anel + Vector3i(0, 0, -1)] = LANTERNA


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
				m[p] = AMETISTA
			else:
				m[p] = PRETO if (x / 2 + z / 2) % 2 == 0 else ARDOSIA
	## Pedestais com lanterna nos 4 cantos do campo e lustres de velas no forro.
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y - 2, campo.end.y + 1]:
			if _livre(m, Vector3i(cx, e + 1, cz), 1, 8):
				_lanternao_arena(m, Vector3i(cx, e, cz))
	_lustres(m, e, GinasioMonumental.ret(a).grow(-2), 11)


static func _lanternao_arena(m: Dictionary, base: Vector3i) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = ESCURA
			m[base + Vector3i(dx, 2, dz)] = ARDOSIA
	m[base + Vector3i(0, 3, 0)] = LANTERNA
	m[base + Vector3i(0, 4, 0)] = LANTERNA
	for d: Vector3i in [
		Vector3i(1, 3, 0), Vector3i(-1, 3, 0), Vector3i(0, 3, 1), Vector3i(0, 3, -1)
	]:
		m[base + d] = PRETO
	m[base + Vector3i(0, 5, 0)] = AMETISTA


# --- percurso M1 (a cripta flutuante) ----------------------------------------------------------


## Percurso M1: as duas etapas do traçado (antes e depois da divisória). Piso =
## mar de névoa, 1 abaixo do piso do prédio; lajes flutuantes o atravessam
## (ILHAS). Pisar na névoa (84 ou 80) devolve à largada da etapa (ajuste do tema,
## piso_de_retorno).
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade_do_percurso()
	_construir(m, e, g)
	_nervuras(m, e, g)
	_pilares(m, e, g)
	_fantasmas(m, e, g)
	_correntes_e_lanternas(m, e, g)


## Grade do percurso: coluna -> nível da superfície (nível 0 = piso do prédio).
static func grade_do_percurso() -> Dictionary:
	var g: Dictionary = {}
	for p: Array in ILHAS:
		for x in range(int(p[0]), int(p[1]) + 1):
			for z in range(int(p[2]), int(p[3]) + 1):
				if bool(p[5]) and _canto(p, x, z):
					continue
				g[Vector2i(x, z)] = int(p[4])
	return g


static func _canto(p: Array, x: int, z: int) -> bool:
	return (x == int(p[0]) or x == int(p[1])) and (z == int(p[2]) or z == int(p[3]))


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
			## Mar de névoa (_nevoa), ardósia embaixo.
			m[Vector3i(x, e - 1, z)] = _nevoa(x, z)
			m[Vector3i(x, e - 2, z)] = ARDOSIA


static func _construir(m: Dictionary, e: int, g: Dictionary) -> void:
	var fundo := _distancias(g)
	for k: Vector2i in g:
		var nivel: int = g[k]
		var x := k.x
		var z := k.y
		var borda := _borda(g, k)
		var topo := PRETO if borda else (ESCURA if (x / 2 + z / 2) % 2 == 0 else ARDOSIA)
		if borda and (x + z) % 3 == 0:
			topo = ESCURA
		if nivel == 0:
			m[Vector3i(x, e - 1, z)] = ESCURA
			m[Vector3i(x, e - 2, z)] = ARDOSIA
		else:
			m[Vector3i(x, e + nivel - 1, z)] = ARDOSIA
			## Pedra solta por baixo: a laje afina como um fragmento de rocha.
			var d: int = fundo.get(k, 0)
			for j in range(1, 5):
				var y := e + nivel - 1 - j
				if y > e and d >= j:
					m[Vector3i(x, y, z)] = ESCURA if (x + z + j) % 2 == 0 else BASALTO
		m[Vector3i(x, e + nivel, z)] = topo
	## Lajes largas: pedestais com lanterna em dois cantos opostos (os outros dois
	## ficam para as correntes) e lápides na segunda fileira do norte.
	for p: Array in ILHAS:
		if not bool(p[5]):
			continue
		var nivel := int(p[4])
		for q: Vector2i in [
			Vector2i(int(p[1]) - 1, int(p[2]) + 1), Vector2i(int(p[0]) + 1, int(p[3]) - 1)
		]:
			if g.has(q):
				m[Vector3i(q.x, e + nivel + 1, q.y)] = ESCURA
				m[Vector3i(q.x, e + nivel + 2, q.y)] = LANTERNA
		var xm := (int(p[0]) + int(p[1])) / 2
		for dx: int in [-1, 1]:
			var k := Vector2i(xm + dx, int(p[2]) + 1)
			var base := Vector3i(k.x, e + nivel + 1, k.y)
			if g.has(k) and not m.has(base):
				m[base] = ARDOSIA
				m[base + Vector3i.UP] = ARDOSIA
				m[base + Vector3i(0, 2, 0)] = ESCURA


## Distância (4 vizinhos) de cada coluna à beira da laje, até 4.
static func _distancias(g: Dictionary) -> Dictionary:
	var dist: Dictionary = {}
	var fila: Array[Vector2i] = []
	for k: Vector2i in g:
		if _borda(g, k) or _vizinho_de_outro_nivel(g, k):
			dist[k] = 0
			fila.append(k)
	var i := 0
	while i < fila.size():
		var k: Vector2i = fila[i]
		i += 1
		var n: int = dist[k]
		if n >= 4:
			continue
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := k + d
			if g.has(q) and not dist.has(q):
				dist[q] = n + 1
				fila.append(q)
	return dist


static func _vizinho_de_outro_nivel(g: Dictionary, k: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if g.has(k + d) and g[k + d] != g[k]:
			return true
	return false


## Célula na beira: algum vizinho de 4 não tem superfície.
static func _borda(g: Dictionary, k: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if not g.has(k + d):
			return true
	return false


## Distância mínima (Chebyshev) de (x, z) a uma coluna com laje.
static func _distancia_de_laje(g: Dictionary, x: int, z: int, raio: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return true
	return false


## Nervuras do forro: um arco pontudo de ardósia por lado e por z de NERVURAS,
## saindo da parede a 11 do piso e fechando em ponta sob o forro.
static func _nervuras(m: Dictionary, e: int, _g: Dictionary) -> void:
	for z: int in NERVURAS:
		for lado: Array in [[PX0, 33], [35, PX1]]:
			var x0: int = lado[0]
			var x1: int = lado[1]
			var meio := (x0 + x1) / 2.0
			var meia := (x1 - x0) / 2.0
			for x in range(x0, x1 + 1):
				var t := absf(x - meio) / meia
				var alt := 11 + roundi(7.0 * pow(maxf(0.0, 1.0 - t), 0.55))
				for dy in range(2):
					var p := Vector3i(x, e + alt - dy, z)
					if not m.has(p):
						m[p] = ARDOSIA if dy == 0 else ESCURA


## Pilares góticos no mar de névoa: base de 3 x 3, fuste com veios de ametista e
## capitel com lanterna, do fundo ao forro por uma coluna de ardósia fina.
static func _pilares(m: Dictionary, e: int, g: Dictionary) -> void:
	for t: Array in PILARES:
		var x := int(t[0])
		var z := int(t[1])
		if _distancia_de_laje(g, x, z, 4):
			continue
		var altura := int(t[2])
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var base := absi(dx) == 1 and absi(dz) == 1
				for dy in range(e - 1, e + altura):
					var id := ARDOSIA
					if dy <= e:
						id = PRETO
					elif base:
						id = ESCURA if dy % 4 else PRETO
					elif dx != 0 or dz != 0:
						id = AMETISTA if dy % 4 == 2 else ARDOSIA
					m[Vector3i(x + dx, dy, z + dz)] = id
		m[Vector3i(x, e + altura, z)] = LANTERNA
		for dx: int in [-1, 1]:
			m[Vector3i(x + dx, e + altura, z)] = PRETO
			m[Vector3i(x, e + altura, z + dx)] = PRETO
		for y in range(e + altura + 1, e + ALTURA_LIVRE + 1):
			if not m.has(Vector3i(x, y, z)):
				m[Vector3i(x, y, z)] = CORRENTE


## Fantasmas etéreos (cristal rosa, olhos escuros) pairando sobre a névoa, longe de
## qualquer laje, voltados para +z.
static func _fantasmas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forma: Array[String] = [".RRR.", "RKRKR", "RRRRR", "RRRRR", "RRRRR", "R.R.R"]
	for f: Array in FANTASMAS:
		var x := int(f[0])
		var z := int(f[1])
		var y0 := e + int(f[2])
		var livre := not _distancia_de_laje(g, x, z, 4)
		for dx in range(-3, 4):
			for dy in range(-1, 8):
				for dz in range(-1, 2):
					livre = livre and not m.has(Vector3i(x + dx, y0 + dy, z + dz))
		if not livre:
			continue
		for i in range(forma.size()):
			for j in range(5):
				var letra := forma[i].substr(j, 1)
				if letra != ".":
					m[Vector3i(x + j - 2, y0 + (forma.size() - 1 - i), z)] = (
						PRETO if letra == "K" else ROSA
					)


## Correntes do forro até as lajes altas e lanternas penduradas: cada laje de nível
## 1 ou mais fica presa por duas correntes (cantos opostos) ao teto, com lanterna;
## lanternas soltas nas correntes sobre a névoa.
static func _correntes_e_lanternas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for p: Array in ILHAS:
		var nivel := int(p[4])
		var grande := bool(p[5])
		if nivel == 0 and not grande:
			continue
		var x0 := int(p[0])
		var x1 := int(p[1])
		var z0 := int(p[2])
		var z1 := int(p[3])
		var pontos: Array[Vector2i] = [Vector2i(x0, z0), Vector2i(x1, z1)]
		if grande:
			pontos = [Vector2i(x0 + 1, z1 - 1), Vector2i(x1 - 1, z0 + 1)]
		for q: Vector2i in pontos:
			if not g.has(q):
				continue
			var y0 := e + nivel + 4
			for y in range(y0, forro + 1):
				if not m.has(Vector3i(q.x, y, q.y)):
					m[Vector3i(q.x, y, q.y)] = CORRENTE
			if not m.has(Vector3i(q.x, y0 - 1, q.y)) and (grande or (x0 + z0) % 2 == 0):
				m[Vector3i(q.x, y0 - 1, q.y)] = LANTERNA
	## Lanternas penduradas sobre a névoa, em correntes de comprimentos variados.
	for x in range(7, PX1, 8):
		for z in range(102, PZ1, 8):
			if x == DIVISORIA or _distancia_de_laje(g, x, z, 3):
				continue
			var livre := true
			for yy in range(e + 2, forro + 1):
				livre = livre and not m.has(Vector3i(x, yy, z))
			if not livre:
				continue
			var queda := 3 + _h(x, 1, z) % 6
			for yy in range(forro - queda, forro + 1):
				m[Vector3i(x, yy, z)] = CORRENTE
			m[Vector3i(x, forro - queda - 1, z)] = LANTERNA


## Bloco do mar de névoa: nuvem, ametista (névoa roxa) e brasas de cristal rosa
## (almas). Todos os três são "perigo" do piso de retorno.
static func _nevoa(x: int, z: int) -> int:
	if _h(x, 5, z) % 100 < 6:
		return ROSA
	## Manchas de névoa roxa de uns 4 x 4 blocos.
	if _h(x / 4, 6, z / 4) % 100 < 38 and _h(x, 7, z) % 100 < 80:
		return AMETISTA
	return NUVEM


# --- utilidades ------------------------------------------------------------------------


static func _topo_em(m: Dictionary, x: int, z: int, y0: int, y1: int) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
