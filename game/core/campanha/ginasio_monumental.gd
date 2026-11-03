class_name GinasioMonumental
extends RefCounted
## Construção dos ginásios no formato "ambientes" (Missão 4, ADR-045): cada
## ambiente do JSON tem tipo e retângulo (x e z relativos, inclusivos) e este
## arquivo transforma isso em blocos, na ordem do JSON (o último vence). O
## Ginásio Normal usa este formato para reproduzir a referência visual oficial:
## praça com fontes, fachada com o emblema, torres, salão, loja, Centro
## Pokémon, jardim interno, galeria, percurso, vestiário, arena e terraço.
## Puro e determinístico: o resultado vai para o mesmo mapa Vector3i -> id que
## PlantaGinasio usa para os ginásios no formato antigo ("salas").

## Blocos de acabamento (data/blocks, ADR-045).
const GRAMA: int = 1
const TRONCO: int = 4
const FOLHAS: int = 5
const TOCHA: int = 9
const AGUA: int = 16
const MUDA: int = 17
const COGUMELO: int = 18
const TABUA: int = 23
const VIDRO: int = 24
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const ESCURA: int = 33
const VERMELHO: int = 34
const BRANCO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const PRATELEIRA: int = 39
const ARMARIO: int = 40
const TELA: int = 41

## Estandarte de 3 de largura, de cima para baixo: pano vermelho com o emblema
## (metade vermelha, faixa preta com o botão, metade branca) e a ponta em V.
const ESTANDARTE: Array[String] = ["RRR", "RRR", "RRR", "PBP", "BBB", "RRR", "R.R"]


static func gerar(c: Dictionary, mapa: Dictionary) -> void:
	_gerar_ambientes(c, mapa)
	## Copas e sacadas que passariam da borda do terreno ficam de fora.
	var limite := Rect2i(0, 0, int(c["largura"]), int(c["profundidade"]))
	for pos: Vector3i in mapa.keys():
		if pos.y < 0 or not limite.has_point(Vector2i(pos.x, pos.z)):
			mapa.erase(pos)


static func _gerar_ambientes(c: Dictionary, mapa: Dictionary) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var r := _ret(a)
		match String(a["tipo"]):
			"praca":
				_praca(r, mapa)
			"jardim_lateral":
				_jardim_lateral(r, mapa)
			"terraco":
				_terraco(r, mapa)
			"predio":
				_predio(r, int(a.get("altura", 9)), mapa)
			"parede":
				_parede(a, r, mapa)
			"salao":
				_salao(r, mapa)
			"loja":
				_loja(r, mapa)
			"centro_pokemon":
				_centro_pokemon(r, mapa)
			"jardim_interno":
				_jardim_interno(r, mapa)
			"galeria":
				_galeria(a, r, mapa)
			"percurso":
				_percurso(a, r, mapa)
			"vestiario":
				_vestiario(r, mapa)
			"arena_monumental":
				_arena(r, int(a.get("altura", 13)), mapa)
			"telhado":
				_telhado(a, r, int(a.get("altura", 10)), mapa)
			"torre":
				_torre(r, int(a.get("base", 10)), int(a.get("topo", 17)), mapa)
			"fachada_monumental":
				_fachada(a, r, mapa)


## Retângulo do ambiente: Rect2i com x/z inclusivos (position = x0, z0).
static func _ret(a: Dictionary) -> Rect2i:
	var x: Array = a["x"]
	var z: Array = a["z"]
	return Rect2i(int(x[0]), int(z[0]), int(x[1]) - int(x[0]) + 1, int(z[1]) - int(z[0]) + 1)


# --- primitivas ---------------------------------------------------------------


static func _caixa(
	m: Dictionary, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int, id: int
) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				m[Vector3i(x, y, z)] = id


