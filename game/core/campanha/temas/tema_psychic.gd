extends RefCounted
## Cenografia do Ginásio Psíquico (Consolidação 2, F-032; prancha "Ginásio
## Psíquico_ Santuário Flutuante"), chamada por TemaGinasio.cenografia ("auto")
## por cima do traçado do Normal e antes do remapeamento de materiais
## (data/campanha/temas/psychic.json). Santuário de pedra escura e cristal:
##   - emblema de espiral no lugar da Poké Bola (cor_do_emblema; o Centro Pokémon
##     fica com a Poké Bola): espiral rosa sobre fundo roxo, também no piso da
##     arena, nos estandartes e nos pads do percurso;
##   - fachada: agulhas com cristais flutuantes sobre as pontas, cortinas de
##     energia (bloco 105) nas torres, laterais e fundos, com bacia de cristal;
##     ilhas flutuantes com árvore magenta sobre a praça; cristais e ilhas no céu;
##   - praça: calçada em xadrez de pedra e cristal, lanternas, obeliscos de cristal
##     e árvores magenta (tronco raro e copa de ametista);
##   - hall, recepção, corredor, loja e vestiário: piso de cristal e pedra, cachos
##     de cristal e cristais pendurados no forro (armários e bancos roxos vêm do
##     remapeamento);
##   - percurso M1: o chão é o vazio (lodo roxo, perigo: pisou, volta à largada)
##     com trilhas de cristal de 2 de largura, pads com espiral, saltos de 1
##     bloco, uma escada de cristal até a plataforma do Vicente (uma ilha
##     flutuante) e outra até o baú da 2ª etapa; colunas e cachos de cristal
##     saindo do vazio, cristais flutuando, cascatas de energia nas paredes;
##   - arena: campo em xadrez com a espiral no centro, ilhas e cristais sobre as
##     arquibancadas, árvores e cascatas de energia no fundo;
##   - portal do mundo de teste: agulhas de cristal nas torres da guarita e um
##     anel de espiral flutuando sobre o arco.
## Sem tochas: a luz é "assada" nos blocos (cristal, faixa, lanterna), para não
## passar do limite de luzes da Web.
## Coordenadas: as do mapa da planta (x, z do traçado; y já com a elevação no
## prédio, y 0 = praça fora dele). Puro e determinístico.

const AR: int = 0
const TRONCO_RARO: int = 13
const CERCA: int = 30
const CLARA: int = 32
const ESCURA: int = 33
const BRANCO_ANTIGO: int = 35
const PRETO: int = 36
const LANTERNA: int = 37
const MADEIRA: int = 38
const FAIXA: int = 46
const CORRENTE: int = 48
const VAZIO: int = 75
const MARMORE: int = 77
const ROSA: int = 80
const AMETISTA: int = 81
const ARDOSIA: int = 82
const CASCATA_ENERGIA: int = 105

## Emblema (psychic.json: vermelho = fundo, branco = espiral, preto = contorno).
const FUNDO: int = VAZIO
const ESPIRAL: int = ROSA
const CONTORNO: int = ESCURA

## Retângulo do Centro Pokémon (fora do remapeamento e da cenografia de cor).
const CENTRO := Rect2i(81, 51, 36, 36)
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
## Nível da plataforma do Vicente (altura 8) e da do baú (altura 8).
const NIVEL_PLATAFORMA: int = 6
## Plataformas altas do percurso (ilhas flutuantes): Vicente e baú.
const PLATAFORMAS: Array[Rect2i] = [Rect2i(9, 108, 8, 12), Rect2i(54, 105, 5, 9)]
## Pads com espiral no piso: [x, z, raio].
const PADS_ESPIRAL: Array = [[8, 99, 2], [28, 141, 2], [37, 102, 2], [64, 113, 2]]

# --- emblema de espiral ---------------------------------------------------------


