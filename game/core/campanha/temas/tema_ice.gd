extends RefCounted
## Cenografia do Ginásio Gelo (Consolidação 2, F-033; sem prancha: conceito
## próprio), chamada por TemaGinasio.cenografia ("cenografia": "auto") por cima
## do traçado do Normal e antes do remapeamento de materiais (temas/ice.json).
## Mesmas medidas; o que muda, uma cidadela de gelo azul e branca: emblema de
## floco de neve (cor_do_emblema); praça com pinheiros nevados, cristais e
## cascatas; hall, recepção e corredor com calçada de gelo, estátuas de ave de
## gelo e jardins de neve; telhados nevados com ameias, pináculos, torrinhas e
## pirâmide de cristal; percurso M3 (lago congelado, floresta de pilares,
## escada de pilares até a torre do Rodrigo e ponte de gelo, só blocos, com
## fitas de aurora); arena em pista de gelo; portal com cristais e neve.
## Coordenadas: as da planta (y 0 = praça). Puro e determinístico.

const AR: int = 0
const GRAMA: int = 1
const TRONCO: int = 4
const FOLHAS: int = 5
const AGUA: int = 16
const VIDRO: int = 24
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const BRANCO: int = 35
const LANTERNA: int = 37
const MADEIRA: int = 38
const TELA: int = 41
const JANELA: int = 42
const CASCATA: int = 43
const FAIXA: int = 46
const CORRENTE: int = 48
const TELAO_CLARO: int = 70
const GELO: int = 14
const NEVE: int = 84  ## nuvem: branco liso (a neve 73 tem barra de terra nos lados)
const TOPO: int = 73  ## neve, só em tampos planos
const MARMORE: int = 77
const AURORA: int = 81  ## ametista acesa: cristais e fitas de aurora
const FLORES: int = 14  ## pedaços de gelo nos canteiros

## Cores do emblema (as do tema); de topo (pisos), troca-se no fim por branco e metal.
const FUNDO: int = TELA
const FLOCO: int = TELAO_CLARO
const MIOLO: int = GELO
## Flocos à mão (raios 2 e 3): "R" fundo, "B" floco, "P" miolo, "." fundo.
const FLOCO_PEQUENO: Dictionary = {
	2: ["RRBRR", "RBBBR", "BBPBB", "RBBBR", "RRBRR"],
	3: ["RRRBRRR", "RBRBRBR", "RRBBBRR", "BBBPBBB", "RRBBBRR", "RBRBRBR", "RRRBRRR"],
}

## Salas com telhado: ameias e pináculos no contorno.
const COM_TELHADO: Array[String] = [
	"hall", "recepcao", "loja", "centro_pokemon", "corredor", "percurso", "vestiario"
]

## Salas com torrinhas nos cantos do telhado (4 cantos; 2 = só os dos fundos).
const TORRINHAS: Dictionary = {
	"hall": 4, "recepcao": 4, "vestiario": 4, "loja": 2, "centro_pokemon": 2
}

## Retângulo do Centro Pokémon (fora do remapeamento e da cenografia de cor).
const CENTRO := Rect2i(81, 51, 36, 36)
## Altura dos jardins de salão (o beiral do hall, a 10 acima do piso, limita).
const ALTURA_JARDIM: int = 6

## Percurso (planta): x 3..66, z 97..146; divisória em x 34; 18 de pé-direito.
const PX0: int = 3
const PX1: int = 66
const PZ0: int = 97
const PZ1: int = 146
const DIVISORIA: int = 34
const ALTURA_LIVRE: int = 18
## Grade do percurso: 0 piso; 1..9 pilar-degrau; DECK + n torre de nível n.
const MURO: int = -1
const LAGO: int = -2
const PAREDAO: int = -3
const CAMPO: int = -4
const DECK: int = 100


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	_copas_geladas(m)
	_topos_de_piso(m, e)
	for a: Dictionary in c.get("ambientes", []):
		match String(a["tipo"]):
			"praca":
				_praca(a, m, e)
			"hall":
				_hall(a, m, e)
			"recepcao":
				_recepcao(a, m, e)
			"corredor":
				_corredor(a, m, e)
			"percurso":
				percurso(m, e)
			"arena_monumental":
				_arena(a, m, e)
			"torre_monumental":
				_cortina_na_torre(GinasioMonumental.ret(a), m, e)
			"portal_zona":
				_portal(GinasioMonumental.ret(a), m, e)
	_laterais_e_fundos(c, m, e)
	_telhados(c, m, e)
	_torrinhas(c, m, e)
	_topos_de_emblema(m)


# --- emblema de floco de neve --------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_do_floco(u, v, raio)


## Cor do emblema de floco no ponto (u, v) (v para cima) do disco de raio "raio"
## (sem o aro): fundo azul, seis braços brancos (um na vertical) com ramos
## oblíquos a meio caminho da ponta e miolo de gelo. -1 = fora do disco (fica
## como está: o aro aceso).
static func cor_do_floco(u: int, v: int, raio: int) -> int:
	if Vector2(u, v).length() > raio + 0.5:
		return -1
	if FLOCO_PEQUENO.has(raio):
		var desenho: Array = FLOCO_PEQUENO[raio]
		var letra := String(desenho[raio - v])[u + raio]
		return [FUNDO, FLOCO, MIOLO, FUNDO]["RBP.".find(letra)]
	var p := Vector2(u, v)
	var largura := 0.55 if raio < 8 else 0.7
	if raio >= 5 and p.length() <= maxf(1.2, raio * 0.2):
		return MIOLO
	for k in range(6):
		var a := deg_to_rad(90.0 + 60.0 * k)
		var dir := Vector2(cos(a), sin(a))
		if _dist_segmento(p, Vector2.ZERO, dir * (raio - 0.8)) <= largura:
			return FLOCO
		if raio >= 5:
			var base := dir * raio * 0.58
			for lado: float in [-1.0, 1.0]:
				var ramo := dir.rotated(deg_to_rad(52.0 * lado)) * raio * 0.27
				if _dist_segmento(p, base, base + ramo) <= largura * 0.8:
					return FLOCO
	return FUNDO


