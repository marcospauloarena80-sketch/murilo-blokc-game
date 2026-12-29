extends RefCounted
## Cenografia do Ginásio Sombrio (Consolidação 2, F-027; prancha "Ginásio Sombrio:
## Enzo em Destaque"). Chamada por TemaGinasio.cenografia ("auto") por cima do
## traçado do Normal, antes do remapeamento de materiais do tema
## (data/campanha/temas/dark.json). Mesmo traçado e medidas; o que muda:
##   - emblema de lua crescente (cor_do_emblema) no lugar da Poké Bola;
##   - castelo negro: basalto e pedra escura com telha preta, janelas âmbar,
##     ameias nas bordas dos telhados, torretas com chama de ametista, contrafortes
##     de cristal roxo, cascatas de energia roxa na fachada (a cascata d'água do
##     Normal vira a cascata de energia, animada) e jardim sombrio nos pátios
##     (obeliscos de cristal e postes de lanterna), com lanternões flanqueando o
##     caminho da entrada;
##   - interiores: tapete xadrez roxo no hall e piso xadrez preto, luas de cristal
##     nos pedestais do hall, lustres de lanternas em correntes, arena com xadrez
##     preto e lanternas nos cantos;
##   - percurso M1, "o abismo de energia": o chão é um poço de energia roxa
##     (cascata de energia, cristal e lodo roxos); torres de basalto sobem dele
##     com beirais de telha preta, ligadas por pontes de vigas e degraus
##     flutuantes; cascatas de energia caem do forro pelas paredes e lanternas
##     pendem de correntes. Cair na energia devolve à largada da etapa (ajuste do
##     tema, "piso_de_retorno"). Etapa 1: pontes com vãos pelo beiral oeste,
##     plataforma larga, degraus até o alto, ponte longa até o deck de Paula (6
##     acima do piso) e a descida até o portão 2. Etapa 2: pontes quebradas,
##     degraus até o mirante do baú e a descida até o portão 3.
## Cuidado: o remapeamento do tema roda DEPOIS; aqui só se põem ids que ele não
## troca (ou os que se quer trocar).
## Coordenadas da planta (y 0 = praça; o piso do prédio fica em "elevacao").
## Puro e determinístico.

const TRONCO: int = 4
const FOLHAS: int = 5
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CORRENTE: int = 48
const BASALTO: int = 71
const LODO: int = 75
const MARMORE: int = 77
const ROSA: int = 80
const AMETISTA: int = 81
const ARDOSIA: int = 82
const TELHA_PRETA: int = 89
const CASCATA_ENERGIA: int = 105

## Cores finais do emblema (dark.json): disco, lua e brilho do anel.
const FUNDO: int = PRETO
const LUA: int = MARMORE
const BRILHO: int = LODO
const CORES_EMBLEMA: Array[int] = [PRETO, MARMORE, LODO]

## Lua do emblema de raio 2 (5 x 5, de cima para baixo; F fundo, M lua; os cantos
## ficam fora do disco).
const PEQUENO: Array[String] = [".MMF.", "MMFFF", "MFFFF", "MMFFF", ".MMF."]

## Percurso do traçado: miolo x 3..66, z 97..146; divisória x 34; forro y+19.
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
const CENTRO := Rect2i(81, 51, 36, 36)
const LARGURA_PLANTA: int = 119

