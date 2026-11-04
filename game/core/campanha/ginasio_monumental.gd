class_name GinasioMonumental
extends RefCounted
## Construção dos ginásios no formato "ambientes" (Missão 4, ADR-045): cada
## ambiente do JSON tem tipo e retângulo (x e z relativos, inclusivos) e este
## arquivo transforma isso em blocos. O Ginásio Normal usa este formato para
## reproduzir as referências visuais oficiais. Missão 4b (ADR-046): o exterior
## (GinasioExterior) fica no chão e o prédio sobe "elevacao" blocos sobre o
## embasamento. Expansão monumental (ADR-053): cada sala é um volume com
## pé-direito próprio ("altura"); as cascas de todas as salas saem primeiro
## (das mais baixas às mais altas, para a parede mais alta vencer na divisa) e
## depois, na ordem do JSON, o mobiliário (SalasNormal), as passagens, os
## pátios, a reserva da arena e as torres.
## Puro e determinístico: o resultado vai para o mesmo mapa Vector3i -> id que
## PlantaGinasio usa para os ginásios no formato antigo ("salas").

## Blocos de acabamento (data/blocks, ADR-045).
const GRAMA: int = 1
const TERRA: int = 2
const TRONCO: int = 4
const FOLHAS: int = 5
const TOCHA: int = 9
const CRISTAL: int = 12
const GELO: int = 14
const AMBAR: int = 15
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
## Mobiliário das salas da expansão (ADR-053).
const ARMARIO_EMBLEMA: int = 51
const ESPELHO: int = 52
const PIA: int = 53
const TOALHA: int = 54
const PRATELEIRA_BOLAS: int = 55
const CABIDE: int = 56
const MAQUINA_CURA: int = 57
const MAQUINA_VENDA: int = 58
const CRUZ: int = 59
const SETA: int = 60

## Ambientes que ficam no chão (GinasioExterior); os outros são o prédio.
const EXTERIORES: Array[String] = ["praca", "embasamento"]
## Teto da planta: com o vilarejo no nível mais alto possível (y 38) o topo das
## bandeiras ainda cabe no chunk (64 de altura).
const ALTURA_MAXIMA: int = 25

## Estandarte de 3 de largura, de cima para baixo: pano vermelho com o emblema
## (metade vermelha, faixa preta com o botão, metade branca) e a ponta em V.
const ESTANDARTE: Array[String] = ["RRR", "RRR", "RRR", "PBP", "BBB", "RRR", "R.R"]
## Estandarte monumental de 7 (hall e fachada, referência do hall): pano
## vermelho com o emblema inteiro dentro de um disco branco.
const ESTANDARTE_GRANDE: Array[String] = [
	"RRRRRRR",
	"RRRRRRR",
	"RRBBBRR",
	"RBPPPBR",
	"BPRRRPB",
	"BPPBPPB",
	"BPBBBPB",
	"RBPPPBR",
	"RRBBBRR",
	"RRRRRRR",
	"RRR.RRR",
	"RR...RR",
]

## Retângulo do prédio (as torres sabem qual face dá para fora).
static var _predio := Rect2i()


static func gerar(c: Dictionary, mapa: Dictionary) -> void:
	var elevacao := int(c.get("elevacao", 0))
	_predio = Rect2i()
	var volumes: Array = []
	for a: Dictionary in c.get("ambientes", []):
		if String(a["tipo"]) == "embasamento":
			_predio = ret(a["predio"])
		if SalasNormal.SALAS.has(String(a["tipo"])):
			volumes.append(a)
	var predio: Dictionary = {}
	## Cascas primeiro, das mais baixas às mais altas: na parede de divisa a
	## sala mais alta vence, e o mobiliário vem depois, por cima.
	var ordem := volumes.duplicate()
	ordem.sort_custom(
		func(p: Dictionary, q: Dictionary) -> bool: return int(p["altura"]) < int(q["altura"])
	)
	for a: Dictionary in ordem:
		SalasNormal.casca(a, predio, volumes)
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
	## Copas e beirais que passariam da borda do terreno ficam de fora.
	var limite := Rect2i(0, 0, int(c["largura"]), int(c["profundidade"]))
	for pos: Vector3i in mapa.keys():
		if pos.y < 0 or pos.y > ALTURA_MAXIMA or not limite.has_point(Vector2i(pos.x, pos.z)):
			mapa.erase(pos)


