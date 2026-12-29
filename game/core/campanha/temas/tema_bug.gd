extends RefCounted
## Cenografia do Ginásio Inseto (Consolidação 2, F-034; SEM prancha: conceito
## próprio no mesmo padrão dos pilotos), chamada por TemaGinasio.cenografia ("auto")
## por cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/bug.json). Colmeia/ninho gigante de âmbar, cera e musgo:
##   - emblema de favo (hexágonos) no lugar da Poké Bola (cor_do_emblema; o Centro
##     Pokémon fica com a Poké Bola): paredes âmbar sobre fundo de madeira escura,
##     também no piso da arena, nos estandartes e no portal;
##   - fachada: borboletas de blocos ao lado do emblema, hera florida, teias nos
##     cantos, antenas com vagalumes sobre as torres de cúpula (colmeias);
##   - praça: duas colmeias gigantes (cestos de favo com a toca escura), cogumelos
##     gigantes, calçada de pedra e âmbar, postes de luz e vagalumes;
##   - hall, recepção, corredor, loja e vestiário: piso de musgo e favo, colmeias
##     penduradas no forro, velas de cera nos cantos, teias nos cantos de cima;
##   - percurso M3 (túneis e escalada, tudo a pé): o miolo do percurso é uma caverna
##     fechada; só se anda dentro de túneis de ninho (parede de favo, teto de
##     madeira com faixas de vagalume, janelas e claraboias de vidro) e câmaras, com
##     escadas de escalada até a câmara do Felipe e a do baú (altura 6). A caverna
##     lá fora (vista pelas janelas) tem cogumelos gigantes, colmeias penduradas e
##     vagalumes;
##   - arena: campo em xadrez de musgo, casulos nas arquibancadas, cogumelos
##     gigantes, colmeias penduradas, hera e vagalumes;
##   - portal do mundo de teste: uma colmeia sobre cada torre da guarita e um favo
##     (hexágono) flutuando sobre o arco.
## Sem tochas: a luz é "assada" nos blocos (faixa verde, lanterna), para não passar
## do limite de luzes da Web.
## Coordenadas: as do mapa da planta (x, z do traçado; y já com a elevação no
## prédio, y 0 = praça fora dele). Puro e determinístico.

const AR: int = 0
const TERRA: int = 2
const TRONCO: int = 4
const COGUMELO: int = 18
const VIDRO: int = 24
const CERCA: int = 30
const CLARA: int = 32
const ESCURA: int = 33
const BRANCO_ANTIGO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const TELA: int = 41
const CORRENTE: int = 48
const AMBAR: int = 15
const MUSGO: int = 74
const ARENITO: int = 76
const LA_LARANJA: int = 85
const LA_AMARELA: int = 86
const LA_LIMA: int = 88
const TIJOLO_MUSGO: int = 110
const FOLHA_FLORIDA: int = 111
const TABUAS: int = 112
const FAIXA_VERDE: int = 102

## Emblema (bug.json: vermelho = fundo, branco = favo, preto = contorno).
const FUNDO: int = MADEIRA
const FAVO: int = AMBAR
const CONTORNO: int = ESCURA

## Altura máxima de uma coluna de cenografia (ALTURA_MAXIMA do monumental).
const Y_MAXIMO: int = 41

## Percurso do traçado: interior x 3..66, z 97..146; divisória em x 34; forro a
## y + 18 (último bloco livre).
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Nível das câmaras do Felipe e do baú (altura 8 sobre a praça, piso em 2).
const NIVEL_CAMARA: int = 6
## Teto sobre o piso: túnel (3 de cabeça livre mais o jump) e câmara.
const TETO_TUNEL: int = 5
const TETO_CAMARA: int = 8
## Câmaras do Felipe e do baú: [x0, z0, x1, z1].
const CAMARAS_ALTAS: Array[Rect2i] = [Rect2i(9, 108, 8, 12), Rect2i(54, 105, 5, 9)]
## Medalhões de favo no piso: [x, z, raio].
const PADS_FAVO: Array = [[8, 99, 2], [37, 102, 2], [63, 113, 2], [32, 103, 2]]

## Borboleta de blocos (9 x 7): K contorno e corpo, O asas âmbar, Y pintas de cera.
const BORBOLETA: PackedStringArray = [
	"K.......K",
	".K..K..K.",
	"KOOKKKOOK",
	"KOYOKOYOK",
	"KOOOKOOOK",
	".KOOKOOK.",
	"..KKKKK..",
]