## Desenho do emblema do tipo (TemaGinasio.desenho_do_emblema): o gerador chama
## para cada célula do disco (d <= raio + 0,5) e põe a cor devolvida.
static func cor_do_emblema(u: int, v: int, raio: int) -> int:
	var d := Vector2(u, v).length()
	if d > raio + 0.5:
		return -1
	if raio >= 4 and d > raio - 0.5:
		return CONTORNO
	return ESPIRAL if no_braco_da_espiral(u, v, raio) else FUNDO


## Braço da espiral (arquimediana, passo proporcional ao raio) no ponto (u, v)
## do disco de raio "raio"; olho central cheio.
static func no_braco_da_espiral(u: int, v: int, raio: int) -> bool:
	var d := Vector2(u, v).length()
	if d <= 0.6 or (raio >= 4 and d <= 1.2):
		return true
	var passo := clampf(raio * 0.42, 2.0, 4.2)
	var giro := atan2(float(v), float(u)) / TAU * passo
	return fposmod(d - giro, passo) < passo * 0.5


# --- utilidades -----------------------------------------------------------------


static func _no_centro(p: Vector3i, e: int) -> bool:
	return p.y >= e and CENTRO.has_point(Vector2i(p.x, p.z))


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
			"torre_monumental":
				_cortina_na_torre(GinasioMonumental.ret(a), m, e)
			"portal_zona":
				_peca_do_portal(GinasioMonumental.ret(a), m, e)
	_coroas_das_torres(c, m, e)
	_laterais_e_fundos(c, m, e)
	_ceu(m)


# --- peças: cristais, árvores, ilhas ----------------------------------------------


## Espiga de cristal de altura "h" a partir de y0 (ponta rosa).
static func espiga(m: Dictionary, x: int, z: int, y0: int, h: int) -> void:
	for y in range(y0, y0 + h):
		_por(m, x, y, z, ROSA if y == y0 + h - 1 and h > 2 else AMETISTA)


## Cacho de cristal: espiga central e quatro menores nos lados (obelisco).
static func cacho(m: Dictionary, x: int, z: int, y0: int, h: int) -> void:
	espiga(m, x, z, y0, h)
	var lados: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for i in range(lados.size()):
		espiga(m, x + lados[i].x, z + lados[i].y, y0, maxi(2, h - 2 - i % 2))


## Cristal flutuante: losango de ametista com miolo rosa, mais alto que largo.
static func diamante(m: Dictionary, cx: int, cy: int, cz: int, raio: int) -> void:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			for dy in range(-raio * 2, raio * 2 + 1):
				var soma := absi(dx) + absi(dz) + (absi(dy) + 1) / 2
				if soma > raio:
					continue
				_por(m, cx + dx, cy + dy, cz + dz, ROSA if soma <= raio - 2 else AMETISTA)


## Cristal pendurado do forro: ponta para baixo, "h" de comprimento.
static func estalactite(m: Dictionary, x: int, z: int, y_forro: int, h: int) -> void:
	for k in range(h):
		_por(m, x, y_forro - k, z, ROSA if k == h - 1 else AMETISTA)
	for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for k in range(maxi(1, h - 3)):
			_por(m, x + q.x, y_forro - k, z + q.y, AMETISTA)


## Árvore psíquica: tronco raro de "alt" blocos e copa elipsoidal de ametista com
## flores de cristal rosa. Só ocupa lugar vazio.
static func arvore(m: Dictionary, x: int, z: int, y0: int, alt: int, raio: int) -> void:
	for y in range(y0, y0 + alt):
		_por(m, x, y, z, TRONCO_RARO)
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
				if d <= 1.0:
					_por(
						m,
						x + dx,
						cy + dy,
						z + dz,
						ROSA if _h(x + dx, cy + dy, z + dz) % 6 == 0 else AMETISTA
					)


