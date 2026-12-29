extends RefCounted
## Cenografia do Ginásio Metal (Consolidação 2, F-029; prancha "Apresentação do
## Ginásio Metal Industrial"), chamada por TemaGinasio.cenografia ("auto") por
## cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/steel.json). Fortaleza industrial de aço:
##   - emblema de engrenagem no lugar da Poké Bola (cor_do_emblema; o Centro
##     Pokémon fica com a Poké Bola);
##   - percurso M1+M2: o piso é um fosso de fluido azul (água: pisou, volta à
##     largada); o caminho são esteiras e passarelas de placas de metal, e três
##     elevadores verticais (PlataformaMovel com altura_ate, declarados em
##     moveis do tema) levam à plataforma da Vera, à passarela elevada da 2ª
##     etapa e de volta ao chão; engrenagens gigantes e tubos azuis nas paredes,
##     vigas com lanternas no forro;
##   - fora: chaminés de vapor na praça e no alto da fachada, engrenagens nas
##     paredes laterais, cascatas azuis, peça-símbolo do portal (engrenagem sobre
##     um arco entre dois pilares);
##   - sem tochas: a luz é "assada" nos blocos (faixa luminosa, lanterna, janela
##     acesa), para não passar do limite de luzes da Web.
## Coordenadas: as do mapa da planta (x, z do traçado; y já com a elevação no
## prédio). Puro e determinístico.

const AR: int = 0
const AGUA: int = 16
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const BRANCO_ANTIGO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const FAIXA: int = 46
const CORRENTE: int = 48
const MARMORE: int = 77
const PLACA: int = 78
const GRELHA: int = 79
const ARDOSIA: int = 82

## Emblema (steel.json: vermelho = fundo, branco = engrenagem, preto = contorno).
const FUNDO: int = PRETO
const ENGRENAGEM: int = MARMORE
const CONTORNO: int = ESCURA
## Engrenagens pequenas (torres, fachadas laterais) à mão: de cima para baixo.
const ENGRENAGEM_PEQUENA: Dictionary = {
	2: [".B.B.", "BBBBB", ".BRB.", "BBBBB", ".B.B."],
	3: ["B.BBB.B", ".BBBBB.", "BBBRBBB", ".BBRRB.", "BBBRBBB", ".BBBBB.", "B.BBB.B"],
}

## Percurso do traçado: interior x 3..66, z 97..146; divisória em x 34; forro a
## y + 18 (último bloco livre).
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Nível das plataformas (Vera, passarela, baú): o piso delas fica a 6 do chão.
const NIVEL_ALTO: int = 6
## Valor da grade: nível + 100 * modo (0 = quadrado xadrez, 1 = esteira com as
## ripas ao longo de x, 2 = ao longo de z, 3 = piso do poço do elevador).
const MODO_XADREZ: int = 0
const MODO_X: int = 1
const MODO_Z: int = 2
const MODO_POCO: int = 3
## Poços dos elevadores (E1: plataforma da Vera; E2 e E3: passarela elevada).
const POCOS: Array[Rect2i] = [Rect2i(11, 120, 3, 3), Rect2i(49, 138, 3, 3), Rect2i(59, 138, 3, 3)]
## Plataformas altas (nível 6): Vera, passarela elevada e mirante do baú.
const ALTOS: Array[Rect2i] = [Rect2i(9, 108, 8, 12), Rect2i(52, 139, 7, 2), Rect2i(54, 105, 5, 9)]

# --- emblema de engrenagem ------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_engrenagem(u, v, raio)


