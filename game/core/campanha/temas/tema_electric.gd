extends RefCounted
## Cenografia do Ginásio Elétrico (Consolidação 2, F-023; prancha "Ginásio
## Elétrico_ Arena de Energia"), chamada por TemaGinasio.cenografia ("auto") por
## cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/electric.json). Castelo preto e amarelo com:
##   - emblema de raio no lugar da Poké Bola: o gerador desenha cada disco direto
##     com cor_do_emblema (F0a parte 3); o Centro Pokémon fica com a Poké Bola;
##   - percurso M1: o piso é de painéis de energia (perigo: pisou, volta à
##     largada) e o caminho seguro são pontes luminosas de lã amarela, com saltos
##     de um bloco, uma escada até a plataforma da Usina (Otávio) e outra até o
##     baú da 2ª etapa; cascatas de energia nas paredes e postes de energia;
##   - sem tochas: a luz é "assada" nos blocos (faixa luminosa, lã amarela,
##     lanternas), para não passar do limite de luzes da Web.
## Coordenadas: as do mapa da planta (x, z do traçado; y já com a elevação no
## prédio). Puro e determinístico.

const AR: int = 0
const BRANCO_ANTIGO: int = 35
const TRONCO: int = 4
const AGUA: int = 16
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const FAIXA: int = 46
const CORRENTE: int = 48
const PLACA_METAL: int = 78
const PAINEL: int = 79
const ARDOSIA: int = 82
const AMARELO: int = 86
const CASCATA_ENERGIA: int = 105

## Emblema (electric.json: vermelho = fundo, branco = raio, preto = contorno).
const FUNDO: int = PRETO
const RAIO: int = AMARELO
const CONTORNO: int = ESCURA
## Raio do emblema (polígono em coordenadas do disco, de -1 a 1; v para cima).
const POLIGONO_RAIO: Array[Vector2] = [
	Vector2(-0.10, 1.0),
	Vector2(0.50, 1.0),
	Vector2(0.15, 0.15),
	Vector2(0.50, 0.15),
	Vector2(-0.40, -1.0),
	Vector2(-0.10, -0.10),
	Vector2(-0.45, -0.10),
]
## Raios pequenos (torres, fachadas laterais) à mão: de cima para baixo.
const RAIO_PEQUENO: Dictionary = {
	2: ["..BB.", ".BB..", ".BBB.", "..B..", ".B..."],
	3: ["..BBB..", "..BB...", ".BBB...", ".BBBBB.", "...BB..", "..BB...", ".BB...."],
}

## Percurso do traçado: interior x 3..66, z 97..146; divisória em x 34; forro a
## y + 19 (ALTURA_LIVRE do piso até o último bloco livre).
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Nível da plataforma da Usina (Otávio, altura 8) e da do baú (altura 8).
const NIVEL_PLATAFORMA: int = 6
## Peças da grade do percurso: (x, z) -> nível da superfície (0 = ponte no
## piso; 1 a 6 = degraus e plataformas). O resto é painel de energia (perigo).
const BAIXO: int = -1

# --- emblema de raio ----------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_do_raio(u, v, raio)