static func _dist_segmento(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(0.0001, ab.dot(ab)), 0.0, 1.0)
	return p.distance_to(a + ab * t)


# --- cores, copas e topos ------------------------------------------------------------


static func _no_centro(p: Vector3i, e: int) -> bool:
	return p.y >= e and CENTRO.has_point(Vector2i(p.x, p.z))


## As copas verdes do Normal viram copas nevadas: neve com pedaços de gelo. O
## Centro Pokémon fica como está.
static func _copas_geladas(m: Dictionary) -> void:
	for p: Vector3i in m.keys():
		if m[p] == FOLHAS and not CENTRO.has_point(Vector2i(p.x, p.z)):
			m[p] = GELO if _h(p.x, p.y, p.z) % 4 == 0 else NEVE


## O friso aceso baixo (largadas, frisos de piso) vira mármore: o brilho fica
## nas lanternas e nas fitas de aurora.
static func _topos_de_piso(m: Dictionary, e: int) -> void:
	for p: Vector3i in m.keys():
		if m[p] == FAIXA and p.y <= e + 9 and not m.has(p + Vector3i.UP) and not _no_centro(p, e):
			m[p] = MARMORE


## No fim: floco e fundo com o tampo à mostra (emblemas deitados) viram branco e
## placa de metal: o tampo do telão e da tela é de pedra escura.
static func _topos_de_emblema(m: Dictionary) -> void:
	for p: Vector3i in m.keys():
		if m.has(p + Vector3i.UP):
			continue
		if m[p] == TELAO_CLARO:
			m[p] = BRANCO
		elif m[p] == TELA:
			m[p] = 78


# --- peças: pinheiro, cristal, estátua, jardim ---------------------------------------


static func _livre(m: Dictionary, x: int, z: int, y0: int, y1: int) -> bool:
	for y in range(y0, y1 + 1):
		if m.has(Vector3i(x, y, z)):
			return false
	return true


## Pinheiro nevado: tronco de "alt" blocos a partir de y0 e copa cônica em
## andares (neve e gelo, o andar de baixo mais largo) de raio máximo "raio".
## Só ocupa lugar vazio.
static func arvore(m: Dictionary, x: int, z: int, y0: int, alt: int, raio: int) -> void:
	for y in range(y0, y0 + alt):
		if not m.has(Vector3i(x, y, z)):
			m[Vector3i(x, y, z)] = TRONCO
	var andares := maxi(2, raio + 1)
	for k in range(andares):
		var rk := roundi(raio * (1.0 - float(k) / andares))
		var yk := y0 + alt - 1 + k * 2
		for dx in range(-rk, rk + 1):
			for dz in range(-rk, rk + 1):
				if Vector2(dx, dz).length() > rk + 0.5:
					continue
				for dy in range(2):
					var p := Vector3i(x + dx, yk + dy, z + dz)
					if not m.has(p):
						m[p] = GELO if _h(p.x, p.y, p.z) % 6 == 0 else NEVE
	m[Vector3i(x, y0 + alt - 1 + andares * 2, z)] = GELO


## Cristal gigante: espiga central de altura "h" (gelo, ponta de aurora) e
## quatro espigas menores nos lados, mais duas nas diagonais.
static func cristal(m: Dictionary, x: int, z: int, y0: int, h: int) -> void:
	_espiga(m, x, z, y0, h)
	var lados: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for i in range(lados.size()):
		_espiga(m, x + lados[i].x, z + lados[i].y, y0, maxi(2, h - 2 - i % 2))
	_espiga(m, x + 1, z + 1, y0, maxi(1, h - 3))
	_espiga(m, x - 1, z - 1, y0, maxi(1, h - 4))


static func _espiga(m: Dictionary, x: int, z: int, y0: int, h: int) -> void:
	for y in range(y0, y0 + h):
		var p := Vector3i(x, y, z)
		if not m.has(p) or m[p] == AGUA:
			m[p] = AURORA if y >= y0 + h - 1 and h > 2 else GELO


## Cristal pendurado do forro: ponta para baixo, "h" de comprimento a partir de y_forro.
static func estalactite(m: Dictionary, x: int, z: int, y_forro: int, h: int) -> void:
	for k in range(h):
		var p := Vector3i(x, y_forro - k, z)
		if not m.has(p):
			m[p] = AURORA if k == h - 1 else GELO
	for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for k in range(maxi(1, h - 3)):
			var p := Vector3i(x + q.x, y_forro - k, z + q.y)
			if not m.has(p):
				m[p] = GELO


