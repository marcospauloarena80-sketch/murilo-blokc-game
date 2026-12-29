extends RefCounted
## Cenografia do Ginásio Fada (Consolidação 2, F-031; prancha "Ginásio Fada_
## Mapa Encantado"), chamada por TemaGinasio.cenografia ("cenografia": "auto")
## por cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/fairy.json). Mesmo traçado e medidas; o que muda,
## castelo rosa e branco:
##   - emblema de borboleta (cor_do_emblema, F0a parte 3): fundo de cristal
##     rosa, asas brancas, corpo de ametista; o Centro Pokémon fica com a Poké
##     Bola (preservado);
##   - praça com cerejeiras (tronco e copa de folhas floridas e cristal rosa),
##     cristais gigantes dentro dos lagos, canteiros floridos e cortinas d'água
##     de cristal na frente das torres monumentais;
##   - hall, recepção e corredor: calçada em xadrez rosa e branco, estátuas
##     brancas de fada com asas e jardins de cristal (cerejeira, flores, cristais
##     e lanternas) no lugar dos canteiros;
##   - telhados com ameias, pináculos de cristal, torrinhas de agulha rosa,
##     pirâmide de cristal sobre a recepção e jardins de cobertura;
##   - percurso M0: as plataformas, piscinas e jangadas do Normal ficam; cada
##     plataforma vira uma vitória-régia de cristal gigante (folhas floridas e
##     centro de cristal rosa, caule de grama escura) e as ilhas viram jardins
##     flutuantes de fundo cônico; cristais saem da água, cristais pendem do
##     forro e jardins flutuantes enfeitam o alto, fora do caminho;
##   - arena: campo de mármore com a borboleta, cerejeiras e cristais nos cantos;
##   - portal do mundo de teste com cristais, canteiros e cerejeiras.
## Os blocos finais já são os do tema (80, 81, 35, 77, 111, 113...): o
## remapeamento do JSON só troca o que o Normal trouxe (vermelho, telhas...).
## Coordenadas: as do mapa da planta (y já com a elevação no prédio, y 0 = praça
## fora dele). Puro e determinístico.

const AR: int = 0
const GRAMA: int = 1
const TERRA: int = 2
const FOLHAS: int = 5
const AGUA: int = 16
const VIDRO: int = 24
const CERCA: int = 30
const TIJOLO: int = 31
const CLARA: int = 32
const BRANCO: int = 35
const TELAO_CLARO: int = 70
const LANTERNA: int = 37
const MADEIRA: int = 38
const JANELA: int = 42
const CASCATA: int = 43
const TRONCO: int = 4
const TREPADEIRA: int = 47
const FAIXA: int = 46
const GRAMA_ESCURA: int = 74
const MARMORE: int = 77
const ROSA: int = 80
const AMETISTA: int = 81
const FLORAL: int = 111
const FLORES: int = 113

