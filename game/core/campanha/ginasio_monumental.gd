class_name GinasioMonumental
extends RefCounted
## Construção dos ginásios no formato "ambientes" (Missão 4, ADR-045): cada
## ambiente do JSON tem tipo e retângulo (x e z relativos, inclusivos) e este
## arquivo transforma isso em blocos, na ordem do JSON (o último vence). O
## Ginásio Normal usa este formato para reproduzir a referência visual oficial:
## praça com fontes, fachada com o emblema, torres, salão, loja, Centro
## Pokémon, jardim interno, galeria, percurso, vestiário, arena e terraço.
## Missão 4b (ADR-046): o exterior (GinasioExterior) fica no chão e o prédio
## sobe "elevacao" blocos sobre o embasamento; beirais de telha vermelha com
## friso aceso, janelas acesas, estandartes, torres com emblema e bandeira e
## teto de vidro na arena, como nas quatro referências.
## Puro e determinístico: o resultado vai para o mesmo mapa Vector3i -> id que
## PlantaGinasio usa para os ginásios no formato antigo ("salas").

## Blocos de acabamento (data/blocks, ADR-045).
const GRAMA: int = 1
const TERRA: int = 2
const TRONCO: int = 4
const FOLHAS: int = 5
const TOCHA: int = 9
const AGUA: int = 16
const MUDA: int = 17
const COGUMELO: int = 18
const TABUA: int = 23
const VIDRO: int = 24
const LAJE: int = 25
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
## Exterior da Missão 4b (ADR-046).
const JANELA: int = 42
const CASCATA: int = 43
const FLORES: int = 44
const TELHA: int = 45
const FAIXA: int = 46
## Identidade arquitetônica (Missão G1, ADR-052; peças em PadraoNormal).
const TREPADEIRA: int = 47
const CORRENTE: int = 48
const PLACA: int = 49
const MEDALHAO: int = 50
## Deque do telhado sobre as salas do prédio (o teto visto de dentro).
const Y_TETO: int = 10

## Ambientes que ficam no chão (GinasioExterior); os outros são o prédio.
const EXTERIORES: Array[String] = ["praca", "jardim_lateral", "terraco", "embasamento"]
## Teto da planta: com o vilarejo no nível mais alto possível (y 38) o topo das
## bandeiras ainda cabe no chunk (64 de altura).
const ALTURA_MAXIMA: int = 25

## Estandarte de 3 de largura, de cima para baixo: pano vermelho com o emblema
## (metade vermelha, faixa preta com o botão, metade branca) e a ponta em V.
const ESTANDARTE: Array[String] = ["RRR", "RRR", "RRR", "PBP", "BBB", "RRR", "R.R"]

## Retângulo do ambiente "predio" (as torres sabem qual face dá para fora).
static var _predio := Rect2i()


static func gerar(c: Dictionary, mapa: Dictionary) -> void:
	var elevacao := int(c.get("elevacao", 0))
	_predio = Rect2i()
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "predio":
			_predio = ret(a)
	var predio: Dictionary = {}
	for a: Dictionary in c.get("ambientes", []):
		if EXTERIORES.has(String(a["tipo"])):
			_gerar_exterior(a, mapa, elevacao)
		else:
			_gerar_predio(a, predio, elevacao)
	## Placas de sinalização no plano das paredes internas (ADR-052).
	for sinal: Dictionary in c.get("sinalizacao", []):
		PadraoNormal.placa(predio, sinal)
	for pos: Vector3i in predio:
		mapa[pos + Vector3i(0, elevacao, 0)] = predio[pos]
	## Copas e sacadas que passariam da borda do terreno ficam de fora.
	var limite := Rect2i(0, 0, int(c["largura"]), int(c["profundidade"]))
	for pos: Vector3i in mapa.keys():
		if pos.y < 0 or pos.y > ALTURA_MAXIMA or not limite.has_point(Vector2i(pos.x, pos.z)):
			mapa.erase(pos)