## Estátua de ave de gelo (pedestal de mármore, corpo e asas brancos, crista de
## cristal e uma lanterna acesa); "eixo_x" = asas abertas ao longo de x.
## Só entra em lugar livre; devolve se foi construída.
static func estatua(m: Dictionary, e: int, x: int, z: int, eixo_x: bool) -> bool:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(1, 8):
				if m.has(Vector3i(x + dx, e + dy, z + dz)):
					return false
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, e + 1, z + dz)] = MARMORE
	m[Vector3i(x, e + 2, z)] = MARMORE
	## Corpo e asas de telão claro (aceso: o branco liso escurece na sombra do hall).
	for dy in range(3, 6):
		m[Vector3i(x, e + dy, z)] = TELAO_CLARO
	var asa := Vector3i(1, 0, 0) if eixo_x else Vector3i(0, 0, 1)
	for lado: int in [-1, 1]:
		for dy in range(3, 6):
			for k in range(1, 3 if dy == 5 else 2):
				m[Vector3i(x, e + dy, z) + asa * lado * k] = TELAO_CLARO
		m[Vector3i(x, e + 6, z) + asa * lado * 2] = GELO
		m[Vector3i(x, e + 6, z) + asa * lado] = GELO
	m[Vector3i(x, e + 6, z)] = GELO
	m[Vector3i(x, e + 7, z)] = LANTERNA
	return true


## Jardim de cristal "w" x "d" (x, z) a partir de (x0, e+1, z0): borda de mármore,
## canteiro de neve com pedaços de gelo, pinheiro pequeno e cristais
## nos cantos do fundo e lanternas nos cantos da frente ("frente": +x, -x, +z ou
## -z; o fundo encosta na parede). Só entra em lugar livre; devolve se foi
## construído.
static func jardim(
	m: Dictionary, e: int, origem: Vector2i, tam: Vector2i, frente: Vector2i
) -> bool:
	for dx in range(tam.x):
		for dz in range(tam.y):
			for dy in range(0, ALTURA_JARDIM + 2):
				if m.has(Vector3i(origem.x + dx, e + 1 + dy, origem.y + dz)):
					return false
	var cantos: Array[Vector2i] = []
	for dx in range(tam.x):
		for dz in range(tam.y):
			var x := origem.x + dx
			var z := origem.y + dz
			var borda := dx == 0 or dx == tam.x - 1 or dz == 0 or dz == tam.y - 1
			m[Vector3i(x, e + 1, z)] = MARMORE if borda else NEVE
			if borda:
				m[Vector3i(x, e + 2, z)] = MARMORE if (dx + dz) % 2 == 0 else NEVE
			elif _h(x, 6, z) % 100 < 45:
				m[Vector3i(x, e + 2, z)] = FLORES
	for dx: int in [0, tam.x - 1]:
		for dz: int in [0, tam.y - 1]:
			var voltado := (
				(frente.x > 0 and dx == tam.x - 1)
				or (frente.x < 0 and dx == 0)
				or (frente.y > 0 and dz == tam.y - 1)
				or (frente.y < 0 and dz == 0)
			)
			var q := Vector2i(origem.x + dx, origem.y + dz)
			if voltado:
				cantos.append(q)
				m[Vector3i(q.x, e + 3, q.y)] = LANTERNA
			else:
				_espiga(m, q.x, q.y, e + 2, 4 if dx == 0 or dz == 0 else 5)
	## Pinheiro pequeno no meio do fundo.
	var fx := origem.x + tam.x / 2
	var fz := origem.y + tam.y / 2
	if frente.x != 0:
		fx = origem.x + (0 if frente.x > 0 else tam.x - 1) + (1 if frente.x > 0 else -1)
	else:
		fz = origem.y + (0 if frente.y > 0 else tam.y - 1) + (1 if frente.y > 0 else -1)
	m.erase(Vector3i(fx, e + 2, fz))
	arvore(m, fx, fz, e + 2, 2, 2)
	return true


# --- praça: pinheiros, cristais e calçada -----------------------------------------


## Praça (y 0): pinheiros nevados nos gramados dos dois lados, canteiros de gelo,
## cristais gigantes dentro dos lagos e a calçada central em xadrez de gelo e branco.
static func _praca(a: Dictionary, m: Dictionary, _e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var meio := int((a["mosaico"] as Array)[0])
	var cz := int((a["mosaico"] as Array)[1])
	for x: int in [15, 24, 33, 42]:
		for lado: int in [x, 2 * meio - x]:
			var z := 3 if (x / 9) % 2 == 0 else 6
			if m.get(Vector3i(lado, 0, z), AR) == GRAMA and _livre(m, lado, z, 1, 3):
				arvore(m, lado, z, 1, 4, 3)
	## Canteiros: pedaços de gelo pelos gramados (as flores vermelhas viram cristais no remap).
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y + 2, r.end.y - 1):
			if m.get(Vector3i(x, 0, z), AR) == GRAMA and _livre(m, x, z, 1, 1):
				if _h(x, 7, z) % 100 < 9:
					m[Vector3i(x, 1, z)] = FLORES
	## Cristais gigantes no meio dos lagos (a água sobe até o pé do cristal).
	for cx: int in [49, 2 * meio - 49]:
		cristal(m, cx, 5, 0, 6)
	## Calçada central: xadrez de gelo e branco, sem apagar o emblema deitado.
	for x in range(meio - 4, meio + 5):
		for z in range(r.position.y, r.end.y):
			if Vector2(x - meio, z - cz).length() <= 3.5:
				continue
			var dx := absi(x - meio)
			var id := MARMORE
			if dx <= 1:
				id = GELO if (x + z) % 2 == 0 else BRANCO
			elif dx == 2:
				id = GELO
			elif dx == 3:
				id = BRANCO if z % 2 == 0 else MARMORE
			m[Vector3i(x, 0, z)] = id