## Cores do emblema (as do tema: fundo, asas, corpo). As asas são de telão claro
## (aceso: não escurece na sombra da fachada como a lã branca); onde o telão
## aparece de topo (pisos), a cenografia usa o bloco branco (o tampo é de tábua escura).
const FUNDO: int = ROSA
const ASA: int = TELAO_CLARO
const CORPO: int = AMETISTA
## Borboletas desenhadas à mão para os raios 2 e 3 (torres, fachadas laterais e
## painéis): "R" fundo, "B" asa, "P" corpo, "." fora do disco (fundo).
const BORBOLETA_PEQUENA: Dictionary = {
	2: [".BRB.", "BBPBB", "BBPBB", "RBPBR", ".RPR."],
	3: ["..P.P..", ".BBPBB.", "BBBPBBB", "BBBPBBB", "RBBPBBR", ".RBPBR.", "..RPR.."],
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
## Folga mínima, em blocos, entre um cristal do percurso e qualquer plataforma.
const FOLGA_CRISTAL: int = 3
## Altura dos jardins de salão (borda, canteiro, copa); o hall tem um beiral
## corrido a partir de 10 acima do piso (x 35 e 36) que limita a altura.
const ALTURA_JARDIM: int = 6
## Máximo de jardins flutuantes no alto do percurso.
const MAX_JARDINS: int = 12


static func cenografia(c: Dictionary, m: Dictionary) -> void:
	var e := int(c.get("elevacao", 0))
	_copas_rosas(m)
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
				_percurso(a, m, e)
			"arena_monumental":
				_arena(a, m, e)
			"torre_monumental":
				_cortina_na_torre(GinasioMonumental.ret(a), m, e)
			"portal_zona":
				_portal(GinasioMonumental.ret(a), m, e)
	_laterais_e_fundos(c, m, e)
	_telhados(c, m, e)
	_torrinhas(c, m, e)
	_topos_de_branco(m)


# --- emblema de borboleta ----------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	return cor_da_borboleta(u, v, raio)


## Cor do emblema de borboleta no ponto (u, v) (v para cima) do disco de raio
## "raio" (sem o aro): fundo rosa, duas asas de cima e duas de baixo brancas, corpo
## e antenas de ametista e, nos discos grandes, manchas rosa nas asas.
## -1 = fora do disco (fica como está: o aro aceso).
static func cor_da_borboleta(u: int, v: int, raio: int) -> int:
	if Vector2(u, v).length() > raio + 0.5:
		return -1
	if BORBOLETA_PEQUENA.has(raio):
		var desenho: Array = BORBOLETA_PEQUENA[raio]
		var letra := String(desenho[raio - v])[u + raio]
		return [FUNDO, ASA, CORPO, FUNDO]["RBP.".find(letra)]
	var au := absi(u)
	var nu := float(au) / raio
	var nv := float(v) / raio
	var meia_corpo := raio / 10
	if au <= meia_corpo and nv >= -0.62 and nv <= 0.5:
		return CORPO
	if raio >= 5 and nv > 0.5 and nv <= 0.82:
		## Antenas: duas linhas que abrem para cima.
		if absf(nu - (nv - 0.4) * 0.6) <= 0.5 / raio + 0.02:
			return CORPO
	if _na_asa(nu, nv):
		if raio >= 7 and _na_mancha(nu, nv, raio):
			return FUNDO
		return ASA
	return FUNDO


static func _na_asa(nu: float, nv: float) -> bool:
	## Asa de cima: elipse larga; asa de baixo: elipse menor, mais para dentro.
	var cima := pow((nu - 0.46) / 0.42, 2.0) + pow((nv - 0.2) / 0.5, 2.0) <= 1.0 and nv > -0.05
	var baixo := pow((nu - 0.36) / 0.32, 2.0) + pow((nv + 0.38) / 0.3, 2.0) <= 1.0 and nv <= -0.05
	return cima or baixo


static func _na_mancha(nu: float, nv: float, raio: int) -> bool:
	if Vector2(nu - 0.56, nv - 0.3).length() <= 0.11:
		return true
	return raio >= 10 and Vector2(nu - 0.4, nv + 0.38).length() <= 0.08


# --- cores, copas e topos -----------------------------------------------------------


static func _no_centro(p: Vector3i, e: int) -> bool:
	return p.y >= e and CENTRO.has_point(Vector2i(p.x, p.z))


## As copas verdes do Normal viram cerejeiras: folhas floridas com cristal rosa.
## O Centro Pokémon fica como está.
static func _copas_rosas(m: Dictionary) -> void:
	for p: Vector3i in m.keys():
		if m[p] == FOLHAS and not CENTRO.has_point(Vector2i(p.x, p.z)):
			m[p] = ROSA if _h(p.x, p.y, p.z) % 3 == 0 else FLORAL


## Pisos de topo vermelho (largadas, frisos baixos) viram cristal rosa (remap).
## O friso aceso de piso (46) vira mármore: o dourado fica nas lanternas.
static func _topos_de_piso(m: Dictionary, e: int) -> void:
	for p: Vector3i in m.keys():
		if m[p] == FAIXA and p.y <= e + 9 and not m.has(p + Vector3i.UP) and not _no_centro(p, e):
			m[p] = MARMORE


## No fim: o telão claro com o tampo à mostra (borboletas deitadas na praça e na
## arena) vira bloco branco.
static func _topos_de_branco(m: Dictionary) -> void:
	for p: Vector3i in m.keys():
		if m[p] == TELAO_CLARO and not m.has(p + Vector3i.UP):
			m[p] = BRANCO


# --- peças: cerejeira, cristal, estátua, jardim --------------------------------------


static func _livre(m: Dictionary, x: int, z: int, y0: int, y1: int) -> bool:
	for y in range(y0, y1 + 1):
		if m.has(Vector3i(x, y, z)):
			return false
	return true


## Cerejeira: tronco de "alt" blocos a partir de y0 e copa elipsoidal de raio
## "raio" (folhas floridas com cristal rosa). Só ocupa lugar vazio.
static func arvore(m: Dictionary, x: int, z: int, y0: int, alt: int, raio: int) -> void:
	for y in range(y0, y0 + alt):
		if not m.has(Vector3i(x, y, z)):
			m[Vector3i(x, y, z)] = TRONCO
	var cy := y0 + alt
	var ry := maxf(1.0, raio * 0.75)
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for dy in range(-1, raio + 1):
				var d := (
					pow(float(dx) / (raio + 0.4), 2.0)
					+ pow(float(dz) / (raio + 0.4), 2.0)
					+ pow(float(dy) / (ry + 0.4), 2.0)
				)
				var p := Vector3i(x + dx, cy + dy, z + dz)
				if d > 1.0 or m.has(p):
					continue
				m[p] = ROSA if _h(p.x, p.y, p.z) % 5 < 2 else FLORAL


## Cristal gigante: espiga central de altura "h" (rosa, ponta de ametista) e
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
			m[p] = AMETISTA if y >= y0 + h - 1 and h > 2 else ROSA


## Cristal pendurado do forro: ponta para baixo, "h" de comprimento a partir de y_forro.
static func estalactite(m: Dictionary, x: int, z: int, y_forro: int, h: int) -> void:
	for k in range(h):
		var p := Vector3i(x, y_forro - k, z)
		if not m.has(p):
			m[p] = AMETISTA if k == h - 1 else ROSA
	for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for k in range(maxi(1, h - 3)):
			var p := Vector3i(x + q.x, y_forro - k, z + q.y)
			if not m.has(p):
				m[p] = ROSA


## Estátua de fada (pedestal de mármore, corpo e asas brancos, coroa de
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
		m[Vector3i(x, e + 6, z) + asa * lado * 2] = ROSA
		m[Vector3i(x, e + 6, z) + asa * lado] = ROSA
	m[Vector3i(x, e + 6, z)] = ROSA
	m[Vector3i(x, e + 7, z)] = LANTERNA
	return true


## Jardim de cristal "w" x "d" (x, z) a partir de (x0, e+1, z0): borda de mármore,
## canteiro de folhas floridas com flores rosas, cerejeira pequena e cristais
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
			m[Vector3i(x, e + 1, z)] = MARMORE if borda else FLORAL
			if borda:
				m[Vector3i(x, e + 2, z)] = MARMORE if (dx + dz) % 2 == 0 else FLORAL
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
	## Cerejeira pequena no meio do fundo.
	var fx := origem.x + tam.x / 2
	var fz := origem.y + tam.y / 2
	if frente.x != 0:
		fx = origem.x + (0 if frente.x > 0 else tam.x - 1) + (1 if frente.x > 0 else -1)
	else:
		fz = origem.y + (0 if frente.y > 0 else tam.y - 1) + (1 if frente.y > 0 else -1)
	m.erase(Vector3i(fx, e + 2, fz))
	arvore(m, fx, fz, e + 2, 2, 2)
	return true


# --- praça: cerejeiras, cristais e calçada -----------------------------------------


## Praça (y 0): cerejeiras nos gramados dos dois lados, canteiros floridos,
## cristais gigantes dentro dos lagos e a calçada central em xadrez rosa e branco.
static func _praca(a: Dictionary, m: Dictionary, _e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var meio := int((a["mosaico"] as Array)[0])
	var cz := int((a["mosaico"] as Array)[1])
	for x: int in [15, 24, 33, 42]:
		for lado: int in [x, 2 * meio - x]:
			var z := 3 if (x / 9) % 2 == 0 else 6
			if m.get(Vector3i(lado, 0, z), AR) == GRAMA and _livre(m, lado, z, 1, 3):
				arvore(m, lado, z, 1, 4, 3)
	## Canteiros: flores rosas pelos gramados (as flores vermelhas viram rosas no remap).
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y + 2, r.end.y - 1):
			if m.get(Vector3i(x, 0, z), AR) == GRAMA and _livre(m, x, z, 1, 1):
				if _h(x, 7, z) % 100 < 9:
					m[Vector3i(x, 1, z)] = FLORES
	## Cristais gigantes no meio dos lagos (a água sobe até o pé do cristal).
	for cx: int in [49, 2 * meio - 49]:
		cristal(m, cx, 5, 0, 6)
	## Calçada central: xadrez rosa e branco, sem apagar o emblema deitado.
	for x in range(meio - 4, meio + 5):
		for z in range(r.position.y, r.end.y):
			if Vector2(x - meio, z - cz).length() <= 3.5:
				continue
			var dx := absi(x - meio)
			var id := MARMORE
			if dx <= 1:
				id = ROSA if (x + z) % 2 == 0 else BRANCO
			elif dx == 2:
				id = ROSA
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


## Hall: calçada rosa e branca no eixo, estátuas de fada entre as colunas e jardins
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


## Calçada em xadrez de rosa e branco sobre a pedra clara do piso (y = e).
static func _calcada(m: Dictionary, e: int, r: Rect2i, _eixo: int) -> void:
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector3i(x, e, z)
			if m.get(p, AR) != CLARA:
				continue
			m[p] = ROSA if (x / 2 + z / 2) % 2 == 0 else BRANCO


# --- percurso M0: vitórias-régias, jardins flutuantes e cristais ---------------------


## Percurso de desafios (M0): as plataformas do Normal viram vitórias-régias de
## cristal e as ilhas, jardins flutuantes; cristais na água e no forro e jardins
## flutuantes no alto. Jangadas (moveis) e piscinas ficam como no Normal: a queda
## cai em água de 2 de fundo, com o degrau raso de saída.
static func _percurso(a: Dictionary, m: Dictionary, e: int) -> void:
	var plataformas: Array = a.get("plataformas", [])
	var piscinas: Array = a.get("piscinas", [])
	for p: Array in plataformas:
		_vitoria_regia(m, e, p, piscinas)
	_leito_sob_o_vidro(a, m, e)
	_lagoas_das_ilhas(m, e, plataformas)
	var y_forro := e + int(a["altura"]) + 1
	for pis: Array in piscinas:
		_cristais_da_piscina(m, e, pis, plataformas, y_forro)
	_jardins_flutuantes(a, m, e, plataformas)


## O piso de vidro do Normal tem água por baixo que o jogo não desenha sob o vidro
## (aparece a terra): o leito vira cascata (bloco 43, animado), que se vê pelo
## vidro como água corrente. As linhas da grade (faixa, de tampo escuro) viram mármore.
static func _leito_sob_o_vidro(a: Dictionary, m: Dictionary, e: int) -> void:
	var d := GinasioMonumental.ret(a).grow(-1)
	for x in range(d.position.x, d.end.x):
		for z in range(d.position.y, d.end.y):
			if m.get(Vector3i(x, e, z), AR) != VIDRO:
				continue
			var baixo := Vector3i(x, e - 1, z)
			var id := int(m.get(baixo, AR))
			if id == AGUA:
				m[baixo] = CASCATA
			elif id == FAIXA:
				m[baixo] = MARMORE


static func _na_piscina(piscinas: Array, x: int, z: int) -> int:
	## 0 = fora, 1 = fundo, 2 = degrau raso.
	for pis: Array in piscinas:
		if x < int(pis[0]) or x > int(pis[2]) or z < int(pis[1]) or z > int(pis[3]):
			continue
		if pis.size() > 4:
			var s: Array = pis[4]
			if x >= int(s[0]) and x <= int(s[2]) and z >= int(s[1]) and z <= int(s[3]):
				return 2
		return 1
	return 0


## Plataforma [x0, z0, x1, z1, h, estilo?] vira vitória-régia de cristal: o pilar
## de pedra sai, a água (ou o vidro do piso) volta embaixo, um caule de grama
## escura sobe do fundo até o convés de folhas floridas com o centro de cristal
## rosa. A ilha de chegada mantém o topo do Normal (borboleta deitada) sobre um
## fundo cônico de terra com cristais pendurados (jardim flutuante).
static func _vitoria_regia(m: Dictionary, e: int, p: Array, piscinas: Array) -> void:
	var x0 := int(p[0])
	var z0 := int(p[1])
	var x1 := int(p[2])
	var z1 := int(p[3])
	var h := int(p[4])
	var estilo := String(p[5]) if p.size() > 5 else "pilar"
	var topo := e + h
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if estilo != "suspensa":
				for y in range(e - 1, topo):
					m.erase(Vector3i(x, y, z))
				var fundo := _na_piscina(piscinas, x, z)
				m[Vector3i(x, e, z)] = VIDRO if fundo == 0 else AGUA
				m[Vector3i(x, e - 1, z)] = CLARA if fundo == 2 else AGUA
			if estilo != "ilha":
				var miolo := x == cx and z == cz and x1 - x0 < 4
				var borda := x == x0 or x == x1 or z == z0 or z == z1
				if miolo:
					m[Vector3i(x, topo, z)] = ROSA
				elif borda and x1 - x0 >= 4:
					m[Vector3i(x, topo, z)] = ROSA if (x + z) % 2 == 0 else FLORAL
				else:
					m[Vector3i(x, topo, z)] = FLORAL
	if estilo == "ilha":
		_fundo_conico(m, e, Rect2i(x0, z0, x1 - x0 + 1, z1 - z0 + 1), topo)
	elif estilo != "suspensa" and h >= 2:
		## Caule: do fundo ao convés, no centro; uma flor cresce num canto da folha.
		for y in range(e - 1, topo):
			m[Vector3i(cx, y, cz)] = GRAMA_ESCURA
		m[Vector3i(x1, topo + 1, z1)] = FLORES
		m[Vector3i(x0, topo + 1, z0)] = FLORES


## Fundo de ilha flutuante: terra em degraus que se estreitam para baixo, com uma
## folha de grama escura na borda de cima, trepadeiras e um cristal na ponta.
static func _fundo_conico(m: Dictionary, e: int, r: Rect2i, topo: int) -> void:
	var fundura := mini(5, (mini(r.size.x, r.size.y) - 1) / 2 + 1)
	for k in range(1, fundura + 1):
		var q := r.grow(-(k - 1))
		for x in range(q.position.x, q.end.x):
			for z in range(q.position.y, q.end.y):
				var borda := x == q.position.x or x == q.end.x - 1
				borda = borda or z == q.position.y or z == q.end.y - 1
				if k > 1 and not borda and k < fundura:
					continue
				m[Vector3i(x, topo - k, z)] = GRAMA_ESCURA if k == 1 else TERRA
	var c := r.get_center()
	var ponta := topo - fundura - 1
	for k in range(3):
		if ponta - k > e:
			m[Vector3i(c.x, ponta - k, c.y)] = AMETISTA if k == 2 else ROSA
	for x in range(r.position.x, r.end.x, 2):
		for z: int in [r.position.y, r.end.y - 1]:
			var t := topo - 2
			for k in range(1 + _h(x, 8, z) % 3):
				if not m.has(Vector3i(x, t - k, z)):
					m[Vector3i(x, t - k, z)] = TREPADEIRA


## Quedas seguras: o piso de vidro em volta (3 de folga) das ilhas altas vira
## lagoa rasa (2 de fundo), como as piscinas do Normal. Quem sai da ilha para o lado
## errado cai na água, não no piso.
static func _lagoas_das_ilhas(m: Dictionary, e: int, plataformas: Array) -> void:
	for p: Array in plataformas:
		if int(p[4]) <= 3:
			continue
		for x in range(int(p[0]) - 3, int(p[2]) + 4):
			for z in range(int(p[1]) - 3, int(p[3]) + 4):
				if m.get(Vector3i(x, e, z), AR) != VIDRO:
					continue
				if m.has(Vector3i(x, e + 4, z)):
					continue
				m[Vector3i(x, e, z)] = AGUA
				m[Vector3i(x, e - 1, z)] = AGUA


## Menor distância (Chebyshev) do 3 x 3 em (x, z) a uma plataforma, à borda da
## piscina e ao degrau raso; 99 se não há.
static func _folga(plataformas: Array, pis: Array, x: int, z: int) -> int:
	var d := 99
	for q: Array in plataformas:
		var dx := maxi(maxi(int(q[0]) - (x + 2), x - int(q[2])), 0)
		var dz := maxi(maxi(int(q[1]) - (z + 2), z - int(q[3])), 0)
		d = mini(d, maxi(dx, dz))
	if pis.size() > 4:
		var s: Array = pis[4]
		var dx := maxi(maxi(int(s[0]) - (x + 2), x - int(s[2])), 0)
		var dz := maxi(maxi(int(s[1]) - (z + 2), z - int(s[3])), 0)
		d = mini(d, maxi(dx, dz))
	return d


## Em cada piscina: um cristal gigante sobe do fundo no ponto mais livre
## (FOLGA_CRISTAL de qualquer plataforma, da borda e do degrau) e um cacho de
## cristais pende do forro no segundo ponto mais livre.
static func _cristais_da_piscina(
	m: Dictionary, e: int, pis: Array, plataformas: Array, y_forro: int
) -> void:
	var pontos: Array[Vector3i] = []
	for x in range(int(pis[0]) + 2, int(pis[2]) - 3):
		for z in range(int(pis[1]) + 2, int(pis[3]) - 3):
			var d := _folga(plataformas, pis, x, z)
			if d >= FOLGA_CRISTAL:
				pontos.append(Vector3i(x, d, z))
	if pontos.is_empty():
		return
	pontos.sort_custom(func(u: Vector3i, v: Vector3i) -> bool: return u.y > v.y)
	var melhor := pontos[0]
	cristal(m, melhor.x + 1, melhor.z + 1, e - 1, 7)
	for q: Vector3i in pontos:
		if Vector2(q.x - melhor.x, q.z - melhor.z).length() >= 6.0 and q.y >= FOLGA_CRISTAL:
			estalactite(m, q.x + 1, q.z + 1, y_forro - 2, 6)
			return


## Jardins flutuantes no alto do percurso (11 acima do piso): disco de folhas
## floridas com fundo de terra, cerejeira e trepadeiras. Procura, numa grade, lugares
## livres (até o forro, sem galerias, vigas nem claraboias) longe de plataformas
## altas (a cabeça de quem pula chega a 14 acima do piso) e uns dos outros.
static func _jardins_flutuantes(a: Dictionary, m: Dictionary, e: int, plataformas: Array) -> void:
	var y := e + 11
	var d := GinasioMonumental.ret(a)
	var postos: Array[Vector2i] = []
	for z in range(d.position.y + 5, d.end.y - 2, 3):
		for x in range(d.position.x + 3, d.end.x - 2, 4):
			var c := Vector2i(x, z)
			if postos.size() >= MAX_JARDINS or not _lugar_do_jardim(m, c, y, plataformas, postos):
				continue
			postos.append(c)
			_jardim_flutuante(m, c, y)


## Livre em 5 x 5 de 3 abaixo a 5 acima de "y", a 3 de qualquer plataforma de 4 ou
## mais de altura e a 8 dos outros jardins.
static func _lugar_do_jardim(
	m: Dictionary, c: Vector2i, y: int, plataformas: Array, postos: Array[Vector2i]
) -> bool:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for dy in range(-3, 6):
				if m.has(Vector3i(c.x + dx, y + dy, c.y + dz)):
					return false
	for q: Array in plataformas:
		if int(q[4]) < 4:
			continue
		var dx := maxi(maxi(int(q[0]) - (c.x + 2), c.x - 2 - int(q[2])), 0)
		var dz := maxi(maxi(int(q[1]) - (c.y + 2), c.y - 2 - int(q[3])), 0)
		if maxi(dx, dz) < 3:
			return false
	for o: Vector2i in postos:
		if maxi(absi(o.x - c.x), absi(o.y - c.y)) < 8:
			return false
	return true


static func _jardim_flutuante(m: Dictionary, c: Vector2i, y: int) -> void:
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			if absi(dx) == 2 and absi(dz) == 2:
				continue
			m[Vector3i(c.x + dx, y, c.y + dz)] = FLORAL
			if maxi(absi(dx), absi(dz)) <= 1:
				m[Vector3i(c.x + dx, y - 1, c.y + dz)] = TERRA
	m[Vector3i(c.x, y - 2, c.y)] = TERRA
	m[Vector3i(c.x, y - 3, c.y)] = ROSA
	for q: Vector2i in [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2)]:
		for k in range(1, 3 + _h(c.x + q.x, 9, c.y + q.y) % 3):
			m[Vector3i(c.x + q.x, y - k, c.y + q.y)] = TREPADEIRA
	for q: Vector2i in [Vector2i(-1, -1), Vector2i(1, 1)]:
		m[Vector3i(c.x + q.x, y + 1, c.y + q.y)] = FLORES
	arvore(m, c.x, c.y, y + 1, 2, 2)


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
	## Tampo dos telhados planos: mármore no lugar da tábua escura.
	for p: Vector3i in m.keys():
		if (
			m[p] == MADEIRA
			and p.y >= e + 10
			and not m.has(p + Vector3i.UP)
			and not _no_centro(p, e)
		):
			m[p] = MARMORE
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
				m[Vector3i(q.x, t + 5, q.y)] = ROSA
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


