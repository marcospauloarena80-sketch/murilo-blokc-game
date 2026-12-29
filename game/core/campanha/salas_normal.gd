class_name SalasNormal
extends RefCounted
## Salas do Ginásio Normal monumental (ADR-053), a partir das cinco referências
## (hall até a recepção ao fundo, loja, Centro Pokémon, sala de desafios e
## vestiário) e no vocabulário do PadraoNormal (ADR-052). Cada sala é um volume
## (retângulo com as paredes) com pé-direito livre "altura": a casca põe piso,
## paredes com janelas só nas faces de fora, pilastras, forro de vigas,
## claraboias e telhado com beiral onde não encosta em sala mais alta; o
## mobiliário vem depois. Coordenadas como em GinasioMonumental: x e z
## relativos à planta, y 0 = piso do prédio, forro em altura + 1.

## Volumes com casca, um por sala (GinasioMonumental.gerar faz as cascas antes).
const SALAS: Array[String] = [
	"hall",
	"recepcao",
	"loja",
	"centro_pokemon",
	"corredor",
	"percurso",
	"vestiario",
	"portal",
	"arena_monumental",
]

# --- casca ------------------------------------------------------------------------


static func casca(a: Dictionary, m: Dictionary, volumes: Array) -> void:
	var r := GinasioMonumental.ret(a)
	var y_forro := int(a["altura"]) + 1
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	GinasioMonumental.caixa(m, x0, x1, 0, 0, z0, z1, GinasioMonumental.CLARA)
	for x in range(x0, x1 + 1):
		var canto := x == x0 or x == x1
		_parede(m, Vector2i(x, z0), x - x0, canto, Vector2i(0, -1), y_forro, volumes, a)
		_parede(m, Vector2i(x, z1), x - x0, canto, Vector2i(0, 1), y_forro, volumes, a)
	for z in range(z0 + 1, z1):
		_parede(m, Vector2i(x0, z), z - z0, false, Vector2i(-1, 0), y_forro, volumes, a)
		_parede(m, Vector2i(x1, z), z - z0, false, Vector2i(1, 0), y_forro, volumes, a)
	var claraboias: Array[Rect2i] = []
	for c: Dictionary in a.get("claraboias", []):
		claraboias.append(GinasioMonumental.ret(c))
	## Forro (deque de madeira com nós escuros e claraboias de vidro), borda de
	## telha vermelha em dois degraus e beiral com friso aceso por baixo só onde
	## do lado de fora não há outra sala.
	## ADR-054: onde do lado de fora não há sala mais alta, a borda sobe em três
	## degraus de telha com meio degrau (ArquiteturaNormal.borda_do_telhado).
	for x in range(x0 - 1, x1 + 2):
		for z in range(z0 - 1, z1 + 2):
			var k := mini(mini(x - x0, x1 - x), mini(z - z0, z1 - z))
			if k == -1:
				if _cobertura(Vector2i(x, z), volumes, a) < 0:
					m[Vector3i(x, y_forro - 1, z)] = GinasioMonumental.FAIXA
					m[Vector3i(x, y_forro, z)] = GinasioMonumental.TELHA
				continue
			if k == 1:
				m[Vector3i(x, y_forro, z)] = GinasioMonumental.MADEIRA
			elif k >= 2:
				var id := GinasioMonumental.MADEIRA
				if x % 6 == 0 or z % 6 == 0:
					id = GinasioMonumental.ESCURA
				for c: Rect2i in claraboias:
					if c.has_point(Vector2i(x, z)):
						id = GinasioMonumental.VIDRO
				m[Vector3i(x, y_forro, z)] = id
			if k > 2:
				continue
			var fora := ArquiteturaNormal.fora_do_ret(Vector2i(x, z), r)
			if _cobertura(Vector2i(x, z) + fora * (k + 1), volumes, a) < y_forro:
				ArquiteturaNormal.borda_do_telhado(m, x, z, k, y_forro, fora)
			elif k < 2:
				m[Vector3i(x, y_forro + 1, z)] = GinasioMonumental.TELHA
				if k == 1:
					m[Vector3i(x, y_forro + 2, z)] = GinasioMonumental.TELHA
	PadraoNormal.teto_de_vigas(m, r.grow(-1), y_forro)


## Trecho de parede da casca. Acima do forro da sala vizinha (ou desde o chão,
## sem vizinha) a face é de fora: vidro embaixo, janelas acesas entre faixas
## claras a cada 5 e cornija clara; por dentro, tijolo. Base escura e
## pilastras claras a cada 4 e nos cantos.
static func _parede(
	m: Dictionary,
	p: Vector2i,
	t: int,
	canto: bool,
	normal: Vector2i,
	y_forro: int,
	volumes: Array,
	a: Dictionary
) -> void:
	var vizinha := _cobertura(p + normal, volumes, a)
	for y in range(0, y_forro + 1):
		var id := GinasioMonumental.TIJOLO
		if y <= 1:
			id = GinasioMonumental.ESCURA
		elif canto or t % 4 == 0 or y == y_forro:
			id = GinasioMonumental.CLARA
		elif y > vizinha:
			if y % 5 == 0:
				id = GinasioMonumental.CLARA
			elif y <= 4:
				id = GinasioMonumental.VIDRO
			elif y < y_forro - 1:
				id = GinasioMonumental.JANELA
		m[Vector3i(p.x, y, p.y)] = id


## Forro mais alto das outras salas que cobrem a coluna (-1 = céu aberto).
static func _cobertura(p: Vector2i, volumes: Array, a: Dictionary) -> int:
	var topo := -1
	for v: Dictionary in volumes:
		if is_same(v, a):
			continue
		if GinasioMonumental.ret(v).has_point(p):
			topo = maxi(topo, int(v["altura"]) + 1)
	return topo