static func _gerar_exterior(a: Dictionary, mapa: Dictionary, elevacao: int) -> void:
	var r := ret(a)
	match String(a["tipo"]):
		"praca":
			GinasioExterior.praca(a, r, mapa)
		"jardim_lateral":
			GinasioExterior.jardim_lateral(a, r, mapa)
		"terraco":
			GinasioExterior.terraco(a, r, mapa)
		"embasamento":
			GinasioExterior.embasamento(a, r, mapa, elevacao)


static func _gerar_predio(a: Dictionary, mapa: Dictionary, elevacao: int) -> void:
	var r := ret(a)
	match String(a["tipo"]):
		"predio":
			_predio_casca(r, int(a.get("altura", 9)), mapa)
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
			_fachada(a, r, mapa, elevacao)
		"fachada_traseira":
			_fachada_traseira(a, r, mapa)


## Retângulo do ambiente: Rect2i com x/z inclusivos (position = x0, z0).
static func ret(a: Dictionary) -> Rect2i:
	var x: Array = a["x"]
	var z: Array = a["z"]
	return Rect2i(int(x[0]), int(z[0]), int(x[1]) - int(x[0]) + 1, int(z[1]) - int(z[0]) + 1)


# --- primitivas ---------------------------------------------------------------


static func caixa(
	m: Dictionary, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int, id: int
) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				m[Vector3i(x, y, z)] = id


