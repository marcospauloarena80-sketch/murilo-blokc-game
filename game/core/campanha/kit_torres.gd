class_name KitTorres
extends RefCounted
## Kit de torres dos ginásios monumentais (Consolidação 2, F-005): seis coroas
## (cúpula, pagode, agulha, ameias, chaminé e domo de vidro) sobre o mesmo
## fuste da torre do Normal. Cada coroa é um gerador de TemaGinasio
## (registrar_gerador) para os ambientes "torre" e "torre_monumental":
##   "tema": {"geradores": {"torre": "pagode", "torre_monumental": "agulha"}}
## ou "gerador" no próprio ambiente. Os blocos são os do Normal (tijolo, pedra
## clara, telha, janela, faixa, lanterna): o remapeamento do tema troca as
## cores depois (telha 45/61-65 -> preta 89-94 ou verde 95-100). Só duas
## peças são próprias: o vidro de estufa do domo e a chama da chaminé.
## Coordenadas do prédio (y 0 = piso), como GinasioMonumental; cada coroa sobe
## no máximo ALTURA_COROA acima do topo do fuste (cabe no teto da planta sobre
## a torre monumental, de fuste 26).

const GERADORES: Array[String] = ["cupula", "pagode", "agulha", "ameias", "chamine", "domo_vidro"]
const ALTURA_COROA: int = 12
const VIDRO_ESTUFA: int = 106
const CHAMA: int = 107
const MAGMA: int = 72
## Medidas padrão do fuste (as do Normal): torre de canto e torre monumental.
const BASE_TORRE: int = 1
const TOPO_TORRE: int = 17
const TOPO_MONUMENTAL: int = 26


## Registra as seis coroas em TemaGinasio (idempotente).
static func registrar() -> void:
	TemaGinasio.registrar_gerador("cupula", torre_cupula)
	TemaGinasio.registrar_gerador("pagode", torre_pagode)
	TemaGinasio.registrar_gerador("agulha", torre_agulha)
	TemaGinasio.registrar_gerador("ameias", torre_ameias)
	TemaGinasio.registrar_gerador("chamine", torre_chamine)
	TemaGinasio.registrar_gerador("domo_vidro", torre_domo_vidro)


