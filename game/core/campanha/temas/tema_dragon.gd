extends RefCounted
## Cenografia do Ginásio Dragão (Consolidação 2, F-030; prancha "Ginásio Dragão:
## Projeto Oriental"), chamada por TemaGinasio.cenografia ("auto") por cima do
## traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/dragon.json). Mesmo traçado e medidas; o que muda:
##   - emblema de dragão (cabeça de perfil, turquesa aceso sobre fundo escuro)
##     no lugar da Poké Bola (cor_do_emblema); o Centro Pokémon fica com ela;
##   - percurso M1+M2, "o rio dos pagodes": o piso é um rio (água, 16: pisou,
##     volta à largada); o caminho são pontes de tábua, um arco, pavilhões de
##     telhado vermelho e telhados de pagode, e três barcos-lanterna verticais
##     (PlataformaMovel com altura_ate, declarados em "moveis" do tema) levam à
##     plataforma da Renata e aos telhados da 2ª etapa; cascatas e relevos de
##     dragão nas paredes, vigas vermelhas e lanternas no forro;
##   - fora: pórtico torii na praça, estátuas de dragão nos pátios e no hall,
##     cerejeiras, cascatas nas torres e nas laterais, peça-símbolo do portal
##     (pórtico vermelho com o emblema do dragão entre dois pilares);
##   - sem tochas: a luz é "assada" nos blocos (lanterna, faixa luminosa, janela
##     acesa), para não passar do limite de luzes da Web.
## Cuidado: o remapeamento do tema roda DEPOIS; aqui se põem ids finais (os que
## ele não troca: 31, 32, 23, 66 e 68 viram outra coisa).
## Coordenadas da planta (y 0 = praça; o piso do prédio fica em "elevacao").
## Puro e determinístico.

const AR: int = 0
const AGUA: int = 16
const CERCA: int = 30
const ESCURA: int = 33
const VERMELHO: int = 34
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const CASCATA: int = 43
const TELHA: int = 45
const FAIXA: int = 46
const CORRENTE: int = 48
const BASALTO: int = 71
const MARMORE: int = 77
const ARDOSIA: int = 82
const TELHA_VERDE: int = 95
const TELHA_LAJE: int = 61
const FOLHA_ROSA: int = 80  ## cristal rosa: copa de cerejeira
const FOLHA_FLORIDA: int = 111
const TABUA_CLARA: int = 112
const TRONCO: int = 4

## Telões da arena do Normal (faixa de y e meia largura em z) que a cabeça substitui.
const Y_TELAO: Vector2i = Vector2i(14, 23)
const MEIA_TELAO: int = 6

## Emblema (dragon.json): fundo preto, dragão de cascata (turquesa aceso), olho
## vermelho.
const FUNDO: int = PRETO
const DRAGAO: int = CASCATA
const OLHO: int = VERMELHO

## Emblema de raio 2 (5 x 5) e de raio 3 (7 x 7), de cima para baixo: "B" dragão,
## "E" olho, "." fundo.
const EMBLEMA_2: Array[String] = ["B.B..", ".BBB.", ".BEBB", ".BBB.", "BB..."]
const EMBLEMA_3: Array[String] = [
	"B.B....",
	".BBB...",
	".BBEBBB",
	".BBBBB.",
	"BBB.BB.",
	"BB.....",
	".BB....",
]

## Percurso do traçado: interior x 3..66, z 97..146; divisória em x 34; forro a
## y + 18 (último bloco livre).
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Nível das plataformas altas (Renata, telhados, mirante): 6 acima do piso.
const NIVEL_ALTO: int = 6
## Valor da grade: nível + 100 * modo.
const MODO_XADREZ: int = 0
const MODO_X: int = 1
const MODO_Z: int = 2
const MODO_POCO: int = 3
const MODO_DEGRAU: int = 4
const MODO_ARCO: int = 5
const MODO_TELHADO: int = 6
## Poços dos barcos-lanterna (B1: plataforma da Renata; B2 e B3: telhados).
const POCOS: Array[Rect2i] = [Rect2i(11, 120, 3, 3), Rect2i(47, 138, 3, 3), Rect2i(59, 138, 3, 3)]
## Plataformas altas com guarda-corpo: Renata e mirante do baú (nível 6).
const ALTOS: Array[Rect2i] = [Rect2i(9, 108, 8, 12), Rect2i(54, 105, 5, 9)]
## Pavilhões (pisos de pedra com telhado de pagode): largadas, ilhas e pátios.
const PAVILHOES: Array[Rect2i] = [
	Rect2i(5, 97, 7, 5),
	Rect2i(20, 97, 7, 7),
	Rect2i(19, 111, 7, 6),
	Rect2i(19, 122, 7, 6),
	Rect2i(35, 100, 6, 6),
	Rect2i(47, 101, 6, 6),
]
## Sem postes de ponte junto à escada do mirante: serviriam de degrau para pular
## do mirante ao caminho do portão 3 sem os barcos.
const SEM_POSTES := Rect2i(55, 112, 5, 14)
## Arco do 1º trecho (x 22..23): cota de cada z de 104 a 110.
const ARCO_Z0: int = 104
const ARCO_NIVEIS: Array[int] = [1, 2, 3, 3, 3, 2, 1]

