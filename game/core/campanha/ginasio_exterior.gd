class_name GinasioExterior
extends RefCounted
## Exterior do Ginásio Normal (Missão 4b, ADR-046): praça com o emblema no
## chão e piscinas com cascata dos dois lados da escadaria e o embasamento — o
## prédio fica 2 blocos acima da praça, com passarela de guarda-corpo de vidro
## e escadas. Na expansão monumental (ADR-053) os jardins laterais e o terraço
## dos fundos, que não cabem mais no mundo, viram os pátios-jardim dos dois
## lados do hall (no piso do prédio) e os fundos viram a reserva da arena.
## Praça e embasamento ficam no chão (y 0 = praça); GinasioMonumental sobe o
## prédio, os pátios e a reserva por cima.


## Lanterna baixa sobre pedestal de pedra clara (luminárias do caminho).
static func _luminaria(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = GinasioMonumental.CLARA
	m[Vector3i(x, 2, z)] = GinasioMonumental.LANTERNA


## Árvore no canteiro quadrado de sebe baixa (vista superior).
static func _arvore_no_canteiro(m: Dictionary, x: int, z: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			if dx != 0 or dz != 0:
				m[Vector3i(x + dx, 1, z + dz)] = GinasioMonumental.FOLHAS
	GinasioMonumental.arvore(m, x, z, 5)


## Piscina rasa no chão: borda clara (menos no lado "aberto", encostado no
## embasamento de onde cai a cascata) e água por dentro.
static func _piscina(m: Dictionary, r: Rect2i, aberto: Vector2i) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var borda_x := x == r.position.x or x == r.end.x - 1
			var borda_z := z == r.position.y or z == r.end.y - 1
			var lado_aberto := (
				(aberto.x < 0 and x == r.position.x)
				or (aberto.x > 0 and x == r.end.x - 1)
				or (aberto.y < 0 and z == r.position.y)
				or (aberto.y > 0 and z == r.end.y - 1)
			)
			if (borda_x or borda_z) and not lado_aberto:
				m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA
				m[Vector3i(x, 1, z)] = GinasioMonumental.CLARA
			else:
				m[Vector3i(x, 0, z)] = GinasioMonumental.AGUA


## Canteiro de grama com flores vermelhas salteadas e sebe na borda de trás.
static func _canteiro(m: Dictionary, x0: int, x1: int, z0: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = GinasioMonumental.GRAMA
			if (x * 3 + z * 5) % 4 == 0:
				m[Vector3i(x, 1, z)] = GinasioMonumental.FLORES


# --- praça ----------------------------------------------------------------------


## Praça da frente: piso claro com faixa vermelha, caminho em xadrez até a
## escadaria, emblema deitado no chão, piscinas com cascata dos dois lados,
## canteiros, árvores e lanternas baixas.
static func praca(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var centro: Array = a["mosaico"]
	var meio := int(centro[0])
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA
		m[Vector3i(x, 0, z0 + 1)] = GinasioMonumental.VERMELHO
	## Gramados dos cantos e canteiros entre o anel de caminho e as piscinas.
	_canteiro(m, x0, x0 + 6, z0 + 2, z1)
	_canteiro(m, x1 - 6, x1, z0 + 2, z1)
	_canteiro(m, x0 + 12, meio - 15, z0 + 2, z1)
	_canteiro(m, meio + 15, x1 - 12, z0 + 2, z1)
	for x in range(x0 + 12, meio - 14):
		m[Vector3i(x, 1, z0 + 2)] = GinasioMonumental.FOLHAS
	for x in range(meio + 15, x1 - 11):
		m[Vector3i(x, 1, z0 + 2)] = GinasioMonumental.FOLHAS
	## Anel de caminho dos jardins chega até a borda da praça.
	for z in range(z0, z1 + 1):
		for lado: int in [x0 + 7, x0 + 11, x1 - 7, x1 - 11]:
			m[Vector3i(lado, 0, z)] = GinasioMonumental.VERMELHO
			m.erase(Vector3i(lado, 1, z))
		for x: int in [x0 + 8, x0 + 9, x0 + 10, x1 - 8, x1 - 9, x1 - 10]:
			m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA
			m.erase(Vector3i(x, 1, z))
	## Caminho central em xadrez preto e branco, miolo vermelho.
	for x in range(meio - 4, meio + 5):
		for z in range(z0, z1 + 1):
			var id := GinasioMonumental.VERMELHO
			if absi(x - meio) >= 3:
				id = GinasioMonumental.BRANCO if (x + z) % 2 == 0 else GinasioMonumental.PRETO
			m[Vector3i(x, 0, z)] = id
	GinasioMonumental.emblema_deitado(m, meio, int(centro[1]), 0, 2)
	for piscina: Array in a.get("piscinas", []):
		_piscina(
			m,
			Rect2i(int(piscina[0]), z0 + 2, int(piscina[1]) - int(piscina[0]) + 1, z1 - z0 - 2),
			Vector2i(0, 1)
		)
	## Lanternas baixas na borda e junto da escadaria; árvores nos cantos.
	for x in range(x0 + 4, x1, 8):
		if absi(x - meio) > 5:
			_luminaria(m, x, z0)
	_luminaria(m, meio - 6, z0 + 1)
	_luminaria(m, meio + 6, z0 + 1)
	_arvore_no_canteiro(m, x0 + 3, z0 + 3)
	_arvore_no_canteiro(m, x1 - 3, z0 + 3)


# --- embasamento --------------------------------------------------------------------


## Embasamento: o prédio fica "elevacao" blocos acima da praça. Em volta dele,
## passarela de pedra clara com guarda-corpo de vidro, postes com lanterna,
## canteiro de flores na frente da fachada; "degraus" rebaixam trechos até a
## altura "topo" (escadas) e "cascatas" viram cortina d'água na face.
static func embasamento(a: Dictionary, r: Rect2i, m: Dictionary, elevacao: int) -> void:
	var predio := GinasioMonumental.ret(a["predio"])
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if predio.has_point(Vector2i(x, z)):
				for y in range(elevacao):
					m[Vector3i(x, y, z)] = GinasioMonumental.TERRA
				continue
			m[Vector3i(x, 0, z)] = GinasioMonumental.ESCURA
			for y in range(1, elevacao):
				m[Vector3i(x, y, z)] = GinasioMonumental.TIJOLO
			var borda := x == x0 or x == x1 or z == z1
			if z == z0:
				## Frente: canteiro sobre o embasamento, sebe e flores.
				m[Vector3i(x, elevacao, z)] = GinasioMonumental.GRAMA
				m[Vector3i(x, elevacao + 1, z)] = (
					GinasioMonumental.FOLHAS if x % 3 == 0 else GinasioMonumental.FLORES
				)
			elif borda:
				m[Vector3i(x, elevacao, z)] = GinasioMonumental.CLARA
				if (x - x0 + z - z0) % 6 == 0:
					m[Vector3i(x, elevacao + 1, z)] = GinasioMonumental.CLARA
					m[Vector3i(x, elevacao + 2, z)] = GinasioMonumental.LANTERNA
				else:
					m[Vector3i(x, elevacao + 1, z)] = GinasioMonumental.VIDRO
			else:
				m[Vector3i(x, elevacao, z)] = GinasioMonumental.CLARA
	for degrau: Dictionary in a.get("degraus", []):
		var d := GinasioMonumental.ret(degrau)
		var topo := int(degrau["topo"])
		for x in range(d.position.x, d.end.x):
			for z in range(d.position.y, d.end.y):
				GinasioMonumental.limpar(m, x, x, topo + 1, elevacao + 2, z, z)
				m[Vector3i(x, topo, z)] = GinasioMonumental.CLARA
	for cascata: Dictionary in a.get("cascatas", []):
		var c := GinasioMonumental.ret(cascata)
		GinasioMonumental.caixa(
			m,
			c.position.x,
			c.end.x - 1,
			0,
			elevacao,
			c.position.y,
			c.end.y - 1,
			GinasioMonumental.CASCATA
		)
		if c.position.y == z0:
			## Na frente a água sai de baixo do canteiro: só sebe por cima.
			GinasioMonumental.caixa(
				m,
				c.position.x,
				c.end.x - 1,
				elevacao + 1,
				elevacao + 1,
				z0,
				z0,
				GinasioMonumental.FOLHAS
			)


# --- pátios e reserva da arena (ADR-053) ---------------------------------------------


## Pátio-jardim ao lado do hall, no piso do prédio: gramado com flores,
## caminho claro entre faixas vermelhas da escada da praça até a ala do fundo,
## travessa com a fonte no cruzamento, árvores em canteiro nos quatro
## quadrantes, bancos e luminárias. "bau" [x, z]: canto com sebe alta de dois
## lados e baixa do terceiro (o baú secreto aparece por cima da sebe baixa).
static func patio(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := int(a.get("caminho", (x0 + x1) / 2))
	var cz := (z0 + z1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var dx := absi(x - cx)
			var dz := absi(z - cz)
			var id := GinasioMonumental.GRAMA
			if dx <= 1 or dz <= 1:
				id = GinasioMonumental.CLARA
			elif dx == 2 or dz == 2:
				id = GinasioMonumental.VERMELHO
			m[Vector3i(x, 0, z)] = id
			if id == GinasioMonumental.GRAMA and (x * 3 + z * 5) % 4 == 0:
				m[Vector3i(x, 1, z)] = GinasioMonumental.FLORES
	PadraoNormal.fonte(m, cx, cz)
	for q: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		_arvore_no_canteiro(m, cx + q.x * 8, cz + q.y * 10)
		PadraoNormal.banco(m, cx + q.x * 6 - (1 if q.x < 0 else 0), cz + q.y * 3, 2)
	## ADR-054: ala de terraço na frente e cascata com espelho d'água junto do
	## caminho (as luminárias do caminho ficam na borda do espelho).
	if a.has("ala"):
		var ala: Dictionary = a["ala"]
		var portao: Array = ala["portao"]
		var escada: Array = ala["escada"]
		ArquiteturaNormal.ala_de_terraco(
			m,
			GinasioMonumental.ret(ala),
			Vector2i(int(portao[0]), int(portao[1])),
			Vector2i(int(escada[0]), int(escada[1]))
		)
	if a.has("espelho"):
		var e: Dictionary = a["espelho"]
		var queda: Array = e["cascata"]
		var espelho := GinasioMonumental.ret(e)
		ArquiteturaNormal.cascata_com_espelho(
			m, int(queda[0]), int(queda[1]), espelho.position.y - 1, 4, espelho
		)
	for z in range(z0 + 3, z1 - 1, 6):
		if absi(z - cz) > 3:
			_luminaria(m, cx - 3, z)
			_luminaria(m, cx + 3, z)
	if a.has("bau"):
		var b: Array = a["bau"]
		var bx := int(b[0])
		var bz := int(b[1])
		for y in range(1, 3):
			m[Vector3i(bx - 1, y, bz)] = GinasioMonumental.FOLHAS
			m[Vector3i(bx, y, bz + 1)] = GinasioMonumental.FOLHAS
			m[Vector3i(bx - 1, y, bz + 1)] = GinasioMonumental.FOLHAS
		m[Vector3i(bx, 1, bz - 1)] = GinasioMonumental.FOLHAS
		m[Vector3i(bx - 1, 1, bz - 1)] = GinasioMonumental.FOLHAS


## Reserva da arena: a área atrás do Portal fica pronta para a arena da
## próxima missão — piso claro no nível do prédio, linhas vermelhas a cada 8,
## borda escura com luminárias. Só onde nenhuma sala fez piso.
static func reserva(_a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if m.has(Vector3i(x, 0, z)):
				continue
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			var id := GinasioMonumental.CLARA
			if borda:
				id = GinasioMonumental.ESCURA
			elif (x - x0) % 8 == 0 or (z - z0) % 8 == 0:
				id = GinasioMonumental.VERMELHO
			m[Vector3i(x, 0, z)] = id
			if borda and (x + z) % 8 == 0:
				_luminaria(m, x, z)