static func torre_cupula(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	coroa("cupula", m, r, fuste(a, r, m) + 1)


static func torre_pagode(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	coroa("pagode", m, r, fuste(a, r, m) + 1)


static func torre_agulha(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	coroa("agulha", m, r, fuste(a, r, m) + 1)


static func torre_ameias(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	coroa("ameias", m, r, fuste(a, r, m) + 1)


static func torre_chamine(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	coroa("chamine", m, r, fuste(a, r, m) + 1)


static func torre_domo_vidro(a: Dictionary, r: Rect2i, m: Dictionary, _elevacao: int) -> void:
	coroa("domo_vidro", m, r, fuste(a, r, m) + 1)


## Coroa "nome" sobre o retângulo r, a partir do nível y (logo acima do fuste).
## Também serve ao portal temático (PortalZona). Devolve o y mais alto posto.
static func coroa(nome: String, m: Dictionary, r: Rect2i, y: int) -> int:
	match nome:
		"cupula":
			return _cupula(m, r, y)
		"pagode":
			return _pagode(m, r, y)
		"agulha":
			return _agulha(m, r, y)
		"ameias":
			return _ameias(m, r, y)
		"chamine":
			return _chamine(m, r, y)
		"domo_vidro":
			return _domo_vidro(m, r, y)
	return y - 1


## Fuste oco da torre (o da torre do Normal): cantos e faixas de pedra clara,
## tijolo, janelas acesas nos eixos e o emblema com aro aceso na face de fora
## (x na torre de canto, a frente na monumental). Devolve o topo.
static func fuste(a: Dictionary, r: Rect2i, m: Dictionary) -> int:
	var monumental := String(a.get("tipo", "")) == "torre_monumental"
	var base := int(a.get("base", 0 if monumental else BASE_TORRE))
	var topo := int(a.get("topo", TOPO_MONUMENTAL if monumental else TOPO_TORRE))
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	for y in range(base, topo + 1):
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				if x != x0 and x != x1 and z != z0 and z != z1:
					continue
				var canto := (x == x0 or x == x1) and (z == z0 or z == z1)
				var id := GinasioMonumental.TIJOLO
				if canto or y == topo or y == base + 1:
					id = GinasioMonumental.CLARA
				elif (absi(x - cx) <= 1 or absi(z - cz) <= 1) and y >= base + 3 and y <= topo - 2:
					id = (
						GinasioMonumental.JANELA
						if (x == cx or z == cz)
						else GinasioMonumental.CLARA
					)
				m[Vector3i(x, y, z)] = id
	if monumental:
		GinasioMonumental.emblema_com_aro(m, cx, topo - 6, z0, 2)
	else:
		var predio := GinasioMonumental.predio()
		var face_x := x0 if x0 == predio.position.x else x1
		GinasioMonumental.emblema_com_aro(m, cz, topo - 3, face_x, 2, true)
	return topo


# --- peças comuns ---------------------------------------------------------------


## Cornija: laje clara um bloco para fora, piso claro e friso aceso por baixo.
static func _cornija(m: Dictionary, r: Rect2i, y: int) -> void:
	for x in range(r.position.x - 1, r.end.x + 1):
		for z in range(r.position.y - 1, r.end.y + 1):
			var borda := (
				x == r.position.x - 1 or x == r.end.x or z == r.position.y - 1 or z == r.end.y
			)
			m[Vector3i(x, y, z)] = (
				GinasioMonumental.CLARA_LAJE if borda else GinasioMonumental.CLARA
			)
			if borda:
				m[Vector3i(x, y - 1, z)] = GinasioMonumental.FAIXA


## Anel quadrado de meia-largura h em volta de (cx, cz) no nível y.
static func _anel(m: Dictionary, cx: int, cz: int, h: int, y: int, id: int) -> void:
	for dx in range(-h, h + 1):
		for dz in range(-h, h + 1):
			if maxi(absi(dx), absi(dz)) == h:
				m[Vector3i(cx + dx, y, cz + dz)] = id


static func _centro(r: Rect2i) -> Vector2i:
	return Vector2i((r.position.x + r.end.x - 1) / 2, (r.position.y + r.end.y - 1) / 2)


# --- coroas -----------------------------------------------------------------------


## Cúpula: cornija, tambor com janelas nos eixos e cúpula de telha com
## nervuras claras (a da torre monumental do Normal), lanterna e bandeira.
static func _cupula(m: Dictionary, r: Rect2i, y: int) -> int:
	var c := _centro(r)
	var h := r.size.x / 2
	_cornija(m, r, y)
	for dy in range(1, 3):
		for dx in range(-h, h + 1):
			for dz in range(-h, h + 1):
				if maxi(absi(dx), absi(dz)) != h:
					continue
				var janela := (dx == 0 or dz == 0) and dy == 1
				m[Vector3i(c.x + dx, y + dy, c.y + dz)] = (
					GinasioMonumental.JANELA if janela else GinasioMonumental.CLARA
				)
	var raio := h + 0.2
	ArquiteturaNormal.cupula(m, c.x, c.y, y + 3, raio)
	var y_lanterna := y + 3 + int(raio) + 1
	m[Vector3i(c.x, y_lanterna, c.y)] = GinasioMonumental.LANTERNA
	GinasioMonumental._bandeira(m, c.x, y_lanterna + 1, c.y)
	return y_lanterna + 2


## Pagode: três beirais de telha que se estreitam, com a borda em meio degrau
## virada para fora, lanternas penduradas nas pontas e um andar de colunas de
## madeira entre eles; pináculo de cerca com lanterna.
static func _pagode(m: Dictionary, r: Rect2i, y: int) -> int:
	var c := _centro(r)
	var meia := r.size.x / 2
	var nivel := y
	for andar in range(3):
		var h := meia + 1 - andar
		for dx in range(-h, h + 1):
			for dz in range(-h, h + 1):
				var k := maxi(absi(dx), absi(dz))
				var p := Vector3i(c.x + dx, nivel, c.y + dz)
				if k == h:
					m[p] = ArquiteturaNormal.telha_escada(_fora(dx, dz))
				else:
					m[p] = GinasioMonumental.TELHA
				if k == h - 1:
					m[p + Vector3i.UP] = GinasioMonumental.TELHA_LAJE
		for canto: Vector2i in [Vector2i(-h, -h), Vector2i(h, -h), Vector2i(-h, h), Vector2i(h, h)]:
			m[Vector3i(c.x + canto.x, nivel - 1, c.y + canto.y)] = GinasioMonumental.LANTERNA
		var corpo := h - 2
		if corpo >= 1 and andar < 2:
			for dy in range(1, 3):
				for dx in range(-corpo, corpo + 1):
					for dz in range(-corpo, corpo + 1):
						var kk := maxi(absi(dx), absi(dz))
						if kk != corpo:
							continue
						var quina := absi(dx) == corpo and absi(dz) == corpo
						m[Vector3i(c.x + dx, nivel + dy, c.y + dz)] = (
							GinasioMonumental.MADEIRA
							if quina
							else (
								GinasioMonumental.JANELA
								if (dx == 0 or dz == 0)
								else GinasioMonumental.CLARA
							)
						)
		nivel += 3
	for dy in range(0, 2):
		m[Vector3i(c.x, nivel + dy, c.y)] = GinasioMonumental.CERCA
	m[Vector3i(c.x, nivel + 2, c.y)] = GinasioMonumental.LANTERNA
	return nivel + 2


## Agulha: cornija, quatro pináculos nos cantos e flecha de telha estreita
## (cada anel sobe 2 níveis antes de recolher), ponta de cerca e lanterna.
static func _agulha(m: Dictionary, r: Rect2i, y: int) -> int:
	var c := _centro(r)
	var meia := r.size.x / 2
	_cornija(m, r, y)
	for canto: Vector2i in [
		Vector2i(r.position.x, r.position.y),
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		Vector2i(r.end.x - 1, r.end.y - 1)
	]:
		m[Vector3i(canto.x, y + 1, canto.y)] = GinasioMonumental.CLARA
		m[Vector3i(canto.x, y + 2, canto.y)] = GinasioMonumental.CERCA
		m[Vector3i(canto.x, y + 3, canto.y)] = GinasioMonumental.LANTERNA
	var nivel := y + 1
	for h in range(meia - 1, -1, -1):
		for dy in range(2):
			if h == 0:
				m[Vector3i(c.x, nivel + dy, c.y)] = GinasioMonumental.TELHA
			else:
				_anel(m, c.x, c.y, h, nivel + dy, GinasioMonumental.TELHA)
		nivel += 2
	m[Vector3i(c.x, nivel, c.y)] = GinasioMonumental.CERCA
	m[Vector3i(c.x, nivel + 1, c.y)] = GinasioMonumental.CERCA
	m[Vector3i(c.x, nivel + 2, c.y)] = GinasioMonumental.LANTERNA
	return nivel + 2


## Ameias: plataforma com balcão um bloco para fora sobre o friso aceso,
## merlões alternados no parapeito, quinas mais altas com lanterna e uma
## guarita de tijolo no meio com a bandeira.
static func _ameias(m: Dictionary, r: Rect2i, y: int) -> int:
	var c := _centro(r)
	var h := r.size.x / 2 + 1
	for dx in range(-h, h + 1):
		for dz in range(-h, h + 1):
			var borda := maxi(absi(dx), absi(dz)) == h
			m[Vector3i(c.x + dx, y, c.y + dz)] = GinasioMonumental.CLARA
			if borda:
				m[Vector3i(c.x + dx, y - 1, c.y + dz)] = GinasioMonumental.FAIXA
				var quina := absi(dx) == h and absi(dz) == h
				if quina:
					m[Vector3i(c.x + dx, y + 1, c.y + dz)] = GinasioMonumental.CLARA
					m[Vector3i(c.x + dx, y + 2, c.y + dz)] = GinasioMonumental.CLARA
					m[Vector3i(c.x + dx, y + 3, c.y + dz)] = GinasioMonumental.LANTERNA
				elif posmod(dx + dz, 2) == 0:
					m[Vector3i(c.x + dx, y + 1, c.y + dz)] = GinasioMonumental.TIJOLO
					m[Vector3i(c.x + dx, y + 2, c.y + dz)] = GinasioMonumental.CLARA_LAJE
	for dy in range(1, 4):
		_anel(m, c.x, c.y, 1, y + dy, GinasioMonumental.TIJOLO)
	_anel(m, c.x, c.y, 1, y + 4, GinasioMonumental.CLARA)
	m[Vector3i(c.x, y + 4, c.y)] = GinasioMonumental.CLARA
	GinasioMonumental._bandeira(m, c.x, y + 5, c.y)
	return y + 6


## Chaminé: terraço de cornija, chaminé de tijolo 3x3 com cintas claras e boca
## acesa (magma e chama no miolo), e um suspiro menor no canto com lanterna.
static func _chamine(m: Dictionary, r: Rect2i, y: int) -> int:
	var c := _centro(r)
	_cornija(m, r, y)
	var topo := y + 9
	for yy in range(y + 1, topo + 1):
		var cinta := (yy - y) % 3 == 0
		_anel(m, c.x, c.y, 1, yy, GinasioMonumental.CLARA if cinta else GinasioMonumental.TIJOLO)
	_anel(m, c.x, c.y, 2, topo, GinasioMonumental.ESCURA)
	m[Vector3i(c.x, topo - 1, c.y)] = MAGMA
	m[Vector3i(c.x, topo, c.y)] = CHAMA
	var canto := Vector2i(r.position.x + 1, r.end.y - 2)
	for yy in range(y + 1, y + 5):
		m[Vector3i(canto.x, yy, canto.y)] = GinasioMonumental.TIJOLO
	m[Vector3i(canto.x, y + 5, canto.y)] = GinasioMonumental.LANTERNA
	return topo


## Domo de vidro de estufa: cornija, anel de madeira e meia esfera de vidro
## com nervuras de madeira nos eixos, folhagem florida dentro e lanterna no
## alto.
static func _domo_vidro(m: Dictionary, r: Rect2i, y: int) -> int:
	var c := _centro(r)
	_cornija(m, r, y)
	var raio := r.size.x / 2 + 0.5
	var alcance := int(ceil(raio))
	var y0 := y + 1
	for dy in range(alcance + 1):
		for dx in range(-alcance, alcance + 1):
			for dz in range(-alcance, alcance + 1):
				var d := Vector3(dx, dy, dz).length()
				if d > raio + 0.5 or d < raio - 0.5:
					continue
				var id := VIDRO_ESTUFA
				if dy == 0 or dx == 0 or dz == 0:
					id = GinasioMonumental.MADEIRA
				m[Vector3i(c.x + dx, y0 + dy, c.y + dz)] = id
	m[Vector3i(c.x, y0, c.y)] = GinasioMonumental.FOLHAS
	m[Vector3i(c.x, y0 + 1, c.y)] = 111  ## folhas floridas (F-004)
	var y_topo := y0 + alcance
	m[Vector3i(c.x, y_topo, c.y)] = GinasioMonumental.LANTERNA
	return y_topo


## Direção "para fora" do anel no ponto (dx, dz) a partir do centro.
static func _fora(dx: int, dz: int) -> Vector2i:
	if absi(dz) >= absi(dx):
		return Vector2i(0, signi(dz))
	return Vector2i(signi(dx), 0)