## Cor do emblema de raio em (u, v) a partir do centro (v para cima).
static func cor_do_raio(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if RAIO_PEQUENO.has(raio):
		var desenho: Array = RAIO_PEQUENO[raio]
		var linha := String(desenho[raio - v])
		return RAIO if linha[u + raio] == "B" else FUNDO
	if d > raio - 0.5:
		return CONTORNO
	## Anel amarelo (prancha: o raio dentro de um anel aceso) nos discos grandes.
	if raio >= 6 and d > raio - 1.5:
		return RAIO
	var escala := raio - (2.2 if raio >= 6 else 0.8)
	return RAIO if Geometry2D.is_point_in_polygon(Vector2(u, v) / escala, POLIGONO_RAIO) else FUNDO


# --- cenografia ---------------------------------------------------------------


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


# --- percurso M1 --------------------------------------------------------------


## Grade do percurso: retângulos [x0, z0, x1, z1] de nível n (pontes, pads,
## degraus). Tudo fora deles é painel de energia.
static func grade() -> Dictionary:
	var g: Dictionary = {}
	## --- 1ª etapa (x 3..33): da entrada (portão 1, x 6..10) até a Usina e ao portão 2 ---
	_r(g, 5, 97, 11, 101, 0)  ## pad da largada
	_r(g, 12, 100, 29, 101, 0)  ## ponte leste
	_r(g, 28, 102, 29, 122, 0)  ## ponte sul
	_r(g, 28, 124, 29, 138, 0)  ## depois do salto (z 123)
	_r(g, 26, 139, 31, 143, 0)  ## pad do canto
	_r(g, 20, 139, 25, 140, 0)  ## ponte oeste
	_r(g, 12, 139, 18, 140, 0)  ## depois do salto (x 19)
	_r(g, 12, 130, 13, 138, 0)  ## ponte norte
	for k in range(5):  ## escada até a plataforma da Usina (x 12..13, z 128 -> 120)
		_r(g, 12, 128 - 2 * k, 13, 129 - 2 * k, k + 1)
	_r(g, 9, 108, 16, 119, NIVEL_PLATAFORMA)  ## plataforma do Otávio
	_r(g, 25, 108, 27, 109, 1)  ## escada leste que desce da plataforma
	_r(g, 23, 108, 24, 109, 2)
	_r(g, 21, 108, 22, 109, 3)
	_r(g, 19, 108, 20, 109, 4)
	_r(g, 17, 108, 18, 109, 5)
	_r(g, 30, 101, 33, 104, 0)  ## pad do portão 2
	## --- 2ª etapa (x 35..66): do portão 2 ao portão 3 (x 67, z 112..115) ---
	_r(g, 35, 100, 40, 105, 0)  ## pad da largada
	_r(g, 41, 103, 52, 104, 0)
	_r(g, 51, 105, 52, 123, 0)
	_r(g, 46, 124, 56, 125, 0)  ## salto em x 45
	_r(g, 40, 124, 44, 125, 0)
	_r(g, 40, 126, 41, 140, 0)
	_r(g, 42, 139, 49, 140, 0)  ## salto em x 50
	_r(g, 51, 139, 61, 140, 0)
	_r(g, 60, 129, 61, 138, 0)  ## salto em z 128
	_r(g, 60, 112, 61, 127, 0)
	_r(g, 62, 111, 66, 116, 0)  ## pad do portão 3
	for k in range(5):  ## escada até a plataforma do baú (x 55..56, z 122 -> 114)
		_r(g, 55, 122 - 2 * k, 56, 123 - 2 * k, k + 1)
	_r(g, 54, 105, 58, 113, NIVEL_PLATAFORMA)  ## plataforma do baú
	return g


static func _r(g: Dictionary, x0: int, z0: int, x1: int, z1: int, nivel: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			g[Vector2i(x, z)] = nivel


## Percurso M1: limpa o miolo do traçado do Normal e monta o piso de painéis, as
## pontes luminosas, a decoração e os postes. "e" = elevação do prédio.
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
				m[Vector3i(x, e, z)] = PAINEL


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
			m[Vector3i(x, e - 1, z)] = ARDOSIA
			m[Vector3i(x, e, z)] = ARDOSIA


## Uma coluna da ponte: nível 0 = só a lã amarela no piso; degraus de ardósia
## com o topo amarelo; a plataforma (nível 6) é oca por baixo (a luz dos painéis).
static func _peca(m: Dictionary, e: int, x: int, z: int, nivel: int) -> void:
	if nivel == NIVEL_PLATAFORMA:
		m[Vector3i(x, e + nivel, z)] = AMARELO
		return
	for y in range(e, e + nivel):
		m[Vector3i(x, y, z)] = ARDOSIA
	m[Vector3i(x, e + nivel, z)] = AMARELO


## Decoração do percurso: faixa luminosa rente às paredes, postes de energia
## sobre os painéis, cascatas de energia nas paredes e lanternas penduradas.
static func _decorar_percurso(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	## Postes de energia (coluna preta com cintas amarelas, do piso ao forro) só
	## onde há painel por perto: nunca no caminho nem ao lado dele.
	for x in range(7, PX1, 8):
		for z in range(103, PZ1, 8):
			if x == DIVISORIA or not _livre_de_ponte(g, x, z, 2):
				continue
			_poste(m, e, x, z, forro)
	## Cascatas de energia nas quatro paredes e nos dois lados da divisória.
	for z in range(105, PZ1, 10):
		for x: int in [PX0, PX1, DIVISORIA - 1, DIVISORIA + 1]:
			var lado := 1 if x == PX0 or x == DIVISORIA + 1 else -1
			if _livre_de_ponte(g, x, z, 2) and _livre_de_ponte(g, x + lado, z, 2):
				for dz in range(-1, 2):
					for y in range(e + 1, forro - 1):
						m[Vector3i(x, y, z + dz)] = CASCATA_ENERGIA
	## Lanternas penduradas por correntes (luz "assada", sem tocha).
	for x in range(7, PX1, 10):
		for z in range(102, PZ1, 10):
			var livre := true
			for y in range(forro - 3, forro + 1):
				livre = livre and not m.has(Vector3i(x, y, z))
			if livre and x != DIVISORIA:
				m[Vector3i(x, forro, z)] = CORRENTE
				m[Vector3i(x, forro - 1, z)] = CORRENTE
				m[Vector3i(x, forro - 2, z)] = LANTERNA


## Nenhuma célula da grade (ponte, degrau ou plataforma) a "folga" blocos de
## (x, z) em qualquer direção.
static func _livre_de_ponte(g: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return false
	return true


static func _poste(m: Dictionary, e: int, x: int, z: int, forro: int) -> void:
	for y in range(e + 1, forro):
		var banda := (y - e) % 3 == 0
		m[Vector3i(x, y, z)] = AMARELO if banda else PRETO
	m[Vector3i(x, forro, z)] = FAIXA
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, e + 1, z + dz)] = ARDOSIA


# --- peças de fora --------------------------------------------------------------


## Bobina de energia (torre de Tesla): base de ardósia 3 x 3, haste preta com
## cintas amarelas, disco aceso no alto e para-raios com lanterna.
static func bobina(m: Dictionary, x: int, y_piso: int, z: int, altura: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, y_piso + 1, z + dz)] = ARDOSIA
	for y in range(y_piso + 2, y_piso + altura + 1):
		m[Vector3i(x, y, z)] = AMARELO if (y - y_piso) % 3 == 0 else PRETO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			if absi(dx) + absi(dz) <= 1:
				m[Vector3i(x + dx, y_piso + altura - 1, z + dz)] = FAIXA
	m[Vector3i(x, y_piso + altura + 1, z)] = CORRENTE
	m[Vector3i(x, y_piso + altura + 2, z)] = CORRENTE
	m[Vector3i(x, y_piso + altura + 3, z)] = LANTERNA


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


## Praça: caminho preto com frisos amarelos da escada à rua, postes de luz e
## bobinas de energia nos cantos.
static func _praca(a: Dictionary, m: Dictionary) -> void:
	var r := GinasioMonumental.ret(a)
	for z in range(r.position.y, r.end.y):
		for x in range(53, 66):
			var p := Vector3i(x, 0, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != ESCURA:
				continue
			m[p] = AMARELO if (x == 53 or x == 65) else PRETO
	for z: int in [1, 4, 7]:
		for x: int in [52, 66]:
			poste_de_luz(m, x, 0, z)
	for x: int in [14, 40, 78, 104]:
		var y := topo(m, x, 3, 0, 4)
		if y >= 0:
			bobina(m, x, y, 3, 9)


## Fachada do hall: para-raios (haste preta, ponta acesa e lanterna) espaçados no
## alto da frente e postes de luz dos dois lados da porta.
static func _fachada(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y
	var y_topo := topo(m, r.position.x, z, e)
	for x in range(r.position.x, r.end.x):
		var t := topo(m, x, z, e)
		if t < 0 or t < y_topo - 1 or (x - r.position.x) % 10 != 0:
			continue
		for dy in range(1, 5):
			m[Vector3i(x, t + dy, z)] = PRETO
		m[Vector3i(x, t + 5, z)] = FAIXA
		m[Vector3i(x, t + 6, z)] = LANTERNA
	var porta: Array = a["porta"]
	for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
		poste_de_luz(m, x, e, z - 1)


## Hall: piso preto com os frisos amarelos que levam à porta (prancha, "Entrada").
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
			var xadrez := ESCURA if (x / 3 + z / 3) % 2 == 0 else PRETO
			m[p] = AMARELO if (linha or tracejado) else xadrez


## Arena: campo preto com friso amarelo em volta e a linha do meio.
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
			m[p] = AMARELO if borda or (z == meio_z and x % 4 < 2) else PRETO


## Peça-símbolo do portal da zona: um raio gigante de lã amarela sobre o painel
## do portão, com bobinas de energia nas duas torres da guarita.
static func _peca_do_portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var x0 := r.position.x - 2
	var x1 := r.position.x + PortalZona.LARGURA + 1
	var z := r.position.y + 3
	for x: int in [x0, x1]:
		bobina(m, x, e, z, 18)
	## Arco de energia entre as pontas das duas bobinas, por cima da guarita.
	var y := e + 20
	for x in range(x0 + 1, x1):
		var degrau := y + (1 if (x / 2) % 2 == 0 else 0)
		for yy in range(mini(y, degrau), maxi(y, degrau) + 1):
			if not m.has(Vector3i(x, yy, z)):
				m[Vector3i(x, yy, z)] = FAIXA


## Queda de água de y_alto até y_baixo na coluna (x, z), com a poça no pé.
static func queda(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


## Cascatas azuis nas fachadas laterais (fora dos vãos do emblema) e nos fundos,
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
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := topo(m, x, zf - 1, e)
			if t > e + 3:
				queda(m, x, zf, e, t - 1)
				queda(m, x + 1, zf, e, t - 2)


## Plataformas (nível 6): quatro pilares de ardósia com topo aceso nos cantos e
## guarda-corpo de cerca em volta, menos nas bocas das escadas.
static func _plataformas(m: Dictionary, e: int, g: Dictionary) -> void:
	for r: Rect2i in [Rect2i(9, 108, 8, 12), Rect2i(54, 105, 5, 9)]:
		for k: Vector2i in [
			r.position,
			Vector2i(r.end.x - 1, r.position.y),
			Vector2i(r.position.x, r.end.y - 1),
			r.end - Vector2i.ONE
		]:
			for y in range(e + 1, e + NIVEL_PLATAFORMA):
				m[Vector3i(k.x, y, k.y)] = ARDOSIA
			m[Vector3i(k.x, e + NIVEL_PLATAFORMA, k.y)] = FAIXA
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				var borda := (
					x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
				)
				if not borda:
					continue
				## Boca de escada: a célula do lado de fora está num degrau.
				var fora := false
				for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var q := Vector2i(x, z) + d
					if not r.has_point(q) and g.has(q) and int(g[q]) == NIVEL_PLATAFORMA - 1:
						fora = true
				if not fora:
					m[Vector3i(x, e + NIVEL_PLATAFORMA + 1, z)] = CERCA
