class_name GinasioExterior
extends RefCounted
## Exterior do Ginásio Normal (Missão 4b, ADR-046), a partir das quatro
## referências: praça com o emblema no chão e piscinas com cascata dos dois
## lados da escadaria (fachada e vista superior), jardins laterais com caminho
## de faixas vermelhas, canteiros, lanternas, árvores e canal com ponte
## (lateral e superior), terraço dos fundos com lago, cascata e guarda-sóis
## (traseira) e o embasamento: o prédio fica 2 blocos acima da praça, com
## passarela de guarda-corpo de vidro e escadas. Tudo no chão (y 0 = praça);
## GinasioMonumental sobe o prédio por cima.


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


## Mesa com guarda-sol vermelho e branco e duas cadeiras (terraço).
static func _guarda_sol(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = GinasioMonumental.MADEIRA
	m[Vector3i(x, 2, z)] = GinasioMonumental.CERCA
	m[Vector3i(x, 3, z)] = GinasioMonumental.CERCA
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, 4, z + dz)] = (
				GinasioMonumental.VERMELHO if (dx + dz) % 2 == 0 else GinasioMonumental.BRANCO
			)
	m[Vector3i(x - 1, 1, z)] = GinasioMonumental.LAJE
	m[Vector3i(x + 1, 1, z)] = GinasioMonumental.LAJE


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


# --- jardins laterais -------------------------------------------------------------


## Jardim de um lado do prédio. u é a distância do embasamento para fora: faixa
## de canteiro com sebe e piscinas de cascata (u 0 a 2), caminho claro entre
## faixas vermelhas (u 3 a 7), gramado com árvores e lanternas (u 8 a 12) e o
## canal com ponte na borda (u 13 e 14); em "escada" o caminho atravessa tudo
## até a ponte, vindo da escada do embasamento.
static func jardim_lateral(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var oeste := String(a.get("lado", "oeste")) == "oeste"
	var perto := r.end.x - 1 if oeste else r.position.x
	var passo := -1 if oeste else 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var escada: Array = a.get("escada", [z0, z0 - 1])
	for u in range(r.size.x):
		var x := perto + passo * u
		for z in range(z0, z1 + 1):
			var id := GinasioMonumental.GRAMA
			if u == 3 or u == 7:
				id = GinasioMonumental.VERMELHO
			elif u >= 4 and u <= 6:
				id = GinasioMonumental.CLARA
			elif u >= 13:
				id = GinasioMonumental.AGUA
			m[Vector3i(x, 0, z)] = id
			if u == 0 and z % 2 == 0:
				m[Vector3i(x, 1, z)] = GinasioMonumental.FOLHAS
			elif (u == 1 or u == 2 or (u >= 8 and u <= 12)) and (x * 3 + z * 5) % 5 == 0:
				m[Vector3i(x, 1, z)] = GinasioMonumental.FLORES
	## Travessa da escada até a ponte sobre o canal.
	for u in range(r.size.x):
		var x := perto + passo * u
		for z in range(int(escada[0]) - 1, int(escada[1]) + 2):
			var borda := z == int(escada[0]) - 1 or z == int(escada[1]) + 1
			var id := GinasioMonumental.VERMELHO if borda else GinasioMonumental.CLARA
			if u >= 13:
				id = GinasioMonumental.MADEIRA if not borda else GinasioMonumental.AGUA
			m[Vector3i(x, 0, z)] = id
			m.erase(Vector3i(x, 1, z))
	for piscina: Array in a.get("piscinas", []):
		var xa := mini(perto, perto + passo * 3)
		_piscina(
			m,
			Rect2i(xa, int(piscina[0]), 4, int(piscina[1]) - int(piscina[0]) + 1),
			Vector2i(-passo, 0)
		)
	var x_arvore := perto + passo * 10
	for z: int in [z0 + 4, z0 + 24]:
		_arvore_no_canteiro(m, x_arvore, z)
	for z: int in [z0 + 10, z0 + 19]:
		GinasioMonumental.arvore_pequena(m, x_arvore, z)
	for z in range(z0 + 2, z1 + 1, 4):
		if z >= int(escada[0]) - 1 and z <= int(escada[1]) + 1:
			continue
		_luminaria(m, perto + passo * (7 if (z - z0) % 8 == 2 else 12), z)


# --- terraço dos fundos -------------------------------------------------------------


## Fundos: caminho claro com faixa vermelha, lago no meio (a cascata cai do
## embasamento), pátios com guarda-sóis nos dois cantos e lanternas.
static func terraco(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = GinasioMonumental.CLARA
		m[Vector3i(x, 0, z1 - 1)] = GinasioMonumental.VERMELHO
	var lago: Array = a["lago"]
	_piscina(m, Rect2i(int(lago[0]), z1 - 1, int(lago[1]) - int(lago[0]) + 1, 2), Vector2i(0, -1))
	## Pátios dos cantos: grama com borda de flores, guarda-sóis e uma árvore.
	for canto: int in [x0, x1 - 13]:
		_canteiro(m, canto, canto + 13, z0, z0)
		for gx: int in [canto + 4, canto + 9]:
			_guarda_sol(m, gx, z0 + 2)
		_luminaria(m, canto + 1 if canto == x0 else canto + 12, z1)
	for x in range(x0 + 20, x1 - 19, 8):
		if x < int(lago[0]) - 1 or x > int(lago[1]) + 1:
			_luminaria(m, x, z1)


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