## Cabeça de dragão (estátua), camadas de baixo para cima; cada camada tem 6
## linhas (d = 0 é a ponta do focinho, 5 a nuca) de 7 colunas (largura). S pedra
## clara, s pedra escura, W dente, R língua, T juba turquesa, E olho aceso,
## K narina.
const CABECA: Array = [
	[".SSSSS.", ".SSSSS.", "SSSSSSS", "SSSSSSS", ".SSSSS.", "..SSS.."],
	[".W.R.W.", ".W.R.W.", "S.RRR.S", "SSSSSSS", ".SSSSS.", "..SSS.."],
	[".W...W.", ".W...W.", "S.....S", "SSSSSSS", ".SSSSS.", "..SSS.."],
	[".SSSSS.", "SSSSSSS", "SSSSSSS", "SSSSSSS", "SSSSSSS", ".SSSSS."],
	[".SKSKS.", "SSSSSSS", "SESSSES", "SSSSSSS", "SSSSSSS", ".SSSSS."],
	["..SSS..", ".SSSSS.", "WSSSSSW", "TSSSSST", "TSSSSST", ".TTTTT."],
	[".......", "..SSS..", ".......", "W..S..W", "T..S..T", ".TTTTT."],
	[".......", ".......", ".......", ".......", "W.....W", ".TTTTT."],
]
const CORES_CABECA: Dictionary = {
	"S": ARDOSIA,
	"s": BASALTO,
	"W": MARMORE,
	"R": VERMELHO,
	"T": CASCATA,
	"E": VERMELHO,
	"K": PRETO,
}

# --- emblema de dragão ------------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_do_dragao(u, v, raio)