## Poste de luz: pedestal de ardósia com a lanterna em cima, só em chão livre.
static func poste_de_luz(m: Dictionary, x: int, y_piso: int, z: int) -> void:
	if not m.has(Vector3i(x, y_piso, z)) or m.has(Vector3i(x, y_piso + 1, z)):
		return
	m[Vector3i(x, y_piso + 1, z)] = ARDOSIA
	m[Vector3i(x, y_piso + 2, z)] = ARDOSIA
	m[Vector3i(x, y_piso + 3, z)] = LANTERNA


## Ilha flutuante: tampo de grama escura, base de ardósia que afina para baixo
## com ponta de cristal, árvore magenta e lanterna; "y_chao" >= 0 põe uma cortina
## de energia até o chão (bacia de cristal).
static func ilha_flutuante(
	m: Dictionary, cx: int, y: int, cz: int, raio: int, fundo: int, y_chao: int
) -> void:
	for dx in range(-raio, raio + 1):
		for dz in range(-raio, raio + 1):
			var d := Vector2(dx, dz).length()
			if d <= raio + 0.4:
				m[Vector3i(cx + dx, y, cz + dz)] = VAZIO if d < raio - 0.6 else AMETISTA
	for k in range(1, fundo + 1):
		var r := float(raio) * (1.0 - float(k) / (fundo + 1)) + 0.4
		for dx in range(-raio, raio + 1):
			for dz in range(-raio, raio + 1):
				if Vector2(dx, dz).length() <= r:
					m[Vector3i(cx + dx, y - k, cz + dz)] = ARDOSIA if k % 2 == 1 else ESCURA
	m[Vector3i(cx, y - fundo - 1, cz)] = ROSA
	m[Vector3i(cx, y - fundo - 2, cz)] = AMETISTA
	arvore(m, cx, cz, y + 1, 3, 2)
	m[Vector3i(cx + raio - 1, y + 1, cz)] = LANTERNA
	if y_chao >= 0:
		var qx := cx + raio
		for yy in range(y_chao + 1, y):
			m[Vector3i(qx, yy, cz)] = CASCATA_ENERGIA
		m[Vector3i(qx, y_chao, cz)] = AMETISTA


## Cortina de energia (bloco 105, animado) na coluna (x, z) de y_baixo a y_alto,
## com a bacia de cristal embaixo.
static func cortina(m: Dictionary, x: int, z: int, y_baixo: int, y_alto: int) -> void:
	for y in range(y_baixo, y_alto + 1):
		m[Vector3i(x, y, z)] = CASCATA_ENERGIA
	m[Vector3i(x, y_baixo - 1, z)] = AMETISTA


# --- praça ------------------------------------------------------------------------


## Praça (y 0): calçada central em xadrez de pedra e cristal, postes de luz,
## obeliscos de cristal e árvores psíquicas nos gramados.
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
			var dx := absi(x - meio)
			if dx >= 5:
				m[p] = AMETISTA
			else:
				m[p] = ARDOSIA if (x / 2 + z / 2) % 2 == 0 else ESCURA
	for z: int in [1, 4, 7]:
		for x: int in [meio - 7, meio + 7]:
			poste_de_luz(m, x, 0, z)
	for x: int in [10, 22, 96, 108]:
		cacho(m, x, 3, 1, 6)
	for x: int in [30, 40, 78, 88]:
		if _livre(m, x, 6, 1, 8, 2):
			arvore(m, x, 6, 1, 4, 3)