# --- emblema de favo ------------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio >= 4 and d > raio - 0.5:
		return CONTORNO
	return FAVO if no_favo(u, v, raio) else FUNDO


## Parede de favo (hexágonos de ponta para cima) no ponto (u, v) do disco de raio
## "raio"; a célula central é cheia (a larva).
static func no_favo(u: int, v: int, raio: int) -> bool:
	var s := clampf(raio * 0.5, 1.6, 3.2)
	return borda_de_hexagono(float(u), float(v), s) or hexagono_central(float(u), float(v), s)


## Norma hexagonal (ponta para cima) de (x, y): vale s nos vértices de um hexágono
## de raio s.
static func _norma_hex(x: float, y: float) -> float:
	return maxf(absf(y), absf(x) * 0.8660254 + absf(y) * 0.5)


## Menor norma hexagonal até o centro de célula mais próximo da grade de raio s.
static func _distancia_ao_centro(x: float, y: float, s: float) -> float:
	var w := s * 1.7320508
	var melhor := 1000.0
	for j in range(-2, 3):
		for i in range(-2, 3):
			var cx := w * (float(i) + 0.5 * float(absi(j) % 2))
			var cy := 1.5 * s * float(j)
			melhor = minf(melhor, _norma_hex(x - cx, y - cy))
	return melhor


static func borda_de_hexagono(x: float, y: float, s: float) -> bool:
	return _distancia_ao_centro(x, y, s) > s - 0.85


static func hexagono_central(x: float, y: float, s: float) -> bool:
	return _norma_hex(x, y) <= s * 0.42


# --- utilidades -----------------------------------------------------------------


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003


## Topo ocupado da coluna (x, z) a partir de y0 (-1 = vazia).
static func topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _livre(m: Dictionary, x: int, z: int, y0: int, y1: int, raio: int = 0) -> bool:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for y in range(y0, y1 + 1):
				if m.has(Vector3i(x + dx, y, z + dz)):
					return false
	return true


static func _por(m: Dictionary, x: int, y: int, z: int, id: int) -> void:
	if y >= 0 and y <= Y_MAXIMO and not m.has(Vector3i(x, y, z)):
		m[Vector3i(x, y, z)] = id


## Padrão de favo das paredes: faixas de mel deslocadas a cada fiada (parece favo).
static func favo_id(x: int, y: int, z: int) -> int:
	var t := (x + z + (y % 2) * 2) % 4
	if t == 0:
		return LA_LARANJA
	return LA_AMARELA if t == 3 else AMBAR