## Peças do percurso: [x0, x1, z0, z1, nível, tipo]. Tipos: "p" torre com beiral
## (pilar embaixo, lanternas nos cantos), "b" ponte de vigas, "d" degrau flutuante
## (pilar fino). O que não está aqui é energia (1 abaixo do piso). Vão de 1 ou 2
## blocos entre peças do mesmo nível (ou descendo) se vence com o pulo; vão de 1
## sobe 1.
const PECAS: Array = [
	## Etapa 1: largada diante da porta, beiral oeste em pontes com vãos de 2
	## (descendo para o sul), torre larga, 5 degraus para leste, a torre alta, a
	## ponte longa (nível 6) até o deck de Paula e os degraus de descida até o
	## portão 2.
	[4, 12, 97, 101, 0, "p"],
	[4, 6, 102, 108, 0, "b"],
	[4, 6, 111, 116, 0, "b"],
	[4, 6, 119, 124, 0, "b"],
	[4, 6, 127, 132, 0, "b"],
	[5, 14, 135, 143, 0, "p"],
	[16, 18, 138, 140, 1, "d"],
	[20, 22, 138, 140, 2, "d"],
	[24, 26, 138, 140, 3, "d"],
	[28, 30, 138, 140, 4, "d"],
	[28, 30, 134, 136, 5, "d"],
	[26, 33, 126, 132, 6, "p"],
	[29, 31, 115, 125, 6, "b"],
	[17, 31, 112, 114, 6, "b"],
	[9, 16, 110, 116, 6, "p"],
	[10, 12, 106, 108, 5, "d"],
	[14, 16, 106, 108, 4, "d"],
	[18, 20, 106, 108, 3, "d"],
	[22, 24, 106, 108, 2, "d"],
	[26, 28, 106, 108, 1, "d"],
	[30, 33, 100, 108, 0, "p"],
	## Etapa 2: torre de entrada, ponte quebrada para o sul, torre do meio, outra
	## ponte quebrada, ponte longa para leste, torre larga, 5 degraus para o norte,
	## o mirante do baú (nível 6) e a descida de 2 em 2 até o portão 3.
	[35, 41, 98, 106, 0, "p"],
	[37, 39, 107, 112, 0, "b"],
	[37, 39, 115, 121, 0, "b"],
	[35, 41, 122, 128, 0, "p"],
	[37, 39, 129, 132, 0, "b"],
	[37, 39, 135, 139, 0, "b"],
	[40, 49, 137, 139, 0, "b"],
	[50, 59, 134, 142, 0, "p"],
	[56, 58, 130, 132, 1, "d"],
	[56, 58, 126, 128, 2, "d"],
	[56, 58, 122, 124, 3, "d"],
	[56, 58, 118, 120, 4, "d"],
	[56, 58, 114, 116, 5, "d"],
	[54, 62, 104, 112, 6, "p"],
	[64, 66, 104, 106, 4, "d"],
	[64, 66, 108, 110, 2, "d"],
	[63, 66, 112, 118, 0, "p"],
]

## Cascatas de energia do forro até o abismo, coladas às paredes: [x, z0, z1].
const CASCATAS: Array = [
	[3, 103, 106],
	[3, 112, 115],
	[3, 120, 123],
	[3, 128, 131],
	[3, 136, 139],
	[3, 143, 145],
	[33, 110, 113],
	[33, 120, 124],
	[33, 130, 134],
	[33, 140, 144],
	[35, 100, 104],
	[35, 110, 114],
	[35, 124, 128],
	[35, 134, 137],
	[66, 98, 102],
	[66, 121, 125],
	[66, 128, 132],
	[66, 136, 140],
	[66, 143, 145],
]

## Vigas do forro (z de cada uma); vão a vão, x 3..33 e x 35..66.
const VIGAS: Array = [106, 114, 122, 130, 138]


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	paredes_de_castelo(m, e)
	telhados(m, e)
	cascatas_da_fachada(m, e)
	cascatas_laterais(m, e)
	jardins(c, m, e)
	torres(c, m, e)
	praca(c, m)
	interiores(c, m, e)


# --- emblema de lua crescente ------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_lua(u, v, raio)