static func limpar(m: Dictionary, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				m.erase(Vector3i(x, y, z))


static func _piso(m: Dictionary, r: Rect2i, id: int) -> void:
	caixa(m, r.position.x, r.end.x - 1, 0, 0, r.position.y, r.end.y - 1, id)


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
static func emblema_deitado(m: Dictionary, cx: int, cz: int, y: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id >= 0:
				m[Vector3i(cx + u, y, cz + v)] = id


## Estandarte com o topo em y_topo. Em x0..x0+2 no plano z, ou (ao_longo_de_z)
## em z0..z0+2 no plano x. "corte" pula as primeiras linhas (estandarte mais
## curto sobre a passarela, para quem passa por baixo).
static func _estandarte(
	m: Dictionary, a: int, y_topo: int, plano: int, ao_longo_de_z: bool = false, corte: int = 0
) -> void:
	for linha in range(corte, ESTANDARTE.size()):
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
			var y := y_topo - linha + corte
			if ao_longo_de_z:
				m[Vector3i(plano, y, a + k)] = id
			else:
				m[Vector3i(a + k, y, plano)] = id


## Emblema em pé com aro de friso aceso em volta (visível à noite), no plano z
## (largura em x) ou, ao_longo_de_z, no plano x (largura em z).
static func _emblema_com_aro(
	m: Dictionary, cu: int, cy: int, plano: int, raio: int, ao_longo_de_z: bool = false
) -> void:
	for u in range(-raio - 1, raio + 2):
		for v in range(-raio - 1, raio + 2):
			var id := _cor_do_emblema(u, v, raio)
			if id < 0:
				var d := Vector2(u, v).length()
				if d > raio + 1.5:
					continue
				id = FAIXA
			if ao_longo_de_z:
				m[Vector3i(plano, cy + v, cu + u)] = id
			else:
				m[Vector3i(cu + u, cy + v, plano)] = id


## Mastro com bandeira vermelha e branca (topo das torres).
static func _bandeira(m: Dictionary, x: int, y: int, z: int) -> void:
	m[Vector3i(x, y, z)] = CERCA
	m[Vector3i(x, y + 1, z)] = CERCA
	m[Vector3i(x + 1, y + 1, z)] = VERMELHO
	m[Vector3i(x + 2, y + 1, z)] = VERMELHO
	m[Vector3i(x + 1, y, z)] = BRANCO
	m[Vector3i(x + 2, y, z)] = BRANCO


## Poste de luz: base escura, haste de madeira e lanterna (ou tocha acesa).
static func _poste(m: Dictionary, x: int, z: int, altura: int, luz: int = LANTERNA) -> void:
	m[Vector3i(x, 1, z)] = ESCURA
	for y in range(2, altura):
		m[Vector3i(x, y, z)] = MADEIRA
	m[Vector3i(x, altura, z)] = luz


static func arvore(m: Dictionary, x: int, z: int, altura: int) -> void:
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


## Lustre pendurado do teto (corrente e lanterna ou tocha na ponta).
static func _lustre(m: Dictionary, x: int, z: int, y_teto: int, luz: int = LANTERNA) -> void:
	m[Vector3i(x, y_teto - 1, z)] = CORRENTE
	m[Vector3i(x, y_teto - 2, z)] = luz


# --- prédio ---------------------------------------------------------------------


## Casca do prédio: piso claro, paredes externas com base escura, pilastras
## claras a cada 4, vidro embaixo e janelas acesas em cima; arandelas e
## estandartes nas laterais e no fundo (vistas lateral e traseira).
static func _predio_casca(r: Rect2i, altura: int, m: Dictionary) -> void:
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
	for z in range(z0 + 8, z1 - 6, 4):
		var lado := (z - z0) % 8 == 0
		for x: int in [x0 - 1, x1 + 1]:
			if lado:
				m[Vector3i(x, 5, z)] = LANTERNA
			else:
				_estandarte(m, z - 1, 8, x, true, 1)
	for x in range(x0 + 4, x1 - 3, 8):
		m[Vector3i(x, 5, z1 + 1)] = LANTERNA


static func _trecho_externo(
	m: Dictionary, x: int, z: int, t: int, canto: bool, altura: int
) -> void:
	m[Vector3i(x, 0, z)] = ESCURA
	m[Vector3i(x, 1, z)] = ESCURA
	for y in range(2, altura + 1):
		var id := TIJOLO
		if canto or t % 4 == 0 or y == 5 or y == altura:
			id = CLARA
		elif y <= 4:
			id = VIDRO
		elif y <= 8:
			id = JANELA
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
		var j := ret(janela)
		var ys: Array = janela["y"]
		caixa(
			m, j.position.x, j.end.x - 1, int(ys[0]), int(ys[1]), j.position.y, j.end.y - 1, VIDRO
		)
	for abertura: Dictionary in a.get("aberturas", []):
		var o := ret(abertura)
		var h := int(abertura.get("altura", 3))
		limpar(m, o.position.x, o.end.x - 1, 1, h, o.position.y, o.end.y - 1)
		## Moldura escura: verga em cima e um batente de cada lado.
		caixa(m, o.position.x, o.end.x - 1, h + 1, h + 1, o.position.y, o.end.y - 1, ESCURA)
		var antes := o.position - (Vector2i(1, 0) if ao_longo_de_x else Vector2i(0, 1))
		var depois := o.end - Vector2i(1, 1) + (Vector2i(1, 0) if ao_longo_de_x else Vector2i(0, 1))
		for batente: Vector2i in [antes, depois]:
			caixa(m, batente.x, batente.x, 1, h + 1, batente.y, batente.y, ESCURA)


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
	## Identidade (ADR-052): emblema no tapete, luz embutida dos dois lados do
	## caminho e teto de vigas em caixotões.
	emblema_deitado(m, meio, z0 + 3, 0, 3)
	PadraoNormal.luz_no_piso(m, Vector2i(meio - 4, z0), Vector2i(meio - 4, z1 - 3))
	PadraoNormal.luz_no_piso(m, Vector2i(meio + 4, z0), Vector2i(meio + 4, z1 - 3))
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	## Balcão da recepção e colunas monumentais com lanterna; o medalhão aceso
	## só nas quatro que ladeiam o tapete.
	for x in range(meio - 3, meio + 4):
		m[Vector3i(x, 1, z1 - 2)] = MADEIRA
	m[Vector3i(meio - 3, 2, z1 - 2)] = LANTERNA
	m[Vector3i(meio + 3, 2, z1 - 2)] = LANTERNA
	for px: int in [x0 + 4, x0 + 9, x1 - 9, x1 - 4]:
		for pz: int in [z0 + 1, z1 - 1]:
			var junto_ao_tapete := px == x0 + 9 or px == x1 - 9
			PadraoNormal.coluna(m, px, pz, Y_TETO - 1, junto_ao_tapete, 6)
	_lustre(m, meio - 6, (z0 + z1) / 2, Y_TETO, TOCHA)
	_lustre(m, meio + 6, (z0 + z1) / 2, Y_TETO, TOCHA)
	PadraoNormal.pendente(m, meio, z0 + 2, Y_TETO, 1, true)
	for px: int in [x0 + 2, x1 - 4]:
		PadraoNormal.pendente(m, px, z0 + 6, Y_TETO)
	## Sob as janelas da frente: bancos vermelhos com lanternas nas pontas e
	## floreiras; a frente da porta fica livre.
	PadraoNormal.banco(m, x0 + 1, z0, 2)
	PadraoNormal.banco(m, x1 - 2, z0, 2)
	for x in range(x0 + 5, meio - 4):
		PadraoNormal.floreira(m, x, z0)
	for x in range(meio + 5, x1 - 4):
		PadraoNormal.floreira(m, x, z0)
	for vaso: Vector2i in [Vector2i(x0, z1), Vector2i(x1, z1)]:
		_vaso(m, vaso.x, vaso.y)
	## Trepadeiras pendendo da moldura do teto.
	for t: Vector2i in [
		Vector2i(x0 + 6, z0),
		Vector2i(x1 - 6, z0),
		Vector2i(x0 + 2, z1),
		Vector2i(x1 - 2, z1),
		Vector2i(x0, z0 + 5),
		Vector2i(x1, z0 + 6),
	]:
		PadraoNormal.trepadeira(m, t.x, t.y, Y_TETO, 3)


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
	## Identidade (ADR-052): teto de vigas e luz de destaque sobre as prateleiras.
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	## Tampo de madeira com spots acesos alternados (luz pontual, não faixa
	## contínua, para não ofuscar).
	for z in range(z0, z1 + 1):
		m[Vector3i(x0, 4, z)] = FAIXA if z % 2 == 0 else MADEIRA
	for x in range(x0 + 1, x1 + 1):
		if not m.has(Vector3i(x, 4, z0)):
			m[Vector3i(x, 4, z0)] = FAIXA if x % 2 == 0 else MADEIRA
		m[Vector3i(x, 4, z1)] = FAIXA if x % 2 == 0 else MADEIRA
	_lustre(m, x0 + 4, (z0 + z1) / 2, Y_TETO, TOCHA)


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
	## Identidade (ADR-052): teto de vigas, lanterna ao lado do banco de
	## espera e trepadeiras nos cantos.
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	m[Vector3i(x0 + 3, 1, z1)] = MADEIRA
	m[Vector3i(x0 + 3, 2, z1)] = LANTERNA
	_vaso(m, x1, z0)
	_vaso(m, x1, z1)
	for t: Vector2i in [Vector2i(x0, z0), Vector2i(x1, z0 + 3), Vector2i(x1, z1 - 3)]:
		PadraoNormal.trepadeira(m, t.x, t.y, Y_TETO, 3)
	_lustre(m, x0 + 2, meio_z, Y_TETO, TOCHA)
	_lustre(m, x1 - 1, meio_z, Y_TETO)


static func _jardim_interno(r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var meio := x0 + r.size.x / 2
	_piso(m, r, GRAMA)
	for z in range(z0, z1 + 1):
		m[Vector3i(meio, 0, z)] = CLARA
	## Identidade (ADR-052): luz embutida dos dois lados do caminho, fonte no
	## lugar do antigo canteiro de sebe, banco com lanternas, trepadeiras.
	PadraoNormal.luz_no_piso(m, Vector2i(meio - 1, z0 + 1), Vector2i(meio - 1, z1), 3)
	PadraoNormal.luz_no_piso(m, Vector2i(meio + 1, z0 + 1), Vector2i(meio + 1, z1), 3)
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	PadraoNormal.fonte(m, x0 + 1, z0 + 4)
	for t: Vector2i in [
		Vector2i(x0, z0), Vector2i(x0, z0 + 7), Vector2i(x1, z0 + 8), Vector2i(x1, z1 - 1)
	]:
		PadraoNormal.trepadeira(m, t.x, t.y, Y_TETO, 3)
	for z in range(z0 + 1, z0 + 3):
		m[Vector3i(x1 - 1, 1, z)] = FOLHAS
	arvore_pequena(m, x0 + 1, z0 + 1)
	arvore_pequena(m, x1 - 1, z0 + 6)
	arvore_pequena(m, x0 + 1, z1 - 4)
	for flor: Vector2i in [
		Vector2i(x0 + 2, z0 + 9), Vector2i(x1, z0 + 3), Vector2i(x1, z1 - 1), Vector2i(x0, z0 + 8)
	]:
		m[Vector3i(flor.x, 1, flor.y)] = MUDA
	m[Vector3i(x1, 1, z0 + 9)] = COGUMELO
	PadraoNormal.banco(m, x1, z0 + 4, 2, true)
	## Baú secreto no canto do fundo: sebe alta de um lado, baixa do outro.
	for y in range(1, 3):
		m[Vector3i(x0, y, z1 - 1)] = FOLHAS
		m[Vector3i(x0 + 1, y, z1 - 1)] = FOLHAS
	m[Vector3i(x0 + 1, 1, z1)] = FOLHAS
	_poste(m, x1, z1 - 4, 3, TOCHA)


static func arvore_pequena(m: Dictionary, x: int, z: int) -> void:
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
	## Identidade (ADR-052): teto de vigas, luz embutida nas bordas pretas da
	## passadeira, arandelas e estandartes curtos (acima da cabeça) nas paredes
	## e trepadeiras.
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	if em_x:
		var k := x0 + 4
		while k < x1 - 1:
			_lustre(m, k, (z0 + z1) / 2, Y_TETO)
			k += 8
		PadraoNormal.luz_no_piso(m, Vector2i(x0 + 2, z0), Vector2i(x1, z0), 4)
		PadraoNormal.luz_no_piso(m, Vector2i(x0 + 2, z1), Vector2i(x1, z1), 4)
		var e := x0 + 6
		while e < x1 - 3:
			if absi(e + 1 - (x0 + x1) / 2) > 3:
				_estandarte(m, e, 8, z0, false, 2)
			m[Vector3i(e + 6, 5, z0)] = LANTERNA
			m[Vector3i(e + 1, 5, z1)] = LANTERNA
			PadraoNormal.trepadeira(m, e + 6, z1, Y_TETO, 2)
			e += 12
	else:
		_lustre(m, (x0 + x1) / 2, (z0 + z1) / 2, Y_TETO)
		_vaso(m, x0, z0)
		_vaso(m, x1, z0)
		for t: Vector2i in [Vector2i(x0, z0 + 2), Vector2i(x1, z1 - 2)]:
			PadraoNormal.trepadeira(m, t.x, t.y, Y_TETO, 3)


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
	## Identidade (ADR-052): teto de vigas e trepadeiras no alto das paredes
	## (longe do caminho dos degraus).
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	for t: Vector2i in [
		Vector2i(x0, r.position.y + 1), Vector2i(x1, r.position.y + 4), Vector2i(x0, r.end.y - 3)
	]:
		PadraoNormal.trepadeira(m, t.x, t.y, Y_TETO, 2)
	_lustre(m, (x0 + x1) / 2, r.position.y + r.size.y / 2, Y_TETO, TOCHA)
	_lustre(m, (x0 + x1) / 2, r.position.y + 2, Y_TETO)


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
	## Identidade (ADR-052): teto de vigas e luz funcional sobre os armários.
	PadraoNormal.teto_de_vigas(m, r, Y_TETO)
	for x in range(x0 + 1, x1 + 1):
		m[Vector3i(x, 4, z0)] = FAIXA if x % 2 == 0 else CLARA
	_lustre(m, (x0 + x1) / 2, (z0 + z1) / 2, Y_TETO, TOCHA)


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
	emblema_deitado(m, cx, cz, 0, mini(6, (z1 - z0) / 2 - 1))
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
	limpar(m, x1 - 3, x1, 1, 4, z0 + 1, z0 + 3)
	## Fundo: emblema grande, estandartes e lanternas.
	_emblema_em_pe(m, cx, 8, z1 + 1, 5)
	_estandarte(m, cx - 10, 11, z1 + 1)
	_estandarte(m, cx + 8, 11, z1 + 1)
	m[Vector3i(cx - 7, 6, z1 + 1)] = LANTERNA
	m[Vector3i(cx + 7, 6, z1 + 1)] = LANTERNA
	## Frente: janela de observação para o salão e estandartes acima.
	caixa(m, x0 + 5, x1 - 5, 2, 6, z0 - 1, z0 - 1, VIDRO)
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
	## Identidade (ADR-052): luz embutida em volta do campo e trepadeiras
	## pendendo das sacadas sobre a arquibancada.
	PadraoNormal.luz_no_piso(m, Vector2i(x0 + 4, z0 + 1), Vector2i(x0 + 4, z1 - 1), 3)
	PadraoNormal.luz_no_piso(m, Vector2i(x1 - 4, z0 + 1), Vector2i(x1 - 4, z1 - 1), 3)
	for z in range(z0 + 3, z1 - 1, 4):
		PadraoNormal.trepadeira(m, x0, z, 7, 2)
		PadraoNormal.trepadeira(m, x1, z, 7, 2)
	for canto: Vector2i in [
		Vector2i(x0 + 4, z0 + 1),
		Vector2i(x1 - 4, z0 + 1),
		Vector2i(x0 + 4, z1 - 1),
		Vector2i(x1 - 4, z1 - 1)
	]:
		m[Vector3i(canto.x, 1, canto.y)] = ESCURA
		m[Vector3i(canto.x, 2, canto.y)] = LANTERNA
	## Teto alto de vidro com caibros (de cima se vê o emblema do campo, como na
	## vista superior), moldura clara e telhado vermelho com friso aceso em volta.
	for x in range(x0 - 2, x1 + 3):
		for z in range(z0 - 2, z1 + 3):
			var fora := x < x0 - 1 or x > x1 + 1 or z < z0 - 1 or z > z1 + 1
			var borda := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			if fora:
				m[Vector3i(x, altura + 1, z)] = TELHA
				m[Vector3i(x, altura, z)] = FAIXA
			elif borda:
				m[Vector3i(x, altura + 1, z)] = CLARA
				m[Vector3i(x, altura + 2, z)] = TELHA
			elif posmod(x - cx, 7) == 3 or posmod(z - cz, 7) == 3:
				m[Vector3i(x, altura + 1, z)] = MADEIRA
			else:
				m[Vector3i(x, altura + 1, z)] = VIDRO


## Telhado: beiral de telha vermelha em três degraus a partir da parede, com o
## friso aceso por baixo (vistas lateral e traseira); por dentro, deque de
## madeira com claraboias de vidro e canteiros. Deixa o "vao" da arena livre.
static func _telhado(a: Dictionary, r: Rect2i, y: int, m: Dictionary) -> void:
	var vao := ret(a["vao"]) if a.has("vao") else Rect2i()
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			if vao.has_point(Vector2i(x, z)):
				continue
			var k := mini(mini(x - x0, x1 - x), mini(z - z0, z1 - z))
			var celula := Vector3i(x, y, z)
			match k:
				-1:
					m[Vector3i(x, y - 1, z)] = FAIXA
					m[celula] = TELHA
				0:
					m[celula] = CLARA
					m[Vector3i(x, y + 1, z)] = TELHA
				1:
					m[celula] = MADEIRA
					m[Vector3i(x, y + 1, z)] = TELHA
					m[Vector3i(x, y + 2, z)] = TELHA
				_:
					if not m.has(celula):
						m[celula] = ESCURA if x % 6 == 0 else MADEIRA
	for claraboia: Dictionary in a.get("claraboias", []):
		var c := ret(claraboia)
		caixa(m, c.position.x, c.end.x - 1, y, y, c.position.y, c.end.y - 1, VIDRO)
	## Canteiros no telhado (jardins elevados).
	for canteiro: Dictionary in a.get("canteiros", []):
		var c := ret(canteiro)
		caixa(m, c.position.x, c.end.x - 1, y + 1, y + 1, c.position.y, c.end.y - 1, FOLHAS)


## Torre acima do telhado: cantos e faixas claras, tijolo, janelas acesas, o
## emblema com aro aceso na face lateral de fora, sacada com guarda-corpo de
## vidro, cornija com friso aceso, telhado de telha em degraus, lanterna e
## bandeira no alto.
static func _torre(r: Rect2i, base: int, topo: int, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	var face_x := x0 if x0 == _predio.position.x else x1
	for y in range(base, topo + 1):
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				if x != x0 and x != x1 and z != z0 and z != z1:
					continue
				var canto := (x == x0 or x == x1) and (z == z0 or z == z1)
				var id := TIJOLO
				if canto or y == topo or y == base + 1:
					id = CLARA
				elif (absi(x - cx) <= 1 or absi(z - cz) <= 1) and y >= base + 3 and y <= topo - 2:
					id = JANELA if (x == cx or z == cz) else CLARA
				m[Vector3i(x, y, z)] = id
	_emblema_com_aro(m, cz, topo - 3, face_x, 2, true)
	## Sacada na base: piso claro, guarda-corpo de vidro do lado de dentro do
	## telhado e lanternas nos cantos.
	var dentro := _predio.grow(-2)
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var fora := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			if not fora or not dentro.has_point(Vector2i(x, z)):
				continue
			m[Vector3i(x, base, z)] = CLARA
			m[Vector3i(x, base + 1, z)] = VIDRO
	for canto: Vector2i in [
		Vector2i(x0 - 1, z0 - 1),
		Vector2i(x1 + 1, z0 - 1),
		Vector2i(x0 - 1, z1 + 1),
		Vector2i(x1 + 1, z1 + 1)
	]:
		if dentro.has_point(canto):
			m[Vector3i(canto.x, base + 1, canto.y)] = LANTERNA
	## Cornija com friso aceso por baixo e telhado de telha em degraus.
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var borda := x == x0 - 1 or x == x1 + 1 or z == z0 - 1 or z == z1 + 1
			m[Vector3i(x, topo + 1, z)] = CLARA if borda else TELHA
			if borda:
				m[Vector3i(x, topo, z)] = FAIXA
	caixa(m, x0, x1, topo + 2, topo + 2, z0, z1, TELHA)
	caixa(m, cx - 1, cx + 1, topo + 3, topo + 3, cz - 1, cz + 1, TELHA)
	m[Vector3i(cx, topo + 4, cz)] = LANTERNA
	_bandeira(m, cx, topo + 5, cz)


## Telhado em degraus de telha sobre um volume (x0..x1, za..zb) que termina em
## topo: beiral com friso aceso por baixo e lanterna no alto.
static func _telhado_do_volume(
	m: Dictionary, x0: int, x1: int, za: int, zb: int, topo: int
) -> void:
	for x in range(x0 - 1, x1 + 2):
		for z in range(za - 1, zb + 2):
			m[Vector3i(x, topo + 1, z)] = TELHA
			if x == x0 - 1 or x == x1 + 1 or z == za - 1 or z == zb + 1:
				m[Vector3i(x, topo, z)] = FAIXA
	caixa(m, x0 + 1, x1 - 1, topo + 2, topo + 2, za, zb, TELHA)
	caixa(m, x0 + 4, x1 - 4, topo + 3, topo + 3, za + 1, zb - 1, TELHA)
	m[Vector3i((x0 + x1) / 2, topo + 4, (za + zb) / 2)] = LANTERNA


## Frente de um volume central (fachada ou fundos) no plano z: pilastras claras
## nas pontas, base escura, tijolo e faixa clara no topo.
static func _frente_do_volume(m: Dictionary, x0: int, x1: int, z: int, topo: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(1, topo + 1):
			var id := TIJOLO
			if x <= x0 + 1 or x >= x1 - 1 or y == topo:
				id = CLARA
			elif y == 1:
				id = ESCURA
			m[Vector3i(x, y, z)] = id


## Fachada monumental (referência da fachada): volume central acima do
## telhado com o emblema grande e aro aceso, telhado de telha em degraus,
## porta com batentes escuros e pórtico de pilares escuros que descem até a
## praça (o prédio está "elevacao" acima dela), marquise de telha com friso e
## lanternas, estandartes e arandelas.
static func _fachada(a: Dictionary, r: Rect2i, m: Dictionary, elevacao: int) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z := r.position.y
	var topo := int(a.get("topo", 19))
	var cx := (x0 + x1) / 2
	var porta: Array = a["porta"]
	var p0 := int(porta[0])
	var p1 := int(porta[1])
	caixa(m, x0, x1, 10, topo, z + 1, z + 3, TIJOLO)
	_frente_do_volume(m, x0, x1, z, topo)
	## O beiral do telhado não passa na frente do emblema.
	limpar(m, x0, x1, 9, 10, z - 1, z - 1)
	_emblema_com_aro(m, cx, 12, z, 6)
	_telhado_do_volume(m, x0, x1, z, z + 3, topo)
	## Porta principal com batentes e verga escuros.
	limpar(m, p0, p1, 1, 4, z, z)
	for y in range(1, 6):
		m[Vector3i(p0 - 1, y, z)] = ESCURA
		m[Vector3i(p1 + 1, y, z)] = ESCURA
	for x in range(p0, p1 + 1):
		if m.get(Vector3i(x, 5, z), TIJOLO) == TIJOLO:
			m[Vector3i(x, 5, z)] = ESCURA
	## Pórtico sobre a escadaria.
	for coluna: Vector2i in [
		Vector2i(p0 - 3, z - 1),
		Vector2i(p1 + 3, z - 1),
		Vector2i(p0 - 3, z - 3),
		Vector2i(p1 + 3, z - 3)
	]:
		for y in range(1 - elevacao, 7):
			m[Vector3i(coluna.x, y, coluna.y)] = ESCURA
		m[Vector3i(coluna.x, 3, coluna.y)] = LANTERNA
	for x in range(p0 - 4, p1 + 5):
		for zz in range(z - 3, z):
			m[Vector3i(x, 7, zz)] = TELHA
		m[Vector3i(x, 6, z - 3)] = FAIXA
	m[Vector3i(cx - 2, 6, z - 2)] = LANTERNA
	m[Vector3i(cx + 2, 6, z - 2)] = LANTERNA
	## Estandartes e arandelas na frente do prédio, fora do bloco central.
	for e: int in a.get("estandartes", []):
		_estandarte(m, e, 8, z - 1)
	for s: int in a.get("arandelas", []):
		m[Vector3i(s, 5, z - 1)] = LANTERNA


## Fundos (referência traseira): volume central mais alto com o emblema e aro
## aceso, sacada com guarda-corpo de vidro e floreiras sob o emblema, friso
## aceso, telhado de telha em degraus, estandartes e arandelas.
static func _fachada_traseira(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z := r.position.y
	var topo := int(a.get("topo", 19))
	var cx := (x0 + x1) / 2
	caixa(m, x0, x1, 10, topo, z - 3, z - 1, TIJOLO)
	_frente_do_volume(m, x0, x1, z, topo)
	for x in range(x0 + 2, x1 - 1):
		for y in range(2, 5):
			m[Vector3i(x, y, z)] = CLARA if x % 4 == 0 else VIDRO
	limpar(m, x0, x1, 9, 10, z + 1, z + 1)
	_emblema_com_aro(m, cx, 13, z, 5)
	_telhado_do_volume(m, x0, x1, z - 3, z, topo)
	for x in range(x0, x1 + 1):
		m[Vector3i(x, 5, z + 1)] = CLARA
		m[Vector3i(x, 4, z + 1)] = FAIXA
		m[Vector3i(x, 6, z + 1)] = FOLHAS if (x <= x0 + 1 or x >= x1 - 1) else VIDRO
	for e: int in a.get("estandartes", []):
		_estandarte(m, e, 8, z + 1, false, 1)
	for s: int in [x0 - 1, x1 + 1]:
		m[Vector3i(s, 5, z + 1)] = LANTERNA