## Pirâmide de cristal (rosa com arestas de ametista) em degraus sobre o telhado,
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
					m[p] = AMETISTA if aresta or k % 3 == 0 else ROSA
	var topo := y_base + meia
	for dy in range(3):
		m[Vector3i(c.x, topo + dy, c.y)] = CERCA
	m[Vector3i(c.x, topo + 3, c.y)] = LANTERNA


## Jardim de cobertura: borda de pedra clara de 2, gramado de folhas floridas com
## flores, uma cerejeira no meio e pináculos com lanterna nos cantos.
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
				m[Vector3i(x, y, z)] = FLORAL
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
## rosa pelo remapeamento). Hall, recepção e vestiário nos 4 cantos; Loja e Centro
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


## Arena: campo de mármore em xadrez com a borboleta no centro, cerejeiras e cristais
## nos cantos do campo e cortinas de cristal na parede do fundo.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var d := GinasioMonumental.ret(a).grow(-1)
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == TIJOLO:
				m[p] = MARMORE if (x / 3 + z / 3) % 2 == 0 else BRANCO
	## Cristais gigantes e cerejeiras nos cantos do campo, fora do jogo (junto às
	## arquibancadas): só em lugar livre.
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y + 1, campo.end.y - 3]:
			if _livre(m, cx, cz, e + 1, e + 5):
				cristal(m, cx, cz, e + 1, 5)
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
## gigante na frente de cada torre, canteiro de folhas floridas e uma cerejeira
## (peça própria do tipo Fada).
static func _portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO - PortalZona.GUARITA / 2 - 1
	for x0: int in [r.position.x, r.position.x + PortalZona.LARGURA - PortalZona.GUARITA]:
		for dx in range(0, PortalZona.GUARITA):
			for dz in range(0, 3):
				m[Vector3i(x0 + dx, e, z - dz)] = FLORAL
		cristal(m, x0 + 2, z - 1, e + 1, 6)
		for dx: int in [0, PortalZona.GUARITA - 1]:
			m[Vector3i(x0 + dx, e + 1, z - 2)] = FLORES
			m[Vector3i(x0 + dx, e + 1, z)] = LANTERNA
	var meio := r.position.x + r.size.x / 2
	for lado: int in [-1, 1]:
		arvore(m, meio + lado * 5, z - 4, e + 1, 4, 3)


# --- utilidades -------------------------------------------------------------------


static func _h(x: int, y: int, z: int) -> int:
	var v := (x * 73856093) ^ (y * 19349663) ^ (z * 83492791)
	return absi(v) % 1000003