## Cor do emblema de engrenagem em (u, v) a partir do centro (v para cima).
static func cor_da_engrenagem(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if ENGRENAGEM_PEQUENA.has(raio):
		var desenho: Array = ENGRENAGEM_PEQUENA[raio]
		var linha := String(desenho[raio - v])
		return ENGRENAGEM if linha[u + raio] == "B" else FUNDO
	if d > raio - 0.5:
		return CONTORNO
	## Dentes na borda (8 nos discos médios, 12 nos grandes), corpo, furo central.
	var ponta := raio - (1.2 if raio >= 6 else 0.8)
	var corpo := ponta * 0.74
	var dentes := 12 if raio >= 9 else 8
	var fase := fposmod(atan2(float(v), float(u)) / (TAU / float(dentes)), 1.0)
	if d <= ponta * 0.26:
		return FUNDO
	if d <= corpo:
		return ENGRENAGEM
	if d <= ponta and fase < 0.5:
		return ENGRENAGEM
	return FUNDO


# --- cenografia -----------------------------------------------------------------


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
	_laterais_e_fundos(c, m, e)


# --- percurso M1 + M2 -----------------------------------------------------------


## Grade do percurso: retângulos [x0, z0, x1, z1] de nível n (esteiras, pontes,
## degraus, plataformas). Tudo fora deles é fosso (água: perigo).
static func grade() -> Dictionary:
	var g: Dictionary = {}
	## --- 1ª etapa (x 3..33): da entrada (portão 1, x 6..10) até a Vera e ao portão 2 ---
	_r(g, 5, 97, 11, 101, 0, MODO_XADREZ)  ## pad da largada
	_r(g, 12, 100, 29, 101, 0, MODO_X)  ## esteira leste
	_r(g, 28, 102, 29, 122, 0, MODO_Z)  ## esteira sul
	_r(g, 28, 124, 29, 138, 0, MODO_Z)  ## depois do salto (z 123)
	_r(g, 26, 139, 31, 143, 0, MODO_XADREZ)  ## pad do canto
	_r(g, 20, 139, 25, 140, 0, MODO_X)  ## esteira oeste
	_r(g, 14, 139, 18, 140, 0, MODO_X)  ## depois do salto (x 19)
	_r(g, 11, 123, 13, 140, 0, MODO_Z)  ## esteira norte, até o elevador E1
	_r(g, 11, 120, 13, 122, 0, MODO_POCO)  ## poço do E1 (sobe à plataforma da Vera)
	_r(g, 9, 108, 16, 119, NIVEL_ALTO, MODO_XADREZ)  ## plataforma da Vera
	_r(g, 30, 101, 33, 104, 0, MODO_XADREZ)  ## pad do portão 2
	## --- 2ª etapa (x 35..66): do portão 2 ao portão 3 (x 67, z 112..115) ---
	_r(g, 35, 100, 40, 105, 0, MODO_XADREZ)  ## pad da largada
	_r(g, 41, 103, 52, 104, 0, MODO_X)
	_r(g, 51, 105, 52, 123, 0, MODO_Z)
	_r(g, 46, 124, 56, 125, 0, MODO_X)  ## salto em x 45
	_r(g, 40, 124, 44, 125, 0, MODO_X)
	_r(g, 40, 126, 41, 140, 0, MODO_Z)
	_r(g, 42, 139, 48, 140, 0, MODO_X)  ## até o elevador E2
	_r(g, 49, 138, 51, 140, 0, MODO_POCO)  ## poço do E2 (sobe à passarela elevada)
	_r(g, 52, 139, 58, 140, NIVEL_ALTO, MODO_X)  ## passarela elevada
	_r(g, 59, 138, 61, 140, 0, MODO_POCO)  ## poço do E3 (desce da passarela)
	_r(g, 60, 129, 61, 137, 0, MODO_Z)
	_r(g, 60, 112, 61, 127, 0, MODO_Z)  ## salto em z 128
	_r(g, 62, 111, 66, 116, 0, MODO_XADREZ)  ## pad do portão 3
	for k in range(5):  ## escada até o mirante do baú (x 55..56, z 122 -> 114)
		_r(g, 55, 122 - 2 * k, 56, 123 - 2 * k, k + 1, MODO_XADREZ)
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


## Percurso: limpa o miolo do traçado do Normal e monta o fosso de fluido, as
## esteiras, as plataformas, os poços dos elevadores e a decoração.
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
	_elevadores(m, e)
	_vigas(m, e, g)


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
			## Fundo do fosso: grelha de painéis acesos sob o fluido.
			m[Vector3i(x, e - 1, z)] = GRELHA
			m[Vector3i(x, e, z)] = ARDOSIA


## Uma coluna do percurso. Nível 0 = só o tampo no piso (esteira com ripas ou
## xadrez); degraus de ardósia com a placa em cima; plataformas altas ficam
## penduradas (o fosso passa por baixo, o fluido é perigo). O poço do elevador
## não tem piso: o ar no nível do piso e o fluido um bloco abaixo, para que
## quem entrar com a plataforma fora do lugar caia no fluido e volte à largada
## (em vez de ficar preso entre a plataforma que desce e um piso).
static func _peca(m: Dictionary, e: int, x: int, z: int, valor: int) -> void:
	var nivel := nivel_de(valor)
	var modo := modo_de(valor)
	if modo == MODO_POCO:
		m.erase(Vector3i(x, e, z))
		m[Vector3i(x, e - 1, z)] = AGUA
		return
	if nivel == NIVEL_ALTO:
		m[Vector3i(x, e, z)] = AGUA
		m[Vector3i(x, e + nivel, z)] = PLACA if (x + z) % 2 == 0 else ESCURA
		return
	for y in range(e, e + nivel):
		m[Vector3i(x, y, z)] = ARDOSIA
	m[Vector3i(x, e + nivel, z)] = _tampo(x, z, nivel, modo)


static func _tampo(x: int, z: int, nivel: int, modo: int) -> int:
	if nivel > 0:
		return PLACA
	match modo:
		MODO_X:
			return PRETO if x % 3 == 0 else PLACA
		MODO_Z:
			return PRETO if z % 3 == 0 else PLACA
	return PLACA if (x / 2 + z / 2) % 2 == 0 else ESCURA


## Nenhuma célula da grade a "folga" blocos de (x, z) em qualquer direção.
static func _livre_de_ponte(g: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return false
	return true


## Decoração do percurso: engrenagens gigantes e tubos azuis nas paredes e
## lanternas penduradas por correntes (luz "assada", sem tocha).
static func _decorar_percurso(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	## Engrenagens: nas duas faces da divisória e nas paredes de fora da etapa.
	var planos: Array = [
		[PX0, 112, 6],
		[PX0, 134, 5],
		[DIVISORIA - 1, 126, 6],
		[DIVISORIA + 1, 118, 6],
		[DIVISORIA + 1, 138, 5],
		[PX1, 126, 6],
		[PX1, 142, 4]
	]
	for p: Array in planos:
		engrenagem(m, "x", Vector3i(int(p[0]), e + 11, int(p[1])), int(p[2]))
	## Tubos azuis (cascatas) nas paredes, entre as engrenagens; caem no fosso.
	for z in range(105, PZ1, 10):
		for x: int in [PX0, PX1, DIVISORIA - 1, DIVISORIA + 1]:
			var lado := 1 if x == PX0 or x == DIVISORIA + 1 else -1
			if _perto_de_engrenagem(planos, x, z):
				continue
			if _livre_de_ponte(g, x, z, 2) and _livre_de_ponte(g, x + lado, z, 2):
				for dz in range(-1, 2):
					for y in range(e + 1, forro - 1):
						m[Vector3i(x, y, z + dz)] = CASCATA


static func _perto_de_engrenagem(planos: Array, x: int, z: int) -> bool:
	for p: Array in planos:
		if int(p[0]) == x and absi(int(p[1]) - z) <= int(p[2]) + 2:
			return true
	return false


## Viga de aço de parede a parede no forro, com rebites e lanternas penduradas.
static func _vigas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for z in range(105, PZ1, 12):
		for x in range(PX0, PX1 + 1):
			if x == DIVISORIA:
				continue
			m[Vector3i(x, forro, z)] = PLACA
			if x % 4 == 0:
				m[Vector3i(x, forro - 1, z)] = ESCURA
			if x % 8 == 4 and _livre_de_ponte(g, x, z, 0):
				m[Vector3i(x, forro - 1, z)] = CORRENTE
				m[Vector3i(x, forro - 2, z)] = CORRENTE
				m[Vector3i(x, forro - 3, z)] = LANTERNA


## Engrenagem vertical em relevo de espessura 1. plano "x": a face fica em
## x = centro.x e o disco se estende em z; plano "z": em z = centro.z, em x.
## Corpo de placa, aro escuro, dentes de ardósia e miolo aceso (faixa laranja).
static func engrenagem(m: Dictionary, plano: String, centro: Vector3i, raio: int) -> void:
	var dentes := 12 if raio >= 6 else 8
	var ponta := float(raio)
	var corpo := ponta * 0.78
	for u in range(-raio - 1, raio + 2):
		for v in range(-raio - 1, raio + 2):
			var d := Vector2(u, v).length()
			var id := AR
			var fase := fposmod(atan2(float(v), float(u)) / (TAU / float(dentes)), 1.0)
			if d <= ponta * 0.20:
				id = FAIXA
			elif d <= ponta * 0.34:
				id = PRETO
			elif d <= corpo - 1.0:
				id = PLACA
			elif d <= corpo:
				id = ESCURA
			elif d <= ponta + 0.4 and fase < 0.5:
				id = ARDOSIA
			if id == AR:
				continue
			var p := Vector3i(centro.x, centro.y + v, centro.z + u)
			if plano == "z":
				p = Vector3i(centro.x + u, centro.y + v, centro.z)
			m[p] = id


## Pilares dos elevadores e viga de comando: cantos livres de cada poço.
static func _elevadores(m: Dictionary, e: int) -> void:
	for r: Rect2i in POCOS:
		for dx: int in [-1, r.size.x]:
			for dz: int in [-1, r.size.y]:
				var x := r.position.x + dx
				var z := r.position.y + dz
				## Só onde é fosso: nunca sobre plataforma ou esteira.
				if int(m.get(Vector3i(x, e, z), AR)) != AGUA:
					continue
				if m.has(Vector3i(x, e + NIVEL_ALTO, z)):
					continue
				for y in range(e, e + 12):
					m[Vector3i(x, y, z)] = ARDOSIA if y % 4 != 3 else FAIXA
				m[Vector3i(x, e + 12, z)] = CORRENTE
				m[Vector3i(x, e + 13, z)] = LANTERNA


## Plataformas altas: pilares de ardósia com topo aceso (nos cantos e no meio dos
## lados longos) e guarda-corpo de cerca em volta, menos nas bocas (poços e
## escada), para ninguém sair do piso a não ser pelo elevador ou pela escada.
static func _plataformas(m: Dictionary, e: int, g: Dictionary) -> void:
	for r: Rect2i in ALTOS:
		var apoios: Array[Vector2i] = [
			r.position,
			Vector2i(r.end.x - 1, r.position.y),
			Vector2i(r.position.x, r.end.y - 1),
			r.end - Vector2i.ONE,
		]
		if r.size.x > 4 and r.size.y > 4:
			apoios.append(Vector2i(r.position.x, r.position.y + r.size.y / 2))
			apoios.append(Vector2i(r.end.x - 1, r.position.y + r.size.y / 2))
		else:
			apoios.append(Vector2i(r.position.x + r.size.x / 2, r.position.y))
			apoios.append(Vector2i(r.position.x + r.size.x / 2, r.end.y - 1))
		for k: Vector2i in apoios:
			## O apoio só vale onde a plataforma é de fato fosso por baixo.
			for y in range(e, e + NIVEL_ALTO):
				m[Vector3i(k.x, y, k.y)] = ARDOSIA
			m[Vector3i(k.x, e + NIVEL_ALTO, k.y)] = FAIXA
		if r.size.y <= 3:
			## Passarela estreita: o guarda-corpo fica fora do piso, nos dois lados
			## longos (as pontas dão nos poços dos elevadores).
			for x in range(r.position.x, r.end.x):
				m[Vector3i(x, e + NIVEL_ALTO + 1, r.position.y - 1)] = CERCA
				m[Vector3i(x, e + NIVEL_ALTO + 1, r.end.y)] = CERCA
			continue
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


# --- peças de fora --------------------------------------------------------------


## Chaminé de vapor: base de ardósia 3 x 3, fuste de placas com cintas laranja,
## boca escura no alto com a lanterna.
static func chamine(m: Dictionary, x: int, y_piso: int, z: int, altura: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, y_piso + 1, z + dz)] = ARDOSIA
	for y in range(y_piso + 2, y_piso + altura + 1):
		m[Vector3i(x, y, z)] = FAIXA if (y - y_piso) % 4 == 0 else PLACA
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			if absi(dx) + absi(dz) <= 1:
				m[Vector3i(x + dx, y_piso + altura + 1, z + dz)] = ESCURA
	m[Vector3i(x, y_piso + altura + 1, z)] = PRETO
	m[Vector3i(x, y_piso + altura + 2, z)] = LANTERNA


## Poste de luz: pedestal de ardósia com a lanterna em cima, só em chão livre.
static func poste_de_luz(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	if not m.has(Vector3i(x, y_piso, z)) or m.has(Vector3i(x, y_piso + 1, z)):
		return
	m[Vector3i(x, y_piso + 1, z)] = ARDOSIA
	m[Vector3i(x, y_piso + 2, z)] = ARDOSIA
	m[Vector3i(x, y_piso + 3, z)] = LANTERNA


static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Praça: caminho de ardósia com frisos laranja da escada à rua, postes de luz e
## chaminés de vapor nos cantos.
static func _praca(a: Dictionary, m: Dictionary) -> void:
	var r := GinasioMonumental.ret(a)
	for z in range(r.position.y, r.end.y):
		for x in range(53, 66):
			var p := Vector3i(x, 0, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != ESCURA:
				continue
			m[p] = FAIXA if (x == 53 or x == 65) else (PLACA if (x + z) % 4 < 2 else ESCURA)
	for z: int in [1, 4, 7]:
		for x: int in [52, 66]:
			poste_de_luz(m, x, 0, z)
	for x: int in [14, 40, 78, 104]:
		var y := topo(m, x, 3, 0, 4)
		if y >= 0:
			chamine(m, x, y, 3, 9)


## Fachada do hall: chaminés de vapor espaçadas no alto da frente e postes de luz
## dos dois lados da porta.
static func _fachada(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y
	var y_topo := topo(m, r.position.x, z, e)
	for x in range(r.position.x, r.end.x):
		var t := topo(m, x, z, e)
		if t < 0 or t < y_topo - 1 or (x - r.position.x) % 10 != 0:
			continue
		for dy in range(1, 5):
			m[Vector3i(x, t + dy, z)] = PLACA
		m[Vector3i(x, t + 3, z)] = FAIXA
		m[Vector3i(x, t + 5, z)] = PRETO
		m[Vector3i(x, t + 6, z)] = LANTERNA
	var porta: Array = a["porta"]
	for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
		poste_de_luz(m, x, e, z - 1)
	## Cascatas azuis dos dois lados do emblema (prancha, "Fachada"): descem do
	## alto da frente, junto aos estandartes, até as poças do pé da escada.
	for x: int in [int(porta[0]) - 8, int(porta[1]) + 7]:
		var t := topo(m, x, z, e)
		if t > e + 6:
			for dx in range(2):
				queda(m, x + dx, z - 1, e + 1, t - 1)


## Hall: piso xadrez de placa e ardósia, com o friso laranja que leva à porta
## (prancha, "Entrada"), engrenagens em relevo entre os estandartes das paredes.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a).grow(-1)
	var porta: Array = a["porta"]
	var meio := (int(porta[0]) + int(porta[1])) / 2
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != BRANCO_ANTIGO:
				continue
			var linha := x == int(porta[0]) or x == int(porta[1])
			var tracejado := x == meio and z % 4 < 2
			var xadrez := ESCURA if (x / 3 + z / 3) % 2 == 0 else PLACA
			m[p] = FAIXA if (linha or tracejado) else xadrez
	var ra := GinasioMonumental.ret(a)
	for z: int in [23, 39]:
		engrenagem(m, "x", Vector3i(ra.position.x + 1, e + 9, z), 3)
		engrenagem(m, "x", Vector3i(ra.end.x - 2, e + 9, z), 3)


## Arena: campo de placas e ardósia com friso laranja em volta e a linha do meio.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var meio_z := campo.position.y + campo.size.y / 2
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != BRANCO_ANTIGO:
				continue
			var borda := (
				x == campo.position.x
				or x == campo.end.x - 1
				or z == campo.position.y
				or z == campo.end.y - 1
			)
			var xadrez := ESCURA if (x / 2 + z / 2) % 2 == 0 else ARDOSIA
			m[p] = FAIXA if borda or (z == meio_z and x % 4 < 2) else xadrez


## Peça-símbolo do portal da zona: uma engrenagem gigante de placas sobre um arco
## de aço entre as duas chaminés das torres da guarita.
static func _peca_do_portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var x0 := r.position.x - 2
	var x1 := r.position.x + PortalZona.LARGURA + 1
	var z := r.position.y + 3
	for x: int in [x0, x1]:
		chamine(m, x, e, z, 18)
	## Arco de aço entre as pontas das duas chaminés, por cima da guarita.
	var y := e + 20
	for x in range(x0 + 1, x1):
		for yy in range(y, y + 2):
			if not m.has(Vector3i(x, yy, z)):
				m[Vector3i(x, yy, z)] = PLACA if (x / 2) % 2 == 0 else ESCURA
	engrenagem(m, "z", Vector3i((x0 + x1) / 2, y + 8, z), 7)


## Queda de água de y_alto até y_baixo na coluna (x, z), com a poça no pé.
static func queda(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


## Cascatas azuis e engrenagens de relevo nas fachadas laterais e nos fundos,
## como as da prancha (vistas lateral e traseira), com poça no embasamento.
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
	## Engrenagens de relevo, com o raio ajustado à altura da parede.
	for z: int in [20, 40, 68, 112, 140]:
		for x: int in [xo, xl]:
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			var raio := mini(6, (t - e - 2) / 2)
			if raio >= 3:
				engrenagem(m, "x", Vector3i(x, e + 1 + (t - e) / 2, z), raio)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := topo(m, x, zf - 1, e)
			if t > e + 3:
				queda(m, x, zf, e, t - 1)
				queda(m, x + 1, zf, e, t - 2)