## Passagem entre salas (porta, arco ou vão de portão): abre a parede de y 1
## até "altura" e põe verga e batentes escuros; "arco" tem batentes de pedra
## clara com capitel vermelho e verga de friso aceso.
static func passagem(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var h := int(a.get("altura", 4))
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	GinasioMonumental.limpar(m, x0, x1, 1, h, z0, z1)
	var arco := String(a.get("estilo", "")) == "arco"
	var moldura := GinasioMonumental.CLARA if arco else GinasioMonumental.ESCURA
	var em_x := r.size.y == 1
	var antes := Vector2i(x0 - 1, z0) if em_x else Vector2i(x0, z0 - 1)
	var depois := Vector2i(x1 + 1, z1) if em_x else Vector2i(x1, z1 + 1)
	for batente: Vector2i in [antes, depois]:
		for y in range(1, h + 2):
			m[Vector3i(batente.x, y, batente.y)] = moldura
	if not arco:
		GinasioMonumental.caixa(m, x0, x1, h + 1, h + 1, z0, z1, moldura)
		return
	GinasioMonumental.caixa(m, x0, x1, h + 1, h + 1, z0, z1, GinasioMonumental.FAIXA)
	GinasioMonumental.caixa(m, x0, x1, h + 2, h + 2, z0, z1, GinasioMonumental.CLARA)
	for batente: Vector2i in [antes, depois]:
		m[Vector3i(batente.x, h + 1, batente.y)] = GinasioMonumental.VERMELHO
		m[Vector3i(batente.x, h + 2, batente.y)] = GinasioMonumental.CLARA


# --- peças ----------------------------------------------------------------------


## Faixa do tapete do hall a dx do eixo: listra branca no meio, vermelho, borda
## branca e filete escuro (referência do hall). -1 = fora do tapete.
static func _tapete(dx: int) -> int:
	match dx:
		0, 4:
			return GinasioMonumental.BRANCO
		1, 2, 3:
			return GinasioMonumental.VERMELHO
		5:
			return GinasioMonumental.PRETO
	return -1


## Coluna monumental 3x3 (referência do hall): base escura de 2, fuste de
## pedra clara, friso aceso e capitel vermelho; medalhão aceso a meia altura na
## face voltada para "frente" (o caminho principal).
static func coluna_grande(m: Dictionary, cx: int, cz: int, y_topo: int, frente: Vector2i) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for y in range(1, y_topo + 1):
				var id := GinasioMonumental.CLARA
				if y <= 2:
					id = GinasioMonumental.ESCURA
				elif y == y_topo - 1:
					id = GinasioMonumental.FAIXA
				elif y == y_topo:
					id = GinasioMonumental.VERMELHO
				m[Vector3i(cx + dx, y, cz + dz)] = id
	m[Vector3i(cx + frente.x, 5, cz + frente.y)] = GinasioMonumental.MEDALHAO


## Sofá (referências do hall e do Centro): "lugares" assentos vermelhos de (x,
## z) ao longo de x (ou de z), braços brancos e encosto branco e vermelho do
## lado "costas".
static func sofa(
	m: Dictionary, x: int, z: int, lugares: int, ao_longo_de_z: bool, costas: Vector2i
) -> void:
	var passo := Vector2i(0, 1) if ao_longo_de_z else Vector2i(1, 0)
	for k in range(-1, lugares + 1):
		var p := Vector2i(x, z) + passo * k
		var braco := k < 0 or k == lugares
		m[Vector3i(p.x, 1, p.y)] = GinasioMonumental.BRANCO if braco else GinasioMonumental.VERMELHO
		var q := p + costas
		m[Vector3i(q.x, 1, q.y)] = GinasioMonumental.BRANCO
		m[Vector3i(q.x, 2, q.y)] = GinasioMonumental.BRANCO if braco else GinasioMonumental.VERMELHO


## Pedestal de pedra escura com a luz em cima (referências do hall e do Centro).
static func pedestal(
	m: Dictionary, x: int, z: int, luz: int = GinasioMonumental.LANTERNA, altura: int = 2
) -> void:
	for y in range(1, altura + 1):
		m[Vector3i(x, y, z)] = GinasioMonumental.ESCURA
	m[Vector3i(x, altura + 1, z)] = luz


## Arbusto em caixote de madeira 2x2 (referências do hall, da loja e do Centro).
static func arbusto(m: Dictionary, x: int, z: int) -> void:
	for dx in range(2):
		for dz in range(2):
			m[Vector3i(x + dx, 1, z + dz)] = GinasioMonumental.MADEIRA
			m[Vector3i(x + dx, 2, z + dz)] = GinasioMonumental.FOLHAS
	m[Vector3i(x, 3, z)] = GinasioMonumental.FOLHAS
	m[Vector3i(x + 1, 3, z + 1)] = GinasioMonumental.FOLHAS


## Lustre monumental (referência do hall): corrente longa do forro e uma
## cascata de lanternas (cruz, anel e ponta) com "luz" no miolo.
static func lustre_grande(
	m: Dictionary, x: int, z: int, y_forro: int, comprimento: int, luz: int
) -> void:
	for k in range(1, comprimento + 1):
		m[Vector3i(x, y_forro - k, z)] = GinasioMonumental.CORRENTE
	var y := y_forro - comprimento - 1
	m[Vector3i(x, y, z)] = GinasioMonumental.LANTERNA
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		m[Vector3i(x + d.x, y, z + d.y)] = GinasioMonumental.LANTERNA
	m[Vector3i(x, y - 1, z)] = luz
	for d: Vector2i in [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
		m[Vector3i(x + d.x, y - 1, z + d.y)] = GinasioMonumental.LANTERNA
	m[Vector3i(x, y - 2, z)] = GinasioMonumental.LANTERNA


## Sacada decorativa ao longo de uma parede (referências do hall, do Centro e
## da sala de desafios): piso de tábua em y, guarda-corpo de vidro na borda do
## lado "dentro", testeira de madeira por baixo, floreiras e trepadeiras.
static func sacada(m: Dictionary, r: Rect2i, y: int, dentro: Vector2i) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			m[Vector3i(x, y, z)] = GinasioMonumental.TABUA
			var borda := (
				(dentro.x > 0 and x == r.end.x - 1)
				or (dentro.x < 0 and x == r.position.x)
				or (dentro.y > 0 and z == r.end.y - 1)
				or (dentro.y < 0 and z == r.position.y)
			)
			if borda:
				m[Vector3i(x, y + 1, z)] = GinasioMonumental.VIDRO
				m[Vector3i(x, y - 1, z)] = GinasioMonumental.MADEIRA
				if (x + z) % 6 == 0:
					PadraoNormal.trepadeira(m, x, z, y - 1, 3)
			elif (x + z) % 6 == 3:
				m[Vector3i(x, y + 1, z)] = GinasioMonumental.FOLHAS


## Vitrine de vidro (referência da loja) de "comprimento" ao longo de x (ou de
## z) e 3 de largura: base escura, peças em exposição na fileira do meio, vidro
## em volta e por cima e friso aceso no piso ao redor.
static func vitrine(
	m: Dictionary, x: int, z: int, comprimento: int, ao_longo_de_z: bool, pecas: Array
) -> void:
	var passo := Vector2i(0, 1) if ao_longo_de_z else Vector2i(1, 0)
	var lado := Vector2i(1, 0) if ao_longo_de_z else Vector2i(0, 1)
	for i in range(-1, comprimento + 1):
		for j in range(-1, 4):
			var p := Vector2i(x, z) + passo * i + lado * j
			if i < 0 or i == comprimento or j < 0 or j == 3:
				m[Vector3i(p.x, 0, p.y)] = GinasioMonumental.FAIXA
				continue
			m[Vector3i(p.x, 1, p.y)] = GinasioMonumental.ESCURA
			var peca := GinasioMonumental.VIDRO
			if j == 1 and i > 0 and i < comprimento - 1:
				peca = int(pecas[(i - 1) % pecas.size()])
			m[Vector3i(p.x, 2, p.y)] = peca
			m[Vector3i(p.x, 3, p.y)] = GinasioMonumental.VIDRO


## Estante de 3 de altura de "de" até "ate" (em linha reta): trechos de 3
## alternando os "tipos" (poções, Poké Bolas, cabide) e tampo de madeira com
## spots acesos alternados.
static func estante(m: Dictionary, de: Vector2i, ate: Vector2i, tipos: Array) -> void:
	var d := (ate - de).sign()
	var n := maxi(absi(ate.x - de.x), absi(ate.y - de.y))
	for k in range(n + 1):
		var p := de + d * k
		var id := int(tipos[(k / 3) % tipos.size()])
		for y in range(1, 4):
			m[Vector3i(p.x, y, p.y)] = id
		m[Vector3i(p.x, 4, p.y)] = (
			GinasioMonumental.FAIXA if k % 2 == 0 else GinasioMonumental.MADEIRA
		)


## Trepadeiras pendendo do forro junto às paredes, a cada "passo" blocos.
static func _trepadeiras(m: Dictionary, d: Rect2i, y_forro: int, passo: int) -> void:
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	for x in range(x0 + 2, x1 - 1, passo):
		PadraoNormal.trepadeira(m, x, z0, y_forro, 3)
		PadraoNormal.trepadeira(m, x + passo / 2, z1, y_forro, 3)
	for z in range(z0 + 2, z1 - 1, passo):
		PadraoNormal.trepadeira(m, x0, z, y_forro, 3)
		PadraoNormal.trepadeira(m, x1, z + passo / 2, y_forro, 3)


# --- hall ------------------------------------------------------------------------


## Hall de entrada (referência "hall até a recepção ao fundo"): tapete vermelho
## com listra branca da porta ao arco da recepção, faixas escuras no piso,
## colunas monumentais com medalhão e estandarte, sacadas de madeira com
## trepadeiras e estandartes grandes nas laterais, sofás, pedestais com
## lanterna, arbustos, lustres em cascata no eixo e a fachada.
static func hall(a: Dictionary, r: Rect2i, m: Dictionary, elevacao: int) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cx := (x0 + x1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var id := _tapete(absi(x - cx))
			if id < 0:
				id = GinasioMonumental.ESCURA if (z - z0) % 8 == 7 else GinasioMonumental.CLARA
			m[Vector3i(x, 0, z)] = id
	PadraoNormal.luz_no_piso(m, Vector2i(cx - 6, z0), Vector2i(cx - 6, z1), 4)
	PadraoNormal.luz_no_piso(m, Vector2i(cx + 6, z0), Vector2i(cx + 6, z1), 4)
	var colunas: Dictionary = a["colunas"]
	for px: int in colunas["x"]:
		var lado := signi(cx - px)
		for pz: int in colunas["z"]:
			coluna_grande(m, px, pz, y_forro - 2, Vector2i(lado, 0))
			## Estandarte na frente da coluna, acima da cabeça.
			GinasioMonumental.estandarte(m, pz - 1, 13, px + lado * 2, true)
			## Entre as colunas: sofá de frente para o tapete, pedestal com
			## lanterna junto do tapete e arbusto ao lado da coluna.
			if pz + 8 <= z1:
				sofa(m, px + lado * 7, pz + 3, 3, true, Vector2i(-lado, 0))
			pedestal(m, cx - lado * 8, pz)
			arbusto(m, px + lado * 3 - (1 if lado < 0 else 0), pz - 1)
	for lado: int in [-1, 1]:
		var xs := x0 if lado < 0 else x1 - 1
		sacada(m, Rect2i(xs, z0 + 1, 2, z1 - z0 - 1), 9, Vector2i(-lado, 0))
	for bz: int in a.get("estandartes_laterais", []):
		for plano: int in [r.position.x, r.end.x - 1]:
			GinasioMonumental.estandarte(
				m, bz - 3, y_forro - 2, plano, true, 0, GinasioMonumental.ESTANDARTE_GRANDE
			)
	for lz: int in a.get("lustres", []):
		lustre_grande(m, cx, lz, y_forro, 5, GinasioMonumental.TOCHA)
	for pz: int in colunas["z"]:
		PadraoNormal.pendente(m, cx, pz, y_forro, 4, true)
		PadraoNormal.pendente(m, cx - 13, pz + 4, y_forro, 7)
		PadraoNormal.pendente(m, cx + 13, pz + 4, y_forro, 7)
	_trepadeiras(m, d, y_forro, 6)
	## Pokébola suspensa no eixo, entre os dois lustres (ADR-054).
	var lz: Array = a.get("lustres", [z0, z1])
	var zp := (int(lz[0]) + int(lz[-1])) / 2
	ArquiteturaNormal.pokebola_suspensa(m, Vector3i(cx, 13, zp), 4, y_forro)
	_fachada(a, r, m, elevacao, y_forro)


## Fachada do hall (frente do prédio, no plano da parede): emblema grande com
## aro aceso, porta com batentes escuros, pórtico de pilares escuros que
## descem até a praça com marquise de telha e friso, estandartes monumentais e
## arandelas.
static func _fachada(a: Dictionary, r: Rect2i, m: Dictionary, elevacao: int, y_forro: int) -> void:
	var z := r.position.y
	var cx := (r.position.x + r.end.x - 1) / 2
	var porta: Array = a["porta"]
	var p0 := int(porta[0])
	var p1 := int(porta[1])
	var h := int(a.get("altura_porta", 6))
	ArquiteturaNormal.corpo_central(m, r, y_forro, h)
	GinasioMonumental.limpar(m, p0, p1, 1, h, z, z)
	for y in range(1, h + 2):
		m[Vector3i(p0 - 1, y, z)] = GinasioMonumental.ESCURA
		m[Vector3i(p1 + 1, y, z)] = GinasioMonumental.ESCURA
	GinasioMonumental.caixa(m, p0, p1, h + 1, h + 1, z, z, GinasioMonumental.ESCURA)
	for coluna: Vector2i in [
		Vector2i(p0 - 3, z - 1),
		Vector2i(p1 + 3, z - 1),
		Vector2i(p0 - 3, z - 3),
		Vector2i(p1 + 3, z - 3)
	]:
		for y in range(1 - elevacao, h + 3):
			m[Vector3i(coluna.x, y, coluna.y)] = GinasioMonumental.ESCURA
		m[Vector3i(coluna.x, 3, coluna.y)] = GinasioMonumental.LANTERNA
	for x in range(p0 - 4, p1 + 5):
		for zz in range(z - 3, z):
			m[Vector3i(x, h + 3, zz)] = GinasioMonumental.TELHA
		m[Vector3i(x, h + 2, z - 3)] = GinasioMonumental.FAIXA
	m[Vector3i(cx - 3, h + 2, z - 2)] = GinasioMonumental.LANTERNA
	m[Vector3i(cx + 3, h + 2, z - 2)] = GinasioMonumental.LANTERNA
	for e: int in a.get("estandartes", []):
		GinasioMonumental.estandarte(
			m, e, y_forro - 2, z, false, 0, GinasioMonumental.ESTANDARTE_GRANDE
		)
	for s: int in a.get("arandelas", []):
		m[Vector3i(s, 5, z - 1)] = GinasioMonumental.LANTERNA


# --- recepção ---------------------------------------------------------------------


## Recepção (o fundo do hall): piso claro com borda vermelha, tapete do arco ao
## balcão, emblema grande no piso, balcão curvo vermelho e branco da Lia com
## friso aceso, tela e emblema com aro na parede do fundo, estandartes,
## colunas monumentais, sofás, arbustos e lustres.
static func recepcao(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cx := (x0 + x1) / 2
	var zb := int(a["balcao"])
	var ez := (z0 + zb) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var k := mini(mini(x - x0, x1 - x), mini(z - z0, z1 - z))
			var id := GinasioMonumental.CLARA
			if k == 1:
				id = GinasioMonumental.VERMELHO
			elif absi(x - cx) <= 3 and z < zb - 1:
				id = GinasioMonumental.BRANCO if absi(x - cx) == 3 else GinasioMonumental.VERMELHO
			m[Vector3i(x, 0, z)] = id
	GinasioMonumental.emblema_deitado(m, cx, ez, 0, 6)
	## Núcleo Pokébola em volta da Lia (ADR-054); a frente tem 1 bloco (mais
	## alto esconderia a Lia da mira).
	InterioresNormal.nucleo_pokebola(m, Vector2i(cx, zb + 3), 3.5)
	PadraoNormal.luz_no_piso(m, Vector2i(cx - 7, zb - 1), Vector2i(cx + 7, zb - 1), 2)
	## Parede do fundo: tela, emblema com aro e estandartes.
	GinasioMonumental.caixa(m, cx - 2, cx + 2, 3, 4, z1, z1, GinasioMonumental.TELA)
	GinasioMonumental.emblema_com_aro(m, cx, 10, z1, 4)
	GinasioMonumental.estandarte(m, cx - 10, 13, z1)
	GinasioMonumental.estandarte(m, cx + 8, 13, z1)
	for px: int in [x0 + 6, x1 - 6]:
		for pz: int in [z0 + 5, zb - 6]:
			coluna_grande(m, px, pz, y_forro - 2, Vector2i(signi(cx - px), 0))
	for lado: int in [-1, 1]:
		var xs := x0 + 1 if lado < 0 else x1 - 1
		for sz: int in [z0 + 4, zb - 2]:
			sofa(m, xs, sz, 3, true, Vector2i(lado, 0))
		## Longe das placas LOJA e CENTRO POKÉMON, acima das portas laterais.
		for ez2: int in [z0 + 5, zb - 3]:
			GinasioMonumental.estandarte(m, ez2 - 1, 14, x0 if lado < 0 else x1, true)
	arbusto(m, x1 - 2, z0 + 1)
	arbusto(m, cx - 13, zb + 2)
	arbusto(m, cx + 12, zb + 2)
	lustre_grande(m, cx, ez, y_forro, 5, GinasioMonumental.TOCHA)
	for px: int in [x0 + 11, x1 - 11]:
		for pz: int in [z0 + 6, zb - 5]:
			PadraoNormal.pendente(m, px, pz, y_forro, 4, true)
	for px: int in [cx - 5, cx + 5]:
		PadraoNormal.pendente(m, px, zb + 1, y_forro, 6)
	_trepadeiras(m, d, y_forro, 6)


# --- loja e Centro Pokémon ------------------------------------------------------


## Loja do Ginásio (referência da loja; a entrada fica no leste): balcão curvo
## vermelho e branco do Bento com toldo listrado, placa "LOJA DO GINÁSIO" com
## dois emblemas na parede do fundo, estantes de poções, Poké Bolas e roupas,
## vitrines de vidro com bolas e cristais, dois tapetes vermelhos e o emblema
## no piso, estandartes, arbustos, trepadeiras e lustres.
static func loja(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cz := (z0 + z1) / 2
	var xb := int(a["balcao"])
	var ex := (xb + 3 + x1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var id := GinasioMonumental.CLARA
			if x > xb and (x + z) % 2 == 0:
				id = GinasioMonumental.BRANCO
			var dz := absi(z - cz)
			if x > xb + 2 and (dz == 6 or dz == 7):
				id = GinasioMonumental.VERMELHO
			m[Vector3i(x, 0, z)] = id
	for lado: int in [-1, 1]:
		PadraoNormal.luz_no_piso(m, Vector2i(xb + 3, cz + lado * 8), Vector2i(x1, cz + lado * 8), 2)
	GinasioMonumental.emblema_deitado(m, ex, cz, 0, 5)
	## Balcão-vitrine de 1 bloco (ADR-054) e toldo listrado com bandô na frente.
	InterioresNormal.balcao_vitrine(m, xb, cz, 1)
	for z in range(cz - 7, cz + 8):
		var listra := GinasioMonumental.VERMELHO if z % 2 == 0 else GinasioMonumental.BRANCO
		for x in range(xb - 2, xb + 3):
			m[Vector3i(x, 5, z)] = listra
		m[Vector3i(xb + 2, 4, z)] = listra
	## Parede do fundo: estantes atrás do Bento, emblemas dos dois lados da
	## placa (a placa é a sinalização do JSON) e estandartes.
	estante(
		m,
		Vector2i(x0, z0 + 1),
		Vector2i(x0, z1 - 1),
		[GinasioMonumental.PRATELEIRA_BOLAS, GinasioMonumental.PRATELEIRA]
	)
	for lado: int in [-1, 1]:
		GinasioMonumental.emblema_em_pe(m, cz + lado * 6, 8, r.position.x, 2, true)
		GinasioMonumental.estandarte(m, cz + lado * 11 - 1, 13, x0, true)
	## Estantes nas paredes laterais e vitrines.
	var tipos := [
		GinasioMonumental.PRATELEIRA, GinasioMonumental.PRATELEIRA_BOLAS, GinasioMonumental.CABIDE
	]
	for zz: int in [z0, z1]:
		estante(m, Vector2i(xb + 3, zz), Vector2i(x1 - 3, zz), tipos)
	for vx: int in [xb + 6, xb + 19]:
		vitrine(m, vx, cz - 12, 5, false, [GinasioMonumental.MEDALHAO])
		vitrine(
			m,
			vx,
			cz + 10,
			5,
			false,
			[GinasioMonumental.CRISTAL, GinasioMonumental.AMBAR, GinasioMonumental.GELO]
		)
	arbusto(m, x1 - 1, z0 + 2)
	arbusto(m, x1 - 1, z1 - 3)
	lustre_grande(m, ex, cz, y_forro, 3, GinasioMonumental.TOCHA)
	for px: int in [xb + 6, xb + 22]:
		for pz: int in [cz - 8, cz + 8]:
			PadraoNormal.pendente(m, px, pz, y_forro, 3, true)
	_trepadeiras(m, d, y_forro, 5)


## Centro Pokémon (referência do Centro; a entrada fica no oeste): balcão
## curvo vermelho e branco da Dora com marquise e a cruz, máquina de cura à
## esquerda e máquinas de venda à direita, tela e emblema com aro na parede,
## sacadas de vidro com trepadeiras, sofás, pedestais, arbustos, emblema e
## tapetes vermelhos no piso.
static func centro_pokemon(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cz := (z0 + z1) / 2
	var xb := int(a["balcao"])
	var ex := (x0 + xb - 3) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var k := mini(mini(x - x0, x1 - x), mini(z - z0, z1 - z))
			var id := GinasioMonumental.BRANCO
			if k == 1:
				id = GinasioMonumental.VERMELHO
			elif (x - x0) % 4 == 0 or (z - z0) % 4 == 0:
				id = GinasioMonumental.CLARA
			var dz := absi(z - cz)
			if x < xb - 2 and (dz == 6 or dz == 7):
				id = GinasioMonumental.VERMELHO
			m[Vector3i(x, 0, z)] = id
	GinasioMonumental.emblema_deitado(m, ex, cz, 0, 5)
	## Balcão curvo de 1 bloco (a Dora fica visível por cima), telas e bolas.
	for z in range(cz - 5, cz + 6):
		var id := GinasioMonumental.BRANCO if absi(z - cz) <= 2 else GinasioMonumental.VERMELHO
		m[Vector3i(xb, 1, z)] = id
	for k in range(1, 3):
		m[Vector3i(xb - k, 1, cz - 5 - k)] = GinasioMonumental.VERMELHO
		m[Vector3i(xb - k, 1, cz + 5 + k)] = GinasioMonumental.VERMELHO
	PadraoNormal.luz_no_piso(m, Vector2i(xb - 1, cz - 4), Vector2i(xb - 1, cz + 4), 2)
	for lado: int in [-1, 1]:
		m[Vector3i(xb, 2, cz + lado * 4)] = GinasioMonumental.TELA
		m[Vector3i(xb, 2, cz + lado * 3)] = GinasioMonumental.MEDALHAO
	## Marquise vermelha com friso aceso e a cruz em cima.
	for x in range(xb - 1, x1 + 1):
		for z in range(cz - 6, cz + 7):
			var id := GinasioMonumental.BRANCO if absi(z - cz) <= 1 else GinasioMonumental.VERMELHO
			m[Vector3i(x, 6, z)] = id
	for z in range(cz - 6, cz + 7):
		m[Vector3i(xb - 1, 5, z)] = GinasioMonumental.FAIXA
	m[Vector3i(xb - 1, 7, cz)] = GinasioMonumental.CRUZ
	m[Vector3i(xb - 1, 7, cz - 1)] = GinasioMonumental.BRANCO
	m[Vector3i(xb - 1, 7, cz + 1)] = GinasioMonumental.BRANCO
	m[Vector3i(xb - 1, 8, cz)] = GinasioMonumental.BRANCO
	## Parede do fundo: tela atrás da Dora, emblema com aro e estandartes.
	GinasioMonumental.caixa(m, x1, x1, 3, 4, cz - 2, cz + 2, GinasioMonumental.TELA)
	GinasioMonumental.emblema_com_aro(m, cz, 9, x1, 3, true)
	for lado: int in [-1, 1]:
		GinasioMonumental.estandarte(m, cz + lado * 10 - 1, 12, x1, true)
	## Máquina de cura à esquerda de quem entra; máquinas de venda à direita.
	GinasioMonumental.caixa(m, x1 - 1, x1, 1, 2, cz - 11, cz - 10, GinasioMonumental.MAQUINA_CURA)
	PadraoNormal.luz_no_piso(m, Vector2i(x1 - 2, cz - 11), Vector2i(x1 - 2, cz - 10), 1)
	for vz: int in [cz + 9, cz + 11]:
		GinasioMonumental.caixa(m, x1, x1, 1, 2, vz, vz, GinasioMonumental.MAQUINA_VENDA)
	InterioresNormal.estacao_de_cura(m, x1, cz, xb - 5)
	## Sacadas de vidro nas laterais, sofás embaixo, pedestais e arbustos.
	var largura := xb - 5 - (x0 + 2)
	sacada(m, Rect2i(x0 + 2, z0, largura, 2), 7, Vector2i(0, 1))
	sacada(m, Rect2i(x0 + 2, z1 - 1, largura, 2), 7, Vector2i(0, -1))
	for sx: int in [x0 + 4, x0 + 15]:
		sofa(m, sx, cz - 9, 4, false, Vector2i(0, -1))
		sofa(m, sx, cz + 9, 4, false, Vector2i(0, 1))
	for lado: int in [-1, 1]:
		pedestal(m, x0 + 2, cz + lado * 4)
		pedestal(m, xb - 4, cz + lado * 9)
	arbusto(m, xb - 3, cz - 12)
	arbusto(m, xb - 3, cz + 11)
	lustre_grande(m, ex, cz, y_forro, 3, GinasioMonumental.TOCHA)
	for px: int in [x0 + 6, xb - 8]:
		for pz: int in [cz - 5, cz + 5]:
			PadraoNormal.pendente(m, px, pz, y_forro, 3, true)
	_trepadeiras(m, d, y_forro, 5)


# --- corredor -----------------------------------------------------------------------


## Corredor principal atrás da recepção (vocabulário da galeria, ADR-052):
## passadeira vermelha de borda preta com luz embutida, jardim no trecho do
## Theo ("jardim": [x0, x1]), bancos, estandartes acima da cabeça, lustres e
## trepadeiras.
static func corredor(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cz := (z0 + z1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var dz := absi(z - cz)
			var id := GinasioMonumental.CLARA
			if dz <= 1:
				id = GinasioMonumental.VERMELHO
			elif dz == 2:
				id = GinasioMonumental.PRETO
			m[Vector3i(x, 0, z)] = id
	PadraoNormal.luz_no_piso(m, Vector2i(x0, cz - 2), Vector2i(x1, cz - 2), 4)
	PadraoNormal.luz_no_piso(m, Vector2i(x0, cz + 2), Vector2i(x1, cz + 2), 4)
	var jardim: Array = a.get("jardim", [x0, x0 - 1])
	for x in range(int(jardim[0]), int(jardim[1]) + 1):
		for z: int in [z0, z1]:
			m[Vector3i(x, 0, z)] = GinasioMonumental.GRAMA
			m[Vector3i(x, 1, z)] = (
				GinasioMonumental.FLORES if x % 2 == 0 else GinasioMonumental.FOLHAS
			)
	for jx: int in [int(jardim[0]) + 2, int(jardim[1]) - 2]:
		GinasioMonumental.arvore_pequena(m, jx, z0 + 1)
		GinasioMonumental.arvore_pequena(m, jx, z1 - 1)
	for x in range(int(jardim[1]) + 8, x1 - 16, 24):
		PadraoNormal.banco(m, x, z0, 3)
		PadraoNormal.banco(m, x + 12, z1, 3)
	for x in range(int(jardim[1]) + 4, x1 - 4, 24):
		GinasioMonumental.estandarte(m, x, y_forro - 2, z0)
		GinasioMonumental.estandarte(m, x + 12, y_forro - 2, z1)
	for x in range(x0 + 4, x1, 8):
		PadraoNormal.pendente(m, x, cz, y_forro, 2)
	lustre_grande(m, int(a.get("lustre", (x0 + x1) / 2)), cz, y_forro, 2, GinasioMonumental.TOCHA)
	_trepadeiras(m, d, y_forro, 10)


# --- percurso de desafios ---------------------------------------------------------


## Percurso de desafios (referência da sala de desafios): piso de vidro com
## água e luz por baixo, divisória de vidro do chão ao forro entre as duas
## etapas, largadas com setas, pilares de pedra com friso aceso e topo
## vermelho e branco, plataformas suspensas por correntes, ilhas de chegada
## dos treinadores com guarda-corpo, piscinas fundas sob os trechos altos (a
## queda não machuca) com degrau raso de saída, sacadas de vidro com
## trepadeiras no alto das paredes, estandartes e emblemas, lustres.
static func percurso(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			m[Vector3i(x, 0, z)] = GinasioMonumental.VIDRO
			var linha := (x - x0) % 8 == 0 or (z - z0) % 8 == 0
			m[Vector3i(x, -1, z)] = GinasioMonumental.FAIXA if linha else GinasioMonumental.AGUA
	var xd := int(a["divisoria"])
	for z in range(z0, z1 + 1):
		for y in range(0, y_forro):
			var id := GinasioMonumental.VIDRO
			if y == 0:
				id = GinasioMonumental.ESCURA
			elif (z - z0) % 4 == 0 or y == y_forro - 1:
				id = GinasioMonumental.CLARA
			m[Vector3i(xd, y, z)] = id
	for p: Array in a.get("piscinas", []):
		var rasa := Rect2i()
		if p.size() > 4:
			var s: Array = p[4]
			rasa = Rect2i(
				int(s[0]), int(s[1]), int(s[2]) - int(s[0]) + 1, int(s[3]) - int(s[1]) + 1
			)
		for x in range(int(p[0]), int(p[2]) + 1):
			for z in range(int(p[1]), int(p[3]) + 1):
				m[Vector3i(x, 0, z)] = GinasioMonumental.AGUA
				var fundo := (
					GinasioMonumental.CLARA
					if rasa.has_point(Vector2i(x, z))
					else GinasioMonumental.AGUA
				)
				m[Vector3i(x, -1, z)] = fundo
	for l: Array in a.get("largadas", []):
		var lx := (int(l[0]) + int(l[2])) / 2
		for x in range(int(l[0]), int(l[2]) + 1):
			for z in range(int(l[1]), int(l[3]) + 1):
				var borda := x == int(l[0]) or x == int(l[2]) or z == int(l[1]) or z == int(l[3])
				var id := GinasioMonumental.VERMELHO
				if borda:
					id = GinasioMonumental.FAIXA
				elif absi(x - lx) <= 1:
					id = GinasioMonumental.SETA
				m[Vector3i(x, 0, z)] = id
	for p: Array in a.get("plataformas", []):
		var pr := Rect2i(int(p[0]), int(p[1]), int(p[2]) - int(p[0]) + 1, int(p[3]) - int(p[1]) + 1)
		_plataforma(m, pr, int(p[4]), String(p[5]) if p.size() > 5 else "pilar", y_forro)
	## Guarda-corpo de vidro de 2 (de 1 dá para pular por cima e cair no chão).
	for g: Array in a.get("guarda_corpo", []):
		GinasioMonumental.caixa(
			m,
			int(g[0]),
			int(g[2]),
			int(g[4]),
			int(g[5]),
			int(g[1]),
			int(g[3]),
			GinasioMonumental.VIDRO
		)
	for p: Array in a.get("plataformas", []):
		if p.size() > 5 and String(p[5]) == "ilha":
			for canto: Vector2i in [
				Vector2i(int(p[0]), int(p[1])),
				Vector2i(int(p[2]), int(p[1])),
				Vector2i(int(p[0]), int(p[3])),
				Vector2i(int(p[2]), int(p[3]))
			]:
				m[Vector3i(canto.x, int(p[4]) + 1, canto.y)] = GinasioMonumental.LANTERNA
	for s: Array in a.get("sacadas", []):
		var sr := Rect2i(int(s[0]), int(s[1]), int(s[2]) - int(s[0]) + 1, int(s[3]) - int(s[1]) + 1)
		sacada(m, sr, 12, Vector2i(int(s[4]), int(s[5])))
	for e: Array in a.get("estandartes", []):
		GinasioMonumental.estandarte(
			m, int(e[0]), y_forro - 2, int(e[1]), bool(e[2]), 0, GinasioMonumental.ESTANDARTE_GRANDE
		)
	for e: Array in a.get("emblemas", []):
		GinasioMonumental.emblema_com_aro(m, int(e[0]), int(e[1]), z0, 3)
	for l: Array in a.get("lustres", []):
		lustre_grande(m, int(l[0]), int(l[1]), y_forro, 3, GinasioMonumental.TOCHA)
	for x in range(x0 + 4, x1, 8):
		for z in range(z0 + 4, z1, 8):
			if not m.has(Vector3i(x, y_forro - 2, z)):
				PadraoNormal.pendente(m, x, z, y_forro, 2)


## Plataforma do percurso: pilar de pedra do fundo (y -1) até o topo h, friso
## aceso logo abaixo do topo e topo vermelho com miolo branco; "suspensa" fica
## no ar presa por correntes nos cantos; "ilha" (chegada de um treinador) tem
## o emblema no topo.
static func _plataforma(m: Dictionary, r: Rect2i, h: int, estilo: String, y_forro: int) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
	var suspensa := estilo == "suspensa"
	var base := h - 1 if suspensa else -1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			for y in range(base, h):
				var id := GinasioMonumental.TIJOLO
				if y == h - 1 and h >= 2:
					id = GinasioMonumental.FAIXA
				elif y <= 0:
					id = GinasioMonumental.ESCURA
				m[Vector3i(x, y, z)] = id
			var borda := x == x0 or x == x1 or z == z0 or z == z1
			m[Vector3i(x, h, z)] = GinasioMonumental.VERMELHO if borda else GinasioMonumental.BRANCO
	if estilo == "ilha":
		var raio := mini(r.size.x, r.size.y) / 2 - 1
		GinasioMonumental.emblema_deitado(m, (x0 + x1) / 2, (z0 + z1) / 2, h, raio)
	elif suspensa:
		for canto: Vector2i in [
			Vector2i(x0, z0), Vector2i(x1, z0), Vector2i(x0, z1), Vector2i(x1, z1)
		]:
			for y in range(h + 1, y_forro):
				if m.has(Vector3i(canto.x, y, canto.y)):
					break
				m[Vector3i(canto.x, y, canto.y)] = GinasioMonumental.CORRENTE


# --- vestiário e portal ---------------------------------------------------------


## Vestiário (referência do vestiário): tapete vermelho de borda branca com o
## emblema até o arco do Portal, piso claro com linhas escuras, armários
## vermelhos com o emblema nas duas paredes com faixa acesa e prateleira de
## troféus, bancos brancos com toalhas, pias com espelho e moldura acesa,
## estandartes ladeando o arco, arbustos e lustres.
static func vestiario(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cx := int(a.get("eixo", (x0 + x1) / 2))
	var cz := (z0 + z1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var dx := absi(x - cx)
			var id := GinasioMonumental.CLARA
			if dx <= 3:
				id = GinasioMonumental.BRANCO if dx == 3 else GinasioMonumental.VERMELHO
			elif (x - x0) % 4 == 0:
				id = GinasioMonumental.ESCURA
			m[Vector3i(x, 0, z)] = id
	GinasioMonumental.emblema_deitado(m, cx, cz, 0, 3)
	for zz: int in [z0, z1]:
		for x in range(x0 + 1, x1):
			var livre := 4 if zz == z0 else 8
			if absi(x - cx) <= livre:
				continue
			m[Vector3i(x, 1, zz)] = GinasioMonumental.ARMARIO_EMBLEMA
			m[Vector3i(x, 2, zz)] = GinasioMonumental.ARMARIO_EMBLEMA
			m[Vector3i(x, 3, zz)] = GinasioMonumental.VERMELHO
			m[Vector3i(x, 4, zz)] = (
				GinasioMonumental.FAIXA if x % 2 == 0 else GinasioMonumental.CLARA
			)
			m[Vector3i(x, 5, zz)] = GinasioMonumental.TABUA
			match x % 6:
				0:
					m[Vector3i(x, 6, zz)] = GinasioMonumental.CRISTAL
				2:
					m[Vector3i(x, 6, zz)] = GinasioMonumental.TOALHA
				4:
					m[Vector3i(x, 6, zz)] = GinasioMonumental.PRATELEIRA_BOLAS
	GinasioMonumental.emblema_com_aro(m, cx, 8, z0, 2)
	InterioresNormal.parede_de_trofeus(m, cx, z0)
	for bz in range(z0 + 6, z1 - 2, 6):
		for faixa: Array in [[x0 + 4, cx - 6], [cx + 6, x1 - 4]]:
			for x in range(int(faixa[0]), int(faixa[1]) + 1):
				m[Vector3i(x, 1, bz)] = GinasioMonumental.BRANCO
			m[Vector3i(int(faixa[0]), 2, bz)] = GinasioMonumental.TOALHA
	## Pias com espelho na parede leste, moldura de friso aceso.
	for trecho: Array in [[z0 + 3, z0 + 9], [z1 - 9, z1 - 3]]:
		for z in range(int(trecho[0]), int(trecho[1]) + 1):
			m[Vector3i(x1, 1, z)] = GinasioMonumental.PIA
			m[Vector3i(x1 + 1, 2, z)] = GinasioMonumental.ESPELHO
			m[Vector3i(x1 + 1, 3, z)] = GinasioMonumental.ESPELHO
			m[Vector3i(x1 + 1, 4, z)] = GinasioMonumental.FAIXA
		for z: int in [int(trecho[0]) - 1, int(trecho[1]) + 1]:
			for y in range(2, 5):
				m[Vector3i(x1 + 1, y, z)] = GinasioMonumental.FAIXA
	GinasioMonumental.estandarte(m, cx - 8, 12, z1)
	GinasioMonumental.estandarte(m, cx + 6, 12, z1)
	arbusto(m, cx - 6, z1 - 1)
	arbusto(m, cx + 5, z1 - 1)
	lustre_grande(m, cx, cz, y_forro, 3, GinasioMonumental.TOCHA)
	for px: int in [x0 + 8, x1 - 8]:
		for pz: int in [z0 + 8, z1 - 8]:
			PadraoNormal.pendente(m, px, pz, y_forro, 3, true)
	_trepadeiras(m, d, y_forro, 6)


## Área do Portal da arena: piso claro com grade escura, tapete vermelho com
## luz embutida e o emblema até o Portal; o Portal ("portal": x, z, vão e
## topo) é um pórtico de pedra com o vão contornado por friso aceso, a grade
## levadiça no meio do túnel, estandartes nos pilares, emblema no alto, tochas
## e lanternas. Com "grade": "erguida" (ADR-055, a arena atrás está pronta) a
## grade fica recolhida nas 3 linhas de cima do vão e a passagem abre embaixo;
## sem ela, fecha o vão inteiro.
static func portal(a: Dictionary, r: Rect2i, m: Dictionary) -> void:
	var y_forro := int(a["altura"]) + 1
	var d := r.grow(-1)
	var x0 := d.position.x
	var x1 := d.end.x - 1
	var z0 := d.position.y
	var z1 := d.end.y - 1
	var cx := (x0 + x1) / 2
	var p: Dictionary = a["portal"]
	var px: Array = p["x"]
	var pz: Array = p["z"]
	var vao: Array = p["vao"]
	var px0 := int(px[0])
	var px1 := int(px[1])
	var pz0 := int(pz[0])
	var pz1 := int(pz[1])
	var vx0 := int(vao[0])
	var vx1 := int(vao[1])
	var hv := int(p["altura_vao"])
	var topo := int(p["topo"])
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var k := mini(mini(x - x0, x1 - x), mini(z - z0, z1 - z))
			var id := GinasioMonumental.CLARA
			if k == 0 or (x - x0) % 4 == 0 or (z - z0) % 4 == 0:
				id = GinasioMonumental.ESCURA
			if absi(x - cx) <= 3 and z < pz0:
				id = GinasioMonumental.VERMELHO
			m[Vector3i(x, 0, z)] = id
	PadraoNormal.luz_no_piso(m, Vector2i(cx - 4, z0), Vector2i(cx - 4, pz0 - 1), 2)
	PadraoNormal.luz_no_piso(m, Vector2i(cx + 4, z0), Vector2i(cx + 4, pz0 - 1), 2)
	GinasioMonumental.emblema_deitado(m, cx, z0 + 6, 0, 4)
	for x in range(px0, px1 + 1):
		for z in range(pz0, pz1 + 1):
			for y in range(1, topo + 1):
				var no_vao := x >= vx0 and x <= vx1 and y <= hv
				if no_vao:
					continue
				var id := GinasioMonumental.CLARA
				if y <= 2:
					id = GinasioMonumental.ESCURA
				elif y > hv and y < topo and x >= vx0 - 1 and x <= vx1 + 1:
					id = GinasioMonumental.TIJOLO
				var contorno := (
					(x == vx0 - 1 or x == vx1 + 1) and y <= hv + 1
					or y == hv + 1 and x >= vx0 - 1 and x <= vx1 + 1
				)
				if z == pz0 and contorno:
					id = GinasioMonumental.FAIXA
				m[Vector3i(x, y, z)] = id
	## O vão atravessa a parede do fundo até a arena.
	GinasioMonumental.limpar(m, vx0, vx1, 1, hv, pz1 + 1, r.end.y - 1)
	## Grade levadiça: barras verticais de cerca e travessas escuras; os vãos
	## da grade têm 1 bloco, ninguém passa.
	var zg := (pz0 + pz1) / 2
	var y_grade := hv - 2 if String(p.get("grade", "")) == "erguida" else 1
	for x in range(vx0, vx1 + 1):
		for y in range(y_grade, hv + 1):
			if (x - vx0) % 2 == 0:
				m[Vector3i(x, y, zg)] = GinasioMonumental.CERCA
			elif y % 2 == 0:
				m[Vector3i(x, y, zg)] = GinasioMonumental.ESCURA
	## Pórtico em camadas e estandartes nos pilones (ADR-054).
	InterioresNormal.portico_em_camadas(m, Vector2i(vx0, vx1), hv, pz0, Vector2i(px0, px1), topo)
	GinasioMonumental.estandarte(m, px0 - 3, hv, pz0 - 1)
	GinasioMonumental.estandarte(m, px1 + 1, hv, pz0 - 1)
	GinasioMonumental.emblema_em_pe(m, cx, topo - 2, pz0 - 1, 3)
	pedestal(m, px0 - 2, pz0 - 1, GinasioMonumental.TOCHA, 3)
	pedestal(m, px1 + 2, pz0 - 1, GinasioMonumental.TOCHA, 3)
	for z in range(z0 + 3, pz0 - 2, 6):
		pedestal(m, cx - 6, z)
		pedestal(m, cx + 6, z)
	for z in range(z0 + 3, pz0 - 3, 6):
		GinasioMonumental.estandarte(m, z, 13, x0, true)
		GinasioMonumental.estandarte(m, z, 13, x1, true)
	for pz2: int in [z0 + 6, z0 + 14]:
		PadraoNormal.pendente(m, cx, pz2, y_forro, 4, true)
		PadraoNormal.pendente(m, x0 + 5, pz2, y_forro, 5)
		PadraoNormal.pendente(m, x1 - 5, pz2, y_forro, 5)
	_trepadeiras(m, d, y_forro, 6)