## Cor do emblema no ponto (u, v) do disco de raio "raio" (v para cima): disco
## escuro, anel de brilho roxo na borda e lua crescente de mármore aberta para a
## direita. -1 = fora do disco (fica o aro aceso).
static func cor_da_lua(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio == 2:
		var letra: String = PEQUENO[2 - v].substr(u + 2, 1)
		return LUA if letra == "M" else FUNDO
	if d > raio - 0.5:
		return BRILHO
	var r0 := raio - 1.0
	var dentro_da_lua := Vector2(u + r0 * 0.05, v).length() <= r0 + 0.3
	var mordida := Vector2(u - r0 * 0.5, v).length() <= r0 * 0.84
	return LUA if dentro_da_lua and not mordida else FUNDO


# --- paredes de castelo ---------------------------------------------------------------


## Pedra negra mista: o tijolo vira basalto, telha preta, ardósia e blocos pretos
## (o remapeamento leva o resto à pedra escura); a moldura clara vira basalto aqui
## e ardósia no remapeamento.
static func paredes_de_castelo(m: Dictionary, e: int) -> void:
	var novos: Dictionary = {}
	for p: Vector3i in m:
		if p.y <= e or CENTRO.has_point(Vector2i(p.x, p.z)):
			continue
		var id: int = m[p]
		var h := _h(p.x, p.y, p.z) % 100
		if id == TIJOLO:
			if h < 24:
				novos[p] = BASALTO
			elif h < 34:
				novos[p] = TELHA_PRETA
			elif h < 40:
				novos[p] = ARDOSIA
			elif h < 44:
				novos[p] = PRETO
		elif id == CLARA:
			if h < 22:
				novos[p] = BASALTO
		elif id == JANELA:
			## Janelas estreitas: uma faixa acesa a cada quatro colunas, vitral de
			## cristal a cada doze; o resto é parede.
			var coluna := (p.x + p.z) % 12
			if coluna == 6:
				novos[p] = AMETISTA
			elif coluna % 4 != 0:
				novos[p] = BASALTO if h < 70 else ESCURA
	for p: Vector3i in novos:
		m[p] = novos[p]


## Cascatas de energia nas faces da frente das alas, ao lado das torres (como na
## fachada da prancha): faixas de 3 de largura, de cima da ala ao chão, coladas à
## parede da frente (z 9), com poça de energia no pé.
static func cascatas_da_fachada(m: Dictionary, e: int) -> void:
	for x0: int in [35, LARGURA_PLANTA - 38]:
		for x in range(x0, x0 + 3):
			var topo := _topo_em(m, x, 9, 0, 40)
			if topo < e + 8:
				continue
			for y in range(_topo_em(m, x, 8, 0, 6) + 1, topo):
				m[Vector3i(x, y, 8)] = CASCATA_ENERGIA
			for dz in range(5, 8):
				var base := _topo_em(m, x, dz, 0, 6)
				if base >= 0 and base <= e:
					m[Vector3i(x, base, dz)] = CASCATA_ENERGIA


## Cascatas de energia nas laterais (prancha, "Vista lateral"): faixas de 3 de
## largura coladas às paredes de fora, do alto ao chão, em z espaçados.
static func cascatas_laterais(m: Dictionary, e: int) -> void:
	for oeste: bool in [true, false]:
		for z0 in range(58, 150, 16):
			for z in range(z0, z0 + 3):
				var parede := -1
				for i in range(0, 7):
					var x := i if oeste else LARGURA_PLANTA - 1 - i
					if _topo_em(m, x, z, 0, 40) >= e + 8:
						parede = x
						break
				if parede < 1 or parede > LARGURA_PLANTA - 2:
					continue
				var fora := parede - 1 if oeste else parede + 1
				var topo := _topo_em(m, parede, z, 0, 40)
				for y in range(_topo_em(m, fora, z, 0, 6) + 1, topo):
					if not m.has(Vector3i(fora, y, z)):
						m[Vector3i(fora, y, z)] = CASCATA_ENERGIA
	## Fundos: o mesmo nas paredes de trás, em x espaçados.
	for x0 in range(12, LARGURA_PLANTA - 14, 14):
		for x in range(x0, x0 + 3):
			var parede := -1
			for i in range(0, 7):
				if _topo_em(m, x, 181 - i, 0, 40) >= e + 8:
					parede = 181 - i
					break
			if parede < 0 or parede > 180:
				continue
			var topo := _topo_em(m, x, parede, 0, 40)
			for y in range(_topo_em(m, x, parede + 1, 0, 6) + 1, topo):
				if not m.has(Vector3i(x, y, parede + 1)):
					m[Vector3i(x, y, parede + 1)] = CASCATA_ENERGIA


# --- telhados --------------------------------------------------------------------------


## Telhados planos (tampo de madeira ou de pedra escura): ameias (merlões pretos) nas
## bordas, pináculos de basalto com chama de ametista e torretas de castelo em
## grade, só onde cabe com folga.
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
	for k: Vector2i in chaves:
		var y0: int = cobertos[k]
		var d := int(dist.get(k, 8))
		if d == 0:
			## Ameia: merlão a cada dois blocos; a cada oito, um pináculo alto.
			if (k.x + k.y) % 16 == 0:
				pinaculo(m, Vector3i(k.x, y0, k.y), 2 + _h(k.x, y0, k.y) % 3)
			elif (k.x + k.y) % 2 == 0:
				m[Vector3i(k.x, y0 + 1, k.y)] = PRETO
				if (k.x + k.y) % 6 == 2:
					m[Vector3i(k.x, y0 + 2, k.y)] = PRETO
			continue
		if (k.x - 3) % 8 != 0 or (k.y - 3) % 8 != 0 or d < 3:
			continue
		if _plano(cobertos, k, 2):
			torreta(m, Vector3i(k.x, y0, k.y), 7 + _h(k.x, y0, k.y) % 6)


## Telhado plano (mesma altura) num quadrado de raio "raio" em torno de k.
static func _plano(cobertos: Dictionary, k: Vector2i, raio: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			if cobertos.get(Vector2i(k.x + dx, k.y + dz), -1) != cobertos[k]:
				return false
	return true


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


## Pináculo: fuste de basalto, anel preto e chama de ametista na ponta.
static func pinaculo(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dy in range(1, altura + 1):
		m[base + Vector3i(0, dy, 0)] = ARDOSIA if dy % 2 == 1 else BASALTO
	m[base + Vector3i(0, 2, 0)] = PRETO
	m[base + Vector3i(0, altura + 1, 0)] = AMETISTA
	m[base + Vector3i(0, altura + 2, 0)] = AMETISTA


## Torreta de castelo: fuste de 3 x 3 com seteiras de cristal, parapeito de
## merlões, e no meio a flecha de basalto com a chama de ametista e a lanterna.
static func torreta(m: Dictionary, base: Vector3i, altura: int) -> void:
	var topo := mini(altura - 2, 6)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
			for dy in range(2, topo):
				var seteira := (absi(dx) + absi(dz) == 1) and dy == 4
				m[base + Vector3i(dx, dy, dz)] = (
					AMETISTA if seteira else (BASALTO if (dx + dz + dy) % 2 == 0 else ESCURA)
				)
			m[base + Vector3i(dx, topo, dz)] = PRETO
	for dx: int in [-1, 1]:
		for dz: int in [-1, 1]:
			m[base + Vector3i(dx, topo + 1, dz)] = PRETO
	for dy in range(topo + 1, altura + 1):
		m[base + Vector3i(0, dy, 0)] = BASALTO if dy % 2 == 0 else ESCURA
	m[base + Vector3i(0, altura + 1, 0)] = AMETISTA
	m[base + Vector3i(0, altura + 2, 0)] = AMETISTA
	m[base + Vector3i(0, altura + 3, 0)] = LANTERNA


# --- jardins, torres e praça --------------------------------------------------------------


## Pátios da frente: jardim sombrio. Obeliscos de cristal roxo e postes de lanterna
## em fileiras, de ambos os lados (espelhados em x), longe do caminho do meio e
## das beiras.
static func jardins(_c: Dictionary, m: Dictionary, e: int) -> void:
	for lado: bool in [false, true]:
		for x in range(5, 31, 4):
			for z in range(13, 49, 4):
				if x >= 13 and x <= 21:
					continue
				var xx := LARGURA_PLANTA - 1 - x if lado else x
				_enfeite(m, Vector3i(xx, e, z + _h(x, 7, z) % 2), _h(x, 11, z))


## Enfeite sobre o gramado em "base" (piso): obelisco de cristal, poste de lanterna
## ou canteiro de cristais; só se a coluna e a vizinhança estão livres e o piso é
## grama ou terra.
static func _enfeite(m: Dictionary, base: Vector3i, h: int) -> void:
	var piso: int = m.get(base, 0)
	if piso != 1 and piso != 2 and piso != 74:
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(1, 6):
				if m.has(base + Vector3i(dx, dy, dz)):
					return
	var tipo := h % 4
	if tipo <= 1:
		## Obelisco: plinto de basalto e agulha de cristal.
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				m[base + Vector3i(dx, 1, dz)] = BASALTO
		m[base + Vector3i(0, 2, 0)] = ESCURA
		for dy in range(3, 6):
			m[base + Vector3i(0, dy, 0)] = AMETISTA
		m[base + Vector3i(0, 6, 0)] = ROSA
	elif tipo == 2:
		## Poste de lanterna: coluna de basalto, lanterna e capelo preto.
		m[base + Vector3i(0, 1, 0)] = ESCURA
		m[base + Vector3i(0, 2, 0)] = BASALTO
		m[base + Vector3i(0, 3, 0)] = BASALTO
		m[base + Vector3i(0, 4, 0)] = LANTERNA
		m[base + Vector3i(0, 5, 0)] = PRETO
	else:
		## Canteiro: pedra baixa com três cristais de alturas diferentes.
		m[base + Vector3i(0, 1, 0)] = ESCURA
		m[base + Vector3i(1, 1, 0)] = BASALTO
		m[base + Vector3i(-1, 1, 0)] = BASALTO
		m[base + Vector3i(0, 2, 0)] = AMETISTA
		m[base + Vector3i(0, 3, 0)] = AMETISTA
		m[base + Vector3i(1, 2, 0)] = AMETISTA
		m[base + Vector3i(-1, 2, 0)] = LANTERNA


## Torres monumentais: contrafortes de basalto com chama de ametista na frente de
## cada uma (a agulha do kit já vem em telha preta).
static func torres(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) != "torre_monumental":
			continue
		var r := GinasioMonumental.ret(a)
		for x: int in [r.position.x + 1, r.end.x - 2]:
			_contraforte(m, x, e)


## Contraforte da frente (z 8, antes da saia da torre): coluna de basalto do chão ao
## alto, mais larga embaixo, com veio de cristal e chama de ametista.
static func _contraforte(m: Dictionary, x: int, e: int) -> void:
	var t := _topo_em(m, x, 8, 0, e + 2)
	if t < 0:
		return
	for y in range(t + 1, e + 15):
		for dx in range(-1 if y < e + 6 else 0, 1 if y < e + 6 else 1):
			if not m.has(Vector3i(x + dx, y, 8)):
				m[Vector3i(x + dx, y, 8)] = AMETISTA if y % 5 == 2 else BASALTO
	m[Vector3i(x, e + 15, 8)] = AMETISTA
	m[Vector3i(x, e + 16, 8)] = AMETISTA


## Praça: obeliscos de cristal nos dois lados e grandes lanternas em pedestais
## ladeando o caminho (as piscinas da praça já vêm remapeadas).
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
					_enfeite(m, Vector3i(x, t, z), _h(x, 17, z))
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
			m[Vector3i(cx + dx, piso + 2, cz + dz)] = BASALTO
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


## Interiores: tapete xadrez roxo no meio do hall e piso xadrez preto no hall,
## recepção, corredor e portal (prancha, "Entrada"), luas de cristal e colunas no
## hall, lustres de lanternas, lanternas nos cantos do campo da arena.
static func interiores(c: Dictionary, m: Dictionary, e: int) -> void:
	var xadrez := ["hall", "recepcao", "corredor", "portal"]
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		var r := GinasioMonumental.ret(a).grow(-1)
		if xadrez.has(tipo):
			var meio := (r.position.x + r.end.x) / 2
			for x in range(r.position.x, r.end.x):
				for z in range(r.position.y, r.end.y):
					var p := Vector3i(x, e, z)
					if m.get(p, 0) != CLARA:
						continue
					var par := (x / 2 + z / 2) % 2 == 0
					if tipo == "hall" and absi(x - meio) <= 3:
						m[p] = AMETISTA if par else ARDOSIA
					else:
						m[p] = PRETO if par else BASALTO
		match tipo:
			"hall":
				_hall(a, m, e)
			"portal":
				_portal(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"vestiario", "recepcao", "loja":
				_lustres(m, e, r, 14)


static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	for z: int in [23, 31, 39]:
		_lua_de_cristal(m, Vector3i(r.position.x + 3, e, z), 1)
		_lua_de_cristal(m, Vector3i(r.end.x - 4, e, z), -1)
	## Colunas de cristal entre as luas.
	for z: int in [19, 27, 35, 43]:
		for x: int in [r.position.x + 3, r.end.x - 4]:
			if _livre(m, Vector3i(x, e + 1, z), 1, 8):
				_coluna_de_cristal(m, Vector3i(x, e, z), 7)
	_lustres(m, e, r.grow(-1), 18)


## Portal da arena: duas luas de cristal grandes de cada lado do caminho, abertas
## uma para a outra, antes do arco (a peça-símbolo do Sombrio no portal).
static func _portal(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y + 13
	_lua_de_cristal(m, Vector3i(r.position.x + 5, e, z), 1)
	_lua_de_cristal(m, Vector3i(r.end.x - 6, e, z), -1)


## Lua de cristal: plinto e a lua crescente de mármore (raio 3 do emblema), de pé no
## plano z-y e aberta para "lado" (+1 = para +z), vista de frente por quem anda
## pelo salão.
static func _lua_de_cristal(m: Dictionary, base: Vector3i, lado: int) -> void:
	if not _livre(m, base + Vector3i.UP, 1, 4):
		return
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
			m[base + Vector3i(dx, 2, dz)] = ESCURA
	for u in range(-4, 5):
		for v in range(-4, 5):
			if cor_da_lua(u, v, 4) == LUA:
				m[base + Vector3i(0, 8 + v, u * lado)] = LUA
	for dy in range(3, 7):
		m[base + Vector3i(0, dy, 0)] = BASALTO if dy != 5 else AMETISTA


## Coluna de cristal: fuste de pedra com veios de ametista e capitel aceso.
static func _coluna_de_cristal(m: Dictionary, base: Vector3i, altura: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = PRETO
	for dy in range(2, altura):
		m[base + Vector3i(0, dy, 0)] = AMETISTA if dy % 3 == 1 else BASALTO
	m[base + Vector3i(0, altura, 0)] = LANTERNA


static func _livre(m: Dictionary, base: Vector3i, raio: int, altura: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for dy in range(altura):
				if m.has(base + Vector3i(dx, dy, dz)):
					return false
	return true


## Lustres de lanternas: corrente do forro de "r" (sem passar por cima de nada), com um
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
				m[p] = PRETO if (x / 2 + z / 2) % 2 == 0 else BASALTO
	## Pedestais com lanterna nos 4 cantos do campo e lustres no forro.
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y - 2, campo.end.y + 1]:
			if _livre(m, Vector3i(cx, e + 1, cz), 1, 8):
				_lanternao_arena(m, Vector3i(cx, e, cz))
	_lustres(m, e, GinasioMonumental.ret(a).grow(-2), 11)


static func _lanternao_arena(m: Dictionary, base: Vector3i) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[base + Vector3i(dx, 1, dz)] = ESCURA
			m[base + Vector3i(dx, 2, dz)] = BASALTO
	m[base + Vector3i(0, 3, 0)] = LANTERNA
	m[base + Vector3i(0, 4, 0)] = LANTERNA
	for d: Vector3i in [
		Vector3i(1, 3, 0), Vector3i(-1, 3, 0), Vector3i(0, 3, 1), Vector3i(0, 3, -1)
	]:
		m[base + d] = PRETO
	m[base + Vector3i(0, 5, 0)] = AMETISTA


# --- percurso M1 (o abismo de energia) ---------------------------------------------------


## Percurso M1: as duas etapas do traçado (antes e depois da divisória). Piso =
## abismo de energia roxa, 1 abaixo do piso do prédio; torres, pontes e degraus o
## atravessam (PECAS). Pisar na energia (105, 81 ou 75) devolve à largada da etapa
## (ajuste do tema, piso_de_retorno).
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade_do_percurso()
	_construir(m, e, g)
	_cascatas(m, e, g)
	_vigas(m, e, g)
	_lanternas_penduradas(m, e, g)


## Grade do percurso: coluna -> [nível da superfície, índice da peça] (nível 0 =
## piso do prédio).
static func grade_do_percurso() -> Dictionary:
	var g: Dictionary = {}
	for i in range(PECAS.size()):
		var p: Array = PECAS[i]
		for x in range(int(p[0]), int(p[1]) + 1):
			for z in range(int(p[2]), int(p[3]) + 1):
				if _aparado(p, x, z):
					continue
				g[Vector2i(x, z)] = [int(p[4]), i]
	return g


## Torres grandes (7 x 7 ou mais) têm os cantos aparados: a silhueta de beiral.
static func _aparado(p: Array, x: int, z: int) -> bool:
	if String(p[5]) != "p" or int(p[1]) - int(p[0]) < 6 or int(p[3]) - int(p[2]) < 6:
		return false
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
			## Abismo de energia (_abismo), basalto embaixo.
			m[Vector3i(x, e - 1, z)] = _abismo(x, z)
			m[Vector3i(x, e - 2, z)] = BASALTO


static func _construir(m: Dictionary, e: int, g: Dictionary) -> void:
	for k: Vector2i in g:
		var nivel: int = g[k][0]
		var peca: Array = PECAS[g[k][1]]
		var tipo := String(peca[5])
		var borda := _borda(g, k)
		var topo := PRETO if borda else (TELHA_PRETA if (k.x / 2 + k.y / 2) % 2 == 0 else BASALTO)
		if tipo == "b":
			topo = PRETO if borda else BASALTO
		if borda and (k.x + k.y) % 3 == 0:
			topo = ESCURA
		if nivel == 0:
			m[Vector3i(k.x, e - 1, k.y)] = ESCURA
			m[Vector3i(k.x, e - 2, k.y)] = BASALTO
		else:
			m[Vector3i(k.x, e + nivel - 1, k.y)] = BASALTO if tipo != "b" else ESCURA
		m[Vector3i(k.x, e + nivel, k.y)] = topo
	for i in range(PECAS.size()):
		_pilar_e_beiral(m, e, g, i)


## Pilar da peça i (3 x 3 sob as torres, fino sob degraus, 1 x 1 de 7 em 7 sob as
## pontes) e o beiral da torre: duas fiadas de telha preta que se estreitam sob a
## laje, como o beiral invertido de um telhado de castelo.
static func _pilar_e_beiral(m: Dictionary, e: int, g: Dictionary, i: int) -> void:
	var p: Array = PECAS[i]
	var nivel := int(p[4])
	var tipo := String(p[5])
	var x0 := int(p[0])
	var x1 := int(p[1])
	var z0 := int(p[2])
	var z1 := int(p[3])
	if tipo == "p" and nivel > 0:
		## Beiral: sob a laje a telha preta recua de 1 em 1 (o beiral invertido).
		for q: Vector2i in g:
			if int(g[q][1]) != i:
				continue
			var d := mini(mini(q.x - x0, x1 - q.x), mini(q.y - z0, z1 - q.y))
			for k in range(1, mini(d, 3) + 1):
				var y := e + nivel - 1 - k
				if not m.has(Vector3i(q.x, y, q.y)):
					m[Vector3i(q.x, y, q.y)] = TELHA_PRETA if k == 1 else BASALTO
	var pilares: Array[Vector2i] = []
	if tipo == "p":
		var cx := (x0 + x1) / 2
		var cz := (z0 + z1) / 2
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				pilares.append(Vector2i(cx + dx, cz + dz))
	elif tipo == "d":
		pilares.append(Vector2i((x0 + x1) / 2, (z0 + z1) / 2))
	elif nivel > 0:
		var comprimento := maxi(x1 - x0, z1 - z0)
		for t in range(3, comprimento, 7):
			if x1 - x0 > z1 - z0:
				pilares.append(Vector2i(x0 + t, (z0 + z1) / 2))
			else:
				pilares.append(Vector2i((x0 + x1) / 2, z0 + t))
	for q: Vector2i in pilares:
		if _ocupada_por_outra(g, q, i):
			continue
		for y in range(e - 2, e + nivel - 1):
			var id := BASALTO
			if y % 4 == 1:
				id = PRETO
			m[Vector3i(q.x, y, q.y)] = id
	## Lanternas nos cantos das torres (pedestal de pedra e lanterna).
	if tipo == "p" and x1 - x0 >= 4 and z1 - z0 >= 4:
		for q: Vector2i in [
			Vector2i(x0 + 1, z0 + 1),
			Vector2i(x1 - 1, z0 + 1),
			Vector2i(x0 + 1, z1 - 1),
			Vector2i(x1 - 1, z1 - 1),
		]:
			if g.has(q) and int(g[q][1]) == i and not _perto_de_outra(g, q, i, 2):
				m[Vector3i(q.x, e + nivel + 1, q.y)] = ESCURA
				m[Vector3i(q.x, e + nivel + 2, q.y)] = LANTERNA


## Verdadeiro se há célula de OUTRA peça a até "raio" blocos de q: os pedestais não
## ficam onde uma ponte ou um degrau chega (ali se passa e se pula).
static func _perto_de_outra(g: Dictionary, q: Vector2i, i: int, raio: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			var k := Vector2i(q.x + dx, q.y + dz)
			if g.has(k) and int(g[k][1]) != i:
				return true
	return false


## Verdadeiro se (x, z) está na grade de OUTRA peça (o pilar não pode furá-la).
static func _ocupada_por_outra(g: Dictionary, q: Vector2i, i: int) -> bool:
	return g.has(q) and int(g[q][1]) != i


## Célula na beira: algum vizinho de 4 não tem superfície do mesmo nível.
static func _borda(g: Dictionary, k: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if not g.has(k + d) or g[k + d][0] != g[k][0]:
			return true
	return false


## Cascatas de energia do forro até o abismo (CASCATAS), coladas às paredes e às
## divisórias; saltam as colunas onde há peça do percurso.
static func _cascatas(m: Dictionary, e: int, g: Dictionary) -> void:
	for t: Array in CASCATAS:
		var x := int(t[0])
		for z in range(int(t[1]), int(t[2]) + 1):
			if g.has(Vector2i(x, z)):
				continue
			for y in range(e - 1, e + ALTURA_LIVRE + 1):
				m[Vector3i(x, y, z)] = CASCATA_ENERGIA


## Vigas do forro: viga de basalto de lado a lado em cada z de VIGAS, com cantoneira
## preta, e três lanternas penduradas em cada vão.
static func _vigas(m: Dictionary, e: int, g: Dictionary) -> void:
	for z: int in VIGAS:
		for lado: Array in [[PX0, 33], [35, PX1]]:
			var x0: int = lado[0]
			var x1: int = lado[1]
			for x in range(x0, x1 + 1):
				for dz in range(2):
					var p := Vector3i(x, e + 17, z + dz)
					if not m.has(p):
						m[p] = BASALTO if dz == 0 else PRETO
			## Três lanternas por vão (1/4, 1/2 e 3/4), bem acima das peças mais altas.
			for quarto in range(1, 4):
				var xl := x0 + (x1 - x0) * quarto / 4
				if g.has(Vector2i(xl, z)) or g.has(Vector2i(xl, z + 1)):
					continue
				for k in range(1, 4):
					m[Vector3i(xl, e + 17 - k, z)] = CORRENTE if k < 3 else LANTERNA


## Verdadeiro se há peça a até "raio" blocos (Chebyshev) de (x, z).
static func _distancia_de_laje(g: Dictionary, x: int, z: int, raio: int) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return true
	return false


## Lanternas penduradas em correntes de comprimentos variados sobre o abismo, longe
## das peças e das vigas.
static func _lanternas_penduradas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for x in range(6, PX1, 6):
		for z in range(101, PZ1, 6):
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


## Bloco do abismo: lodo roxo escuro, cristal ametista e cascata de energia, em manchas de
## uns 4 x 4 blocos. Os três são "perigo" do piso de retorno.
static func _abismo(x: int, z: int) -> int:
	var h := _h(x / 4, 6, z / 4) % 100
	if h < 25:
		return AMETISTA
	if h < 80:
		return LODO
	return CASCATA_ENERGIA


# --- utilidades ------------------------------------------------------------------------


static func _topo_em(m: Dictionary, x: int, z: int, y0: int, y1: int) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
