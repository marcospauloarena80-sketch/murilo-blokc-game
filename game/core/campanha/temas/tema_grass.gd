extends RefCounted
## Cenografia do Ginásio Planta (Consolidação 2, F-012; prancha "Ginásio
## Planta_ Projeto em Voxel"). Chamada por TemaGinasio.cenografia ("auto") por
## cima do traçado do Normal, antes do remapeamento de materiais do tema
## (data/campanha/temas/grass.json). Mesmo traçado e medidas; o que muda:
##   - emblema de folha no lugar da Poké Bola: o gerador desenha cada disco
##     direto com cor_do_emblema (F0a parte 3; o Centro Pokémon fica com a
##     Poké Bola, preservado);
##   - domo de estufa sobre a recepção e domos-estufa nos dois pátios da frente;
##   - árvores gigantes sobre a Loja e o Centro Pokémon (por fora do telhado);
##   - jardins suspensos: trepadeiras nas fachadas, floreiras nas janelas,
##     musgo no tijolo, ponte de madeira sobre a claraboia do hall;
##   - percurso M3 (só blocos): labirinto de sebes, escalada de canteiros até a
##     copa de uma árvore gigante em cada etapa e pontes de madeira suspensas.
## Coordenadas da planta (y 0 = praça; o piso do prédio fica em "elevacao").
## Puro e determinístico (labirinto com semente fixa).

const GRAMA: int = 1
const TERRA: int = 2
const TRONCO: int = 4
const FOLHAS: int = 5
const AGUA: int = 16
const TIJOLO: int = 31
const CLARA: int = 32
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const FLORES: int = 44
const TREPADEIRA: int = 47
const CORRENTE: int = 48
const GRAMA_ESCURA: int = 74
const LA_VERDE: int = 87
const LA_LIMA: int = 88
const FAIXA_VERDE: int = 102
const VIDRO_ESTUFA: int = 106
const MUSGO: int = 110
const FLORIDAS: int = 111
const TABUAS: int = 112
const FLORES_ROSAS: int = 113

## Cores do emblema sob o tema (grass.json: vermelho, branco, preto, aro).
const FUNDO: int = LA_VERDE
const FOLHA: int = LA_LIMA
const NERVURA: int = GRAMA_ESCURA
const ARO: int = FAIXA_VERDE
const CORES_EMBLEMA: Array[int] = [LA_VERDE, LA_LIMA, GRAMA_ESCURA, FAIXA_VERDE]
## Paredes que recebem trepadeira por fora.
const PAREDES: Array[int] = [31, 32, 33, 38, 110]

## Percurso do traçado: miolo x 3..66, z 97..146; divisória x 34; forro y+19.
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Códigos da grade do percurso (fora deles: nível do canteiro, 0 = piso).
const SEBE: int = -1
const RIACHO: int = -2
const SEBE_ALTA: int = -3
const JARDIM: int = -4
const DECK: int = 100

static var _semente: int = 0


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	telhados_verdes(m, e)
	interiores(c, m, e)
	_domo(m, Vector3i(59, 20, 64), 12, 2, false)
	for cx: int in [17, 101]:
		_domo(m, Vector3i(cx, e + 1, 34), 10, 4, true)
	for k: Vector2i in [Vector2i(8, 79), Vector2i(110, 79), Vector2i(5, 138), Vector2i(111, 118)]:
		_arvore_gigante(m, Vector3i(k.x, _topo(m, k.x, k.y) + 1, k.y), 16, 8)
	_ponte_do_hall(m)
	_jardins_suspensos(m, e)


# --- emblema de folha ------------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_folha(u, v, raio)