## Cor do emblema em (u, v) a partir do centro (v para cima). Cabeça de dragão de
## perfil (focinho à direita, chifres para trás, pescoço curvando para baixo),
## desenhada com elipses e segmentos; -1 = fora do disco (fica o aro aceso).
static func cor_do_dragao(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio == 2:
		return _do_desenho(EMBLEMA_2, u, v, 2)
	if raio == 3:
		return _do_desenho(EMBLEMA_3, u, v, 3)
	var s := float(raio) - 0.2
	var p := Vector2(float(u) / s * 0.95 + 0.10, float(v) / s * 0.95 - 0.02)
	var c := false
	c = c or _elipse(p, -0.10, 0.12, 0.50, 0.38)
	c = c or _elipse(p, 0.50, 0.08, 0.42, 0.19)
	c = c or _elipse(p, 0.44, -0.30, 0.36, 0.12)
	c = c or _segmento(p, Vector2(-0.25, -0.1), Vector2(-0.35, -0.45), 0.24)
	c = c or _segmento(p, Vector2(-0.35, -0.45), Vector2(-0.58, -0.78), 0.20)
	c = c or _segmento(p, Vector2(-0.58, -0.78), Vector2(-0.12, -0.90), 0.13)
	c = c or _segmento(p, Vector2(-0.28, 0.46), Vector2(-0.62, 0.66), 0.13)
	c = c or _segmento(p, Vector2(-0.62, 0.66), Vector2(-0.92, 0.66), 0.08)
	c = c or _segmento(p, Vector2(0.02, 0.52), Vector2(-0.15, 0.88), 0.10)
	c = c or _segmento(p, Vector2(0.80, 0.0), Vector2(0.95, -0.5), 0.05)
	if p.x >= 0.05 and p.x <= 0.95 and absf(p.y + 0.12) <= 0.07:
		c = false
	if c and (p - Vector2(0.15, 0.24)).length() <= 0.10:
		return OLHO
	return DRAGAO if c else FUNDO


static func _do_desenho(desenho: Array[String], u: int, v: int, raio: int) -> int:
	var ch := desenho[raio - v][u + raio]
	if ch == "E":
		return OLHO
	return DRAGAO if ch == "B" else FUNDO


static func _elipse(p: Vector2, cx: float, cy: float, rx: float, ry: float) -> bool:
	return pow((p.x - cx) / rx, 2.0) + pow((p.y - cy) / ry, 2.0) <= 1.0


static func _segmento(p: Vector2, a: Vector2, b: Vector2, largura: float) -> bool:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return (p - (a + ab * t)).length() <= largura


# --- cenografia -------------------------------------------------------------------


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"hall":
				_hall(a, m, e)
				_fachada(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"praca":
				_praca(a, m)
			"portal_zona":
				_peca_do_portal(GinasioMonumental.ret(a), m, e)
	_patios(m, e)
	_laterais_e_fundos(c, m, e)


# --- percurso M1 + M2 -------------------------------------------------------------


## Grade do percurso: retângulos de nível n e modo. Tudo fora deles é rio (água:
## perigo). Valor = nível + 100 * modo.
static func grade() -> Dictionary:
	var g: Dictionary = {}
	## --- 1ª etapa (x 3..33): da porta (portão 1, x 6..10) até a Renata e ao portão 2 ---
	_r(g, 5, 97, 11, 101, 0, MODO_XADREZ)  ## pavilhão da largada
	_r(g, 12, 99, 17, 100, 0, MODO_X)  ## ponte leste
	_r(g, 20, 97, 26, 103, 0, MODO_XADREZ)  ## pavilhão da ilha (vão de 2 em x 18..19)
	_r(g, 27, 101, 29, 102, 0, MODO_X)  ## ponte ao portão 2
	_r(g, 30, 101, 33, 104, 0, MODO_XADREZ)  ## pátio do portão 2
	for k in range(ARCO_NIVEIS.size()):  ## ponte em arco (x 22..23)
		_r(g, 22, ARCO_Z0 + k, 23, ARCO_Z0 + k, ARCO_NIVEIS[k], MODO_ARCO)
	_r(g, 19, 111, 25, 116, 0, MODO_XADREZ)  ## pavilhão do meio
	_r(g, 21, 117, 22, 119, 0, MODO_Z)  ## ponte sul (vão de 2 em z 120..121)
	_r(g, 19, 122, 25, 127, 0, MODO_XADREZ)  ## pavilhão do canto
	_r(g, 14, 122, 18, 123, 0, MODO_X)  ## ponte oeste, até o barco B1
	_r(g, 11, 120, 13, 122, 0, MODO_POCO)  ## poço do B1 (sobe à plataforma da Renata)
	_r(g, 9, 108, 16, 119, NIVEL_ALTO, MODO_XADREZ)  ## plataforma da Renata
	## --- 2ª etapa (x 35..66): do portão 2 ao portão 3 (x 67, z 112..115) ---
	_r(g, 35, 100, 40, 105, 0, MODO_XADREZ)  ## pavilhão da largada
	_r(g, 41, 103, 44, 104, 0, MODO_X)  ## vão de 2 em x 45..46
	_r(g, 47, 101, 52, 106, 0, MODO_XADREZ)  ## pavilhão da ilha
	_r(g, 50, 107, 51, 113, 0, MODO_Z)  ## vão de 2 em z 114..115
	_r(g, 50, 116, 51, 123, 0, MODO_Z)
	_r(g, 46, 124, 56, 125, 0, MODO_X)  ## calçada (escada do mirante em x 55..56)
	_r(g, 40, 124, 44, 125, 0, MODO_X)  ## vão de 1 em x 45
	_r(g, 40, 126, 41, 140, 0, MODO_Z)
	_r(g, 42, 139, 46, 140, 0, MODO_X)  ## até o barco B2
	_r(g, 47, 138, 49, 140, 0, MODO_POCO)  ## poço do B2 (sobe aos telhados)
	_r(g, 50, 138, 52, 140, NIVEL_ALTO, MODO_TELHADO)  ## telhado 1 (vão de 1 em x 53)
	_r(g, 54, 137, 58, 141, NIVEL_ALTO, MODO_TELHADO)  ## telhado 2
	_r(g, 59, 138, 61, 140, 0, MODO_POCO)  ## poço do B3 (desce dos telhados)
	_r(g, 60, 129, 61, 137, 0, MODO_Z)
	_r(g, 60, 112, 61, 126, 0, MODO_Z)  ## vão de 2 em z 127..128
	_r(g, 62, 111, 66, 116, 0, MODO_XADREZ)  ## pátio do portão 3
	for k in range(5):  ## escada até o mirante do baú (x 55..56, z 122 -> 114)
		_r(g, 55, 122 - 2 * k, 56, 123 - 2 * k, k + 1, MODO_DEGRAU)
	_r(g, 54, 105, 58, 113, NIVEL_ALTO, MODO_XADREZ)  ## mirante do baú
	return g


static func _r(g: Dictionary, x0: int, z0: int, x1: int, z1: int, nivel: int, modo: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			g[Vector2i(x, z)] = nivel + 100 * modo


static func nivel_de(valor: int) -> int:
	return valor % 100


static func modo_de(valor: int) -> int:
	return valor / 100


## Percurso: limpa o miolo do traçado do Normal e monta o rio, as pontes, os
## pavilhões, as plataformas, os poços dos barcos e a decoração.
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade()
	_decorar_percurso(m, e, g)
	_plataformas(m, e, g)
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			var k := Vector2i(x, z)
			if g.has(k):
				_peca(m, e, x, z, int(g[k]))
			else:
				m[Vector3i(x, e, z)] = AGUA
	_pavilhoes(m, e)
	_arco(m, e)
	_postes_das_pontes(m, e, g)
	_barcos(m, e)
	_vigas(m, e, g)
	_telhados_de_pagode(m, e)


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
			## Leito do rio: ardósia sob a água.
			m[Vector3i(x, e - 1, z)] = ARDOSIA
			m[Vector3i(x, e, z)] = ARDOSIA


## Uma coluna do percurso. Nível 0 = só o tampo no piso; degraus sólidos de pedra
## com a tábua em cima; arco e plataformas altas ficam suspensos (o rio passa por
## baixo, e a água é perigo). O poço do barco não tem piso: ar no nível do piso e
## água um bloco abaixo, para que quem entrar com a plataforma fora do lugar caia
## na água e volte à largada (em vez de ficar preso).
static func _peca(m: Dictionary, e: int, x: int, z: int, valor: int) -> void:
	var nivel := nivel_de(valor)
	var modo := modo_de(valor)
	if modo == MODO_POCO:
		m.erase(Vector3i(x, e, z))
		m[Vector3i(x, e - 1, z)] = AGUA
		return
	if nivel > 0 and modo != MODO_DEGRAU:
		m[Vector3i(x, e, z)] = AGUA
		m[Vector3i(x, e + nivel, z)] = _tampo(x, z, modo)
		return
	for y in range(e, e + nivel):
		m[Vector3i(x, y, z)] = BASALTO
	m[Vector3i(x, e + nivel, z)] = _tampo(x, z, modo)


static func _tampo(x: int, z: int, modo: int) -> int:
	match modo:
		MODO_TELHADO:
			return TELHA if (x + z) % 2 == 0 else TELHA_LAJE
		MODO_ARCO, MODO_DEGRAU:
			return TABUA_CLARA if (x + z) % 2 == 0 else MADEIRA
		MODO_X:
			return MADEIRA if x % 3 == 0 else TABUA_CLARA
		MODO_Z:
			return MADEIRA if z % 3 == 0 else TABUA_CLARA
	return MARMORE if (x / 2 + z / 2) % 2 == 0 else ARDOSIA


## Nenhuma célula da grade a "folga" blocos de (x, z) em qualquer direção.
static func _livre_de_ponte(g: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return false
	return true


## Decoração do percurso: relevos de dragão e cascatas nas paredes.
static func _decorar_percurso(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	## Dragões em relevo (emblema de raio 6): nas duas faces da divisória e nas
	## paredes de fora das etapas.
	var planos: Array = [
		[DIVISORIA - 1, 132, 6, true],
		[DIVISORIA + 1, 118, 6, true],
		[DIVISORIA + 1, 134, 5, true],
		[PX0, 112, 6, true],
		[PX0, 136, 5, true],
		[PX1, 126, 6, true],
		[PX1, 106, 5, true],
	]
	for p: Array in planos:
		GinasioMonumental.emblema_com_aro(m, int(p[1]), e + 10, int(p[0]), int(p[2]), bool(p[3]))
	## Cascatas (turquesa) nas paredes, entre os relevos; caem no rio.
	for z in range(103, PZ1, 10):
		for x: int in [PX0, PX1, DIVISORIA - 1, DIVISORIA + 1]:
			var lado := 1 if x == PX0 or x == DIVISORIA + 1 else -1
			if _perto_de_relevo(planos, x, z):
				continue
			if _livre_de_ponte(g, x, z, 2) and _livre_de_ponte(g, x + lado, z, 2):
				for dz in range(-1, 2):
					for y in range(e + 1, forro - 1):
						m[Vector3i(x, y, z + dz)] = CASCATA
	## Pagodes de fundo: cascatas e relevos nas paredes z = 97 e 146.
	for x: int in [14, 26, 44, 58]:
		for z: int in [PZ0, PZ1]:
			var lado := 1 if z == PZ0 else -1
			if _livre_de_ponte(g, x, z + lado, 1) and _livre_de_ponte(g, x + 1, z + lado * 2, 1):
				for dx in range(2):
					for y in range(e + 6, forro - 1):
						m[Vector3i(x + dx, y, z)] = CASCATA


static func _perto_de_relevo(planos: Array, x: int, z: int) -> bool:
	for p: Array in planos:
		if int(p[0]) == x and absi(int(p[1]) - z) <= int(p[2]) + 2:
			return true
	return false


## Vigas vermelhas de parede a parede no forro, com cintas escuras e lanternas
## penduradas por correntes (luz "assada").
static func _vigas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for z in range(105, PZ1, 12):
		for x in range(PX0, PX1 + 1):
			if x == DIVISORIA:
				continue
			m[Vector3i(x, forro, z)] = VERMELHO
			if x % 4 == 0:
				m[Vector3i(x, forro - 1, z)] = MADEIRA
			if x % 8 == 4 and _livre_de_ponte(g, x, z, 0):
				m[Vector3i(x, forro - 1, z)] = CORRENTE
				m[Vector3i(x, forro - 2, z)] = CORRENTE
				m[Vector3i(x, forro - 3, z)] = LANTERNA


## Pavilhão: 4 pilares vermelhos nos cantos do piso, viga em volta e telhado de
## pagode de 3 níveis (o de cima turquesa), com lanternas penduradas.
static func _pavilhoes(m: Dictionary, e: int) -> void:
	for r: Rect2i in PAVILHOES:
		telhado_pagode(m, e, r, 5)
	## Postes de luz nos pátios dos portões (sem telhado).
	for r: Rect2i in [Rect2i(30, 101, 4, 4), Rect2i(62, 111, 5, 6)]:
		for k: Vector2i in _cantos(r):
			m[Vector3i(k.x, e + 1, k.y)] = VERMELHO
			m[Vector3i(k.x, e + 2, k.y)] = VERMELHO
			m[Vector3i(k.x, e + 3, k.y)] = LANTERNA


static func _cantos(r: Rect2i) -> Array[Vector2i]:
	return [
		r.position,
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		r.end - Vector2i.ONE,
	]


## Telhado de pagode sobre o retângulo r (y do piso e): pilares de altura h, viga,
## beiral largo, 2º nível e topo turquesa com a lanterna.
static func telhado_pagode(m: Dictionary, e: int, r: Rect2i, h: int) -> void:
	for k: Vector2i in _cantos(r):
		for y in range(e + 1, e + h + 1):
			m[Vector3i(k.x, y, k.y)] = VERMELHO
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			if x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1:
				m[Vector3i(x, e + h, z)] = MADEIRA if (x + z) % 2 == 0 else VERMELHO
	var camadas: Array = [[1, TELHA], [0, TELHA], [-1, TELHA_VERDE]]
	for i in range(camadas.size()):
		var c: Array = camadas[i]
		var sob := r.grow(int(c[0]))
		if sob.size.x < 1 or sob.size.y < 1:
			continue
		for x in range(sob.position.x, sob.end.x):
			for z in range(sob.position.y, sob.end.y):
				m[Vector3i(x, e + h + 1 + i, z)] = int(c[1])
	var centro := Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
	m[Vector3i(centro.x, e + h + 4, centro.y)] = TELHA_VERDE
	m[Vector3i(centro.x, e + h + 5, centro.y)] = LANTERNA
	var g := r.grow(1)
	for k: Vector2i in _cantos(g):
		m[Vector3i(k.x, e + h, k.y)] = LANTERNA


## Ponte em arco (x 22..23, z 104..110): o parapeito vermelho acompanha a curva.
static func _arco(m: Dictionary, e: int) -> void:
	for k in range(ARCO_NIVEIS.size()):
		var z := ARCO_Z0 + k
		for x: int in [21, 24]:
			for y in range(e, e + ARCO_NIVEIS[k] + 2):
				m[Vector3i(x, y, z)] = VERMELHO
			if k % 3 == 0:
				m[Vector3i(x, e + ARCO_NIVEIS[k] + 2, z)] = LANTERNA


## Pilares de ponte: poste vermelho com lanterna no rio, ao lado das pontes de
## tábua, de 4 em 4 blocos, só em água livre fora da grade.
static func _postes_das_pontes(m: Dictionary, e: int, g: Dictionary) -> void:
	for k: Vector2i in g:
		var valor := int(g[k])
		var modo := modo_de(valor)
		if nivel_de(valor) != 0 or (modo != MODO_X and modo != MODO_Z):
			continue
		if (k.x if modo == MODO_X else k.y) % 4 != 0:
			continue
		var lados: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1)]
		if modo == MODO_Z:
			lados = [Vector2i(-1, 0), Vector2i(1, 0)]
		for d: Vector2i in lados:
			var q := k + d
			while g.has(q):
				q += d
			if SEM_POSTES.has_point(q):
				continue
			if (
				int(m.get(Vector3i(q.x, e, q.y), AGUA)) != AGUA
				or not _livre_de_ponte(g, q.x, q.y, 0)
			):
				continue
			for y in range(e, e + 3):
				m[Vector3i(q.x, y, q.y)] = VERMELHO
			m[Vector3i(q.x, e + 3, q.y)] = LANTERNA


## Barcos-lanterna: pilares vermelhos com lanterna nos cantos livres de cada poço
## e uma corrente com lanterna sobre ele (a plataforma é a do M2).
static func _barcos(m: Dictionary, e: int) -> void:
	for r: Rect2i in POCOS:
		for dx: int in [-1, r.size.x]:
			for dz: int in [-1, r.size.y]:
				var x := r.position.x + dx
				var z := r.position.y + dz
				## Só onde é rio: nunca sobre plataforma ou ponte.
				if int(m.get(Vector3i(x, e, z), AR)) != AGUA:
					continue
				if m.has(Vector3i(x, e + NIVEL_ALTO, z)):
					continue
				for y in range(e + 1, e + 12):
					m[Vector3i(x, y, z)] = VERMELHO if y % 4 != 3 else FAIXA
				m[Vector3i(x, e + 12, z)] = CORRENTE
				m[Vector3i(x, e + 13, z)] = LANTERNA


## Telhados do 2º trecho e da plataforma da Renata: lanternas nas quinas.
static func _telhados_de_pagode(m: Dictionary, e: int) -> void:
	for r: Rect2i in [Rect2i(54, 137, 5, 5), Rect2i(50, 138, 3, 3)]:
		for k: Vector2i in _cantos(r):
			m[Vector3i(k.x, e + NIVEL_ALTO + 1, k.y)] = LANTERNA
	## Mirante do baú: pagode sobre pilares (o baú fica sob o telhado).
	var mirante := Rect2i(54, 105, 5, 9)
	for k: Vector2i in _cantos(mirante):
		for y in range(e + NIVEL_ALTO + 1, e + NIVEL_ALTO + 5):
			m[Vector3i(k.x, y, k.y)] = VERMELHO
	_cobertura(m, e + NIVEL_ALTO + 4, mirante)


static func _cobertura(m: Dictionary, y_base: int, r: Rect2i) -> void:
	var camadas: Array = [[1, TELHA], [0, TELHA], [-1, TELHA_VERDE]]
	for i in range(camadas.size()):
		var c: Array = camadas[i]
		var sob := r.grow(int(c[0]))
		if sob.size.x < 1 or sob.size.y < 1:
			continue
		for x in range(sob.position.x, sob.end.x):
			for z in range(sob.position.y, sob.end.y):
				m[Vector3i(x, y_base + 1 + i, z)] = int(c[1])
	var centro := Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
	m[Vector3i(centro.x, y_base + 4, centro.y)] = TELHA_VERDE
	m[Vector3i(centro.x, y_base + 5, centro.y)] = LANTERNA


## Plataformas altas: pilares vermelhos com topo aceso (nos cantos e no meio dos
## lados longos) e guarda-corpo de cerca em volta, menos nas bocas (poços e
## escada), para ninguém sair do piso a não ser pelo barco ou pela escada.
static func _plataformas(m: Dictionary, e: int, g: Dictionary) -> void:
	for r: Rect2i in ALTOS:
		var apoios: Array[Vector2i] = _cantos(r)
		if r.size.x > 4 and r.size.y > 4:
			apoios.append(Vector2i(r.position.x, r.position.y + r.size.y / 2))
			apoios.append(Vector2i(r.end.x - 1, r.position.y + r.size.y / 2))
		for k: Vector2i in apoios:
			for y in range(e, e + NIVEL_ALTO):
				m[Vector3i(k.x, y, k.y)] = VERMELHO
			m[Vector3i(k.x, e + NIVEL_ALTO, k.y)] = FAIXA
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				var borda := (
					x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
				)
				if not borda:
					continue
				var boca := false
				for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var q := Vector2i(x, z) + d
					if r.has_point(q):
						continue
					if _em_poco(q) or (g.has(q) and nivel_de(int(g[q])) == NIVEL_ALTO - 1):
						boca = true
				if not boca:
					m[Vector3i(x, e + NIVEL_ALTO + 1, z)] = CERCA


static func _em_poco(q: Vector2i) -> bool:
	for r: Rect2i in POCOS:
		if r.has_point(q):
			return true
	return false


# --- peças de fora ----------------------------------------------------------------


static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Estátua de dragão: plinto de pedra com friso aceso, pescoço e a cabeça de boca
## aberta (CABECA) virada para "frente" f (vetor da planta). x, z: ponta do
## focinho; y_piso: chão. Largura 7 (perpendicular a f), comprimento 8 (6 de
## cabeça e 2 de plinto na frente), altura 12.
static func estatua(m: Dictionary, x: int, y_piso: int, z: int, f: Vector2i) -> void:
	var dir := Vector2i(f.y, -f.x)
	for d in range(-1, 7):
		for xo in range(-3, 4):
			var borda := d == -1 or d == 6 or absi(xo) == 3
			var p := Vector3i(x - f.x * d + dir.x * xo, y_piso + 1, z - f.y * d + dir.y * xo)
			m[p] = BASALTO
			m[p + Vector3i.UP] = FAIXA if borda else ARDOSIA
	## Pescoço: coluna de 3 x 3 atrás.
	for d in range(3, 6):
		for xo in range(-1, 2):
			for y in range(y_piso + 3, y_piso + 5):
				m[Vector3i(x - f.x * d + dir.x * xo, y, z - f.y * d + dir.y * xo)] = ARDOSIA
	cabeca(m, x, y_piso + 5, z, f, 1, 1, 1)


## Cabeça de dragão (CABECA) com o focinho em (x, y, z) virada para f, ampliada
## por (largura, altura, profundidade) = (lw, lh, ld) (inteiros: cada bloco do
## desenho vira lw x lh x ld).
static func cabeca(
	m: Dictionary, x: int, y: int, z: int, f: Vector2i, lw: int, lh: int, ld: int
) -> void:
	var dir := Vector2i(f.y, -f.x)
	for h in range(CABECA.size() * lh):
		var camada: Array = CABECA[h / lh]
		for d in range(6 * ld):
			var linha := String(camada[d / ld])
			for k in range(7 * lw):
				var ch := linha[k / lw]
				if ch == ".":
					continue
				var xo := k - (7 * lw) / 2
				var p := Vector3i(x - f.x * d + dir.x * xo, y + h, z - f.y * d + dir.y * xo)
				m[p] = int(CORES_CABECA[ch])


## Lanterna de pedra (ishidoro): base, fuste, câmara acesa e chapéu.
static func lanterna_de_pedra(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	if m.has(Vector3i(x, y_piso + 1, z)):
		return
	m[Vector3i(x, y_piso + 1, z)] = ARDOSIA
	m[Vector3i(x, y_piso + 2, z)] = BASALTO
	m[Vector3i(x, y_piso + 3, z)] = LANTERNA
	m[Vector3i(x, y_piso + 4, z)] = TELHA_VERDE


## Pórtico torii: dois pilares vermelhos, travessa escura e viga de cima com as
## pontas erguidas. Largura entre os pilares "meio_vao" de cada lado do eixo cx.
static func torii(m: Dictionary, cx: int, z: int, y_piso: int, meio_vao: int, altura: int) -> void:
	for lado: int in [-1, 1]:
		var xp := cx + lado * meio_vao
		for dz in range(2):
			for y in range(y_piso + 1, y_piso + altura + 1):
				m[Vector3i(xp, y, z + dz)] = VERMELHO
			m[Vector3i(xp, y_piso + 1, z + dz)] = BASALTO
			m[Vector3i(xp, y_piso + 2, z + dz)] = BASALTO
	var x0 := cx - meio_vao - 2
	var x1 := cx + meio_vao + 2
	for x in range(x0, x1 + 1):
		for dz in range(2):
			m[Vector3i(x, y_piso + altura - 1, z + dz)] = PRETO
			m[Vector3i(x, y_piso + altura, z + dz)] = VERMELHO
			m[Vector3i(x, y_piso + altura + 1, z + dz)] = PRETO
	for x in range(x0 + 1, x1):
		var ponta := x <= x0 + 2 or x >= x1 - 2
		for dz in range(2):
			m[Vector3i(x, y_piso + altura + 2, z + dz)] = VERMELHO if ponta else PRETO
	for lado: int in [-1, 1]:
		for dz in range(2):
			m[Vector3i(cx + lado * (meio_vao + 2), y_piso + altura + 3, z + dz)] = VERMELHO
	## Travessa do meio (nuki) e a placa de lanterna no centro.
	for x in range(cx - meio_vao + 1, cx + meio_vao):
		m[Vector3i(x, y_piso + altura - 4, z)] = VERMELHO
	m[Vector3i(cx, y_piso + altura - 5, z)] = LANTERNA


## Árvore de cerejeira: tronco curvo e copa larga de folhas floridas.
static func cerejeira(m: Dictionary, x: int, y_piso: int, z: int, altura: int) -> void:
	for y in range(y_piso + 1, y_piso + altura + 1):
		m[Vector3i(x, y, z)] = TRONCO
	var topo_y := y_piso + altura
	for dx in range(-3, 4):
		for dz in range(-3, 4):
			for dy in range(-1, 3):
				var d := Vector3(dx, dy * 1.5, dz).length()
				if d <= 3.3 - float(maxi(dy, 0)) * 0.7:
					var p := Vector3i(x + dx, topo_y + dy, z + dz)
					if not m.has(p):
						m[p] = FOLHA_ROSA if (dx + dz + dy) % 4 != 0 else FOLHA_FLORIDA


## Praça: pórtico torii sobre o caminho, cerejeiras nas beiras e lanternas de
## pedra de cada lado da escada.
static func _praca(a: Dictionary, m: Dictionary) -> void:
	var r := GinasioMonumental.ret(a)
	torii(m, 59, r.position.y + 5, 0, 6, 8)
	for x: int in [40, 78]:
		var t := topo(m, x, r.position.y + 2, 0, 4)
		if t >= 0:
			cerejeira(m, x, t, r.position.y + 2, 5)
	for x: int in [51, 67]:
		lanterna_de_pedra(m, x, 0, r.position.y + 1)
	for x: int in [8, 110]:
		var t := topo(m, x, r.position.y + 3, 0, 4)
		if t >= 0:
			cerejeira(m, x, t, r.position.y + 3, 4)


## Estátuas de dragão nos dois pátios da frente, viradas para a rua (z menor).
static func _patios(m: Dictionary, e: int) -> void:
	for x: int in [14, 104]:
		estatua(m, x, e, 36, Vector2i(0, -1))


## Fachada do hall: lanternas de pedra dos dois lados da porta e cascatas
## turquesa dos dois lados do emblema (prancha, "Fachada").
static func _fachada(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y
	var porta: Array = a["porta"]
	for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
		lanterna_de_pedra(m, x, e, z - 1)
	for x: int in [int(porta[0]) - 8, int(porta[1]) + 7]:
		var t := topo(m, x, z, e)
		if t > e + 6:
			for dx in range(2):
				queda(m, x + dx, z - 1, e + 1, t - 1)


## Hall: estátuas de dragão ladeando o tapete, viradas para a porta, e a pérola
## do dragão no lugar da Poké Bola suspensa.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var lustres: Array = a.get("lustres", [])
	if not lustres.is_empty():
		var zp := (int(lustres[0]) + int(lustres[-1])) / 2
		_perola(m, Vector3i(59, 13, zp), 4)
	var r := GinasioMonumental.ret(a).grow(-1)
	var porta: Array = a["porta"]
	var meio := (int(porta[0]) + int(porta[1])) / 2
	for x: int in [meio - 9, meio + 9]:
		estatua(m, x, e, r.end.y - 8, Vector2i(0, -1))


## Pérola do dragão suspensa: esfera de cascata (turquesa aceso) com a cinta
## dourada e uma borla vermelha; substitui a Poké Bola do Normal (raio 4).
static func _perola(m: Dictionary, c: Vector3i, raio: int) -> void:
	for dx in range(-raio - 1, raio + 2):
		for dy in range(-raio - 1, raio + 2):
			for dz in range(-raio - 1, raio + 2):
				var d := Vector3(dx, dy, dz).length()
				if d > raio + 0.6:
					continue
				var p := c + Vector3i(dx, dy, dz)
				if d > raio - 0.5 and dy == 0:
					m[p] = FAIXA
				elif d > raio - 1.2 and absi(dx) + absi(dz) <= 1 and dy < 0:
					m[p] = FAIXA
				else:
					m[p] = CASCATA
	for dy in range(raio + 1, raio + 4):
		m[c + Vector3i(0, -dy, 0)] = VERMELHO


## Arena (prancha 7): no lugar dos telões das paredes laterais, uma cabeça de
## dragão gigante (14 x 12, saindo 6 da parede) entre duas cascatas turquesa,
## olhando para o campo.
static func _arena(a: Dictionary, m: Dictionary, _e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var cz := campo.position.y + campo.size.y / 2
	var eixo := int(a.get("eixo", 91))
	var x_oeste := GinasioMonumental.ret(a).position.x + 1
	var x_leste := 2 * eixo - x_oeste
	for z in range(cz - MEIA_TELAO - 1, cz + MEIA_TELAO + 2):
		for y in range(Y_TELAO.x - 1, Y_TELAO.y + 2):
			for x: int in [x_oeste, x_leste]:
				m.erase(Vector3i(x, y, z))
	for lado: int in [1, -1]:
		var x_parede := x_oeste if lado == 1 else x_leste
		cabeca(m, x_parede + lado * 6, Y_TELAO.x, cz, Vector2i(lado, 0), 2, 2, 1)
		for dz: int in [-MEIA_TELAO - 1, MEIA_TELAO]:
			for dd in range(2):
				for y in range(Y_TELAO.x - 1, Y_TELAO.y + 6):
					m[Vector3i(x_parede, y, cz + dz + dd)] = CASCATA


## Peça-símbolo do portal da zona: dois pilares vermelhos coroados nas pontas da
## guarita e o emblema do dragão sobre uma viga.
static func _peca_do_portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var x0 := r.position.x - 2
	var x1 := r.position.x + PortalZona.LARGURA + 1
	var z := r.position.y + 3
	for x: int in [x0, x1]:
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for y in range(e + 1, e + 19):
					m[Vector3i(x + dx, y, z + dz)] = VERMELHO if (dx + dz) % 2 == 0 else BASALTO
		telhado_pagode(m, e + 18, Rect2i(x - 1, z - 1, 3, 3), 1)
	var y := e + 20
	for x in range(x0 + 2, x1 - 1):
		for yy in range(y, y + 2):
			m[Vector3i(x, yy, z)] = VERMELHO if yy == y else PRETO
	GinasioMonumental.emblema_com_aro(m, (x0 + x1) / 2, y + 8, z, 6)


## Queda de água de y_alto até y_baixo na coluna (x, z), com a poça no pé.
static func queda(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


## Cascatas e dragões em relevo nas fachadas laterais e nos fundos, com poça no
## embasamento (prancha, vistas lateral e traseira).
static func _laterais_e_fundos(c: Dictionary, m: Dictionary, e: int) -> void:
	var predio := Rect2i()
	var arena := Rect2i()
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "embasamento":
			predio = GinasioMonumental.ret(a["predio"])
		elif String(a["tipo"]) == "arena_monumental":
			arena = GinasioMonumental.ret(a)
	if predio.size == Vector2i.ZERO:
		return
	var xo := predio.position.x - 1
	var xl := predio.end.x
	for z: int in [30, 53, 84, 100, 124]:
		for x: int in [xo, xl]:
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			if t > e + 3:
				queda(m, x, z, e, t - 1)
				queda(m, x, z + 1, e, t - 2)
	for z: int in [20, 40, 68, 112, 140]:
		for x: int in [xo, xl]:
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			var raio := mini(6, (t - e - 2) / 2)
			if raio >= 3:
				GinasioMonumental.emblema_com_aro(m, z, e + 1 + (t - e) / 2, x, raio, true)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := topo(m, x, zf - 1, e)
			if t > e + 3:
				queda(m, x, zf, e, t - 1)
				queda(m, x + 1, zf, e, t - 2)