static func _topo(m: Dictionary, x: int, z: int, y0: int = 0, y1: int = 60) -> int:
	for y in range(y1, y0 - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


## Cortina d'água (bloco 43, animado) na coluna (x, z) de y_baixo a y_alto, com a
## bacia de água embaixo.
static func cortina(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA
	m[Vector3i(x, y_baixo - 1, z)] = AGUA


## Torre monumental: cortina de 3 de largura na frente, abaixo do emblema, caindo
## numa bacia com cristais dos lados (a cachoeira de cristal da prancha).
static func _cortina_na_torre(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y - 1
	var cx := r.position.x + r.size.x / 2
	for x in range(cx - 1, cx + 2):
		for y in range(1, e + 17):
			m[Vector3i(x, y, z)] = CASCATA
		m[Vector3i(x, 0, z)] = AGUA
		m[Vector3i(x, 0, z - 1)] = AGUA
		m.erase(Vector3i(x, 1, z - 1))
	for dx: int in [-3, 3]:
		if _livre(m, cx + dx, z - 2, 1, 2):
			cristal(m, cx + dx, z - 2, 1, 4)


## Cortinas nas fachadas laterais (de fora do prédio) e nos fundos (atrás da
## arena), caindo em bacias de água no embasamento.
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
	for z: int in [53, 84, 100, 124]:
		for lado: Vector2i in [Vector2i(xo, 1), Vector2i(xl, -1)]:
			var t := _topo(m, lado.x + lado.y, z, e)
			if t > e + 3:
				for dz in range(2):
					cortina(m, lado.x, z + dz, e, t - 1)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := _topo(m, x, zf - 1, e)
			if t > e + 3:
				for dx in range(3):
					cortina(m, x + dx, zf, e, t - 1 - dx % 2)


# --- salões: pisos, estátuas e jardins ------------------------------------------------


## Hall: calçada de gelo e branca no eixo, estátuas de ave de gelo entre as colunas e jardins
## de cristal dos dois lados da nave, junto das paredes.
static func _hall(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var eixo := r.position.x + r.size.x / 2
	_calcada(m, e, Rect2i(eixo - 6, r.position.y + 1, 13, r.size.y - 2), eixo)
	## As trepadeiras do beiral pendem a cada 6 de z (z 12 + 6k na esquerda, 14 + 6k
	## na direita): os jardins ficam entre elas.
	for z: int in [13, 19, 37, 43]:
		jardim(m, e, Vector2i(r.position.x + 1, z), Vector2i(4, 5), Vector2i(1, 0))
	for z: int in [15, 21, 33, 39]:
		jardim(m, e, Vector2i(r.end.x - 6, z), Vector2i(4, 5), Vector2i(-1, 0))
	for z: int in [19, 27, 35, 43]:
		estatua(m, e, eixo - 15, z, false)
		estatua(m, e, eixo + 15, z, false)


## Recepção: calçada em xadrez e dois jardins grandes nas paredes de fundo.
static func _recepcao(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var eixo := r.position.x + r.size.x / 2
	var z := r.position.y + 10
	jardim(m, e, Vector2i(r.position.x + 1, z), Vector2i(4, 5), Vector2i(1, 0))
	jardim(m, e, Vector2i(r.end.x - 5, z), Vector2i(4, 5), Vector2i(-1, 0))
	_calcada(m, e, Rect2i(eixo - 2, r.position.y + 1, 5, 14), eixo)


static func _corredor(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	_calcada(m, e, Rect2i(r.position.x + 1, r.position.y + 3, r.size.x - 2, 5), 0)


## Calçada em xadrez de gelo e branco sobre a pedra clara do piso (y = e).
static func _calcada(m: Dictionary, e: int, r: Rect2i, _eixo: int) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			if m.get(p, AR) != CLARA:
				continue
			m[p] = GELO if (x / 2 + z / 2) % 2 == 0 else BRANCO


# --- percurso M3: pilares e pontes de gelo -------------------------------------------


## Percurso M3 (só blocos): lago congelado, floresta de pilares, escada de
## pilares até a torre e ponte de gelo suspensa até a escada do portão seguinte.
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g: Dictionary = {}
	_etapa_1(g)
	_etapa_2(g)
	var pontes: Array = []
	## 1ª etapa: torre (nível 6) -> leste por cima dos pilares -> escada do portão 2.
	pontes.append([Rect2i(17, 110, 15, 2), 6])
	## 2ª etapa: torre (nível 7) -> norte -> leste por cima do muro do recanto.
	pontes.append([Rect2i(57, 127, 2, 2), 7])
	pontes.append([Rect2i(57, 119, 2, 8), 7])
	pontes.append([Rect2i(59, 119, 2, 2), 7])
	_construir(m, e, g, pontes)
	_floresta_de_pilares(m, e, g, pontes)
	_pilar_mestre(m, e, Vector3i(15, 0, 115), 17)
	_pilar_mestre(m, e, Vector3i(53, 0, 130), 17)
	_parapeitos(m, e)
	_lanternas_do_percurso(m, e)
	_estalactites(m, e, g)
	_aurora(m, e, true, PX0 - 1, PZ0, PZ1, e + 12, 0.0)
	_aurora(m, e, true, PX1 + 1, PZ0, PZ1, e + 12, 2.0)
	_aurora(m, e, false, PZ0 - 1, PX0, PX1, e + 13, 1.0)
	_aurora(m, e, false, PZ1 + 1, PX0, PX1, e + 13, 3.0)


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
			m[Vector3i(x, e - 1, z)] = 2
			m[Vector3i(x, e, z)] = GELO if _h(x, 3, z) % 5 else TOPO


static func _faixa(g: Dictionary, x0: int, x1: int, z0: int, z1: int, codigo: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			g[Vector2i(x, z)] = codigo


## 1ª etapa (x 3..33): portão 1 em x 6..10; torre do Rodrigo (nível 6); recanto do portão 2.
static func _etapa_1(g: Dictionary) -> void:
	_faixa(g, 6, 10, 97, 97, 0)  ## portão 1
	## Bloco da torre (x 7..17, z 107..120): canteiro, torre e escada de pilares.
	_faixa(g, 7, 17, 107, 120, CAMPO)
	_faixa(g, 9, 16, 109, 116, DECK + 6)
	_faixa(g, 18, 18, 119, 120, 0)  ## chegada à escada
	for k in range(4):
		_faixa(g, 16 - 2 * k, 17 - 2 * k, 119, 120, k + 1)
	_faixa(g, 10, 11, 117, 118, 5)
	## Recanto do portão 2: paredão em x 28; piso; escada de 1 a 5 da ponte.
	_faixa(g, 28, 28, 97, 109, PAREDAO)
	_faixa(g, 29, 33, 97, 104, 0)
	for k in range(5):
		_faixa(g, 29, 33, 105 + k, 105 + k, k + 1)
	## Lago congelado na faixa do móvel do traçado.
	_faixa(g, 28, 33, 110, 145, CAMPO)
	_faixa(g, 28, 32, 112, 144, LAGO)
	_faixa(g, 27, 27, 143, 144, 0)


## 2ª etapa (x 35..66): torre (nível 7) em x 51..56, z 127..132; recanto do portão 3.
static func _etapa_2(g: Dictionary) -> void:
	_faixa(g, 35, 35, 101, 104, 0)  ## portão 2
	## Bloco da torre (x 47..59, z 124..139).
	_faixa(g, 48, 58, 125, 138, CAMPO)
	_faixa(g, 51, 56, 127, 132, DECK + 7)
	_faixa(g, 49, 50, 139, 139, 0)  ## chegada à escada
	for k in range(6):
		_faixa(g, 49, 50, 137 - 2 * k, 138 - 2 * k, k + 1)
	## Recanto do portão 3: paredão em volta; patamar da ponte e escada.
	_faixa(g, 60, 66, 97, 105, CAMPO)
	_faixa(g, 59, 59, 98, 99, 0)
	_faixa(g, 60, 66, 106, 106, PAREDAO)
	_faixa(g, 60, 60, 106, 121, PAREDAO)
	_faixa(g, 60, 66, 121, 121, PAREDAO)
	_faixa(g, 60, 60, 119, 120, MURO)  ## sob a ponte
	_faixa(g, 61, 66, 107, 120, 0)
	_faixa(g, 61, 64, 119, 120, 7)
	_faixa(g, 65, 66, 119, 120, PAREDAO)
	for k in range(6):
		_faixa(g, 61, 62, 117 - 2 * k, 118 - 2 * k, 6 - k)
	_faixa(g, 60, 66, 122, 145, CAMPO)
	_faixa(g, 59, 59, 143, 144, 0)
	## Lago congelado na faixa do móvel do traçado (x 44..53, z 114..116).
	_faixa(g, 43, 54, 113, 117, LAGO)


static func _construir(m: Dictionary, e: int, g: Dictionary, pontes: Array) -> void:
	for k: Vector2i in g:
		var codigo: int = g[k]
		var x := k.x
		var z := k.y
		if codigo == MURO:
			for y in range(e + 1, e + 5):
				m[Vector3i(x, y, z)] = NEVE if y == e + 4 else GELO
		elif codigo == PAREDAO:
			for y in range(e + 1, e + 10):
				m[Vector3i(x, y, z)] = NEVE if (y == e + 9 or _h(x, y, z) % 7 == 0) else GELO
		elif codigo == CAMPO:
			var h := _h(x, 5, z) % 11
			if h == 0:
				m[Vector3i(x, e + 1, z)] = NEVE
			elif h == 1:
				m[Vector3i(x, e + 1, z)] = FLORES
		elif codigo == LAGO:
			## Lago congelado: vidro sobre a cascata animada (a água corre por baixo).
			m[Vector3i(x, e - 1, z)] = CASCATA
			m[Vector3i(x, e, z)] = VIDRO
		elif codigo >= DECK:
			var n := codigo - DECK
			for y in range(e + 1, e + n):
				m[Vector3i(x, y, z)] = NEVE if (y - e) % 3 == 0 else GELO
			m[Vector3i(x, e + n, z)] = NEVE
		elif codigo > 0:
			for y in range(e + 1, e + codigo):
				m[Vector3i(x, y, z)] = GELO if (y - e) % 2 else MARMORE
			m[Vector3i(x, e + codigo, z)] = NEVE
	for p: Array in pontes:
		var r: Rect2i = p[0]
		var y := e + int(p[1])
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				m[Vector3i(x, y, z)] = GELO if (x + z) % 3 else NEVE
				## Correntes do forro até a ponte: ponte suspensa.
				if (x + z) % 4 == 0:
					for yy in range(y + 3, e + ALTURA_LIVRE + 1):
						if not m.has(Vector3i(x, yy, z)):
							m[Vector3i(x, yy, z)] = CORRENTE


## Floresta de pilares de gelo: grade de 5 x 5 com folga, pilares de 2 x 2 ou 3 x 3
## de alturas diferentes (alguns sustentam o forro), nunca perto do que a grade
## do percurso já usa (torres, escadas, recantos, pontes, entradas, lagos).
static func _floresta_de_pilares(m: Dictionary, e: int, g: Dictionary, pontes: Array) -> void:
	var proibido: Dictionary = {}
	for k: Vector2i in g:
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				proibido[k + Vector2i(dx, dz)] = true
	for p: Array in pontes:
		var r: Rect2i = p[0]
		for x in range(r.position.x - 2, r.end.x + 2):
			for z in range(r.position.y - 3, r.end.y + 3):
				proibido[Vector2i(x, z)] = true
	## Entrada do portão 1 e passagens de uma etapa a outra.
	for x in range(4, 13):
		for z in range(PZ0, PZ0 + 9):
			proibido[Vector2i(x, z)] = true
	for x in range(33, 38):
		for z in range(PZ0, PZ1 + 1):
			proibido[Vector2i(x, z)] = true
	for gx in range(PX0 + 2, PX1 - 1, 5):
		for gz in range(PZ0 + 3, PZ1 - 2, 5):
			var h := _h(gx, 21, gz)
			var lado := 2 + h % 2
			var x0 := gx + (h / 7) % 3 - 1
			var z0 := gz + (h / 11) % 3 - 1
			var livre := true
			for dx in range(-1, lado + 1):
				for dz in range(-1, lado + 1):
					livre = livre and not proibido.has(Vector2i(x0 + dx, z0 + dz))
			if not livre or x0 <= PX0 or z0 <= PZ0 + 1 or x0 + lado >= PX1 or z0 + lado >= PZ1 - 1:
				continue
			var alto := 6 + (h / 13) % 11
			if (h / 17) % 5 == 0:
				alto = ALTURA_LIVRE - 1
			_pilar(m, e, Vector2i(x0, z0), lado, alto)


## Pilar de gelo: fuste de "lado" x "lado" de gelo com anéis de neve e mármore,
## capitel aceso (aurora ou telão claro) e, nos baixos, um cristal em cima.
static func _pilar(m: Dictionary, e: int, c: Vector2i, lado: int, alto: int) -> void:
	for dx in range(lado):
		for dz in range(lado):
			for y in range(1, alto + 1):
				var id := GELO
				if y % 5 == 0:
					id = NEVE
				elif y == 1:
					id = MARMORE
				m[Vector3i(c.x + dx, e + y, c.y + dz)] = id
	var cima := Vector3i(c.x, e + alto, c.y)
	for dx in range(lado):
		for dz in range(lado):
			m[cima + Vector3i(dx, 0, dz)] = AURORA if (dx + dz) % 2 == 0 else TELAO_CLARO
	if alto < ALTURA_LIVRE - 4:
		_espiga(m, c.x + lado / 2, c.y + lado / 2, e + alto + 1, 3)


## Pilar-mestre: coluna de 3 x 3 até o forro através da torre, com cristais no alto.
static func _pilar_mestre(m: Dictionary, e: int, c: Vector3i, topo: int) -> void:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for y in range(e + 1, e + topo + 1):
				m[Vector3i(c.x + dx, y, c.z + dz)] = NEVE if (y - e) % 4 == 0 else GELO
	var yc := e + topo
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for k in range(2, 5):
			m[Vector3i(c.x + d.x * k, yc - 3 + k / 2, c.z + d.y * k)] = AURORA if k == 4 else GELO
	m[Vector3i(c.x, yc, c.z)] = TELAO_CLARO
	for k: Vector2i in [Vector2i(2, 2), Vector2i(-2, 2), Vector2i(2, -2), Vector2i(-2, -2)]:
		var p := Vector3i(c.x + k.x, e + 8, c.z + k.y)
		if not m.has(p):
			m[p] = LANTERNA


## Parapeito de neve (1 bloco) em volta das torres, menos na escada e na ponte.
static func _parapeitos(m: Dictionary, e: int) -> void:
	var torres: Array = [[Rect2i(9, 109, 8, 8), 6], [Rect2i(51, 127, 6, 6), 7]]
	var aberturas: Array[Vector2i] = [
		Vector2i(10, 116),
		Vector2i(11, 116),
		Vector2i(16, 110),
		Vector2i(16, 111),
		Vector2i(51, 127),
		Vector2i(51, 128),
		Vector2i(56, 127),
		Vector2i(56, 128)
	]
	for t: Array in torres:
		var r: Rect2i = t[0]
		var y := e + int(t[1]) + 1
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				var borda := (
					x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
				)
				if borda and not aberturas.has(Vector2i(x, z)) and not m.has(Vector3i(x, y, z)):
					m[Vector3i(x, y, z)] = NEVE
					if (x + z) % 4 == 0:
						m[Vector3i(x, y + 1, z)] = LANTERNA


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


## Estalactites de gelo penduradas do forro, longe da grade do percurso.
static func _estalactites(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	for x in range(PX0 + 2, PX1 - 1, 4):
		for z in range(PZ0 + 3, PZ1 - 2, 4):
			var h := _h(x, 31, z)
			if h % 100 >= 28 or g.has(Vector2i(x, z)):
				continue
			estalactite(m, x, z, forro, 3 + h % 4)
	## Cristais no piso, fora da grade e dos pilares.
	for x in range(PX0 + 2, PX1 - 1, 5):
		for z in range(PZ0 + 3, PZ1 - 2, 5):
			var h := _h(x, 41, z)
			if h % 100 < 30 and not g.has(Vector2i(x, z)) and _livre(m, x, z, e + 1, e + 3):
				var ok := true
				for dx in range(-2, 3):
					for dz in range(-2, 3):
						ok = ok and not g.has(Vector2i(x + dx, z + dz))
				if ok:
					cristal(m, x, z, e + 1, 3 + h % 3)


# --- aurora -------------------------------------------------------------------------


## Fita de aurora numa parede: duas fileiras (e uma terceira alternada) de blocos
## acesos, que ondulam em y, trocando de azul-claro para azul e violeta ao longo
## do comprimento. "no_x": a parede é o plano x = "plano" (varia z); senão, o plano
## z = "plano" (varia x). Só troca bloco que já existe (não fura a parede) e poupa
## janelas, cascatas e água.
static func _aurora(
	m: Dictionary, _e: int, no_x: bool, plano: int, de: int, ate: int, y_base: int, fase: float
) -> void:
	var cores: Array[int] = [TELAO_CLARO, TELA, AURORA, TELA]
	for t in range(de, ate + 1):
		var y0 := y_base + roundi(2.4 * sin(t * 0.21 + fase))
		var id := cores[(t / 5 + int(fase)) % cores.size()]
		for dy in range(3):
			if dy == 2 and t % 2 == 0:
				continue
			var p := Vector3i(plano, y0 + dy, t) if no_x else Vector3i(t, y0 + dy, plano)
			var atual := int(m.get(p, AR))
			if atual != AR and atual != JANELA and atual != CASCATA and atual != AGUA:
				m[p] = id


## Fitas de aurora nas paredes de uma sala (fundo e lados).
static func _aurora_da_sala(m: Dictionary, e: int, d: Rect2i, y_base: int) -> void:
	_aurora(m, e, true, d.position.x - 1, d.position.y, d.end.y - 1, y_base, 0.5)
	_aurora(m, e, true, d.end.x, d.position.y, d.end.y - 1, y_base, 2.5)
	_aurora(m, e, false, d.end.y, d.position.x, d.end.x - 1, y_base, 1.5)


# --- telhados: ameias, pináculos, pirâmide de cristal e jardins de cobertura ----------


## Nível do telhado da coluna (x, z) da sala de altura "altura": o bloco mais alto
## até 3 acima do forro; -1 se não há ou se passa disso (torre, outra sala).
static func _telhado_em(m: Dictionary, x: int, z: int, e: int, altura: int) -> int:
	if m.has(Vector3i(x, e + altura + 5, z)):
		return -1
	for y in range(e + altura + 4, e + altura - 1, -1):
		if m.has(Vector3i(x, y, z)):
			return y
	return -1


static func _telhados(c: Dictionary, m: Dictionary, e: int) -> void:
	## Tampo dos telhados planos: neve (com alguns blocos de gelo) no lugar da tábua escura.
	for p: Vector3i in m.keys():
		if (
			m[p] == MADEIRA
			and p.y >= e + 10
			and not m.has(p + Vector3i.UP)
			and not _no_centro(p, e)
		):
			m[p] = GELO if _h(p.x, p.y, p.z) % 9 == 0 else TOPO
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if not COM_TELHADO.has(tipo):
			continue
		var r := GinasioMonumental.ret(a)
		var altura := int(a["altura"])
		var borda: Array[Vector2i] = []
		for x in range(r.position.x, r.end.x):
			borda.append(Vector2i(x, r.position.y))
			borda.append(Vector2i(x, r.end.y - 1))
		for z in range(r.position.y + 1, r.end.y - 1):
			borda.append(Vector2i(r.position.x, z))
			borda.append(Vector2i(r.end.x - 1, z))
		for q: Vector2i in borda:
			var t := _telhado_em(m, q.x, q.y, e, altura)
			if t < 0 or m.has(Vector3i(q.x, t + 1, q.y)):
				continue
			var k := (q.x + q.y) % 8
			if k % 2 == 0:
				m[Vector3i(q.x, t + 1, q.y)] = CLARA
				m[Vector3i(q.x, t + 2, q.y)] = CLARA
			if k == 0 and (q.x + q.y) % 16 == 0:
				for dy in range(3, 5):
					m[Vector3i(q.x, t + dy, q.y)] = CLARA
				m[Vector3i(q.x, t + 5, q.y)] = GELO
				m[Vector3i(q.x, t + 6, q.y)] = LANTERNA
		if tipo == "recepcao":
			_piramide(
				m,
				Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2),
				e + altura + 1,
				9
			)
		elif tipo == "loja":
			_jardim_de_cobertura(
				m, Rect2i(r.position.x + 3, r.position.y + 3, 11, 11), e + altura + 1
			)
		elif tipo == "centro_pokemon":
			_jardim_de_cobertura(m, Rect2i(r.end.x - 14, r.position.y + 3, 11, 11), e + altura + 1)


## Pirâmide de cristal (gelo com arestas de aurora) em degraus sobre o telhado,
## de meia-largura "meia" no nível y_base, com a agulha e a lanterna.
static func _piramide(m: Dictionary, c: Vector2i, y_base: int, meia: int) -> void:
	for k in range(meia):
		var h := meia - k
		for dx in range(-h, h + 1):
			for dz in range(-h, h + 1):
				if absi(dx) != h and absi(dz) != h:
					continue
				var aresta := absi(dx) == h and absi(dz) == h
				var p := Vector3i(c.x + dx, y_base + k, c.y + dz)
				if not m.has(p):
					m[p] = AURORA if aresta or k % 3 == 0 else GELO
	var topo := y_base + meia
	for dy in range(3):
		m[Vector3i(c.x, topo + dy, c.y)] = CERCA
	m[Vector3i(c.x, topo + 3, c.y)] = LANTERNA


## Jardim de cobertura: borda de pedra clara de 2, gramado de folhas floridas com
## flores de gelo, um pinheiro no meio e pináculos com lanterna nos cantos.
static func _jardim_de_cobertura(m: Dictionary, r: Rect2i, y: int) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var borda := (
				x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
			)
			if borda:
				m[Vector3i(x, y, z)] = CLARA
				m[Vector3i(x, y + 1, z)] = CLARA
			else:
				m[Vector3i(x, y, z)] = NEVE
				if _h(x, 10, z) % 100 < 30:
					m[Vector3i(x, y + 1, z)] = FLORES
	for k: Vector2i in [
		Vector2i(r.position.x, r.position.y),
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		Vector2i(r.end.x - 1, r.end.y - 1)
	]:
		for dy in range(2, 5):
			m[Vector3i(k.x, y + dy, k.y)] = CLARA
		m[Vector3i(k.x, y + 5, k.y)] = LANTERNA
	var c := r.get_center()
	m.erase(Vector3i(c.x, y + 1, c.y))
	arvore(m, c.x, c.y, y + 1, 4, 3)
	cristal(m, r.position.x + 3, r.position.y + 3, y + 1, 3)
	cristal(m, r.end.x - 4, r.end.y - 4, y + 1, 3)


## Torrinhas de agulha nos cantos dos telhados (as flechas finas da prancha): fuste
## oco de 5 x 5 com seteiras acesas e a coroa "agulha" do kit de torres (telha
## de gelo pelo remapeamento). Hall, recepção e vestiário nos 4 cantos; Loja e Centro
## só nos cantos dos fundos (os da frente têm o jardim de cobertura).
static func _torrinhas(c: Dictionary, m: Dictionary, e: int) -> void:
	for a: Dictionary in c.get("ambientes", []):
		var tipo := String(a["tipo"])
		if not TORRINHAS.has(tipo):
			continue
		var r := GinasioMonumental.ret(a)
		var y := e + int(a["altura"]) + 2
		var fuste := mini(6, GinasioMonumental.ALTURA_MAXIMA - y - 12)
		if fuste < 3:
			continue
		var xs: Array[int] = [r.position.x + 1, r.end.x - 6]
		var zs: Array[int] = [r.position.y + 1, r.end.y - 6]
		if int(TORRINHAS[tipo]) == 2:
			zs = [r.end.y - 6]
		for x: int in xs:
			for z: int in zs:
				_torrinha(m, Rect2i(x, z, 5, 5), y, fuste)


static func _torrinha(m: Dictionary, r: Rect2i, y: int, fuste: int) -> void:
	for dy in range(fuste):
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				if (
					x != r.position.x
					and x != r.end.x - 1
					and z != r.position.y
					and z != r.end.y - 1
				):
					continue
				var meio := x == r.position.x + 2 or z == r.position.y + 2
				var janela := meio and dy >= 2 and dy < fuste - 1
				m[Vector3i(x, y + dy, z)] = JANELA if janela else CLARA
	KitTorres.coroa("agulha", m, r, y + fuste)


# --- arena ------------------------------------------------------------------------


## Arena: pista de gelo em xadrez com o floco no centro, cristais
## nos cantos do campo e cortinas de cristal na parede do fundo.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var d := GinasioMonumental.ret(a).grow(-1)
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == TIJOLO:
				m[p] = GELO if (x / 3 + z / 3) % 2 == 0 else MARMORE
	## Cristais gigantes nos cantos do campo, fora do jogo (junto às
	## arquibancadas): só em lugar livre.
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y + 1, campo.end.y - 3]:
			if _livre(m, cx, cz, e + 1, e + 5):
				cristal(m, cx, cz, e + 1, 5)
	## Aurora nas paredes do fundo e dos lados, por cima do arco das arquibancadas.
	_aurora_da_sala(m, e, d, e + 13)
	## Cortinas na parede do fundo, caindo em bacias (água rasa).
	var zf := d.end.y - 1
	for x: int in [72, 73, 74, 108, 109, 110, 83, 84, 98, 99]:
		if _topo(m, x, zf + 1, e) < e + 10:
			continue
		for y in range(e + 1, e + 17):
			if not m.has(Vector3i(x, y, zf)):
				m[Vector3i(x, y, zf)] = CASCATA
		for dz in range(3):
			m[Vector3i(x, e, zf - dz)] = AGUA
			m[Vector3i(x, e - 1, zf - dz)] = MARMORE


# --- portal do mundo de teste ------------------------------------------------------


## Guarita do portal (PortalZona: torres de 5 x 5 de cada lado do vão): cristal
## gigante na frente de cada torre, canteiro de neve e um pinheiro
## (peça própria do tipo Gelo).
static func _portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO - PortalZona.GUARITA / 2 - 1
	for x0: int in [r.position.x, r.position.x + PortalZona.LARGURA - PortalZona.GUARITA]:
		for dx in range(0, PortalZona.GUARITA):
			for dz in range(0, 3):
				m[Vector3i(x0 + dx, e, z - dz)] = NEVE
		cristal(m, x0 + 2, z - 1, e + 1, 6)
		for dx: int in [0, PortalZona.GUARITA - 1]:
			m[Vector3i(x0 + dx, e + 1, z - 2)] = AURORA
			m[Vector3i(x0 + dx, e + 2, z - 2)] = AURORA
			m[Vector3i(x0 + dx, e + 1, z)] = LANTERNA
	var meio := r.position.x + r.size.x / 2
	for lado: int in [-1, 1]:
		arvore(m, meio + lado * 5, z - 4, e + 1, 4, 3)


# --- utilidades -------------------------------------------------------------------


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