## Cor do emblema de folha no ponto (u, v) do disco de raio "raio" (sem o aro):
## fundo verde, borda escura, folha lima inclinada com nervura e cabo escuros.
## -1 = fora do disco (fica como está: o aro aceso).
static func cor_da_folha(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio >= 4 and d > raio - 0.5:
		return NERVURA
	var s := (u + v) / sqrt(2.0)
	var t := (v - u) / sqrt(2.0)
	var comprido := maxf(1.2, raio * 0.72)
	var largo := maxf(0.9, raio * 0.45)
	var sc := s - raio * 0.08
	## Folha pontuda nas duas pontas (largura cai com o quadrado do comprimento).
	if absf(sc) <= comprido and absf(t) <= largo * (1.0 - pow(sc / comprido, 2)) + 0.3:
		if raio >= 3 and absf(t) < 0.5 and sc < comprido - 1.0:
			return NERVURA
		return FOLHA
	## Cabo da folha até perto da borda.
	if raio >= 3 and absf(t) < 0.6 and sc < 0.0 and s > -raio + 0.8:
		return NERVURA
	return FUNDO


# --- percurso M3 -------------------------------------------------------------------


## Percurso M3 (só blocos): as duas etapas do traçado (antes e depois da
## divisória) viram labirintos de sebes com uma árvore gigante cada; a escalada
## dos canteiros leva à copa (a do treinador 2 na 1ª etapa) e uma ponte de
## madeira suspensa passa por cima das sebes até a escada que desce ao portão
## seguinte. As faixas dos móveis do traçado ficam livres (riachos).
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g: Dictionary = {}
	_semente = 4242
	_etapa_1(g)
	_semente = 1717
	_etapa_2(g)
	var pontes: Array = []
	## 1ª etapa: copa (nível 6) -> leste por cima das sebes -> escada do portão 2.
	pontes.append([Rect2i(17, 110, 15, 2), 6])
	## 2ª etapa: copa (nível 7) -> norte -> leste por cima da sebe do recanto.
	pontes.append([Rect2i(57, 127, 2, 2), 7])
	pontes.append([Rect2i(57, 119, 2, 8), 7])
	pontes.append([Rect2i(59, 119, 2, 2), 7])
	_construir(m, e, g, pontes)
	_arvore_do_percurso(m, e, Vector3i(15, 0, 115), 6, 17)
	_arvore_do_percurso(m, e, Vector3i(53, 0, 130), 7, 18)
	_lanternas_do_percurso(m, e)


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
			m[Vector3i(x, e, z)] = GRAMA


## Labirinto perfeito (busca em profundidade, semente fixa) de w x h células de
## 2 x 2 com sebes de 1 entre elas, a partir de (x0, z0); "reservadas" (células)
## ficam de fora e continuam sebe.
static func _labirinto(g: Dictionary, x0: int, z0: int, w: int, h: int, reservadas: Rect2i) -> void:
	for x in range(x0, x0 + 3 * w + 1):
		for z in range(z0, z0 + 3 * h + 1):
			g[Vector2i(x, z)] = SEBE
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


## 1ª etapa (x 3..33): entrada pelo portão 1 (x 6..10, z 96); copa do Gustavo
## (nível 6) em x 9..16, z 109..116; recanto do portão 2 (x 34, z 101..104)
## fechado por sebes, alcançado só pela ponte e pela escada.
static func _etapa_1(g: Dictionary) -> void:
	_labirinto(g, 3, 97, 8, 16, Rect2i(1, 3, 4, 5))
	_faixa(g, 3, 33, 146, 146, SEBE)
	_faixa(g, 6, 10, 97, 97, 0)  ## portão 1
	## Bloco da copa (x 6..18, z 106..121): jardim baixo, copa e escalada.
	_faixa(g, 7, 17, 107, 120, JARDIM)
	_faixa(g, 9, 16, 109, 116, DECK + 6)
	_faixa(g, 18, 18, 119, 120, 0)  ## saída do labirinto para a escalada
	for k in range(4):
		_faixa(g, 16 - 2 * k, 17 - 2 * k, 119, 120, k + 1)
	_faixa(g, 10, 11, 117, 118, 5)
	## Recanto do portão 2: sebe alta em x 28; piso; escada de 1 a 5 da ponte.
	_faixa(g, 28, 28, 97, 109, SEBE_ALTA)
	_faixa(g, 29, 33, 97, 104, 0)
	for k in range(5):
		_faixa(g, 29, 33, 105 + k, 105 + k, k + 1)
	## Lago com o riacho (faixa do móvel do traçado), saída para o labirinto.
	_faixa(g, 28, 33, 110, 145, JARDIM)
	_faixa(g, 28, 32, 112, 144, RIACHO)
	_faixa(g, 27, 27, 143, 144, 0)


## 2ª etapa (x 35..66): entrada pelo portão 2; copa (nível 7) em x 51..56,
## z 127..132; recanto do portão 3 (x 67, z 112..115) fechado, com a escada
## que desce da ponte.
static func _etapa_2(g: Dictionary) -> void:
	_labirinto(g, 35, 97, 8, 16, Rect2i(4, 9, 4, 5))
	_faixa(g, 35, 66, 146, 146, SEBE)
	_faixa(g, 35, 35, 101, 104, 0)  ## portão 2
	## Bloco da copa (x 47..59, z 124..139).
	_faixa(g, 48, 58, 125, 138, JARDIM)
	_faixa(g, 51, 56, 127, 132, DECK + 7)
	_faixa(g, 49, 50, 139, 139, 0)  ## saída do labirinto para a escalada
	for k in range(6):
		_faixa(g, 49, 50, 137 - 2 * k, 138 - 2 * k, k + 1)
	## Recanto do portão 3: sebe alta em volta; patamar da ponte e escada.
	_faixa(g, 60, 66, 97, 105, JARDIM)
	_faixa(g, 59, 59, 98, 99, 0)
	_faixa(g, 60, 66, 106, 106, SEBE_ALTA)
	_faixa(g, 60, 60, 106, 121, SEBE_ALTA)
	_faixa(g, 60, 66, 121, 121, SEBE_ALTA)
	_faixa(g, 60, 60, 119, 120, SEBE)  ## sob a ponte
	_faixa(g, 61, 66, 107, 120, 0)
	_faixa(g, 61, 64, 119, 120, 7)
	_faixa(g, 65, 66, 119, 120, SEBE_ALTA)
	for k in range(6):
		_faixa(g, 61, 62, 117 - 2 * k, 118 - 2 * k, 6 - k)
	_faixa(g, 60, 66, 122, 145, JARDIM)
	_faixa(g, 59, 59, 143, 144, 0)
	## Riacho na faixa do móvel do traçado (x 44..53, z 114..116).
	_faixa(g, 43, 54, 113, 117, RIACHO)


static func _construir(m: Dictionary, e: int, g: Dictionary, pontes: Array) -> void:
	for k: Vector2i in g:
		var codigo: int = g[k]
		var x := k.x
		var z := k.y
		if codigo == SEBE:
			for y in range(e + 1, e + 5):
				m[Vector3i(x, y, z)] = FLORIDAS if _h(x, y, z) % 6 == 0 else FOLHAS
		elif codigo == SEBE_ALTA:
			for y in range(e + 1, e + 10):
				m[Vector3i(x, y, z)] = FLORIDAS if _h(x, y, z) % 6 == 0 else FOLHAS
		elif codigo == JARDIM:
			var h := _h(x, 5, z) % 9
			if h == 0:
				m[Vector3i(x, e + 1, z)] = FLORES_ROSAS
			elif h == 1:
				m[Vector3i(x, e + 1, z)] = FLORES
		elif codigo == RIACHO:
			m[Vector3i(x, e - 1, z)] = TERRA
			m[Vector3i(x, e, z)] = AGUA
		elif codigo >= DECK:
			var n := codigo - DECK
			for y in range(e + 1, e + n):
				m[Vector3i(x, y, z)] = FOLHAS
			m[Vector3i(x, e + n, z)] = TABUAS
		elif codigo > 0:
			for y in range(e + 1, e + codigo):
				m[Vector3i(x, y, z)] = MUSGO if (x + z + y) % 3 else MADEIRA
			m[Vector3i(x, e + codigo, z)] = GRAMA
			if codigo == 2 and _h(x, 0, z) % 3 == 0:
				m[Vector3i(x, e + codigo + 1, z)] = FLORES_ROSAS
	for p: Array in pontes:
		var r: Rect2i = p[0]
		var y := e + int(p[1])
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				m[Vector3i(x, y, z)] = TABUAS
				## Correntes do forro até as bordas: ponte suspensa.
				if (x + z) % 4 == 0:
					for yy in range(y + 3, e + ALTURA_LIVRE + 1):
						if not m.has(Vector3i(x, yy, z)):
							m[Vector3i(x, yy, z)] = CORRENTE


## Árvore gigante do percurso: tronco 3 x 3 do piso até "topo" acima do piso,
## passando pela copa de tábuas (nível "nivel"), galhos e copa de folhas em
## cima, com trepadeiras penduradas. "c": centro do tronco (x, -, z).
static func _arvore_do_percurso(m: Dictionary, e: int, c: Vector3i, nivel: int, topo: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for y in range(e + 1, e + topo + 1):
				m[Vector3i(c.x + dx, y, c.z + dz)] = TRONCO
	var yc := e + topo
	_copa(m, Vector3i(c.x, yc - 1, c.z), 7, 3)
	## Galhos nas quatro direções sob a copa.
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for k in range(2, 6):
			m[Vector3i(c.x + d.x * k, yc - 3, c.z + d.y * k)] = TRONCO
	## Raízes no piso em volta da copa de tábuas.
	for k in range(4):
		var r := Vector3i(c.x + (2 if k % 2 else -2), e + 1, c.z + (2 if k < 2 else -2))
		if not m.has(r):
			m[r] = TRONCO
	## Lanternas nos cantos da copa de tábuas (sobre a tábua).
	_lanternas_da_copa(m, e + nivel)


static func _lanternas_da_copa(m: Dictionary, y: int) -> void:
	var cantos: Array[Vector2i] = [
		Vector2i(9, 109),
		Vector2i(16, 109),
		Vector2i(9, 116),
		Vector2i(51, 127),
		Vector2i(56, 132),
		Vector2i(51, 132)
	]
	for k: Vector2i in cantos:
		var base := Vector3i(k.x, y, k.y)
		if m.get(base, 0) == TABUAS and not m.has(base + Vector3i.UP):
			m[base + Vector3i.UP] = LANTERNA


## Copa elipsoide de folhas (com floridas) em volta de "c", só onde está vazio,
## e trepadeiras penduradas por baixo.
static func _copa(m: Dictionary, c: Vector3i, rx: int, ry: int) -> void:
	for dx in range(-rx, rx + 1):
		for dz in range(-rx, rx + 1):
			var borda := -1
			for dy in range(-ry, ry + 1):
				var f := pow(dx / (rx + 0.5), 2) + pow(dy / (ry + 0.5), 2) + pow(dz / (rx + 0.5), 2)
				if f > 1.0:
					continue
				var p := c + Vector3i(dx, dy, dz)
				if borda < 0:
					borda = p.y
				if not m.has(p):
					m[p] = FLORIDAS if _h(p.x, p.y, p.z) % 5 == 0 else FOLHAS
			if borda >= 0 and _h(c.x + dx, 7, c.z + dz) % 3 == 0:
				for k in range(1, 2 + _h(dx, 3, dz) % 3):
					var p := Vector3i(c.x + dx, borda - k, c.z + dz)
					if m.has(p):
						break
					m[p] = TREPADEIRA


static func _lanternas_do_percurso(m: Dictionary, e: int) -> void:
	var forro := e + ALTURA_LIVRE
	for x in range(7, PX1, 10):
		for z in range(102, PZ1, 10):
			var livre := true
			for y in range(forro - 3, forro + 1):
				livre = livre and not m.has(Vector3i(x, y, z))
			if not livre:
				continue
			m[Vector3i(x, forro, z)] = CORRENTE
			m[Vector3i(x, forro - 1, z)] = CORRENTE
			m[Vector3i(x, forro - 2, z)] = LANTERNA


# --- volumes de fora ---------------------------------------------------------------


## Telhados-jardim (jardim suspenso da vista superior): o tampo de madeira dos
## telhados planos vira grama com arbustos e flores; a borda de telha do Centro
## Pokémon (fora do remapeamento, F-007) fica verde como as outras, por fora.
static func telhados_verdes(m: Dictionary, e: int) -> void:
	var telhas := {45: 95, 61: 96, 62: 97, 63: 98, 64: 99, 65: 100}
	var predio := Rect2i(2, 10, 115, 170)
	var centro := Rect2i(81, 51, 36, 36)
	## Uma passada só: topo de cada coluna do prédio e telhas do Centro.
	var topo: Dictionary = {}
	var do_centro: Array[Vector3i] = []
	for p: Vector3i in m:
		var k := Vector2i(p.x, p.z)
		if not predio.has_point(k):
			continue
		if p.y > int(topo.get(k, -1)):
			topo[k] = p.y
		if p.y >= e + 13 and centro.has_point(k) and telhas.has(m[p]):
			do_centro.append(p)
	for p: Vector3i in do_centro:
		m[p] = telhas[m[p]]
	for k: Vector2i in topo:
		var p := Vector3i(k.x, int(topo[k]), k.y)
		var id: int = m[p]
		if p.y < e + 13 or (id != MADEIRA and id != 33):
			continue
		m[p] = GRAMA
		var h := _h(p.x, p.y, p.z) % 40
		if h < 2:
			m[p + Vector3i.UP] = FOLHAS
			if h == 0:
				m[p + Vector3i(0, 2, 0)] = FLORIDAS
		elif h < 5:
			m[p + Vector3i.UP] = FLORES_ROSAS if h == 2 else FLORES


## Interiores: piso xadrez verde-escuro e lima no hall, recepção, corredor e
## portal (prancha, "Entrada"); gramado xadrez no campo da arena em volta do
## emblema; trepadeiras penduradas dos forros (não ocupam passagem).
static func interiores(c: Dictionary, m: Dictionary, e: int) -> void:
	var xadrez := ["hall", "recepcao", "corredor", "portal"]
	var com_trepadeira := ["hall", "recepcao", "corredor", "loja", "vestiario", "portal"]
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		var r := GinasioMonumental.ret(a).grow(-1)
		if xadrez.has(tipo):
			for x in range(r.position.x, r.end.x):
				for z in range(r.position.y, r.end.y):
					var p := Vector3i(x, e, z)
					if m.get(p, 0) == CLARA:
						m[p] = LA_LIMA if (x / 2 + z / 2) % 2 == 0 else GRAMA_ESCURA
		if tipo == "arena_monumental":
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
						m[p] = LA_LIMA
					else:
						m[p] = GRAMA if (x / 3 + z / 3) % 2 == 0 else GRAMA_ESCURA
		if com_trepadeira.has(tipo) or tipo == "arena_monumental":
			_trepadeiras_do_forro(m, e, r)


static func _trepadeiras_do_forro(m: Dictionary, e: int, r: Rect2i) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			if _h(x, 11, z) % 100 >= 6:
				continue
			var forro := -1
			for y in range(e + 4, GinasioMonumental.ALTURA_MAXIMA):
				if m.has(Vector3i(x, y, z)):
					forro = y
					break
			if forro < e + 9:
				continue
			var n := 2 + _h(x, 12, z) % 5
			for k in range(1, n + 1):
				var p := Vector3i(x, forro - k, z)
				if m.has(p) or p.y < e + 5:
					break
				m[p] = TREPADEIRA if k < n else FLORIDAS


## Domo de estufa: tambor de tijolo com musgo (janelas de vidro de estufa e faixa
## verde acesa no alto) e meia esfera de vidro de estufa com nervuras de madeira
## escura (meridianos e anéis), lanterna e folhas no topo. "base": centro no
## nível do pé do tambor. Com "portas", quatro vãos de 3 x 3 no tambor.
static func _domo(m: Dictionary, base: Vector3i, raio: int, tambor: int, portas: bool) -> void:
	for dx in range(-raio - 1, raio + 2):
		for dz in range(-raio - 1, raio + 2):
			var d := Vector2(dx, dz).length()
			if d <= raio - 0.5 or d > raio + 0.5:
				continue
			for k in range(tambor):
				var id := MUSGO
				if k == tambor - 1:
					id = FAIXA_VERDE
				elif k > 0 and (dx + dz) % 3 != 0:
					id = VIDRO_ESTUFA
				var vao := portas and k < 3 and (absi(dx) <= 1 or absi(dz) <= 1)
				var p := Vector3i(base.x + dx, base.y + k, base.z + dz)
				if vao:
					m.erase(p)
				else:
					m[p] = id
	var y0 := base.y + tambor
	var r2 := pow(raio + 0.5, 2)
	for dx in range(-raio - 1, raio + 2):
		for dz in range(-raio - 1, raio + 2):
			for dy in range(0, raio + 2):
				if dx * dx + dy * dy + dz * dz > r2:
					continue
				var casca := false
				for v: Vector3i in [
					Vector3i(1, 0, 0),
					Vector3i(-1, 0, 0),
					Vector3i(0, 1, 0),
					Vector3i(0, 0, 1),
					Vector3i(0, 0, -1)
				]:
					var q := Vector3i(dx, dy, dz) + v
					if q.x * q.x + q.y * q.y + q.z * q.z > r2:
						casca = true
				if not casca:
					continue
				var nervura := dx == 0 or dz == 0 or absi(dx) == absi(dz) or dy % 4 == 0
				m[Vector3i(base.x + dx, y0 + dy, base.z + dz)] = (
					MADEIRA if nervura else VIDRO_ESTUFA
				)
	var topo := Vector3i(base.x, y0 + raio + 1, base.z)
	m[topo] = LANTERNA
	m[topo + Vector3i.UP] = FOLHAS


## Árvore gigante: tronco 3 x 3 com raízes, galhos e copa larga.
static func _arvore_gigante(m: Dictionary, base: Vector3i, altura: int, raio: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for y in range(base.y, base.y + altura):
				m[Vector3i(base.x + dx, y, base.z + dz)] = TRONCO
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		m[Vector3i(base.x + 2 * d.x, base.y, base.z + 2 * d.y)] = TRONCO
		for k in range(2, raio):
			m[Vector3i(base.x + d.x * k, base.y + altura - 3 + k / 3, base.z + d.y * k)] = TRONCO
	_copa(m, Vector3i(base.x, base.y + altura, base.z), raio, 3)


## Ponte de madeira com guarda-corpo sobre a claraboia do hall (jardim de
## cobertura dos dois lados), na altura do forro.
static func _ponte_do_hall(m: Dictionary) -> void:
	var y := _topo(m, 50, 30) + 1
	for x in range(52, 67):
		for z in range(29, 32):
			m[Vector3i(x, y, z)] = TABUAS
		m[Vector3i(x, y + 1, 28)] = 30
		m[Vector3i(x, y + 1, 32)] = 30
	for x: int in [52, 66]:
		m[Vector3i(x, y + 2, 28)] = LANTERNA
		m[Vector3i(x, y + 2, 32)] = LANTERNA


## Jardins suspensos: musgo em parte do tijolo, trepadeiras nas paredes de fora,
## floreiras sob as janelas acesas de fora e flores rosas entre as vermelhas.
static func _jardins_suspensos(m: Dictionary, e: int) -> void:
	var novos: Dictionary = {}
	for p: Vector3i in m:
		var id: int = m[p]
		if id == TIJOLO and _h(p.x, p.y, p.z) % 100 < 45:
			novos[p] = MUSGO
		elif id == CLARA and p.y > e:
			## Pilastras, cantos e molduras de madeira escura (prancha).
			novos[p] = MADEIRA
		elif id == FLORES and _h(p.x, p.y, p.z) % 2 == 0:
			novos[p] = FLORES_ROSAS
	for p: Vector3i in novos:
		m[p] = novos[p]
	## Faces de fora do prédio: frente z 10, fundos z 179, lados x 2 e x 116.
	var faces: Array = [
		[Vector3i(0, 0, -1), 10],
		[Vector3i(0, 0, 1), 179],
		[Vector3i(-1, 0, 0), 2],
		[Vector3i(1, 0, 0), 116],
	]
	for f: Array in faces:
		var n: Vector3i = f[0]
		var plano: int = f[1]
		for a in range(0, 182):
			var p0 := Vector3i(plano, 0, a) if n.x != 0 else Vector3i(a, 0, plano)
			if p0.x < 0 or p0.x > 118 or p0.z > 181:
				continue
			_trepadeira(m, p0, n, e)


## Trepadeira descendo pela face (normal n) da coluna p0 a partir do alto, e
## floreira na frente de cada janela acesa da coluna.
static func _trepadeira(m: Dictionary, p0: Vector3i, n: Vector3i, e: int) -> void:
	var topo := -1
	for y in range(GinasioMonumental.ALTURA_MAXIMA, e + 1, -1):
		var p := Vector3i(p0.x, y, p0.z)
		if m.has(p) and not m.has(p + n):
			topo = y
			break
	if topo < 0:
		return
	for y in range(e + 2, topo + 1):
		var p := Vector3i(p0.x, y, p0.z)
		if m.get(p, 0) == JANELA and not m.has(p + n - Vector3i(0, 1, 0)):
			m[p + n - Vector3i(0, 1, 0)] = FLORIDAS
	if _h(p0.x, 1, p0.z) % 100 >= 30:
		return
	var comprimento := 3 + _h(p0.x, 2, p0.z) % 7
	for k in range(comprimento):
		var p := Vector3i(p0.x, topo - k, p0.z)
		if p.y <= e + 1 or not PAREDES.has(int(m.get(p, 0))) or m.has(p + n):
			break
		m[p + n] = TREPADEIRA


# --- utilidades ---------------------------------------------------------------------


static func _topo(m: Dictionary, x: int, z: int) -> int:
	for y in range(GinasioMonumental.ALTURA_MAXIMA, -1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return 0


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