static func _limpar(m: Dictionary, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				m.erase(Vector3i(x, y, z))


static func _piso(m: Dictionary, r: Rect2i, id: int) -> void:
	_caixa(m, r.position.x, r.end.x - 1, 0, 0, r.position.y, r.end.y - 1, id)


## Cor do emblema no ponto (u, v) a partir do centro, raio raio (v > 0 é a
## metade vermelha). -1 = fora do círculo.
static func _cor_do_emblema(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	var botao := maxi(1, raio / 3)
	if d > raio - 0.5:
		return PRETO
	if d <= botao - 0.5:
		return BRANCO
	if d <= botao + 0.5 or absi(v) == 0:
		return PRETO
	return VERMELHO if v > 0 else BRANCO


## Emblema em pé no plano z (largura em x, altura em y).
static func _emblema_em_pe(m: Dictionary, cx: int, cy: int, z: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id >= 0:
				m[Vector3i(cx + u, cy + v, z)] = id


## Emblema deitado no nível y; a metade vermelha fica para o z maior.
static func _emblema_deitado(m: Dictionary, cx: int, cz: int, y: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id >= 0:
				m[Vector3i(cx + u, y, cz + v)] = id


## Estandarte com o topo em y_topo. Em x0..x0+2 no plano z, ou (ao_longo_de_z)
## em z0..z0+2 no plano x.
static func _estandarte(
	m: Dictionary, a: int, y_topo: int, plano: int, ao_longo_de_z: bool = false
) -> void:
	for linha in range(ESTANDARTE.size()):
		var texto := ESTANDARTE[linha]
		for k in range(3):
			var ch := texto[k]
			if ch == ".":
				continue
			var id := VERMELHO
			if ch == "P":
				id = PRETO
			elif ch == "B":
				id = BRANCO
			var y := y_topo - linha
			if ao_longo_de_z:
				m[Vector3i(plano, y, a + k)] = id
			else:
				m[Vector3i(a + k, y, plano)] = id


## Poste de luz: base escura, haste de madeira e lanterna (ou tocha acesa).
static func _poste(m: Dictionary, x: int, z: int, altura: int, luz: int = LANTERNA) -> void:
	m[Vector3i(x, 1, z)] = ESCURA
	for y in range(2, altura):
		m[Vector3i(x, y, z)] = MADEIRA
	m[Vector3i(x, altura, z)] = luz


static func _arvore(m: Dictionary, x: int, z: int, altura: int) -> void:
	for y in range(1, altura + 1):
		m[Vector3i(x, y, z)] = TRONCO
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-1, 2):
				var canto := absi(dx) == 2 and absi(dz) == 2
				if canto or (dy == 1 and (absi(dx) == 2 or absi(dz) == 2)):
					continue
				var p := Vector3i(x + dx, altura + dy, z + dz)
				if not m.has(p) or m[p] == GRAMA:
					m[p] = FOLHAS
	m[Vector3i(x, altura + 2, z)] = FOLHAS


## Vaso de planta: caixote de madeira e folhagem.
static func _vaso(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = MADEIRA
	m[Vector3i(x, 2, z)] = FOLHAS


## Lustre pendurado do teto (corrente de cerca e lanterna na ponta).
static func _lustre(m: Dictionary, x: int, z: int, y_teto: int, luz: int = LANTERNA) -> void:
	m[Vector3i(x, y_teto - 1, z)] = CERCA
	m[Vector3i(x, y_teto - 2, z)] = luz


## Fonte retangular: borda clara, água por dentro e coluna com lanterna.
static func _fonte(m: Dictionary, x0: int, x1: int, z0: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			m[Vector3i(x, 0, z)] = ESCURA
			m[Vector3i(x, 1, z)] = CLARA if borda else AGUA
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	m[Vector3i(cx, 1, cz)] = CLARA
	m[Vector3i(cx, 2, cz)] = CLARA
	m[Vector3i(cx, 3, cz)] = AGUA
	if x1 - x0 >= 4:
		m[Vector3i(cx, 4, cz)] = LANTERNA


# --- exterior -----------------------------------------------------------------


static func _praca(r: Rect2i, m: Dictionary) -> void:
	_piso(m, r, GRAMA)
	var meio := r.position.x + r.size.x / 2
	var z0 := r.position.y
	var z1 := r.end.y - 1
	## Caminho com as cores do emblema até a porta.
	for x in range(meio - 4, meio + 5):
		var id := CLARA
		match absi(x - meio):
			0, 1:
				id = VERMELHO
			2:
				id = BRANCO
			3:
				id = PRETO
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = id
	## Faixas de pedra clara até as laterais.
	for x in range(r.position.x, r.end.x):
		m[Vector3i(x, 0, z1)] = CLARA
	## Fontes nos dois lados, com sebe baixa na frente.
	for x0: int in [r.position.x + 5, r.end.x - 12]:
		_fonte(m, x0, x0 + 6, z0 + 1, z0 + 4)
	for x in range(r.position.x, r.end.x):
		if absi(x - meio) > 5 and absi(x - meio) < 22:
			m[Vector3i(x, 1, z0)] = FOLHAS
	## Postes acesos ladeando o caminho e árvores nos cantos.
	_poste(m, meio - 7, z0 + 1, 4)
	_poste(m, meio + 7, z0 + 1, 4)
	_poste(m, meio - 14, z1, 4)
	_poste(m, meio + 14, z1, 4)
	_arvore(m, r.position.x + 1, z0 + 2, 5)
	_arvore(m, r.end.x - 2, z0 + 2, 5)


static func _jardim_lateral(r: Rect2i, m: Dictionary) -> void:
	_piso(m, r, GRAMA)
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var oeste := x0 == 0
	var caminho_a := x0 + 1
	var externo := x0 if oeste else x1
	var junto_parede := x1 if oeste else x0
	for z in range(r.position.y, r.end.y):
		m[Vector3i(caminho_a, 0, z)] = CLARA
		m[Vector3i(caminho_a + 1, 0, z)] = CLARA
		var k := z - r.position.y
		if k % 8 == 4:
			_arvore(m, externo, z, 5)
		elif k % 8 == 0:
			_poste(m, externo, z, 3)
		elif k % 2 == 1:
			m[Vector3i(junto_parede, 1, z)] = FOLHAS


static func _terraco(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	_piso(m, r, CLARA)
	for x in range(x0, x1 + 1):
		if x % 4 == 0:
			for z in range(z0, z1 + 1):
				m[Vector3i(x, 0, z)] = ESCURA
	var meio := x0 + r.size.x / 2
	_fonte(m, meio - 3, meio + 3, z0, z1)
	## Pérgolas de convivência com teto verde e bancos.
	for p0: int in [x0 + 5, x1 - 15]:
		for px: int in [p0, p0 + 10]:
			for pz: int in [z0, z1]:
				for y in range(1, 5):
					m[Vector3i(px, y, pz)] = MADEIRA
		for x in range(p0, p0 + 11):
			for z in range(z0, z1 + 1):
				m[Vector3i(x, 5, z)] = MADEIRA if (z == z0 or z == z1) else FOLHAS
		for x in range(p0 + 3, p0 + 8):
			m[Vector3i(x, 1, z1)] = MADEIRA
		m[Vector3i(p0 + 5, 4, (z0 + z1) / 2)] = LANTERNA
	_poste(m, meio - 6, z1, 4)
	_poste(m, meio + 6, z1, 4)
	_arvore(m, x0 + 1, z0 + 1, 5)
	_arvore(m, x1 - 1, z0 + 1, 5)


# --- prédio ---------------------------------------------------------------------


## Casca do prédio: piso claro, paredes externas com base escura, pilastras
## claras a cada 4, janelas largas em duas fileiras e cornija.
static func _predio(r: Rect2i, altura: int, m: Dictionary) -> void:
	_piso(m, r, CLARA)
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z: int in [z0, z1]:
			_trecho_externo(m, x, z, x - x0, x == x0 or x == x1, altura)
	for z in range(z0 + 1, z1):
		for x: int in [x0, x1]:
			_trecho_externo(m, x, z, z - z0, false, altura)


static func _trecho_externo(
	m: Dictionary, x: int, z: int, t: int, canto: bool, altura: int
) -> void:
	m[Vector3i(x, 0, z)] = ESCURA
	m[Vector3i(x, 1, z)] = ESCURA
	for y in range(2, altura + 1):
		var id := TIJOLO
		if canto or t % 4 == 0 or y == altura or y == 5:
			id = CLARA
		elif (y >= 2 and y <= 4) or (y >= 6 and y <= 8):
			id = VIDRO
		m[Vector3i(x, y, z)] = id


## Parede interna com aberturas (portas e portões) e janelas opcionais.
static func _parede(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var altura := int(a.get("altura", 9))
	var ao_longo_de_x := r.size.y == 1
	var n := r.size.x if ao_longo_de_x else r.size.y
	for k in range(n):
		var x := r.position.x + (k if ao_longo_de_x else 0)
		var z := r.position.y + (0 if ao_longo_de_x else k)
		m[Vector3i(x, 0, z)] = ESCURA
		for y in range(1, altura + 1):
			var id := TIJOLO
			if y == 1:
				id = ESCURA
			elif y == altura or k % 4 == 0:
				id = CLARA
			m[Vector3i(x, y, z)] = id
	for janela: Dictionary in a.get("janelas", []):
		var j := _ret(janela)
		var ys: Array = janela["y"]
		_caixa(
			m, j.position.x, j.end.x - 1, int(ys[0]), int(ys[1]), j.position.y, j.end.y - 1, VIDRO
		)
	for abertura: Dictionary in a.get("aberturas", []):
		var o := _ret(abertura)
		var h := int(abertura.get("altura", 3))
		_limpar(m, o.position.x, o.end.x - 1, 1, h, o.position.y, o.end.y - 1)
		## Moldura escura: verga em cima e um batente de cada lado.
		_caixa(m, o.position.x, o.end.x - 1, h + 1, h + 1, o.position.y, o.end.y - 1, ESCURA)
		var antes := o.position - (Vector2i(1, 0) if ao_longo_de_x else Vector2i(0, 1))
		var depois := o.end - Vector2i(1, 1) + (Vector2i(1, 0) if ao_longo_de_x else Vector2i(0, 1))
		for batente: Vector2i in [antes, depois]:
			_caixa(m, batente.x, batente.x, 1, h + 1, batente.y, batente.y, ESCURA)


static func _salao(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var meio := x0 + r.size.x / 2
	_piso(m, r, CLARA)
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if (x - meio) % 4 == 0 and z % 4 == 0:
				m[Vector3i(x, 0, z)] = ESCURA
	## Tapete vermelho com bordas brancas da porta ao balcão.
	for z in range(z0, z1 - 2):
		for dx in range(-2, 3):
			m[Vector3i(meio + dx, 0, z)] = BRANCO if absi(dx) == 2 else VERMELHO
	## Balcão da recepção e pilares com lanterna.
	for x in range(meio - 3, meio + 4):
		m[Vector3i(x, 1, z1 - 2)] = MADEIRA
	m[Vector3i(meio - 3, 2, z1 - 2)] = LANTERNA
	m[Vector3i(meio + 3, 2, z1 - 2)] = LANTERNA
	for px: int in [x0 + 4, x0 + 9, x1 - 9, x1 - 4]:
		for pz: int in [z0 + 1, z1 - 1]:
			for y in range(1, 10):
				m[Vector3i(px, y, pz)] = CLARA
			m[Vector3i(px, 1, pz)] = ESCURA
			m[Vector3i(px, 6, pz)] = LANTERNA
	_lustre(m, meio - 6, (z0 + z1) / 2, 10, TOCHA)
	_lustre(m, meio + 6, (z0 + z1) / 2, 10, TOCHA)
	_lustre(m, meio, z0 + 2, 10)
	for vaso: Vector2i in [Vector2i(x0, z1), Vector2i(x1, z1), Vector2i(x1, z0)]:
		_vaso(m, vaso.x, vaso.y)


static func _loja(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	_piso(m, r, TABUA)
	for y in range(1, 4):
		for z in range(z0, z1 + 1):
			m[Vector3i(x0, y, z)] = PRATELEIRA
		for x in range(x0 + 1, x1 + 1):
			m[Vector3i(x, y, z0)] = PRATELEIRA
			m[Vector3i(x, y, z1)] = PRATELEIRA
	for z in range(z0 + 1, z1):
		m[Vector3i(x0 + 2, 1, z)] = MADEIRA
	m[Vector3i(x0 + 2, 2, z0 + 1)] = LANTERNA
	_estandarte(m, x0 + 2, 9, z0)
	_lustre(m, x0 + 4, (z0 + z1) / 2, 10, TOCHA)


static func _centro_pokemon(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var meio_z := (z0 + z1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			m[Vector3i(x, 0, z)] = VERMELHO if borda or z == meio_z else BRANCO
	## Balcão vermelho e branco de 1 bloco (mais alto esconderia a Dora da
	## mira); lanternas nas pontas; atrás, a tela e o emblema na parede.
	for z in range(meio_z - 2, meio_z + 3):
		m[Vector3i(x1 - 2, 1, z)] = BRANCO if absi(z - meio_z) <= 1 else VERMELHO
	m[Vector3i(x1 - 2, 2, meio_z - 2)] = LANTERNA
	m[Vector3i(x1 - 2, 2, meio_z + 2)] = LANTERNA
	for z in range(meio_z - 1, meio_z + 2):
		for y in range(3, 5):
			m[Vector3i(x1 + 1, y, z)] = TELA
	_emblema_em_pe(m, (x0 + x1) / 2, 5, z1 + 1, 3)
	for x in range(x0, x0 + 3):
		m[Vector3i(x, 1, z1)] = VERMELHO
	_vaso(m, x1, z0)
	_vaso(m, x1, z1)
	_lustre(m, x0 + 2, meio_z, 10, TOCHA)
	_lustre(m, x1 - 1, meio_z, 10)


static func _jardim_interno(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var meio := x0 + r.size.x / 2
	_piso(m, r, GRAMA)
	for z in range(z0, z1 + 1):
		m[Vector3i(meio, 0, z)] = CLARA
	## Canteiros de sebe, árvores pequenas e flores dos dois lados do caminho.
	for z in range(z0 + 4, z0 + 7):
		m[Vector3i(x0 + 1, 1, z)] = FOLHAS
	for z in range(z0 + 1, z0 + 3):
		m[Vector3i(x1 - 1, 1, z)] = FOLHAS
	_arvore_pequena(m, x0 + 1, z0 + 1)
	_arvore_pequena(m, x1 - 1, z0 + 6)
	_arvore_pequena(m, x0 + 1, z1 - 4)
	for flor: Vector2i in [
		Vector2i(x0 + 2, z0 + 9), Vector2i(x1, z0 + 3), Vector2i(x1, z1 - 1), Vector2i(x0, z0 + 8)
	]:
		m[Vector3i(flor.x, 1, flor.y)] = MUDA
	m[Vector3i(x1, 1, z0 + 9)] = COGUMELO
	## Baú secreto no canto do fundo: sebe alta de um lado, baixa do outro.
	for y in range(1, 3):
		m[Vector3i(x0, y, z1 - 1)] = FOLHAS
		m[Vector3i(x0 + 1, y, z1 - 1)] = FOLHAS
	m[Vector3i(x0 + 1, 1, z1)] = FOLHAS
	_poste(m, x1, z1 - 4, 3, TOCHA)


static func _arvore_pequena(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = MADEIRA
	m[Vector3i(x, 2, z)] = TRONCO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, 3, z + dz)] = FOLHAS
	m[Vector3i(x, 4, z)] = FOLHAS


## Galeria: piso claro com passadeira vermelha de borda preta no eixo ("x"
## ou "z") e lustres a cada 8 blocos (um aceso a cada 16).
static func _galeria(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	_piso(m, r, CLARA)
	var em_x := String(a.get("eixo", "x")) == "x"
	var largura := r.size.y if em_x else r.size.x
	var vermelhos: Array[int] = [largura / 2]
	if largura % 2 == 0:
		vermelhos.append(largura / 2 - 1)
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var u := z - z0 if em_x else x - x0
			if vermelhos.has(u):
				m[Vector3i(x, 0, z)] = VERMELHO
			elif vermelhos.has(u - 1) or vermelhos.has(u + 1):
				m[Vector3i(x, 0, z)] = PRETO
	if em_x:
		var k := x0 + 4
		while k < x1 - 1:
			_lustre(m, k, (z0 + z1) / 2, 10)
			k += 8
	else:
		_lustre(m, (x0 + x1) / 2, (z0 + z1) / 2, 10)
		_vaso(m, x0, z0)
		_vaso(m, x1, z0)


## Percurso de desafios: cada fileira tem a altura do JSON ("degraus": [[z,
## altura]]); "barreiras": [[z, x0, x1]] põe vidro acima da fileira, menos na
## passagem x0..x1 — o caminho vira um zigue-zague sem queda perigosa (no
## máximo 1 bloco de diferença entre fileiras vizinhas).
static func _percurso(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	_piso(m, r, CLARA)
	var alturas: Dictionary = {}
	for degrau: Array in a.get("degraus", []):
		var z := int(degrau[0])
		var h := int(degrau[1])
		alturas[z] = h
		for x in range(x0, x1 + 1):
			for y in range(1, h + 1):
				m[Vector3i(x, y, z)] = TIJOLO if y < h else CLARA
			if h > 0 and (x == x0 or x == x1):
				m[Vector3i(x, h, z)] = VERMELHO
	for barreira: Array in a.get("barreiras", []):
		var z := int(barreira[0])
		var h := int(alturas.get(z, 0))
		for x in range(x0, x1 + 1):
			if x >= int(barreira[1]) and x <= int(barreira[2]):
				continue
			m[Vector3i(x, h + 1, z)] = ESCURA
			m[Vector3i(x, h + 2, z)] = VIDRO
	_lustre(m, (x0 + x1) / 2, r.position.y + r.size.y / 2, 10, TOCHA)
	_lustre(m, (x0 + x1) / 2, r.position.y + 2, 10)


static func _vestiario(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = BRANCO if (x + z) % 2 == 0 else PRETO
	## Fileira de armários na parede do fundo, com faixa vermelha em cima.
	for x in range(x0 + 1, x1 + 1):
		m[Vector3i(x, 1, z0)] = ARMARIO
		m[Vector3i(x, 2, z0)] = ARMARIO
		m[Vector3i(x, 3, z0)] = VERMELHO
	## Chuveiro de vidro no canto e banco de madeira.
	for y in range(1, 4):
		m[Vector3i(x1 - 1, y, z0 + 1)] = VIDRO
		m[Vector3i(x1 - 1, y, z0 + 2)] = VIDRO
	m[Vector3i(x1, 5, z0 + 1)] = AGUA
	m[Vector3i(x1, 5, z0 + 2)] = AGUA
	m[Vector3i(x1, 6, z0 + 1)] = ESCURA
	m[Vector3i(x1, 6, z0 + 2)] = ESCURA
	m[Vector3i(x0 + 1, 1, z1)] = MADEIRA
	_lustre(m, (x0 + x1) / 2, (z0 + z1) / 2, 10, TOCHA)


## Arena monumental: paredes até a altura, campo com o emblema no chão,
## arquibancadas de 4 degraus dos dois lados (corredor de entrada no leste),
## emblema e estandartes no fundo, lustres e teto com o emblema visto de cima.
static func _arena(r: Rect2i, altura: int, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	_piso(m, r, ESCURA)
	## Paredes da caixa da arena, da altura das salas até o teto alto.
	for x in range(x0 - 1, x1 + 2):
		for z: int in [z0 - 1, z1 + 1]:
			for y in range(10, altura + 1):
				m[Vector3i(x, y, z)] = CLARA if (y == altura or x % 4 == 0) else TIJOLO
	for z in range(z0 - 1, z1 + 2):
		for x: int in [x0 - 1, x1 + 1]:
			for y in range(10, altura + 1):
				var id := CLARA if (y == altura or z % 4 == 0) else TIJOLO
				if y >= 11 and y <= 12 and z % 4 == 2:
					id = VIDRO
				m[Vector3i(x, y, z)] = id
	## Campo branco com o emblema no centro.
	for x in range(x0 + 4, x1 - 3):
		for z in range(z0 + 1, z1):
			m[Vector3i(x, 0, z)] = BRANCO
	_emblema_deitado(m, cx, cz, 0, mini(6, (z1 - z0) / 2 - 1))
	## Arquibancadas: 4 degraus, assento vermelho e branco alternado.
	for degrau in range(4):
		var h := 4 - degrau
		for z in range(z0, z1 + 1):
			var assento := VERMELHO if z % 2 == 0 else BRANCO
			for x: int in [x0 + degrau, x1 - degrau]:
				for y in range(1, h):
					m[Vector3i(x, y, z)] = TIJOLO
				m[Vector3i(x, h, z)] = assento
	## Corredor de entrada pelo leste, vindo do vestiário.
	_limpar(m, x1 - 3, x1, 1, 4, z0 + 1, z0 + 3)
	## Fundo: emblema grande, estandartes e lanternas.
	_emblema_em_pe(m, cx, 8, z1 + 1, 5)
	_estandarte(m, cx - 10, 11, z1 + 1)
	_estandarte(m, cx + 8, 11, z1 + 1)
	m[Vector3i(cx - 7, 6, z1 + 1)] = LANTERNA
	m[Vector3i(cx + 7, 6, z1 + 1)] = LANTERNA
	## Frente: janela de observação para o salão e estandartes acima.
	_caixa(m, x0 + 5, x1 - 5, 2, 6, z0 - 1, z0 - 1, VIDRO)
	_estandarte(m, cx - 8, 13, z0 - 1)
	_estandarte(m, cx + 6, 13, z0 - 1)
	## Sacadas nas laterais e lustres acesos.
	for z in range(z0 + 2, z1 - 1):
		m[Vector3i(x0, 7, z)] = CLARA
		m[Vector3i(x1, 7, z)] = CLARA
		m[Vector3i(x0 + 1, 8, z)] = VIDRO
		m[Vector3i(x1 - 1, 8, z)] = VIDRO
	for lx: int in [cx - 7, cx + 7]:
		for lz: int in [cz - 3, cz + 3]:
			_lustre(m, lx, lz, altura + 1, TOCHA)
	for canto: Vector2i in [
		Vector2i(x0 + 4, z0 + 1),
		Vector2i(x1 - 4, z0 + 1),
		Vector2i(x0 + 4, z1 - 1),
		Vector2i(x1 - 4, z1 - 1)
	]:
		m[Vector3i(canto.x, 1, canto.y)] = ESCURA
		m[Vector3i(canto.x, 2, canto.y)] = LANTERNA
	## Teto alto com o emblema visto de cima e mureta.
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var borda := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			m[Vector3i(x, altura + 1, z)] = CLARA if borda else MADEIRA
			if borda:
				m[Vector3i(x, altura + 2, z)] = LANTERNA if (x + z) % 6 == 0 else CLARA
	_emblema_deitado(m, cx, cz, altura + 1, 6)


## Telhado plano de madeira escura com faixas de pedra, claraboias de vidro,
## mureta clara e lanternas; deixa o vão da arena ("vao") para o teto alto.
static func _telhado(a: Dictionary, r: Rect2i, y: int, m: Dictionary) -> void:
	var vao := _ret(a["vao"]) if a.has("vao") else Rect2i()
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if vao.has_point(Vector2i(x, z)):
				continue
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			var celula := Vector3i(x, y, z)
			if borda:
				m[celula] = CLARA
				m[Vector3i(x, y + 1, z)] = LANTERNA if (x + z) % 8 == 0 else CLARA
			elif not m.has(celula):
				m[celula] = ESCURA if x % 6 == 0 else MADEIRA
	for claraboia: Dictionary in a.get("claraboias", []):
		var c := _ret(claraboia)
		_caixa(m, c.position.x, c.end.x - 1, y, y, c.position.y, c.end.y - 1, VIDRO)
	## Canteiros no telhado (jardins elevados).
	for canteiro: Dictionary in a.get("canteiros", []):
		var c := _ret(canteiro)
		_caixa(m, c.position.x, c.end.x - 1, y + 1, y + 1, c.position.y, c.end.y - 1, FOLHAS)


## Torre acima do telhado: cantos claros, tijolo, janelas, cornija e telhado em
## pirâmide escalonada com lanterna no alto.
static func _torre(r: Rect2i, base: int, topo: int, m: Dictionary) -> void:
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
				var id := TIJOLO
				if canto or y == topo or y == base + 1:
					id = CLARA
				elif (x == cx or z == cz) and y >= base + 3 and y <= topo - 2:
					id = VIDRO
				m[Vector3i(x, y, z)] = id
	## Sacada na base, com mureta de vidro e lanternas nos cantos.
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var fora := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			if fora and not m.has(Vector3i(x, base, z)):
				m[Vector3i(x, base, z)] = CLARA
	for canto: Vector2i in [
		Vector2i(x0 - 1, z0 - 1),
		Vector2i(x1 + 1, z0 - 1),
		Vector2i(x0 - 1, z1 + 1),
		Vector2i(x1 + 1, z1 + 1)
	]:
		m[Vector3i(canto.x, base + 1, canto.y)] = LANTERNA
	var i := 0
	while x0 + i <= x1 - i and z0 + i <= z1 - i:
		var y := topo + 1 + i
		for x in range(x0 + i, x1 - i + 1):
			for z in range(z0 + i, z1 - i + 1):
				m[Vector3i(x, y, z)] = ESCURA if i % 2 == 0 else MADEIRA
		i += 1
	m[Vector3i(cx, topo + 1 + i, cz)] = LANTERNA
	## Folhagem pendendo das janelas (jardins nas torres).
	for x: int in [x0, x1]:
		m[Vector3i(x, topo - 1, cz - 1)] = FOLHAS
		m[Vector3i(x, topo - 1, cz + 1)] = FOLHAS


## Fachada monumental: bloco central acima do telhado com o emblema, portal com
## colunas e marquise, estandartes, arandelas e frontão escalonado.
static func _fachada(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z := r.position.y
	var topo := int(a.get("topo", 18))
	var cx := (x0 + x1) / 2
	var porta: Array = a["porta"]
	var p0 := int(porta[0])
	var p1 := int(porta[1])
	## Volume central: 4 de fundo acima do telhado, frente trabalhada.
	_caixa(m, x0, x1, 10, topo - 1, z + 1, z + 3, TIJOLO)
	for x in range(x0, x1 + 1):
		for y in range(1, topo + 1):
			var id := TIJOLO
			if x == x0 or x == x1 or x == x0 + 1 or x == x1 - 1 or y == topo:
				id = CLARA
			elif y == 1:
				id = ESCURA
			m[Vector3i(x, y, z)] = id
	_emblema_em_pe(m, cx, 11, z, 6)
	## Frontão escalonado e lanterna no alto.
	for degrau in range(3):
		for x in range(x0 + 3 + degrau * 2, x1 - 2 - degrau * 2):
			m[Vector3i(x, topo + 1 + degrau, z)] = CLARA if degrau < 2 else ESCURA
	m[Vector3i(cx, topo + 4, z)] = LANTERNA
	## Porta principal com batentes e verga escuros.
	_limpar(m, p0, p1, 1, 4, z, z)
	for y in range(1, 6):
		m[Vector3i(p0 - 1, y, z)] = ESCURA
		m[Vector3i(p1 + 1, y, z)] = ESCURA
	for x in range(p0, p1 + 1):
		if not m.has(Vector3i(x, 5, z)) or m[Vector3i(x, 5, z)] == TIJOLO:
			m[Vector3i(x, 5, z)] = ESCURA
	## Marquise sobre colunas, com floreiras e lanternas penduradas.
	var mz0 := z - 3
	for coluna: int in [x0 + 3, p0 - 1, p1 + 1, x1 - 3]:
		for y in range(1, 7):
			m[Vector3i(coluna, y, mz0)] = CLARA
		m[Vector3i(coluna, 1, mz0)] = ESCURA
	for x in range(x0 + 2, x1 - 1):
		for zz in range(mz0, z):
			m[Vector3i(x, 7, zz)] = CLARA
		m[Vector3i(x, 8, mz0)] = FOLHAS if (x < p0 - 2 or x > p1 + 2) else VERMELHO
	m[Vector3i(p0 - 3, 6, mz0 + 1)] = LANTERNA
	m[Vector3i(p1 + 3, 6, mz0 + 1)] = LANTERNA
	## Estandartes e arandelas na frente do prédio, fora do bloco central.
	for e: int in a.get("estandartes", []):
		_estandarte(m, e, 9, z - 1)
	for s: int in a.get("arandelas", []):
		m[Vector3i(s, 5, z - 1)] = LANTERNA