# --- cenografia -----------------------------------------------------------------


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	percurso(m, e)
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"praca":
				_praca(a, m)
			"hall":
				_hall(a, m, e)
				_fachada(a, m, e)
			"recepcao", "loja", "corredor", "vestiario":
				_salao(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"portal_zona":
				_peca_do_portal(GinasioMonumental.ret(a), m, e)
	_antenas_das_torres(c, m, e)
	_laterais(c, m, e)


# --- peças: colmeias, cogumelos, vagalumes --------------------------------------


## Colmeia (cesto de favo): cascas anelares de âmbar e cera que afinam até um botão
## laranja. "pendurada" vai para baixo a partir de y0; "entrada" abre uma toca
## escura voltada para -z.
static func colmeia(
	m: Dictionary,
	cx: int,
	cz: int,
	y0: int,
	raio: int,
	alt: int,
	pendurada := false,
	entrada := false
) -> void:
	for k in range(alt):
		var r := float(raio) * sqrt(maxf(0.0, 1.0 - pow(float(k) / float(alt), 2.0))) + 0.45
		var y := y0 - k if pendurada else y0 + k
		var topo_fechado := k >= alt - 1
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				var d := Vector2(dx, dz).length()
				if d > r:
					continue
				if not topo_fechado and d <= r - 1.4:
					continue
				var id := LA_LARANJA if topo_fechado else (AMBAR if k % 2 == 0 else LA_AMARELA)
				_por(m, cx + dx, y, cz + dz, id)
	if entrada:
		for k in range(3):
			for dx in range(-1, 2):
				for dz in range(-raio - 1, 0):
					if Vector2(dx, dz).length() > raio - 1.0:
						m.erase(Vector3i(cx + dx, y0 + k, cz + dz))
				m[Vector3i(cx + dx, y0 + k, cz - raio + 3)] = MADEIRA


## Cogumelo gigante: caule de arenito e chapéu de lã (casca de meio elipsoide) com
## pintas de outra cor.
static func cogumelo_gigante(
	m: Dictionary, cx: int, cz: int, y0: int, alt: int, raio: int, cor: int
) -> void:
	for y in range(y0, y0 + alt):
		_por(m, cx, y, cz, ARENITO)
		if raio >= 3:
			_por(m, cx + 1, y, cz, ARENITO)
			_por(m, cx, y, cz + 1, ARENITO)
			_por(m, cx + 1, y, cz + 1, ARENITO)
	var ry := maxf(1.0, raio * 0.6)
	var pinta := LA_AMARELA if cor != LA_AMARELA else LA_LARANJA
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for dy in range(0, int(ry) + 1):
				var d := (
					pow(float(dx) / (raio + 0.4), 2.0)
					+ pow(float(dz) / (raio + 0.4), 2.0)
					+ pow(float(dy) / (ry + 0.4), 2.0)
				)
				if d > 1.0 or (d < 0.4 and dy > 0):
					continue
				var y := y0 + alt + dy
				_por(m, cx + dx, y, cz + dz, pinta if _h(cx + dx, y, cz + dz) % 7 == 0 else cor)


## Vela de cera: coluna de cera com lanterna em cima (luz assada, sem tocha).
static func vela(m: Dictionary, x: int, y_piso: int, z: int, alt: int) -> void:
	for k in range(1, alt + 1):
		_por(m, x, y_piso + k, z, LA_AMARELA)
	_por(m, x, y_piso + alt + 1, z, LANTERNA)


## Casulo: coluna de cera de "h" blocos com ponta laranja.
static func casulo(m: Dictionary, x: int, y0: int, z: int, h: int) -> void:
	for y in range(y0, y0 + h):
		_por(m, x, y, z, LA_LARANJA if y == y0 + h - 1 else LA_AMARELA)


## Vagalume: um bloco de luz verde parado no ar.
static func vagalume(m: Dictionary, x: int, y: int, z: int) -> void:
	_por(m, x, y, z, FAIXA_VERDE)


## Hera florida pendurada: coluna de folhas floridas de y_alto para baixo.
static func hera(m: Dictionary, x: int, y_alto: int, z: int, comprimento: int) -> void:
	for k in range(comprimento):
		_por(m, x, y_alto - k, z, FOLHA_FLORIDA if k % 3 != 2 else LA_LIMA)


## Teia de canto: leque de fios de tela a partir do canto (x, y, z), abrindo para
## "dx" no x e para baixo; fica no plano z.
static func teia(m: Dictionary, x: int, y: int, z: int, dx: int, tam: int) -> void:
	for k in range(tam):
		for j in range(tam - k):
			if j == 0 or k == 0 or j == k or (j + k) % 3 == 0:
				_por(m, x + dx * j, y - k, z, TELA)


## Poste de luz: pedestal de madeira escura com a lanterna em cima, só em chão livre.
static func poste_de_luz(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	if not m.has(Vector3i(x, y_piso, z)) or m.has(Vector3i(x, y_piso + 1, z)):
		return
	m[Vector3i(x, y_piso + 1, z)] = MADEIRA
	m[Vector3i(x, y_piso + 2, z)] = MADEIRA
	m[Vector3i(x, y_piso + 3, z)] = LANTERNA


## Cogumelo pequeno (planta) no chão de terra ou grama.
static func _cogumelo(m: Dictionary, x: int, y: int, z: int) -> void:
	var chao := int(m.get(Vector3i(x, y - 1, z), 0))
	if (chao == TERRA or chao == 1) and not m.has(Vector3i(x, y, z)):
		m[Vector3i(x, y, z)] = COGUMELO


# --- praça ------------------------------------------------------------------------


## Praça (y 0): calçada central de pedra e âmbar, postes de luz, duas colmeias
## gigantes, cogumelos gigantes e vagalumes.
static func _praca(a: Dictionary, m: Dictionary) -> void:
	var r := GinasioMonumental.ret(a)
	var meio := int((a["mosaico"] as Array)[0])
	var cz := int((a["mosaico"] as Array)[1])
	for z in range(r.position.y, r.end.y):
		for x in range(meio - 6, meio + 7):
			var p := Vector3i(x, 0, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != ESCURA:
				continue
			if Vector2(x - meio, z - cz).length() <= 3.5:
				continue
			if absi(x - meio) >= 5:
				m[p] = AMBAR
			else:
				m[p] = ARENITO if (x / 2 + z / 2) % 2 == 0 else TIJOLO_MUSGO
	for z: int in [1, 4, 7]:
		for x: int in [meio - 7, meio + 7]:
			poste_de_luz(m, x, 0, z)
	for x: int in [20, 98]:
		colmeia(m, x, 5, 1, 4, 11, false, true)
		for dx: int in [-7, 7]:
			_cogumelo(m, x + dx, 1, 7)
	for x: int in [6, 42, 76, 112]:
		cogumelo_gigante(m, x, 6, 1, 6, 3, LA_LARANJA if x < 60 else LA_LIMA)
	for x: int in [12, 30, 48, 70, 88, 106]:
		cogumelo_gigante(m, x, 2, 1, 3, 2, LA_LIMA if x < 60 else LA_LARANJA)
	for x in range(4, 116, 6):
		for z in range(1, 9, 4):
			if _h(x, 2, z) % 3 != 0:
				vagalume(m, x + _h(x, 3, z) % 3, 3 + _h(x, 4, z) % 8, z + _h(x, 5, z) % 2)
	for x in range(3, 116, 5):
		_cogumelo(m, x, 1, 8 - _h(x, 6, 1) % 2)


# --- fachada ----------------------------------------------------------------------


## Fachada do hall: borboletas de blocos nos dois lados do emblema, hera florida no
## alto, teias nos cantos de cima e postes de luz dos dois lados da porta.
static func _fachada(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y
	var y_topo := topo(m, r.position.x, z, e)
	for x0: int in [r.position.x + 4, r.end.x - 13]:
		for i in range(BORBOLETA.size()):
			var linha := BORBOLETA[i]
			for j in range(linha.length()):
				var cor := -1
				match linha[j]:
					"K":
						cor = ESCURA
					"O":
						cor = AMBAR
					"Y":
						cor = LA_AMARELA
				var p := Vector3i(x0 + j, e + 15 - i, z)
				if cor >= 0 and m.has(p):
					m[p] = cor
	for x in range(r.position.x + 2, r.end.x - 1, 4):
		var t := topo(m, x, z, e)
		if t < 0 or t < y_topo - 1 or (x >= 48 and x <= 70):
			continue
		hera(m, x, t - 1, z - 1, 3 + _h(x, 7, z) % 5)
	teia(m, r.position.x + 1, y_topo - 1, z - 1, 1, 7)
	teia(m, r.end.x - 2, y_topo - 1, z - 1, -1, 7)
	var porta: Array = a["porta"]
	for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
		poste_de_luz(m, x, e, z - 1)


## Antena de cada torre: caule de madeira, vagalume e lanterna sobre a cúpula.
static func _antenas_das_torres(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if tipo != "torre" and tipo != "torre_monumental":
			continue
		var r := GinasioMonumental.ret(a)
		var cx := r.position.x + r.size.x / 2
		var cz := r.position.y + r.size.y / 2
		var t := topo(m, cx, cz, e, Y_MAXIMO)
		if t < 0:
			continue
		var grande := tipo == "torre_monumental"
		for k in range(1, (6 if grande else 4) + 1):
			_por(m, cx, t + k, cz, MADEIRA)
		_por(m, cx, t + (7 if grande else 5), cz, FAIXA_VERDE)
		_por(m, cx, t + (8 if grande else 6), cz, LANTERNA)


## Hera nas fachadas laterais (de fora do prédio), fora do Centro Pokémon.
static func _laterais(c: Dictionary, m: Dictionary, e: int) -> void:
	var predio := Rect2i()
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "embasamento":
			predio = GinasioMonumental.ret(a["predio"])
	if predio.size == Vector2i.ZERO:
		return
	var xo := predio.position.x - 1
	var xl := predio.end.x
	for z in range(20, 150, 6):
		for x: int in [xo, xl]:
			if x == xl and z >= 50 and z <= 88:
				continue
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			if t > e + 4:
				hera(m, x, t - 1, z, 4 + _h(x, 9, z) % 6)
	for z in range(22, 150, 12):
		for x: int in [xo, xl]:
			if x == xl and z >= 50 and z <= 88:
				continue
			if _h(x, 3, z) % 2 == 0:
				_cogumelo(m, x, 1, z)


# --- salões -----------------------------------------------------------------------


## Piso do hall: corredor central em favo (âmbar e cera), laterais em xadrez de
## tijolo de musgo e musgo; velas de cera junto às paredes e colmeias penduradas.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a).grow(-1)
	var porta: Array = a["porta"]
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id != CLARA and id != BRANCO_ANTIGO:
				continue
			var no_eixo := x >= int(porta[0]) and x <= int(porta[1])
			if no_eixo:
				m[p] = AMBAR if borda_de_hexagono(float(x - 59), float(z), 2.6) else LA_AMARELA
			else:
				m[p] = TIJOLO_MUSGO if (x / 3 + z / 3) % 2 == 0 else MUSGO
	var rr := GinasioMonumental.ret(a)
	for z in range(rr.position.y + 5, rr.end.y - 3, 8):
		for x: int in [rr.position.x + 2, rr.end.x - 3]:
			if _livre(m, x, z, e + 1, e + 6):
				vela(m, x, e, z, 3)
	_forro(m, rr, e + int(a["altura"]))
	_teias_do_salao(m, rr, e + int(a["altura"]))


## Forro de um salão: colmeias penduradas e vagalumes, só onde há ar embaixo.
static func _forro(m: Dictionary, r: Rect2i, y_forro: int) -> void:
	for x in range(r.position.x + 4, r.end.x - 4, 9):
		for z in range(r.position.y + 4, r.end.y - 4, 11):
			if _h(x, 3, z) % 2 == 0 and m.has(Vector3i(x, y_forro + 1, z)):
				if _livre(m, x, z, y_forro - 4, y_forro, 1):
					colmeia(m, x, z, y_forro, 1, 3, true)
					m[Vector3i(x, y_forro - 3, z)] = LANTERNA
	for x in range(r.position.x + 3, r.end.x - 3, 8):
		for z in range(r.position.y + 3, r.end.y - 3, 8):
			if _h(x, 5, z) % 3 == 0:
				vagalume(m, x + 1, y_forro - 2 - _h(x, 6, z) % 4, z + 1)


## Teias nos quatro cantos de cima do salão.
static func _teias_do_salao(m: Dictionary, r: Rect2i, y_forro: int) -> void:
	var y := y_forro - 1
	teia(m, r.position.x + 1, y, r.position.y + 1, 1, 6)
	teia(m, r.end.x - 2, y, r.position.y + 1, -1, 6)
	teia(m, r.position.x + 1, y, r.end.y - 2, 1, 6)
	teia(m, r.end.x - 2, y, r.end.y - 2, -1, 6)


## Recepção, loja, corredor e vestiário: piso em xadrez de tijolo de musgo e musgo,
## tapete de favo no eixo da recepção e do corredor, velas de cera nos cantos e
## colmeias penduradas.
static func _salao(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var tapete := String(a["tipo"]) in ["recepcao", "corredor"]
	var loja := String(a["tipo"]) == "loja"
	var eixo_x := r.position.x + r.size.x / 2
	var eixo_z := r.position.y + r.size.y / 2
	for x in range(r.position.x + 1, r.end.x - 1):
		for z in range(r.position.y + 1, r.end.y - 1):
			var p := Vector3i(x, e, z)
			var atual := int(m.get(p, AR))
			if loja and (atual == BRANCO_ANTIGO or atual == PRETO):
				m[p] = TIJOLO_MUSGO if atual == BRANCO_ANTIGO else MUSGO
				continue
			if atual != CLARA:
				continue
			var no_tapete := false
			if tapete:
				if String(a["tipo"]) == "recepcao":
					no_tapete = absi(x - eixo_x) <= 2
				else:
					no_tapete = absi(z - eixo_z) <= 2
			if no_tapete:
				m[p] = AMBAR if borda_de_hexagono(float(x), float(z), 2.2) else LA_AMARELA
			else:
				m[p] = TIJOLO_MUSGO if (x / 3 + z / 3) % 2 == 0 else MUSGO
	for x: int in [r.position.x + 2, r.end.x - 3]:
		for z: int in [r.position.y + 2, r.end.y - 3]:
			if _livre(m, x, z, e + 1, e + 5, 1):
				vela(m, x, e, z, 2)
	_forro(m, r, e + int(a.get("altura", 12)))
	_teias_do_salao(m, r, e + int(a.get("altura", 12)))


# --- arena ------------------------------------------------------------------------


## Arena: campo em xadrez de musgo (o disco do favo fica como o gerador desenhou),
## casulos nas arquibancadas, cogumelos gigantes nos cantos do campo, colmeias
## penduradas, hera e vagalumes.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var eixo := int(a["eixo"])
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == ESCURA:
				m[p] = TIJOLO_MUSGO if (x / 3 + z / 3) % 2 == 0 else MUSGO
	var forro := e + int(a["altura"])
	for z: int in [160, 170]:
		for dx: int in [-17, 17]:
			colmeia(m, eixo + dx, z, forro - 2, 2, 7, true)
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y + 1, campo.end.y - 3]:
			if _livre(m, cx, cz, e + 1, e + 8, 2):
				cogumelo_gigante(m, cx, cz, e + 1, 4, 2, LA_LARANJA if cz < 165 else LA_LIMA)
	_casulos_nas_arquibancadas(a, m, e, campo)
	var zf := GinasioMonumental.ret(a).end.y - 2
	for x in range(72, 112, 4):
		var t := topo(m, x, zf + 1, e)
		if t > e + 10:
			hera(m, x, mini(t, e + 24), zf - 1, 6 + _h(x, 4, zf) % 8)
	for x in range(campo.position.x - 12, campo.end.x + 13, 4):
		for z in range(campo.position.y, campo.end.y, 5):
			vagalume(m, x + _h(x, 2, z) % 3, e + 6 + _h(x, 3, z) % 12, z)
	var r := GinasioMonumental.ret(a)
	teia(m, r.position.x + 1, forro - 1, r.position.y + 1, 1, 8)
	teia(m, r.end.x - 2, forro - 1, r.position.y + 1, -1, 8)
	teia(m, r.position.x + 1, forro - 1, r.end.y - 2, 1, 8)
	teia(m, r.end.x - 2, forro - 1, r.end.y - 2, -1, 8)


## Arquibancadas (dos dois lados do campo): casulos de cera em alguns assentos,
## para não ficarem iguais às do Normal.
static func _casulos_nas_arquibancadas(a: Dictionary, m: Dictionary, e: int, campo: Rect2i) -> void:
	var r := GinasioMonumental.ret(a)
	for x in range(r.position.x + 1, r.end.x - 1):
		if x >= campo.position.x and x < campo.end.x:
			continue
		for z in range(campo.position.y, campo.end.y):
			if (x * 7 + z * 3) % 9 != 0:
				continue
			var t := topo(m, x, z, e, e + 14)
			if t > e and _livre(m, x, z, t + 1, t + 3):
				casulo(m, x, t + 1, z, 3)


# --- portal do mundo de teste ------------------------------------------------------


## Guarita do portal (PortalZona: torres de 5 x 5 de cada lado do vão): uma colmeia
## sobre cada torre e um favo (hexágono) flutuando sobre o arco (peça própria do
## tipo).
static func _peca_do_portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO
	var x_esq := r.position.x + PortalZona.GUARITA / 2
	var x_dir := r.position.x + PortalZona.LARGURA - 1 - PortalZona.GUARITA / 2
	for x: int in [x_esq, x_dir]:
		colmeia(m, x, z, e + PortalZona.TOPO_TORRE + 1, 2, 7)
	var cx := (x_esq + x_dir) / 2
	var cy := e + PortalZona.TOPO_TORRE + 8
	var raio := (x_dir - x_esq) / 2 - 1
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var n := _norma_hex(float(u), float(v))
			if n > raio + 0.3:
				continue
			if n > raio - 0.8:
				m[Vector3i(cx + u, cy + v, z)] = AMBAR
			elif hexagono_central(float(u), float(v), raio * 0.9):
				m[Vector3i(cx + u, cy + v, z)] = LA_LARANJA


# --- percurso M3 --------------------------------------------------------------


## Peças do percurso, em ordem: [x0, z0, x1, z1, nivel, tipo]; tipo 0 = túnel, 1 =
## câmara, 2 = degrau da escalada. Tudo que fica fora delas é caverna fechada.
static func pecas() -> Array:
	return [
		## --- 1ª etapa (x 3..33): da entrada (portão 1, x 6..10) até o Felipe e ao portão 2 ---
		[5, 97, 11, 101, 0, 1],  ## câmara da largada
		[12, 99, 29, 101, 0, 0],  ## túnel leste
		[27, 102, 29, 138, 0, 0],  ## túnel sul (o mais longo)
		[24, 139, 31, 145, 0, 1],  ## câmara do canto
		[12, 140, 23, 142, 0, 0],  ## túnel oeste
		[12, 130, 14, 139, 0, 0],  ## túnel norte
		[12, 128, 14, 129, 1, 2],  ## escalada ao Felipe (degraus de 2 em 2)
		[12, 126, 14, 127, 2, 2],
		[12, 124, 14, 125, 3, 2],
		[12, 122, 14, 123, 4, 2],
		[12, 120, 14, 121, 5, 2],
		[9, 108, 16, 119, NIVEL_CAMARA, 1],  ## câmara do Felipe
		[17, 108, 18, 110, 5, 2],  ## descida de volta, para leste
		[19, 108, 20, 110, 4, 2],
		[21, 108, 22, 110, 3, 2],
		[23, 108, 24, 110, 2, 2],
		[25, 108, 26, 110, 1, 2],
		[30, 100, 33, 105, 0, 1],  ## câmara do portão 2
		## --- 2ª etapa (x 35..66): do portão 2 ao portão 3 (x 67, z 112..115) ---
		[35, 99, 40, 105, 0, 1],  ## câmara da largada
		[41, 102, 52, 104, 0, 0],
		[50, 105, 52, 123, 0, 0],
		[50, 124, 62, 126, 0, 0],
		[60, 113, 62, 123, 0, 0],
		[60, 110, 66, 117, 0, 1],  ## câmara do portão 3
		[55, 122, 57, 123, 1, 2],  ## escalada ao baú
		[55, 120, 57, 121, 2, 2],
		[55, 118, 57, 119, 3, 2],
		[55, 116, 57, 117, 4, 2],
		[55, 114, 57, 115, 5, 2],
		[54, 105, 58, 113, NIVEL_CAMARA, 1],  ## câmara do baú
	]


## Grade do percurso: {Vector2i: [nivel, tipo]}.
static func grade() -> Dictionary:
	var g: Dictionary = {}
	for p: Array in pecas():
		for x in range(int(p[0]), int(p[2]) + 1):
			for z in range(int(p[1]), int(p[3]) + 1):
				var k := Vector2i(x, z)
				## Câmara vence túnel onde as duas se tocam.
				if not g.has(k) or int(p[5]) == 1:
					g[k] = [int(p[4]), int(p[5])]
	return g


## Y do teto sobre a célula (x, z) da grade.
static func _y_teto(e: int, celula: Array) -> int:
	return e + int(celula[0]) + (TETO_CAMARA if int(celula[1]) == 1 else TETO_TUNEL)


## Percurso M3: limpa o miolo do traçado do Normal e monta a caverna, os túneis, as
## câmaras e a escalada. "e" = elevação do prédio.
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade()
	for k: Vector2i in g:
		_piso_e_teto(m, e, k, g[k])
	_paredes(m, e, g)
	_fechar_degraus_do_teto(m, e, g)
	for r: Rect2i in CAMARAS_ALTAS:
		_decorar_camara_alta(m, e, r)
	for pad: Array in PADS_FAVO:
		_favo_no_piso(m, e, int(pad[0]), int(pad[1]), int(pad[2]))
	_cavernas(m, e, g)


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
			m[Vector3i(x, e - 1, z)] = MADEIRA
			m[Vector3i(x, e, z)] = MUSGO if (x * 3 + z * 7) % 5 == 0 else TERRA


## Piso (terra com musgo; degraus de tábua) e teto (madeira escura com faixas de
## vagalume, claraboias de vidro e lanternas) da célula k da grade.
static func _piso_e_teto(m: Dictionary, e: int, k: Vector2i, celula: Array) -> void:
	var nivel := int(celula[0])
	var camara := int(celula[1]) == 1
	for y in range(e, e + nivel):
		m[Vector3i(k.x, y, k.y)] = MADEIRA
	var topo_piso := TABUAS if int(celula[1]) == 2 else _piso_do_tunel(k.x, k.y, camara)
	m[Vector3i(k.x, e + nivel, k.y)] = topo_piso
	var yt := _y_teto(e, celula)
	var id := MADEIRA
	if (k.x + k.y) % 6 == 0:
		id = FAIXA_VERDE
	elif not camara and (k.x * 3 + k.y * 5) % 17 == 0:
		id = VIDRO
	m[Vector3i(k.x, yt, k.y)] = id
	if not camara and int(celula[1]) == 0 and (k.x * 7 + k.y) % 13 == 0:
		m[Vector3i(k.x, yt - 1, k.y)] = LANTERNA
	if camara and (k.x + 2 * k.y) % 5 == 0 and (k.x + k.y) % 2 == 0:
		m[Vector3i(k.x, yt - 1, k.y)] = LANTERNA


## Piso do túnel: terra com manchas de musgo; câmara em favo (xadrez de cera e mel).
static func _piso_do_tunel(x: int, z: int, camara: bool) -> int:
	if camara:
		return AMBAR if borda_de_hexagono(float(x), float(z), 2.4) else LA_AMARELA
	return MUSGO if (x * 5 + z * 3) % 7 == 0 else TERRA


## Paredes dos túneis: toda célula fora da grade que encosta (nos 8 vizinhos) numa
## célula da grade vira coluna de favo do chão ao teto mais alto ao redor; janelas de
## vidro (2 de altura) a cada tanto nas que encostam de frente.
static func _paredes(m: Dictionary, e: int, g: Dictionary) -> void:
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			var k := Vector2i(x, z)
			if g.has(k):
				continue
			var topo_parede := -1
			var nivel_frente := -1
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					var q := Vector2i(x + dx, z + dz)
					if not g.has(q):
						continue
					topo_parede = maxi(topo_parede, _y_teto(e, g[q]))
					if dx == 0 or dz == 0:
						nivel_frente = maxi(nivel_frente, int(g[q][0]))
			if topo_parede < 0:
				continue
			for y in range(e, topo_parede + 1):
				m[Vector3i(x, y, z)] = favo_id(x, y, z)
			if nivel_frente >= 0 and (x * 5 + z * 3) % 13 == 0:
				for dy in range(2, 4):
					m[Vector3i(x, e + nivel_frente + dy, z)] = VIDRO


## Onde duas células da grade vizinhas têm tetos de alturas diferentes, tampa o vão
## sobre a mais baixa com favo (o teto vira degrau, sem fresta para a caverna).
static func _fechar_degraus_do_teto(m: Dictionary, e: int, g: Dictionary) -> void:
	for k: Vector2i in g:
		var meu := _y_teto(e, g[k])
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := k + d
			if not g.has(q):
				continue
			for y in range(meu + 1, _y_teto(e, g[q]) + 1):
				m[Vector3i(k.x, y, k.y)] = favo_id(k.x, y, k.y)


## Medalhão de favo no piso (largadas e portões), centrado em (cx, cz).
static func _favo_no_piso(m: Dictionary, e: int, cx: int, cz: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			if Vector2(u, v).length() > raio + 0.5:
				continue
			var p := Vector3i(cx + u, e, cz + v)
			if m.has(p):
				m[p] = AMBAR if no_favo(u, v, raio) else LA_LARANJA


## Câmara alta (Felipe e baú): casulos de cera nos quatro cantos e cogumelos pequenos.
static func _decorar_camara_alta(m: Dictionary, e: int, r: Rect2i) -> void:
	var y := e + NIVEL_CAMARA
	for k: Vector2i in [
		r.position,
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		r.end - Vector2i.ONE
	]:
		casulo(m, k.x, y + 1, k.y, 4)
		_por(m, k.x, y + 5, k.y, LANTERNA)


## Caverna lá fora (vista pelas janelas e claraboias): chão de terra e musgo com
## cogumelos, cogumelos gigantes, colmeias penduradas e vagalumes, sempre longe das
## paredes dos túneis.
static func _cavernas(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for x in range(PX0 + 2, PX1 - 1, 7):
		for z in range(PZ0 + 3, PZ1 - 1, 7):
			if x == DIVISORIA or absi(x - DIVISORIA) < 4:
				continue
			var cx := x + _h(x, 1, z) % 3
			var cz := z + _h(x, 2, z) % 3
			if not _longe_da_grade(g, cx, cz, 4):
				continue
			match _h(x, 3, z) % 4:
				0, 1:
					cogumelo_gigante(
						m,
						cx,
						cz,
						e + 1,
						5 + _h(x, 4, z) % 4,
						3,
						LA_LARANJA if x % 2 == 0 else LA_LIMA
					)
				2:
					colmeia(m, cx, cz, forro, 2, 7, true)
				_:
					for k in range(3):
						vagalume(m, cx + k, e + 5 + _h(x, k, z) % 8, cz - k)
	for x in range(PX0 + 1, PX1, 3):
		for z in range(PZ0 + 1, PZ1, 3):
			if x != DIVISORIA and _h(x, 8, z) % 6 == 0 and _longe_da_grade(g, x, z, 2):
				_cogumelo(m, x, e + 1, z)
	## Cogumelos pequenos também nas bordas dos túneis (planta: não atrapalha).
	for k: Vector2i in g:
		if int(g[k][1]) != 2 and (k.x * 11 + k.y * 5) % 4 == 0:
			var q := Vector3i(k.x, e + int(g[k][0]) + 1, k.y)
			var chao := int(m.get(q + Vector3i.DOWN, 0))
			var na_borda := false
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				na_borda = na_borda or not g.has(k + d)
			if na_borda and chao == TERRA and not m.has(q):
				m[q] = COGUMELO


## Nenhuma célula da grade a "folga" blocos de (x, z).
static func _longe_da_grade(g: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return false
	return true