## Cortina de energia de 3 de largura na frente da torre monumental, abaixo do
## emblema, caindo numa bacia de cristal na praça.
static func _cortina_na_torre(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y - 1
	var cx := r.position.x + r.size.x / 2
	for x in range(cx - 1, cx + 2):
		for y in range(1, e + 17):
			m[Vector3i(x, y, z)] = CASCATA_ENERGIA
		m[Vector3i(x, 0, z)] = AMETISTA
		m[Vector3i(x, 0, z - 1)] = AMETISTA
		m.erase(Vector3i(x, 1, z - 1))
	for dx in range(-2, 3):
		var q := Vector3i(cx + dx, 0, z - 2)
		m[q] = ARDOSIA
		m.erase(q + Vector3i.UP)


# --- fachada ----------------------------------------------------------------------


## Fachada do hall: agulhas de cristal espaçadas no alto da frente e postes de
## luz dos dois lados da porta.
static func _fachada(a: Dictionary, m: Dictionary, e: int) -> void:
	var r := GinasioMonumental.ret(a)
	var z := r.position.y
	var y_topo := topo(m, r.position.x, z, e)
	for x in range(r.position.x, r.end.x):
		var t := topo(m, x, z, e)
		if t < 0 or t < y_topo - 1 or (x - r.position.x) % 10 != 0:
			continue
		for dy in range(1, 5):
			m[Vector3i(x, t + dy, z)] = AMETISTA if dy % 2 == 1 else ESCURA
		m[Vector3i(x, t + 5, z)] = ROSA
		m[Vector3i(x, t + 6, z)] = LANTERNA
	var porta: Array = a["porta"]
	for x: int in [int(porta[0]) - 3, int(porta[1]) + 3]:
		poste_de_luz(m, x, e, z - 1)


## Coroa de cada torre: um cristal flutuando logo acima da ponta da agulha.
static func _coroas_das_torres(c: Dictionary, m: Dictionary, e: int) -> void:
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
		diamante(m, cx, mini(t + (6 if grande else 5), Y_MAXIMO - 4), cz, 2 if grande else 1)


## Cortinas de energia nas fachadas laterais (de fora do prédio) e nos fundos
## (atrás da arena), caindo em bacias de cristal.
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
	for z: int in [30, 53, 84, 100, 124]:
		for x: int in [xo, xl]:
			var t := topo(m, x - signi(x - xo) if x == xl else x + 1, z, e)
			if t > e + 3:
				cortina(m, x, z, e, t - 1)
				cortina(m, x, z + 1, e, t - 2)
	var zf := predio.end.y
	if arena.size != Vector2i.ZERO:
		for x in range(arena.position.x + 6, arena.end.x - 4, 10):
			var t := topo(m, x, zf - 1, e)
			if t > e + 3:
				cortina(m, x, zf, e, t - 1)
				cortina(m, x + 1, zf, e, t - 2)


## Céu da praça: ilhas flutuantes com árvore e cristais, como as da prancha.
static func _ceu(m: Dictionary) -> void:
	ilha_flutuante(m, 8, 17, 4, 4, 4, 0)
	ilha_flutuante(m, 110, 17, 4, 4, 4, 0)
	ilha_flutuante(m, 19, 28, 3, 3, 3, -1)
	ilha_flutuante(m, 99, 28, 3, 3, 3, -1)
	for p: Vector3i in [
		Vector3i(30, 24, 3),
		Vector3i(46, 30, 2),
		Vector3i(73, 30, 2),
		Vector3i(88, 24, 3),
		Vector3i(38, 19, 5),
		Vector3i(80, 19, 5),
		Vector3i(59, 34, 3),
	]:
		diamante(m, p.x, p.y, p.z, 2 if p.y >= 24 else 1)


# --- salões -----------------------------------------------------------------------


## Piso de cristal e pedra no hall (corredor central em xadrez rosa e ametista) e
## cachos de cristal junto às paredes.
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
				m[p] = AMETISTA if (x / 2 + z / 2) % 2 == 0 else ROSA
			else:
				m[p] = ARDOSIA if (x / 3 + z / 3) % 2 == 0 else ESCURA
	var rr := GinasioMonumental.ret(a)
	for z in range(rr.position.y + 5, rr.end.y - 3, 8):
		for x: int in [rr.position.x + 2, rr.end.x - 3]:
			if _livre(m, x, z, e + 1, e + 7):
				cacho(m, x, z, e + 1, 5)
	_cristais_do_forro(m, rr, e + int(a["altura"]))


## Cristais pendurados no forro, em grade, só onde há ar embaixo.
static func _cristais_do_forro(m: Dictionary, r: Rect2i, y_forro: int) -> void:
	for x in range(r.position.x + 3, r.end.x - 3, 7):
		for z in range(r.position.y + 3, r.end.y - 3, 9):
			if _h(x, 3, z) % 2 == 0 and m.has(Vector3i(x, y_forro + 1, z)):
				estalactite(m, x, z, y_forro, 3)


## Recepção, loja, corredor e vestiário: piso em xadrez de ardósia e pedra escura,
## tapete de cristal no eixo da recepção e do corredor e cachos nos cantos.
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
				m[p] = AMETISTA if atual == BRANCO_ANTIGO else ESCURA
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
				m[p] = AMETISTA if (x / 2 + z / 2) % 2 == 0 else ROSA
			else:
				m[p] = ARDOSIA if (x / 3 + z / 3) % 2 == 0 else ESCURA
	for x: int in [r.position.x + 2, r.end.x - 3]:
		for z: int in [r.position.y + 2, r.end.y - 3]:
			if _livre(m, x, z, e + 1, e + 6, 1):
				cacho(m, x, z, e + 1, 4)
	_cristais_do_forro(m, r, e + int(a.get("altura", 12)))


# --- arena ------------------------------------------------------------------------


## Arena: campo em xadrez de cristal e pedra (o disco da espiral fica como o gerador
## desenhou), ilhas e cristais flutuando sobre as arquibancadas, cachos nos cantos
## do campo e cascatas de energia na parede do fundo.
static func _arena(a: Dictionary, m: Dictionary, e: int) -> void:
	var campo := GinasioMonumental.ret(a["campo"])
	var eixo := int(a["eixo"])
	for x in range(campo.position.x, campo.end.x):
		for z in range(campo.position.y, campo.end.y):
			var p := Vector3i(x, e, z)
			var id := int(m.get(p, AR))
			if id == CLARA or id == ESCURA or id == ARDOSIA:
				m[p] = AMETISTA if (x / 3 + z / 3) % 2 == 0 else ARDOSIA
	for z: int in [160, 170]:
		ilha_flutuante(m, eixo - 17, e + 17, z, 3, 3, -1)
		ilha_flutuante(m, eixo + 17, e + 17, z, 3, 3, -1)
	for cx: int in [campo.position.x - 3, campo.end.x + 2]:
		for cz: int in [campo.position.y + 1, campo.end.y - 3]:
			if _livre(m, cx, cz, e + 1, e + 6, 1):
				cacho(m, cx, cz, e + 1, 5)
	_cristais_nas_arquibancadas(a, m, e, campo)
	var zf := GinasioMonumental.ret(a).end.y - 2
	for x: int in [72, 73, 74, 108, 109, 110, 83, 84, 98, 99]:
		if topo(m, x, zf + 1, e) < e + 10:
			continue
		for y in range(e + 1, e + 17):
			_por(m, x, y, zf - 1, CASCATA_ENERGIA)
		for dz in range(3):
			m[Vector3i(x, e, zf - 1 - dz)] = AMETISTA
	for x: int in [eixo - 8, eixo + 8]:
		diamante(m, x, e + 12, zf - 6, 2)


## Arquibancadas (dos dois lados do campo): espigas de cristal em alguns assentos,
## para não ficarem iguais às do Normal.
static func _cristais_nas_arquibancadas(
	a: Dictionary, m: Dictionary, e: int, campo: Rect2i
) -> void:
	var r := GinasioMonumental.ret(a)
	for x in range(r.position.x + 1, r.end.x - 1):
		if x >= campo.position.x and x < campo.end.x:
			continue
		for z in range(campo.position.y, campo.end.y):
			if (x * 7 + z * 3) % 9 != 0:
				continue
			var t := topo(m, x, z, e, e + 14)
			if t > e and _livre(m, x, z, t + 1, t + 3):
				espiga(m, x, z, t + 1, 3)


# --- portal do mundo de teste ------------------------------------------------------


## Guarita do portal (PortalZona: torres de 5 x 5 de cada lado do vão): uma agulha de
## cristal sobre cada torre e um anel de espiral flutuando sobre o arco (peça
## própria do tipo).
static func _peca_do_portal(r: Rect2i, m: Dictionary, e: int) -> void:
	var z := r.position.y + PortalZona.Z_MURO
	var x_esq := r.position.x + PortalZona.GUARITA / 2
	var x_dir := r.position.x + PortalZona.LARGURA - 1 - PortalZona.GUARITA / 2
	for x: int in [x_esq, x_dir]:
		cacho(m, x, z, e + PortalZona.TOPO_TORRE + 1, 9)
	var cx := (x_esq + x_dir) / 2
	var cy := e + PortalZona.TOPO_TORRE + 8
	var raio := (x_dir - x_esq) / 2 - 1
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			var d := Vector2(u, v).length()
			if d > raio + 0.5:
				continue
			var braco := no_braco_da_espiral(u, v, raio)
			if d > raio - 0.5:
				m[Vector3i(cx + u, cy + v, z)] = AMETISTA
			elif braco:
				m[Vector3i(cx + u, cy + v, z)] = ROSA


# --- percurso M1 --------------------------------------------------------------


## Grade do percurso: retângulos [x0, z0, x1, z1] de nível n (trilhas, pads,
## degraus, plataformas). Tudo fora deles é o vazio (perigo).
static func grade() -> Dictionary:
	var g: Dictionary = {}
	## --- 1ª etapa (x 3..33): da entrada (portão 1, x 6..10) até o Vicente e ao portão 2 ---
	_r(g, 5, 97, 11, 101, 0)  ## pad da largada
	_r(g, 12, 100, 29, 101, 0)  ## trilha leste
	_r(g, 28, 102, 29, 122, 0)  ## trilha sul
	_r(g, 28, 124, 29, 138, 0)  ## depois do salto (z 123)
	_r(g, 26, 139, 31, 143, 0)  ## pad do canto
	_r(g, 20, 139, 25, 140, 0)  ## trilha oeste
	_r(g, 12, 139, 18, 140, 0)  ## depois do salto (x 19)
	_r(g, 12, 130, 13, 138, 0)  ## trilha norte
	for k in range(5):  ## escada até a plataforma do Vicente (x 12..13, z 128 -> 120)
		_r(g, 12, 128 - 2 * k, 13, 129 - 2 * k, k + 1)
	_r(g, 9, 108, 16, 119, NIVEL_PLATAFORMA)  ## plataforma do Vicente
	_r(g, 25, 108, 27, 109, 1)  ## escada leste que desce da plataforma
	_r(g, 23, 108, 24, 109, 2)
	_r(g, 21, 108, 22, 109, 3)
	_r(g, 19, 108, 20, 109, 4)
	_r(g, 17, 108, 18, 109, 5)
	_r(g, 30, 101, 33, 104, 0)  ## pad do portão 2
	## --- 2ª etapa (x 35..66): do portão 2 ao portão 3 (x 67, z 112..115) ---
	_r(g, 35, 100, 40, 105, 0)  ## pad da largada
	_r(g, 41, 103, 52, 104, 0)
	_r(g, 51, 105, 52, 123, 0)
	_r(g, 46, 124, 56, 125, 0)  ## salto em x 45
	_r(g, 40, 124, 44, 125, 0)
	_r(g, 40, 126, 41, 140, 0)
	_r(g, 42, 139, 49, 140, 0)  ## salto em x 50
	_r(g, 51, 139, 61, 140, 0)
	_r(g, 60, 129, 61, 138, 0)  ## salto em z 128
	_r(g, 60, 112, 61, 127, 0)
	_r(g, 62, 111, 66, 116, 0)  ## pad do portão 3
	for k in range(5):  ## escada até a plataforma do baú (x 55..56, z 122 -> 114)
		_r(g, 55, 122 - 2 * k, 56, 123 - 2 * k, k + 1)
	_r(g, 54, 105, 58, 113, NIVEL_PLATAFORMA)  ## plataforma do baú
	return g


static func _r(g: Dictionary, x0: int, z0: int, x1: int, z1: int, nivel: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			g[Vector2i(x, z)] = nivel


## Percurso M1: limpa o miolo do traçado do Normal e monta o vazio, as trilhas de
## cristal, as ilhas e a decoração. "e" = elevação do prédio.
static func percurso(m: Dictionary, e: int) -> void:
	_limpar_percurso(m, e)
	var g := grade()
	_decorar_percurso(m, e, g)
	for x in range(PX0, PX1 + 1):
		if x == DIVISORIA:
			continue
		for z in range(PZ0, PZ1 + 1):
			var k := Vector2i(x, z)
			if g.has(k):
				_peca(m, e, x, z, int(g[k]))
			else:
				m[Vector3i(x, e, z)] = VAZIO
	for r: Rect2i in PLATAFORMAS:
		_ilha_da_plataforma(m, e, g, r)
	for pad: Array in PADS_ESPIRAL:
		_espiral_no_piso(m, e, int(pad[0]), int(pad[1]), int(pad[2]))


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
			m[Vector3i(x, e - 1, z)] = ARDOSIA
			m[Vector3i(x, e, z)] = ARDOSIA


## Cor do tampo da trilha em (x, z): xadrez de ametista e rosa em quadrados de 2.
static func _tampo(x: int, z: int) -> int:
	return AMETISTA if (x / 2 + z / 2) % 2 == 0 else ROSA


## Uma coluna da trilha: nível 0 = só o cristal no piso; degraus de ardósia com o
## topo de cristal; a plataforma (nível 6) é oca por baixo (a ilha vem depois).
static func _peca(m: Dictionary, e: int, x: int, z: int, nivel: int) -> void:
	if nivel == NIVEL_PLATAFORMA:
		m[Vector3i(x, e + nivel, z)] = _tampo(x, z)
		return
	for y in range(e, e + nivel):
		m[Vector3i(x, y, z)] = ARDOSIA
	m[Vector3i(x, e + nivel, z)] = _tampo(x, z)


## Espiral de mármore sobre o cristal do pad, centrada em (cx, cz).
static func _espiral_no_piso(m: Dictionary, e: int, cx: int, cz: int, raio: int) -> void:
	for u in range(-raio, raio + 1):
		for v in range(-raio, raio + 1):
			if Vector2(u, v).length() > raio + 0.5:
				continue
			var p := Vector3i(cx + u, e, cz + v)
			if m.has(p) and m[p] != VAZIO:
				m[p] = MARMORE if no_braco_da_espiral(u, v, raio) else AMETISTA


## Plataforma: ilha flutuante (base de ardósia em degraus que afina para baixo, ponta
## de cristal), quatro pilares de cristal nos cantos e guarda-corpo de cerca em
## volta, menos nas bocas das escadas.
static func _ilha_da_plataforma(m: Dictionary, e: int, g: Dictionary, r: Rect2i) -> void:
	var y := e + NIVEL_PLATAFORMA
	for k in range(1, 5):
		for x in range(r.position.x + k, r.end.x - k):
			for z in range(r.position.y + k, r.end.y - k):
				m[Vector3i(x, y - k, z)] = ARDOSIA if k % 2 == 1 else ESCURA
	var cx := r.position.x + r.size.x / 2
	var cz := r.position.y + r.size.y / 2
	m[Vector3i(cx, y - 5, cz)] = ROSA
	m[Vector3i(cx, y - 6, cz)] = AMETISTA
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var borda := (
				x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
			)
			if not borda:
				continue
			m[Vector3i(x, y, z)] = ESCURA if (x + z) % 2 == 0 else _tampo(x, z)
			var boca := false
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q := Vector2i(x, z) + d
				if not r.has_point(q) and g.has(q) and int(g[q]) == NIVEL_PLATAFORMA - 1:
					boca = true
			if not boca:
				m[Vector3i(x, y + 1, z)] = CERCA
	for k: Vector2i in [
		r.position,
		Vector2i(r.end.x - 1, r.position.y),
		Vector2i(r.position.x, r.end.y - 1),
		r.end - Vector2i.ONE
	]:
		m[Vector3i(k.x, y, k.y)] = ESCURA
		for dy in range(1, 4):
			m[Vector3i(k.x, y + dy, k.y)] = AMETISTA if dy < 3 else ROSA


## Decoração do percurso: colunas e cachos de cristal saindo do vazio, cristais
## flutuando, cascatas de energia nas paredes e cristais e lanternas no forro.
static func _decorar_percurso(m: Dictionary, e: int, g: Dictionary) -> void:
	var forro := e + ALTURA_LIVRE
	## Colunas de cristal (ardósia com cintas de ametista, do vazio ao forro, ponta de
	## faixa) e cachos: só longe da trilha (3 de folga), para ninguém pousar neles.
	for x in range(7, PX1, 8):
		for z in range(103, PZ1, 8):
			if x == DIVISORIA or not _livre_de_trilha(g, x, z, 3):
				continue
			if _h(x, 5, z) % 3 == 0:
				_coluna(m, e, x, z, forro)
			else:
				cacho(m, x, z, e + 1, 3 + _h(x, 7, z) % 4)
	## Cascatas de energia nas paredes e nos dois lados da divisória.
	for z in range(105, PZ1, 10):
		for x: int in [PX0, PX1, DIVISORIA - 1, DIVISORIA + 1]:
			var lado := 1 if x == PX0 or x == DIVISORIA + 1 else -1
			if _livre_de_trilha(g, x, z, 2) and _livre_de_trilha(g, x + lado, z, 2):
				for dz in range(-1, 2):
					for y in range(e + 1, forro - 1):
						m[Vector3i(x, y, z + dz)] = CASCATA_ENERGIA
	## Cristais flutuando (y entre 6 e 12 acima do vazio), longe de trilha e parede.
	for x in range(6, PX1 - 2, 8):
		for z in range(100, PZ1 - 2, 8):
			var cx := x + _h(x, 1, z) % 3
			var cz := z + _h(x, 2, z) % 3
			if cx == DIVISORIA or absi(cx - DIVISORIA) < 3 or not _livre_de_trilha(g, cx, cz, 4):
				continue
			if _h(x, 4, z) % 5 < 2:
				diamante(m, cx, e + 7 + _h(x, 6, z) % 5, cz, 1 + _h(x, 8, z) % 2)
	## Cristais pendurados e lanternas por correntes (luz "assada", sem tocha).
	for x in range(7, PX1, 10):
		for z in range(102, PZ1, 10):
			var livre := true
			for y in range(forro - 4, forro + 1):
				livre = livre and not m.has(Vector3i(x, y, z))
			if not livre or x == DIVISORIA:
				continue
			if _h(x, 9, z) % 2 == 0:
				m[Vector3i(x, forro, z)] = CORRENTE
				m[Vector3i(x, forro - 1, z)] = CORRENTE
				m[Vector3i(x, forro - 2, z)] = LANTERNA
			else:
				estalactite(m, x, z, forro, 4)


## Nenhuma célula da grade (trilha, degrau ou plataforma) a "folga" blocos de (x, z).
static func _livre_de_trilha(g: Dictionary, x: int, z: int, folga: int) -> bool:
	for dx in range(-folga, folga + 1):
		for dz in range(-folga, folga + 1):
			if g.has(Vector2i(x + dx, z + dz)):
				return false
	return true


static func _coluna(m: Dictionary, e: int, x: int, z: int, forro: int) -> void:
	for y in range(e + 1, forro):
		var banda := (y - e) % 3 == 0
		m[Vector3i(x, y, z)] = AMETISTA if banda else ARDOSIA
	m[Vector3i(x, forro, z)] = FAIXA
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			m[Vector3i(x + dx, e + 1, z + dz)] = ARDOSIA