static func _gerar_exterior(a: Dictionary, mapa: Dictionary, elevacao: int) -> void:
	var r := ret(a)
	match String(a["tipo"]):
		"praca":
			GinasioExterior.praca(a, r, mapa)
		"embasamento":
			GinasioExterior.embasamento(a, r, mapa, elevacao)


static func _gerar_predio(a: Dictionary, mapa: Dictionary, elevacao: int) -> void:
	var r := ret(a)
	match String(a["tipo"]):
		"hall":
			SalasNormal.hall(a, r, mapa, elevacao)
		"recepcao":
			SalasNormal.recepcao(a, r, mapa)
		"loja":
			SalasNormal.loja(a, r, mapa)
		"centro_pokemon":
			SalasNormal.centro_pokemon(a, r, mapa)
		"corredor":
			SalasNormal.corredor(a, r, mapa)
		"percurso":
			SalasNormal.percurso(a, r, mapa)
		"vestiario":
			SalasNormal.vestiario(a, r, mapa)
		"portal":
			SalasNormal.portal(a, r, mapa)
		"passagem":
			SalasNormal.passagem(a, r, mapa)
		"patio":
			GinasioExterior.patio(a, r, mapa)
		"reserva":
			GinasioExterior.reserva(a, r, mapa)
		"torre":
			_torre(r, int(a.get("base", 10)), int(a.get("topo", 17)), mapa)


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


## Emblema em pé no plano z (largura em x, altura em y) ou, ao_longo_de_z, no
## plano x (largura em z).
static func emblema_em_pe(
	m: Dictionary, cu: int, cy: int, plano: int, raio: int, ao_longo_de_z: bool = false
) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id < 0:
				continue
			if ao_longo_de_z:
				m[Vector3i(plano, cy + v, cu + u)] = id
			else:
				m[Vector3i(cu + u, cy + v, plano)] = id


## Emblema deitado no nível y; a metade vermelha fica para o z maior.
static func emblema_deitado(m: Dictionary, cx: int, cz: int, y: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var id := _cor_do_emblema(u, v, raio)
			if id >= 0:
				m[Vector3i(cx + u, y, cz + v)] = id


## Estandarte com o topo em y_topo, a partir de "a" (x no plano z, ou z no
## plano x quando ao_longo_de_z). "corte" pula as primeiras linhas (mais curto
## sobre passagens); "desenho" é ESTANDARTE (3 de largura) ou ESTANDARTE_GRANDE.
static func estandarte(
	m: Dictionary,
	a: int,
	y_topo: int,
	plano: int,
	ao_longo_de_z: bool = false,
	corte: int = 0,
	desenho: Array[String] = ESTANDARTE
) -> void:
	for linha in range(corte, desenho.size()):
		var texto := desenho[linha]
		for k in range(texto.length()):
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
static func emblema_com_aro(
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


static func arvore_pequena(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = MADEIRA
	m[Vector3i(x, 2, z)] = TRONCO
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, 3, z + dz)] = FOLHAS
	m[Vector3i(x, 4, z)] = FOLHAS


## Vaso de planta: caixote de madeira e folhagem.
static func vaso(m: Dictionary, x: int, z: int) -> void:
	m[Vector3i(x, 1, z)] = MADEIRA
	m[Vector3i(x, 2, z)] = FOLHAS


## Lustre pendurado do teto (corrente e lanterna ou tocha na ponta).
static func lustre(m: Dictionary, x: int, z: int, y_teto: int, luz: int = LANTERNA) -> void:
	m[Vector3i(x, y_teto - 1, z)] = CORRENTE
	m[Vector3i(x, y_teto - 2, z)] = luz


# --- torres ---------------------------------------------------------------------


## Torre: cantos e faixas claras, tijolo, janelas acesas, o emblema com aro
## aceso na face lateral de fora, cornija com friso aceso, telhado de telha em
## degraus, lanterna e bandeira no alto. Sobre o telhado (base alta) ganha
## sacada com guarda-corpo de vidro; no chão do pátio, não.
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
	emblema_com_aro(m, cz, topo - 3, face_x, 2, true)
	if base > 1:
		_sacada_da_torre(r, base, m)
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


## Sacada na base da torre: piso claro, guarda-corpo de vidro do lado de dentro
## do telhado e lanternas nos cantos.
static func _sacada_da_torre(r: Rect2i, base: int, m: Dictionary) -> void:
	var x0 := r.position.x
	var x1 := r.end.x - 1
	var z0 := r.position.y
	var z1 := r.end.y - 1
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
